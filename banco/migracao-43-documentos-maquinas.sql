-- Vistto · documentação das máquinas lida do ObraSoft (migração 43)
-- Guarda, por máquina, a situação dos documentos do Controle de Vencimento do ObraSoft (plano de manutenção,
-- OS das manutenções, laudo/ART, CRLV, manual, checklist de aprovação…), com vencimento e aprovação do cliente.
-- É uma cópia de leitura: os dados são lidos no ObraSoft (sem alterar nada lá) e carregados aqui quando o
-- administrador pede a atualização. O app mostra no checklist da máquina; ninguém edita pelo app.

create table if not exists public.equipamento_docs (
  equipamento_id text primary key references public.equipamentos(id) on delete cascade,
  controle text,             -- nome do controle no ObraSoft (ex.: Retroescavadeira - CSP)
  referencia text,           -- como a máquina aparece no ObraSoft
  situacao text,             -- ATENDIDO / NÃO ATENDIDO (ObraSoft)
  aprovacao text,            -- APROVADO / REPROVADO / … (cliente)
  docs jsonb not null default '[]'::jsonb,  -- [{n, tipo:'data'|'atende', venc, resp, ap, obs, na}]
  lido_em timestamptz not null default now()
);

alter table public.equipamento_docs enable row level security;
drop policy if exists ler on public.equipamento_docs;
create policy ler on public.equipamento_docs for select to authenticated using (public.tem_acesso());
drop policy if exists gravar on public.equipamento_docs;
create policy gravar on public.equipamento_docs for all to authenticated
  using (public.meu_papel() = 'admin') with check (public.meu_papel() = 'admin');

notify pgrst, 'reload schema';
