-- 365-Gruppenchallenge: Supabase-Setup
-- Im Supabase SQL Editor vollständig ausführen.
-- Danach unter Authentication > Users dein Konto registrieren und mit dem
-- unten beschriebenen SQL-Befehl zur Admin-Rolle hochstufen.

create extension if not exists pgcrypto;

create table if not exists public.app_settings (
  id integer primary key default 1 check (id = 1),
  start_date date not null default date '2027-01-01',
  updated_at timestamptz not null default now()
);
insert into public.app_settings (id, start_date) values (1, date '2027-01-01')
on conflict (id) do nothing;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  nickname text not null check (char_length(nickname) between 1 and 32),
  role text not null default 'member' check (role in ('admin','member')),
  difficulty smallint not null default 0 check (difficulty between 0 and 3),
  created_at timestamptz not null default now()
);

create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles(id, nickname)
  values (new.id, coalesce(nullif(new.raw_user_meta_data->>'nickname',''), split_part(new.email,'@',1)))
  on conflict (id) do nothing;
  return new;
end; $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();

create table if not exists public.daily_entries (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  day_num integer not null check (day_num between 1 and 365),
  status text not null check (status in ('done','rest','missed')),
  reps integer not null default 0 check (reps between 0 and 10000),
  updated_at timestamptz not null default now(),
  unique(user_id, day_num)
);

create table if not exists public.penalty_tickets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  day_num integer not null check (day_num between 1 and 365),
  original_tier smallint not null check (original_tier between 0 and 3),
  task_id integer,
  assigned_tier smallint check (assigned_tier between 0 and 3),
  status text not null default 'open' check (status in ('open','assigned','completed')),
  created_at timestamptz not null default now(),
  unique(user_id, day_num)
);

create table if not exists public.penalty_tasks (
  id integer primary key check (id between 1 and 365),
  tier smallint not null check (tier between 0 and 3),
  title text not null,
  claimed_by_ticket uuid unique references public.penalty_tickets(id) on delete set null,
  claimed_at timestamptz
);

alter table public.penalty_tickets
  drop constraint if exists penalty_tickets_task_id_fkey;
alter table public.penalty_tickets
  add constraint penalty_tickets_task_id_fkey foreign key (task_id) references public.penalty_tasks(id);

