-- Migração 54 · Retroescavadeira - CSP: sugestões do Josimar (05 e 07/12)
-- f019-03 (uniforme) sai e o uniforme passa para a f019-02; f019-23 (martelete) sai. Concha já é a f019-16.
update public.checklist_itens set ativo = false where tipo = 'vme-retroescavadeira-csp' and id in ('f019-03', 'f019-23');
update public.checklist_itens set pergunta = 'Operador com uniforme e os EPIs mínimos: capacete e calçado com biqueira (protetor auricular quando fora da cabine ou com a cabine aberta)'
 where tipo = 'vme-retroescavadeira-csp' and id = 'f019-02';

select json_agg(id || ' · ' || pergunta order by ordem) filter (where ativo) as ativas, count(*) filter (where ativo) as n
from public.checklist_itens where tipo = 'vme-retroescavadeira-csp';
