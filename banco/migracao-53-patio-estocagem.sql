-- Migração 53 · Novas áreas no Canteiro: Pátio de Estocagem e Logística - Pátio de Estocagem
insert into public.frentes (id, obra_id, parent_id, codigo, nome, ordem, ativo) values
  ('cant-10', 'ufv-paraiso', 'cant', 'Pátio de Estocagem', 'Canteiro · Pátio de Estocagem', 1210, true),
  ('cant-11', 'ufv-paraiso', 'cant', 'Logística - Pátio de Estocagem', 'Canteiro · Logística - Pátio de Estocagem', 1211, true)
on conflict (id) do update set nome = excluded.nome, codigo = excluded.codigo, parent_id = excluded.parent_id, ordem = excluded.ordem, ativo = true;

select json_agg(nome order by ordem) as canteiro from public.frentes where parent_id = 'cant';