insert into public.penalty_tasks(id, tier, title) values
  (1, 0, 'Erstelle ein lockeres Quiz mit 5 Fragen zum Thema eure Gruppen-Insider. (Variante 1)'),
  (2, 0, 'Schreibe einen kurzen, freundlichen Gruppen-Reim zum Thema Lieblingsspiele. (Variante 2)'),
  (3, 0, 'Erstelle 3 harmlose Rätsel zum Thema Filme und Serien und löse sie später gemeinsam auf. (Variante 3)'),
  (4, 0, 'Gestalte eine kleine digitale Karte oder ein Bild zum Thema Musikrichtungen. (Variante 4)'),
  (5, 0, 'Sammle 5 überraschende Fakten über Reisen und Orte und teile sie mit der Gruppe. (Variante 5)'),
  (6, 0, 'Erstelle eine Top-5-Liste mit positiven Empfehlungen rund um Essen und Rezepte. (Variante 6)'),
  (7, 0, 'Schreibe eine Mini-Geschichte (150–200 Wörter), in der Schule und Lernen vorkommt. (Variante 7)'),
  (8, 0, 'Finde 5 Gesprächsfragen zum Thema Sportwissen (ohne Übungen), die alle beantworten können. (Variante 8)'),
  (9, 0, 'Erstelle ein freundliches Meme über Technik und Apps, ohne jemanden bloßzustellen. (Variante 9)'),
  (10, 0, 'Erkläre Tiere und Natur in höchstens 10 Sätzen so, dass neue Gruppenmitglieder es verstehen. (Variante 10)'),
  (11, 0, 'Erstelle ein lockeres Quiz mit 5 Fragen zum Thema eure Gruppen-Insider. (Variante 11)'),
  (12, 0, 'Schreibe einen kurzen, freundlichen Gruppen-Reim zum Thema Lieblingsspiele. (Variante 12)'),
  (13, 0, 'Erstelle 3 harmlose Rätsel zum Thema Filme und Serien und löse sie später gemeinsam auf. (Variante 13)'),
  (14, 0, 'Gestalte eine kleine digitale Karte oder ein Bild zum Thema Musikrichtungen. (Variante 14)'),
  (15, 0, 'Sammle 5 überraschende Fakten über Reisen und Orte und teile sie mit der Gruppe. (Variante 15)'),
  (16, 0, 'Erstelle eine Top-5-Liste mit positiven Empfehlungen rund um Essen und Rezepte. (Variante 16)'),
  (17, 0, 'Schreibe eine Mini-Geschichte (150–200 Wörter), in der Schule und Lernen vorkommt. (Variante 17)'),
  (18, 0, 'Finde 5 Gesprächsfragen zum Thema Sportwissen (ohne Übungen), die alle beantworten können. (Variante 18)'),
  (19, 0, 'Erstelle ein freundliches Meme über Technik und Apps, ohne jemanden bloßzustellen. (Variante 19)'),
  (20, 0, 'Erkläre Tiere und Natur in höchstens 10 Sätzen so, dass neue Gruppenmitglieder es verstehen. (Variante 20)'),
  (21, 0, 'Erstelle ein lockeres Quiz mit 5 Fragen zum Thema eure Gruppen-Insider. (Variante 21)'),
  (22, 0, 'Schreibe einen kurzen, freundlichen Gruppen-Reim zum Thema Lieblingsspiele. (Variante 22)'),
  (23, 0, 'Erstelle 3 harmlose Rätsel zum Thema Filme und Serien und löse sie später gemeinsam auf. (Variante 23)'),
  (24, 0, 'Gestalte eine kleine digitale Karte oder ein Bild zum Thema Musikrichtungen. (Variante 24)'),
  (25, 0, 'Sammle 5 überraschende Fakten über Reisen und Orte und teile sie mit der Gruppe. (Variante 25)'),
  (26, 0, 'Erstelle eine Top-5-Liste mit positiven Empfehlungen rund um Essen und Rezepte. (Variante 26)'),
  (27, 0, 'Schreibe eine Mini-Geschichte (150–200 Wörter), in der Schule und Lernen vorkommt. (Variante 27)'),
  (28, 0, 'Finde 5 Gesprächsfragen zum Thema Sportwissen (ohne Übungen), die alle beantworten können. (Variante 28)'),
  (29, 0, 'Erstelle ein freundliches Meme über Technik und Apps, ohne jemanden bloßzustellen. (Variante 29)'),
  (30, 0, 'Erkläre Tiere und Natur in höchstens 10 Sätzen so, dass neue Gruppenmitglieder es verstehen. (Variante 30)'),
  (31, 0, 'Erstelle ein lockeres Quiz mit 5 Fragen zum Thema eure Gruppen-Insider. (Variante 31)'),
  (32, 0, 'Schreibe einen kurzen, freundlichen Gruppen-Reim zum Thema Lieblingsspiele. (Variante 32)'),
  (33, 0, 'Erstelle 3 harmlose Rätsel zum Thema Filme und Serien und löse sie später gemeinsam auf. (Variante 33)'),
  (34, 0, 'Gestalte eine kleine digitale Karte oder ein Bild zum Thema Musikrichtungen. (Variante 34)'),
  (35, 0, 'Sammle 5 überraschende Fakten über Reisen und Orte und teile sie mit der Gruppe. (Variante 35)'),
  (36, 0, 'Erstelle eine Top-5-Liste mit positiven Empfehlungen rund um Essen und Rezepte. (Variante 36)'),
  (37, 0, 'Schreibe eine Mini-Geschichte (150–200 Wörter), in der Schule und Lernen vorkommt. (Variante 37)'),
  (38, 0, 'Finde 5 Gesprächsfragen zum Thema Sportwissen (ohne Übungen), die alle beantworten können. (Variante 38)'),
  (39, 0, 'Erstelle ein freundliches Meme über Technik und Apps, ohne jemanden bloßzustellen. (Variante 39)'),
  (40, 0, 'Erkläre Tiere und Natur in höchstens 10 Sätzen so, dass neue Gruppenmitglieder es verstehen. (Variante 40)'),
  (41, 0, 'Erstelle ein lockeres Quiz mit 5 Fragen zum Thema eure Gruppen-Insider. (Variante 41)'),
  (42, 0, 'Schreibe einen kurzen, freundlichen Gruppen-Reim zum Thema Lieblingsspiele. (Variante 42)'),
  (43, 0, 'Erstelle 3 harmlose Rätsel zum Thema Filme und Serien und löse sie später gemeinsam auf. (Variante 43)'),
  (44, 0, 'Gestalte eine kleine digitale Karte oder ein Bild zum Thema Musikrichtungen. (Variante 44)'),
  (45, 0, 'Sammle 5 überraschende Fakten über Reisen und Orte und teile sie mit der Gruppe. (Variante 45)'),
  (46, 0, 'Erstelle eine Top-5-Liste mit positiven Empfehlungen rund um Essen und Rezepte. (Variante 46)'),
  (47, 0, 'Schreibe eine Mini-Geschichte (150–200 Wörter), in der Schule und Lernen vorkommt. (Variante 47)'),
  (48, 0, 'Finde 5 Gesprächsfragen zum Thema Sportwissen (ohne Übungen), die alle beantworten können. (Variante 48)'),
  (49, 0, 'Erstelle ein freundliches Meme über Technik und Apps, ohne jemanden bloßzustellen. (Variante 49)'),
  (50, 0, 'Erkläre Tiere und Natur in höchstens 10 Sätzen so, dass neue Gruppenmitglieder es verstehen. (Variante 50)'),
  (51, 0, 'Erstelle ein lockeres Quiz mit 5 Fragen zum Thema eure Gruppen-Insider. (Variante 51)'),
  (52, 0, 'Schreibe einen kurzen, freundlichen Gruppen-Reim zum Thema Lieblingsspiele. (Variante 52)'),
  (53, 0, 'Erstelle 3 harmlose Rätsel zum Thema Filme und Serien und löse sie später gemeinsam auf. (Variante 53)'),
  (54, 0, 'Gestalte eine kleine digitale Karte oder ein Bild zum Thema Musikrichtungen. (Variante 54)'),
  (55, 0, 'Sammle 5 überraschende Fakten über Reisen und Orte und teile sie mit der Gruppe. (Variante 55)'),
  (56, 0, 'Erstelle eine Top-5-Liste mit positiven Empfehlungen rund um Essen und Rezepte. (Variante 56)'),
  (57, 0, 'Schreibe eine Mini-Geschichte (150–200 Wörter), in der Schule und Lernen vorkommt. (Variante 57)'),
  (58, 0, 'Finde 5 Gesprächsfragen zum Thema Sportwissen (ohne Übungen), die alle beantworten können. (Variante 58)'),
  (59, 0, 'Erstelle ein freundliches Meme über Technik und Apps, ohne jemanden bloßzustellen. (Variante 59)'),
  (60, 0, 'Erkläre Tiere und Natur in höchstens 10 Sätzen so, dass neue Gruppenmitglieder es verstehen. (Variante 60)'),
  (61, 0, 'Erstelle ein lockeres Quiz mit 5 Fragen zum Thema eure Gruppen-Insider. (Variante 61)'),
  (62, 0, 'Schreibe einen kurzen, freundlichen Gruppen-Reim zum Thema Lieblingsspiele. (Variante 62)'),
  (63, 0, 'Erstelle 3 harmlose Rätsel zum Thema Filme und Serien und löse sie später gemeinsam auf. (Variante 63)'),
  (64, 0, 'Gestalte eine kleine digitale Karte oder ein Bild zum Thema Musikrichtungen. (Variante 64)'),
  (65, 0, 'Sammle 5 überraschende Fakten über Reisen und Orte und teile sie mit der Gruppe. (Variante 65)'),
  (66, 0, 'Erstelle eine Top-5-Liste mit positiven Empfehlungen rund um Essen und Rezepte. (Variante 66)'),
  (67, 0, 'Schreibe eine Mini-Geschichte (150–200 Wörter), in der Schule und Lernen vorkommt. (Variante 67)'),
  (68, 0, 'Finde 5 Gesprächsfragen zum Thema Sportwissen (ohne Übungen), die alle beantworten können. (Variante 68)'),
  (69, 0, 'Erstelle ein freundliches Meme über Technik und Apps, ohne jemanden bloßzustellen. (Variante 69)'),
  (70, 0, 'Erkläre Tiere und Natur in höchstens 10 Sätzen so, dass neue Gruppenmitglieder es verstehen. (Variante 70)'),
  (71, 0, 'Erstelle ein lockeres Quiz mit 5 Fragen zum Thema eure Gruppen-Insider. (Variante 71)'),
  (72, 0, 'Schreibe einen kurzen, freundlichen Gruppen-Reim zum Thema Lieblingsspiele. (Variante 72)'),
  (73, 0, 'Erstelle 3 harmlose Rätsel zum Thema Filme und Serien und löse sie später gemeinsam auf. (Variante 73)'),
  (74, 0, 'Gestalte eine kleine digitale Karte oder ein Bild zum Thema Musikrichtungen. (Variante 74)'),
  (75, 0, 'Sammle 5 überraschende Fakten über Reisen und Orte und teile sie mit der Gruppe. (Variante 75)'),
  (76, 0, 'Erstelle eine Top-5-Liste mit positiven Empfehlungen rund um Essen und Rezepte. (Variante 76)'),
  (77, 0, 'Schreibe eine Mini-Geschichte (150–200 Wörter), in der Schule und Lernen vorkommt. (Variante 77)'),
  (78, 0, 'Finde 5 Gesprächsfragen zum Thema Sportwissen (ohne Übungen), die alle beantworten können. (Variante 78)'),
  (79, 0, 'Erstelle ein freundliches Meme über Technik und Apps, ohne jemanden bloßzustellen. (Variante 79)'),
  (80, 0, 'Erkläre Tiere und Natur in höchstens 10 Sätzen so, dass neue Gruppenmitglieder es verstehen. (Variante 80)'),
  (81, 0, 'Erstelle ein lockeres Quiz mit 5 Fragen zum Thema eure Gruppen-Insider. (Variante 81)'),
  (82, 0, 'Schreibe einen kurzen, freundlichen Gruppen-Reim zum Thema Lieblingsspiele. (Variante 82)'),
  (83, 0, 'Erstelle 3 harmlose Rätsel zum Thema Filme und Serien und löse sie später gemeinsam auf. (Variante 83)'),
  (84, 0, 'Gestalte eine kleine digitale Karte oder ein Bild zum Thema Musikrichtungen. (Variante 84)'),
  (85, 0, 'Sammle 5 überraschende Fakten über Reisen und Orte und teile sie mit der Gruppe. (Variante 85)'),
  (86, 0, 'Erstelle eine Top-5-Liste mit positiven Empfehlungen rund um Essen und Rezepte. (Variante 86)'),
  (87, 0, 'Schreibe eine Mini-Geschichte (150–200 Wörter), in der Schule und Lernen vorkommt. (Variante 87)'),
  (88, 0, 'Finde 5 Gesprächsfragen zum Thema Sportwissen (ohne Übungen), die alle beantworten können. (Variante 88)'),
  (89, 0, 'Erstelle ein freundliches Meme über Technik und Apps, ohne jemanden bloßzustellen. (Variante 89)'),
  (90, 0, 'Erkläre Tiere und Natur in höchstens 10 Sätzen so, dass neue Gruppenmitglieder es verstehen. (Variante 90)'),
  (91, 0, 'Erstelle ein lockeres Quiz mit 5 Fragen zum Thema eure Gruppen-Insider. (Variante 91)'),
  (92, 0, 'Schreibe einen kurzen, freundlichen Gruppen-Reim zum Thema Lieblingsspiele. (Variante 92)'),
  (93, 0, 'Erstelle 3 harmlose Rätsel zum Thema Filme und Serien und löse sie später gemeinsam auf. (Variante 93)'),
  (94, 0, 'Gestalte eine kleine digitale Karte oder ein Bild zum Thema Musikrichtungen. (Variante 94)'),
  (95, 0, 'Sammle 5 überraschende Fakten über Reisen und Orte und teile sie mit der Gruppe. (Variante 95)'),
  (96, 0, 'Erstelle eine Top-5-Liste mit positiven Empfehlungen rund um Essen und Rezepte. (Variante 96)'),
  (97, 0, 'Schreibe eine Mini-Geschichte (150–200 Wörter), in der Schule und Lernen vorkommt. (Variante 97)'),
  (98, 0, 'Finde 5 Gesprächsfragen zum Thema Sportwissen (ohne Übungen), die alle beantworten können. (Variante 98)'),
  (99, 0, 'Erstelle ein freundliches Meme über Technik und Apps, ohne jemanden bloßzustellen. (Variante 99)'),
  (100, 0, 'Erkläre Tiere und Natur in höchstens 10 Sätzen so, dass neue Gruppenmitglieder es verstehen. (Variante 100)'),
  (101, 0, 'Erstelle ein lockeres Quiz mit 5 Fragen zum Thema eure Gruppen-Insider. (Variante 101)'),
  (102, 0, 'Schreibe einen kurzen, freundlichen Gruppen-Reim zum Thema Lieblingsspiele. (Variante 102)'),
  (103, 0, 'Erstelle 3 harmlose Rätsel zum Thema Filme und Serien und löse sie später gemeinsam auf. (Variante 103)'),
  (104, 0, 'Gestalte eine kleine digitale Karte oder ein Bild zum Thema Musikrichtungen. (Variante 104)'),
  (105, 0, 'Sammle 5 überraschende Fakten über Reisen und Orte und teile sie mit der Gruppe. (Variante 105)'),
  (106, 0, 'Erstelle eine Top-5-Liste mit positiven Empfehlungen rund um Essen und Rezepte. (Variante 106)'),
  (107, 0, 'Schreibe eine Mini-Geschichte (150–200 Wörter), in der Schule und Lernen vorkommt. (Variante 107)'),
  (108, 0, 'Finde 5 Gesprächsfragen zum Thema Sportwissen (ohne Übungen), die alle beantworten können. (Variante 108)'),
  (109, 0, 'Erstelle ein freundliches Meme über Technik und Apps, ohne jemanden bloßzustellen. (Variante 109)'),
  (110, 0, 'Erkläre Tiere und Natur in höchstens 10 Sätzen so, dass neue Gruppenmitglieder es verstehen. (Variante 110)'),
  (111, 0, 'Erstelle ein lockeres Quiz mit 5 Fragen zum Thema eure Gruppen-Insider. (Variante 111)'),
  (112, 0, 'Schreibe einen kurzen, freundlichen Gruppen-Reim zum Thema Lieblingsspiele. (Variante 112)'),
  (113, 0, 'Erstelle 3 harmlose Rätsel zum Thema Filme und Serien und löse sie später gemeinsam auf. (Variante 113)'),
  (114, 0, 'Gestalte eine kleine digitale Karte oder ein Bild zum Thema Musikrichtungen. (Variante 114)'),
  (115, 0, 'Sammle 5 überraschende Fakten über Reisen und Orte und teile sie mit der Gruppe. (Variante 115)'),
  (116, 0, 'Erstelle eine Top-5-Liste mit positiven Empfehlungen rund um Essen und Rezepte. (Variante 116)'),
  (117, 0, 'Schreibe eine Mini-Geschichte (150–200 Wörter), in der Schule und Lernen vorkommt. (Variante 117)'),
  (118, 0, 'Finde 5 Gesprächsfragen zum Thema Sportwissen (ohne Übungen), die alle beantworten können. (Variante 118)'),
  (119, 0, 'Erstelle ein freundliches Meme über Technik und Apps, ohne jemanden bloßzustellen. (Variante 119)'),
  (120, 0, 'Erkläre Tiere und Natur in höchstens 10 Sätzen so, dass neue Gruppenmitglieder es verstehen. (Variante 120)'),
  (121, 0, 'Erstelle ein lockeres Quiz mit 5 Fragen zum Thema eure Gruppen-Insider. (Variante 121)'),
  (122, 0, 'Schreibe einen kurzen, freundlichen Gruppen-Reim zum Thema Lieblingsspiele. (Variante 122)'),
  (123, 0, 'Erstelle 3 harmlose Rätsel zum Thema Filme und Serien und löse sie später gemeinsam auf. (Variante 123)'),
  (124, 0, 'Gestalte eine kleine digitale Karte oder ein Bild zum Thema Musikrichtungen. (Variante 124)'),
  (125, 0, 'Sammle 5 überraschende Fakten über Reisen und Orte und teile sie mit der Gruppe. (Variante 125)'),
  (126, 0, 'Erstelle eine Top-5-Liste mit positiven Empfehlungen rund um Essen und Rezepte. (Variante 126)'),
  (127, 0, 'Schreibe eine Mini-Geschichte (150–200 Wörter), in der Schule und Lernen vorkommt. (Variante 127)'),
  (128, 0, 'Finde 5 Gesprächsfragen zum Thema Sportwissen (ohne Übungen), die alle beantworten können. (Variante 128)'),
  (129, 0, 'Erstelle ein freundliches Meme über Technik und Apps, ohne jemanden bloßzustellen. (Variante 129)'),
  (130, 0, 'Erkläre Tiere und Natur in höchstens 10 Sätzen so, dass neue Gruppenmitglieder es verstehen. (Variante 130)'),
  (131, 0, 'Erstelle ein lockeres Quiz mit 5 Fragen zum Thema eure Gruppen-Insider. (Variante 131)'),
  (132, 0, 'Schreibe einen kurzen, freundlichen Gruppen-Reim zum Thema Lieblingsspiele. (Variante 132)'),
  (133, 0, 'Erstelle 3 harmlose Rätsel zum Thema Filme und Serien und löse sie später gemeinsam auf. (Variante 133)'),
  (134, 0, 'Gestalte eine kleine digitale Karte oder ein Bild zum Thema Musikrichtungen. (Variante 134)'),
  (135, 0, 'Sammle 5 überraschende Fakten über Reisen und Orte und teile sie mit der Gruppe. (Variante 135)'),
  (136, 0, 'Erstelle eine Top-5-Liste mit positiven Empfehlungen rund um Essen und Rezepte. (Variante 136)'),
  (137, 0, 'Schreibe eine Mini-Geschichte (150–200 Wörter), in der Schule und Lernen vorkommt. (Variante 137)'),
  (138, 0, 'Finde 5 Gesprächsfragen zum Thema Sportwissen (ohne Übungen), die alle beantworten können. (Variante 138)'),
  (139, 0, 'Erstelle ein freundliches Meme über Technik und Apps, ohne jemanden bloßzustellen. (Variante 139)'),
  (140, 0, 'Erkläre Tiere und Natur in höchstens 10 Sätzen so, dass neue Gruppenmitglieder es verstehen. (Variante 140)'),
  (141, 0, 'Erstelle ein lockeres Quiz mit 5 Fragen zum Thema eure Gruppen-Insider. (Variante 141)'),
  (142, 0, 'Schreibe einen kurzen, freundlichen Gruppen-Reim zum Thema Lieblingsspiele. (Variante 142)'),
  (143, 0, 'Erstelle 3 harmlose Rätsel zum Thema Filme und Serien und löse sie später gemeinsam auf. (Variante 143)'),
  (144, 0, 'Gestalte eine kleine digitale Karte oder ein Bild zum Thema Musikrichtungen. (Variante 144)'),
  (145, 0, 'Sammle 5 überraschende Fakten über Reisen und Orte und teile sie mit der Gruppe. (Variante 145)'),
  (146, 0, 'Erstelle eine Top-5-Liste mit positiven Empfehlungen rund um Essen und Rezepte. (Variante 146)'),
  (147, 0, 'Schreibe eine Mini-Geschichte (150–200 Wörter), in der Schule und Lernen vorkommt. (Variante 147)'),
  (148, 0, 'Finde 5 Gesprächsfragen zum Thema Sportwissen (ohne Übungen), die alle beantworten können. (Variante 148)'),
  (149, 0, 'Erstelle ein freundliches Meme über Technik und Apps, ohne jemanden bloßzustellen. (Variante 149)'),
  (150, 0, 'Erkläre Tiere und Natur in höchstens 10 Sätzen so, dass neue Gruppenmitglieder es verstehen. (Variante 150)'),
  (151, 1, 'Erstelle eine Präsentation mit 5 Folien über eure Gruppen-Insider und stelle sie der Gruppe vor. (Variante 1)'),
  (152, 1, 'Plane ein 20-minütiges Quiz zu Lieblingsspiele mit 3 Runden und Lösungen. (Variante 2)'),
  (153, 1, 'Gestalte ein digitales Poster zum Thema Filme und Serien mit Titel und 5 Fakten. (Variante 3)'),
  (154, 1, 'Erstelle ein kleines Kartenspiel mit 20 Frage- oder Wissenskarten zu Musikrichtungen. (Variante 4)'),
  (155, 1, 'Produziere eine kurze Audio-Erklärung (2–3 Minuten) zu Reisen und Orte; Teilen ist freiwillig. (Variante 5)'),
  (156, 1, 'Schreibe einen gut strukturierten Guide (ca. 1 Seite) für Einsteiger zu Essen und Rezepte. (Variante 6)'),
  (157, 1, 'Erstelle eine Bilder-Raterunde mit 10 selbst gewählten, frei teilbaren Motiven zu Schule und Lernen. (Variante 7)'),
  (158, 1, 'Entwirf einen Gruppenabend-Ablauf mit 4 freiwilligen Aktivitäten rund um Sportwissen (ohne Übungen). (Variante 8)'),
  (159, 1, 'Führe eine kleine Umfrage zu Technik und Apps durch und fasse die Ergebnisse anonym zusammen. (Variante 9)'),
  (160, 1, 'Erstelle eine Rangliste mit 10 Kategorien zu Tiere und Natur; die Gruppe stimmt freiwillig ab. (Variante 10)'),
  (161, 1, 'Erstelle eine Präsentation mit 5 Folien über eure Gruppen-Insider und stelle sie der Gruppe vor. (Variante 11)'),
  (162, 1, 'Plane ein 20-minütiges Quiz zu Lieblingsspiele mit 3 Runden und Lösungen. (Variante 12)'),
  (163, 1, 'Gestalte ein digitales Poster zum Thema Filme und Serien mit Titel und 5 Fakten. (Variante 13)'),
  (164, 1, 'Erstelle ein kleines Kartenspiel mit 20 Frage- oder Wissenskarten zu Musikrichtungen. (Variante 14)'),
  (165, 1, 'Produziere eine kurze Audio-Erklärung (2–3 Minuten) zu Reisen und Orte; Teilen ist freiwillig. (Variante 15)'),
  (166, 1, 'Schreibe einen gut strukturierten Guide (ca. 1 Seite) für Einsteiger zu Essen und Rezepte. (Variante 16)'),
  (167, 1, 'Erstelle eine Bilder-Raterunde mit 10 selbst gewählten, frei teilbaren Motiven zu Schule und Lernen. (Variante 17)'),
  (168, 1, 'Entwirf einen Gruppenabend-Ablauf mit 4 freiwilligen Aktivitäten rund um Sportwissen (ohne Übungen). (Variante 18)'),
  (169, 1, 'Führe eine kleine Umfrage zu Technik und Apps durch und fasse die Ergebnisse anonym zusammen. (Variante 19)'),
  (170, 1, 'Erstelle eine Rangliste mit 10 Kategorien zu Tiere und Natur; die Gruppe stimmt freiwillig ab. (Variante 20)'),
  (171, 1, 'Erstelle eine Präsentation mit 5 Folien über eure Gruppen-Insider und stelle sie der Gruppe vor. (Variante 21)'),
  (172, 1, 'Plane ein 20-minütiges Quiz zu Lieblingsspiele mit 3 Runden und Lösungen. (Variante 22)'),
  (173, 1, 'Gestalte ein digitales Poster zum Thema Filme und Serien mit Titel und 5 Fakten. (Variante 23)'),
  (174, 1, 'Erstelle ein kleines Kartenspiel mit 20 Frage- oder Wissenskarten zu Musikrichtungen. (Variante 24)'),
  (175, 1, 'Produziere eine kurze Audio-Erklärung (2–3 Minuten) zu Reisen und Orte; Teilen ist freiwillig. (Variante 25)'),
  (176, 1, 'Schreibe einen gut strukturierten Guide (ca. 1 Seite) für Einsteiger zu Essen und Rezepte. (Variante 26)'),
  (177, 1, 'Erstelle eine Bilder-Raterunde mit 10 selbst gewählten, frei teilbaren Motiven zu Schule und Lernen. (Variante 27)'),
  (178, 1, 'Entwirf einen Gruppenabend-Ablauf mit 4 freiwilligen Aktivitäten rund um Sportwissen (ohne Übungen). (Variante 28)'),
  (179, 1, 'Führe eine kleine Umfrage zu Technik und Apps durch und fasse die Ergebnisse anonym zusammen. (Variante 29)'),
  (180, 1, 'Erstelle eine Rangliste mit 10 Kategorien zu Tiere und Natur; die Gruppe stimmt freiwillig ab. (Variante 30)'),
  (181, 1, 'Erstelle eine Präsentation mit 5 Folien über eure Gruppen-Insider und stelle sie der Gruppe vor. (Variante 31)'),
  (182, 1, 'Plane ein 20-minütiges Quiz zu Lieblingsspiele mit 3 Runden und Lösungen. (Variante 32)'),
  (183, 1, 'Gestalte ein digitales Poster zum Thema Filme und Serien mit Titel und 5 Fakten. (Variante 33)'),
  (184, 1, 'Erstelle ein kleines Kartenspiel mit 20 Frage- oder Wissenskarten zu Musikrichtungen. (Variante 34)'),
  (185, 1, 'Produziere eine kurze Audio-Erklärung (2–3 Minuten) zu Reisen und Orte; Teilen ist freiwillig. (Variante 35)'),
  (186, 1, 'Schreibe einen gut strukturierten Guide (ca. 1 Seite) für Einsteiger zu Essen und Rezepte. (Variante 36)'),
  (187, 1, 'Erstelle eine Bilder-Raterunde mit 10 selbst gewählten, frei teilbaren Motiven zu Schule und Lernen. (Variante 37)'),
  (188, 1, 'Entwirf einen Gruppenabend-Ablauf mit 4 freiwilligen Aktivitäten rund um Sportwissen (ohne Übungen). (Variante 38)'),
  (189, 1, 'Führe eine kleine Umfrage zu Technik und Apps durch und fasse die Ergebnisse anonym zusammen. (Variante 39)'),
  (190, 1, 'Erstelle eine Rangliste mit 10 Kategorien zu Tiere und Natur; die Gruppe stimmt freiwillig ab. (Variante 40)'),
  (191, 1, 'Erstelle eine Präsentation mit 5 Folien über eure Gruppen-Insider und stelle sie der Gruppe vor. (Variante 41)'),
  (192, 1, 'Plane ein 20-minütiges Quiz zu Lieblingsspiele mit 3 Runden und Lösungen. (Variante 42)'),
  (193, 1, 'Gestalte ein digitales Poster zum Thema Filme und Serien mit Titel und 5 Fakten. (Variante 43)'),
  (194, 1, 'Erstelle ein kleines Kartenspiel mit 20 Frage- oder Wissenskarten zu Musikrichtungen. (Variante 44)'),
  (195, 1, 'Produziere eine kurze Audio-Erklärung (2–3 Minuten) zu Reisen und Orte; Teilen ist freiwillig. (Variante 45)'),
  (196, 1, 'Schreibe einen gut strukturierten Guide (ca. 1 Seite) für Einsteiger zu Essen und Rezepte. (Variante 46)'),
  (197, 1, 'Erstelle eine Bilder-Raterunde mit 10 selbst gewählten, frei teilbaren Motiven zu Schule und Lernen. (Variante 47)'),
  (198, 1, 'Entwirf einen Gruppenabend-Ablauf mit 4 freiwilligen Aktivitäten rund um Sportwissen (ohne Übungen). (Variante 48)'),
  (199, 1, 'Führe eine kleine Umfrage zu Technik und Apps durch und fasse die Ergebnisse anonym zusammen. (Variante 49)'),
  (200, 1, 'Erstelle eine Rangliste mit 10 Kategorien zu Tiere und Natur; die Gruppe stimmt freiwillig ab. (Variante 50)'),
  (201, 1, 'Erstelle eine Präsentation mit 5 Folien über eure Gruppen-Insider und stelle sie der Gruppe vor. (Variante 51)'),
  (202, 1, 'Plane ein 20-minütiges Quiz zu Lieblingsspiele mit 3 Runden und Lösungen. (Variante 52)'),
  (203, 1, 'Gestalte ein digitales Poster zum Thema Filme und Serien mit Titel und 5 Fakten. (Variante 53)'),
  (204, 1, 'Erstelle ein kleines Kartenspiel mit 20 Frage- oder Wissenskarten zu Musikrichtungen. (Variante 54)'),
  (205, 1, 'Produziere eine kurze Audio-Erklärung (2–3 Minuten) zu Reisen und Orte; Teilen ist freiwillig. (Variante 55)'),
  (206, 1, 'Schreibe einen gut strukturierten Guide (ca. 1 Seite) für Einsteiger zu Essen und Rezepte. (Variante 56)'),
  (207, 1, 'Erstelle eine Bilder-Raterunde mit 10 selbst gewählten, frei teilbaren Motiven zu Schule und Lernen. (Variante 57)'),
  (208, 1, 'Entwirf einen Gruppenabend-Ablauf mit 4 freiwilligen Aktivitäten rund um Sportwissen (ohne Übungen). (Variante 58)'),
  (209, 1, 'Führe eine kleine Umfrage zu Technik und Apps durch und fasse die Ergebnisse anonym zusammen. (Variante 59)'),
  (210, 1, 'Erstelle eine Rangliste mit 10 Kategorien zu Tiere und Natur; die Gruppe stimmt freiwillig ab. (Variante 60)'),
  (211, 1, 'Erstelle eine Präsentation mit 5 Folien über eure Gruppen-Insider und stelle sie der Gruppe vor. (Variante 61)'),
  (212, 1, 'Plane ein 20-minütiges Quiz zu Lieblingsspiele mit 3 Runden und Lösungen. (Variante 62)'),
  (213, 1, 'Gestalte ein digitales Poster zum Thema Filme und Serien mit Titel und 5 Fakten. (Variante 63)'),
  (214, 1, 'Erstelle ein kleines Kartenspiel mit 20 Frage- oder Wissenskarten zu Musikrichtungen. (Variante 64)'),
  (215, 1, 'Produziere eine kurze Audio-Erklärung (2–3 Minuten) zu Reisen und Orte; Teilen ist freiwillig. (Variante 65)'),
  (216, 1, 'Schreibe einen gut strukturierten Guide (ca. 1 Seite) für Einsteiger zu Essen und Rezepte. (Variante 66)'),
  (217, 1, 'Erstelle eine Bilder-Raterunde mit 10 selbst gewählten, frei teilbaren Motiven zu Schule und Lernen. (Variante 67)'),
  (218, 1, 'Entwirf einen Gruppenabend-Ablauf mit 4 freiwilligen Aktivitäten rund um Sportwissen (ohne Übungen). (Variante 68)'),
  (219, 1, 'Führe eine kleine Umfrage zu Technik und Apps durch und fasse die Ergebnisse anonym zusammen. (Variante 69)'),
  (220, 1, 'Erstelle eine Rangliste mit 10 Kategorien zu Tiere und Natur; die Gruppe stimmt freiwillig ab. (Variante 70)'),
  (221, 1, 'Erstelle eine Präsentation mit 5 Folien über eure Gruppen-Insider und stelle sie der Gruppe vor. (Variante 71)'),
  (222, 1, 'Plane ein 20-minütiges Quiz zu Lieblingsspiele mit 3 Runden und Lösungen. (Variante 72)'),
  (223, 1, 'Gestalte ein digitales Poster zum Thema Filme und Serien mit Titel und 5 Fakten. (Variante 73)'),
  (224, 1, 'Erstelle ein kleines Kartenspiel mit 20 Frage- oder Wissenskarten zu Musikrichtungen. (Variante 74)'),
  (225, 1, 'Produziere eine kurze Audio-Erklärung (2–3 Minuten) zu Reisen und Orte; Teilen ist freiwillig. (Variante 75)'),
  (226, 1, 'Schreibe einen gut strukturierten Guide (ca. 1 Seite) für Einsteiger zu Essen und Rezepte. (Variante 76)'),
  (227, 1, 'Erstelle eine Bilder-Raterunde mit 10 selbst gewählten, frei teilbaren Motiven zu Schule und Lernen. (Variante 77)'),
  (228, 1, 'Entwirf einen Gruppenabend-Ablauf mit 4 freiwilligen Aktivitäten rund um Sportwissen (ohne Übungen). (Variante 78)'),
  (229, 1, 'Führe eine kleine Umfrage zu Technik und Apps durch und fasse die Ergebnisse anonym zusammen. (Variante 79)'),
  (230, 1, 'Erstelle eine Rangliste mit 10 Kategorien zu Tiere und Natur; die Gruppe stimmt freiwillig ab. (Variante 80)'),
  (231, 1, 'Erstelle eine Präsentation mit 5 Folien über eure Gruppen-Insider und stelle sie der Gruppe vor. (Variante 81)'),
  (232, 1, 'Plane ein 20-minütiges Quiz zu Lieblingsspiele mit 3 Runden und Lösungen. (Variante 82)'),
  (233, 1, 'Gestalte ein digitales Poster zum Thema Filme und Serien mit Titel und 5 Fakten. (Variante 83)'),
  (234, 1, 'Erstelle ein kleines Kartenspiel mit 20 Frage- oder Wissenskarten zu Musikrichtungen. (Variante 84)'),
  (235, 1, 'Produziere eine kurze Audio-Erklärung (2–3 Minuten) zu Reisen und Orte; Teilen ist freiwillig. (Variante 85)'),
  (236, 1, 'Schreibe einen gut strukturierten Guide (ca. 1 Seite) für Einsteiger zu Essen und Rezepte. (Variante 86)'),
  (237, 1, 'Erstelle eine Bilder-Raterunde mit 10 selbst gewählten, frei teilbaren Motiven zu Schule und Lernen. (Variante 87)'),
  (238, 1, 'Entwirf einen Gruppenabend-Ablauf mit 4 freiwilligen Aktivitäten rund um Sportwissen (ohne Übungen). (Variante 88)'),
  (239, 1, 'Führe eine kleine Umfrage zu Technik und Apps durch und fasse die Ergebnisse anonym zusammen. (Variante 89)'),
  (240, 1, 'Erstelle eine Rangliste mit 10 Kategorien zu Tiere und Natur; die Gruppe stimmt freiwillig ab. (Variante 90)'),
  (241, 1, 'Erstelle eine Präsentation mit 5 Folien über eure Gruppen-Insider und stelle sie der Gruppe vor. (Variante 91)'),
  (242, 1, 'Plane ein 20-minütiges Quiz zu Lieblingsspiele mit 3 Runden und Lösungen. (Variante 92)'),
  (243, 1, 'Gestalte ein digitales Poster zum Thema Filme und Serien mit Titel und 5 Fakten. (Variante 93)'),
  (244, 1, 'Erstelle ein kleines Kartenspiel mit 20 Frage- oder Wissenskarten zu Musikrichtungen. (Variante 94)'),
  (245, 1, 'Produziere eine kurze Audio-Erklärung (2–3 Minuten) zu Reisen und Orte; Teilen ist freiwillig. (Variante 95)'),
  (246, 1, 'Schreibe einen gut strukturierten Guide (ca. 1 Seite) für Einsteiger zu Essen und Rezepte. (Variante 96)'),
  (247, 1, 'Erstelle eine Bilder-Raterunde mit 10 selbst gewählten, frei teilbaren Motiven zu Schule und Lernen. (Variante 97)'),
  (248, 1, 'Entwirf einen Gruppenabend-Ablauf mit 4 freiwilligen Aktivitäten rund um Sportwissen (ohne Übungen). (Variante 98)'),
  (249, 1, 'Führe eine kleine Umfrage zu Technik und Apps durch und fasse die Ergebnisse anonym zusammen. (Variante 99)'),
  (250, 1, 'Erstelle eine Rangliste mit 10 Kategorien zu Tiere und Natur; die Gruppe stimmt freiwillig ab. (Variante 100)'),
  (251, 1, 'Erstelle eine Präsentation mit 5 Folien über eure Gruppen-Insider und stelle sie der Gruppe vor. (Variante 101)'),
  (252, 1, 'Plane ein 20-minütiges Quiz zu Lieblingsspiele mit 3 Runden und Lösungen. (Variante 102)'),
  (253, 1, 'Gestalte ein digitales Poster zum Thema Filme und Serien mit Titel und 5 Fakten. (Variante 103)'),
  (254, 1, 'Erstelle ein kleines Kartenspiel mit 20 Frage- oder Wissenskarten zu Musikrichtungen. (Variante 104)'),
  (255, 1, 'Produziere eine kurze Audio-Erklärung (2–3 Minuten) zu Reisen und Orte; Teilen ist freiwillig. (Variante 105)'),
  (256, 1, 'Schreibe einen gut strukturierten Guide (ca. 1 Seite) für Einsteiger zu Essen und Rezepte. (Variante 106)'),
  (257, 1, 'Erstelle eine Bilder-Raterunde mit 10 selbst gewählten, frei teilbaren Motiven zu Schule und Lernen. (Variante 107)'),
  (258, 1, 'Entwirf einen Gruppenabend-Ablauf mit 4 freiwilligen Aktivitäten rund um Sportwissen (ohne Übungen). (Variante 108)'),
  (259, 1, 'Führe eine kleine Umfrage zu Technik und Apps durch und fasse die Ergebnisse anonym zusammen. (Variante 109)'),
  (260, 1, 'Erstelle eine Rangliste mit 10 Kategorien zu Tiere und Natur; die Gruppe stimmt freiwillig ab. (Variante 110)'),
  (261, 2, 'Erstelle ein vollständiges Quiz zu eure Gruppen-Insider: 4 Runden, 8 Fragen je Runde und Lösungsschlüssel. (Variante 1)'),
  (262, 2, 'Plane einen digitalen Themenabend zu Lieblingsspiele mit Ablauf, Einladungstext und 5 Programmpunkten. (Variante 2)'),
  (263, 2, 'Gestalte ein digitales Gruppen-Magazin (mindestens 4 Seiten) zum Thema Filme und Serien. (Variante 3)'),
  (264, 2, 'Entwickle ein kleines Escape-Rätsel mit 6 Hinweisen und einer nachvollziehbaren Lösung zu Musikrichtungen. (Variante 4)'),
  (265, 2, 'Erstelle ein Lernpaket zu Reisen und Orte: Überblick, 15 Quizfragen und ein Lösungsblatt. (Variante 5)'),
  (266, 2, 'Produziere einen 4–5-minütigen Podcast-Entwurf über Essen und Rezepte mit Intro, 3 Abschnitten und Schluss. (Variante 6)'),
  (267, 2, 'Entwirf ein Brett- oder Kartenspiel zu Schule und Lernen mit Regeln, Materialliste und einer Testrunde. (Variante 7)'),
  (268, 2, 'Erstelle ein vollständiges Quiz zu Sportwissen (ohne Übungen): 4 Runden, 8 Fragen je Runde und Lösungsschlüssel. (Variante 8)'),
  (269, 2, 'Plane einen digitalen Themenabend zu Technik und Apps mit Ablauf, Einladungstext und 5 Programmpunkten. (Variante 9)'),
  (270, 2, 'Gestalte ein digitales Gruppen-Magazin (mindestens 4 Seiten) zum Thema Tiere und Natur. (Variante 10)'),
  (271, 2, 'Entwickle ein kleines Escape-Rätsel mit 6 Hinweisen und einer nachvollziehbaren Lösung zu eure Gruppen-Insider. (Variante 11)'),
  (272, 2, 'Erstelle ein Lernpaket zu Lieblingsspiele: Überblick, 15 Quizfragen und ein Lösungsblatt. (Variante 12)'),
  (273, 2, 'Produziere einen 4–5-minütigen Podcast-Entwurf über Filme und Serien mit Intro, 3 Abschnitten und Schluss. (Variante 13)'),
  (274, 2, 'Entwirf ein Brett- oder Kartenspiel zu Musikrichtungen mit Regeln, Materialliste und einer Testrunde. (Variante 14)'),
  (275, 2, 'Erstelle ein vollständiges Quiz zu Reisen und Orte: 4 Runden, 8 Fragen je Runde und Lösungsschlüssel. (Variante 15)'),
  (276, 2, 'Plane einen digitalen Themenabend zu Essen und Rezepte mit Ablauf, Einladungstext und 5 Programmpunkten. (Variante 16)'),
  (277, 2, 'Gestalte ein digitales Gruppen-Magazin (mindestens 4 Seiten) zum Thema Schule und Lernen. (Variante 17)'),
  (278, 2, 'Entwickle ein kleines Escape-Rätsel mit 6 Hinweisen und einer nachvollziehbaren Lösung zu Sportwissen (ohne Übungen). (Variante 18)'),
  (279, 2, 'Erstelle ein Lernpaket zu Technik und Apps: Überblick, 15 Quizfragen und ein Lösungsblatt. (Variante 19)'),
  (280, 2, 'Produziere einen 4–5-minütigen Podcast-Entwurf über Tiere und Natur mit Intro, 3 Abschnitten und Schluss. (Variante 20)'),
  (281, 2, 'Entwirf ein Brett- oder Kartenspiel zu eure Gruppen-Insider mit Regeln, Materialliste und einer Testrunde. (Variante 21)'),
  (282, 2, 'Erstelle ein vollständiges Quiz zu Lieblingsspiele: 4 Runden, 8 Fragen je Runde und Lösungsschlüssel. (Variante 22)'),
  (283, 2, 'Plane einen digitalen Themenabend zu Filme und Serien mit Ablauf, Einladungstext und 5 Programmpunkten. (Variante 23)'),
  (284, 2, 'Gestalte ein digitales Gruppen-Magazin (mindestens 4 Seiten) zum Thema Musikrichtungen. (Variante 24)'),
  (285, 2, 'Entwickle ein kleines Escape-Rätsel mit 6 Hinweisen und einer nachvollziehbaren Lösung zu Reisen und Orte. (Variante 25)'),
  (286, 2, 'Erstelle ein Lernpaket zu Essen und Rezepte: Überblick, 15 Quizfragen und ein Lösungsblatt. (Variante 26)'),
  (287, 2, 'Produziere einen 4–5-minütigen Podcast-Entwurf über Schule und Lernen mit Intro, 3 Abschnitten und Schluss. (Variante 27)'),
  (288, 2, 'Entwirf ein Brett- oder Kartenspiel zu Sportwissen (ohne Übungen) mit Regeln, Materialliste und einer Testrunde. (Variante 28)'),
  (289, 2, 'Erstelle ein vollständiges Quiz zu Technik und Apps: 4 Runden, 8 Fragen je Runde und Lösungsschlüssel. (Variante 29)'),
  (290, 2, 'Plane einen digitalen Themenabend zu Tiere und Natur mit Ablauf, Einladungstext und 5 Programmpunkten. (Variante 30)'),
  (291, 2, 'Gestalte ein digitales Gruppen-Magazin (mindestens 4 Seiten) zum Thema eure Gruppen-Insider. (Variante 31)'),
  (292, 2, 'Entwickle ein kleines Escape-Rätsel mit 6 Hinweisen und einer nachvollziehbaren Lösung zu Lieblingsspiele. (Variante 32)'),
  (293, 2, 'Erstelle ein Lernpaket zu Filme und Serien: Überblick, 15 Quizfragen und ein Lösungsblatt. (Variante 33)'),
  (294, 2, 'Produziere einen 4–5-minütigen Podcast-Entwurf über Musikrichtungen mit Intro, 3 Abschnitten und Schluss. (Variante 34)'),
  (295, 2, 'Entwirf ein Brett- oder Kartenspiel zu Reisen und Orte mit Regeln, Materialliste und einer Testrunde. (Variante 35)'),
  (296, 2, 'Erstelle ein vollständiges Quiz zu Essen und Rezepte: 4 Runden, 8 Fragen je Runde und Lösungsschlüssel. (Variante 36)'),
  (297, 2, 'Plane einen digitalen Themenabend zu Schule und Lernen mit Ablauf, Einladungstext und 5 Programmpunkten. (Variante 37)'),
  (298, 2, 'Gestalte ein digitales Gruppen-Magazin (mindestens 4 Seiten) zum Thema Sportwissen (ohne Übungen). (Variante 38)'),
  (299, 2, 'Entwickle ein kleines Escape-Rätsel mit 6 Hinweisen und einer nachvollziehbaren Lösung zu Technik und Apps. (Variante 39)'),
  (300, 2, 'Erstelle ein Lernpaket zu Tiere und Natur: Überblick, 15 Quizfragen und ein Lösungsblatt. (Variante 40)'),
  (301, 2, 'Produziere einen 4–5-minütigen Podcast-Entwurf über eure Gruppen-Insider mit Intro, 3 Abschnitten und Schluss. (Variante 41)'),
  (302, 2, 'Entwirf ein Brett- oder Kartenspiel zu Lieblingsspiele mit Regeln, Materialliste und einer Testrunde. (Variante 42)'),
  (303, 2, 'Erstelle ein vollständiges Quiz zu Filme und Serien: 4 Runden, 8 Fragen je Runde und Lösungsschlüssel. (Variante 43)'),
  (304, 2, 'Plane einen digitalen Themenabend zu Musikrichtungen mit Ablauf, Einladungstext und 5 Programmpunkten. (Variante 44)'),
  (305, 2, 'Gestalte ein digitales Gruppen-Magazin (mindestens 4 Seiten) zum Thema Reisen und Orte. (Variante 45)'),
  (306, 2, 'Entwickle ein kleines Escape-Rätsel mit 6 Hinweisen und einer nachvollziehbaren Lösung zu Essen und Rezepte. (Variante 46)'),
  (307, 2, 'Erstelle ein Lernpaket zu Schule und Lernen: Überblick, 15 Quizfragen und ein Lösungsblatt. (Variante 47)'),
  (308, 2, 'Produziere einen 4–5-minütigen Podcast-Entwurf über Sportwissen (ohne Übungen) mit Intro, 3 Abschnitten und Schluss. (Variante 48)'),
  (309, 2, 'Entwirf ein Brett- oder Kartenspiel zu Technik und Apps mit Regeln, Materialliste und einer Testrunde. (Variante 49)'),
  (310, 2, 'Erstelle ein vollständiges Quiz zu Tiere und Natur: 4 Runden, 8 Fragen je Runde und Lösungsschlüssel. (Variante 50)'),
  (311, 2, 'Plane einen digitalen Themenabend zu eure Gruppen-Insider mit Ablauf, Einladungstext und 5 Programmpunkten. (Variante 51)'),
  (312, 2, 'Gestalte ein digitales Gruppen-Magazin (mindestens 4 Seiten) zum Thema Lieblingsspiele. (Variante 52)'),
  (313, 2, 'Entwickle ein kleines Escape-Rätsel mit 6 Hinweisen und einer nachvollziehbaren Lösung zu Filme und Serien. (Variante 53)'),
  (314, 2, 'Erstelle ein Lernpaket zu Musikrichtungen: Überblick, 15 Quizfragen und ein Lösungsblatt. (Variante 54)'),
  (315, 2, 'Produziere einen 4–5-minütigen Podcast-Entwurf über Reisen und Orte mit Intro, 3 Abschnitten und Schluss. (Variante 55)'),
  (316, 2, 'Entwirf ein Brett- oder Kartenspiel zu Essen und Rezepte mit Regeln, Materialliste und einer Testrunde. (Variante 56)'),
  (317, 2, 'Erstelle ein vollständiges Quiz zu Schule und Lernen: 4 Runden, 8 Fragen je Runde und Lösungsschlüssel. (Variante 57)'),
  (318, 2, 'Plane einen digitalen Themenabend zu Sportwissen (ohne Übungen) mit Ablauf, Einladungstext und 5 Programmpunkten. (Variante 58)'),
  (319, 2, 'Gestalte ein digitales Gruppen-Magazin (mindestens 4 Seiten) zum Thema Technik und Apps. (Variante 59)'),
  (320, 2, 'Entwickle ein kleines Escape-Rätsel mit 6 Hinweisen und einer nachvollziehbaren Lösung zu Tiere und Natur. (Variante 60)'),
  (321, 2, 'Erstelle ein Lernpaket zu eure Gruppen-Insider: Überblick, 15 Quizfragen und ein Lösungsblatt. (Variante 61)'),
  (322, 2, 'Produziere einen 4–5-minütigen Podcast-Entwurf über Lieblingsspiele mit Intro, 3 Abschnitten und Schluss. (Variante 62)'),
  (323, 2, 'Entwirf ein Brett- oder Kartenspiel zu Filme und Serien mit Regeln, Materialliste und einer Testrunde. (Variante 63)'),
  (324, 2, 'Erstelle ein vollständiges Quiz zu Musikrichtungen: 4 Runden, 8 Fragen je Runde und Lösungsschlüssel. (Variante 64)'),
  (325, 2, 'Plane einen digitalen Themenabend zu Reisen und Orte mit Ablauf, Einladungstext und 5 Programmpunkten. (Variante 65)'),
  (326, 2, 'Gestalte ein digitales Gruppen-Magazin (mindestens 4 Seiten) zum Thema Essen und Rezepte. (Variante 66)'),
  (327, 2, 'Entwickle ein kleines Escape-Rätsel mit 6 Hinweisen und einer nachvollziehbaren Lösung zu Schule und Lernen. (Variante 67)'),
  (328, 2, 'Erstelle ein Lernpaket zu Sportwissen (ohne Übungen): Überblick, 15 Quizfragen und ein Lösungsblatt. (Variante 68)'),
  (329, 2, 'Produziere einen 4–5-minütigen Podcast-Entwurf über Technik und Apps mit Intro, 3 Abschnitten und Schluss. (Variante 69)'),
  (330, 2, 'Entwirf ein Brett- oder Kartenspiel zu Tiere und Natur mit Regeln, Materialliste und einer Testrunde. (Variante 70)'),
  (331, 3, 'Organisiere einen 60-minütigen Online-Gruppenabend zu eure Gruppen-Insider mit Einladung, Ablauf und Moderationskarten. (Variante 1)'),
  (332, 3, 'Erstelle ein digitales Escape-Room-Spiel zu Lieblingsspiele mit mindestens 8 Rätseln und Lösungspfad. (Variante 2)'),
  (333, 3, 'Produziere eine 6–8-minütige Gruppen-Reportage über Filme und Serien mit Skript, Quellen und Abspann. (Variante 3)'),
  (334, 3, 'Baue ein vollständiges Turnier- oder Quizformat zu Musikrichtungen mit Regeln, Zeitplan und Auswertung. (Variante 4)'),
  (335, 3, 'Gestalte ein digitales Jahrbuch-Kapitel über Reisen und Orte mit mindestens 8 gestalteten Seiten. (Variante 5)'),
  (336, 3, 'Entwickle eine mehrteilige Rätsel-Rallye zu Essen und Rezepte mit 10 Stationen, die online oder zuhause spielbar ist. (Variante 6)'),
  (337, 3, 'Plane ein gemeinsames Kreativprojekt zu Schule und Lernen mit Aufgabenverteilung, Zeitplan und fertigem Ergebnis. (Variante 7)'),
  (338, 3, 'Organisiere einen 60-minütigen Online-Gruppenabend zu Sportwissen (ohne Übungen) mit Einladung, Ablauf und Moderationskarten. (Variante 8)'),
  (339, 3, 'Erstelle ein digitales Escape-Room-Spiel zu Technik und Apps mit mindestens 8 Rätseln und Lösungspfad. (Variante 9)'),
  (340, 3, 'Produziere eine 6–8-minütige Gruppen-Reportage über Tiere und Natur mit Skript, Quellen und Abspann. (Variante 10)'),
  (341, 3, 'Baue ein vollständiges Turnier- oder Quizformat zu eure Gruppen-Insider mit Regeln, Zeitplan und Auswertung. (Variante 11)'),
  (342, 3, 'Gestalte ein digitales Jahrbuch-Kapitel über Lieblingsspiele mit mindestens 8 gestalteten Seiten. (Variante 12)'),
  (343, 3, 'Entwickle eine mehrteilige Rätsel-Rallye zu Filme und Serien mit 10 Stationen, die online oder zuhause spielbar ist. (Variante 13)'),
  (344, 3, 'Plane ein gemeinsames Kreativprojekt zu Musikrichtungen mit Aufgabenverteilung, Zeitplan und fertigem Ergebnis. (Variante 14)'),
  (345, 3, 'Organisiere einen 60-minütigen Online-Gruppenabend zu Reisen und Orte mit Einladung, Ablauf und Moderationskarten. (Variante 15)'),
  (346, 3, 'Erstelle ein digitales Escape-Room-Spiel zu Essen und Rezepte mit mindestens 8 Rätseln und Lösungspfad. (Variante 16)'),
  (347, 3, 'Produziere eine 6–8-minütige Gruppen-Reportage über Schule und Lernen mit Skript, Quellen und Abspann. (Variante 17)'),
  (348, 3, 'Baue ein vollständiges Turnier- oder Quizformat zu Sportwissen (ohne Übungen) mit Regeln, Zeitplan und Auswertung. (Variante 18)'),
  (349, 3, 'Gestalte ein digitales Jahrbuch-Kapitel über Technik und Apps mit mindestens 8 gestalteten Seiten. (Variante 19)'),
  (350, 3, 'Entwickle eine mehrteilige Rätsel-Rallye zu Tiere und Natur mit 10 Stationen, die online oder zuhause spielbar ist. (Variante 20)'),
  (351, 3, 'Plane ein gemeinsames Kreativprojekt zu eure Gruppen-Insider mit Aufgabenverteilung, Zeitplan und fertigem Ergebnis. (Variante 21)'),
  (352, 3, 'Organisiere einen 60-minütigen Online-Gruppenabend zu Lieblingsspiele mit Einladung, Ablauf und Moderationskarten. (Variante 22)'),
  (353, 3, 'Erstelle ein digitales Escape-Room-Spiel zu Filme und Serien mit mindestens 8 Rätseln und Lösungspfad. (Variante 23)'),
  (354, 3, 'Produziere eine 6–8-minütige Gruppen-Reportage über Musikrichtungen mit Skript, Quellen und Abspann. (Variante 24)'),
  (355, 3, 'Baue ein vollständiges Turnier- oder Quizformat zu Reisen und Orte mit Regeln, Zeitplan und Auswertung. (Variante 25)'),
  (356, 3, 'Gestalte ein digitales Jahrbuch-Kapitel über Essen und Rezepte mit mindestens 8 gestalteten Seiten. (Variante 26)'),
  (357, 3, 'Entwickle eine mehrteilige Rätsel-Rallye zu Schule und Lernen mit 10 Stationen, die online oder zuhause spielbar ist. (Variante 27)'),
  (358, 3, 'Plane ein gemeinsames Kreativprojekt zu Sportwissen (ohne Übungen) mit Aufgabenverteilung, Zeitplan und fertigem Ergebnis. (Variante 28)'),
  (359, 3, 'Organisiere einen 60-minütigen Online-Gruppenabend zu Technik und Apps mit Einladung, Ablauf und Moderationskarten. (Variante 29)'),
  (360, 3, 'Erstelle ein digitales Escape-Room-Spiel zu Tiere und Natur mit mindestens 8 Rätseln und Lösungspfad. (Variante 30)'),
  (361, 3, 'Produziere eine 6–8-minütige Gruppen-Reportage über eure Gruppen-Insider mit Skript, Quellen und Abspann. (Variante 31)'),
  (362, 3, 'Baue ein vollständiges Turnier- oder Quizformat zu Lieblingsspiele mit Regeln, Zeitplan und Auswertung. (Variante 32)'),
  (363, 3, 'Gestalte ein digitales Jahrbuch-Kapitel über Filme und Serien mit mindestens 8 gestalteten Seiten. (Variante 33)'),
  (364, 3, 'Entwickle eine mehrteilige Rätsel-Rallye zu Musikrichtungen mit 10 Stationen, die online oder zuhause spielbar ist. (Variante 34)'),
  (365, 3, 'Plane ein gemeinsames Kreativprojekt zu Reisen und Orte mit Aufgabenverteilung, Zeitplan und fertigem Ergebnis. (Variante 35)')
