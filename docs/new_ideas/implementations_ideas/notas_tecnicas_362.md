# Nota técnica 362: a retirada de imagem no piloto e o quadro da rede em escala (#984 e #985)

Ciclo de 2026-12-18, depois da nota 361. Nasceu da rodada PE ([`avaliacoes/2026-12-17-mural-personalizacao-entregue.md`](../../personas/publicos/avaliacoes/2026-12-17-mural-personalizacao-entregue.md)), que avaliou a personalização do Mural já entregue.

**Decisão do developer (17/12, PE-01):** a revisão vale.
- A imagem que a escola ou a rede revisou e manteve fica no ar nos pedidos seguintes.
- O pedido vai à fila das duas, e a rede segue podendo retirar.
- Uma imagem nova (outro arquivo) volta à regra do primeiro pedido.

Cada PR foi mergeada com o OK dele, depois de ele assistir ao vídeo.

| PR | Issue | O quê |
|---|---|---|
| #987 | #984 | A revisão vale (PE-01) e o aviso no painel do gestor (PE-02) |
| #988 | #985 | O quadro da rede abre pela fila das fotos (PE-03) |

## O que foi construído

- **A revisão (migração `mural_retirada_revisada`).**
  - `clean.mural_imagens` ganha `revisada_em`, `revisada_por` (FK com `ON DELETE SET NULL`) e `revisada_pela` (`escola` ou `rede`).
  - O pedido ganha a decisão `manter`; o revert a converte de volta em `repor`.
  - Repor uma imagem com pedido marca a revisão:
    - se a imagem estava fora do ar, a decisão é `repor`;
    - se estava no ar, com pedido na fila, a decisão é `manter`.
  - Repor sem nada a revisar dá 409.
  - O pedido sobre uma imagem revisada não a tira do ar. Quem pediu lê "A escola já revisou esta imagem e a manteve" na página.
  - Um arquivo novo é outra linha, sem revisão.
- **O aviso (PE-02):**
  - o painel do gestor recebe `imagens_pendentes: { fora_do_ar, na_fila }`, contadas numa consulta só;
  - o cartão do Mural, no alto do painel, mostra o aviso, com atalhos até a foto e a galeria;
  - os cartões da foto e da galeria mostram o pedido na fila e "Manter a foto".
- **A fila da rede (PE-03):**
  - o painel `/api/rede/mural` traz em `fila` só as imagens fora do ar ou com pedido aberto, com a escola e o pedido mais antigo primeiro;
  - por escola, vem só a contagem (`imagens`, `na_fila`);
  - as demais imagens vêm de `GET /api/rede/mural/escolas/:cod_inep/imagens`, sob demanda, e a rota confere o vínculo (403 para a escola de outra rede);
  - os pedidos abertos de todas as imagens da lista vêm numa consulta só, com `row_number()` (até 50 por imagem).

## Decisões de design

- **A revisão fica na imagem, não no pedido.** A pergunta é "esta foto já foi olhada por alguém responsável?", e ela vale para os pedidos futuros. O pedido guarda só a decisão.
- **"Manter" reusa a rota de repor.** Para a escola e para a rede, é o mesmo gesto, "esta foto pode ficar". A decisão gravada no pedido distingue os dois casos.
- **A fila no servidor, não um filtro na tela.** Filtrar no navegador ainda carregaria as 1.300 imagens. O quadro passa a mandar só o que pede decisão.
- **O teste conta as consultas.** Os callbacks do DBI (`prepare`, `prepare_cached` e `do`) contam as consultas antes e depois de acrescentar imagens. Simulei o código antigo, com uma consulta por imagem, e o teste falhou, como devia.

## Medição (a regra da rodada LX)

- **No LXC:** 0 imagens e 0 pedidos, porque o Mural ainda não tem uso. Com as 1.712 escolas da maior rede municipal do Censo, a fila e a contagem levam cerca de 1 ms cada, pelos índices.
- **Em volume, no banco de fixtures do CI:** 100 escolas com 13 imagens cada e 130 pedidos, numa transação desfeita no fim. Mediana de 5 rodadas:

  | | consultas | tempo |
  |---|---|---|
  | antes (os pedidos de cada imagem) | 1.301 | 286 ms |
  | depois (fila + contagem) | 3 | 21 ms |
  | uma escola, sob demanda | 2 | 0,9 ms |

## O que apareceu no caminho

- O `t/02-models/canal_envio.t` falhou uma vez na suíte local, perto da meia-noite, no teste "até 00:05 (São Paulo)". Depende do relógio; isolado, passou duas vezes.
- O vídeo mostrou três defeitos de tela, já corrigidos:
  - a concordância "1 imagem… Elas seguem";
  - o espaço que faltava em "Mural.Revisada";
  - os botões "Repor a foto" e "Retirar pela secretaria" colados.

## Números

- **Backend:** 303 arquivos e 3.006 testes. Os novos são `mural_retirada_revisada.t` (4 blocos) e `rede/mural_fila.t` (3 blocos).
- **Vitest:** 230 arquivos.
- **Vídeos:**
  - `mural-identidade` ganha a cena 7, "A revisão vale" (141 s, 31 falas);
  - `mural-rede` ganha a cena 2, "A fila das fotos" (123 s, 23 falas).
  - Nenhum dos dois tem sobreposição de falas.
- **LXC:** a migração, o backend e o frontend.

## Pendências

- A #986 (os textos da imagem: PE-04 a PE-06) segue aberta, à espera do developer.
