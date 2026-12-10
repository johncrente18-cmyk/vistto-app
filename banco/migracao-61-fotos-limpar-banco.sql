-- Migração 61 · tira do banco as fotos que já estão no Storage (conferidas pelo tamanho do arquivo)
-- Só limpa quando o arquivo existe no Storage com o mesmo tamanho da foto. Fotos de NC ficam no banco.
create or replace function public.fotos_limpar_banco() returns integer language plpgsql security definer set search_path = public, storage as $$
declare n integer;
begin
  with ok as (
    select f.id from public.fotos f join storage.objects o on o.bucket_id = 'fotos' and o.name = f.caminho
     where f.caminho is not null and f.dados is not null and f.dados like 'data:%;base64,%'
       and (o.metadata->>'size')::bigint = length(split_part(f.dados, ',', 2)) * 3 / 4 - (case when right(f.dados, 2) = '==' then 2 when right(f.dados, 1) = '=' then 1 else 0 end)
       and not exists (select 1 from public.ncs n where n.foto_id = f.id or n.foto_correcao_id = f.id or f.id = any(n.fotos_ids)))
  update public.fotos f set dados = null from ok where f.id = ok.id;
  get diagnostics n = row_count; return n;
end $$;
revoke all on function public.fotos_limpar_banco() from public, anon, authenticated;

create extension if not exists pg_cron;
select cron.unschedule('vistto-fotos-limpar') where exists (select 1 from cron.job where jobname = 'vistto-fotos-limpar');
select cron.schedule('vistto-fotos-limpar', '10 6 * * *', $$select public.fotos_limpar_banco()$$);  -- 03h10 de Brasília

select public.fotos_limpar_banco() as fotos_tiradas_do_banco,
       (select count(*) from public.fotos where dados is not null) as ainda_no_banco;
