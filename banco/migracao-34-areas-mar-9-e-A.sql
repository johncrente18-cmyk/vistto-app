-- Vistto · áreas que faltavam nos MARs (migração 34)
-- O mapa 3D (layout de acesso da UFV Paraíso) tem 10 áreas por MAR: .1 a .9 e .A.
-- O cadastro tinha só .1 a .8. Aqui entram as 16 que faltavam (X.9 e X.A de cada MAR).
-- Só inclui; não altera nem apaga nenhuma área existente.
insert into public.frentes (id, obra_id, parent_id, codigo, nome, ordem, ativo) values
  ('mar-1-9', 'ufv-paraiso', 'mar-1', '1.9', 'MAR 1 · 1.9', 109, true),
  ('mar-1-a', 'ufv-paraiso', 'mar-1', '1.A', 'MAR 1 · 1.A', 110, true),
  ('mar-2-9', 'ufv-paraiso', 'mar-2', '2.9', 'MAR 2 · 2.9', 209, true),
  ('mar-2-a', 'ufv-paraiso', 'mar-2', '2.A', 'MAR 2 · 2.A', 210, true),
  ('mar-3-9', 'ufv-paraiso', 'mar-3', '3.9', 'MAR 3 · 3.9', 309, true),
  ('mar-3-a', 'ufv-paraiso', 'mar-3', '3.A', 'MAR 3 · 3.A', 310, true),
  ('mar-4-9', 'ufv-paraiso', 'mar-4', '4.9', 'MAR 4 · 4.9', 409, true),
  ('mar-4-a', 'ufv-paraiso', 'mar-4', '4.A', 'MAR 4 · 4.A', 410, true),
  ('mar-5-9', 'ufv-paraiso', 'mar-5', '5.9', 'MAR 5 · 5.9', 509, true),
  ('mar-5-a', 'ufv-paraiso', 'mar-5', '5.A', 'MAR 5 · 5.A', 510, true),
  ('mar-6-9', 'ufv-paraiso', 'mar-6', '6.9', 'MAR 6 · 6.9', 609, true),
  ('mar-6-a', 'ufv-paraiso', 'mar-6', '6.A', 'MAR 6 · 6.A', 610, true),
  ('mar-7-9', 'ufv-paraiso', 'mar-7', '7.9', 'MAR 7 · 7.9', 709, true),
  ('mar-7-a', 'ufv-paraiso', 'mar-7', '7.A', 'MAR 7 · 7.A', 710, true),
  ('mar-8-9', 'ufv-paraiso', 'mar-8', '8.9', 'MAR 8 · 8.9', 809, true),
  ('mar-8-a', 'ufv-paraiso', 'mar-8', '8.A', 'MAR 8 · 8.A', 810, true)
on conflict (id) do nothing;
select p.nome as mar, string_agg(f.codigo, ' ' order by f.ordem) as areas, count(*) as total
  from public.frentes f join public.frentes p on p.id = f.parent_id
 where p.id like 'mar-%' group by p.nome, p.ordem order by p.ordem;
