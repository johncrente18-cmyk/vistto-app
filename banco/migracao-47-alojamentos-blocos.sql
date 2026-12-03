-- Vistto · Alojamentos ligados aos blocos do Mapa (migração 47)
-- 1) Cada alojamento ganha o local do Mapa (frente): os 10 blocos da Vila Solar Paraíso (aloj-b1 … aloj-b10),
--    "Alojamento Cidade · Paraíso das Águas" (cid-1) para repúblicas e Kit Verde, e "· Pouso Alto" (cid-2) para terceirizados.
-- 2) Cria o Bloco 11 · Baru (CSP-SPGA-046) no Mapa, com as unidades BA-01, BA-02 e BA-03, como os outros blocos.
-- Não altera nenhuma inspeção.

alter table public.alojamentos add column if not exists frente_id text references public.frentes(id);

insert into public.frentes (id, obra_id, parent_id, codigo, nome, ordem, ativo) values
  ('aloj-b11', 'ufv-paraiso', null, 'BLOCO 11', 'Bloco 11 · Baru', 1110, true),
  ('aloj-b11-1', 'ufv-paraiso', 'aloj-b11', 'BA-01', 'Bloco 11 · Baru · BA-01', 1111, true),
  ('aloj-b11-2', 'ufv-paraiso', 'aloj-b11', 'BA-02', 'Bloco 11 · Baru · BA-02', 1112, true),
  ('aloj-b11-3', 'ufv-paraiso', 'aloj-b11', 'BA-03', 'Bloco 11 · Baru · BA-03', 1113, true)
on conflict (id) do nothing;

update public.alojamentos a set frente_id = v.f, atualizado_em = now()
from (values ('CSP-SPGA-021', 'aloj-b1'), ('CSP-SPGA-022', 'aloj-b2'), ('CSP-SPGA-031', 'aloj-b3'), ('CSP-SPGA-032', 'aloj-b4'),
             ('CSP-SPGA-033', 'aloj-b5'), ('CSP-SPGA-034', 'aloj-b6'), ('CSP-SPGA-037', 'aloj-b7'), ('CSP-SPGA-038', 'aloj-b8'),
             ('CSP-SPGA-041', 'aloj-b9'), ('CSP-SPGA-045', 'aloj-b10'), ('CSP-SPGA-046', 'aloj-b11')) as v(id, f)
where a.id = v.id;
update public.alojamentos set frente_id = 'cid-1', atualizado_em = now() where grupo in ('republica', 'gerencia', 'conferir') and frente_id is null;
update public.alojamentos set frente_id = 'cid-2', atualizado_em = now() where grupo = 'terceirizado' and frente_id is null;

notify pgrst, 'reload schema';
select (select count(*) from public.alojamentos where frente_id like 'aloj-b%') as blocos_ligados,
       (select count(*) from public.alojamentos where frente_id is null) as sem_local,
       (select count(*) from public.frentes where id like 'aloj-%') as frentes_alojamento;
