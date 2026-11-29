# Reavaliação: P5 monta a matriz de risco das 141 redes de MT (2026-11-29)

Nona rodada da P5 (órgãos de controle e conselhos), orientando produto
(linha institucional). A anterior (oitava, comparar as redes de MT) teve
QG-04 → #648 entregue (#649): a tela `/municipio/comparar-redes`.

Para esta rodada, o developer pediu a carga da folha do SIOPE de 2025 dos
outros municípios de MT: 133 jobs `query_siope` no minion local, 132
concluídos. Só Boa Esperança do Norte (`510183`, município novo) falhou duas
vezes: o SIOPE não devolveu a planilha. Agora 141 de 142 redes municipais de
MT têm folha de 2025 (99,7% das matrículas municipais).

- **Avaliou:** só a P5, na pergunta da linha institucional.
- **Material:** `/municipio/comparar-redes?uf=MT&ano=2025` (com e sem o
  filtro de porte), os painéis de rede de Rosário Oeste e Jangada, com os
  dados locais. Telas no Chrome.
- **O trabalho que ele faria:** o auditor do TCE-MT monta a matriz de risco
  do exercício de 2025: quais redes fogem do padrão das semelhantes no
  gasto e no resultado, para escolher onde fiscalizar.
- ⚠️ Simulação: não substitui um auditor de verdade.

## O que ele fez

1. **A UF inteira numa tela:** a cobertura ("141 de 142 redes… 454.540 de
   455.769 matrículas") e a frase da faixa vêm logo no topo. Isso antes saía
   de nove painéis e uma planilha.
2. **A frase da faixa:** "de R$ 1.611 (Rosário Oeste) a R$ 15.910 (Novo
   Santo Antônio), 9,9 vezes a menor". O menor valor não é gasto baixo:
   Rosário Oeste declarou os 12 meses com as mesmas 33 linhas por mês, 15
   profissionais do magistério para 1.637 alunos (109 alunos por
   profissional; a mediana de MT é 12,6) e 16,6% da receita do Fundeb na
   folha. Jangada tem o mesmo padrão (72 alunos por profissional, 47,8% do
   Fundeb). Nenhuma das duas tem aviso: os 12 meses estão lá, e a tela só
   desconfia de mês faltando ou pela metade.
3. **O gráfico:** 133 pontos numa nuvem, sem nome nenhum (os rótulos somem
   acima de 15 redes) e sem a referência do padrão (a mediana, a faixa
   central). Os pontos fora da nuvem são os que interessam, e para saber
   quem é cada um é preciso passar o mouse sobre um por um.
4. **A tabela:** ordenável, 141 linhas. "Quem foge do padrão do porte?" sai
   do filtro de porte e da ordenação, mas sem a mediana do grupo ao lado: o
   auditor calcula fora da tela que Poconé (R$ 7.661) é a 16ª de 22 redes de
   20 a 50 mil habitantes (mediana R$ 7.842), e Sorriso a 2ª de 5 na sua
   faixa. Também não há como achar um município nas 141 linhas nem chegar
   com ele destacado: o link do perfil da rede abre a UF sem marcar a rede.
5. **Fundeb acima de 100%:** General Carneiro (102,4%) e São José do Rio
   Claro (102,5%) aparecem como números comuns. Pode ser pagamento com
   saldo do ano anterior ou um erro de declaração, e a tela não diz nada.

## O que funciona para ele

- A UF inteira com a cobertura dita, o filtro de porte, os avisos de mês
  faltando ou pela metade e o link de cada rede para o painel dela. A
  matriz começa na tela, não numa planilha.
- A distribuição central faz sentido: P25 R$ 7.550, mediana R$ 8.294, P75
  R$ 8.888 por aluno.

## Achados novos

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| QG-05 | bloqueia | **A declaração parcial passa como gasto baixo.** Rede com os 12 meses, mas com muito menos gente que o tamanho da rede pede, sai sem aviso. A frase da faixa a usa como o menor gasto da UF, e o auditor fiscalizaria um erro de declaração como se fosse economia. Pedido: um aviso de "declaração parcial provável" quando os alunos por profissional do magistério ficam muito acima do padrão da UF (ex.: mais que o dobro da mediana), ou quando a parte do Fundeb fica abaixo de um piso plausível ou acima de 100%, com a razão em frase. Essas redes ficam fora da frase da faixa e marcadas no gráfico e na tabela, como as de mês faltando. | Rosário Oeste: 12 meses, 33 linhas por mês, 15 do magistério para 1.637 alunos (109 por profissional; mediana de MT 12,6), Fundeb 16,6%, R$ 1.611 por aluno, o "menor gasto" da frase. Jangada: 72 por profissional, Fundeb 47,8%. General Carneiro e São José do Rio Claro com Fundeb acima de 100%. | P5, P2, P4, P6 |
| QG-06 | atrapalha | **"Quem foge do padrão" não se lê na tela.** Com 141 redes, o gráfico é uma nuvem sem nomes e sem a referência do padrão, e a tabela não diz onde cada rede fica no seu grupo. Pedido: no gráfico, a mediana (ou a faixa central, P25 a P75) dos dois eixos e os nomes só das redes fora dela. Na tabela, a posição da rede no porte ou a diferença para a mediana do porte. Também a busca por município e o destaque de uma rede pelo endereço, para o link do perfil abrir a UF com a rede marcada. | MT 2025: 133 pontos sem rótulo. Poconé é a 16ª de 22 no porte (mediana R$ 7.842), conta feita fora da tela. O link do perfil de Cuiabá abre a UF sem a rede marcada. | P5, P2, P6 |

**Detalhes** (sem issue própria; podem entrar junto):
- A resposta de MT inteira leva ~4 s, e a primeira abertura ficou mais de
  10 s em "Carregando as redes…", sem dizer que a UF é grande.
- Boa Esperança do Norte (município novo) fica entre as "sem folha" com a
  frase "ainda não foram carregadas". Neste caso o SIOPE não tem a
  planilha, então a frase não é exata.

## Veredito

**Não adotaria** (mantido, orientando produto; bem mais perto). A matriz de
risco já começa na tela, com a UF inteira e a cobertura dita. Mas o extremo
da UF é um erro de declaração tratado como gasto (QG-05), e isso é o que um
tribunal não pode errar: fiscalizar a rede pelo número errado. Com o QG-05,
a tela vira o ponto de partida da matriz. O QG-06 tira a última conta feita
fora dela.

## Encaminhamento

Duas issues, com a aprovação do developer: QG-05 → #650 (a declaração
parcial provável) e QG-06 → #651 (o padrão e a posição na tela). Os
detalhes entram junto do QG-06.

## Andamento

- QG-05 → #650, entregue (#652, 2026-11-29): a declaração parcial provável (alunos por profissional do magistério acima de 2,5× a mediana da UF) fora da frase da faixa, marcada no gráfico, na tabela e no painel da rede; nota neutra do Fundeb fora do comum.
- QG-06 → #651, entregue (#653, 2026-11-29): a faixa central e as medianas no gráfico, com nome só nas redes bem fora; a coluna "vs. mediana do porte"; busca e destaque pelo endereço.
