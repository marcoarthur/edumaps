# Nota técnica 368: a rede indica, as retiradas para o conselho e o bundle (#1002 a #1004)

Ciclo de 2026-12-18, depois da nota 367. Fecha a rodada GM
([`avaliacoes/2026-12-18-gestao-e-mural-entregues.md`](../../personas/publicos/avaliacoes/2026-12-18-gestao-e-mural-entregues.md)):
o GM-06 e o GM-03, com as decisões recomendadas e aceitas pelo developer.
Também resolve a pendência do bundle, aberta na nota 367. Os três PRs
foram mergeados com o OK do developer.

| PR | Issue | O quê |
|---|---|---|
| #1005 | #1002 | As dependências num chunk próprio; o limite do precache volta a 2 MiB |
| #1006 | #1003 | A rede indica os cursos nacionais e da UF da trilha (GM-06) |
| #1007 | #1004 | As retiradas de foto do Mural no documento da rede para o conselho (GM-03) |

## O que foi construído

- **O bundle (#1002).** O `manualChunks` manda `node_modules` ao chunk
  `vendor`. O bundle principal cai de 2,10 MB para 1,79 MB, e o
  `maximumFileSizeToCacheInBytes` volta ao padrão.
- **A rede indica (#1003).**
  - **A change `formacoes_gestao_indicacoes`:** a tabela tem a oferta, a
    rede, a data e quem marcou. A chave estrangeira é `ON DELETE CASCADE`
    na oferta. É interna, sem GRANT ao `edumaps_leitor`, e o verify falha
    se o leitor tiver SELECT.
  - **A rota** é `PUT /api/rede/formacoes/:id/indicacao`. Ela só aceita as
    redes dos vínculos (403) e só ofertas nacionais ou da UF da rede (404
    na da própria rede e na de outra UF).
  - **O modelo:** `para_rede` traz `indicacoes`, e `para_escola` traz
    `indicada_pela_rede`, só a da rede da escola e só com a conta
    confirmada.
- **As retiradas para o conselho (#1004).**
  - **A rota** é `GET /api/rede/mural/retiradas?ano=`.
  - **O modelo:** `Mural::Identidade->retiradas_ano` conta os pedidos pela
    data de chegada, na hora de Brasília. Quem decidiu sai do
    `access_role` de `resolvido_por`.
  - **A tela:** a seção `RedeDocumentoMural` aparece só no modo do conselho.

## Decisões de design

- **Sem chunk por feature.** O Rollup acusou chunks circulares (gestor ↔
  chat ↔ schools ↔ network-compare). Chunks em ciclo podem quebrar a ordem
  de inicialização dos módulos. Se o bundle crescer de novo, o caminho é
  carregar as rotas sob demanda.
- **"A rede indica" sem efeito de carreira.** É um fato declarado, com a
  data. A ordem da lista não muda, e uma nota manda perguntar à secretaria
  se o curso conta para a carreira. A rede não indica a própria formação:
  ela já é "da sua rede".
- **As retiradas só em totais da rede.** O documento nunca mostra a escola,
  o texto do pedido ou a foto: numa escola pequena, o número aponta quem
  pediu. Não há página pública do Mural da rede, e o conselho já recebe o
  documento.
- **A retirada pela secretaria conta o estado atual:** as fotos retiradas
  no ano que seguem fora do ar. Os pedidos contam o histórico.

## Incidente no merge

O #1007 entrou em conflito com o #1006, só no `docs/e2e/cobertura.md`.
O script de merge apagou o branch remoto mesmo com o merge recusado, e o PR
fechou. O branch local estava intacto. Resolvi o conflito, rodei a suíte
inteira e publiquei o branch de novo. Reabri o PR e só fiz o merge com o CI
verde. **Regra:** apagar o branch só quando o merge devolver `true`.

## Testes

- **Backend, suíte inteira com `-j4`:** 3.113 testes no `main` com os três
  PRs. Testes novos: `formacoes_gestao.t` (a indicação) e `mural_retiradas.t`.
- **Vitest:** 1.979 a 1.980 testes; o build passa.
- **Demos:** `formacao-gestao` com 96 s e `mural-rede` com 139 s, as duas sem
  sobreposição.
- **CI** verde nos três PRs; o LXC e o Docker local foram refeitos a partir
  do `main`.
