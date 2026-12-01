-- Vistto · rastreio de acessórios de içamento pela tag (migração 37)
-- Manilhas, cintas e cabos de aço do Munck são cadastrados na primeira inspeção pelo número da tag presa neles.
-- Cada inspeção registra o resultado de cada tag (aprovada, reprovada ou não encontrada) e em qual máquina ela estava.
--   • A equipe lê e cadastra.
--   • Técnico só atualiza o que a inspeção confere (máquina atual, última inspeção) e pode REPROVAR;
--     tag, tipo, capacidade, certificado, fabricante, voltar ao uso e desativar: só administrador.
-- Não altera nenhuma tabela existente.

create table if not exists public.acessorios (
  id text primary key,                    -- 'ac:<obra>:<tipo>:<tag normalizada>'
  obra_id text references public.obras(id),
  tipo text not null check (tipo in ('manilha', 'cinta', 'cabo')),
  tag text not null,                      -- como está escrito na tag
  tag_norm text generated always as (upper(regexp_replace(tag, '[^0-9A-Za-z]', '', 'g'))) stored,
  capacidade text,                        -- carga de trabalho: 2 t, 3,25 t …
  comprimento text,                       -- cinta e cabo
  bitola text,                            -- cabo de aço
  certificado text,
  fabricante text,
  foto_id uuid,                           -- foto da tag / etiqueta (cadastro)
  status text not null default 'uso' check (status in ('uso', 'reprovado')),
  motivo_reprovacao text,
  reprovado_em timestamptz,
  equipamento_id text,                    -- máquina onde estava na última inspeção
  equipamento text,
  ultima_inspecao_id uuid,
  ultima_inspecao_em timestamptz,
  ultima_inspecao_por uuid,
  obs text,
  ativo boolean not null default true,
  criado_por uuid default auth.uid() references public.profiles(id),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now()
);
create index if not exists acessorios_tag_idx on public.acessorios (obra_id, tipo, tag_norm);
create index if not exists acessorios_eq_idx on public.acessorios (equipamento_id);

create table if not exists public.acessorio_registros (
  id uuid primary key,
  acessorio_id text not null,
  inspecao_id uuid,
  obra_id text,
  equipamento_id text,
  equipamento text,
  resultado text not null check (resultado in ('ok', 'reprovado', 'ausente')),
  motivo text,
  foto_id uuid,
  autor_id uuid not null default auth.uid() references public.profiles(id),
  criado_em timestamptz not null default now()
);
create index if not exists acessorio_registros_ac_idx on public.acessorio_registros (acessorio_id, criado_em desc);

create or replace function public.acessorios_protege() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  new.atualizado_em := now();
  if coalesce(public.meu_papel(), '') <> 'admin' then
    new.tipo := old.tipo; new.tag := old.tag; new.obra_id := old.obra_id;
    new.capacidade := old.capacidade; new.comprimento := old.comprimento; new.bitola := old.bitola;
    new.certificado := old.certificado; new.fabricante := old.fabricante; new.obs := old.obs; new.ativo := old.ativo;
    new.criado_por := old.criado_por; new.criado_em := old.criado_em;
    new.foto_id := coalesce(old.foto_id, new.foto_id);
    -- técnico pode reprovar, mas só o administrador devolve ao uso
    if old.status = 'reprovado' then
      new.status := 'reprovado'; new.motivo_reprovacao := old.motivo_reprovacao; new.reprovado_em := old.reprovado_em;
    end if;
  end if;
  return new;
end $$;
drop trigger if exists acessorios_protege on public.acessorios;
create trigger acessorios_protege before update on public.acessorios
  for each row execute function public.acessorios_protege();

alter table public.acessorios enable row level security;
drop policy if exists ler on public.acessorios;
create policy ler on public.acessorios for select to authenticated using (public.e_equipe());
drop policy if exists cadastrar on public.acessorios;
create policy cadastrar on public.acessorios for insert to authenticated with check (public.e_equipe());
drop policy if exists atualizar on public.acessorios;
create policy atualizar on public.acessorios for update to authenticated using (public.e_equipe()) with check (public.e_equipe());

alter table public.acessorio_registros enable row level security;
drop policy if exists ler on public.acessorio_registros;
create policy ler on public.acessorio_registros for select to authenticated using (public.e_equipe());
drop policy if exists registrar on public.acessorio_registros;
create policy registrar on public.acessorio_registros for insert to authenticated with check (public.e_equipe() and autor_id = auth.uid());
drop policy if exists apagar on public.acessorio_registros;
create policy apagar on public.acessorio_registros for delete to authenticated using (public.meu_papel() = 'admin');

notify pgrst, 'reload schema';
