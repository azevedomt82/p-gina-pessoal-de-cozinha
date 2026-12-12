-- Caderno de Receitas — avisos no WhatsApp do João (via CallMeBot)
-- 1) Colar tudo no SQL Editor e Run.
-- 2) Depois, correr o bloco do fim com o teu número e a apikey do CallMeBot.

create extension if not exists pg_net with schema extensions;

-- Sítio privado: a API do site não chega aqui
create schema if not exists privado;
revoke all on schema privado from public, anon, authenticated;
create table if not exists privado.config (chave text primary key, valor text not null);

create or replace function privado.urlencode(t text) returns text
language plpgsql immutable set search_path = '' as $$
declare b bytea := convert_to(t, 'UTF8'); r text := ''; c int;
begin
  for i in 0 .. length(b) - 1 loop
    c := get_byte(b, i);
    if (c between 48 and 57) or (c between 65 and 90) or (c between 97 and 122) or c in (45, 46, 95, 126)
      then r := r || chr(c);
      else r := r || '%' || upper(lpad(to_hex(c), 2, '0'));
    end if;
  end loop;
  return r;
end $$;

create or replace function privado.avisa(texto text) returns void
language plpgsql security definer set search_path = '' as $$
declare v_tel text; v_key text;
begin
  select valor into v_tel from privado.config where chave = 'whatsapp_telefone';
  select valor into v_key from privado.config where chave = 'whatsapp_apikey';
  if v_tel is null or v_key is null then return; end if;
  perform net.http_get(url := 'https://api.callmebot.com/whatsapp.php?phone=' || privado.urlencode(v_tel)
    || '&text=' || privado.urlencode(texto) || '&apikey=' || privado.urlencode(v_key));
exception when others then
  null; -- um aviso falhado nunca impede o registo ou o envio da receita
end $$;

-- Novo registo (quando a pessoa grava o nome pela primeira vez)
create or replace function privado.aviso_registo() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  perform privado.avisa('👤 Novo registo no Caderno de Receitas: ' || coalesce(new.nome, 'sem nome'));
  return new;
end $$;

drop trigger if exists aviso_registo on public.perfis;
create trigger aviso_registo after insert on public.perfis
  for each row execute function privado.aviso_registo();

-- Receita nova enviada
create or replace function privado.aviso_receita() returns trigger
language plpgsql security definer set search_path = '' as $$
declare v_nome text;
begin
  select nome into v_nome from public.perfis where id = new.user_id;
  perform privado.avisa('🍳 Receita nova no Caderno: «' || new.titulo || '», de ' || coalesce(v_nome, 'alguém')
    || E'.\nVer: https://azevedomt82.github.io/p-gina-pessoal-de-cozinha/#admin');
  return new;
end $$;

drop trigger if exists aviso_receita on public.submissoes;
create trigger aviso_receita after insert on public.submissoes
  for each row execute function privado.aviso_receita();

-- ===== Depois de teres a apikey, corre só isto (com os teus dados) =====
-- insert into privado.config (chave, valor) values
--   ('whatsapp_telefone', '+351912345678'),
--   ('whatsapp_apikey', '123456')
-- on conflict (chave) do update set valor = excluded.valor;
--
-- Para testar: select privado.avisa('Teste do Caderno 👋');
