-- Vistto · fotos nas respostas "Conforme" dos checklists clássicos (migração 33)
-- Guarda, por pergunta, as fotos tiradas quando a resposta foi Conforme: { "<item_id>": ["<foto_id>", ...] }.
-- (Os formulários já guardam fotos dentro de "respostas".) Só acrescenta uma coluna; não altera dados existentes.
alter table public.inspecoes add column if not exists fotos_itens jsonb;
notify pgrst, 'reload schema';
select column_name, data_type from information_schema.columns where table_name = 'inspecoes' and column_name = 'fotos_itens';
