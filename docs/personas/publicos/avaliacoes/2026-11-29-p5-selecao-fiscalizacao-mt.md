# Reavaliação: P5 seleciona as redes de MT para a fiscalização de 2025 (2026-11-29)

Décima rodada da P5 (órgãos de controle e conselhos), orientando produto
(linha institucional). A anterior (nona, a matriz de risco das 141 redes
de MT) teve QG-05 → #650 entregue (#652) e QG-06 → #651 (PR #653, no
Docker local, aguardando o CI para o merge).

- **Avaliou:** só a P5, na pergunta da linha institucional.
- **Material:** `/municipio/comparar-redes?uf=MT&ano=2025`, com e sem o
  filtro de porte e com uma rede destacada (`destaque=5106505`, Poconé),
  com os dados locais (141 de 142 redes com a folha de 2025). Telas no
  Chrome.
- **O trabalho que ele faria:** o auditor do TCE-MT escolhe as redes para a
  fiscalização de 2025 por três critérios de risco:
  1. gasta bem acima das semelhantes e entrega abaixo delas;
  2. muitos professores abaixo do piso;
  3. pouco do Fundeb na folha.
- ⚠️ Simulação: não substitui um auditor de verdade.

## O que ele fez

1. **O padrão na tela:** a faixa central e as medianas no gráfico, com os
   nomes de quem fica bem fora (16 redes), e a coluna "vs. mediana do
   porte" na tabela. A declaração parcial (Jangada e Rosário Oeste) já vem
   separada. Com o destaque, a rede de Poconé abre marcada, a −2,3% da
   mediana das 22 redes do porte.
2. **Critério 1, gasta mais e entrega menos que as semelhantes:** a coluna
   compara a folha por aluno com o porte. O IDEB não tem essa referência, e
   a faixa do gráfico é a da UF (ou do porte filtrado), não a de cada rede.
   O auditor monta fora da tela a mediana do IDEB de cada porte e cruza as
   duas colunas. Saem 5 redes com a folha mais de 10% acima da mediana do
   porte e o IDEB 0,3 ou mais abaixo:

   | Rede | Porte | vs. mediana do porte | IDEB anos iniciais | Mediana do porte |
   |---|---|---|---|---|
   | Santa Cruz do Xingu | até 5 mil | +53,0% | 5,1 | 5,5 |
   | Santa Terezinha | 5 a 10 mil | +28,1% | 4,9 | 5,7 |
   | General Carneiro | 5 a 10 mil | +21,8% | 4,9 | 5,7 |
   | Novo São Joaquim | 5 a 10 mil | +14,7% | 5,2 | 5,7 |
   | São José do Xingu | 5 a 10 mil | +11,1% | 4,6 | 5,7 |

3. **Critério 2, abaixo do piso:** a coluna é o número de profissionais.
   Ordenada, começa pelas redes grandes: Primavera do Leste (286 de 864) e
   Rondonópolis (249 de 2.589, 9,6%). As piores na proporção ficam para trás:
   Luciara (20 de 23, 87%), Porto Esperidião (135 de 170, 79%) e Guarantã do
   Norte (213 de 334, 64%). A proporção é calculada fora da tela.
4. **Critério 3, Fundeb:** a coluna ordena, e as notas dizem que não é a
   verificação legal. 41 redes ficam abaixo de 70%. Isso basta para a
   triagem.
5. **Levar a seleção para o papel de trabalho:** não há como baixar a
   tabela da comparação. Ele copiaria linha por linha (detalhe, abaixo).

## O que funciona para ele

- A matriz começa e quase termina na tela: UF inteira, padrão do porte,
  declaração parcial separada, rede destacada pelo link, Fundeb ordenável.
  As duas contas que ainda saem da tela são cruzamentos de colunas que a
  tela já tem.

## Achados novos

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| QG-07 | atrapalha | **"Gasta mais e entrega menos que as semelhantes" exige cruzar colunas fora da tela.** A folha tem a referência do porte, e o IDEB não. Pedido: <ul><li>a diferença do IDEB da rede para a mediana do porte, ao lado da folha;</li><li>uma marca (ou um filtro) "acima no gasto e abaixo no resultado" com o critério dito na tela, por exemplo folha acima da faixa central do porte e IDEB abaixo dela;</li><li>as redes marcadas listadas acima da tabela.</li></ul> Associação não é causa, e a tela diz isso. | MT 2025: 5 redes, montadas fora da tela, de Santa Cruz do Xingu (+53%, IDEB 5,1 contra 5,5) a São José do Xingu (+11,1%, IDEB 4,6 contra 5,7). | P5, P2, P6 |
| QG-08 | atrapalha | **"Abaixo do piso" é só o número de profissionais.** A ordenação aponta as redes grandes e esconde as pequenas com quase todo o magistério abaixo do piso. Pedido: a proporção do magistério abaixo do piso (os abaixo sobre os profissionais do magistério da folha), ordenável, ao lado do número, com a mesma ressalva de não ser a verificação legal. | Rondonópolis 249 de 2.589 (9,6%) aparece à frente de Luciara 20 de 23 (87%), Porto Esperidião 135 de 170 (79%) e Guarantã do Norte 213 de 334 (64%). | P5, P2, P6 |

**Detalhes** (sem issue própria; podem entrar junto):
- A tabela da comparação não sai da tela. Um "baixar a tabela (CSV)" com
  as colunas, os avisos e o critério da declaração parcial poria a seleção
  no papel de trabalho. É só a saída: a leitura continua na tela.

## Veredito

**Adotaria em piloto** (sobe de "não adotaria", orientando produto). Pela
primeira vez a triagem de MT se faz na tela, sem nenhum achado que
bloqueie. A UF inteira vem com o padrão do porte e a declaração parcial
separada, e o link leva à rede. Os dois achados tiram as últimas contas
feitas fora da tela. O piloto é a linha institucional prevista no
posicionamento: dados públicos neutros, TCE como usuário, depois do piloto
da P2.

## Encaminhamento

Duas issues, com a aprovação do developer: QG-07 → #654 (gasta mais e
entrega menos que as semelhantes) e QG-08 → #655 (a proporção abaixo do
piso). O detalhe
da exportação entra junto do QG-07.

## Andamento

- QG-08 → #655, entregue (#656, 2026-11-29): a parte do magistério abaixo do piso (sobre quem recebeu 3 meses ou mais), ordenável na comparação, com o número ao lado, e dita no painel da rede.
- QG-07 → #654, entregue (#657, 2026-11-29): o quadro "gastam mais e entregam menos que as semelhantes" (quartis do porte), o filtro, o anel no gráfico, a coluna do IDEB contra a mediana do porte e o CSV da comparação.
