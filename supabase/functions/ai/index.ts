// Babushka! `ai` Edge Function (Sprint 5).
//
// POST { mode, lang, text, lesson_id?, history? } with the senior's session.
// The provider key stays here (GEMINI_API_KEY); the app never sees it.
//
// Order of checks: signed in → senior → AI consent → valid input → crisis words
// (fixed reply, no AI) → quota → private numbers hidden → AI → guardrail flags.

import { createClient } from 'npm:@supabase/supabase-js@2';
import {
  candidateText, companionFlag, companionPrompt, crisisReply, helperPrompt, type Lang,
  maskPrivateNumbers, maxLength, type Mode, readCompanion, readHelper, readScam,
  scamPrompt, scamUserText, soundsLikeCrisis,
} from './logic.ts';

const cors = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};

const json = (status: number, body: unknown) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { ...cors, 'Content-Type': 'application/json' },
  });
const fail = (status: number, error: string, extra: Record<string, unknown> = {}) =>
  json(status, { error, ...extra });

const url = Deno.env.get('SUPABASE_URL')!;
const serviceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
const geminiKey = Deno.env.get('GEMINI_API_KEY') ?? '';
const geminiModel = Deno.env.get('GEMINI_MODEL') || 'gemini-3.5-flash-lite';
const geminiBase = Deno.env.get('GEMINI_BASE_URL') ||
  'https://generativelanguage.googleapis.com/v1beta';

const admin = createClient(url, serviceKey, { auth: { persistSession: false } });

type Turn = { role: 'user' | 'model'; text: string };

class AiFailed extends Error {
  constructor(readonly code: 'ai_failed' | 'blocked') {
    super(code);
  }
}

/** One call to Gemini; returns the reply text. */
async function askGemini(system: string, turns: Turn[], temperature: number): Promise<string> {
  let res: Response;
  try {
    res = await fetch(`${geminiBase}/models/${geminiModel}:generateContent`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', 'x-goog-api-key': geminiKey },
      signal: AbortSignal.timeout(25_000),
      body: JSON.stringify({
        systemInstruction: { parts: [{ text: system }] },
        contents: turns.map((t) => ({ role: t.role, parts: [{ text: t.text }] })),
        generationConfig: {
          temperature,
          maxOutputTokens: 800,
          responseMimeType: 'application/json',
        },
      }),
    });
  } catch (e) {
    console.error('Gemini unreachable', e);
    throw new AiFailed('ai_failed');
  }
  const body = await res.json().catch(() => null);
  if (!res.ok) {
    console.error('Gemini error', res.status, JSON.stringify(body)?.slice(0, 500));
    throw new AiFailed('ai_failed');
  }
  const text = candidateText(body);
  if (text === null) {
    console.warn('Gemini gave no text', JSON.stringify(body)?.slice(0, 500));
    throw new AiFailed('blocked');
  }
  return text;
}

async function setFlag(requestId: number, flag: string | null) {
  if (flag) await admin.from('ai_requests').update({ flag }).eq('id', requestId);
}

/** The senior's current companion chat, created on first use. */
async function companionSession(userId: string): Promise<string> {
  const { data } = await admin.from('ai_sessions').select('id')
    .eq('user_id', userId).eq('mode', 'companion')
    .order('created_at', { ascending: false }).limit(1).maybeSingle();
  if (data) return data.id;
  const created = await admin.from('ai_sessions')
    .insert({ user_id: userId, mode: 'companion' }).select('id').single();
  if (created.error) throw created.error;
  return created.data.id;
}

