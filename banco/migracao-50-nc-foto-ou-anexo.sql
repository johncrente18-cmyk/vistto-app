-- Vistto · correção da NC pelo link: foto OU anexo (migração 50)
-- A foto da correção deixa de ser obrigatória quando o líder manda pelo menos um anexo (PDF, imagem, documento).
-- Sem foto e sem anexo, continua recusando. Só muda a função nc_responder de 4 parâmetros; nenhum dado é alterado.

create or replace function public.nc_responder(p_token text, p_foto text, p_comentario text, p_anexos jsonb) returns boolean
language plpgsql security definer set search_path = public as $$
declare fid uuid; a jsonb; lista jsonb := '[]'::jsonb; aid uuid;
begin
  if p_foto is null and coalesce(jsonb_array_length(p_anexos), 0) = 0 then raise exception 'Envie uma foto ou um anexo da correção'; end if;
  if p_foto is not null and length(p_foto) > 3000000 then raise exception 'Foto inválida'; end if;
  if p_anexos is not null and jsonb_typeof(p_anexos) <> 'array' then raise exception 'Anexos inválidos'; end if;
  if coalesce(jsonb_array_length(p_anexos), 0) > 3 then raise exception 'No máximo 3 anexos'; end if;
  if not exists (select 1 from public.ncs where token = p_token and status in ('aberta', 'vista')) then return false; end if;
  for a in select * from jsonb_array_elements(coalesce(p_anexos, '[]'::jsonb)) loop
    if coalesce(a->>'dados', '') not like 'data:%' or length(a->>'dados') > 5600000 then raise exception 'Anexo inválido ou maior que 4 MB'; end if;
  end loop;
  if p_foto is not null then insert into public.fotos (dados, autor_id) values (p_foto, null) returning id into fid; end if;
  for a in select * from jsonb_array_elements(coalesce(p_anexos, '[]'::jsonb)) loop
    insert into public.fotos (dados, autor_id) values (a->>'dados', null) returning id into aid;
    lista := lista || jsonb_build_array(jsonb_build_object('fid', aid, 'nome', left(coalesce(a->>'nome', 'anexo'), 120),
      'tipo', left(coalesce(a->>'tipo', ''), 80), 'tam', (length(a->>'dados') * 3 / 4)));
  end loop;
  update public.ncs set status = 'corrigida', foto_correcao_id = fid, comentario_correcao = p_comentario,
         corrigido_em = now(), anexos_correcao = lista
   where token = p_token;
  return true;
end $$;
grant execute on function public.nc_responder(text, text, text, jsonb) to anon, authenticated;

notify pgrst, 'reload schema';
