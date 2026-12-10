-- Deploy edumaps:clean_normas_pdde to pg
-- requires: school_embedding
--
-- #838 (épico #837): o acervo das normas do PDDE, para o painel "O que as
-- normas dizem" ao lado das ações da escola.
--
-- O texto integral só existe nos PDFs do FNDE, um por norma; o acervo é
-- curado num manifesto versionado (data_pipeline/normas/pdde.yml) e
-- carregado pelo job NormasPdde.
--
-- 1. clean.norma: a norma, a procedência (URL oficial, sha256 do PDF, data
--    da leitura, versão do manifesto) e a situação (vigente, alterada,
--    revogada). Norma revogada fica, marcada: a ação de um exercício segue
--    ligada à norma dele.
-- 2. clean.norma_trecho: um trecho por dispositivo (artigo, parágrafo,
--    inciso, alínea), com o caput junto; o tsvector em português e o
--    embedding (bge-m3, 1.024 dimensões) preenchido pela #839.
-- 3. clean.norma_destinacao: as destinações do PDDE Info que a norma rege
--    (padrão LIKE do texto da destinação) e os exercícios; a norma geral
--    vale para todas.
BEGIN;

CREATE TABLE clean.norma (
  id               text PRIMARY KEY,
  tipo             text NOT NULL,
  numero           integer NOT NULL,
  ano              integer NOT NULL,
  data_ato         date NOT NULL,
  orgao            text NOT NULL,
  ementa           text NOT NULL,
  url_oficial      text NOT NULL,
  pagina_oficial   text,
  geral            boolean NOT NULL DEFAULT false,
  vigencia_de      integer NOT NULL,
  vigencia_ate     integer,
  altera           text[] NOT NULL DEFAULT '{}',
  revoga           text[] NOT NULL DEFAULT '{}',
  situacao         text NOT NULL DEFAULT 'vigente' CHECK (situacao IN ('vigente', 'alterada', 'revogada')),
  alterada_por     text[] NOT NULL DEFAULT '{}',
  revogada_por     text[] NOT NULL DEFAULT '{}',
  arquivo_sha256   text,
  lida_em          timestamptz,
  n_trechos        integer NOT NULL DEFAULT 0,
  manifesto_versao text NOT NULL
);

CREATE TABLE clean.norma_trecho (
  norma_id    text NOT NULL REFERENCES clean.norma (id) ON DELETE CASCADE,
  ordem       integer NOT NULL,
  dispositivo text NOT NULL,
  artigo      text,
  texto       text NOT NULL,
  tsv         tsvector GENERATED ALWAYS AS (to_tsvector('portuguese', texto)) STORED,
  embedding   vector(1024),
  PRIMARY KEY (norma_id, ordem)
);
CREATE INDEX ix_norma_trecho_tsv ON clean.norma_trecho USING gin (tsv);

CREATE TABLE clean.norma_destinacao (
  norma_id      text NOT NULL REFERENCES clean.norma (id) ON DELETE CASCADE,
  padrao        text NOT NULL,
  exercicio_de  integer NOT NULL,
  exercicio_ate integer,
  PRIMARY KEY (norma_id, padrao)
);

COMMENT ON TABLE clean.norma IS
  '#838: as normas do PDDE (resoluções do CD/FNDE), com a procedência e a situação. Fonte: os PDFs oficiais do FNDE (gov.br), curados em data_pipeline/normas/pdde.yml. Loader: job NormasPdde.';
COMMENT ON TABLE clean.norma_trecho IS
  '#838: o texto de cada norma recortado por dispositivo (artigo, parágrafo, inciso, alínea), com o caput junto. embedding: bge-m3 (#839).';
COMMENT ON TABLE clean.norma_destinacao IS
  '#838: as destinações do PDDE Info (padrão LIKE sobre clean.pdde_fnde_repasse.destinacao) e os exercícios que cada norma rege.';
COMMENT ON COLUMN clean.norma.geral IS 'Vale para todo o PDDE e as ações integradas (ex.: Resolução CD/FNDE nº 15/2021).';
COMMENT ON COLUMN clean.norma.vigencia_de IS 'Primeiro exercício em que a norma vale.';
COMMENT ON COLUMN clean.norma.situacao IS 'vigente, alterada (por outra norma do acervo) ou revogada; a revogada fica no acervo.';

-- texto oficial, público e sem dado pessoal
GRANT SELECT ON clean.norma, clean.norma_trecho, clean.norma_destinacao TO edumaps_leitor;

COMMIT;
