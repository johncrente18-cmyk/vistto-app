-- Migração 57 · renomeia o checklist exclusivo para "Ônibus - Externo" (pedido do Jhonatan em 08/12)
update public.tipos_inspecao set nome = 'Ônibus - Externo' where id = 'vme-onibus-outra-cidade';
select id, nome, exclusivo, ativo from public.tipos_inspecao where id = 'vme-onibus-outra-cidade';
