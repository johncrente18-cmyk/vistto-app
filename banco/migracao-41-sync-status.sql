-- Vistto · sincronização da equipe (migração 41)
-- Cada celular informa, ao sincronizar, a hora do contato e o que ainda está guardado no aparelho
-- (inspeções, fotos, registros recusados). Administrador e supervisor veem todos no Painel e no Radar.
-- Uma linha por pessoa (a última situação). Não altera nenhuma tabela existente.

create table if not exists public.sync_status (
  user_id uuid primary key default auth.uid() references public.profiles(id) on delete cascade,
  contato_em timestamptz,          -- última vez que o aparelho falou com o servidor
  ok_em timestamptz,               -- última vez que a fila do aparelho ficou vazia
  fila_inspecoes int not null default 0,
  fila_fotos int not null default 0,
  fila_total int not null default 0,
  fila_desde timestamptz,          -- inspeção mais antiga ainda no aparelho
  falhas int not null default 0,   -- registros recusados pelo servidor
  erro text,
  versao text,
  aparelho text,
  fase text
);

alter table public.sync_status enable row level security;
drop policy if exists ler on public.sync_status;
create policy ler on public.sync_status for select to authenticated
  using (user_id = auth.uid() or public.meu_papel() in ('admin', 'supervisor'));
drop policy if exists gravar on public.sync_status;
create policy gravar on public.sync_status for insert to authenticated with check (user_id = auth.uid());
drop policy if exists atualizar on public.sync_status;
create policy atualizar on public.sync_status for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

notify pgrst, 'reload schema';
