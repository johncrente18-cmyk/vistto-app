-- Vistto · migração 68 (aplicada em 16/12/2026): pergunta do crachá padronizada
-- Sugestão do Paulo Ricardo (Retroescavadeira f019-01 "NR-11 ou NR-12?"). Decisão do Jhonatan: só "Operador portando o crachá de operador".
update public.checklist_itens set pergunta = 'Operador portando o crachá de operador' where id in ('f019-01','f030-01','f031-01','f038-01','f001-20','f024-33','f033-19','f034-20','f003-20','f018-19','f029-18','f035-20');
update public.checklist_itens set pergunta = 'Operador portando o crachá de operador (dentro da validade)' where id = 'f039-36';
update public.checklist_itens set ativo = false where id = 'f031-17'; -- Trator: ficaria duplicada com f031-01
update public.checklist_itens set pergunta = 'Operador com vestimenta correta (uniforme)' where id = 'f038-23'; -- Motoniveladora: crachá já está em f038-01
