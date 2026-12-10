# Avaliação: o assessor do gestor, com o perfil da escola e os apontes proativos (proposta da #854), de 2026-12-10

O developer pediu, antes de fechar o épico #837, a issue da extensão que ficou fora da v1 (DN-05: sugerir pelo perfil da escola). Ela é a fundação de um **assessor do gestor** em três frentes: o planejamento, as finanças e as normas. A #854 traz a proposta e o plano. A peça 0 do plano é esta rodada, porque a DN-05 pediu "com as personas de novo".

- **Avaliaram:** P1 (quem recebe o aponte), P2 (quem vê o agregado da rede), P5 (para quem o aponte não pode virar justificativa de despesa) e o Tech Lead (o método e os insumos).
- **Não se aplica:**
  - **P3:** a rede privada não recebe o PDDE;
  - **P4:** o aponte é sobre o plano e o dinheiro de uma escola, que não são dado de pesquisa;
  - **P6:** os apontes são privados da escola e da rede, e a P6 só usa dado público.
- **Material:**
  - a proposta (#854);
  - as fichas `gestor/normas-do-pdde.md`, `gestor/dinheiro-da-escola.md`, `gestor/plano-de-manutencao.md`, `gestor/planos-gestao.md` e `gestor/visao-da-rede.md`;
  - a avaliação das normas (`2026-12-10-diretrizes-normativas.md`);
  - a verificação dos insumos na base local (abaixo).
- ⚠️ É uma simulação, e a funcionalidade ainda não existe: a avaliação é da proposta, não de uma tela.

## 1. O que a verificação dos insumos encontrou

Na base local (`edumaps_dev`, 2026-12-10):

| Insumo da proposta | Verificação |
|---|---|
| As destinações que a escola recebe | **136.070 escolas** receberam o PDDE em 2025, com **3,6 destinações** em média (até 12). As mais comuns: PDDE Básico, 1ª e 2ª parcela (109.629 escolas); Educação Conectada (103.979); Escola e Comunidade (28.771); Primeira Infância (26.441); Cantinho da Leitura (17.540); Diversidades Étnico-Raciais (16.598). |
| O acervo de normas para dizer "o que a norma permite" | **8 normas** (4 gerais, 4 de destinação), **548 trechos**, dos quais **20 marcados como base** e **17 como vedação**. Só o **PDDE Básico** (exercícios de 2021 em diante) e o **Toda Matemática** (2026) têm norma própria. O Educação Conectada, o Escola e Comunidade, o Cantinho da Leitura e os programas do Equidade só têm a resolução geral. |
| O prazo da prestação de contas da rede | **Nenhuma rede informou** o prazo na base local (`rede_pdde_prazos` vazia). O FNDE deixa esse prazo com a rede. |
| A lacuna de acessibilidade no Censo | **32.362 de 137.370** escolas públicas (estaduais e municipais) em funcionamento declaram **nenhuma** acessibilidade (23,6%). |
| O saldo parado | Calculado só para as escolas que **registram as ações do PDDE no plano** (#761). Para as demais, o sistema não sabe o que foi gasto. |

## 2. As avaliações

### P1 — a diretora (quem recebe o aponte)

**A pergunta dela:** "O que eu deveria olhar esta semana, e o que posso fazer com o dinheiro que tenho?" Ela não pergunta por uma lista de indicadores.

| Id | Achado | Gravidade |
|---|---|---|
| AS-01 | **Poucos apontes, cada um com o que fazer.** Dez sinais no painel são ruído, e ela desiste. No painel ficam no máximo três, ordenados pelo **prazo** (não por uma nota), com o resto em "ver todos". Cada aponte traz o botão do que fazer ali mesmo: virar ação, virar necessidade, ou dispensar com o motivo. | bloqueia |
| AS-02 | **"Saldo parado" para quem não registra o gasto a coloca mal.** Se a escola não registra as ações do PDDE no plano, o sistema não sabe se o dinheiro está parado. Dizer "parado" diante da secretaria, sem explicar, é o número que ela abandona. Para essas escolas, o aponte é outro: "a escola recebeu R$ X em <data> e o plano não registra gasto; registre para acompanhar o saldo". Nunca "parado". | bloqueia |
| AS-03 | **O Censo pode estar atrás da escola.** A falta de acessibilidade vem do Censo do ano anterior, e a rampa pode já existir. O aponte diz o ano do Censo, e "já resolvido" o dispensa sem voltar. São 23,6% das escolas públicas: se entrar, entra depois dos sinais do dinheiro. | atrapalha |
| AS-04 | **Um e-mail só.** O resumo diário já traz os prazos do plano. O aponte novo entra nele, não num segundo e-mail. | detalhe |

**Veredito sobre a proposta:** adotaria **com ressalvas**. Com AS-01 e AS-02, o assessor responde a pergunta da semana dela no lugar onde ela já planeja. Sem elas, é mais uma lista de alertas.

### P2 — o secretário (quem vê o agregado da rede)

| Id | Achado | Gravidade |
|---|---|---|
| AS-05 | **O aviso da prestação depende do prazo que a rede não informou.** Na base, nenhuma rede informou. Sem o prazo, as escolas não recebem o aviso, e ninguém sabe por quê. A visão da rede mostra "sem prazo informado: as escolas não recebem o aviso da prestação", com o link para informar. O aponte da escola usa o fim do exercício como referência, e diz isso. | bloqueia |
| AS-06 | **O agregado com o desfecho, não só a contagem.** Ele quer saber se o aponte virou ação, foi dispensado ou ficou parado, porque é a rede que responde ao FNDE. A peça 5 mostra, por escola, os apontes e o que a escola fez com eles, como a #842 mostra a decisão. | atrapalha |
| AS-07 | **O limiar da rede.** O prazo do "saldo parado" já é configurável pelo administrador. Ele gostaria do seu, por rede. Fora da v1. | detalhe |

**Veredito sobre a proposta:** adotaria **em piloto** (mantido). A #842 mostra o que está errado. O assessor mostra o que poderia ser feito antes do prazo, e é o argumento de venda da prestação devolvida que a rodada anterior apontou.

### P5 — o conselheiro e o auditor (para quem o aponte não pode virar justificativa)

| Id | Achado | Gravidade |
|---|---|---|
| AS-08 | **O aponte não é fundamento da despesa.** Se a prestação de contas disser "o sistema sugeriu", a sugestão vira justificativa, e a responsabilidade se dilui. O relatório da prestação continua a citar só a norma consultada na ação e a decisão da escola (#841). O aponte fica no histórico da ação, como origem, sem peso de justificativa. | bloqueia |
| AS-09 | **O rastro do aponte.** Cada aponte guarda a versão das regras (`assessor-v1`), os dados que o dispararam e a data, como a procedência dos trechos na #841. A auditoria precisa reproduzir por que o sistema apontou. | atrapalha |

**Veredito sobre a proposta:** adotaria **em piloto** (mantido; orienta produto), com AS-08.

### Tech Lead — o método e os insumos

| Id | Achado | Gravidade |
|---|---|---|
| AS-10 | **O acervo não cobre as destinações mais comuns.** Só o PDDE Básico e o Toda Matemática têm norma própria. O Educação Conectada (103.979 escolas), o Escola e Comunidade (28.771), o Cantinho da Leitura (17.540) e o Equidade só têm a geral. Para eles, "o que a norma permite" (peça 3) sairia da resolução geral e seria raso, ou errado. Antes da peça 3, carregar as resoluções das destinações com mais escolas (cada download com o OK do developer). Ou a peça 3 vale só onde há norma própria, e diz isso. | bloqueia (a peça 3) |
| AS-11 | **Poucos trechos de base.** São 20 trechos marcados como base em 548. A busca do sinal para os trechos de base depende dessa marca, e com 20 a resposta é estreita. Medir a cobertura no conjunto de avaliação da peça 3 antes de abrir a tela. | atrapalha |
| AS-12 | **O perfil reaproveita, não recalcula.** A peça 1 usa o que já existe (o contexto do saldo, o IVET da escola, a linha do tempo do PDDE). O resultado é guardado por dia, porque o resumo das 07:00 roda para todos os gestores. | detalhe |

**Sobre a ordem:** as peças 1, 2 e 4 são determinísticas e não dependem do acervo, então podem ir antes. A peça 3 espera a AS-10.

## 3. A proposta corrigida

- **A v1 do assessor são as peças 1, 2 e 4**, só com sinais de regra, sem o modelo de linguagem:
  - **dinheiro sem registro** (AS-02): para quem não acompanha o PDDE no plano, o recebido sem gasto registrado; para quem acompanha, o saldo parado;
  - **necessidade essencial aberta sem fonte**, com o saldo de uma destinação que paga aquele tipo de despesa (custeio ou capital, pela natureza da necessidade);
  - **a prestação de contas chegando**, com ações PDDE sem consulta às normas ou com a vedação sem decisão, pelo prazo da rede ou, sem ele, pelo fim do exercício (AS-05);
  - **pendência no FNDE**.
- **Na tela:** no máximo três apontes no painel, pelo prazo, cada um com virar ação, virar necessidade ou dispensar (AS-01). No resumo diário, no mesmo e-mail (AS-04).
- **Rastro:** a versão `assessor-v1` em `/fontes`, os dados do aponte e o desfecho (AS-09).
- **Fora da prestação de contas como fundamento** (AS-08): o aponte é origem no histórico da ação.
- **A infraestrutura do Censo** (AS-03) entra depois dos sinais do dinheiro, com o ano do Censo e "já resolvido".
- **A peça 3** (o que a norma permite) espera a AS-10: o acervo das destinações mais comuns, com o OK do developer para cada download.
- **A peça 5** (a rede) traz o desfecho (AS-06) e o aviso de prazo não informado (AS-05).

## 4. O encaminhamento (abertas com a aprovação do developer: #855 a #859)

Issues filhas da #854:
1. **O perfil da escola e os sinais de regra** (peças 1 e 2, com AS-02, AS-05, AS-09 e AS-12) → #855.
2. **Os apontes no painel e no resumo diário** (peça 4, com AS-01, AS-04 e AS-08) → #856.
3. **O acervo das destinações mais comuns** (AS-10): Educação Conectada, Escola e Comunidade, Cantinho da Leitura e os do Equidade, com o OK do developer para cada download → #857.
4. **O que a norma permite para cada aponte** (peça 3, depois da #857, com AS-11) → #858.
5. **Os apontes na visão da rede** (peça 5, com AS-05 e AS-06) → #859.
