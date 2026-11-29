# Reavaliação: P5 compara o gasto e o resultado de nove redes de MT (2026-11-29)

Oitava rodada da P5 (órgãos de controle e conselhos), a primeira depois do
posicionamento decidido pelo developer (2026-11-29: ambos, com separação de
produto; a P5 passa a orientar produto, para a linha institucional de TCE,
TCU e MP). A anterior (sétima, as creches conveniadas) teve QG-03 → #643
(#644) entregue.

Para esta rodada, o developer pediu a carga da folha do SIOPE de 2025 de
outros municípios de MT: oito jobs `query_siope` disparados à mão no minion
local (Rondonópolis, Várzea Grande, Tangará da Serra, Poconé, Sinop,
Cáceres, Sorriso e Barra do Garças), todos com 12 meses. Com Cuiabá, nove
redes municipais de MT têm folha de 2025; a receita do Fundeb (DCA) de MT de
2025 já estava carregada.

- **Avaliou:** só a P5, na pergunta da linha institucional.
- **Material:** o painel da rede pelo município de cada uma das nove, o
  ranking de redes municipais de MT, a base de análise de MT e `/fontes`.
  Telas no Chrome, com os dados de demonstração locais.
- **O trabalho que ele faria:** o auditor do TCE-MT monta a matriz de
  risco do exercício de 2025: "este município gasta parecido com os
  semelhantes? E entrega parecido?" Para cada rede, a folha por aluno, a
  parte da receita do Fundeb paga pela parcela de 70% e o IDEB; e quais
  fogem do padrão.
- ⚠️ Simulação: não substitui um auditor de verdade.

## O que ele fez

1. **Um município por vez:** o painel da rede de cada município dá a folha,
   a parte do Fundeb (com a ressalva dos meses pela metade) e a folha por
   aluno entre as escolas. Para as nove, são nove painéis abertos e nove
   números copiados à mão.
2. **O ranking de redes municipais de MT:** compara as redes pelo IDEB e
   pelos índices do Censo, mas não pela folha nem pelo Fundeb.
3. **A base de análise:** o bloco da remuneração é por escola, e só do
   município que o SIOPE detalha por escola; a folha por município vai num
   CSV à parte. A comparação sai de uma planilha.
4. **A comparação que ele montaria (fora da tela), 2025:**

   | Município | Folha (R$ mi) | Folha por aluno (R$) | Parte do Fundeb pela parcela de 70% | IDEB anos iniciais (2023) |
   |---|---|---|---|---|
   | Cuiabá | 489,5 | 8.239 | 77,8% | 5,8 |
   | Sinop | 190,3 | 8.204 | 77,7% | 6,2 |
   | Cáceres | 76,7 | 7.998 | 84,5% | 5,1 |
   | Sorriso | 143,3 | 7.980 | 76,1% | 6,5 |
   | Poconé | 28,1 | 7.661 | 75,8% | 4,1 |
   | Barra do Garças | 57,7 | 7.205 | 58,8% | 6,1 |
   | Tangará da Serra | 93,7 | 7.166 | 66,2% | 5,9 |
   | Várzea Grande | 227,1 | 6.818 | 70,5% | 5,4 |
   | Rondonópolis | 160,7 | 5.427 | 53,0% | 5,5 |

   A folha por aluno vai de R$ 5.427 a R$ 8.239; a parte do Fundeb, de 53%
   a 84,5%; Poconé gasta por aluno perto de Sorriso e tem IDEB 2,4 pontos
   menor. Essa é a matriz de risco; nenhuma tela a mostra.

## O que funciona para ele

- Cada painel de rede sustenta a conferência daquele município, com as
  ressalvas e as fontes; a receita do Fundeb de MT está carregada.

## Achados novos

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| QG-04 | bloqueia | **"Este município gasta parecido com os semelhantes? E entrega parecido?" não tem resposta na tela.** Cada painel de rede responde por um município; a comparação entre redes (a folha por aluno, a parte da receita do Fundeb paga pela parcela de 70% e o resultado) só sai abrindo painel por painel ou cruzando o CSV numa planilha. Pedido: um painel "comparar as redes municipais" de uma UF (ou de um recorte de porte/região), com as redes que têm folha carregada: uma tabela ordenável (a folha do ano, as matrículas, a folha por aluno, a parte do Fundeb pela parcela de 70%, o IDEB por etapa, os abaixo do piso) e um gráfico de dispersão (folha por aluno × IDEB, com o porte), cada rede levando ao painel dela; a cobertura dita (quantas redes da UF têm folha); avisos: a folha é a declarada ao SIOPE (meses pela metade marcados), a parte do Fundeb não é a verificação legal, porte e etapas oferecidas pesam, e associação não é causa. Pelo posicionamento, a tela é pública e neutra (a mesma para o município e o tribunal). | MT 2025, nove redes: folha por aluno de R$ 5.427 a R$ 8.239; parte do Fundeb de 53% a 84,5%; Poconé (R$ 7.661, IDEB 4,1) × Sorriso (R$ 7.980, IDEB 6,5) | P5, P2, P4, P6 |

## Veredito

**Não adotaria** (mantido, agora orientando produto; mais perto). Para a
linha institucional, a pergunta que abre a matriz de risco ("quem foge do
padrão?") não tem tela: o produto responde bem por município, e o tribunal
compara municípios. O QG-04 é o primeiro passo dessa linha.

## Encaminhamento

Uma issue: QG-04 → #648 (o painel de comparação entre redes municipais).

## Andamento

- QG-04 → #648, entregue (#649, 2026-11-29): `/municipio/comparar-redes`, as redes municipais da UF lado a lado (folha por aluno, Fundeb na folha, abaixo do piso, IDEB), com filtro de porte, avisos e cobertura.
