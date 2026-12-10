package EduMaps::Model::Diretrizes::Versao;
use strict;
use warnings;
use utf8;

# A versão citável do método "o que as normas do PDDE dizem sobre a ação"
# (#839, épico #837). O método vive no pacote R (`diretrizes_versao()` em
# analysis/edumapsr/R/diretrizes.R); este registro é o espelho que a API
# publica em /fontes e na resposta.
#
# Mudou o método (o prompt, as regras duras, a busca, o conjunto de
# avaliação) → no mesmo PR: `diretrizes_versao()` (R), o topo de @HISTORICO
# abaixo e o cabeçalho de docs/analises/diretrizes.md.
# t/02-models/diretrizes_versao.t falha se divergirem.

our @HISTORICO = (
  { versao => 'diretrizes-v2', data => '2026-12-10',
    mudou => 'A base curada e a checagem de vedação (#840): "há base" só vale citando um trecho que autoriza despesa (marcado no manifesto das normas; regra 4), e a resposta que não é vedação passa por uma segunda pergunta ao modelo, só com as vedações. Feita para o gate da #840 (zero erro grave com 30 vedações): na v1, "doação de cobertores" citava o Termo de Doação como base.' },
  { versao => 'diretrizes-v1', data => '2026-12-10',
    mudou => 'Primeira versão: a busca híbrida restrita à destinação e ao exercício, todas as vedações das normas da ação ao modelo, três estados e as regras duras (trecho citado obrigatório; a base que cita vedação vira vedação; a vedação sem trecho de vedação vira "não encontrei").' },
);

our $VERSAO = $HISTORICO[0]{versao};

1;
