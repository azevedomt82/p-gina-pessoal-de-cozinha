-- Correr DEPOIS de entrares no site pela primeira vez.
-- Troca o email pelo teu e carrega em Run.
insert into public.admins (user_id)
select id from auth.users where email = 'O_TEU_EMAIL@exemplo.com'
on conflict do nothing;
