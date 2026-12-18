// Memory notes (Sprint 5.6): what the senior often talks about, and the life
// events she mentions, found by fixed rules. No AI and no network: the same
// message always gives the same notes, and every rule can be tested.
//
// Steps for one message (her words, after private numbers are masked):
//   1. Split into sentences and words; stop words (Malay and English) split
//      the words into candidate phrases (RAKE, Rose et al. 2010).
//   2. Malay and English words are cut to their root, but only when the root
//      is a word the lists below know (so "memasak" -> "masak", while an
//      unknown word is left alone rather than mangled).
//   3. Each phrase gets a RAKE score: for each word, (degree / frequency),
//      summed over the phrase.
//   4. Phrases are sorted into kinds with word lists: a person (family words,
//      and a name after them), a place (Malaysian states and towns, or "di /
//      ke / dari" + a capitalised word), a theme (cooking, faith, work...).
//      Other phrases are kept only if their RAKE score is high enough.
//   5. Life events are found with word patterns per sentence, with a year
//      (1930 to now) or an age when the same sentence has one.
// Across messages (in the database, `record_memory_notes`): each note's score
// is halved every 30 days and grows by one per message that mentions it; a
// topic is shown once it has come up in at least two separate messages.

export type NoteKind = 'person' | 'place' | 'theme' | 'phrase';
export type EventType =
  | 'marriage' | 'birth' | 'moved' | 'work' | 'retired' | 'school' | 'loss' | 'festival';
export type Theme =
  | 'cooking' | 'faith' | 'work' | 'school' | 'festivals' | 'health' | 'garden'
  | 'travel' | 'family' | 'music';

export interface TopicNote {
  /** Stable key, e.g. "place:johor", "theme:cooking", "person:cucu". */
  key: string;
  kind: NoteKind;
  /** What she sees, in her own words where possible. */
  label: string;
  /** How strongly this message is about it (RAKE score, at least 1). */
  weight: number;
}

export interface EventNote {
  type: EventType;
  year: number | null;
  age: number | null;
  /** The sentence it came from, at most [quoteMax] characters. */
  quote: string;
}

export const quoteMax = 120;
export const phraseMinScore = 4;
export const maxTopicsPerMessage = 6;

// ------------------------------------------------------------------ lists --

/** Words that carry no topic on their own (Malay, English, and both mixed). */
const stopWords = new Set(`
saya aku awak kamu dia kami kita mereka beliau engkau ni tu ini itu yang dan atau
tetapi tapi kerana sebab jika kalau bila apabila masa semasa dengan untuk pada
dalam dari daripada ke di oleh akan sudah telah masih belum pun lah kah tak tidak
bukan ada adalah ialah juga lagi sangat amat paling lebih kurang sahaja saja je
pula pun nak mahu hendak boleh dapat perlu mesti selalu kadang dulu dahulu nanti
sekarang kini hari ini semalam esok macam seperti bagai begitu begini sana sini
situ mana apa siapa bagaimana kenapa mengapa bila berapa ya yer oh ah eh hmm la
pernah banyak sikit sedikit semua setiap sama satu dua tiga orang benda cara buat
jadi rasa tahu ingat kata cakap pergi datang balik ambil bagi beri kasi tengok lihat
i me my mine we us our you your he him his she her they them their it its this that
these those a an the and or but because so if when while then than as at by for
from in into of on onto to with about over under again very really just also too
not no yes do does did done have has had be is am are was were been being will
would can could should shall may might must there here what which who whom whose
how why where all any some many much more most other such only own same few each
every both get got go went going come came say said tell told think thought know
knew like lot lots thing things time times day days one two three back still ever
always never sometimes now then today yesterday tomorrow well oh ok okay
suka terima kasih baik sihat thank thanks fine good nice love like
`.split(/\s+/).filter(Boolean));

/** Family words: a person note is named by the word she used. */
const familyWords = new Set(`
cucu cicit anak menantu suami isteri bini laki arwah mak emak ibu ayah bapa abah
abang kakak adik atuk tok nenek opah wan pakcik makcik saudara sepupu kawan sahabat
jiran cikgu guru
grandson granddaughter grandchild grandchildren son daughter husband wife mother
father mum mom dad brother sister grandma grandpa grandmother grandfather uncle
aunt cousin friend neighbour neighbor teacher
`.split(/\s+/).filter(Boolean));

