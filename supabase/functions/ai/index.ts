// Babushka! `ai` Edge Function (Sprint 5, memory book and nudges Sprint 5.5,
// retries and memory notes Sprint 5.6).
//
// POST { mode, lang, text, lesson_id?, history?, step?, topic?, about?, story_id? } with the
// senior's session. Memory mode: step "ask" (the next gentle question; text may
// be empty to begin) or "write" (the story from the conversation in history).
// The provider key stays here (GEMINI_API_KEY); the app never sees it.
//
// Order of checks: signed in → senior → AI consent → valid input → crisis words
// (fixed reply, no AI) → quota → private numbers hidden → AI → guardrail flags.

import { createClient } from 'npm:@supabase/supabase-js@2';
import {
  candidateText, companionFlag, companionPrompt, crisisReply, geminiAttempts,
  geminiDeadlineMs, helperPrompt, type Lang, retryableStatus,
  maskPrivateNumbers, maxLength, memoryAskPrompt, memoryMaxChars, memoryMaxTurns,
  memoryAboutMax, type MemoryStart, memoryWritePrompt, type Mode, pickNudgePerson, readCompanion, readCompanionNudge,
  readHelper, readMemoryAsk, readMemoryStory, readScam, scamPrompt, scamUserText,
  soundsLikeCrisis, type Topic, topics,
} from './logic.ts';
import { notesFrom } from './notes.ts';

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
const geminiFallback = Deno.env.get('GEMINI_FALLBACK_MODEL') ?? 'gemini-3.1-flash-lite';
const geminiBase = Deno.env.get('GEMINI_BASE_URL') ||
  'https://generativelanguage.googleapis.com/v1beta';

const admin = createClient(url, serviceKey, { auth: { persistSession: false } });

type Turn = { role: 'user' | 'model'; text: string };

class AiFailed extends Error {
  constructor(readonly code: 'ai_failed' | 'blocked') {
    super(code);
  }
}

/**
 * Asks Gemini and returns the reply text. Busy or failed answers, and replies
 * that [usable] rejects (broken JSON), are tried again: the main model three
 * times, then the fallback model, all within [geminiDeadlineMs]. Only the
 * status and the try are logged, never her words.
 */
