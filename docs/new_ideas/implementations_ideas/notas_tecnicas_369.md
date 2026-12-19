# Nota técnica 369: a revisão de UX por público (#1008 a #1015)

Ciclo de 2026-12-18 e 2026-12-19, depois da nota 368. O developer pediu
(18/12) a revisão das principais páginas por público: "as páginas crescem
muito e muitos usuários estão tendo dificuldades em encontrar a informação
que buscam". O diagnóstico e o plano estão em
[`docs/design/2026-12-18-revisao-ux-por-publico.md`](../../design/2026-12-18-revisao-ux-por-publico.md).
Decisões do developer: começar pela base visual nova; as rotas de edição
podem mudar (refazer os vídeos de demonstração afetados); a frase-resposta é
montada no frontend, sem rota nova no backend. Os oito PRs foram mergeados
com o OK do developer, um a um.

| PR | Issue | O quê |
|---|---|---|
| #1016 | #1008 | A base visual: tokens, a fonte Atkinson Hyperlegible Next e os componentes `Secao`, `Resposta`, `IndiceSecoes`, `ComoLer`, `Aviso` |
| #1017 | #1009 | Nenhuma página transborda no celular |
| #1018 | #1010 | O painel do gestor: a frase-resposta, as seções recolhidas e o Mural em `/gestor/mural` |
| #1019 | #1011 | O painel da rede: a frase-resposta e as subpáginas `/rede/escolas`, `/rede/mural`, `/rede/formacoes` |
| #1020 | #1012 | O painel público da escola: um h1, a frase-resposta e as seções recolhidas |
| #1021 | #1013 | Comparar redes (20 linhas e "mostrar todas") e `/fontes` (busca e linhas recolhidas) |
| #1022 | #1014 | A página inicial por público e o menu sem as ferramentas da administração |
| #1023 | #1015 | A auditoria de telas versionada, com teto por página |

## O que foi construído

- **A diagnose virou números.** Um roteiro do Playwright mede cada página em
  desktop (1366×768) e celular (390×844): a altura em telas, os títulos, os
  campos, os links e o transbordo. Na #1015 ele foi para
  `frontend/edumaps/e2e/auditoria/`, com um teto por página e o modo
  `--conta` (o backend contra o banco de fixtures e o seed `mural-rede`).
- **Os componentes da base.** `Secao` (com `recolhivel` e o resumo numa
  linha; recolhida, não renderiza o conteúdo), `Resposta` (a frase e os
  itens com a ação), `IndiceSecoes` (as âncoras do alto).
- **A frase-resposta é montada no frontend** a partir do que a página já lê:
  `respostaPainel.js` (gestor), `respostaRede.js` (rede),
  `respostaEscola.js` (escola). Cada uma tem teste próprio.
- **Ver e editar em páginas separadas.** O Mural do gestor e as três
  subpáginas da rede (`RedeSubpagina` com a sessão e o "Voltar ao painel").

## Os números

| Página | Antes (desktop / celular) | Depois | Teto |
|---|---|---|---|
| Painel do gestor | 5,3 / 8,3 telas; 24 títulos; 23 campos | 1,6 / 1,8; 7 títulos; 0 campos | 2 / 2,5 |
| Painel da rede | 4,1 telas; 21 campos | 1,6 / 2,1; 2 campos | 2 / 2,5 |
| Painel público da escola | 5,3 / 9,0 | 3,0 / 4,0 | 4 / 5 |
| Comparar redes (MT) | — / 44; 805 links | 5,4 / 6,0 | 7 / 7,5 |
| `/fontes` | 150 / 272 | 3,3 / 4,5 | 4 / 6 |
| Página inicial | — | 1,4 / 1,7 | 2 / 2,5 |

A meta do plano para comparar redes no celular era 3 telas; ficou em 6,0.
A tabela é a resposta da página, e linhas mais baixas exigiriam outro
formato (cartão por rede). Fica registrado, sem issue.

## Decisões de design

- **Recolher, não cortar.** Nada saiu do produto: o que não responde a
  pergunta principal da página foi para uma seção recolhida, com o resumo
  numa linha, ou para uma página própria.
- **Recolhida não renderiza.** A seção fechada não monta os filhos, o que
  também poupa as chamadas à API das seções de baixo. Os testes abrem a
  seção antes de procurar o conteúdo.
- **O tour deixa de ser automático** (`primeiroAcesso` v2): a página
  inicial já diz por onde começar.
- **O teto tem folga de ~25%** sobre a medição depois da revisão. Subir um
  teto é decisão explícita no PR; o README da auditoria diz o que fazer
  antes.
- **`pendente` na auditoria:** a página com um problema fora do layout é
  medida e registrada, sem reprovar, com o motivo no `paginas.json`.

## O que a auditoria achou fora do layout

- #1024: `/api/city/:ibge/dinheiro` passa de 60 s no LXC (504).
- #1025: `/api/school/:inep/finance` passa de 60 s no LXC (504).
- #1026: `/api/city/:ibge/piso` diz "sem folha" para municípios com folha.

## Testes

- Vitest: 238 arquivos, 2.010 testes (no último PR de código, #1022).
- Auditoria: 38 de 38 nas páginas públicas e 12 de 12 nas de conta.
- Vídeos de demonstração refeitos: os do Mural e da gestão (#1010) e
  `mural-rede` e `formacao-gestao` (#1011).
- Deploy no LXC a cada PR de código (`deploy_frontend_dev`) e a imagem
  local do `frontend` reconstruída depois de cada merge.

## Pendências

- #1024, #1025, #1026 (as rotas do LXC).
- A avaliação das personas sobre as páginas novas: nenhuma rodada avaliou
  ainda a revisão. Os vereditos abaixo ficam mantidos até lá.
