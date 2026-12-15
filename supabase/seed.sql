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

-- Courses, lessons, quizzes and badges: supabase/seeds/learning.sql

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
