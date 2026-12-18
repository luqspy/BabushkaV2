// Run with: node --test supabase/functions/ai/notes.test.ts   (Node 22.18+)
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { decayed, eventsIn, type EventType, notesFrom, quoteMax, rake, root, topicsIn } from './notes.ts';

const now = new Date('2026-12-15T00:00:00Z');

test('Malay and English words are cut to a root only when the root is known', () => {
  assert.equal(root('memasak'), 'masak');
  assert.equal(root('perkahwinan'), 'kahwin');
  assert.equal(root('cucunya'), 'cucu');
  assert.equal(root('bekerja'), 'kerja');
  assert.equal(root('menanam'), 'tanam');
  assert.equal(root('cooking'), 'cooking');
  assert.equal(root('flowers'), 'flower');
  // Unknown words are left alone, not mangled.
  assert.equal(root('mengkuang'), 'mengkuang');
  assert.equal(root('Aiman'), 'aiman');
});

test('RAKE: stop words split phrases; longer phrases score higher', () => {
  const p = rake('Saya suka masak rendang daging untuk keluarga');
  assert.deepEqual(p[0].words, ['masak', 'rendang', 'daging']);
  assert.ok(p[0].score > p[p.length - 1].score);
});

test('topics: people, places and themes from one message', () => {
  const keys = topicsIn('Cucu saya Aiman tinggal di Johor Bahru. Dia suka rendang saya.').map((t) => t.key);
  assert.ok(keys.includes('person:aiman'), keys.join());
  assert.ok(keys.includes('place:johor bahru'), keys.join());
  assert.ok(keys.includes('theme:cooking'), keys.join());
});

test('topics: a name after a family word keeps the family word in the label', () => {
  const aiman = topicsIn('My grandson Aiman called me today').find((t) => t.key === 'person:aiman');
  assert.equal(aiman?.label, 'Aiman (grandson)');
});

test('topics: at most six per message, each weighing at least 1', () => {
  const t = topicsIn('Dulu saya kerja di kilang getah di Muar, masak untuk suami, solat di surau, tanam bunga, naik keretapi ke Ipoh dan menyanyi lagu keroncong');
  assert.ok(t.length <= 6);
  assert.ok(t.every((n) => n.weight >= 1));
});

test('topics: small talk gives nothing', () => {
  assert.deepEqual(topicsIn('Ok, terima kasih.'), []);
  assert.deepEqual(topicsIn('Yes I am fine thank you'), []);
});

test('events: year and age are attached from the same sentence only', () => {
  const [e] = eventsIn('Saya kahwin pada tahun 1968 masa umur 19. Kami pindah kemudian.', now);
  assert.equal(e.type, 'marriage');
  assert.equal(e.year, 1968);
  assert.equal(e.age, 19);
  const moved = eventsIn('Saya kahwin pada tahun 1968. Kami pindah kemudian.', now).find((x) => x.type === 'moved');
  assert.equal(moved?.year, null);
});

test('events: future years and silly ages are ignored; quotes are short', () => {
  const [e] = eventsIn(`I retired in 2099 at age 200 ${'and then '.repeat(30)}`, now);
  assert.equal(e.year, null);
  assert.equal(e.age, null);
  assert.ok(e.quote.length <= quoteMax);
});

test('scores halve every 30 days', () => {
  assert.equal(decayed(8, 0), 8);
  assert.equal(decayed(8, 30), 4);
  assert.equal(decayed(8, 60), 2);
  assert.equal(decayed(8, -5), 8);
});

