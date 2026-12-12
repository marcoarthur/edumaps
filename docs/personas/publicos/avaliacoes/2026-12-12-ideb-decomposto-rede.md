# Avaliação: onde o IDEB perde, da escola à rede, de 2026-12-12

Rodada pedida pelo developer para decidir o próximo ciclo, depois do ciclo "onde o IDEB perde" (#871, PR #879, nota 341). As seis personas partem da tela nova, o bloco "Onde o IDEB perde" no painel público da escola, e perguntam o que ele ainda não responde.

- **Avaliaram:** P1, P2, P4, P5 e P6.
- **Não se aplica:** P3. A rede privada tem IDEB em poucas escolas (1.244 linhas de 811 mil), e o mantenedor não decide pelo IDEB.
- **Material:**
  - o painel público da EMEF 35053454 (SP);
  - a ajuda do painel e `docs/analises/ideb-decomposto.md`;
  - a base local (`clean.ideb_notas_escolas` com o rendimento) e o CSV do INEP.
- ⚠️ É uma simulação, não substitui usuários reais.

## Pendências da rodada anterior

- **A pergunta do diretor tem resposta na tela:** "aprovo 98,6% e o meu IDEB é 4,5". Nos anos iniciais de 2023, o fluxo tira 0,1 ponto, e a nota (4,53) está abaixo da mediana das 456 escolas municipais de SP (5,67). O IDEB perde no aprendizado. Não volta como achado.
- **As issues do assessor (#855 a #859, #865 a #870) estão entregues.** Na base local, os apontes cobrem 4 sinais: programa_elegivel 6, pdde_sem_registro 5, inclusao_sem_recurso 3 e necessidade_sem_fonte 2. Sem achado novo: a contagem é de redes de teste, e a leitura real fica para o piloto da P2.

## Achados

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| DX-01 | atrapalha | **A rede não sabe quais escolas perdem o IDEB pela reprovação.** A decomposição está só no painel de cada escola. O secretário precisa da lista para escolher a política: recuperação e correção de fluxo onde o fluxo pesa, aprendizado onde não pesa. A tela da rede (o painel e o contexto do IDEB) não mostra a decomposição. | Anos finais das redes municipais, 2023: 41,9% das escolas perdem 0,3 ponto ou mais pelo fluxo. A resposta muda de rede para rede: em Feira de Santana (BA) são 19 das 21 escolas, em Taubaté (SP) 1 das 34. | P2, P5 |
| DX-02 | atrapalha | **O IDEB subiu porque a escola aprova mais ou porque ensina mais?** O bloco mostra só a última edição, e a série do IDEB não separa as duas partes. O conselheiro e a pesquisadora não veem se a alta veio da aprovação. | Rede municipal de SP, anos finais, medianas de 2015 a 2023: o rendimento subiu de 0,908 para 0,994, a nota de 4,92 para 4,97, e o IDEB de 4,4 para 4,9. A alta veio quase toda do fluxo. Na EMEF 35053454, anos iniciais, a nota caiu de 5,31 (2017) para 4,53 (2023), com o rendimento estável. **Aviso necessário:** o número de escolas com IDEB muda muito por edição (em SP: 537, 83, 431, 174 e 330), e o próprio CSV do INEP traz isso. A série tem de mostrar quantas escolas entram em cada edição. | P5, P4, P1 |
| DX-03 | atrapalha | **Onde a reprovação mais derruba o IDEB?** Não há leitura entre as redes. O jornalista e o conselho não encontram as redes em que o fluxo tira mais que o aprendizado. | Anos finais, redes municipais com 15 escolas ou mais com IDEB, 2023: em 42 delas, o fluxo tira 0,5 ponto ou mais na escola mediana. Exemplos: Oeiras do Pará (PA), 1,58 ponto, com IDEB mediano 2,2; Ipirá (BA), 1,26; Cametá (PA), 0,96, em 55 escolas. | P6, P5 |

**Não é achado:**

- **A decomposição fora da base de análise e do CSV** (P4). O defeito é só do CSV (detalhe); entra junto com a DX-02 se ela for feita.
- **O território não separa a nota do fluxo** (P4). Na rede municipal de SP (anos finais, 2023, 330 escolas), a renda do setor acompanha a nota (r = 0,15) mais que o rendimento (r = 0,05). As duas correlações são fracas e não pedem um painel novo.
- **O número de escolas com IDEB por edição** é do INEP (participação no SAEB), não da carga. A contagem confere com o CSV.

## O que funciona

- **P1:** a frase do caso responde ao diretor, com a mediana do município e as semelhantes.
- **P2:** a escola mostra a mesma leitura que a rede usaria; falta juntar as escolas (DX-01).
- **P4:** o método é o do INEP (N × P), versionado (`ideb-decomposto-v1`), com a conferência na base documentada.
- **P5:** a fonte, a edição e o limiar estão na tela e no método.
- **P6:** a pauta "a escola aprova sem ensinar?" sai do painel de uma escola, com fonte.

## Vereditos

| Persona | Veredito |
|---|---|
| P1 | adotaria (mantido) |
| P2 | adotaria em piloto (mantido); a DX-01 é a tela que levaria à secretaria |
| P3 | não se aplica |
| P4 | adotaria (mantido) |
| P5 | adotaria em piloto (mantido) |
| P6 | adotaria (mantido) |

## Encaminhamento (aprovado pelo developer em 2026-12-12: #880, #881, #882)

**Próximo ciclo: "onde o IDEB perde, na rede"**, com três issues, no épico #689:

1. **DX-01:** as escolas da rede por caso (aprendizado, fluxo ou os dois), por etapa, na página do contexto do IDEB da rede, com login de rede.
2. **DX-02:** a série da nota e do rendimento, na escola e na rede, com o número de escolas por edição. Leva junto a decomposição na base de análise.
3. **DX-03:** a leitura entre as redes, pública: as redes em que o fluxo mais tira, por UF, com o CSV.

**Fica no backlog:**

- **#697** (o IDEB esperado pelo contexto): a fase 2 do épico. Pede uma rodada da P1 e da P2 antes de publicar.
- **#698** (os indicadores do INEP: distorção idade-série, regularidade docente e outros): completa a DX-01, porque a distorção idade-série explica parte do fluxo. Exige download, com o OK do developer.
- **#454** (o IDEB no catálogo de fontes): é operacional e pequena, e pode ir junto do ciclo.
