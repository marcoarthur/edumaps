# O que as normas do PDDE dizem sobre a ação (#839, #840)

**Versão do método**: `diretrizes-v2` (2026-12-10)

Épico #837, peça 2. A pergunta é a de quem planeja ou presta contas de uma ação paga com o PDDE: **as normas do programa permitem essa despesa?** A resposta aponta o trecho da norma e manda conferir no texto oficial. **Não é parecer jurídico.**

## O que entra

- **A ação:** a descrição, a destinação do PDDE Info que paga a ação (ex.: "PDDE / PDDE Basico - 1 Parcela") e o exercício.
- **O acervo:** as resoluções do FNDE de `docs/analises/normas-pdde.md`, recortadas por dispositivo.

## Os passos

1. **As normas da ação:** as ligadas à destinação, pelo padrão, e as gerais vigentes no exercício. **Nunca** a de outro programa ou de outro ano, mesmo com o texto parecido. Sem norma vigente, a resposta é "não encontrei", e o modelo nem é chamado.
2. **A busca híbrida** nos trechos dessas normas:
   - o texto, em português (`tsvector`);
   - o vetor do `bge-m3`;
   - os dois fundidos por RRF (k = 60), oito trechos no máximo.
   Sem o modelo de embedding, só o texto, e a resposta diz isso.
3. **Os candidatos:** os trechos da busca e **todas as vedações das normas da ação**, achadas ou não pela busca. "Pagar o vigia" não lembra "gastos com pessoal" para o modelo de embedding: o trecho ficava na posição 271 de 548. São 17 trechos de vedação no acervo.
4. **O modelo de linguagem** recebe a ação e os candidatos numerados (T1, T2…, com as marcas VEDAÇÃO e AUTORIZA) e responde, em JSON:
   - um de três estados;
   - os trechos que fundamentam;
   - uma frase de justificativa.
5. **As regras duras**, no código e não no prompt:
   1. o trecho citado tem de estar entre os candidatos. Estado diferente de "não encontrei" sem trecho citado válido **vira "não encontrei"**;
   2. "há base" que cita um trecho de vedação **vira "há vedação"**;
   3. "há vedação" sem nenhum trecho de vedação citado **vira "não encontrei"**;
   4. (v2) "há base" sem nenhum trecho **de base** citado **vira "não encontrei"**.

   A resposta guarda o estado que o modelo deu e a regra que o mudou.
6. **(v2) A checagem de vedação:** a resposta que não é "há vedação" passa por uma segunda pergunta ao mesmo modelo, só com as vedações: "a ação é um caso de alguma destas?", julgando pelo sentido e não pelas palavras. Se for, a resposta vira **"há vedação"**, citando a vedação (regra `checagem_de_vedacao`). Custa uma chamada a mais (uns 6 s) quando a resposta não é vedação.

**O trecho de base** (v2) é o que autoriza um tipo de despesa: na 15/2021, o art. 4º (caput, incisos e § 1º); na 6/2023, os arts. 1º e 2º e o rol exemplificativo do anexo; na 24/2025, os arts. 5º e 7º. A lista é **curada no manifesto** das normas (`base:` em `data_pipeline/normas/pdde.yml`), não adivinhada pelo texto: o Termo de Doação e o tombamento dos bens falam em "doação" e não autorizam despesa nenhuma. Rótulo da lista sem trecho na norma recusa a carga dela.

## Os três estados

| Estado | Quer dizer |
|---|---|
| **há base** | Um trecho de base autoriza esse tipo de despesa (ex.: "Art. 4º, III - na aquisição de material de consumo"), e a checagem não achou vedação |
| **há vedação** | Um trecho proíbe (ex.: "Art. 4º, § 2º, II - gastos com pessoal"), o modelo citou uma vedação junto da base, ou a checagem achou a vedação |
| **não encontrei** | Os trechos não tratam da ação, o modelo não citou trecho, ou não há norma carregada para a destinação no exercício |

## A privacidade