// ---------------------------------------------------------------------------
// Labelled test set. These sentences were written for testing (not taken from
// any real person) and each is labelled by hand with the life events it
// mentions. The report gives recall and precision on this set only.
const labelled: [string, EventType[]][] = [
  ['Saya kahwin dengan arwah suami pada tahun 1965.', ['marriage', 'loss']],
  ['Kami bernikah di kampung, majlis besar sangat.', ['marriage']],
  ['I got married in 1970 in Ipoh.', ['marriage']],
  ['Our wedding was small but happy.', ['marriage']],
  ['Anak sulung saya lahir tahun 1967 di hospital Muar.', ['birth']],
  ['My first child was born when I was 22 years old.', ['birth']],
  ['Saya bersalin anak kedua di rumah.', ['birth']],
  ['Kami pindah ke Kuala Lumpur pada 1975.', ['moved']],
  ['We moved to Penang after the war.', ['moved']],
  ['Ayah merantau ke Singapura cari kerja.', ['moved']],
  ['Saya mula kerja di kilang getah masa umur 16.', ['work']],
  ['My first job was at a sundry shop in Klang.', ['work']],
  ['Dulu saya bekerja di pejabat pos selama 30 tahun.', ['work']],
  ['I worked as a nurse for many years.', ['work']],
  ['Saya pencen tahun 2005.', ['retired']],
  ['After I retired I started gardening.', ['retired']],
  ['Suami bersara dari tentera pada 1990.', ['retired']],
  ['Saya masuk sekolah rendah tahun 1952.', ['school']],
  ['I finished school when I was fifteen.', ['school']],
  ['Kami habis sekolah, terus kerja di sawah.', ['school']],
  ['Ibu saya meninggal dunia tahun 1980.', ['loss']],
  ['My husband passed away five years ago.', ['loss']],
  ['Arwah ayah pergi buat selamanya masa saya kecil.', ['loss']],
  ['Hari Raya dulu meriah, kami buat ketupat sendiri.', ['festival']],
  ['Every Deepavali we made murukku together.', ['festival']],
  ['Chinese New Year was the best time of the year.', ['festival']],
  ['Masa Tahun Baru Cina kami dapat angpau.', ['festival']],
  ['Saya kahwin, kemudian kami pindah ke Johor.', ['marriage', 'moved']],
  ['I left school and got a job in a factory.', ['school', 'work']],
  ['Selepas pencen, kami pindah balik ke kampung.', ['retired', 'moved']],
  // Sentences with no life event (should give none).
  ['Hari ini saya rasa penat sikit.', []],
  ['Saya suka masak rendang.', []],
  ['The weather is hot today.', []],
  ['Cucu saya suka main bola.', []],
  ['I like listening to the radio in the morning.', []],
  ['Pagi tadi saya pergi pasar.', []],
  ['My knee hurts when it rains.', []],
  ['Kami makan nasi lemak tadi.', []],
  ['She called me yesterday.', []],
  ['Saya tengok televisyen dengan suami.', []],
];

test('labelled set: life events found (recall) and correct (precision) at least 80%', () => {
  let truePos = 0;
  let falsePos = 0;
  let falseNeg = 0;
  const misses: string[] = [];
  for (const [sentence, expected] of labelled) {
    const got = new Set(eventsIn(sentence, now).map((e) => e.type));
    for (const t of expected) {
      if (got.has(t)) truePos++;
      else {
        falseNeg++;
        misses.push(`missed ${t}: ${sentence}`);
      }
    }
    for (const t of got) {
      if (!expected.includes(t)) {
        falsePos++;
        misses.push(`extra ${t}: ${sentence}`);
      }
    }
  }
  const recall = truePos / (truePos + falseNeg);
  const precision = truePos / (truePos + falsePos);
  console.log(`events: ${labelled.length} sentences, ${truePos + falseNeg} labelled events, ` +
    `recall ${(recall * 100).toFixed(1)}%, precision ${(precision * 100).toFixed(1)}%`);
  for (const m of misses) console.log(`  ${m}`);
  assert.ok(recall >= 0.8, `recall ${recall}`);
  assert.ok(precision >= 0.8, `precision ${precision}`);
});

test('notesFrom gives topics and events together', () => {
  const n = notesFrom('Saya kahwin di Melaka tahun 1966.', now);
  assert.ok(n.topics.some((t) => t.key === 'place:melaka'));
  assert.equal(n.events[0].type, 'marriage');
});
