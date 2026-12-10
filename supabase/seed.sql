-- =============================================================================
-- Babushka! — Local development seed data. Applied by `supabase db reset`.
--
-- Demo accounts (local development ONLY — never use on a hosted project):
--   senior@demo.babushka.test     / babushka-demo-1   (Mak Siti, senior)
--   caregiver@demo.babushka.test  / babushka-demo-1   (Aminah, caregiver of Mak Siti)
--   admin@demo.babushka.test      / babushka-demo-1   (Admin)
--
-- Demo phone numbers (no SMS is sent; the code is always 123456, see
-- auth.sms.test_otp in config.jsonc):
--   012-000 0001  Mak Siti        012-000 0002  Aminah
--   012-000 0003 and 012-000 0004 are free for trying sign-up.
-- =============================================================================

-- ---------------------------------------------------------------- demo users --
do $$
declare
  v_users jsonb := '[
    {"id":"11111111-1111-4111-8111-111111111111","email":"senior@demo.babushka.test","phone":"60120000001","name":"Mak Siti","role":"senior","locale":"ms"},
    {"id":"22222222-2222-4222-8222-222222222222","email":"caregiver@demo.babushka.test","phone":"60120000002","name":"Aminah","role":"caregiver","locale":"en"},
    {"id":"33333333-3333-4333-8333-333333333333","email":"admin@demo.babushka.test","name":"Admin","role":"caregiver","locale":"en"}
  ]';
  u jsonb;
begin
  for u in select * from jsonb_array_elements(v_users) loop
    insert into auth.users (
      instance_id, id, aud, role, email, phone, phone_confirmed_at,
      encrypted_password, email_confirmed_at,
      raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
      confirmation_token, recovery_token, email_change_token_new, email_change
    ) values (
      '00000000-0000-0000-0000-000000000000', (u->>'id')::uuid, 'authenticated',
      'authenticated', u->>'email', u->>'phone',
      case when u ? 'phone' then now() end, extensions.crypt('babushka-demo-1', extensions.gen_salt('bf')),
      now(), '{"provider":"email","providers":["email"]}',
      jsonb_build_object('full_name', u->>'name', 'role', u->>'role', 'locale', u->>'locale'),
      now(), now(), '', '', '', ''
    );
    insert into auth.identities (
      id, user_id, provider_id, identity_data, provider, last_sign_in_at, created_at, updated_at
    ) values (
      gen_random_uuid(), (u->>'id')::uuid, u->>'id',
      jsonb_build_object('sub', u->>'id', 'email', u->>'email', 'email_verified', true),
      'email', now(), now(), now()
    );
  end loop;
end $$;

-- Admins cannot be created by sign-up; promote the demo admin directly.
update public.profiles set role = 'admin'
where id = '33333333-3333-4333-8333-333333333333';

update public.profiles
set emergency_contact = 'Aminah (daughter) +60198765432',
    date_of_birth = '1952-03-14', text_scale = 1.2
where id = '11111111-1111-4111-8111-111111111111';

insert into public.senior_caregivers
  (senior_id, caregiver_id, relationship, can_view_health, can_view_location, can_receive_alerts)
values ('11111111-1111-4111-8111-111111111111', '22222222-2222-4222-8222-222222222222',
        'Daughter', true, true, true);

insert into public.consents (user_id, consent_type, granted) values
  ('11111111-1111-4111-8111-111111111111', 'terms', true),
  ('11111111-1111-4111-8111-111111111111', 'health_sharing', true),
  ('11111111-1111-4111-8111-111111111111', 'location_sharing', true),
  ('22222222-2222-4222-8222-222222222222', 'terms', true);

-- -------------------------------------------------------------- demo health --
insert into public.medications (id, senior_id, name, dosage, instructions, colour, created_by) values
  ('a0000000-0000-4000-8000-000000000001', '11111111-1111-4111-8111-111111111111',
   'Metformin', '500 mg', 'Take with food', 'white', '22222222-2222-4222-8222-222222222222'),
  ('a0000000-0000-4000-8000-000000000002', '11111111-1111-4111-8111-111111111111',
   'Amlodipine', '5 mg', 'Once in the morning', 'pink', '22222222-2222-4222-8222-222222222222');

