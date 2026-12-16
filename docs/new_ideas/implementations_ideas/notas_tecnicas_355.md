# Nota técnica 355: as partes do IDEB da rede, nota e rendimento oficiais (#928, #929)

Ciclo de 2026-12-16, depois da nota 354. O ciclo anterior trocou a média das escolas pelo IDEB oficial do INEP em todas as telas, mas deixou a nota do SAEB e o rendimento (as duas partes do índice, IDEB = N × P) como médias ou medianas das escolas. A rodada CR ([`avaliacoes/2026-12-16-componentes-ideb-rede.md`](../../personas/publicos/avaliacoes/2026-12-16-componentes-ideb-rede.md)) perguntou: **o IDEB da rede subiu; foi o aprendizado ou a aprovação?**

| PR | Issue | O quê |
|---|---|---|
| #930 | #928 (CR-01, CR-03) | "Onde o IDEB perde": a série da rede com N, P e o IDEB oficiais (`ideb-decomposto-v2`); a API do desempenho da rede com as partes oficiais |
| #931 | #929 (CR-02) | Comparar redes: de onde veio a variação do IDEB (a nota ou a aprovação) |

## O que foi construído

- **`ideb-decomposto-v2` (#928).** `IdebDecomposto->serie_rede` lê `clean.ideb_redes` (rede municipal ou estadual, a etapa) nas edições em que o INEP divulga N, P e o IDEB. A frase diz "a rede municipal", e não "a escola mediana da rede".
  - **Reserva:** sem nenhuma edição oficial, a série das medianas das escolas (a v1), agora `serie_medianas`, com `origem = mediana_escolas`, a contagem de escolas por edição e o aviso de composição. A tela diz a origem no título ("A série da rede: o IDEB do INEP" ou "…: a escola mediana") e na fonte.
  - **Versão:** `$VERSAO` e um `@HISTORICO` novo no módulo, o cabeçalho de `docs/analises/ideb-decomposto.md` (com a tabela das versões) e `/fontes`. Os casos por escola (aprendizado, fluxo, os dois) e o fluxo entre as redes não mudam: comparam escolas, e a tela diz isso.
- **A API do desempenho da rede (#928, CR-03).** Com `ideb_origem = inep`, `nota_matematica`, `nota_portugues`, `nota_media` e `aprovacao_media` passam a ser os da rede como o INEP divulga (undef onde o INEP não divulga). As médias das escolas vão para `nota_matematica_media_escolas`, `nota_portugues_media_escolas`, `nota_media_escolas` e `aprovacao_media_escolas`. Antes, a conta não fechava na mesma linha (Salvador: 5,79 × 0,99 ≠ 5,6).
- **As partes da variação (#929).** `Redes->ideb_redes` acrescenta `partes` (`nota`, `rendimento`, `mais`, `nota_caiu`, `n`, `p`) quando as duas edições são oficiais e têm N e P. A conta é a exata do produto, a mesma da série (`IdebDecomposto->contribuicoes`): ΔIDEB = ΔN·(P₀+P₁)/2 + ΔP·(N₀+N₁)/2, sobre N × P sem o arredondamento do IDEB publicado.
  - **Na tela:** abaixo da variação, "mais pela nota" ou "mais pela aprovação", e "a nota caiu" na rede que subiu com a nota menor; a conta na dica da célula; a frase da UF conta, das que subiram, quantas subiram mais pela aprovação e quantas com a nota caindo.
  - **No CSV:** `ideb_variacao_parte_nota_<etapa>` e `ideb_variacao_parte_rendimento_<etapa>`.

## Medido (rodada CR, base local)

| | Valor |
|---|---|
| Redes municipais (anos iniciais, 2023→2025) em que a escola mediana ia para o lado oposto ao do IDEB oficial | 383 de 2.870 (13%) |
| …em que a explicação (nota × rendimento) trocava | 405 (14%) |
| A frase da série inteira (primeira à última edição) com a explicação trocada | 459 de 5.162 |
| Redes municipais que subiram de 2023 a 2025, anos finais | 2.198; 871 mais pela aprovação (40%), 250 com a nota caindo |
| …anos iniciais | 4.046; 470 mais pela aprovação, 122 com a nota caindo |
| Nota padronizada da média das escolas a 0,2 ponto ou mais da oficial (2025) | 1.324 redes municipais (anos iniciais), 887 (anos finais) |
| Salvador, municipal, anos iniciais, 2025, na API do desempenho | N 5,79 → 5,69; aprovação 99,04 → 99,1; matemática 213,83 → 210,94 |

## Testes

- `t/02-models/ideb_decomposto.t`: a série oficial (a edição sem N fica de fora, a frase fala da rede, sem aviso nem escolas) e a reserva das medianas, com a origem; a rota.
- `t/04-api/network/performance.t`: as partes oficiais com o IDEB oficial, as médias das escolas nos campos próprios e as partes sem o oficial.
- `t/02-models/ideb_rede_oficial.t`: a rede que subiu pela aprovação com a nota caindo (−0,09 da nota, +0,74 do rendimento); sem N e P, ou com a média das escolas, sem partes.
- **Vitest:** a série oficial e a de reserva (`EscolasPorCaso`); o texto curto, a dica, a frase da UF e o CSV da variação (`comparar.test.js`).
- **Suítes:** backend contra o banco de fixtures do CI com 284 arquivos e 2.778 testes; frontend com 224 arquivos e 1.918 testes (antes da #929, que somou um teste à comparação das redes); o build passa; CI verde nas duas PRs.

## Decisões

- **A mediana das escolas fica onde a pergunta é das escolas.** Os casos por escola e o fluxo entre as redes (`/api/ideb-decomposto/redes`) seguem a escola mediana: a pergunta ali é a distribuição dentro da rede, e a tela diz "a escola mediana". Pela rede, as duas contas divergem em 7 de 551 redes (anos iniciais, 2025): não foi achado.
- **Sem misturar origens na série.** A edição sem N, P ou IDEB oficiais fica de fora da série oficial; a mediana só entra quando não há edição oficial nenhuma.
- **A variação decomposta só com oficial nas duas pontas.** A média das escolas e o caso misto ficam sem partes, como já ficavam sem variação (#916).
- **A suíte local contra o banco de desenvolvimento** falha em cerca de 23 arquivos também no `main`, pelo estado do banco (a configuração do Assistente gravada em 09/12, entre outros). A referência passou a ser a suíte contra o banco de fixtures do CI (porta 55432), como no CI. A configuração do developer não foi tocada.

## Depois

- **LXC (depois de 18/12):** backend e frontend, junto do que já estava pendente (as changes do IDEB oficial e a carga `INEPIdeb`). Este ciclo não tem change nova.