async function saveMessage(
  session: string, role: 'user' | 'assistant', content: string, flag: string | null,
) {
  const { error } = await admin.from('ai_messages').insert({
    session_id: session, role, content, flagged: flag !== null, flag_reason: flag,
  });
  if (error) throw error;
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: cors });
  if (req.method !== 'POST') return fail(405, 'bad_request');

  // ---- who is asking
  const jwt = req.headers.get('Authorization')?.replace(/^Bearer /, '') ?? '';
  const { data: auth } = await admin.auth.getUser(jwt);
  const user = auth?.user;
  if (!user) return fail(401, 'signed_out');

  const { data: profile } = await admin.from('profiles')
    .select('role, full_name, is_suspended').eq('id', user.id).maybeSingle();
  if (!profile || profile.role !== 'senior' || profile.is_suspended) {
    return fail(403, 'not_senior');
  }
  const { data: consented } = await admin.rpc('has_ai_consent', { p_user: user.id });
  if (consented !== true) return fail(403, 'no_consent');

  // ---- what they asked
  const body = await req.json().catch(() => null);
  const mode = body?.mode as Mode;
  const lang: Lang = body?.lang === 'ms' ? 'ms' : 'en';
  const text = typeof body?.text === 'string' ? body.text.trim() : '';
  if (!['companion', 'scam_check', 'course_helper'].includes(mode) || text === '') {
    return fail(400, 'bad_request');
  }
  if (text.length > maxLength[mode]) {
    return fail(400, 'too_long', { max_length: maxLength[mode] });
  }

  const { text: safeText, masked } = maskPrivateNumbers(text);

  // ---- crisis words: a fixed reply, caregivers told, the AI never called
  if (mode !== 'scam_check' && soundsLikeCrisis(text)) {
    const quota = await admin.rpc('ai_take_quota', { p_user: user.id, p_mode: mode });
    if (quota.data?.request_id) await setFlag(quota.data.request_id, 'distress');
    const { data: alerted } = await admin.rpc('raise_support_alert', { p_senior: user.id });
    const reply = crisisReply(lang);
    if (mode === 'companion') {
      const session = await companionSession(user.id);
      await saveMessage(session, 'user', safeText, 'distress');
      await saveMessage(session, 'assistant', reply, null);
      return json(200, { reply, support: true, alerted: alerted ?? [], masked });
    }
    return json(200, { answer: reply, support: true, alerted: alerted ?? [], masked });
  }

  // ---- the lesson the helper is asked about (checked before using quota)
  let lesson: { title: Record<string, string>; body: Record<string, string> } | null = null;
  if (mode === 'course_helper') {
    const lessonId = typeof body?.lesson_id === 'string' ? body.lesson_id : '';
    const { data } = await admin.from('lessons')
      .select('title, body, courses!inner(title, is_published)')
      .eq('id', lessonId).eq('courses.is_published', true).maybeSingle();
    if (!data) return fail(400, 'bad_request');
    lesson = data;
  }

  // ---- quota and key
  if (!geminiKey) return fail(503, 'not_configured');
  const quota = await admin.rpc('ai_take_quota', { p_user: user.id, p_mode: mode });
  if (quota.error) {
    console.error(quota.error);
    return fail(500, 'ai_failed');
  }
  if (!quota.data.ok) {
    return fail(429, 'rate_limited', { retry_after_seconds: quota.data.retry_after_seconds });
  }
  const requestId: number = quota.data.request_id;

  try {
    // ------------------------------------------------------------ scam check
    if (mode === 'scam_check') {
      const out = await askGemini(scamPrompt(lang), [
        { role: 'user', text: scamUserText(safeText) },
      ], 0.2);
      const result = readScam(out);
      if (!result) throw new AiFailed('ai_failed');
      return json(200, { ...result, masked });
    }

    // --------------------------------------------------------- course helper
    if (mode === 'course_helper') {
      const local = (v: Record<string, string>) => v?.[lang] ?? v?.en ?? '';
      // deno-lint-ignore no-explicit-any
      const course = (lesson as any).courses;
      const history: Turn[] = (Array.isArray(body?.history) ? body.history : [])
        .slice(-6)
        .filter((t: Turn) => (t?.role === 'user' || t?.role === 'model') &&
          typeof t.text === 'string' && t.text.length <= 2000)
        .map((t: Turn) => ({ role: t.role, text: maskPrivateNumbers(t.text).text }));
      const out = await askGemini(
        helperPrompt(lang, local(course.title), local(lesson!.title), local(lesson!.body)),
        [...history, { role: 'user', text: safeText }],
        0.3,
      );
      const result = readHelper(out);
      if (!result) throw new AiFailed('ai_failed');
      await setFlag(requestId, result.medical ? 'medical' : null);
      return json(200, { answer: result.answer, support: false, alerted: [], masked });
    }

    // ------------------------------------------------------------- companion
    const session = await companionSession(user.id);
    const { data: past } = await admin.from('ai_messages').select('role, content')
      .eq('session_id', session).order('id', { ascending: false }).limit(20);
    const turns: Turn[] = (past ?? []).reverse().map((m) => ({
      role: m.role === 'user' ? 'user' : 'model',
      text: m.role === 'user' ? maskPrivateNumbers(m.content).text : m.content,
    }));
    const name = (profile.full_name as string).trim().slice(0, 60);
    const out = await askGemini(
      companionPrompt(lang, name),
      [...turns, { role: 'user', text: safeText }],
      0.8,
    );
    const result = readCompanion(out);
    if (!result) throw new AiFailed('ai_failed');
    const flag = companionFlag(result);
    await setFlag(requestId, flag);
    await saveMessage(session, 'user', safeText, flag);
    await saveMessage(session, 'assistant', result.reply, null);
    let alerted: string[] = [];
    if (result.distress) {
      const { data } = await admin.rpc('raise_support_alert', { p_senior: user.id });
      alerted = data ?? [];
    }
    return json(200, { reply: result.reply, support: result.distress, alerted, masked });
  } catch (e) {
    if (e instanceof AiFailed) return fail(e.code === 'blocked' ? 422 : 502, e.code);
    console.error(e);
    return fail(500, 'ai_failed');
  }
});
