-- Vistto · anexos na correção da NC pelo link (migração 49)
-- O líder, ao tratar a NC pelo link, pode anexar até 3 arquivos (PDF, imagem, Word, Excel…) além da foto.
-- • ncs.anexos_correcao: lista [{fid, nome, tipo, tam}] — o conteúdo fica na tabela fotos (como as fotos).
-- • nc_responder com 4 parâmetros (p_anexos). A versão antiga (3 parâmetros) continua valendo para celulares
--   que ainda não atualizaram.
-- • nc_publica passa a devolver os nomes dos anexos já enviados.
-- Limites: 3 arquivos, até 4 MB cada (o app reduz as imagens). Não altera nenhum dado existente.

alter table public.ncs add column if not exists anexos_correcao jsonb not null default '[]'::jsonb;

create or replace function public.nc_responder(p_token text, p_foto text, p_comentario text, p_anexos jsonb) returns boolean
language plpgsql security definer set search_path = public as $$
declare fid uuid; a jsonb; lista jsonb := '[]'::jsonb; aid uuid;
begin
  if p_foto is null or length(p_foto) > 3000000 then raise exception 'Foto inválida'; end if;
  if p_anexos is not null and jsonb_typeof(p_anexos) <> 'array' then raise exception 'Anexos inválidos'; end if;
  if coalesce(jsonb_array_length(p_anexos), 0) > 3 then raise exception 'No máximo 3 anexos'; end if;
  if not exists (select 1 from public.ncs where token = p_token and status in ('aberta', 'vista')) then return false; end if;
  for a in select * from jsonb_array_elements(coalesce(p_anexos, '[]'::jsonb)) loop
    if coalesce(a->>'dados', '') not like 'data:%' or length(a->>'dados') > 5600000 then raise exception 'Anexo inválido ou maior que 4 MB'; end if;
  end loop;
  insert into public.fotos (dados, autor_id) values (p_foto, null) returning id into fid;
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

-- página do líder: devolve também os nomes dos anexos (sem o conteúdo)
create or replace function public.nc_publica(p_token text) returns json
language plpgsql security definer set search_path = public as $$
declare r json;
begin
  update public.ncs set status = 'vista', visto_em = now()
   where token = p_token and status = 'aberta';
  select json_build_object(
    'id', n.id, 'pergunta', n.pergunta, 'descricao', n.descricao, 'status', n.status,
    'prazo', n.prazo, 'responsavel_nome', n.responsavel_nome,
    'frente', f.codigo, 'frente_nome', f.nome, 'obra', o.nome, 'autor', p.nome,
    'foto', ft.dados,
    'fotos', (select coalesce(json_agg(fx.dados order by k.ord), '[]'::json)
               from unnest(coalesce(nullif(n.fotos_ids, '{}'), array[n.foto_id])) with ordinality k(fid, ord)
               join public.fotos fx on fx.id = k.fid),
    'comentario_correcao', n.comentario_correcao, 'equipamento', n.equipamento,
    'anexos', (select coalesce(json_agg(json_build_object('nome', x->>'nome', 'tipo', x->>'tipo', 'tam', x->'tam')), '[]'::json) from jsonb_array_elements(n.anexos_correcao) x),
    'item_id', n.item_id,
    'inspecao', json_build_object(
      'tipo', i.tipo, 'tipo_nome', t.nome, 'modo', t.modo, 'data', i.criado_em,
      'lider_nome', i.lider_nome, 'conformidade', i.conformidade, 'observacoes', i.observacoes,
      'estrutura', case when t.modo = 'formulario' then t.estrutura end,
      'respostas', case when t.modo = 'formulario' then i.respostas end),
    'itens', (select coalesce(json_agg(json_build_object('id', c.id, 'secao', c.secao, 'pergunta', c.pergunta,
                     'resposta', i.respostas ->> c.id) order by c.ordem, c.id), '[]'::json)
                from public.checklist_itens c
               where c.tipo = i.tipo and i.respostas ? c.id),
    'ncs', (select coalesce(json_agg(json_build_object('item_id', x.item_id, 'pergunta', x.pergunta,
                   'status', x.status, 'esta', x.id = n.id)), '[]'::json)
              from public.ncs x where x.inspecao_id = n.inspecao_id))
  into r
  from public.ncs n
  left join public.inspecoes i on i.id = n.inspecao_id
  left join public.tipos_inspecao t on t.id = i.tipo
  left join public.frentes f on f.id = n.frente_id
  left join public.obras o on o.id = n.obra_id
  left join public.profiles p on p.id = n.autor_id
  left join public.fotos ft on ft.id = n.foto_id
  where n.token = p_token;
  return r;
end $$;

notify pgrst, 'reload schema';
