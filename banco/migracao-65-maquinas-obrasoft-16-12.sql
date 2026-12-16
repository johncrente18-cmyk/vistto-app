-- Vistto · migração 65: máquinas com a leitura do ObraSoft de 16/12/2026 09h51 (só leitura no ObraSoft)
begin;
update public.equipamentos set descricao = 'BRANCO BD 700E / MOTOBOMBA 06 / DC1240918A / 0524', origem = 'ObraSoft · Controle de Vencimentos · Motobomba CSP (lido em 16/12/2026 09h51)', ativo = true where id = 'eq-dc1240918a';
update public.equipamentos set descricao = 'BRANCO BD 700E / MOTOBOMBA 08 / DC1250411A / 0492', origem = 'ObraSoft · Controle de Vencimentos · Motobomba CSP (lido em 16/12/2026 09h51)', ativo = true where id = 'eq-dc1250411a';
insert into public.equipamentos (id, tipo, prefixo, modelo, serie, descricao, ativo, origem) values ('eq-uwn9j01', 'vme-carros-leve-e-4x4-csp', 'UWN9J01', 'FIAT STRADA FREEDOM CD13', 'UWN9J01', 'FIAT STRADA FREEDOM CD13 / UWN9J01 / 1130', true, 'ObraSoft · Controle de Vencimentos · Carros Leve e 4x4 - CSP (lido em 16/12/2026 09h51)') on conflict (id) do nothing;
insert into public.equipamentos (id, tipo, prefixo, modelo, serie, descricao, ativo, origem) values ('eq-rtq7j21', 'vme-carros-leve-e-4x4-csp', 'RTQ7J21', 'I TOYOTA HILUX', 'RTQ7J21', 'I TOYOTA HILUX / RTQ7J21 / 8AJDA3CD1N1824281', true, 'ObraSoft · Controle de Vencimentos · Carros Leve e 4x4 - CSP (lido em 16/12/2026 09h51)') on conflict (id) do nothing;
insert into public.equipamentos (id, tipo, prefixo, modelo, serie, descricao, ativo, origem) values ('eq-1169', 'vme-equipamentos-csp', '1169', 'LAMASAU AQUECEDOR DE ASFALTO', '1169', 'LAMASAU AQUECEDOR DE ASFALTO / 1169 / 779', true, 'ObraSoft · Controle de Vencimentos · Equipamentos - CSP (lido em 16/12/2026 09h51)') on conflict (id) do nothing;
select (select count(*) from public.equipamentos where ativo) as ativas_agora, (select count(*) from public.equipamentos) as total;
commit;
