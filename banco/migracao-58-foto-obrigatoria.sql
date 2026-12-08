-- Migração 58 · foto obrigatória (só câmera) em todas as perguntas do checklist
-- tipos_inspecao.foto_obrigatoria: cada pergunta respondida (Conforme, N/A ou NC) exige foto tirada na hora, sem galeria.
-- Liga no "Ônibus - Externo". Pode ser ligado em outros pelo Painel › Tipos de inspeção › Editar.
alter table public.tipos_inspecao add column if not exists foto_obrigatoria boolean not null default false;
update public.tipos_inspecao set foto_obrigatoria = true where id = 'vme-onibus-outra-cidade';
notify pgrst, 'reload schema';
select id, nome, exclusivo, foto_obrigatoria from public.tipos_inspecao where id = 'vme-onibus-outra-cidade';
