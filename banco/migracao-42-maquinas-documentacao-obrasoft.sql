-- Vistto · checklists de máquinas: documentação sai do campo e vem do ObraSoft (migração 42)
-- Atende às sugestões do Acassio (Retroescavadeira), aplicadas a todas as máquinas com as mesmas perguntas:
-- 1) DESATIVA (não apaga) as perguntas de plano de manutenção, cópia da última manutenção e laudo técnico/ART
--    em 7 checklists de máquinas (19 perguntas). Esses documentos são conferidos no ObraSoft (Controle de
--    Vencimento) e passam a aparecer no app, no cartão da máquina. O histórico das inspeções antigas não muda.
-- 2) Retroescavadeira: ajusta o texto de 5 perguntas para o que o técnico consegue avaliar em campo e inclui
--    "Manual do equipamento em português" (já existe nos outros checklists de máquinas).

update public.checklist_itens set ativo = false where id in ('f024-38', 'f024-39', 'f039-30', 'f039-31', 'f039-32', 'f003-28', 'f003-29', 'f001-24', 'f001-26', 'f001-27', 'f028-38', 'f028-39', 'f028-40', 'f019-27', 'f019-28', 'f019-29', 'f031-19', 'f031-20', 'f031-21');

update public.checklist_itens set pergunta = 'Operador com os EPIs mínimos: capacete e calçado com biqueira (protetor auricular quando fora da cabine ou com a cabine aberta)' where id = 'f019-02';
update public.checklist_itens set pergunta = 'Limpador e esguicho do para-brisa funcionando' where id = 'f019-09';
update public.checklist_itens set pergunta = 'Lança e braço de articulação funcionando, sem folgas nem trincas aparentes, com sistema de travamento' where id = 'f019-15';
update public.checklist_itens set pergunta = 'Concha sem trincas aparentes ou dentes quebrados, com gancho com trava' where id = 'f019-16';
update public.checklist_itens set pergunta = 'Sem vazamentos visíveis nos retentores dos cilindros hidráulicos e nas mangueiras' where id = 'f019-26';

insert into public.checklist_itens (id, tipo, modulo, secao, ordem, pergunta, ativo)
values ('f019-30', 'vme-retroescavadeira-csp', 'base', 'Documentação', 30, 'Manual do equipamento em português', true)
on conflict (id) do update set ativo = true, pergunta = excluded.pergunta, secao = excluded.secao;

select (select count(*) from public.checklist_itens where id in ('f024-38', 'f024-39', 'f039-30', 'f039-31', 'f039-32', 'f003-28', 'f003-29', 'f001-24', 'f001-26', 'f001-27', 'f028-38', 'f028-39', 'f028-40', 'f019-27', 'f019-28', 'f019-29', 'f031-19', 'f031-20', 'f031-21') and ativo = false) as desativadas,
       (select count(*) from public.checklist_itens where tipo = 'vme-retroescavadeira-csp' and ativo) as retro_ativas;