async function askGemini(
  system: string,
  turns: Turn[],
  temperature: number,
  usable: (text: string) => boolean = () => true,
): Promise<string> {
  const deadline = Date.now() + geminiDeadlineMs;
  const tries = geminiAttempts(geminiModel, geminiFallback);
  let blocked = false;
  for (const [i, attempt] of tries.entries()) {
    if (attempt.waitMs > 0) await new Promise((r) => setTimeout(r, attempt.waitMs));
    const left = deadline - Date.now();
    if (left < 2_000) break;
    const label = `try ${i + 1}/${tries.length} (${attempt.model})`;
    let res: Response;
    try {
      res = await fetch(`${geminiBase}/models/${attempt.model}:generateContent`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', 'x-goog-api-key': geminiKey },
        signal: AbortSignal.timeout(Math.min(20_000, left)),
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
      console.error('Gemini unreachable', label, (e as Error)?.name);
      continue;
    }
    const body = await res.json().catch(() => null);
    if (!res.ok) {
      console.error('Gemini error', res.status, label);
      if (retryableStatus(res.status)) continue;
      break;
    }
    const text = candidateText(body);
    if (text === null) {
      // Blocked by the safety filter: asking again would give the same.
      console.warn('Gemini gave no text', label,
        // deno-lint-ignore no-explicit-any
        (body as any)?.candidates?.[0]?.finishReason ?? (body as any)?.promptFeedback?.blockReason);
      blocked = true;
      break;
    }
    if (usable(text)) return text;
    console.warn('Gemini reply not usable', label);
  }
  throw new AiFailed(blocked ? 'blocked' : 'ai_failed');
}

/**
 * A memory conversation sent by the app (it is kept on the phone until she
 * saves a story). Null when it is malformed or too long.
 */
function readTurns(raw: unknown, maxTurns: number, maxChars: number): Turn[] | null {
  if (raw === undefined || raw === null) return [];
  if (!Array.isArray(raw) || raw.length > maxTurns) return null;
  let total = 0;
  const out: Turn[] = [];
  for (const t of raw) {
    if ((t?.role !== 'user' && t?.role !== 'model') || typeof t.text !== 'string') return null;
    total += t.text.length;
    if (t.text.length > 2000 || total > maxChars) return null;
    out.push({ role: t.role, text: t.role === 'user' ? maskPrivateNumbers(t.text).text : t.text });
  }
  return out;
}

/** Today's nudge toward a linked family member, if she has not had one today. */
async function nudgeFor(senior: string, mentioned: string) {
  const { data: links } = await admin.from('senior_caregivers')
    .select('caregiver_id, profiles!senior_caregivers_caregiver_id_fkey(full_name)')
    .eq('senior_id', senior);
  const people = (links ?? [])
    // deno-lint-ignore no-explicit-any
    .map((l: any) => ({ id: l.caregiver_id as string, name: (l.profiles?.full_name ?? '') as string }))
    .filter((p) => p.name.trim() !== '')
    .sort((a, b) => a.name.localeCompare(b.name));
  const person = pickNudgePerson(people, mentioned);
  const { data: fresh } = await admin.rpc('take_nudge', {
    p_senior: senior, p_caregiver: person?.id ?? null,
  });
  if (fresh !== true) return null;
  return { caregiver_id: person?.id ?? null, name: person?.name ?? null };
}

/**
 * Notes what she talked about (memory notes, Sprint 5.6), by fixed rules and
 * only when she has said yes (checked in the database). Never fails a reply.
 */
async function noteWhatSheSaid(senior: string, words: string) {
  if (words.trim() === '') return;
  try {
    const { topics, events } = notesFrom(words);
    if (topics.length === 0 && events.length === 0) return;
    const { error } = await admin.rpc('record_memory_notes', {
      p_senior: senior,
      p_topics: topics.map(({ key, kind, label }) => ({ key, kind, label })),
      p_events: events,
    });
    if (error) console.error('memory notes', error.code);
  } catch (e) {
    console.error('memory notes', (e as Error)?.name);
  }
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
  if (!profile || profile.role !== 'senior') return fail(403, 'not_senior');
  // Paused by an admin (Sprint 7): the AI friend and scam checker are closed.
  if (profile.is_suspended) return fail(403, 'paused');
  const { data: consented } = await admin.rpc('has_ai_consent', { p_user: user.id });
  if (consented !== true) return fail(403, 'no_consent');

  // ---- what they asked
  const body = await req.json().catch(() => null);
  const mode = body?.mode as Mode;
  const lang: Lang = body?.lang === 'ms' ? 'ms' : 'en';
  const text = typeof body?.text === 'string' ? body.text.trim() : '';
  const step = body?.step === 'write' ? 'write' : 'ask';
  const topic = body?.topic as Topic;
  let memoryTurns: Turn[] = [];
  const memoryStart: MemoryStart = {};
  if (mode === 'memory') {
    // Started from a subject in her notes, or from a saved story (Sprint 5.6).
    if (body?.about !== undefined && body?.about !== null) {
      if (typeof body.about !== 'string' || body.about.trim() === '' ||
        body.about.length > memoryAboutMax) return fail(400, 'bad_request');
      memoryStart.about = maskPrivateNumbers(body.about.trim()).text;
    }
    if (body?.story_id !== undefined && body?.story_id !== null) {
      const { data: story } = typeof body.story_id === 'string'
        ? await admin.from('memory_stories').select('title, body')
          .eq('id', body.story_id).eq('senior_id', user.id).maybeSingle()
        : { data: null };
      if (!story) return fail(400, 'bad_request');
      memoryStart.story = {
        title: maskPrivateNumbers(story.title).text,
        body: maskPrivateNumbers(story.body).text,
      };
    }
    const turns = readTurns(body?.history, memoryMaxTurns, memoryMaxChars);
    if (!topics.includes(topic) || turns === null) return fail(400, 'bad_request');
    memoryTurns = turns;
    // She answers once it has begun; "write" needs something she said.
    if (step === 'ask' && text === '' && turns.length > 0) return fail(400, 'bad_request');
    if (step === 'write' && !turns.some((t) => t.role === 'user')) {
      return fail(400, 'bad_request');
    }
  } else if (!['companion', 'scam_check', 'course_helper'].includes(mode) || text === '') {
    return fail(400, 'bad_request');
  }
  if (text.length > maxLength[mode]) {
    return fail(400, 'too_long', { max_length: maxLength[mode] });
  }

  const { text: safeText, masked } = maskPrivateNumbers(text);

  // ---- crisis words: a fixed reply, caregivers told, the AI never called
  if (mode !== 'scam_check' && text !== '' && soundsLikeCrisis(text)) {
    const quota = await admin.rpc('ai_take_quota', { p_user: user.id, p_mode: mode });
    if (quota.data?.request_id) await setFlag(quota.data.request_id, 'distress');
    const { data: alerted } = await admin.rpc('raise_support_alert', { p_senior: user.id });
    const reply = crisisReply(lang);
    if (mode === 'companion') {
      const session = await companionSession(user.id);
      await saveMessage(session, 'user', safeText, 'distress');
      await saveMessage(session, 'assistant', reply, null);
      return json(200, { reply, support: true, alerted: alerted ?? [], masked, nudge: null });
    }
    if (mode === 'memory') {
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
      ], 0.2, (t) => readScam(t) !== null);
      const result = readScam(out);
      if (!result) throw new AiFailed('ai_failed');
      return json(200, { ...result, masked });
    }

    // ------------------------------------------------------------ memory book
    if (mode === 'memory') {
      const name = (profile.full_name as string).trim().slice(0, 60);
      if (step === 'write') {
        const out = await askGemini(memoryWritePrompt(lang, name, topic, memoryStart), [
          ...memoryTurns,
          { role: 'user', text: 'Please write my story now.' },
        ], 0.4, (t) => readMemoryStory(t) !== null);
        const story = readMemoryStory(out);
        if (!story) throw new AiFailed('ai_failed');
        if (story === 'too_short') return fail(422, 'too_short');
        return json(200, { ...story, masked });
      }
      const turns: Turn[] = text === ''
        ? [{ role: 'user', text: 'Please begin.' }]
        : [...memoryTurns, { role: 'user', text: safeText }];
      const out = await askGemini(
        memoryAskPrompt(lang, name, topic, memoryStart), turns, 0.7,
        (t) => readMemoryAsk(t) !== null,
      );
      const result = readMemoryAsk(out);
      if (!result) throw new AiFailed('ai_failed');
      await setFlag(requestId, result.distress ? 'distress' : result.abusive ? 'abuse' : null);
      if (!result.abusive) await noteWhatSheSaid(user.id, safeText);
      let alerted: string[] = [];
      if (result.distress) {
        const { data } = await admin.rpc('raise_support_alert', { p_senior: user.id });
        alerted = data ?? [];
      }
      return json(200, { reply: result.reply, support: result.distress, alerted, masked });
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
        (t) => readHelper(t) !== null,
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
      (t) => readCompanion(t) !== null,
    );
    const result = readCompanion(out);
    if (!result) throw new AiFailed('ai_failed');
    const flag = companionFlag(result);
    await setFlag(requestId, flag);
    await saveMessage(session, 'user', safeText, flag);
    await saveMessage(session, 'assistant', result.reply, null);
    if (!result.abusive) await noteWhatSheSaid(user.id, safeText);
    let alerted: string[] = [];
    if (result.distress) {
      const { data } = await admin.rpc('raise_support_alert', { p_senior: user.id });
      alerted = data ?? [];
    }
    // Nudge toward family: never during a crisis, at most once a day.
    const wish = readCompanionNudge(out);
    const nudge = wish.missesPeople && !result.distress
      ? await nudgeFor(user.id, wish.mentioned)
      : null;
    return json(200, { reply: result.reply, support: result.distress, alerted, masked, nudge });
  } catch (e) {
    if (e instanceof AiFailed) return fail(e.code === 'blocked' ? 422 : 502, e.code);
    console.error(e);
    return fail(500, 'ai_failed');
  }
});
