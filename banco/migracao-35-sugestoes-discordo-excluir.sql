-- Vistto · Sugestões: 👎 Discordo e excluir/responder também pelo supervisor (migração 35)
-- 1) O voto de cada pessoa passa a ser 👍 (1) ou 👎 (-1). Os votos que já existem continuam como 👍.
-- 2) Supervisor também pode excluir e responder sugestões (antes só o administrador).
-- Só acrescenta uma coluna e ajusta permissões; não apaga nem altera dados.
alter table public.sugestao_apoios add column if not exists voto smallint not null default 1;
alter table public.sugestao_apoios drop constraint if exists sugestao_apoios_voto_chk;
alter table public.sugestao_apoios add constraint sugestao_apoios_voto_chk check (voto in (1, -1));

create or replace function public.sugestoes_protege() returns trigger
language plpgsql security definer set search_path = public as $$
declare visto boolean := new.visto_autor;
begin
  if coalesce(public.meu_papel(), '') not in ('admin', 'supervisor') then
    new := old;
    if old.autor_id = auth.uid() then new.visto_autor := visto; end if;
  elsif new.status is distinct from old.status or new.resposta is distinct from old.resposta then
    new.respondido_por := auth.uid(); new.respondido_em := now(); new.visto_autor := false;
  end if;
  new.atualizado_em := now();
  return new;
end $$;

drop policy if exists atualizar on public.sugestoes;
create policy atualizar on public.sugestoes for update to authenticated
  using (public.e_equipe() and (autor_id = auth.uid() or public.meu_papel() in ('admin', 'supervisor')))
  with check (public.e_equipe());
drop policy if exists apagar on public.sugestoes;
create policy apagar on public.sugestoes for delete to authenticated using (public.meu_papel() in ('admin', 'supervisor'));

notify pgrst, 'reload schema';
select (select count(*) from public.sugestao_apoios where voto = 1) votos_apoio,
       (select string_agg(policyname || ':' || cmd, ', ') from pg_policies where tablename = 'sugestoes') regras;
