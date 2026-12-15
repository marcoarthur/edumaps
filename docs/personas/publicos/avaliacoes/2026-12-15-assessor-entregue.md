# Avaliação: o assessor do gestor como foi entregue, de 2026-12-15

Rodada pedida pelo developer ("nova rodada de curadoria"). O tema é o assessor do gestor (épico #854) **como foi entregue**: as nove regras de #855 a #870, o cartão "O que merece atenção" no painel da escola e os apontes na visão da rede. A rodada de 2026-12-10 avaliou a **proposta**; depois disso, cinco ciclos entregaram as peças sem rodada nova, com o impacto estimado. O assessor entra no piloto da P2 (decisão do developer, 10/12), e esta é a última leitura antes dele.

- **Avaliaram:** P1 (quem recebe os apontes), P2 (quem os acompanha na rede) e P5 (o conselho, pela pendência no FNDE).
- **Não se aplica:**
  - P3: a rede privada não recebe PDDE;
  - P4: o assessor não é método nem dado de pesquisa; as regras estão publicadas em `/fontes`;
  - P6: os apontes são da escola e da rede, sem tela pública.
- **Material:**
  - a ficha `docs/funcionalidades/gestor/assessor-do-gestor.md`, as ajudas `docs/ajuda/gestor/o-que-merece-atencao.md` e `docs/ajuda/rede/acompanhar-planos-da-rede.md`;
  - o cartão do painel e a tela da rede, com os dados de demonstração;
  - uma medição na base local, feita para esta rodada (abaixo).
- ⚠️ É uma simulação, não substitui usuários reais.

## Medição na base local (2026-12-15)

Para cada escola municipal de cinco redes, as regras do assessor (`assessor-vN`) rodaram sobre o perfil da escola **sem gravar nada**, como se a diretora abrisse o painel hoje sem nada registrado no plano. O cartão mostra os três primeiros pelo prazo; os sem prazo vêm na ordem das regras.

**1. Quantos apontes cada escola recebe, e quais.**

| Rede | Escolas | 0 / 1 / 2 / 3 apontes | "PDDE sem registro" | "Programas a que pode aderir" | Destes, só "depende" | Pendência no FNDE |
|---|---|---|---|---|---|---|
| Taubaté (SP) | 123 | 4 / 0 / 32 / 87 | 119 | 117 | 117 (100%) | 0 |
| Feira de Santana (BA) | 114 | 7 / 11 / 96 / 0 | 100 | 99 | 99 (100%) | 4 |
| Cuiabá (MT) | 167 | 1 / 6 / 160 / 0 | 165 | 160 | 160 (100%) | 1 |
| Salvador (BA) | 415 | 4 / 38 / 367 / 0 | 401 | 369 | 369 (100%) | 2 |
| Belém (PA) | 128 | 57 / 6 / 53 / 10 | 39 | 66 | 66 (100%) | 37 |

Em Taubaté, o terceiro aponte é "necessidades essenciais sem fonte" (89 escolas: rampas e banheiro acessível, vindos do Censo).

Nas cinco redes, **nenhuma escola atende a um programa só pelo que o dado confere**: todas as que recebem o aponte de programas estão em "depende". O aponte e o convite a registrar o PDDE aparecem em quase todas as escolas e ocupam dois dos três lugares do cartão.

**2. Do que o "depende" depende (Salvador, critérios não conferíveis por escola).**

| Critério que falta conferir | Escolas |
|---|---|
| a rede ter aderido à Política Nacional de Educação Ambiental Escolar (Escolas Sustentáveis) | 342 |
| a rede ter aderido à PNEEI (Educação Especial) | 340 |
| a rede ter aderido à PNEEI (Sala de Recursos Multifuncionais) e um professor com formação para o AEE | 259 |
| a rede ter aderido ao Pacto da EJA | 77 |
| a rede ter aderido à PNEERQ | 15 |
| outros (UEx, prédio, matrícula) | menos de 15 cada |

Quase todo o "depende" é **uma decisão da secretaria**: a adesão da rede a uma política nacional. Em Salvador, aderir à PNEEI abriria a Educação Especial a 340 escolas.

**3. A pendência no FNDE (Belém).** 37 das 128 escolas têm pendência da escola (UEx) no exercício de 2025. Destas, **26 não têm repasse registrado no ano** no PDDE Info. O aponte diz "Confira no PDDE Info o que falta", mas não liga a pendência ao repasse que não veio.

## Achados

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| AE-01 | atrapalha | **O aponte que a escola não pode resolver ocupa o cartão.** "Programas a que pode aderir" está no cartão de quase toda escola e, em 100% dos casos medidos, só diz "depende da adesão da rede". A diretora não tem o que fazer além de perguntar à secretaria, e a mesma frase chega a todas as escolas. | Medição 1: 811 de 811 apontes de programa em "depende", nas cinco redes. Medição 2: o critério é a adesão da rede. | P1 |
| AE-02 | atrapalha | **A secretaria não vê a que políticas aderir, nem quantas escolas isso abre.** A pergunta do "depende" é da rede, mas a visão da rede mostra 369 linhas "Programas a que pode aderir", uma por escola. Ela também não tem onde dizer a que políticas já aderiu; por isso o "depende" nunca vira "atende" nem "não atende". | Medição 2: em Salvador, a PNEEI decide a Educação Especial de 340 escolas e a SRM de 259. A tela da rede filtra por sinal, mas não agrega por programa nem por política. | P2 |
| AE-03 | atrapalha | **A pendência no FNDE vem por último e não diz o que já custou.** O aponte de consequência mais séria (a suspensão do repasse) não tem prazo e fica depois dos convites genéricos. Com três apontes à frente, ele sai do cartão e vai para "ver todos". Ele também não diz que o repasse do ano não veio. | Medição 3: em Belém, 26 das 37 escolas com pendência não têm repasse no ano. Na ordem das regras, a pendência vem depois do PDDE, das necessidades e dos programas. Em Taubaté, 87 escolas já têm três apontes. | P1, P5 |
| AE-04 | atrapalha | **O conselho não sabe quantas escolas da rede estão com pendência, nem de quem ela é.** A visão da rede filtra por sinal, mas o total não acompanha o filtro, e quem responde pela pendência (a escola ou a prefeitura) só aparece na frase de cada linha. | Medição 3: Belém, 37 escolas, todas da UEx. A P5 precisa da contagem e do responsável para levar ao CACS. | P2, P5 |

**Não é achado:**

- **"PDDE sem registro" em quase todas as escolas** (P1). Ele é o convite a registrar, e a ajuda diz que não quer dizer dinheiro parado (AS-02). No piloto, ele some à medida que a escola registra. Vale observar no piloto, mas ele deve continuar no cartão.
- **"Necessidades sem fonte" em Taubaté** (P1). As necessidades de acessibilidade vêm do Censo e são essenciais. O aponte está certo.
- **Ordenar por gravidade com uma nota** (P2). O assessor não dá nota (AS-01). O pedido do AE-03 é uma ordem fixa entre os apontes sem prazo, e não uma pontuação.
- **A educação especial sem recurso** (P1). Não disparou nas redes medidas. É coerente com o dado: a regra pede a matrícula do mesmo ano do Censo.

## O que funciona

- **P1:** cada aponte diz o dado, o ano e a fonte, e vira ação ou necessidade em dois cliques. O "não é parecer" está em todos os trechos de norma.
- **P2:** o desfecho por escola ("ainda não viu", "sem resposta", "virou ação") e o aviso da rede sem o prazo da prestação.
- **P5:** a pendência diz de quem é (UEx ou EEx), e o aponte fica fora da prestação de contas como fundamento (AS-08).

## Vereditos

| Persona | Veredito |
|---|---|
| P1 | adotaria (mantido); o cartão precisa mostrar primeiro o que a escola resolve (AE-01, AE-03) |
| P2 | adotaria em piloto (mantido); o AE-02 é a pergunta que o piloto vai fazer na primeira semana |
| P3 | não se aplica |
| P4 | não se aplica |
| P5 | adotaria em piloto (mantido); quer a contagem da pendência por responsável (AE-04) |
| P6 | não se aplica |

## Encaminhamento (issues abertas com a aprovação do developer: #893, #894, #895)

**Próximo ciclo: "o assessor antes do piloto"**, no épico #854:

1. **AE-01 e AE-03 (#893, o cartão da escola):**
   - uma ordem fixa entre os apontes sem prazo: primeiro a pendência no FNDE, depois o que a escola resolve sozinha (necessidades, natureza, saldo) e, por último, os convites (PDDE sem registro, programas);
   - o aponte de programas só em "depende da rede" sai do cartão (fica em "ver todos") e passa a dizer "pergunte à secretaria se a rede aderiu a …";
   - a pendência diz se o repasse do ano não veio.
2. **AE-02 (#894, a rede):**
   - na visão da rede, um quadro por programa e por política: quantas escolas atendem, quantas dependem só da adesão da rede e quantas não atendem;
   - a rede informa as políticas a que aderiu, com a data, como já informa o prazo da prestação de contas;
   - com a adesão informada, o "depende" de cada escola vira "atende" ou "não atende".
3. **AE-04 (#895, a rede e o conselho):** o resumo da visão da rede por sinal, com a contagem que acompanha o filtro e, na pendência, quantas são da escola e quantas da rede.

**A decidir pelo developer:** se a adesão informada pela rede (AE-02) entra no piloto da P2 ou fica para depois.