insert into public.medication_schedules (medication_id, time_of_day) values
  ('a0000000-0000-4000-8000-000000000001', '08:00'),
  ('a0000000-0000-4000-8000-000000000001', '20:00'),
  ('a0000000-0000-4000-8000-000000000002', '08:00');

insert into public.geofences (senior_id, name, latitude, longitude, radius_m, created_by) values
  ('11111111-1111-4111-8111-111111111111', 'Home', 5.3560, 100.3010, 200,
   '22222222-2222-4222-8222-222222222222'),
  ('11111111-1111-4111-8111-111111111111', 'Klinik Kesihatan', 5.3594, 100.2966, 150,
   '22222222-2222-4222-8222-222222222222');

-- ----------------------------------------------------------------- courses --
insert into public.courses (id, slug, category, difficulty, estimated_minutes, title, summary, icon, sort_order, is_published) values
('c0000000-0000-4000-8000-000000000001', 'device-basics', 'device_basics', 1, 15,
 '{"en":"Getting to know your phone","ms":"Mengenali telefon anda"}',
 '{"en":"Turn your phone on and off, find your way around the home screen, and adjust volume and brightness.","ms":"Hidup dan matikan telefon, gunakan skrin utama, dan laraskan kelantangan serta kecerahan."}',
 'smartphone', 1, true),
('c0000000-0000-4000-8000-000000000002', 'scam-safety', 'safety', 1, 20,
 '{"en":"Staying safe from scams","ms":"Selamat daripada penipuan"}',
 '{"en":"Spot scam calls and messages, protect your bank details, and know who to call for help.","ms":"Kenali panggilan dan mesej penipuan, lindungi maklumat bank, dan tahu siapa untuk dihubungi."}',
 'shield', 2, true),
('c0000000-0000-4000-8000-000000000003', 'whatsapp-basics', 'communication', 1, 15,
 '{"en":"WhatsApp and video calls","ms":"WhatsApp dan panggilan video"}',
 '{"en":"Send messages, voice notes and photos, and make a video call to your family.","ms":"Hantar mesej, nota suara dan gambar, serta buat panggilan video kepada keluarga."}',
 'chat', 3, true),
('c0000000-0000-4000-8000-000000000004', 'online-banking', 'finance', 2, 20,
 '{"en":"Online banking, safely","ms":"Perbankan dalam talian dengan selamat"}',
 '{"en":"Check your balance, pay a bill and use DuitNow QR without putting your savings at risk.","ms":"Semak baki, bayar bil dan gunakan DuitNow QR tanpa membahayakan simpanan anda."}',
 'account_balance', 4, true);

insert into public.lessons (id, course_id, position, title, body) values
-- Device basics
('d0000000-0000-4000-8000-000000000101', 'c0000000-0000-4000-8000-000000000001', 1,
 '{"en":"Turning your phone on and off","ms":"Menghidupkan dan mematikan telefon"}',
 '{"en":"The **power button** is usually on the right side of your phone.\n\n1. To turn the phone **on**, press and hold the power button for 3 seconds until the screen lights up.\n2. To turn it **off**, press and hold the power button, then tap **Power off**.\n3. To simply lock the screen, press the power button once.\n\nTip: Restarting your phone once a week keeps it running smoothly.","ms":"**Butang kuasa** biasanya di sebelah kanan telefon.\n\n1. Untuk **hidupkan** telefon, tekan dan tahan butang kuasa selama 3 saat sehingga skrin menyala.\n2. Untuk **matikan**, tekan dan tahan butang kuasa, kemudian tekan **Matikan kuasa**.\n3. Untuk mengunci skrin sahaja, tekan butang kuasa sekali.\n\nTip: Mulakan semula telefon seminggu sekali supaya ia berjalan lancar."}'),