on conflict (id) do nothing;

-- RLS
alter table public.app_settings enable row level security;
alter table public.profiles enable row level security;
alter table public.daily_entries enable row level security;
alter table public.penalty_tickets enable row level security;
alter table public.penalty_tasks enable row level security;

drop policy if exists settings_read on public.app_settings;
create policy settings_read on public.app_settings for select to authenticated using (true);
drop policy if exists profiles_read on public.profiles;
create policy profiles_read on public.profiles for select to authenticated using (true);
drop policy if exists profile_update_self on public.profiles;
create policy profile_update_self on public.profiles for update to authenticated using (id = auth.uid()) with check (id = auth.uid());
drop policy if exists entries_read on public.daily_entries;
create policy entries_read on public.daily_entries for select to authenticated using (true);
drop policy if exists entries_insert_self on public.daily_entries;
create policy entries_insert_self on public.daily_entries for insert to authenticated with check (user_id = auth.uid());
drop policy if exists entries_update_self on public.daily_entries;
create policy entries_update_self on public.daily_entries for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
drop policy if exists tickets_read on public.penalty_tickets;
create policy tickets_read on public.penalty_tickets for select to authenticated using (true);
drop policy if exists tasks_read on public.penalty_tasks;
create policy tasks_read on public.penalty_tasks for select to authenticated using (true);

