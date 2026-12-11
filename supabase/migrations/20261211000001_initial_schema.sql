-- IELTS MASTER AI initial schema (Supabase / PostgreSQL)
-- Run with: supabase db push

create extension if not exists pgcrypto;

create table if not exists public.users (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  display_name text not null default 'Do‘st',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.courses (
  level_code text primary key,
  level_index smallint not null unique check (level_index between 0 and 6),
  title text not null,
  description text not null default '',
  estimated_hours integer not null default 0 check (estimated_hours >= 0),
  is_published boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.lessons (
  id text primary key,
  course_code text not null references public.courses(level_code) on delete cascade,
  title text not null,
  sort_order smallint not null,
  duration_minutes smallint not null default 10 check (duration_minutes > 0),
  content jsonb not null default '{}'::jsonb,
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  unique (course_code, sort_order)
);

create table if not exists public.vocabulary (
  id text primary key,
  english text not null,
  uzbek_translation text not null,
  pronunciation text not null default '',
  example text not null default '',
  synonyms text[] not null default '{}',
  antonyms text[] not null default '{}',
  level_code text not null references public.courses(level_code),
  created_at timestamptz not null default now()
);

create table if not exists public.exercises (
  id text primary key,
  lesson_id text references public.lessons(id) on delete set null,
  course_code text references public.courses(level_code) on delete set null,
  skill text not null check (skill in ('grammar', 'reading', 'listening', 'writing', 'speaking', 'vocabulary', 'final_exam')),
  exercise_type text not null,
  prompt text not null,
  content jsonb not null default '{}'::jsonb,
  points smallint not null default 1 check (points > 0),
  is_published boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.user_progress (
  user_id uuid primary key references auth.users(id) on delete cascade,
  current_level text not null default 'Pre-A1' references public.courses(level_code),
  unlocked_level smallint not null default 0 check (unlocked_level between 0 and 6),
  xp integer not null default 0 check (xp >= 0),
  streak_days integer not null default 0 check (streak_days >= 0),
  daily_goal_minutes smallint not null default 20 check (daily_goal_minutes between 10 and 90),
  completed_lessons text[] not null default '{}',
  updated_at timestamptz not null default now()
);

create table if not exists public.user_vocabulary (
  user_id uuid not null references auth.users(id) on delete cascade,
  word_id text not null references public.vocabulary(id) on delete cascade,
  repetitions integer not null default 0 check (repetitions >= 0),
  interval_days integer not null default 0 check (interval_days >= 0),
  next_review timestamptz,
  is_favorite boolean not null default false,
  mastered boolean not null default false,
  updated_at timestamptz not null default now(),
  primary key (user_id, word_id)
);

create table if not exists public.test_results (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  test_type text not null,
  score integer not null default 0 check (score >= 0),
  total integer not null check (total > 0),
  estimated_band numeric(2,1) check (estimated_band between 0 and 9),
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.speaking_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  prompt text not null,
  transcript text not null default '',
  feedback jsonb not null default '{}'::jsonb,
  estimated_band numeric(2,1) check (estimated_band between 0 and 9),
  created_at timestamptz not null default now()
);

create table if not exists public.writing_submissions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  task_type text not null,
  prompt text not null,
  response_text text not null,
  feedback jsonb not null default '{}'::jsonb,
  estimated_band numeric(2,1) check (estimated_band between 0 and 9),
  created_at timestamptz not null default now()
);

create table if not exists public.achievements (
  id text primary key,
  title text not null,
  description text not null,
  icon text not null default 'star',
  requirement jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.user_achievements (
  user_id uuid not null references auth.users(id) on delete cascade,
  achievement_id text not null references public.achievements(id) on delete cascade,
  unlocked_at timestamptz not null default now(),
  primary key (user_id, achievement_id)
);

create table if not exists public.daily_streaks (
  user_id uuid not null references auth.users(id) on delete cascade,
  activity_date date not null default current_date,
  minutes_studied smallint not null default 0 check (minutes_studied >= 0),
  xp_earned integer not null default 0 check (xp_earned >= 0),
  created_at timestamptz not null default now(),
  primary key (user_id, activity_date)
);

-- Public display is opt-in and intentionally omits auth user IDs and email.
create table if not exists public.leaderboard_entries (
  user_id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default 'Learner',
  xp integer not null default 0 check (xp >= 0),
  level_code text not null default 'Pre-A1' references public.courses(level_code),
  opted_in boolean not null default false,
  updated_at timestamptz not null default now()
);

create or replace view public.leaderboard
with (security_barrier = true)
as
  select display_name, xp, level_code, updated_at
  from public.leaderboard_entries
  where opted_in = true;

create index if not exists lessons_course_order_idx on public.lessons(course_code, sort_order);
create index if not exists vocabulary_level_idx on public.vocabulary(level_code);
create index if not exists exercises_skill_idx on public.exercises(skill, is_published);
create index if not exists test_results_user_created_idx on public.test_results(user_id, created_at desc);
create index if not exists writing_submissions_user_created_idx on public.writing_submissions(user_id, created_at desc);
create index if not exists speaking_sessions_user_created_idx on public.speaking_sessions(user_id, created_at desc);
create index if not exists user_vocabulary_due_idx on public.user_vocabulary(user_id, next_review);

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.users (id, email, display_name)
  values (
    new.id,
    new.email,
    coalesce(nullif(new.raw_user_meta_data ->> 'display_name', ''), 'Do‘st')
  )
  on conflict (id) do update
    set email = excluded.email,
        updated_at = now();

  insert into public.user_progress (user_id)
  values (new.id)
  on conflict (user_id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();

-- Content is readable without an account. Personal learning data is private per user.
alter table public.users enable row level security;
alter table public.courses enable row level security;
alter table public.lessons enable row level security;
alter table public.vocabulary enable row level security;
alter table public.exercises enable row level security;
alter table public.user_progress enable row level security;
alter table public.user_vocabulary enable row level security;
alter table public.test_results enable row level security;
alter table public.speaking_sessions enable row level security;
alter table public.writing_submissions enable row level security;
alter table public.achievements enable row level security;
alter table public.user_achievements enable row level security;
alter table public.daily_streaks enable row level security;
alter table public.leaderboard_entries enable row level security;

drop policy if exists "Public can read published courses" on public.courses;
create policy "Public can read published courses" on public.courses for select using (is_published);
drop policy if exists "Public can read published lessons" on public.lessons;
create policy "Public can read published lessons" on public.lessons for select using (is_published);
drop policy if exists "Public can read vocabulary" on public.vocabulary;
create policy "Public can read vocabulary" on public.vocabulary for select using (true);
drop policy if exists "Public can read published exercises" on public.exercises;
create policy "Public can read published exercises" on public.exercises for select using (is_published);
drop policy if exists "Public can read achievements" on public.achievements;
create policy "Public can read achievements" on public.achievements for select using (true);

drop policy if exists "Users can read own profile" on public.users;
create policy "Users can read own profile" on public.users for select to authenticated using (auth.uid() = id);
drop policy if exists "Users can update own profile" on public.users;
create policy "Users can update own profile" on public.users for update to authenticated using (auth.uid() = id) with check (auth.uid() = id);

drop policy if exists "Users can read own progress" on public.user_progress;
create policy "Users can read own progress" on public.user_progress for select to authenticated using (auth.uid() = user_id);
drop policy if exists "Users can insert own progress" on public.user_progress;
create policy "Users can insert own progress" on public.user_progress for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "Users can update own progress" on public.user_progress;
create policy "Users can update own progress" on public.user_progress for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "Users can read own vocabulary progress" on public.user_vocabulary;
create policy "Users can read own vocabulary progress" on public.user_vocabulary for select to authenticated using (auth.uid() = user_id);
drop policy if exists "Users can insert own vocabulary progress" on public.user_vocabulary;
create policy "Users can insert own vocabulary progress" on public.user_vocabulary for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "Users can update own vocabulary progress" on public.user_vocabulary;
create policy "Users can update own vocabulary progress" on public.user_vocabulary for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "Users can read own test results" on public.test_results;
create policy "Users can read own test results" on public.test_results for select to authenticated using (auth.uid() = user_id);
drop policy if exists "Users can insert own test results" on public.test_results;
create policy "Users can insert own test results" on public.test_results for insert to authenticated with check (auth.uid() = user_id);

drop policy if exists "Users can read own speaking sessions" on public.speaking_sessions;
create policy "Users can read own speaking sessions" on public.speaking_sessions for select to authenticated using (auth.uid() = user_id);
drop policy if exists "Users can insert own speaking sessions" on public.speaking_sessions;
create policy "Users can insert own speaking sessions" on public.speaking_sessions for insert to authenticated with check (auth.uid() = user_id);

drop policy if exists "Users can read own writing submissions" on public.writing_submissions;
create policy "Users can read own writing submissions" on public.writing_submissions for select to authenticated using (auth.uid() = user_id);
drop policy if exists "Users can insert own writing submissions" on public.writing_submissions;
create policy "Users can insert own writing submissions" on public.writing_submissions for insert to authenticated with check (auth.uid() = user_id);

drop policy if exists "Users can read own achievements" on public.user_achievements;
create policy "Users can read own achievements" on public.user_achievements for select to authenticated using (auth.uid() = user_id);
drop policy if exists "Users can insert own achievements" on public.user_achievements;
create policy "Users can insert own achievements" on public.user_achievements for insert to authenticated with check (auth.uid() = user_id);

drop policy if exists "Users can read own daily streaks" on public.daily_streaks;
create policy "Users can read own daily streaks" on public.daily_streaks for select to authenticated using (auth.uid() = user_id);
drop policy if exists "Users can insert own daily streaks" on public.daily_streaks;
create policy "Users can insert own daily streaks" on public.daily_streaks for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "Users can update own daily streaks" on public.daily_streaks;
create policy "Users can update own daily streaks" on public.daily_streaks for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "Users can read own leaderboard preference" on public.leaderboard_entries;
create policy "Users can read own leaderboard preference" on public.leaderboard_entries for select to authenticated using (auth.uid() = user_id);
drop policy if exists "Users can insert own leaderboard preference" on public.leaderboard_entries;
create policy "Users can insert own leaderboard preference" on public.leaderboard_entries for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "Users can update own leaderboard preference" on public.leaderboard_entries;
create policy "Users can update own leaderboard preference" on public.leaderboard_entries for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

grant select on public.courses, public.lessons, public.vocabulary, public.exercises, public.achievements to anon, authenticated;
grant select on public.leaderboard to anon, authenticated;
grant select, update on public.users to authenticated;
grant select, insert, update on public.user_progress, public.user_vocabulary, public.daily_streaks, public.leaderboard_entries to authenticated;
grant select, insert on public.test_results, public.speaking_sessions, public.writing_submissions, public.user_achievements to authenticated;

insert into public.courses (level_code, level_index, title, description, estimated_hours) values
  ('Pre-A1', 0, 'Mutlaqo boshlang‘ich', 'Alifbo, salomlashish va kundalik eng sodda iboralar.', 24),
  ('A1', 1, 'Beginner', 'O‘zingiz, oilangiz va kundalik hayot haqida gapiring.', 55),
  ('A2', 2, 'Elementary', 'O‘tgan voqealar, reja va oddiy taqqoslashlar.', 75),
  ('B1', 3, 'Intermediate', 'Tajriba, kelajak rejalari va fikr bildirish.', 105),
  ('B2', 4, 'Upper Intermediate', 'Murakkab grammatika, argument va akademik lug‘at.', 140),
  ('C1', 5, 'Advanced', 'Murakkab argument, ehtiyotkor da’vo va uslub tanlash.', 170),
  ('C2', 6, 'Proficiency', 'Registr, idiomatiklik va murakkab matnlarni tahlil qilish.', 200)
on conflict (level_code) do update set
  level_index = excluded.level_index,
  title = excluded.title,
  description = excluded.description,
  estimated_hours = excluded.estimated_hours,
  is_published = true;

insert into public.lessons (id, course_code, title, sort_order, duration_minutes, content) values
  ('pre-a1-greetings', 'Pre-A1', 'Salomlashish va tanishish', 1, 8, '{"focus":"Salom aytish va ismingizni tanishtirish","body":"Ingliz tilida suhbatni salomlashishdan boshlang. Rasmiyroq vaziyatda Good morning deyiladi. Yangi tanishgan insoningizga Nice to meet you deb javob bering.","examples":["Hello! — Salom!","My name is Aziza.","Nice to meet you."],"question":"My name is Ali."}'::jsonb),
  ('pre-a1-classroom', 'Pre-A1', 'Sinfdagi oddiy iboralar', 2, 7, '{"focus":"Muloyim so‘zlarni ishlatish","body":"Please iltimosni muloyim qiladi. Yordam olganda Thank you, xatoni tan olganda Sorry deyiladi.","examples":["Please repeat.","Thank you for your help.","I am sorry."],"question":"Yordam olgandan keyin Thank you deyiladi."}'::jsonb),
  ('a1-be', 'A1', 'To be: am, is, are', 1, 10, '{"focus":"Hozirgi zamonda to be fe’li","body":"I am, you/we/they are, he/she/it is. Inkor gapda not, savolda am/is/are egadan oldin keladi.","examples":["I am a student.","She is not at home.","Are they ready?"],"question":"My friends are at school."}'::jsonb),
  ('a1-present-simple', 'A1', 'Present Simple: odatlar', 2, 11, '{"focus":"Odatlar va takrorlanadigan ishlar","body":"Present Simple odatlar va umumiy haqiqatlar uchun. He/she/it bilan fe’lga -s qo‘shiladi. Savol uchun do/does ishlatiladi.","examples":["I read every evening.","He works in a bank.","Do you speak English?"],"question":"My sister studies English."}'::jsonb),
  ('a2-past-simple', 'A2', 'Past Simple', 1, 12, '{"focus":"Tugagan o‘tgan voqealar","body":"Past Simple aniq o‘tgan vaqtda tugagan ishlar uchun. Did bilan savol va inkor tuziladi.","examples":["We visited the museum last Sunday.","She went home at six.","Did you enjoy the film?"],"question":"I finished my homework yesterday."}'::jsonb),
  ('a2-comparatives', 'A2', 'Taqqoslash: bigger, more useful', 2, 9, '{"focus":"Comparative adjectives","body":"Qisqa sifatlarda -er, uzunroq sifatlarda more ishlatiladi. Taqqoslashdan keyin than keladi.","examples":["This road is wider than the old one.","The train is more comfortable.","Today is better than yesterday."],"question":"This exercise is easier."}'::jsonb),
  ('b1-present-perfect', 'B1', 'Present Perfect va tajriba', 1, 12, '{"focus":"Hozir bilan bog‘liq o‘tgan tajriba","body":"Present Perfect have/has + past participle bilan tuziladi. Aniq tugagan vaqt aytilsa Past Simple tanlanadi.","examples":["I have visited Samarkand twice.","Have you ever tried Korean food?","We went there in 2024."],"question":"Have you ever run a marathon?"}'::jsonb),
  ('b1-first-conditional', 'B1', 'First Conditional', 2, 10, '{"focus":"If + Present Simple, will + fe’l","body":"Kelajakda ro‘y berishi mumkin bo‘lgan natija: if qismida Present Simple, natijada will + fe’l.","examples":["If it rains, we will stay at home.","You will improve if you practise.","If I finish early, I will call."],"question":"If she leaves early, we will catch the bus."}'::jsonb),
  ('b2-passive', 'B2', 'Passive Voice', 1, 13, '{"focus":"be + past participle","body":"Passive Voice da ishni kim bajarganidan ko‘ra obyekt yoki natija muhim bo‘ladi. Zamon be yordamchi fe’lida ko‘rsatiladi.","examples":["The report was published in May.","English is spoken in many countries.","The results will be announced tomorrow."],"question":"The new library was built last year."}'::jsonb),
  ('b2-linking-ideas', 'B2', 'Argumentlarni bog‘lash', 2, 11, '{"focus":"Coherence va mantiqiy bog‘lanish","body":"Although qarama-qarshilikni, therefore natijani, moreover qo‘shimcha fikrni bildiradi.","examples":["Although the journey was long, we enjoyed it.","The result is limited; therefore, more research is needed.","Moreover, public transport can reduce congestion."],"question":"Although qarama-qarshi fikrni kiritadi."}'::jsonb),
  ('c1-hedging', 'C1', 'Hedging: da’voni ehtiyotkor ifodalash', 1, 13, '{"focus":"Akademik fikrni muvozanatli ifodalash","body":"Akademik yozuvda may, appears to va is likely to kabi ifodalar xulosani dalil kuchiga moslaydi.","examples":["The findings suggest that sleep affects concentration.","This approach may be more cost-effective.","It appears that access has improved."],"question":"The results suggest that the method may help."}'::jsonb),
  ('c1-inversion', 'C1', 'Inversion: urg‘u va rasmiy uslub', 2, 14, '{"focus":"Cheklovchi iboralardan keyingi inversiya","body":"Never, rarely yoki not only gap boshida kelganda yordamchi fe’l egadan oldinga o‘tadi.","examples":["Never have I seen such a rapid change.","Rarely does the report mention cost.","Not only did she analyse the data, but she also presented it."],"question":"Rarely has the team failed."}'::jsonb),
  ('c2-register', 'C2', 'Registr va auditoriyani hisobga olish', 1, 13, '{"focus":"Vaziyatga mos ohang tanlash","body":"Bir xil ma’no turli auditoriyada turlicha ifodalanadi. Murakkablikdan ko‘ra mos va aniq tanlov muhim.","examples":["We would appreciate your response by Friday.","Please reply by Friday.","Could you get back to me by Friday?"],"question":"Could you please forward the document at your convenience?"}'::jsonb),
  ('c2-collocations', 'C2', 'Tabiiy collocation va aniqlik', 2, 12, '{"focus":"So‘zlarni tabiiy birikmalarda ishlatish","body":"Conduct research, draw a distinction va reach a conclusion kabi birikmalarni tayyor qolip sifatida o‘rganing.","examples":["The team conducted extensive research.","Draw a clear distinction between the groups.","Reach a cautious conclusion."],"question":"conduct research"}'::jsonb)
on conflict (id) do update set
  course_code = excluded.course_code,
  title = excluded.title,
  sort_order = excluded.sort_order,
  duration_minutes = excluded.duration_minutes,
  content = excluded.content,
  is_published = true;

insert into public.vocabulary (id, english, uzbek_translation, pronunciation, example, synonyms, antonyms, level_code) values
  ('v-hello', 'greet', 'salomlashmoq', '/ɡriːt/', 'She greeted the visitors with a smile.', array['welcome'], array['ignore'], 'Pre-A1'),
  ('v-ready', 'ready', 'tayyor', '/ˈredi/', 'Are you ready for the lesson?', array['prepared'], array['unprepared'], 'Pre-A1'),
  ('v-practise', 'practise', 'mashq qilmoq', '/ˈpræktɪs/', 'I practise speaking for ten minutes a day.', array['rehearse'], '{}', 'A1'),
  ('v-usually', 'usually', 'odatda', '/ˈjuːʒuəli/', 'We usually have breakfast at home.', array['normally'], array['rarely'], 'A1'),
  ('v-improve', 'improve', 'yaxshilamoq', '/ɪmˈpruːv/', 'Reading daily can improve your vocabulary.', array['develop'], array['worsen'], 'A2'),
  ('v-journey', 'journey', 'safar', '/ˈdʒɜːni/', 'The train journey took two hours.', array['trip'], '{}', 'A2'),
  ('v-achieve', 'achieve', 'erishmoq', '/əˈtʃiːv/', 'She achieved her goal through consistent practice.', array['attain'], array['fail'], 'B1'),
  ('v-evidence', 'evidence', 'dalil', '/ˈevɪdəns/', 'The report presents evidence from three studies.', array['proof'], '{}', 'B2'),
  ('v-reliable', 'reliable', 'ishonchli', '/rɪˈlaɪəbl/', 'Choose a reliable source for your research.', array['dependable'], array['unreliable'], 'B2'),
  ('v-moreover', 'moreover', 'bundan tashqari', '/mɔːrˈəʊvə/', 'Moreover, the proposal is affordable.', array['furthermore'], '{}', 'B2'),
  ('v-likely', 'likely', 'ehtimol', '/ˈlaɪkli/', 'The change is likely to affect commuters.', array['probable'], array['unlikely'], 'C1'),
  ('v-nuance', 'nuance', 'nozik ma’no farqi', '/ˈnjuːɑːns/', 'A good translation preserves the nuance of the phrase.', array['subtlety'], '{}', 'C2'),
  ('v-concise', 'concise', 'qisqa va lo‘nda', '/kənˈsaɪs/', 'Keep your introduction concise and relevant.', array['succinct'], array['wordy'], 'C2'),
  ('v-cautious', 'cautious', 'ehtiyotkor', '/ˈkɔːʃəs/', 'The researcher reached a cautious conclusion.', array['careful'], array['reckless'], 'C1'),
  ('v-traffic', 'congestion', 'tirbandlik', '/kənˈdʒestʃən/', 'The new route may reduce traffic congestion.', array['crowding'], '{}', 'B2'),
  ('v-approach', 'approach', 'yondashuv', '/əˈprəʊtʃ/', 'We need a practical approach to the problem.', array['method'], '{}', 'B1'),
  ('v-benefit', 'benefit', 'foyda', '/ˈbenɪfɪt/', 'One benefit of cycling is better health.', array['advantage'], array['drawback'], 'A2'),
  ('v-environment', 'environment', 'atrof-muhit', '/ɪnˈvaɪrənmənt/', 'The city is investing in a cleaner environment.', array['surroundings'], '{}', 'A2'),
  ('v-suggest', 'suggest', 'ko‘rsatmoq / taklif qilmoq', '/səˈdʒest/', 'The results suggest a link between sleep and focus.', array['indicate'], '{}', 'C1'),
  ('v-resource', 'resource', 'resurs / manba', '/rɪˈsɔːs/', 'The library is a valuable learning resource.', array['asset'], '{}', 'B1')
on conflict (id) do update set
  english = excluded.english,
  uzbek_translation = excluded.uzbek_translation,
  pronunciation = excluded.pronunciation,
  example = excluded.example,
  synonyms = excluded.synonyms,
  antonyms = excluded.antonyms,
  level_code = excluded.level_code;

insert into public.exercises (id, course_code, skill, exercise_type, prompt, content) values
  ('read-rooftops-tfng', null, 'reading', 'true_false_not_given', 'Rooftop gardens can provide some fresh food for nearby families.', '{"passage":"small gardens above the city","options":["True","False","Not Given"],"correct_index":0,"explanation":"Matnda yangi ko‘kat va sabzavotlar mahalliy oilalarga berilishi aytilgan."}'::jsonb),
  ('read-rooftops-choice', null, 'reading', 'multiple_choice', 'What is one challenge for garden organisers?', '{"options":["Finding permission and a reliable water supply","Training professional farmers","Selling produce overseas"],"correct_index":0}'::jsonb),
  ('read-rooftops-completion', null, 'reading', 'sentence_completion', 'Some projects collect ___ to reduce pressure on public systems.', '{"options":["rainwater","electricity","soil"],"correct_index":0}'::jsonb),
  ('read-rooftops-heading', null, 'reading', 'matching_headings', 'Choose a heading for the whole passage.', '{"options":["Rooftop gardens: benefits and limits","How to build a skyscraper","The history of imported vegetables"],"correct_index":0}'::jsonb),
  ('read-library-truefalse', null, 'reading', 'true_false_not_given', 'The library will stay open until 8 p.m. every weekday.', '{"passage":"Riverside Community Library notice","options":["True","False","Not Given"],"correct_index":1}'::jsonb),
  ('read-library-volunteer', null, 'reading', 'multiple_choice', 'What must a new volunteer do before their first shift?', '{"options":["Attend a short induction","Join the Saturday reading club","Reserve a study room"],"correct_index":0}'::jsonb),
  ('read-library-completion', null, 'reading', 'sentence_completion', 'A study room can be reserved for up to ___ hours.', '{"options":["one","two","three"],"correct_index":1}'::jsonb),
  ('read-library-heading', null, 'reading', 'matching_headings', 'Choose a heading for the library notice.', '{"options":["Library hours and volunteer information","A guide to buying books","The history of Riverside town"],"correct_index":0}'::jsonb),
  ('listen-garden-choice', null, 'listening', 'multiple_choice', 'Which day is the next community garden meeting?', '{"audio_script":"Good morning. This is a message for the community garden group. Our next meeting is on Thursday, the eighteenth of June, at half past six. Please meet at the north entrance of Riverside Library. Bring a notebook and a reusable water bottle. If you cannot attend, email Sam before Tuesday.","options":["Tuesday","Thursday","Saturday"],"correct_index":1}'::jsonb),
  ('listen-garden-form', null, 'listening', 'form_completion', 'What time is the meeting?', '{"options":["6:00","6:30","7:30"],"correct_index":1}'::jsonb),
  ('listen-garden-map', null, 'listening', 'map_labelling', 'Where should the group meet?', '{"options":["North entrance","South entrance","Main car park"],"correct_index":0}'::jsonb),
  ('listen-garden-note', null, 'listening', 'note_completion', 'What should members bring?', '{"options":["A notebook and water bottle","A camera and a map","A laptop and a coat"],"correct_index":0}'::jsonb),
  ('writing-task2-online-learning', null, 'writing', 'essay', 'Some people believe online learning is more effective than classroom study. Discuss your view.', '{"task":"IELTS Writing Task 2","minimum_words":250,"criteria":["task_response","coherence_cohesion","lexical_resource","grammar_range_accuracy"]}'::jsonb),
  ('speaking-part1-free-time', null, 'speaking', 'speaking_prompt', 'What do you enjoy doing in your free time?', '{"part":1,"follow_up":"How often do you do it?"}'::jsonb)
on conflict (id) do update set
  course_code = excluded.course_code,
  skill = excluded.skill,
  exercise_type = excluded.exercise_type,
  prompt = excluded.prompt,
  content = excluded.content,
  is_published = true;

insert into public.achievements (id, title, description, icon, requirement) values
  ('first-lesson', 'Birinchi qadam', 'Birinchi darsni yakunlang.', 'rocket', '{"completed_lessons":1}'::jsonb),
  ('three-day-streak', 'Muntazamlik', 'Ketma-ket 3 kun o‘qing.', 'fire', '{"streak_days":3}'::jsonb),
  ('word-master', 'So‘z ustasi', '10 ta so‘zni mustahkamlang.', 'style', '{"mastered_words":10}'::jsonb),
  ('level-up', 'Yangi bosqich', 'Daraja yakuniy imtihonidan o‘ting.', 'school', '{"passed_level_exam":true}'::jsonb)
on conflict (id) do update set title = excluded.title, description = excluded.description, icon = excluded.icon, requirement = excluded.requirement;
