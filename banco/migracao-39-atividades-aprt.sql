-- Vistto · "Atividade em Execução" vira lista com as 52 APRTs 2026 (migração 39)
-- RCI (campo 1.2 "Atividade em Execução") e Inspeção de Área de Vivência SMS (campo 1.4 "ATIVIDADE").
-- O campo passa de texto para seleção (com pesquisa no app); "Outra" exige descrever no comentário.
-- Respostas antigas (texto livre) continuam como estão. Só altera esses dois campos.

with alvo(tipo, campo) as (values ('rci', '1.2'), ('area-vivencia-sms', '1.4')),
lista as (select '["APRT 01 · Terraplenagem", "APRT 02 · Transporte de pessoas", "APRT 03 · Carpintaria", "APRT 04 · Tratamento de formigueiros e cupinzeiros", "APRT 05 · Transporte e distribuição de materiais em campo", "APRT 06 · Cravação de estaca no solo", "APRT 07 · Forma, desforma, escoramento e reparo", "APRT 08 · Supressão vegetal", "APRT 09 · Megagem de cabos", "APRT 10 · Instalações e manutenções elétricas", "APRT 11 · Montagem de tracker", "APRT 12 · Ferragem", "APRT 13 · Escavação, reaterro, regularização e compactação de solo", "APRT 14 · Produção da usina de concreto", "APRT 15 · Instalação de módulos fotovoltaicos", "APRT 16 · Preenchimento de vazio das bases das estacas do tracker, escavação manual e mecanizada com trado", "APRT 17 · Concretagem", "APRT 18 · Carregamento, descarregamento e abastecimento de combustível", "APRT 19 · Almoxarifado", "APRT 20 · Topografia", "APRT 21 · Soldagem", "APRT 22 · Montagem de andaime", "APRT 23 · Movimentação de carga com caminhão munck", "APRT 24 · Mecânica e borracharia", "APRT 25 · Alvenaria", "APRT 26 · Pintura, lixamento e acabamentos de forros, drywall, estruturas metálicas e alvenarias", "APRT 27 · Bombeamento de água, abastecimento de caminhão pipa e umectação de vias", "APRT 28 · Montagem de tenda", "APRT 29 · Cerca perimetral", "APRT 30 · Transporte, coleta, sucção e limpeza de banheiro químico", "APRT 31 · Montagem de sinalização e coleta de resíduos", "APRT 32 · Coleta de efluentes", "APRT 33 · Serviços gerais, limpeza e higienização", "APRT 34 · Roçadeira costal e motosserra", "APRT 35 · Atendimento ambulatorial e emergência", "APRT 36 · Estacas para inversor", "APRT 37 · Manutenção e instalações elétricas do canteiro", "APRT 38 · Instalação e manutenção hidráulica", "APRT 39 · Apoio Toyota Bandeirante e caminhão cabinado", "APRT 40 · Montagem de estrutura metálica", "APRT 41 · Qualidade elétrica", "APRT 42 · Movimentação de carga com guindaste", "APRT 43 · Reboque de máquinas e veículos", "APRT 44 · Qualidade mecânica", "APRT 45 · Implantação de poste e cruzetas RMT", "APRT 46 · Lançamento de cabos RMT", "APRT 47 · Meio-fio, sarjeta e canaleta de concreto com extrusora", "APRT 48 · Desmontagem de bobinas e paletes", "APRT 49 · Montagem de suporte para inversores", "APRT 50 · Laboratório da usina de concreto", "APRT 51 · Teste de eletroluminescência (EL) em módulos", "APRT 52 · Drenagem da caixa separadora de óleo do eletrocentro", "Outra (descrever no comentário)"]'::jsonb as opcoes)
update public.tipos_inspecao t
set estrutura = jsonb_set(t.estrutura, '{itens}', (
  select jsonb_agg(
    case when s ? 'subitens' then jsonb_set(s, '{subitens}', coalesce((
      select jsonb_agg(
        case when exists (select 1 from alvo a where a.tipo = t.id and a.campo = f->>'id')
          then (f - 'longo') || jsonb_build_object('tipo', 'selecao', 'opcoes', (select opcoes from lista),
                 'permite', coalesce(f->'permite', '{}'::jsonb) || '{"comentario": true}'::jsonb)
          else f end order by o2)
      from jsonb_array_elements(s->'subitens') with ordinality q(f, o2)), '[]'::jsonb))
    else s end order by o1)
  from jsonb_array_elements(t.estrutura->'itens') with ordinality p(s, o1)))
where t.id in (select tipo from alvo);

notify pgrst, 'reload schema';