/** Malaysian states, federal territories and larger towns (lower case). */
const places = [
  'johor', 'kedah', 'kelantan', 'melaka', 'malacca', 'negeri sembilan', 'pahang',
  'perak', 'perlis', 'pulau pinang', 'penang', 'sabah', 'sarawak', 'selangor',
  'terengganu', 'kuala lumpur', 'putrajaya', 'labuan',
  'johor bahru', 'ipoh', 'shah alam', 'petaling jaya', 'klang', 'seremban',
  'kuantan', 'kuala terengganu', 'kota bharu', 'alor setar', 'kangar',
  'george town', 'butterworth', 'taiping', 'muar', 'batu pahat', 'kluang',
  'kota kinabalu', 'sandakan', 'tawau', 'kuching', 'miri', 'sibu', 'bintulu',
  'langkawi', 'cameron highlands', 'mersing', 'temerloh', 'kajang', 'subang',
  'singapura', 'singapore', 'mekah', 'makkah', 'mecca', 'madinah',
];

const themeWords: Record<Theme, string[]> = {
  cooking: ['masak', 'resipi', 'rendang', 'kuih', 'nasi', 'lemak', 'gulai', 'kari',
    'sambal', 'dapur', 'kek', 'cook', 'cooking', 'recipe', 'kitchen', 'curry', 'cake', 'bake'],
  faith: ['solat', 'sembahyang', 'masjid', 'surau', 'quran', 'mengaji', 'puasa',
    'haji', 'umrah', 'doa', 'gereja', 'kuil', 'tokong', 'pray', 'prayer', 'mosque',
    'church', 'temple', 'fasting'],
  work: ['kerja', 'kilang', 'pejabat', 'kedai', 'ladang', 'getah', 'sawah', 'bendang',
    'kebun', 'gaji', 'majikan', 'work', 'job', 'factory', 'office', 'shop', 'farm',
    'estate', 'rubber', 'boss'],
  school: ['sekolah', 'darjah', 'tingkatan', 'kelas', 'cikgu', 'guru', 'belajar',
    'universiti', 'maktab', 'school', 'class', 'teacher', 'study', 'college', 'university'],
  festivals: ['raya', 'aidilfitri', 'aidiladha', 'deepavali', 'krismas', 'christmas',
    'tahun', 'cina', 'gawai', 'kaamatan', 'kenduri', 'festival', 'ketupat', 'lemang',
    'angpau', 'duit'],
  health: ['sakit', 'hospital', 'klinik', 'doktor', 'ubat', 'lutut', 'kencing',
    'darah', 'jantung', 'pain', 'clinic', 'doctor', 'medicine', 'knee', 'diabetes'],
  garden: ['bunga', 'pokok', 'tanam', 'sayur', 'laman', 'garden', 'flower', 'plant',
    'vegetable', 'tree'],
  travel: ['bercuti', 'cuti', 'kapal', 'kereta', 'keretapi', 'bas', 'jalan',
    'holiday', 'trip', 'travel', 'train', 'ship', 'flight'],
  family: ['keluarga', 'family', 'kahwin', 'wedding', 'married'],
  music: ['lagu', 'nyanyi', 'muzik', 'radio', 'dikir', 'ghazal', 'keroncong',
    'song', 'sing', 'music', 'dance', 'joget'],
};
// "tahun" and "cina" only mean the festival together ("Tahun Baru Cina").
const themeNeedsAll = new Set(['tahun', 'cina', 'duit']);

const eventPatterns: Record<EventType, RegExp> = {
  marriage: /\b(kahwin|berkahwin|nikah|bernikah|perkahwinan|majlis\s+kahwin|married|marry|wedding|got\s+engaged|bertunang)\b/,
  birth: /\b(lahir|dilahirkan|bersalin|was\s+born|were\s+born|gave\s+birth|first\s+(?:child|baby))\b/,
  moved: /\b(pindah|berpindah|merantau|moved|move\s+to|relocated)\b/,
  work: /\b(mula\s+kerja|mula\s+bekerja|dapat\s+kerja|kerja\s+pertama|bekerja\s+di|kerja\s+di|first\s+job|started\s+work(?:ing)?|worked\s+(?:at|in|as)|got\s+a\s+job)\b/,
  retired: /\b(pencen|bersara|retire|retired|retirement)\b/,
  school: /\b(masuk\s+sekolah|habis\s+sekolah|tamat\s+sekolah|sekolah\s+rendah|sekolah\s+menengah|started\s+school|finished\s+school|left\s+school|graduated|went\s+to\s+school)\b/,
  loss: /\b(meninggal|meninggal\s+dunia|pergi\s+buat\s+selamanya|kematian|passed\s+away|died|lost\s+my)\b/,
  festival: /\b(hari\s+raya|aidilfitri|aidiladha|deepavali|tahun\s+baru\s+cina|chinese\s+new\s+year|christmas|krismas|gawai|kaamatan)\b/,
};

