package EduMaps::Model::Assessor::Versao;
use strict;
use warnings;
use utf8;

# A versão citável do método do assessor do gestor (#855, épico #854): as
# regras que leem o perfil da escola e disparam os apontes, e os limiares.
# Embasamento: Z:17800 (Evangelista, 2018) e a rodada de personas
# docs/personas/publicos/avaliacoes/2026-12-10-assessor-perfil.md.
#
# Mudou uma regra, um limiar ou uma frase que muda o sentido → no mesmo PR: o
# topo de @HISTORICO abaixo e o cabeçalho de docs/analises/assessor.md.
# t/02-models/assessor.t falha se divergirem.

# A janela da prestação de contas: o aponte aparece a até N dias do prazo.
our $PRESTACAO_DIAS = 60;

our @HISTORICO = (
  { versao => 'assessor-v1', data => '2026-12-10',
    mudou => 'Primeira versão (#855): cinco regras sobre o perfil da escola, sem modelo de linguagem. O saldo parado (só para quem registra o PDDE no plano), o PDDE sem gasto registrado (para quem não registra; nunca chamado de "parado"), as necessidades essenciais sem fonte, a prestação de contas chegando com ações sem consulta às normas ou com a vedação apontada e ainda sem a escolha do gestor (pelo prazo da rede ou, sem ele, pelo fim do exercício) e a pendência no FNDE.' },
);

our $VERSAO = $HISTORICO[0]{versao};

1;
