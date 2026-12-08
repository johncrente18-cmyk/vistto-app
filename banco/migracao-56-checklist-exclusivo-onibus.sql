-- Migração 56 · Checklist exclusivo + "Ônibus - Outra cidade"
-- 1) tipos_inspecao.exclusivo: o checklist só aparece no app para quem tiver o tipo em profiles.extras.so_tipos
--    (marcado no Painel › Gestão de Pessoas › Editar usuário). Admin e supervisor continuam vendo tudo.
-- 2) novo tipo vme-onibus-outra-cidade, cópia das perguntas ativas do Ônibus - CSP (vme-onibus-csp).
alter table public.tipos_inspecao add column if not exists exclusivo boolean not null default false;

insert into public.tipos_inspecao (id, nome, descricao, usa_atividade, ordem, ativo, modo, grupo, exclusivo)
values ('vme-onibus-outra-cidade', 'Ônibus - Outra cidade', 'Checklist exclusivo · identifique o ônibus com placa, prefixo e empresa', false,
  coalesce((select ordem from public.tipos_inspecao where id = 'vme-onibus-csp'), 104) + 1, true, 'checklist', 'veiculos', true)
on conflict (id) do update set nome = excluded.nome, descricao = excluded.descricao, exclusivo = true, ativo = true, grupo = 'veiculos';

insert into public.checklist_itens (id, tipo, modulo, secao, ordem, pergunta, ativo)
select replace(i.id, 'onb', 'oxc'), 'vme-onibus-outra-cidade', i.modulo, i.secao, i.ordem, i.pergunta, true
from public.checklist_itens i where i.tipo = 'vme-onibus-csp' and i.ativo
on conflict (id) do update set secao = excluded.secao, ordem = excluded.ordem, pergunta = excluded.pergunta, ativo = true;

notify pgrst, 'reload schema';
select (select count(*) from public.checklist_itens where tipo = 'vme-onibus-outra-cidade' and ativo) as perguntas_novas,
       (select count(*) from public.checklist_itens where tipo = 'vme-onibus-csp' and ativo) as perguntas_csp,
       (select json_agg(tgname) from pg_trigger where tgrelid = 'public.profiles'::regclass and not tgisinternal) as gatilhos_profiles;