('d0000000-0000-4000-8000-000000000102', 'c0000000-0000-4000-8000-000000000001', 2,
 '{"en":"The home screen","ms":"Skrin utama"}',
 '{"en":"The **home screen** is where your apps live. Each small picture is an **app**.\n\n- Tap an app **once** to open it.\n- Swipe **left or right** to see more apps.\n- The **home button** (or a swipe up from the bottom) always brings you back here.\n\nIf you feel lost, go back to the home screen and start again.","ms":"**Skrin utama** ialah tempat aplikasi anda. Setiap gambar kecil ialah **aplikasi**.\n\n- Tekan aplikasi **sekali** untuk membukanya.\n- Leret **ke kiri atau kanan** untuk melihat lebih banyak aplikasi.\n- **Butang utama** (atau leret ke atas dari bawah) sentiasa membawa anda kembali ke sini.\n\nJika anda keliru, kembali ke skrin utama dan mula semula."}'),
('d0000000-0000-4000-8000-000000000103', 'c0000000-0000-4000-8000-000000000001', 3,
 '{"en":"Volume and brightness","ms":"Kelantangan dan kecerahan"}',
 '{"en":"- The two buttons on the side change the **volume**: top for louder, bottom for softer.\n- Swipe **down from the top** of the screen to open quick settings. Slide the **sun** bar to make the screen brighter or dimmer.\n\nA brighter screen is easier to read but uses more battery.","ms":"- Dua butang di sisi menukar **kelantangan**: atas untuk lebih kuat, bawah untuk lebih perlahan.\n- Leret **ke bawah dari atas** skrin untuk membuka tetapan pantas. Gerakkan bar **matahari** untuk menjadikan skrin lebih terang atau malap.\n\nSkrin yang lebih terang lebih mudah dibaca tetapi menggunakan lebih banyak bateri."}'),
-- Scam safety
('d0000000-0000-4000-8000-000000000201', 'c0000000-0000-4000-8000-000000000002', 1,
 '{"en":"How scammers trick people","ms":"Cara penipu memperdaya orang"}',
 '{"en":"Scammers often pretend to be the **police, a bank, LHDN, a courier or a family member**. They try to make you **afraid or rushed**.\n\nWarning signs:\n- \"Your account will be frozen today!\"\n- \"You are involved in a crime — do not tell anyone.\"\n- \"Transfer your money to a safe account.\"\n- A prize or parcel you never asked for.\n\nReal police and banks **never** ask you to move money over the phone.","ms":"Penipu sering menyamar sebagai **polis, bank, LHDN, kurier atau ahli keluarga**. Mereka cuba membuat anda **takut atau tergesa-gesa**.\n\nTanda amaran:\n- \"Akaun anda akan dibekukan hari ini!\"\n- \"Anda terlibat dalam jenayah — jangan beritahu sesiapa.\"\n- \"Pindahkan wang anda ke akaun selamat.\"\n- Hadiah atau bungkusan yang anda tidak minta.\n\nPolis dan bank yang sebenar **tidak pernah** meminta anda memindahkan wang melalui telefon."}'),
('d0000000-0000-4000-8000-000000000202', 'c0000000-0000-4000-8000-000000000002', 2,
 '{"en":"Never share your TAC or OTP","ms":"Jangan kongsi TAC atau OTP"}',
 '{"en":"A **TAC** or **OTP** is a short number your bank sends by SMS. It works like a key to your money.\n\n- **Never** tell it to anyone — not even someone who says they are from the bank.\n- Do not click links in SMS messages that ask you to log in.\n- If you are unsure, **hang up** and call the number printed on the back of your bank card.","ms":"**TAC** atau **OTP** ialah nombor pendek yang dihantar bank melalui SMS. Ia seperti kunci kepada wang anda.\n\n- **Jangan sekali-kali** beritahu sesiapa — walaupun orang itu kata dia dari bank.\n- Jangan tekan pautan dalam SMS yang meminta anda log masuk.\n- Jika ragu-ragu, **letak telefon** dan hubungi nombor di belakang kad bank anda."}'),
