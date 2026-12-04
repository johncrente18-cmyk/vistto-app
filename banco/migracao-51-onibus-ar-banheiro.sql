-- Migração 51 · Checklist Ônibus CSP: perguntas de ar-condicionado e banheiro
-- Nova seção "Conforto e Higiene" no fim do checklist (vme-onibus-csp).
insert into checklist_itens (id, tipo, modulo, secao, ordem, pergunta, ativo) values
  ('onb17', 'vme-onibus-csp', 'base', 'Conforto e Higiene', 17, 'O ar-condicionado está funcionando e mantém o ambiente climatizado?', true),
  ('onb18', 'vme-onibus-csp', 'base', 'Conforto e Higiene', 18, 'Possui banheiro disponível, limpo e em condições de uso?', true)
on conflict (id) do update set secao = excluded.secao, ordem = excluded.ordem, pergunta = excluded.pergunta, ativo = true;

select id, secao, ordem, pergunta from checklist_itens where tipo = 'vme-onibus-csp' and ativo order by ordem;
