# Nota técnica 401: a equipe e o acúmulo na folha, a busca, os roteiros e os demos (#1116–#1164)

Ciclo de 2026-12-30 (modo autônomo, rodadas de personas BP a DR), mergeado em
2026-12-31 com o OK do developer. São 23 PRs empilhados, de #1118 a #1165, com
o CI verde em cada um. A pilha manteve o `sqitch.plan` linear. Antes de cada
merge, a base do PR seguinte passou para `main`. O LXC está fora desde 25/12:
tudo foi validado no Docker local e nos demos (banco de fixtures).

## O que foi construído

### A folha do SIOPE lida por pessoa (BP, EQ, MF, PE, BE, DC, FM, RB)

| PR | Issue | Entrega | Método |
|---|---|---|---|
| #1118 | #1117 | O indício de acúmulo por rede: carga somada acima de 60 h e presença na folha de outro município. Nomes só na conta da rede; em público, contagens | `acumulo-v1` |
| #1119 | #1116 | A equipe da escola e da rede: função, vínculo, quem está em mais de uma escola, a busca pelo nome no escopo da conta (D-BP-1) | `equipe-v1` |
| #1123 | #1120 | O mês de referência comum (`analytics.folha_mes_ref`): o mais recente com a maior parte da folha em escola, fora janeiro | — |
| #1124 | #1121 | Os efetivos da rede (PNE 18.1: 90% do magistério, 50% dos não docentes) na comparação da UF; rede de vínculo incerto marcada | `efetivos-v1` |
| #1125 | #1122 | A equipe da escola em público, só em contagens | — |
| #1134 | #1133 | O magistério efetivo no mapa da UF, em classes fixas (30/50/70/90%) | `mapa-uf-v5` |
| #1138 | #1137 | A linha da equipe e o roteiro no painel público da escola | — |
| #1140 | #1139 | Os efetivos da rede na base de análise (`rede_folha_*`) | — |
| #1142 | #1141 | A equipe na folha no documento para o conselho | — |
| #1150 | #1149 | Os três métodos citáveis em `/fontes`, com o texto das telas lido do modelo (D-FM-1) e `docs/analises/folha-metodos.md` | — |
| #1152 | #1151 | O CSV da lista do acúmulo (nomes, sem CPF) e da equipe das escolas (contagens), só na conta da rede (D-RB-1) | — |

### A busca e o Assistente (BA, HC, BC, HD)

- **#1127 (#1126):** a busca pela pergunta em `/analises`.
- **#1144 (#1143):** a mesma busca acha o mapa dos efetivos e a folha da base.
- **#1130 (#1128/#1129):** continuar uma conversa salva; busca no histórico sem acento e pelo título.
- **#1148 (#1147):** busca no dia e além das 20 conversas ("Mostrar mais").

### Os roteiros guiados (TG, TM)

- **#1132 (#1131):** o painel da rede e a comparação das redes.
- **#1146 (#1145):** o mapa da UF e a base de análise.

### Os demos e o que eles acharam (DM, DN, DO, DP, DQ, DR)

- **#1136 (#1135):** o gate `t/06-tools/demo_funcionalidade.t`, que mede a cobertura.
- **Demos novos:**
  - escola: `escola-busca`, `escola-painel`;
  - rotina da escola: `gestor-calendario`, `gestor-reunioes`, `gestor-manutencao`, `gestor-plano`, `gestor-inventario`, `gestor-contatos`, `gestor-documentos`;
  - pesquisa: `pesquisa-resposta`.
- **Cobertura:** de 21 para **29 de 58 fichas (50%)**. A meta do canal é 95%.
- **Defeitos que a gravação dos demos achou e o ciclo corrigiu:**
  - **#1165 (#1164), grave:** na múltipla escolha, os resultados da diretora dividiam cada opção pelas marcas, e não por quem respondeu. O Mural e a ajuda já usavam quem respondeu, então a mesma pesquisa dava dois números. Também corrigidos a data crua em UTC e o rótulo cortado.
  - **#1157 (#1156):** o bem do inventário em mau estado entrava sempre como "essencial". Agora herda a categoria da lista do Censo (`manutencao-v3`).
  - **#1160 (#1159):** o grupo novo da lista colada só aparecia ao recarregar a agenda.

## Decisões de design

- **D-BP-1/2:** os nomes só aparecem dentro do escopo da conta; em público, só contagens; nunca contato nem CPF.
- **O mês de referência é um só por rede e ano** e serve a todas as telas da folha. O SIOPE repete a pessoa em linhas por fonte de recurso, então cada método conta a pessoa uma vez no seu nível.
- **A meta do PNE é referência:** a tela não diz se a rede cumpre a lei.
- **O texto dos cartões de método é o do modelo** (`$COMO`/`$AVISO`): o cartão e a tela não podem divergir.
- **Demos com dados fictícios e datas relativas ao dia da gravação**, para o vídeo ficar certo em qualquer dia. As reuniões do seed não têm participantes, então nenhum aviso sai.

## Armadilhas registradas

- Fazer `require` do role `Gestor::Inventario` fora da composição quebra o modelo `Gestor` ("is not a Role::Tiny"). A regra da v3 lê a coluna do Censo pela chave do item.
- Os demos rodam contra o banco de fixtures (porta 55432, `edumaps_ci`), não contra a base local.
- `gestor/diretrizes.t` falha localmente com e sem as mudanças (fila `analytics`); passa no CI.
- `situacao` NULL na folha não conta como "sem vínculo" nos efetivos. Só ocorre nos dados de teste (39 linhas, 4 municípios fictícios); a folha real não tem.

## Pendências

- Deploy no LXC na volta (~2027-01-06): backend, frontend e as changes da folha (`deploy_db_dev`).
- Rodar `refresh` das MVs da folha no LXC, que tem volume real. Medir as telas da equipe e do acúmulo lá antes de dar o ciclo por fechado no produto.
- O demo do assessor do gestor ficou num stash (sondagem incompleta).
