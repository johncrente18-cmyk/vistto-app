-- Migração 53 · Nova área no Canteiro: Pátio de Estocagem
insert into public.frentes (id, obra_id, parent_id, codigo, nome, ordem, ativo)
values ('cant-10', 'ufv-paraiso', 'cant', 'Pátio de Estocagem', 'Canteiro · Pátio de Estocagem', 1210, true)
on conflict (id) do update set nome = excluded.nome, codigo = excluded.codigo, parent_id = excluded.parent_id, ordem = excluded.ordem, ativo = true;

select id, nome, ordem from public.frentes where parent_id = 'cant' order by ordem;
