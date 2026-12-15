-- Deploy edumaps:ideb_esperado_indices to pg
-- requires: rede_contas_escolas
--
-- #899 (PL-03): o modelo do IDEB esperado lê, para cada escola da UF, o INSE
-- mais recente; sem um índice por escola, a busca andava o índice da chave
-- (ano, escola) de trás para frente (Salvador: 10,6 s na primeira carga,
-- ~1,7 s por edição só no INSE). Os dois índices servem a essa leitura.

BEGIN;

  CREATE INDEX IF NOT EXISTS idx_inse_escola_recente
    ON clean.inse (id_escola, nu_ano_saeb DESC) WHERE media_inse IS NOT NULL;
  CREATE INDEX IF NOT EXISTS idx_ideb_uf_etapa_rede_ano
    ON clean.ideb_notas_escolas (sg_uf, etapa, rede, ano);

COMMIT;
