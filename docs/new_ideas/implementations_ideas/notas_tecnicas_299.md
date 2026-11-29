# Nota técnica 299: comparar as redes municipais da UF (#648)

Um PR: #649. Achado QG-04 da oitava avaliação da P5 (comparar as redes de
MT), a primeira com a P5 orientando produto (linha institucional, dados
públicos e neutros). Antes, a folha do SIOPE de 2025 de oito municípios de
MT foi carregada à mão no minion local, para a comparação ter com o que
comparar.

## O problema

"Este município gasta parecido com os semelhantes? E entrega parecido?" só
saía abrindo painel por painel ou cruzando o CSV numa planilha.

## Decisões (do developer)

- **Página própria com atalhos:** `/municipio/comparar-redes`, pública, com
  links no ranking de redes, no perfil da rede e na comparação de redes do
  município.
- **Folha por aluno = folha inteira ÷ matrículas da rede:** a folha inteira
  declarada ao SIOPE (escolas, Secretaria e fora da lista do Censo) sobre as
  matrículas da rede municipal no Censo mais recente. É a conta do
  município, não o custo de uma vaga; a tela diz isso.
- **Recorte: UF, com filtro de porte** (`EduMaps::Porte`, sobre
  `clean.populacao_municipal`).

## Construção

- `EduMaps::Model::Redes->comparar` reaproveita `cobertura_siope` (meses,
  meses pela metade, salário e piso da rede, comparação com o ano anterior)
  e `fechamento_folha` (o total e as fontes) da base de análise. A ela se
  somam as matrículas, a receita do Fundeb do DCA no mesmo ano (o snapshot
  mais recente de cada linha, como no painel da rede, #611) e o IDEB da rede
  (média das escolas municipais na edição mais recente de cada etapa na
  UF). A resposta traz a cobertura (redes e matrículas com folha) e a lista
  das redes sem folha. MT inteira responde em ~2 s.
- A página tem a frase da faixa, o gráfico de dispersão (folha por aluno ×
  IDEB, tamanho pela matrícula, uma cor só, vazado quando o ano tem mês
  faltando ou pela metade, rótulos diretos até 15 redes), a tabela ordenável
  com os avisos e as notas de método. UF, ano, porte e etapa ficam no
  endereço.

## O que os dados mostraram (MT 2025)

- Nove redes com folha, de 142. A folha por aluno vai de R$ 5.427
  (Rondonópolis) a R$ 8.239 (Cuiabá); o Fundeb na folha, de 53,0% a 84,5%.
- Só duas (Sorriso e Tangará da Serra) têm o ano completo. Nas outras, falta
  mês declarado por escola ou um mês veio pela metade: a folha por aluno
  delas fica abaixo da real, e o gráfico as mostra vazadas.

## Testes

`t/04-api/network/comparar_redes.t` (três redes de teste, IBGE 600648x a
600650x; a `malha_municipio` é exigida pela FK da `siconfi_receita`);
vitest da página e das funções. Suíte Perl inteira e vitest inteiro passam.
