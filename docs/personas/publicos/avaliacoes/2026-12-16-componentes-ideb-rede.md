# Avaliação: os componentes do IDEB da rede, de 2026-12-16

Rodada pedida pelo developer depois do ciclo do IDEB oficial (#915, #916, #919 a #921 e #925). Esse ciclo trocou a média das escolas pelo IDEB oficial do INEP em todas as telas que falam do "IDEB da rede", mas deixou de fora a nota do SAEB e o rendimento (a aprovação). São as duas partes do IDEB (IDEB = N × P), e o arquivo do INEP traz as duas por rede (`clean.ideb_redes`: `nota_media`, `indicador_rendimento`, `aprovacao_si_4`, notas de matemática e de português).

A pergunta é da P2 e da P6: **o IDEB da rede subiu; foi o aprendizado ou a aprovação?**

- **Avaliaram:**
  - P2, a secretaria: lê "onde o IDEB perde" (a série da rede) e a variação na comparação das redes;
  - P6, a jornalista: escreve "o IDEB subiu, mas a nota caiu";
  - P4, a pesquisadora: lê o desempenho da rede pela API.
- **Não se aplica:**
  - P1: o painel da escola decompõe o IDEB da própria escola, que já é o oficial;
  - P3: a rede privada não tem IDEB de rede;
  - P5: a leitura dela (a folha contra o IDEB) usa o IDEB, que já é o oficial.
- **Material:** o Docker local, com `clean.ideb_redes` (de 2005 a 2025) e `clean.ideb_notas_escolas`. As telas e rotas avaliadas:
  - "onde o IDEB perde" (`/api/redes/<ibge>/ideb-decomposto`, método `ideb-decomposto-v1`);
  - a comparação das redes, com a variação desde 2023 (#916);
  - o desempenho da rede (`/api/network/<ibge>/performance`).
- ⚠️ É uma simulação: não substitui usuários reais.

## Medições

**1. "Onde o IDEB perde": a série da rede é a da escola mediana.** A série da rede (#881) decompõe o IDEB da **escola mediana** de cada edição, e não o da rede. A própria tela avisa que as escolas mudam de uma edição para outra (em Salvador, de 185 a 320 nos anos iniciais). O INEP divulga N e P da rede em cada edição, sem esse problema de composição.

Nas redes municipais dos anos iniciais, comparando a escola mediana com a rede (N e P oficiais):

| Comparação | Redes | A explicação troca (nota × rendimento) | O sentido troca (subiu × caiu) |
|---|---|---|---|
| De 2023 a 2025 | 2.870 | 405 (14%) | 383 (13%) |
| Da primeira à última edição (a frase da série) | 5.162 | 459 (9%) | — |

Em 383 redes, portanto, a série de "onde o IDEB perde" diz que o IDEB da escola mediana caiu (ou subiu), enquanto a comparação das redes mostra o IDEB oficial da mesma rede indo para o lado oposto. Em Salvador, as duas contas concordam (a variação de 2005 a 2025 veio mais do rendimento), mas o 2025 da mediana tem P = 1,00, e o da rede, 0,99.

**2. A comparação das redes: a variação não diz de onde veio.** A coluna "variação desde 2023" (#916) mostra quanto o IDEB oficial mudou, mas não diz se a mudança veio da nota ou da aprovação. Com N e P oficiais, a conta é exata: ΔIDEB = ΔN·(P₀+P₁)/2 + ΔP·(N₀+N₁)/2. Nas redes municipais, de 2023 a 2025:

| Etapa | Subiram | Subiram mais pelo rendimento | Subiram com a nota do SAEB caindo | Caíram | Caíram mais pelo rendimento |
|---|---|---|---|---|---|
| Anos iniciais | 4.046 | 470 | 122 | 840 | 52 |
| Anos finais | 2.198 | 871 (40%) | 250 | 656 | 95 |

Nos anos finais, 4 em cada 10 redes que subiram o fizeram mais pela aprovação, e 250 subiram com a nota caindo. A secretaria que comemora a alta e a jornalista que a noticia não veem isso na tela.

**3. O desempenho da rede pela API: o IDEB é oficial, mas as partes não.** Desde a #919, o `ideb_medio` do desempenho é o oficial. Ao lado dele, `nota_media`, `nota_matematica`, `nota_portugues` e `aprovacao_media` continuam sendo médias das escolas.

| Salvador, rede municipal, anos iniciais, 2025 | Na API | INEP |
|---|---|---|
| IDEB | 5,6 (oficial) | 5,6 |
| Nota padronizada (N) | 5,79 | 5,69 |
| Aprovação (%) | 99,04 | 99,1 |
| Matemática (SAEB) | 213,83 | 210,94 |

A conta não fecha: 5,79 × 0,99 dá 5,7, e não o 5,6 que aparece na mesma linha. No país, em 2025, a nota padronizada da média das escolas difere da oficial em 0,2 ponto ou mais em 1.324 redes municipais nos anos iniciais e em 887 nos anos finais. Na matemática, a diferença passa de 5 pontos do SAEB em 1.501 e em 1.061 redes. Esses campos não aparecem na página (o gráfico só mostra o IDEB): o problema é da API, que a P4 usa.

**4. O fluxo entre as redes** (`/api/ideb-decomposto/redes`, público) mede o quanto o fluxo tira do IDEB da escola mediana, e diz isso. Em 2025, nos anos iniciais, a contagem de redes em que o fluxo tira 0,5 ponto ou mais é de 16, contra 19 pela rede (N e P oficiais), em 551 redes com 15 escolas ou mais; as duas contas divergem em 7. A pergunta ali é sobre a distribuição das escolas, e a tela diz que é a escola mediana: **não é achado**.

## Achados

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| CR-01 | atrapalha | **A série de "onde o IDEB perde" decompõe a escola mediana, não a rede.** Em 13% das redes municipais (383 de 2.870, anos iniciais, de 2023 a 2025), ela vai para o lado oposto ao do IDEB oficial que a comparação das redes mostra. O INEP divulga N e P da rede, e a série pode usá-los. É um método versionado: sobe para `ideb-decomposto-v2`. | Medição 1. | P2, P4 |
| CR-02 | atrapalha | **A variação do IDEB na comparação das redes não diz se veio da nota ou da aprovação.** Nos anos finais, 871 das 2.198 redes que subiram o fizeram mais pela aprovação, e 250 subiram com a nota caindo. A conta é exata com N e P oficiais. | Medição 2. | P2, P6 |
| CR-03 | detalhe (API) | **O desempenho da rede pela API junta o IDEB oficial e as partes da média das escolas** (nota, SAEB e aprovação), e a conta não fecha. Não aparece na tela; afeta quem usa a API. | Medição 3. | P4 |

## Vereditos

| Persona | Veredito |
|---|---|
| P2 | adotaria em piloto (mantido) |
| P4 | adotaria (mantido), com a ressalva do CR-03 ao usar o desempenho da rede pela API |
| P6 | adotaria (mantido) |
| P1, P3, P5 | não se aplica |

## Encaminhamento (issues #928 e #929)

O developer aprovou as issues em 2026-12-16; entregues nas PRs #930 e #931 (ciclo [2026-12-16 (i)](../ciclos/2026-12-16-partes-ideb-rede.md)).

- **CR-01 (#928):** a série da rede em "onde o IDEB perde" passa a vir de `clean.ideb_redes` (N, P e o IDEB oficiais, da rede municipal ou da estadual). O aviso de composição sai, porque deixa de valer. A mediana das escolas fica como a referência da distribuição (os casos por escola). O método sobe para `ideb-decomposto-v2`, com o histórico.
- **CR-02 (#929):** na comparação das redes, a variação do IDEB ganha a parte da nota e a do rendimento, por etapa: na dica da célula, na frase da UF (quantas redes subiram mais pela aprovação, e quantas com a nota caindo) e no CSV. Onde a variação é da média das escolas (origens diferentes), segue sem decompor.
- **CR-03 (#928):** o desempenho da rede pela API passa a trazer a nota, o SAEB e a aprovação oficiais quando o IDEB é oficial (com a origem), e guarda as médias das escolas em campos próprios, como já faz com o `ideb_media_escolas`. Por ser detalhe, pode entrar junto do CR-01, sem issue própria.
