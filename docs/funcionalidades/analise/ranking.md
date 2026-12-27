---
titulo: Ranking de escolas
modulo: analise
status: ativo
audiencia: [gestor, pesquisador, investidor]
relacionadas: [painel-escola, clusters, rede-municipal]
---

# Ranking de escolas

> Módulo: `analise` · Status: 🟢 ativo · Público: gestor, pesquisador, investidor

## Resumo

A plataforma posiciona uma escola frente às demais por indicadores diversos,
dentro do município e do estado, ajudando a situar seu desempenho.

## Para quem

Gestores e redes que querem entender onde a escola está em relação às
comparáveis; pesquisadores e investidores que avaliam desempenho relativo.

## O que o sistema permite

- Sistema pode comparar a escola com as demais por indicadores educacionais.
- Sistema pode mostrar a posição no município e no estado.
- Sistema pode combinar múltiplos indicadores em uma leitura de conjunto.
- Sistema pode **listar todas as escolas de um município** ordenadas por um
  indicador, com filtro de rede, o nível socioeconômico (INSE) ao lado e
  exportação em CSV. Só entram escolas em funcionamento; no IDEB e no SAEB, a
  lista diz quantas escolas oferecem a etapa e quantas têm o dado, e avisa
  que a falta não é aleatória. Os arquivos exportados dizem o recorte em cada linha
  (UF, região ou Brasil, porte e mínimo; ou o município e a rede), porque a
  posição só vale dentro dele, e as fontes dos dados (as bases, o órgão, a
  data da carga e o link oficial), para a planilha citar a origem sozinha.
- Sistema pode **mostrar a posição de uma escola** no município e no estado
  num indicador, com o empate visível ("empatada com N escolas") e o "acima
  de X% das outras escolas" contando só as de valor menor; no IDEB, só entre
  as escolas em funcionamento.
- Sistema pode **comparar as redes municipais** dos municípios de um estado
  (ou de uma região, ou do Brasil) por um indicador do IDEB/SAEB: valor da edição mais recente
  (média das escolas da rede), quanto mudou desde a edição anterior **nas
  mesmas escolas** (as que têm o dado nas duas edições, com quantas são) e o
  contexto socioeconômico — a média dos municípios de INSE parecido —, para
  responder "quais redes mais melhoraram?" e "este município entrega parecido
  com os semelhantes?" sem leitura punitiva. Redes com poucas escolas com dado
  ficam de fora e são contadas; o mínimo de escolas por rede é ajustável.
  Só entram as escolas em funcionamento na rede municipal no Censo mais
  recente, como na lista de escolas e na base de análise, e o ranking diz
  quantas ficaram de fora por isso; a conta se refaz pela base de análise.
- Sistema pode **comparar a rede estadual de cada município**, com a mesma
  regra da municipal (média das escolas estaduais do município, mínimo de
  escolas, variação nas mesmas escolas, INSE parecido). Responde à pergunta
  de quem acompanha o ensino médio, que é quase todo da rede estadual: "em
  quais municípios a rede do estado entrega menos?". No ensino médio, a tela
  aponta a rede estadual quando a municipal está escolhida.
- Sistema pode **avisar do salto atípico**: a rede cuja variação fica muito
  acima ou abaixo das outras do recorte (mais de 2 desvios padrão) é marcada,
  com o convite a conferir o dado antes de citar.
- Sistema pode **comparar redes de municípios do mesmo porte**: a população
  estimada pelo IBGE aparece ao lado de cada rede, e o filtro pelas classes
  de tamanho do IBGE refaz o ranking só entre as cidades daquele tamanho.
- Sistema pode **comparar redes de uma região** (Norte, Nordeste, Sudeste,
  Sul, Centro-Oeste): a posição, o contexto de INSE e o salto atípico passam a
  ser medidos entre as redes da região, inclusive junto com o porte.
- Sistema pode **destacar um município** na lista de redes: a posição dele
  no recorte, o motivo quando a rede fica de fora (outro recorte, outro
  porte, poucas escolas ou sem dado) e a sugestão de comparar com os de
  mesmo porte na região ou na UF dele.
- Sistema pode **ordenar os municípios pela taxa de atendimento da creche
  e da pré-escola** (meta 1 do PNE), de quem está mais longe da meta para
  quem está mais perto, em todas as redes, na rede municipal e na municipal
  com as conveniadas, dizendo quantos estão abaixo da meta no recorte.
- Sistema pode **listar as escolas sem infraestrutura básica** de um
  município: quantos dos 4 itens (água, energia, esgoto, banheiro) cada uma
  tem e quais faltam, pelas respostas do Censo Escolar.
- Sistema pode **dizer como cada índice é calculado** (escala, partes e
  ressalvas), na própria tabela, com a **versão da fórmula** dos índices
  próprios; o CSV das escolas leva a versão em toda linha, para que arquivos
  de antes e de depois de uma mudança de fórmula não se confundam.
- Sistema pode **medir a diversidade de cor/raça só com quem declarou a
  cor**, sem premiar a escola que não declara.
- Sistema pode **medir a lotação das salas por turno**, sem tratar como
  lotada a escola que usa a mesma sala em dois ou três turnos.
- Sistema pode **medir a capacidade gestora sem descontar o que o Censo não
  registra**: a escola privada não perde pontos pelo acesso ao cargo, que só
  existe na rede pública, nem a escola sem matrícula pelos gestores por
  aluno. A parte que não se aplica fica de fora, e o peso dela vai para as
  outras.
- Sistema pode **deixar de fora quem não tem o dado**: a escola sem o
  registro de que um índice depende (matrículas, docentes ou gestores no
  Censo) não entra na lista daquele índice, em vez de aparecer no fim com 0.
  Na escola privada, a parte do índice que o Censo não pergunta a ela (o
  acesso ao cargo do gestor e o vínculo dos docentes) fica de fora, com o
  peso redistribuído.
- Sistema pode **ordenar do menor para o maior**, nas duas listas, para achar
  quem está no fim (ex.: escolas com menos infraestrutura).

## Valor

Transforma indicadores isolados em posição relativa, orientando metas e
prioridades de melhoria.

## Relacionadas

- [Painel da escola](painel-escola.md)
- [Clusters de escolas](clusters.md)
- [Comparação de redes](rede-municipal.md)
