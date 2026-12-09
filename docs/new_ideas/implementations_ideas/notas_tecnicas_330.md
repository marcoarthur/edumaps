# Nota técnica 330: a rodada DV, a geração que vem e o atrasado que some (#807–#810)

Ciclo de 2026-12-09. A rodada com os seis públicos depois da nota 329 achou quatro perguntas sem resposta na tela (DV-01 a DV-04). As quatro viraram histórias e foram entregues no mesmo dia. Cada plano teve as decisões do developer, e cada merge teve o OK dele. No mesmo dia, a pedido do developer e fora da rodada, entrou o Ollama local como provedor de LLM (#815, abaixo).

## O ponto de partida

A rodada (`docs/personas/publicos/avaliacoes/2026-12-09-todas-as-personas.md`) usou as telas da nota 329 sobre os dados reais:
- a série de crianças (SINASC) parava na última edição do Censo, mas as crianças da pré-escola até 2029 já nasceram;
- a comparação de redes por etapa não tinha a geração ao lado: "a pré cai 7,9%" sem dizer que a geração caiu 8,1%;
- o painel público da escola não tinha as crianças da idade: elas só apareciam no painel da rede, com login;
- a lista do PDDE retido mostrava só a pendência mais recente de cada escola, e as 59 prefeituras de 2024 sumiam da lista sem o atrasado pago.

## O que foi construído

| Issue | PR | Peça |
|---|---|---|
| #807 (DV-01) | #811 | **As crianças dos próximos anos, que já nasceram.** `nascidos` ganha as edições seguintes cuja coorte tem todas as UFs: a pré até 2029; a creche, "ainda nascendo". No painel da rede, a série até 2029 e a frase. No mercado (da escola e do ponto livre), "A geração da pré-escola na cidade". |
| #808 (DV-02) | #812 | **A geração ao lado das redes.** Na comparação, com a creche ou a pré: as crianças da idade de cada município, a diferença em pontos, o filtro "perdeu mais de 5 pontos além da geração", a frase da UF com a contagem e o CSV. |
| #809 (DV-03) | #813 | **As crianças da idade no painel público da escola.** A coluna "Crianças da idade em <município>" na creche e na pré e uma frase neutra com a escola, a rede e a geração, com as da pré que já nasceram. |
| #810 (DV-04) | #814 | **O PDDE retido por exercício** (`pdde-retido-v2`). O seletor de exercício na comparação e na página do município. A pendência, o devido e o pago são os do registro daquele ano. A frase das prefeituras do exercício anterior que saíram da lista sem o atrasado pago. |

## Decisões

- **A geração, não a matrícula prevista.** As telas dizem "as crianças da idade já nasceram", nunca "a escola terá". A creche não ganha edições futuras: a coorte inclui o ano corrente, e um número pela metade enganaria.
- **A variação contra a última edição do Censo.** A pergunta do secretário é "quanto ainda vai cair a partir de hoje", e não a queda acumulada.
- **A diferença em pontos e o limite de 5.** Na comparação, o filtro mostra a rede que perde muito mais que a geração. A contagem segue a regra do "pelo menos 1.000 alunos" da tela, que olha a rede inteira. Por isso a tela mostra 45 de 398 redes, e não os 11 de 140 que a rodada mediu pela matrícula da pré.
- **Frase neutra no painel público.** A escola, a rede e a geração lado a lado, sem a diferença em pontos: a tela pública não julga a escola.
- **A pendência daquele ano (`pdde-retido-v2`).** Com o registro mais recente de cada escola, a pendência resolvida apagava o atrasado. O exercício padrão é o mais recente **do próprio escopo** (o município, a UF ou o país). Isso também evita que anos de teste de um arquivo mudem o padrão dos outros com `-j4`.
- **O que o dado não diz, a tela diz.** O PDDE Info não publica o pagamento retroativo à parte, e o aviso diz isso. Um ano sem dado na página do município volta ao mais recente, em vez de derrubar a página.

## Resultados

- **Taubaté, crianças da idade da pré:** 7.295 em 2025 e 6.436 em 2029 (−11,8%). Em São José dos Campos, −13,3%.
- **SP, pré-escola:** as redes municipais −7,9% e as crianças da idade −8,1%. 45 das 398 redes de mil alunos ou mais perdem mais de 5 pontos além da geração. São Sebastião da Grama tem −45,1% contra −8,2% (−36,9 p.p.).
- **EMEI Albertina, pré:** a escola −25,6%, a rede −5,7%, a geração −8,1%, e 2029 −11,8% sobre 2025.
- **PDDE retido:** em 2024, 59 prefeituras, 742 escolas, R$ 8,88 mi devidos e R$ 1,28 mi pagos. Em 2025, as 59 saíram da lista com R$ 7,6 mi de 2024 sem pagamento. Em AM, Lábrea (134 escolas, R$ 2,69 mi).
- **Main ao fim do ciclo:** backend com 253 arquivos e 2.378 testes; R com 2.464; vitest com 202 arquivos e 1.782. Docker local conferido.

## O que deu errado e foi corrigido

- **Um mock trocado depois da última suíte completa.** O CI do #814 falhou porque o mock da rede passou a `pdde-retido-v2` e um teste ainda esperava v1. Regra: rodar a suíte completa depois de qualquer edição, até de mock.
- **A linha do país do PDDE retido é lenta sem cache.** A regex sobre ~470 mil registros por ano, numa tabela de 1,25 GB, custa ~3 s por exercício. O pré-filtro `LIKE` não ganhou nada. Com o cache por exercício e UF (10 min), o bloco leva de 5 a 10 s só na primeira carga. Se pesar, o próximo passo é uma MV.
- **Um crash do host no meio do ciclo.** O dev se recuperou sozinho. O banco de CI não subia porque o Docker recriou `/tmp/edumaps-ci/ca.crt` como diretório de root. A solução e o procedimento depois de um reboot estão em `docs/admin/ollama-gpu-nvidia.md` (Notas).
- **Timeouts de 5 s no vitest com a máquina em load 19** (`llama-server` e RStudio do developer). Os testes passaram ao rodar de novo, um a um.

## Fora da rodada: o Ollama local (#815, PR #816)

A pedido do developer, no mesmo dia:
- **A GPU.** O Xorg ficou só na Intel, e a NVIDIA inteira para o Ollama. O `granite4.1:8b` foi de 10/34 a 41/41 camadas na GPU. Detalhes em `docs/admin/ollama-gpu-nvidia.md`.
- **O modo `auto` do provedor de LLM** (`analysis/edumapsr/R/llm-provider.R`).
  - Usa o Ollama local se ele responde e tem o modelo; senão, o remoto. Na chamada, há um fallback, uma vez.
  - A ordem é Painel > ambiente > detecção > remoto. O motivo vai no log e na resposta.
  - O modelo padrão é o `qwen3.5:9b`, que acertou as 127 escolas de Taubaté; o `granite4.1:8b` não gerou SQL aceito.
- **Um bug antigo corrigido:** o Ollama sem chave fazia o `ellmer` exigir `OPENAI_API_KEY`, e o Assistente local nunca tinha funcionado.
- **O LXC segue no Gemini.** Detalhes em `docs/admin/llm-provedor.md`.

## Deploy no LXC

O roteiro (`docs/admin/deploy-lxc-2026-11-16.md`) tem os itens de #807 a #810 e de #815. Nenhum tem change nova. Os de #807 a #809 dependem da carga do SINASC do #801.