-- Nur Nickname darf vom eigenen Konto direkt geändert werden.
revoke update on public.profiles from authenticated;
grant update (nickname) on public.profiles to authenticated;
grant select on public.app_settings, public.profiles, public.daily_entries, public.penalty_tickets, public.penalty_tasks to authenticated;
grant insert, update on public.daily_entries to authenticated;

create or replace function public.finalize_missed_days() returns integer
language plpgsql security definer set search_path = public as $$
declare
  s date;
  current_day integer;
  inserted_count integer := 0;
begin
  if auth.uid() is null then raise exception 'Bitte anmelden.'; end if;
  select start_date into s from public.app_settings where id = 1;
  current_day := least(366, greatest(0, current_date - s));
  if current_day <= 1 then return 0; end if;
  -- Vergangene Tage ohne Eintrag werden als verpasst markiert. Pausen bleiben ausgenommen.
  insert into public.daily_entries(user_id, day_num, status, reps)
  select p.id, days.day_num, 'missed', 0
  from public.profiles p
  cross join generate_series(1, least(365, current_day - 1)) as days(day_num)
  where not exists (select 1 from public.daily_entries e where e.user_id=p.id and e.day_num=days.day_num)
  on conflict (user_id, day_num) do nothing;
  get diagnostics inserted_count = row_count;
  insert into public.penalty_tickets(user_id, day_num, original_tier)
  select e.user_id, e.day_num, p.difficulty
  from public.daily_entries e join public.profiles p on p.id=e.user_id
  where e.status='missed'
  on conflict (user_id, day_num) do nothing;
  return inserted_count;
