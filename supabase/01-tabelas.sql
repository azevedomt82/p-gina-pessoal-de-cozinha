-- Caderno de Receitas — base de dados no Supabase
-- Colar no SQL Editor do Supabase e carregar em Run. Pode correr-se mais do que uma vez.

-- Perfis: nome e telemóvel (para o João responder no WhatsApp)
create table if not exists public.perfis (
  id uuid primary key references auth.users on delete cascade,
  nome text check (char_length(nome) <= 80),
  telemovel text check (char_length(telemovel) <= 20),
  criado timestamptz not null default now()
);

-- Quem é administrador (o João)
create table if not exists public.admins (
  user_id uuid primary key references auth.users on delete cascade
);

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.admins where user_id = auth.uid())
$$;

-- Favoritos de cada pessoa
create table if not exists public.favoritos (
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  receita text not null check (char_length(receita) <= 120),
  criado timestamptz not null default now(),
  primary key (user_id, receita)
);

-- Notas privadas de cada pessoa em cada receita
create table if not exists public.notas (
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  receita text not null check (char_length(receita) <= 120),
  texto text not null check (char_length(texto) <= 5000),
  atualizado timestamptz not null default now(),
  primary key (user_id, receita)
);

-- Receitas enviadas pelos utilizadores, à espera do João
create table if not exists public.submissoes (
  id bigint generated always as identity primary key,
  user_id uuid default auth.uid() references public.perfis on delete set null,
  titulo text not null check (char_length(titulo) between 2 and 120),
  cozinha text check (char_length(cozinha) <= 40),
  doses int check (doses between 1 and 50),
  tempo text check (char_length(tempo) <= 40),
  ingredientes text not null check (char_length(ingredientes) <= 10000),
  passos text not null check (char_length(passos) <= 20000),
  notas text check (char_length(notas) <= 5000),
  estado text not null default 'pendente' check (estado in ('pendente','aprovada','publicada','rejeitada')),
  criado timestamptz not null default now()
);

-- Segurança: cada um só vê e mexe no que é seu; o admin vê tudo o que precisa
alter table public.perfis enable row level security;
alter table public.admins enable row level security;
alter table public.favoritos enable row level security;
alter table public.notas enable row level security;
alter table public.submissoes enable row level security;

drop policy if exists "perfil: ver" on public.perfis;
drop policy if exists "perfil: criar" on public.perfis;
drop policy if exists "perfil: mudar" on public.perfis;
create policy "perfil: ver" on public.perfis for select to authenticated using (id = (select auth.uid()) or (select public.is_admin()));
create policy "perfil: criar" on public.perfis for insert to authenticated with check (id = (select auth.uid()));
create policy "perfil: mudar" on public.perfis for update to authenticated using (id = (select auth.uid())) with check (id = (select auth.uid()));

drop policy if exists "admins: ver o próprio" on public.admins;
create policy "admins: ver o próprio" on public.admins for select to authenticated using (user_id = (select auth.uid()));

drop policy if exists "favoritos: os meus" on public.favoritos;
create policy "favoritos: os meus" on public.favoritos for all to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

drop policy if exists "notas: as minhas" on public.notas;
create policy "notas: as minhas" on public.notas for all to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

drop policy if exists "submissões: ver" on public.submissoes;
drop policy if exists "submissões: enviar" on public.submissoes;
drop policy if exists "submissões: admin muda" on public.submissoes;
drop policy if exists "submissões: apagar" on public.submissoes;
create policy "submissões: ver" on public.submissoes for select to authenticated using (user_id = (select auth.uid()) or (select public.is_admin()));
create policy "submissões: enviar" on public.submissoes for insert to authenticated with check (user_id = (select auth.uid()) and estado = 'pendente');
create policy "submissões: admin muda" on public.submissoes for update to authenticated using ((select public.is_admin())) with check ((select public.is_admin()));
create policy "submissões: apagar" on public.submissoes for delete to authenticated using ((select public.is_admin()) or (user_id = (select auth.uid()) and estado = 'pendente'));

-- Acesso pela API só para quem tem sessão iniciada
grant usage on schema public to authenticated;
grant select, insert, update on public.perfis to authenticated;
grant select on public.admins to authenticated;
grant select, insert, update, delete on public.favoritos, public.notas, public.submissoes to authenticated;
revoke all on public.perfis, public.admins, public.favoritos, public.notas, public.submissoes from anon;
revoke execute on function public.is_admin() from public, anon;
grant execute on function public.is_admin() to authenticated;
