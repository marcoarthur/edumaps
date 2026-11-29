# Nota técnica 300: a declaração parcial provável (#650)

Um PR: #652. Achado QG-05 da nona avaliação da P5 (a matriz de risco das
141 redes de MT). Antes, a folha do SIOPE de 2025 do resto de MT foi
carregada no minion local: 133 jobs, 132 concluídos (Boa Esperança do Norte,
município novo, não tem planilha no SIOPE).

## O problema

Com a UF inteira na comparação, o menor gasto por aluno de MT era o de
Rosário Oeste (R$ 1.611): 12 meses declarados, mas as mesmas 33 linhas por
mês e 15 profissionais do magistério para 1.637 alunos. A tela só
desconfiava de mês faltando ou pela metade.

## Decisões (do developer)

- **A medida:** alunos da rede municipal (Censo) por profissional do
  magistério pago no ano (`analytics.mv_salario_rede.pessoas`, a mesma
  contagem do painel). Não usa a parte do Fundeb, que pode ser justamente
  a irregularidade procurada.
- **O corte:** 2,5× a mediana das redes da UF com folha no ano. Com menos de
  10 redes, 30 (fixo). Em MT, a mediana é 12,6 e o limite 31,4: marca Jangada
  (72,1) e Rosário Oeste (109,1). A 2× entrariam Juara e Santa Rita do
  Trivelato, que podem ser redes reais.
- **Fundeb fora do comum** (acima de 100% ou abaixo de 50%): só uma nota
  neutra, e a rede continua na faixa.
- **Onde:** na comparação (fora da frase da faixa, que diz quais; anel cinza
  tracejado com nome; aviso na tabela; critério nas notas) e no painel da
  rede (aviso no topo, nota no bloco do Fundeb).

## Construção

- `EduMaps::Model::Redes->razoes_uf($dbh, $uf, $ano)`: uma consulta que
  junta as matrículas municipais por município com a matview do salário,
  e a mediana em Perl, com cache de 10 min no processo. O painel acha a UF
  pelo município e usa a mesma conta, para os dois darem o mesmo número.
- `parcial` e `fundeb_nota` são funções puras, testadas sem banco.

## Testes

`t/04-api/network/comparar_redes.t` ganhou o corte fixo (três redes de
teste), o critério com 10 redes, a nota do Fundeb e a marca no painel; o
teste atualiza `analytics.refresh_salario_rede()` antes e depois. vitest das
frases, do gráfico, da tabela e do painel.
