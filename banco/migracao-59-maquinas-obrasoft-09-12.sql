-- Vistto · migração 59: máquinas com a leitura do ObraSoft de 09/12/2026 14h38 (só leitura no ObraSoft)
begin;
update public.equipamentos set descricao = 'VOLVO VM 360 6X4 R / UVK9I53 / CB-26 / 1124', origem = 'ObraSoft · Controle de Vencimentos · Caminhão Basculante CSP (lido em 09/12/2026 14h38)', ativo = true where id = 'eq-uvk9i53';
update public.equipamentos set descricao = 'VOLVO VM 360 6X4 R / UVM7I84 / CB-27 / 1125', origem = 'ObraSoft · Controle de Vencimentos · Caminhão Basculante CSP (lido em 09/12/2026 14h38)', ativo = true where id = 'eq-uvm7i84';
update public.equipamentos set descricao = 'Branco B4T 3500 / 2403X13959 / GE-01 / 1127', origem = 'ObraSoft · Controle de Vencimentos · Gerador - CSP (lido em 09/12/2026 14h38)', ativo = true where id = 'eq-2403x13959';
insert into public.equipamentos (id, tipo, prefixo, modelo, serie, descricao, ativo, origem) values ('eq-sbs3d23', 'vme-carros-leve-e-4x4-csp', 'SBS3D23', 'FIAT FIORINO ENDURANCE', 'SBS3D23', 'FIAT FIORINO ENDURANCE / SBS3D23', true, 'ObraSoft · Controle de Vencimentos · Carros Leve e 4x4 - CSP (lido em 09/12/2026 14h38)') on conflict (id) do nothing;
insert into public.equipamentos (id, tipo, prefixo, modelo, serie, descricao, ativo, origem) values ('eq-uvy6a27', 'vme-carros-leve-e-4x4-csp', 'UVY6A27', 'HUYNDAI HB20 10M COMFORT', 'UVY6A27', 'HUYNDAI HB20 10M COMFORT / UVY6A27 / 1126', true, 'ObraSoft · Controle de Vencimentos · Carros Leve e 4x4 - CSP (lido em 09/12/2026 14h38)') on conflict (id) do nothing;
select (select count(*) from public.equipamentos where ativo) as ativas_agora, (select count(*) from public.equipamentos) as total;
commit;