// ------------------------------------------------------------------ roots --

const known = new Set<string>([
  ...familyWords,
  ...Object.values(themeWords).flat(),
  'cerita', 'kenang', 'rindu', 'sayang', 'gembira', 'sedih', 'rumah', 'kampung',
  'pantai', 'laut', 'sungai', 'ikan', 'kucing', 'ayam', 'lembu', 'kerbau', 'padi',
  'jahit', 'baju', 'kain', 'basikal', 'motosikal', 'bola', 'main', 'tari', 'tulis',
  'baca', 'surat', 'gambar', 'kenduri', 'masjid', 'house', 'village', 'beach', 'river',
  'fish', 'cat', 'sew', 'bicycle', 'football', 'letter', 'photo', 'garden', 'song',
]);

// Malay prefixes with the letter they may have replaced (meN- rules).
const malayPrefixes: [string, string[]][] = [
  ['meng', ['', 'k']], ['meny', ['s']], ['mem', ['', 'p']], ['men', ['', 't']],
  ['me', ['']], ['ber', ['']], ['be', ['']], ['ter', ['']], ['di', ['']], ['ke', ['']],
  ['pe', ['']], ['per', ['']], ['se', ['']],
];
const malaySuffixes = ['kannya', 'annya', 'nya', 'kan', 'an', 'lah', 'kah', 'i'];
const englishSuffixes = ['ing', 'ed', 'es', 's'];

/** The word's root when the lists know it, else the word itself. */
export function root(word: string): string {
  const w = word.toLowerCase();
  if (known.has(w)) return w;
  const stems = new Set<string>([w]);
  for (const s of malaySuffixes) if (w.endsWith(s) && w.length - s.length >= 3) stems.add(w.slice(0, -s.length));
  for (const s of englishSuffixes) if (w.endsWith(s) && w.length - s.length >= 3) stems.add(w.slice(0, -s.length));
  for (const stem of [...stems]) {
    for (const [p, put] of malayPrefixes) {
      if (!stem.startsWith(p) || stem.length - p.length < 3) continue;
      for (const letter of put) stems.add(letter + stem.slice(p.length));
    }
  }
  // Prefer the longest known root ("perkahwinan" -> "kahwin", not "kah").
  const hits = [...stems].filter((s) => known.has(s)).sort((a, b) => b.length - a.length);
  return hits[0] ?? w;
}

// --------------------------------------------------------------- phrases --

