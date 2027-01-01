# Nota técnica 403: o cartaz do QR e as inscrições desligadas (#1175)

Ciclo de 2027-01-01, à tarde (modo autônomo, merge com o CI verde). Uma rodada de personas (LQ) e um PR, mergeado com o CI verde. O LXC segue fora até ~2027-01-06: tudo foi validado no Docker local e no demo (banco de fixtures).

## O que foi construído

| PR | Issue | Entrega |
|---|---|---|
| #1176 | #1175 | O cartaz do QR para imprimir; a validade e as vagas na linha da lista; o aviso das inscrições desligadas; o link do QR com o endereço do site; o demo `gestor-listas` |

### O cartaz (LQ-01)

- Rota própria: `/gestor/listas/cartaz?lista=ID` (`ListaCartazPage.svelte`). Imprime pelo `window.print()`, com `@page { size: A4 portrait }`; o menu e o rodapé do app já têm `print:hidden`. O QR é um SVG desenhado no navegador (lib `qrcode`, como na janela), sem arquivo no servidor (D-LQ-1).
- **Não abre o link público.** `GET /api/canais/inscricao/:token` conta um acesso no funil da lista. O cartaz lê o detalhe da lista (rota do gestor), e o nome da escola vem do perfil público (`/api/school/:inep/info`); sem ele, o cartaz sai sem a linha.
- Só dado público (D-LQ-2) e só com o QR ativo (D-LQ-3). O teste confere que o número de inscritos não aparece.

### A linha da lista (LQ-02)

"QR ativo até DD/MM · N de M inscrições" (`resumoQrAtivo`), com o que houver. Os plurais "(s)" e "(is)" da página saíram: é a primeira tela corrigida do padrão apontado na rodada DS.

### As inscrições desligadas (LQ-04)

Achado ao gravar o demo, não na avaliação. `canais.inscricao.enabled` vale 0 por padrão (`AppConfig::inscricao_config`). Desligado, o `GET` público dá 404, e a página pública diz "expirou ou foi revogado". Mas a escola gerava o QR normalmente e imprimiria o cartaz.

- A listagem e o detalhe da lista ganham `inscricao_habilitada`, por item, para não mudar o formato da resposta (o índice é um array).
- A página das listas e a janela do QR avisam, e o cartaz não sai.
- Sem `canais.inscricao.public_base_url`, o backend devolve só o caminho (`/inscricao/<token>`). Um QR com caminho relativo não abre na câmera. `linkAbsoluto()` (`utils/qrLink.js`) completa com o endereço do site, na janela e no cartaz.

A página pública segue dizendo "expirou ou foi revogado" quando a causa é a configuração: o `GET` público não distingue os casos (404 de propósito, para não revelar se o token existe). Com o aviso do lado da escola, o QR nem chega à família.

### O demo

`gestor-listas`: cria a lista, gera o QR com prazo e limite, abre o cartaz, uma mãe (fictícia) se inscreve pelo link e aparece na lista. O seed liga `canais.inscricao.enabled` e o `public_base_url` (o `vite preview` do demo) com `updated_by = 'e2e-demo'`, e a limpeza apaga as duas chaves. As listas da escola fictícia (`canal_listas`, com QR, inscrições e acessos em cascata; `canal_segmentos`; `canal_exclusoes`) também saem na limpeza. A cobertura passa a 32 de 58 (55%).

## Armadilhas

- `getByTestId("cartaz").not.toHaveTextContent("12")` casava com o token do link ("1234"). O teste agora procura "12 contatos" ou "12 inscri…".
- O título da ficha é "Listas com autoinscrição por QR". O `funcionalidade` do demo precisa dele exato; o gate `demo_funcionalidade.t` acusa.

## Testes

- `t/04-api/canais/gestao.t`: `inscricao_habilitada` na listagem e no detalhe, conforme o Painel.
- vitest: 277 arquivos e 2220 testes passam; o build passa.
- Demo `gestor-listas` (78 s narrado).
- CI verde; imagens locais reconstruídas, md5 conferido e as duas filas de pé.

## Pendências

- No LXC (~06/01): conferir `canais.inscricao.enabled` e `public_base_url` no Painel; sem eles, a tela agora avisa.
- O padrão "(s)" segue nas outras telas (o piso, o dinheiro, a rede).
- O menu do alto da página das listas (seis atalhos, um deles "Relatórios").