end; $$;

create or replace function public.spin_ticket(ticket_uuid uuid) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  t public.penalty_tickets%rowtype;
  chosen public.penalty_tasks%rowtype;
  is_admin boolean;
begin
  if auth.uid() is null then raise exception 'Bitte anmelden.'; end if;
  select * into t from public.penalty_tickets where id=ticket_uuid for update;
  if not found then raise exception 'Straf-Ticket nicht gefunden.'; end if;
  select exists(select 1 from public.profiles where id=auth.uid() and role='admin') into is_admin;
  if t.user_id <> auth.uid() and not is_admin then raise exception 'Keine Berechtigung.'; end if;
  if t.status <> 'open' then raise exception 'Für dieses Ticket wurde bereits gedreht.'; end if;
  select * into chosen from public.penalty_tasks
  where claimed_by_ticket is null and tier <= t.original_tier
  order by tier desc, random()
  limit 1 for update skip locked;
  if not found then raise exception 'Keine Aufgaben mehr verfügbar.'; end if;
  update public.penalty_tasks set claimed_by_ticket=t.id, claimed_at=now() where id=chosen.id;
  update public.penalty_tickets set task_id=chosen.id, assigned_tier=chosen.tier, status='assigned' where id=t.id;
  return jsonb_build_object('ticket_id',t.id,'task_id',chosen.id,'tier',chosen.tier,'title',chosen.title);