const wordRe = /[\p{L}][\p{L}'’-]*/gu;

export function sentences(text: string): string[] {
  return text.split(/(?<=[.!?。])\s+|\n+/).map((s) => s.trim()).filter(Boolean);
}

/** RAKE: candidate phrases and their scores for one message. */
export function rake(text: string): { words: string[]; score: number }[] {
  const phrases: string[][] = [];
  for (const chunk of text.split(/[.,;:!?()"“”\n]+/)) {
    let current: string[] = [];
    for (const m of chunk.matchAll(wordRe)) {
      const w = m[0].toLowerCase().replace(/[’']/g, '');
      if (stopWords.has(w) || w.length < 3) {
        if (current.length) phrases.push(current);
        current = [];
      } else {
        current.push(root(w));
      }
    }
    if (current.length) phrases.push(current);
  }
  const freq = new Map<string, number>();
  const degree = new Map<string, number>();
  for (const p of phrases) {
    for (const w of p) {
      freq.set(w, (freq.get(w) ?? 0) + 1);
      degree.set(w, (degree.get(w) ?? 0) + p.length);
    }
  }
  const seen = new Map<string, { words: string[]; score: number }>();
  for (const p of phrases) {
    if (p.length > 3) continue;
    const key = p.join(' ');
    const score = p.reduce((sum, w) => sum + degree.get(w)! / freq.get(w)!, 0);
    const before = seen.get(key);
    if (!before || before.score < score) seen.set(key, { words: p, score });
  }
  return [...seen.values()].sort((a, b) => b.score - a.score);
}

// ----------------------------------------------------------------- topics --

const titleCase = (s: string) =>
  s.replace(/\b\p{L}/gu, (c) => c.toUpperCase());

/** The topics one message is about. */
export function topicsIn(text: string): TopicNote[] {
  const out = new Map<string, TopicNote>();
  const add = (n: TopicNote) => {
    const before = out.get(n.key);
    if (!before || before.weight < n.weight) out.set(n.key, n);
  };
  const lower = ` ${text.toLowerCase().replace(/\s+/g, ' ')} `;

  // People: a name after a family word ("cucu saya Aiman", "my grandson Aiman").
  const nameAfter = /\b([\p{L}]+)\s+(?:saya|aku|kami|my|our)?\s*([\p{Lu}][\p{Ll}]{2,})/gu;
  for (const m of text.matchAll(nameAfter)) {
    const family = root(m[1]);
    if (!familyWords.has(family) || stopWords.has(m[2].toLowerCase())) continue;
    add({ key: `person:${m[2].toLowerCase()}`, kind: 'person', label: `${m[2]} (${family})`, weight: 3 });
  }
  // People: family words on their own.
  for (const m of text.matchAll(wordRe)) {
    const r = root(m[0]);
    if (familyWords.has(r)) add({ key: `person:${r}`, kind: 'person', label: r, weight: 1 });
  }

  // Places: the list, then "di / ke / dari / in / to / from" + Capitalised words.
  for (const p of places) {
    if (lower.includes(` ${p} `) || lower.includes(` ${p},`) || lower.includes(` ${p}.`)) {
      add({ key: `place:${p}`, kind: 'place', label: titleCase(p), weight: 2 });
    }
  }
  const placeAfter = /\b(?:di|ke|dari|kat|in|to|from|at)\s+((?:[\p{Lu}][\p{Ll}]+)(?:\s+[\p{Lu}][\p{Ll}]+){0,2})/gu;
  for (const m of text.matchAll(placeAfter)) {
    const name = m[1];
    const key = name.toLowerCase();
    if (stopWords.has(key) || familyWords.has(root(key))) continue;
    add({ key: `place:${key}`, kind: 'place', label: name, weight: 2 });
  }

  // Themes: any word of a theme's list.
  const roots = new Set([...text.matchAll(wordRe)].map((m) => root(m[0])));
  for (const [theme, words] of Object.entries(themeWords) as [Theme, string[]][]) {
    const hits = words.filter((w) => roots.has(w));
    const strong = hits.filter((w) => !themeNeedsAll.has(w));
    if (strong.length > 0 || hits.length >= 2) {
      add({ key: `theme:${theme}`, kind: 'theme', label: theme, weight: 1 + strong.length });
    }
  }

  // Other phrases that stand out (RAKE), not already a person or place.
  const named = new Set([...out.keys()].map((k) => k.split(':')[1]));
  for (const p of rake(text)) {
    if (p.score < phraseMinScore || p.words.length < 2) continue;
    const key = p.words.join(' ');
    if (p.words.some((w) => named.has(w) || familyWords.has(w))) continue;
    add({ key: `phrase:${key}`, kind: 'phrase', label: key, weight: p.score });
  }

  return [...out.values()]
    .sort((a, b) => b.weight - a.weight || a.key.localeCompare(b.key))
    .slice(0, maxTopicsPerMessage)
    .map((n) => ({ ...n, weight: Math.max(1, Math.round(n.weight * 10) / 10) }));
}

// ----------------------------------------------------------------- events --

/** The life events one message mentions, one per type. */
export function eventsIn(text: string, now = new Date()): EventNote[] {
  const found = new Map<EventType, EventNote>();
  const thisYear = now.getUTCFullYear();
  for (const s of sentences(text)) {
    const lower = s.toLowerCase();
    for (const [type, re] of Object.entries(eventPatterns) as [EventType, RegExp][]) {
      if (found.has(type) || !re.test(lower)) continue;
      const years = [...s.matchAll(/\b(19[3-9]\d|20\d\d)\b/g)]
        .map((m) => Number(m[1])).filter((y) => y <= thisYear);
      const age = /\b(?:umur|usia|age|aged)\s+(\d{1,2})\b|\b(\d{1,2})\s+(?:tahun|years?\s+old)\b/i.exec(s);
      const ageValue = age ? Number(age[1] ?? age[2]) : null;
      found.set(type, {
        type,
        year: years[0] ?? null,
        age: ageValue !== null && ageValue >= 3 && ageValue <= 110 ? ageValue : null,
        quote: s.length <= quoteMax ? s : `${s.slice(0, quoteMax - 1).trimEnd()}…`,
      });
    }
  }
  return [...found.values()];
}

/** Everything noted from one message. */
export function notesFrom(text: string, now = new Date()) {
  return { topics: topicsIn(text), events: eventsIn(text, now) };
}

/** A note's score after [days] without being mentioned (halved every 30 days). */
export function decayed(score: number, days: number): number {
  return score * Math.pow(0.5, Math.max(0, days) / 30);
}
