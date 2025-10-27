-- schema
CREATE SCHEMA IF NOT EXISTS public;

-- f_financeiro_diops
DROP TABLE IF EXISTS f_financeiro_diops;
CREATE TABLE f_financeiro_diops (
  data               date,
  ano                smallint,
  trimestre          smallint,
  competencia_q      text,
  reg_ans            char(6),
  cd_conta_contabil  text,
  descricao          text,
  vl_saldo_inicial   numeric(18,2),
  vl_saldo_final     numeric(18,2),
  movimentacao       numeric(18,2),
  conta_prefixo_1    text,
  conta_prefixo_2    text,
  conta_prefixo_3    text
);
CREATE INDEX idx_fin_diops_reg_ans   ON f_financeiro_diops(reg_ans);
CREATE INDEX idx_fin_diops_comp_q    ON f_financeiro_diops(competencia_q);
CREATE INDEX idx_fin_diops_conta_p2  ON f_financeiro_diops(conta_prefixo_2);

-- f_beneficiarios
DROP TABLE IF EXISTS f_beneficiarios;
CREATE TABLE f_beneficiarios (
  reg_ans       char(6),
  nome_operadora text,
  ano           smallint,
  trimestre     smallint,
  mes           smallint,
  data_ref      date,
  vidas         integer,
  competencia_q text
);
CREATE INDEX idx_benef_reg_ans   ON f_beneficiarios(reg_ans);
CREATE INDEX idx_benef_data_ref  ON f_beneficiarios(data_ref);

-- f_despesa_assistencial
DROP TABLE IF EXISTS f_despesa_assistencial;
CREATE TABLE f_despesa_assistencial (
  tipo_contratacao      text,
  grupo_prestador       text,
  classif_atuarial      text,
  data_ref              date,
  ano                   smallint,
  mes                   smallint,
  despesa_assistencial  numeric(18,2),
  contas                integer,
  custo_medio_contas    numeric(18,2),
  sinistrados           integer,
  custo_medio_sinistrado numeric(18,2),
  mes_ano               text
);
CREATE INDEX idx_assist_data_ref ON f_despesa_assistencial(data_ref);

-- dim_operadora
DROP TABLE IF EXISTS dim_operadora;
CREATE TABLE dim_operadora (
  reg_ans       char(6) PRIMARY KEY,
  cnpj          text,
  razao_social  text,
  nome_fantasia text,
  modalidade    text,
  cidade        text,
  uf            char(2)
);
CREATE INDEX idx_operadora_uf ON dim_operadora(uf);

-- dim_regiao
DROP TABLE IF EXISTS dim_regiao;
CREATE TABLE dim_regiao (
  uf     char(2) PRIMARY KEY,
  regiao text
);

-- dim_tempo
DROP TABLE IF EXISTS dim_tempo;
CREATE TABLE dim_tempo (
  data_ref      date PRIMARY KEY,
  ano           smallint,
  mes           smallint,
  trimestre     smallint,
  competencia_q text,
  mes_nome      text
);
