# Avaliação: a primeira semana do piloto da secretaria, de 2026-12-15

Rodada pedida pelo developer ("nova rodada de curadoria"). O tema é a **primeira semana do piloto da P2**, numa rede grande: a secretaria recebe a conta de rede, abre "O dinheiro da rede" e convida as diretoras. A pergunta não é sobre uma funcionalidade, e sim sobre o caminho: a visão da rede aguenta uma capital, e o primeiro acesso leva às respostas?

- **Avaliaram:** P2 (a secretaria do piloto) e P1 (a diretora convidada).
- **Não se aplica:**
  - P3: a rede privada não entra no piloto da P2;
  - P4: não há método novo;
  - P5: o CACS entra pela oferta do município, depois da primeira semana;
  - P6: não há tela pública.
- **Material:**
  - as ajudas `docs/ajuda/rede/primeiros-passos.md` e `docs/ajuda/gestor/primeiros-passos.md`;
  - a página "O dinheiro da rede" e o IDEB esperado;
  - uma conta de rede de teste ligada à rede municipal de Salvador (414 escolas ativas), na base local, apagada no fim;
  - as medições abaixo.
- ⚠️ É uma simulação, não substitui usuários reais.

## Medições na base local (2026-12-15)

**1. O tempo de cada seção da visão da rede, Salvador (rede municipal, 414 escolas), Docker local.**

| Seção | Tempo sozinha |
|---|---|
| IDEB e o esperado pelo contexto (primeira carga; depois, 10 min de cache) | 10,6 s |
| O que o assessor apontou nas escolas (recalcula as regras de todas as escolas a cada abertura; medido no modelo, sem gravar) | 9,5 s |
| O dinheiro da rede | 2,9 s |
| Manutenção das escolas | 2,4 s |
| As políticas da rede | 1,4 s |
| Matrículas | 1,0 s |
| Prazos, adesões, diretrizes, execução, painel | menos de 0,1 s |

As seções de "O dinheiro da rede" foram abertas juntas, como o navegador faz, sem o assessor. A página levou **4,9 s**, e seções de 0,01 s esperaram até 4,9 s na fila do servidor. Com o assessor junto, a espera passa de 10 s.

**2. Quem da rede já entrou.** A visão da rede não diz que escolas têm conta de gestor. O estado "a escola ainda não viu" do assessor vale tanto para a escola que tem conta e não abriu o painel quanto para a que nunca criou a conta. Na base local, 10 escolas do país têm conta de gestor.

**3. Quem cria a conta da escola.** Qualquer pessoa cria a conta de gestor de qualquer escola só com o código INEP, e a ajuda diz que "não há verificação de titularidade". Desde a #891, a conta da escola vê a faixa do IDEB esperado da escola. A D5 revista (15/12) a mantém fora do público, mas ela chega a quem digitar o INEP. O teste `t/04-api/rede/ideb_esperado.t` cria assim uma conta de escola e recebe 200.

## Achados

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| PL-01 | bloqueia | **Uma conta de gestor sem conferência vê o que a D5 fechou.** Qualquer pessoa vira "gestor" de uma escola pelo INEP e passa a ver a faixa do IDEB esperado e o assessor dela. Num piloto, a secretaria precisa saber que a conta é da diretora, e a escola precisa que ninguém mais a tenha. | Medição 3. A ajuda declara a limitação; a #891 levou a faixa à conta da escola; a D5 revista é de 15/12. | P2, P1 |
| PL-02 | atrapalha | **A secretaria não sabe quais escolas já entraram.** A primeira pergunta da semana ("quantas das 414 diretoras já entraram?") não tem resposta na tela. O assessor mistura "sem conta" com "não abriu o painel". | Medição 2: o estado "a escola ainda não viu" não distingue os dois casos. | P2 |
| PL-03 | atrapalha | **A visão da rede de uma capital demora, e a espera não diz o que está carregando.** O assessor recalcula as regras de todas as escolas a cada abertura (9,5 s em Salvador), o IDEB esperado leva 10,6 s na primeira carga, e as seções rápidas esperam na fila atrás delas. | Medição 1. | P2 |

**Não é achado:**

- **O convite da conta de rede** (P2). Ele é claro, vale 7 dias e uma vez, e a ajuda cobre o "venceu" e o "já usado".
- **O tempo de 1 a 3 s do dinheiro e da manutenção** (P2). Numa capital é aceitável, se a página mostra o que está carregando (PL-03).
- **A escola com dois gestores** (P1). A regra "um responsável pela agenda" já está na ajuda.

## O que funciona

- **P2:** a conta de rede só lê, vê só as redes dela e pode ser revogada na hora. Os quadros novos (políticas, resumo por sinal) saem em menos de 2 s.
- **P1:** a conta da escola se cria em um passo e cai direto no painel. "Esqueci minha senha" funciona pelo e-mail.

## Vereditos

| Persona | Veredito |
|---|---|
| P1 | adotaria (mantido); quer que a conta da escola seja só dela (PL-01) |
| P2 | adotaria em piloto (mantido), **com condição**: confirmar as contas das diretoras antes de abrir o IDEB esperado às escolas (PL-01) |
| P3, P4, P5, P6 | não se aplica |

## Encaminhamento

**Issues abertas com a aprovação do developer (15/12):** #897 (PL-01), #898 (PL-02) e #899 (PL-03).

### O que se propôs

**Próximo ciclo: "a primeira semana do piloto"**:

1. **PL-01, a conta da escola conferida pela rede:**
   - a secretaria confirma (ou recusa) a conta de gestor de cada escola da rede, e pode convidar a diretora por um link, como a conta de rede já é convidada;
   - até a confirmação, a conta da escola não vê o que é só da escola e da rede: a faixa do IDEB esperado e os apontes;
   - escola fora de rede com conta de rede segue como hoje, com o aviso da ajuda.
2. **PL-02, quem entrou:** na visão da rede, por escola: sem conta, conta a confirmar, confirmada, e o último acesso (sem dado pessoal além do nome que a secretaria confirmou). No assessor, "sem conta" passa a ser um estado à parte de "a escola ainda não viu".
3. **PL-03, o tempo da visão da rede:**
   - o assessor da rede lê os apontes já gravados (o job diário e o painel da escola os atualizam), com a data da última atualização e um botão "atualizar agora";
   - cada seção mostra que está carregando, sem prender as outras.

**A decidir pelo developer:** se o PL-01 bloqueia o início do piloto. A recomendação é que sim, porque a D5 revista depende dele.