('d0000000-0000-4000-8000-000000000203', 'c0000000-0000-4000-8000-000000000002', 3,
 '{"en":"What to do if it happens","ms":"Apa perlu dibuat jika berlaku"}',
 '{"en":"If you think you have been scammed, act **quickly**:\n\n1. Call the **National Scam Response Centre at 997** right away.\n2. Call your bank to block your account or card.\n3. Make a police report.\n4. Tell a family member you trust.\n\nBeing scammed is **not your fault**. Scammers are professionals.","ms":"Jika anda rasa telah ditipu, bertindak **segera**:\n\n1. Hubungi **Pusat Respons Scam Kebangsaan di 997** dengan segera.\n2. Hubungi bank anda untuk menyekat akaun atau kad.\n3. Buat laporan polis.\n4. Beritahu ahli keluarga yang anda percayai.\n\nDitipu **bukan salah anda**. Penipu adalah profesional."}'),
-- WhatsApp
('d0000000-0000-4000-8000-000000000301', 'c0000000-0000-4000-8000-000000000003', 1,
 '{"en":"Sending a message","ms":"Menghantar mesej"}',
 '{"en":"1. Open **WhatsApp** (the green app with a phone).\n2. Tap the name of the person you want to talk to.\n3. Tap the box at the bottom that says **Message** and type.\n4. Tap the **green arrow** to send.\n\nTwo **blue ticks** mean your message has been read.","ms":"1. Buka **WhatsApp** (aplikasi hijau dengan gambar telefon).\n2. Tekan nama orang yang anda mahu berbual.\n3. Tekan kotak di bawah yang bertulis **Mesej** dan taip.\n4. Tekan **anak panah hijau** untuk hantar.\n\nDua **tanda biru** bermaksud mesej anda telah dibaca."}'),
('d0000000-0000-4000-8000-000000000302', 'c0000000-0000-4000-8000-000000000003', 2,
 '{"en":"Making a video call","ms":"Membuat panggilan video"}',
 '{"en":"1. Open the chat with the person.\n2. Tap the **video camera** icon at the top.\n3. Hold the phone at arm''s length so they can see your face.\n4. Tap the **red button** to end the call.\n\nVideo calls use more internet data — use Wi-Fi at home if you can.","ms":"1. Buka sembang dengan orang itu.\n2. Tekan ikon **kamera video** di atas.\n3. Pegang telefon sejauh lengan supaya mereka dapat melihat wajah anda.\n4. Tekan **butang merah** untuk menamatkan panggilan.\n\nPanggilan video menggunakan lebih banyak data — gunakan Wi-Fi di rumah jika boleh."}'),
-- Online banking
('d0000000-0000-4000-8000-000000000401', 'c0000000-0000-4000-8000-000000000004', 1,
 '{"en":"Using your bank''s official app","ms":"Menggunakan aplikasi rasmi bank"}',
 '{"en":"- Only download your bank''s app from the **Play Store** or **App Store**.\n- Never install an app because someone sent you a link.\n- Set a PIN that is **not** your birthday.\n- Always **log out** when you finish.","ms":"- Muat turun aplikasi bank hanya dari **Play Store** atau **App Store**.\n- Jangan pasang aplikasi kerana seseorang menghantar pautan.\n- Tetapkan PIN yang **bukan** tarikh lahir anda.\n- Sentiasa **log keluar** selepas selesai."}'),
('d0000000-0000-4000-8000-000000000402', 'c0000000-0000-4000-8000-000000000004', 2,
 '{"en":"Paying with DuitNow QR","ms":"Membayar dengan DuitNow QR"}',
 '{"en":"1. Open your bank app and tap **Scan QR**.\n2. Point your camera at the shop''s **DuitNow QR** code.\n3. **Check the shop name** shown on your screen.\n4. Enter the amount and confirm.\n\nIf the name does not match the shop, **do not pay**.","ms":"1. Buka aplikasi bank dan tekan **Imbas QR**.\n2. Halakan kamera ke kod **DuitNow QR** kedai.\n3. **Semak nama kedai** yang dipaparkan.\n4. Masukkan jumlah dan sahkan.\n\nJika nama tidak sepadan dengan kedai, **jangan bayar**."}');

