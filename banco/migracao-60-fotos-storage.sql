-- Migração 60 · fotos no Storage do Supabase
-- As fotos novas vão como arquivo para o bucket privado "fotos"; o banco guarda só o caminho (fotos.caminho).
-- Fotos de NC continuam no banco (o link público da NC lê de lá). Nada é apagado aqui.
alter table public.fotos alter column dados drop not null;
alter table public.fotos add column if not exists caminho text;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'fotos_dados_ou_caminho') then
    alter table public.fotos add constraint fotos_dados_ou_caminho check (dados is not null or caminho is not null) not valid;
  end if;
end $$;

insert into storage.buckets (id, name, public, file_size_limit)
values ('fotos', 'fotos', false, 26214400)
on conflict (id) do update set public = false, file_size_limit = excluded.file_size_limit;

drop policy if exists "vistto_fotos_ler" on storage.objects;
create policy "vistto_fotos_ler" on storage.objects for select to authenticated
  using (bucket_id = 'fotos' and (public.e_equipe() or owner = auth.uid()));
drop policy if exists "vistto_fotos_enviar" on storage.objects;
create policy "vistto_fotos_enviar" on storage.objects for insert to authenticated
  with check (bucket_id = 'fotos' and public.e_equipe());
drop policy if exists "vistto_fotos_apagar" on storage.objects;
create policy "vistto_fotos_apagar" on storage.objects for delete to authenticated
  using (bucket_id = 'fotos' and public.meu_papel() = 'admin');

-- o caminho só pode ser gravado por quem pode criar fotos (mesma regra da tabela)
drop policy if exists "caminho_foto" on public.fotos;
create policy "caminho_foto" on public.fotos for update to authenticated
  using (public.meu_papel() = 'admin') with check (public.meu_papel() = 'admin');

-- lista de fotos que ainda estão só no banco e podem ir para o Storage (não inclui fotos de NC)
create or replace function public.fotos_para_storage(p_lim int default 40)
returns table (id uuid) language sql stable security definer set search_path = public as $$
  select f.id from public.fotos f
   where public.meu_papel() = 'admin' and f.caminho is null and f.dados is not null
     and not exists (select 1 from public.ncs n where n.foto_id = f.id or n.foto_correcao_id = f.id or f.id = any(n.fotos_ids))
   order by f.criado_em limit greatest(1, least(p_lim, 500));
$$;
grant execute on function public.fotos_para_storage(int) to authenticated;

notify pgrst, 'reload schema';
select (select count(*) from public.fotos) as fotos, (select count(*) from public.fotos f where f.caminho is null and not exists (select 1 from public.ncs n where n.foto_id = f.id or n.foto_correcao_id = f.id or f.id = any(n.fotos_ids))) as a_copiar, (select public from storage.buckets where id = 'fotos') as bucket_publico;
