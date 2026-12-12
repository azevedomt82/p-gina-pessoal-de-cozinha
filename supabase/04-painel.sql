-- Caderno de Receitas — painel do João (só o admin consegue usar estas funções)
-- Colar no SQL Editor e Run. Pode correr-se mais do que uma vez.

-- Números gerais
create or replace function public.admin_resumo() returns json
language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.is_admin() then raise exception 'só para o admin'; end if;
  return json_build_object(
    'pessoas',        (select count(*) from auth.users where email_confirmed_at is not null),
    'por_confirmar',  (select count(*) from auth.users where email_confirmed_at is null),
    'novas_7d',       (select count(*) from auth.users where email_confirmed_at is not null and created_at > now() - interval '7 days'),
    'ativas_7d',      (select count(*) from auth.users where last_sign_in_at > now() - interval '7 days'),
    'favoritos',      (select count(*) from public.favoritos),
    'notas',          (select count(*) from public.notas),
    'recebidas',      (select count(*) from public.submissoes),
    'pendentes',      (select count(*) from public.submissoes where estado = 'pendente'),
    'publicadas',     (select count(*) from public.submissoes where estado = 'publicada')
  );
end $$;

-- Quem se registou e o que faz (as notas em si continuam privadas: só se conta quantas há)
create or replace function public.admin_pessoas()
returns table (id uuid, email text, nome text, telemovel text, criado timestamptz, ultimo_login timestamptz,
               confirmado boolean, favoritos bigint, notas bigint, receitas bigint)
language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.is_admin() then raise exception 'só para o admin'; end if;
  return query
    select u.id, u.email::text, p.nome, p.telemovel, u.created_at, u.last_sign_in_at,
           u.email_confirmed_at is not null,
           (select count(*) from public.favoritos f where f.user_id = u.id),
           (select count(*) from public.notas n where n.user_id = u.id),
           (select count(*) from public.submissoes s where s.user_id = u.id)
    from auth.users u left join public.perfis p on p.id = u.id
    order by u.created_at desc;
end $$;

-- Receitas mais guardadas nos favoritos e com mais notas
create or replace function public.admin_populares()
returns table (receita text, favoritos bigint, notas bigint)
language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.is_admin() then raise exception 'só para o admin'; end if;
  return query
    select r.receita,
           (select count(*) from public.favoritos f where f.receita = r.receita),
           (select count(*) from public.notas n where n.receita = r.receita)
    from (select f.receita from public.favoritos f union select n.receita from public.notas n) r
    order by 2 desc, 3 desc
    limit 15;
end $$;

revoke execute on function public.admin_resumo(), public.admin_pessoas(), public.admin_populares() from public, anon;
grant execute on function public.admin_resumo(), public.admin_pessoas(), public.admin_populares() to authenticated;
