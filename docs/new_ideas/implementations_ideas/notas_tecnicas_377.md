# Nota técnica 377: a autoavaliação das escolas no documento do conselho (#1043)

Ciclo de 2026-12-21, depois da nota 376. Segundo achado da rodada OE (OE-02,
P5, "atrapalha"): o conselho pergunta se as escolas fizeram a autoavaliação
participativa (PNE, estratégia 7.4), e o documento da rede para o conselho
(#902) não dizia. PR #1046, mergeado com o OK do developer.

## O que foi construído

- **A rota `GET /api/rede/autoavaliacao/conselho`** (`EduMaps::Model::Autoavaliacao->conselho`):
  - reaproveita o retrato da rede (#1033) e devolve só os totais do ano: escolas da rede, com conta confirmada, concluídas, ainda registrando, problemas encaminhados e de quantas escolas;
  - é uma rota própria, e não um filtro no navegador, para que o nome da escola, o INEP, a cor e o texto dos problemas não saiam do servidor;
  - segue o padrão dos pedidos (#1031) e do Mural (#1004) no documento.
- **A seção "A autoavaliação das escolas"** no modo "para o conselho", depois dos pedidos:
  - os totais, com a nota do PNE 7.4 e quantas escolas da rede ainda não têm conta confirmada;
  - sem conta confirmada, uma frase no lugar da tabela;
  - carrega à parte: um erro não derruba o documento.

## Decisões

- **O ano é o atual**, como nos pedidos. O conselho que quer o ano anterior lê a página da autoavaliação da rede.
- **"De quantas com conta confirmada"**, e não "de quantas da rede": só a escola com conta confirmada pode registrar. A nota no pé diz quantas da rede ainda não têm conta, para o número não parecer melhor do que é.

## Testes e validação

- `t/04-api/gestor/autoavaliacao.t`: o subteste do conselho (401, 403, 400, os totais exatos, sem nome, INEP, problema ou cor).
- Vitest de `rede`, `autoavaliacao` e `pedidos`: 32 arquivos. Auditoria da conta: 32/32. CI verde.
- Deploy local e no LXC. No LXC nenhuma escola tem conta confirmada: o documento mostra a frase no lugar da tabela.

## Pendências

- A rodada OE segue com a #1044 (as vias medidas por padrão, o dia da autoavaliação no calendário, o texto da tela da rede).
