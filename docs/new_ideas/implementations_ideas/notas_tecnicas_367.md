# Nota técnica 367: o nome de lugar no filtro do Mural e a trilha com oferta (#998, #999)

Ciclo de 2026-12-18, depois da nota 366. É a primeira entrega da rodada GM
([`avaliacoes/2026-12-18-gestao-e-mural-entregues.md`](../../personas/publicos/avaliacoes/2026-12-18-gestao-e-mural-entregues.md)).
Os achados GM-01, GM-02, GM-04, GM-05 e GM-07 entraram; o GM-03 e o GM-06
esperam a decisão do developer. Os dois PRs foram mergeados com o OK dele.

| PR | Issue | O quê |
|---|---|---|
| #1000 | #998 | O filtro de autoridades do Mural aceita o nome de lugar e barra mais cargos |
| #1001 | #999 | A trilha com oferta, o nacional para todos, a rede pequena com a UF |

## O que foi construído

### O filtro do Mural (#998)

- **`EduMaps::Model::Mural::Identidade->autoridade($texto, $nome_escola)`**
  tira do texto, antes do `$RE_AUTORIDADE`, o que é homenagem e não pessoa:
  - **a regra de lugar (`$HOMENAGEM`):** o cargo logo depois de uma palavra
    de lugar ou de escola (rua, avenida, praça, escola, colégio, creche…, ou
    uma sigla de escola em maiúsculas como EM, EMEF, CEI, UEF), com
    "Municipal", "de Ensino Fundamental" etc. no meio, e antes de um nome
    com maiúscula;
  - **o nome da própria escola**, lido do Censo mais recente
    (`_nome_escola`). Passa o nome inteiro e o par cargo + nome do
    homenageado, sem acento e sem diferença de maiúsculas.

  O texto sem acento (`_sem_acento`) tem o mesmo comprimento do original,
  então as posições achadas nele valem no texto com acento.
- **O `$RE_AUTORIDADE` ganhou** primeira-dama, ministro(a), presidente da
  República e emenda parlamentar.
- **`_alt_erro`** recebe o nome da escola no envio e na edição da imagem.

### A trilha e a rede (#999)

- **`gestao-censo`** traz `formacoes`, a contagem da trilha para a escola. O
  cartão só aponta a trilha com ofertas, e diz quantas.
- **`formacoes`** deixou de exigir a conta confirmada:
  - `FormacoesGestao->para_escola(..., rede => 0)` tira a rede da escola;
  - a resposta leva `rede_oculta { situacao, rede }`, e a página explica o
    porquê.
- **`GestaoCenso::_recorte`**: a rede suprimida (menos de 5 gestores) leva
  `escolas`. Nunca os gestores. A seção da rede mostra a tabela só com a UF.
- **O build:** o `maximumFileSizeToCacheInBytes` do precache foi a 3 MiB.

## Decisões de design

- **Por que o nome do Censo, e não só a regra de lugar.** Sobre os 2.927
  nomes reais com cargo (LXC, Censo 2025), a regra de lugar sozinha ainda
  recusava 1.041. O Censo escreve "E M E F PREFEITO…", "ESC VEREADOR…" e
  põe o cargo no fim ("MARIO COVAS JUNIOR GOVERNADOR EM"). Com o nome da
  escola, a recusa cai para **0**. "Visita do prefeito à <escola>" segue
  recusada nas 2.927.
- **Limite aceito.** Numa escola "EM Prefeito João Silva", "o prefeito João
  visitou" passa: é o par do homenageado. A declaração e a retirada cobrem
  o caso.
- **A rede suprimida mostra quantas escolas.** O número de escolas com
  gestor é público por escola no INEP e não expõe a pessoa. A proporção, sim.
- **O nacional sem a confirmação.** As ofertas da UF e as nacionais são
  públicas. Só a da rede é para as escolas dela. O Censo da gestão continua
  pedindo a conta confirmada: ele expõe dados da escola ao lado da rede.
- **O limite do PWA.** No `main`, o bundle principal estava a 400 bytes do
  limite de 2 MiB; acima dele, o `vite-plugin-pwa` falha o build. O limite
  subiu para manter o bundle no cache offline. **Pendência:** dividir o
  bundle.

## Testes

- **Backend, suíte inteira com `-j4`:** 3.108 testes na #1000; 3.077 na
  #1001, que partiu do `main` sem a #1000.
  - `mural_autoridade.t`: lugares, nomes do Censo, a pessoa ao lado do nome
    e os cargos novos.
  - `mural_galeria.t`: a escola de teste ganhou um cargo no nome.
  - `formacoes_gestao.t` e `gestao_censo.t`.
- **Vitest:** 1.979 testes; o build passa.
- **Demo** `formacao-gestao` regravada (71,7 s, sem sobreposição).
- **CI** verde nos dois PRs; deploy no LXC com o md5 conferido.