insert into public.quiz_questions (lesson_id, position, prompt, options, correct_index, explanation) values
('d0000000-0000-4000-8000-000000000101', 1,
 '{"en":"How do you turn your phone on?","ms":"Bagaimana untuk menghidupkan telefon?"}',
 '[{"en":"Tap the screen twice","ms":"Tekan skrin dua kali"},{"en":"Press and hold the power button","ms":"Tekan dan tahan butang kuasa"},{"en":"Press the volume button","ms":"Tekan butang kelantangan"}]',
 1, '{"en":"Hold the power button for about 3 seconds.","ms":"Tahan butang kuasa selama kira-kira 3 saat."}'),
('d0000000-0000-4000-8000-000000000201', 1,
 '{"en":"Someone calls saying they are police and you must transfer money to a safe account. What do you do?","ms":"Seseorang menelefon mengaku polis dan anda mesti memindahkan wang ke akaun selamat. Apa anda buat?"}',
 '[{"en":"Transfer the money quickly","ms":"Pindahkan wang dengan cepat"},{"en":"Hang up and call 997 or your family","ms":"Letak telefon dan hubungi 997 atau keluarga"},{"en":"Give them your IC number","ms":"Beri nombor IC anda"}]',
 1, '{"en":"Real police never ask you to move money. This is a scam.","ms":"Polis sebenar tidak pernah meminta anda memindahkan wang. Ini penipuan."}'),
('d0000000-0000-4000-8000-000000000202', 1,
 '{"en":"Who can you share your bank TAC with?","ms":"Dengan siapa anda boleh berkongsi TAC bank?"}',
 '[{"en":"The bank officer who calls you","ms":"Pegawai bank yang menelefon anda"},{"en":"Nobody","ms":"Tiada sesiapa"},{"en":"A courier delivering a parcel","ms":"Kurier yang menghantar bungkusan"}]',
 1, '{"en":"Your TAC is like a key. Never give it to anyone.","ms":"TAC anda seperti kunci. Jangan beri kepada sesiapa."}'),
('d0000000-0000-4000-8000-000000000402', 1,
 '{"en":"What should you check before paying with a QR code?","ms":"Apa yang perlu disemak sebelum membayar dengan kod QR?"}',
 '[{"en":"The shop name on your screen","ms":"Nama kedai di skrin anda"},{"en":"The colour of the QR code","ms":"Warna kod QR"},{"en":"Nothing, just pay","ms":"Tiada, terus bayar"}]',
 0, '{"en":"Make sure the name matches the shop you are paying.","ms":"Pastikan nama sepadan dengan kedai yang anda bayar."}');

-- -------------------------------------------------------- community channels --
insert into public.conversations (kind, topic, is_public, title, description, created_by) values
 ('channel', 'health-wellbeing', true,
  '{"en":"Health & wellbeing","ms":"Kesihatan & kesejahteraan"}',
  '{"en":"Share tips on staying active and healthy. No medical advice — ask your doctor.","ms":"Kongsi tip untuk kekal aktif dan sihat. Bukan nasihat perubatan — tanya doktor anda."}',
  '33333333-3333-4333-8333-333333333333'),
 ('channel', 'tech-tips', true,
  '{"en":"Phone & tech tips","ms":"Tip telefon & teknologi"}',
  '{"en":"Ask and answer questions about using your phone.","ms":"Tanya dan jawab soalan tentang penggunaan telefon."}',
  '33333333-3333-4333-8333-333333333333'),
 ('channel', 'hobbies-recipes', true,
  '{"en":"Hobbies & recipes","ms":"Hobi & resipi"}',
  '{"en":"Gardening, cooking, crafts and more.","ms":"Berkebun, memasak, kraf dan banyak lagi."}',
  '33333333-3333-4333-8333-333333333333'),
 ('channel', 'faith-community', true,
  '{"en":"Faith & community","ms":"Agama & komuniti"}',
  '{"en":"Community activities and gatherings. Please be respectful of all faiths.","ms":"Aktiviti dan perhimpunan komuniti. Sila hormati semua agama."}',
  '33333333-3333-4333-8333-333333333333');

insert into public.conversation_members (conversation_id, user_id, is_moderator)
select id, '33333333-3333-4333-8333-333333333333', true from public.conversations where kind = 'channel';
insert into public.conversation_members (conversation_id, user_id)
select id, '11111111-1111-4111-8111-111111111111' from public.conversations where topic in ('tech-tips', 'hobbies-recipes');
