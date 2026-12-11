-- Vistto · migração 62: máquinas com a leitura do ObraSoft de 11/12/2026 10h02 (só leitura no ObraSoft)
begin;
update public.equipamentos set descricao = 'VW SAVEIRO CS RB / TYE4I56 / 171 / 171', origem = 'ObraSoft · Controle de Vencimentos · Carros Leve e 4x4 - CSP (lido em 11/12/2026 10h02)', ativo = true where id = 'eq-tye4i56';
update public.equipamentos set descricao = 'MBENZ MPOLO VIAGGIO FR / RTM3G59 / 0217 / ONB-22', origem = 'ObraSoft · Controle de Vencimentos · Ônibus - CSP (lido em 11/12/2026 10h02)', ativo = true where id = 'eq-rtm3g59';
update public.equipamentos set descricao = 'Cummins CUM051 / GE-08 / 0430', origem = 'ObraSoft · Controle de Vencimentos · Gerador - CSP (lido em 11/12/2026 10h02)', ativo = true where id = 'eq-gerador-ge-08';

select (select count(*) from public.equipamentos where ativo) as ativas_agora, (select count(*) from public.equipamentos) as total;
commit;
