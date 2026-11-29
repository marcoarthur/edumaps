# Nota técnica 301: o padrão e a posição de cada rede (#651)

Um PR: #653. Achado QG-06 da nona avaliação da P5 (a matriz de risco das
141 redes de MT).

## O problema

Com 141 redes, o gráfico da comparação virava uma nuvem sem nomes (os
rótulos sumiam acima de 15 redes) e sem referência do padrão; a posição de
cada rede entre as semelhantes saía de uma conta fora da tela; o link do
perfil abria a UF sem marcar a rede.

## Decisões (do developer)

- **O gráfico:** a faixa central (P25 a P75) sombreada nos dois eixos, com
  as medianas; nome só nas redes fora de 1,5× a faixa central em algum eixo
  (a regra das caixas de Tukey; 16 em MT), além das de declaração parcial e
  da destacada. P10–P90 daria 42 nomes; o quadrante "gasta mais e entrega
  menos", 7.
- **A tabela:** a folha por aluno contra a mediana do porte, em %.

## Construção

- **Backend:** `EduMaps::Model::Redes->_uf` calcula a UF inteira (todas as
  redes, sem o filtro de porte) e guarda 10 min no processo. MT leva ~6 s
  na primeira vez e 0,01 s depois. O filtro de porte entra só em
  `comparar`. A mediana do porte é da UF inteira, sem as redes de declaração
  parcial (\`mediana_porte\`, \`redes_porte\`, \`vs_mediana_porte\`).
- **Os nomes:** `posicionarNomes` tenta, para cada nome, direita, esquerda,
  acima e abaixo do ponto. O nome que colide com outro ou sai da área fica
  sem rótulo (a tela diz quantos), e o destaque escolhe primeiro. Um contorno
  claro (`paint-order: stroke`) mantém o texto legível sobre os pontos.
- **O destaque:** `destaque=<ibge>` no endereço dá anel escuro e nome no
  gráfico, a linha marcada e a frase com a mediana do porte. A página rola
  até a linha. Primeiro sai o "carregando", depois o `tick`, depois o
  `scrollIntoView`; sem essa ordem a tabela ainda não existe. Os links do
  perfil da rede e da comparação de redes do município passam o destaque.
- **A busca** filtra a tabela pelo nome, sem acento.
- **Os detalhes:** o aviso de carga da UF inteira; as redes sem folha
  "não carregadas ou sem planilha no SIOPE".
