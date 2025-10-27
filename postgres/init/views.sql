-- =====================================================================
-- UNIMED – VIEWS para Metabase
-- Pré-requisito: tabelas carregadas em schema public:
--   f_financeiro_diops, f_beneficiarios, f_despesa_assistencial,
--   dim_operadora, dim_regiao, dim_tempo
-- =====================================================================

SET search_path TO public;

-- ---------------------------------------------------------
-- 1) VISÃO FINANCEIRA (trimestre x operadora, por prefixo_3)
--    -> Para Top 10 contas (prefixo_3) e análises gerais
-- ---------------------------------------------------------
CREATE OR REPLACE VIEW v_fin_resumo_trimestral AS
SELECT
  d.ano,
  d.trimestre,
  d.competencia_q,
  d.reg_ans,
  o.nome_fantasia,
  o.uf,
  r.regiao,
  d.conta_prefixo_3,
  SUM(d.movimentacao) AS mov
FROM f_financeiro_diops d
LEFT JOIN dim_operadora o ON o.reg_ans = d.reg_ans
LEFT JOIN dim_regiao    r ON r.uf    = o.uf
GROUP BY d.ano, d.trimestre, d.competencia_q, d.reg_ans, o.nome_fantasia, o.uf, r.regiao, d.conta_prefixo_3;

-- ---------------------------------------------------------
-- 1b) VISÃO FINANCEIRA (trimestre x operadora, por prefixo_2)
--     -> Para KPIs Receita/Despesa/Resultado e colunas por cor
-- ---------------------------------------------------------
CREATE OR REPLACE VIEW v_fin_resumo_trimestral_p2 AS
SELECT
  d.ano,
  d.trimestre,
  d.competencia_q,
  d.reg_ans,
  o.nome_fantasia,
  o.uf,
  r.regiao,
  d.conta_prefixo_2,
  d.conta_prefixo_3,
  SUM(d.movimentacao) AS mov,
  SUM(CASE WHEN d.conta_prefixo_2 LIKE '3%' THEN d.movimentacao ELSE 0 END) AS receita,
  SUM(CASE WHEN d.conta_prefixo_2 LIKE '4%' THEN d.movimentacao ELSE 0 END) AS despesa,
  SUM(CASE WHEN d.conta_prefixo_2 LIKE '3%' THEN d.movimentacao ELSE 0 END)
- SUM(CASE WHEN d.conta_prefixo_2 LIKE '4%' THEN d.movimentacao ELSE 0 END) AS resultado
FROM f_financeiro_diops d
LEFT JOIN dim_operadora o ON o.reg_ans = d.reg_ans
LEFT JOIN dim_regiao    r ON r.uf    = o.uf
GROUP BY d.ano, d.trimestre, d.competencia_q, d.reg_ans, o.nome_fantasia, o.uf, r.regiao, d.conta_prefixo_2, d.conta_prefixo_3;

-- ---------------------------------------------------------
-- 2) BENEFICIÁRIOS – TRIMESTRAL (para tabelas e benchmarking)
-- ---------------------------------------------------------
CREATE OR REPLACE VIEW v_benef_trimestral AS
SELECT
  b.ano,
  b.trimestre,
  b.competencia_q,
  b.reg_ans,
  b.nome_operadora,
  o.uf,
  r.regiao,
  SUM(b.vidas) AS vidas
FROM f_beneficiarios b
LEFT JOIN dim_operadora o ON o.reg_ans = b.reg_ans
LEFT JOIN dim_regiao    r ON r.uf    = o.uf
GROUP BY b.ano, b.trimestre, b.competencia_q, b.reg_ans, b.nome_operadora, o.uf, r.regiao;

-- ---------------------------------------------------------
-- 2b) BENEFICIÁRIOS – MENSAL (para séries temporais por data_ref)
-- ---------------------------------------------------------
CREATE OR REPLACE VIEW v_benef_mensal AS
SELECT
  b.data_ref,
  b.ano,
  b.mes,
  b.trimestre,
  b.competencia_q,
  b.reg_ans,
  b.nome_operadora,
  o.uf,
  r.regiao,
  SUM(b.vidas) AS vidas
FROM f_beneficiarios b
LEFT JOIN dim_operadora o ON o.reg_ans = b.reg_ans
LEFT JOIN dim_regiao    r ON r.uf    = o.uf
GROUP BY b.data_ref, b.ano, b.mes, b.trimestre, b.competencia_q, b.reg_ans, b.nome_operadora, o.uf, r.regiao;

-- ---------------------------------------------------------
-- 2c) BENEFICIÁRIOS – TRIMESTRAL COM VARIAÇÃO (QoQ)
--     -> Tabela com Δ absoluto e Δ% por operadora
-- ---------------------------------------------------------
CREATE OR REPLACE VIEW v_benef_trimestral_var AS
WITH base AS (
  SELECT
    b.ano,
    b.trimestre,
    b.competencia_q,
    b.reg_ans,
    b.nome_operadora,
    o.uf,
    r.regiao,
    SUM(b.vidas) AS vidas
  FROM f_beneficiarios b
  LEFT JOIN dim_operadora o ON o.reg_ans = b.reg_ans
  LEFT JOIN dim_regiao    r ON r.uf    = o.uf
  GROUP BY b.ano, b.trimestre, b.competencia_q, b.reg_ans, b.nome_operadora, o.uf, r.regiao
)
SELECT
  *,
  (vidas - LAG(vidas) OVER (PARTITION BY reg_ans ORDER BY ano, trimestre))::numeric AS delta_abs,
  CASE WHEN LAG(vidas) OVER (PARTITION BY reg_ans ORDER BY ano, trimestre) > 0
       THEN ROUND((vidas::numeric / LAG(vidas) OVER (PARTITION BY reg_ans ORDER BY ano, trimestre) - 1) * 100, 2)
       ELSE NULL END AS delta_pct
FROM base;

-- ---------------------------------------------------------
-- 3) DESPESA ASSISTENCIAL – MENSAL (para barras/tabelas/séries)
-- ---------------------------------------------------------
CREATE OR REPLACE VIEW v_assist_resumo AS
SELECT
  a.data_ref,
  t.ano,
  t.mes,
  t.trimestre,
  t.competencia_q,
  a.tipo_contratacao,
  a.grupo_prestador,
  a.classif_atuarial,
  SUM(a.despesa_assistencial)        AS despesa,
  SUM(a.contas)                      AS contas,
  AVG(a.custo_medio_contas)          AS custo_medio_contas,
  SUM(a.sinistrados)                 AS sinistrados,
  AVG(a.custo_medio_sinistrado)      AS custo_medio_sinistrado
FROM f_despesa_assistencial a
LEFT JOIN dim_tempo t ON t.data_ref = a.data_ref
GROUP BY a.data_ref, t.ano, t.mes, t.trimestre, t.competencia_q,
         a.tipo_contratacao, a.grupo_prestador, a.classif_atuarial;