end; $$;

create or replace function public.complete_ticket(ticket_uuid uuid) returns void
language plpgsql security definer set search_path = public as $$
declare
  owner_id uuid;
  admin_ok boolean;
begin
  if auth.uid() is null then raise exception 'Bitte anmelden.'; end if;
  select user_id into owner_id from public.penalty_tickets where id=ticket_uuid;
  select exists(select 1 from public.profiles where id=auth.uid() and role='admin') into admin_ok;
  if owner_id is null or (owner_id <> auth.uid() and not admin_ok) then raise exception 'Keine Berechtigung.'; end if;
  update public.penalty_tickets set status='completed' where id=ticket_uuid and status='assigned';
end; $$;

create or replace function public.admin_set_difficulty(target_user uuid, new_tier smallint) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not exists(select 1 from public.profiles where id=auth.uid() and role='admin') then raise exception 'Nur Admins dürfen das.'; end if;
  if new_tier < 0 or new_tier > 3 then raise exception 'Ungültige Stufe.'; end if;
  update public.profiles set difficulty=new_tier where id=target_user;
end; $$;

create or replace function public.admin_set_start_date(new_start date) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not exists(select 1 from public.profiles where id=auth.uid() and role='admin') then raise exception 'Nur Admins dürfen das.'; end if;
  update public.app_settings set start_date=new_start, updated_at=now() where id=1;
