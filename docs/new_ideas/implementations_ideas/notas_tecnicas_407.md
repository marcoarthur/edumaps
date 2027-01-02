# Nota técnica 407: a página inicial acha a escola pelo nome (#1183)

Ciclo de 2027-01-02, à tarde (modo autônomo, merge com o CI verde). Uma rodada de personas (HI) e um PR, mergeado com o CI verde. O LXC segue fora até ~2027-01-06.

## O que foi construído

| PR | Issue | Entrega |
|---|---|---|
| #1184 | #1183 | O campo "Nome da escola" na página inicial; "Criar a conta da escola"; a conta da rede e a rede sem conta; "Pesquisar e atuar" com o mapa da UF; o demo `pagina-inicial`; o nome do demo `formacao-gestao` corrigido; a ajuda "Por onde começar" |

### A escola pelo nome

- **Reuso.** É o mesmo `InputAutocomplete` sobre `/api/school/suggestions` do cadastro da diretora (#1177). As sugestões já trazem a UF e a rede, e a paralisada ou extinta aparece marcada. A escolha abre `/escola/panel?inep=`: o painel público também atende a escola fora de funcionamento (#1081), por isso, diferente do cadastro, aqui ela pode ser escolhida.
- **As entradas.** `extra` virou `extras` (uma lista), e cada entrada pode ter uma `nota`. A entrada da rede usa as duas; "Pesquisar e atuar" tem três links.

### O que ficou de fora de propósito

- **Um canal para pedir a conta da rede** (formulário ou e-mail). A página diz só quem abre a conta (D-HI-2). Criar o canal é decisão do developer.

### Os demos

- `pagina-inicial`: usa a escola real do banco de fixtures (a mesma do `escola-busca`), sem login.
- `formacao-gestao`: o nome da funcionalidade ("Painel do gestor: a trilha de formação em gestão") não batia com o título da ficha, e o demo não contava na cobertura. Corrigido.

A cobertura passa de 35 a 37 de 58 (64%).

## Armadilhas

- **O validador da ajuda** (`tools/help-wiki/export.py`, no CI `build`) aceita em `publico` só `administrador`, `comunidade`, `desenvolvedor`, `gestor` e `rede`, e em `modulo` só `administrador`, `comunidade`, `desenvolvedor` e `gestor`. A primeira versão da ajuda nova usava `pesquisador`, `controle` e `plataforma`, e o CI caiu. Vale rodar `python3 tools/help-wiki/export.py` antes do push de uma ajuda nova.
- **O nome da escola** vem do Censo em maiúsculas ("ANNA DOS R SIGNORINI"): o seletor do demo usa regex sem caixa.

## Testes

- vitest: 277 arquivos e 2234 testes passam; o build passa.
- Demo `pagina-inicial` (56 s narrado).
- CI verde depois da correção da ajuda; imagem do frontend reconstruída, bundle conferido pelo testid, as duas filas de pé.

## Pendências

- A auditoria de telas das páginas públicas (dados do LXC) quando ele voltar: a página inicial ganhou um campo.
- Um canal para pedir a conta da rede: decisão do developer.