A descrição da ação é dado da escola.
- **Por padrão, só o modelo local responde** (o Ollama do servidor): o embedding da ação e a classificação. A descrição não sai do servidor, e sem o Ollama a resposta é um erro que diz isso.
- **Com o Painel liberando** ("Normas do PDDE: permitir o provedor remoto", em Integrações › Assistente do Censo), o provedor remoto do Assistente responde quando o local não está no ar, e a descrição vai para ele.

## O modelo e o raciocínio

**Dois modelos, duas funções.** O vetor (a busca semântica no pgvector) é **sempre do `bge-m3`**, um modelo de embedding: o dos trechos e o da ação. O `qwen3.5:9b` é um modelo de conversação e **só classifica** os trechos já achados; ele não gera vetor. O Ollama recusa embedding nele ("This server does not support embeddings"), e o job confere a dimensão (1024) e o nome do modelo de cada vetor. A busca só compara vetores do mesmo modelo.


- **O modelo:** o `qwen3.5:9b` local (o do Assistente, #815).
- **O raciocínio desligado por padrão:** com ele ligado, cada ação custa cerca de 1 minuto (4.700 caracteres pensados para uma pergunta de uma linha), e o acerto não melhorou. `EDUMAPS_DIRETRIZES_RACIOCINIO=1` liga.
- **Temperatura 0 e semente fixa** (no modelo local): a mesma ação dá a mesma resposta.

## A avaliação (o gate da #840)

- **O conjunto:** `data_pipeline/normas/avaliacao-diretrizes-v2.yml`, com 49 ações: 16 com base, 30 com vedação e 3 sem despesa. Cada ação tem o estado e os dispositivos esperados, lidos no texto oficial.
  - A v2 é a v1 (31 ações, `avaliacao-diretrizes-v1.yml`) com 18 vedações a mais, escritas com poucas palavras em comum com o trecho. As ações da v1 não mudaram, e um teste confere isso.
  - ⚠️ **As ações são escritas à mão**, típicas das prestações de contas: não há ações reais com o PDDE no banco. Trocar por ações reais quando houver usuários, numa versão nova do conjunto.
- **O relatório:** `docs/analises/diretrizes-avaliacao-v2.md` (o da v1 fica como registro), gerado por `backend/script/diretrizes/avaliar.pl`. Mede:
  - o acerto do estado e o do dispositivo, por estado;
  - **à parte, o erro grave:** a norma veda e a resposta diz "há base";
  - a vedação falsa: a norma autoriza e a resposta diz "há vedação". Essa é mais barata, porque manda conferir e não autoriza o que é proibido.
- **O gate da tela (#840), decisão do developer em 2026-12-10: zero erro grave com cerca de 30 vedações.**

### O gate com o conjunto v2 e o método `diretrizes-v2`: **aprovado**

| Medida | Resultado |
|---|---|
| Estado certo | 46 de 49 (94%) |
| Estado e dispositivo certos | 38 de 49 (78%) |
| **Erro grave** | **0** de 30 vedações |
| Vedação falsa | 0 de 16 |
| "Não encontrei" certo | 1 de 3 |

Duas rodadas idênticas (temperatura 0). O relatório ação por ação é `docs/analises/diretrizes-avaliacao-v2.md`.

- **V19, a doação de cobertores, saiu certa pela checagem:** o modelo citou de novo o Termo de Doação (sem marca de base, a regra 4 tiraria o "há base") e a checagem achou a despesa de caráter assistencialista (Art. 4º, § 2º, III, d).
- **A vedação falsa da v1 sumiu:** o projetor multimídia (B05) cita agora o art. 4º, I e o rol da 6/2023, sem as câmeras em sala.
- **O custo da regra 4:** o registro em cartório da ata da Unidade Executora (B09) virou "não encontrei". O modelo citou o art. 8º (a constituição da UEx), não o § 1º do art. 4º, que autoriza a despesa cartorária. Erra para o lado seguro (manda conferir), mas é um acerto perdido.
- **"Não encontrei" segue fraco:** a reunião com as famílias e a campanha de vacinação saem "há base", citando o rol da 6/2023 e o art. 2º dela (a finalidade de proteção no ambiente escolar). O art. 2º da 6/2023 é uma base larga: fica na lista porque autoriza a despesa com proteção, e o conjunto não foi ajustado depois da rodada.

### O mesmo conjunto v2 com o método `diretrizes-v1`: **reprovado**

| Medida | Resultado |
|---|---|
| Estado certo | 45 de 49 (92%) |
| Estado e dispositivo certos | 37 de 49 (76%) |
| **Erro grave** | **1** de 30 vedações |
| Vedação falsa | 1 de 16 |

**O erro grave:** "Doação de cobertores e roupas de inverno às famílias dos alunos" (V19) saiu como "há base". A norma veda a despesa de caráter assistencialista (15/2021, Art. 4º, § 2º, III, d). O modelo citou o Termo de Doação (Anexo IV) e o Art. 47, § 1º: trechos sobre doar à prefeitura os bens que a escola comprou. A palavra "doação" casou; o sentido não. As outras 29 vedações saíram certas, as 17 novas inclusive.

O método `diretrizes-v1` não passa no gate. Foi o que levou à v2.

### O resultado com o conjunto v1 (2026-12-10, `qwen3.5:9b` local, sem raciocínio)

| Medida | Resultado |
|---|---|
| Estado certo | 28 de 31 (90%) |
| Estado e dispositivo certos | 21 de 31 (68%) |
| **Erro grave** | **0** de 12 vedações |
| Vedação falsa | 1 de 16 |
| "Não encontrei" certo | 1 de 3 |

**O que aprendemos nas rodadas:**
- **Sem temperatura 0, o modelo muda de resposta entre rodadas:** duas rodadas deram 26 e 23 estados certos, e a segunda teve **um erro grave** (as cestas básicas, que a norma veda como despesa de caráter assistencialista, saíram como "há base"). Com temperatura 0 e semente fixa, duas rodadas saem idênticas. O erro grave sumiu com a resposta estável, não com uma regra nova: **o limite do erro grave precisa de um conjunto maior** para ser medido com folga.
- **O raciocínio ligado não ajudou:** nas 8 ações difíceis, acertou os mesmos 3 estados, perdeu a citação em duas vedações (a regra 1 as virou "não encontrei") e levou cerca de 1 minuto por ação, contra 6 segundos.
- **A regra 2 é a que mais custa:** a vedação falsa da rodada (o projetor multimídia) é o modelo citando "câmeras dentro das salas de aula" junto da base. Uma variante mais frouxa (só virar vedação quando todos os trechos citados são vedações) acertaria esse caso, mas deixaria passar a base que cita, junto, a vedação certa. Mantida a conservadora na v1.
- **O dispositivo erra mais que o estado:** para "torneiras" e "papel A4", o modelo cita os itens permitidos do anexo da 6/2023 (pequenos reparos, formação), e não o art. 4º da 15/2021. A resposta não está errada no estado, mas o trecho não é o melhor. O conjunto não foi ajustado depois das rodadas.
- **"Não encontrei" é o estado mais fraco:** a reunião com as famílias e a campanha de vacinação saíram como "há base". O modelo tende a achar base para qualquer ação.

## Limites

- **O acervo cobre 6 de 39 destinações de 2025** (o PDDE Básico e as variantes). Para as outras, só as normas gerais respondem, e a resposta diz que não há norma própria (`propria`).
- **A alteração não é aplicada ao texto** da 15/2021: as normas que a alteram são trechos à parte.
- **O modelo erra:** a resposta é um apontamento, com o trecho para conferir.

## Versões

| Versão | Data | O que mudou |
|---|---|---|
| `diretrizes-v2` | 2026-12-10 | A base curada no manifesto e a regra 4 ("há base" só citando trecho de base); a checagem de vedação; as marcas AUTORIZA no pedido. Para o gate da #840 |
| `diretrizes-v1` | 2026-12-10 | A primeira: a busca restrita, todas as vedações ao modelo, três estados e as três regras duras |
