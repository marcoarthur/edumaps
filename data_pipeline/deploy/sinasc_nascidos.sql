-- Deploy edumaps:sinasc_nascidos to pg
-- requires: censo_matriculas_serie_rede

BEGIN;

-- #801 (DU-05 da P2/P6): os nascidos vivos por município de residência da
-- mãe, ano e mês de nascimento, contados dos microdados do SINASC (DATASUS)
-- pelo job SinascNascidos. Só a contagem: o microdado (registro de
-- nascimento) é lido e apagado no serviço analítico e não chega ao banco.
-- Serve para a coorte da idade escolar de cada edição do Censo Escolar (a
-- idade em 31 de março): "nasceram menos crianças da idade da pré-escola?".
CREATE TABLE clean.sinasc_nascidos (
  arquivo      TEXT     NOT NULL,
  codigo_ibge  INTEGER  NOT NULL,
  ano          SMALLINT NOT NULL,
  mes          SMALLINT NOT NULL CHECK (mes BETWEEN 1 AND 12),
  nascidos     INTEGER  NOT NULL CHECK (nascidos >= 0),
  preliminar   BOOLEAN  NOT NULL DEFAULT false,
  carregado_em TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (arquivo, codigo_ibge, ano, mes)
);

CREATE INDEX idx_sinasc_nascidos_municipio ON clean.sinasc_nascidos (codigo_ibge, ano, mes);

COMMENT ON TABLE clean.sinasc_nascidos IS
'#801: nascidos vivos por município de residência da mãe (IBGE, 7 dígitos), ano e mês de nascimento, do SINASC (DATASUS, FTP dissemin/publicos/SINASC, arquivos DN<UF><ANO>.dbc). Contagem dos microdados feita pelo serviço analítico; o microdado não é guardado. Loader: job SinascNascidos.';
COMMENT ON COLUMN clean.sinasc_nascidos.arquivo IS 'O arquivo do DATASUS de onde veio a contagem (ex.: DNSP2023.dbc); a recarga do arquivo troca as linhas dele.';
COMMENT ON COLUMN clean.sinasc_nascidos.preliminar IS 'Verdadeiro para os arquivos da pasta PRELIM (dado preliminar, ainda sem a consolidação do Ministério da Saúde).';

-- agregado público, sem dado pessoal
GRANT SELECT ON clean.sinasc_nascidos TO edumaps_leitor;

COMMIT;