end; $$;

revoke all on function public.finalize_missed_days() from public;
revoke all on function public.spin_ticket(uuid) from public;
revoke all on function public.complete_ticket(uuid) from public;
revoke all on function public.admin_set_difficulty(uuid,smallint) from public;
revoke all on function public.admin_set_start_date(date) from public;
grant execute on function public.finalize_missed_days() to authenticated;
grant execute on function public.spin_ticket(uuid) to authenticated;
grant execute on function public.complete_ticket(uuid) to authenticated;
grant execute on function public.admin_set_difficulty(uuid,smallint) to authenticated;
grant execute on function public.admin_set_start_date(date) to authenticated;

-- Realtime
do $$ begin
  alter publication supabase_realtime add table public.profiles;
exception when duplicate_object then null; when undefined_object then null; end $$;
do $$ begin
  alter publication supabase_realtime add table public.daily_entries;
exception when duplicate_object then null; when undefined_object then null; end $$;
do $$ begin
  alter publication supabase_realtime add table public.penalty_tickets;
exception when duplicate_object then null; when undefined_object then null; end $$;
do $$ begin
  alter publication supabase_realtime add table public.penalty_tasks;
exception when duplicate_object then null; when undefined_object then null; end $$;

-- Admin einmalig vergeben: nach Registrierung deine User-ID aus Authentication > Users kopieren
-- und ausführen:
-- update public.profiles set role='admin' where id='DEINE-USER-UUID';
