-- Deploy edumaps:rede_politicas_adesao to pg
-- requires: monitoramento_dados_abertos
-- requires: adesao_janelas
--
-- #894 (AE-02, épico #854): a adesão da rede às políticas nacionais que os
-- programas do PDDE exigem (a PNEEI, a Educação Ambiental Escolar, o Pacto da
-- EJA...). Não há fonte oficial estruturada: a rede INFORMA, com a data, como
-- já informa o prazo da prestação de contas. Com a adesão informada, o
-- critério "a rede tenha aderido a X" deixa de ser "depende" na elegibilidade
-- de cada escola da rede. Sem linha: não informado (continua "depende").

BEGIN;

CREATE TABLE clean.rede_politicas_adesao (
  tp_dependencia SMALLINT    NOT NULL,
  co_municipio   INTEGER     NOT NULL,
  politica       TEXT        NOT NULL CHECK (politica ~ '^[a-z0-9_]{1,40}$'),
  aderiu         BOOLEAN     NOT NULL,
  data_adesao    DATE,
  informado_por  BIGINT      REFERENCES clean.gestores (id) ON DELETE SET NULL,
  informado_em   TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (tp_dependencia, co_municipio, politica),
  CONSTRAINT rede_politicas_adesao_data_ck CHECK (aderiu OR data_adesao IS NULL)
);
COMMENT ON TABLE clean.rede_politicas_adesao IS
'#894 (AE-02): a adesão da rede (tp_dependencia, co_municipio) às políticas nacionais que os programas do PDDE exigem, informada pela própria rede, com a data. Sem linha: não informado. O id da política é o do arquivo curado backend/share/elegibilidade.yml. Interna (sem GRANT ao leitor).';

COMMIT;
