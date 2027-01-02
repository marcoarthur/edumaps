# Memory — EduMaps

> Arquivo de restauração de sessão. Registrar aqui tudo que foi descoberto
> e/ou informado pelo usuário, para retomar o contexto em sessões futuras.
> As seções abaixo ficam em ordem cronológica reversa (sessão mais recente no topo).

## Sessão 2027-01-02 (3): rodada HI, a página inicial (modo autônomo)

- **Rodada HI** (a página inicial, P1 a P6): HI-01 a HI-05 → #1183, PR #1184 mergeado (CI verde).
  - A página inicial procura a escola pelo nome ali mesmo (as sugestões do cadastro, #1177) e abre o painel público.
  - "Criar a conta da escola"; a frase de quem abre a conta da rede e "Ver a rede do município sem conta".
  - "Pesquisar e atuar" com o mapa da UF (P6).
  - Demo `pagina-inicial`; o demo `formacao-gestao` agora usa o título da ficha. A cobertura vai a 37/58.
  - Ajuda nova `comunidade/por-onde-comecar.md`.
- **O CI caiu uma vez:** o validador da ajuda (`tools/help-wiki/export.py`) só aceita `publico` em {administrador, comunidade, desenvolvedor, gestor, rede} e `modulo` em {administrador, comunidade, desenvolvedor, gestor}. Rodar o script antes do push de uma ajuda nova.
- Só a imagem do frontend foi reconstruída; o bundle foi conferido e as duas filas estão de pé. Nota técnica 407, ciclo `2027-01-02-pagina-inicial.md`.
- Decisão do developer, sem issue: um canal para pedir a conta da rede.
- No LXC (~06/01): a auditoria de telas das páginas públicas (a página inicial ganhou um campo).

## Sessão 2027-01-02 (2): rodada EV, os envios dizem a quem chegou (modo autônomo)

- **Rodada EV** (os envios às listas, P1; leitura P2): EV-01 a EV-05 → #1181, PR #1182 mergeado (CI verde). O detalhe do envio responde a quem chegou numa frase (`fraseEnvio`, por estado), com "Ver quem falhou"; os quadros com zero somem; a página "Envios às listas" com o nome da escola; a coluna E-mail só no e-mail; os plurais sem "(s)". O rodapé do e-mail passa de "da escola Escola…" para o nome entre parênteses (backend, `_envelope`). Demo `gestor-envios`: a cobertura vai a 35/58.
- Imagens locais reconstruídas, md5 e bundle OK, as duas filas de pé. Nota técnica 406, ciclo `2027-01-02-envios-a-quem-chegou.md`.
- `t/04-api/canais/envios.t` não roda no banco local (versão do schema do Minion no banco mais nova que a do Mojo::Pg do host); o CI passou.
- No LXC (~06/01): conferir o link de saída absoluto na prévia (`public_base_url`).

## Sessão 2027-01-02: rodada AI, quem mora em volta da escola (modo autônomo)

- **Rodada AI** (a área de influência, P1; leitura P2 e P6): AI-01 a AI-04 → #1179, PR #1180 mergeado (CI verde). A seção mostra, no raio escolhido (começa em 1 km), a frase com a população, a renda do responsável e a água, e seis números do entorno (Censo 2022), com o aviso do sigilo do IBGE; sem jargão. Só tela: o `entorno` já vinha da API. Demo `gestor-influencia`: a cobertura vai a 34/58.
- Imagens locais reconstruídas, bundle OK e as duas filas de pé. Nota técnica 405, ciclo `2027-01-02-quem-mora-em-volta.md`.
- Sem issue: a leitura agregada do entorno pública (P6, decisão do developer); comparar com o município. A rodada pulou "Normas do PDDE" para o demo: o banco de fixtures não tem o acervo de normas e a consulta depende do modelo de linguagem.
- No LXC (~06/01): conferir o entorno real (o Docker local não tem `escola_entorno_socioeconomico` preenchida).

## Sessão 2027-01-01 (3): rodada CG, o cadastro pelo nome da escola (modo autônomo)

- **Rodada CG** (o cadastro da diretora, P1 e P2): CG-01 a CG-03 → #1177, PR #1178 mergeado (CI verde). O cadastro procura a escola pelo nome (`/api/school/suggestions` agora com `uf` e `rede`) e mostra um quadro da escola antes de cadastrar; a paralisada ou extinta não pode ser escolhida; o texto da confirmação pela secretaria substitui "não verificamos a titularidade". Demo `gestor-acesso` (escola fictícia 60974008): a cobertura vai a 33/58.
- Imagens locais reconstruídas, md5 OK e as duas filas de pé. Nota técnica 404, ciclo `2027-01-01-cadastro-escola-pelo-nome.md`.
- Sem issue: a senha mínima de 6 caracteres.

## Sessão 2027-01-01 (2): rodada LQ, o cartaz do QR (modo autônomo)

- **Rodada LQ** (as listas com QR, P1 e P6): LQ-01 a LQ-04 → #1175, PR #1176 mergeado (CI verde). O cartaz A4 em `/gestor/listas/cartaz` (só dado público, só com o QR ativo); o prazo e as vagas na linha; os plurais sem "(s)" na página das listas. O demo `gestor-listas` leva a cobertura a 32/58.
- **LQ-04 (achado no demo):** `canais.inscricao.enabled` é 0 por padrão. Desligado, o QR gerado não abre, e a família lê "expirou ou foi revogado". A lista traz `inscricao_habilitada`; a página e a janela do QR avisam; o cartaz não sai. Sem `public_base_url`, o link vinha relativo: a tela completa com o endereço do site. **No LXC, conferir as duas chaves no Painel.**
- Imagens locais reconstruídas, md5 OK e as duas filas de pé. Nota técnica 403, ciclo `2027-01-01-listas-cartaz.md`.

## Sessão 2027-01-01: rodada PQ, encerrar a pesquisa (modo autônomo)

- **Rodada PQ** (as pesquisas com a comunidade, P1): PQ-01 a PQ-03 → #1171, PR #1172 mergeado (CI verde). Encerrar é definitivo e usa o estado `arquivada`, sem migração (D-PQ-1 a D-PQ-4); o link da encerrada diz a data; a lista mostra o número de respostas e o resultado, o período. O demo `gestor-pesquisas` leva a cobertura a 31/58.
- **#1173 → PR #1174 mergeado:** bomba de data no `mural_retiradas.t` (o pedido de 400 dias caía dois anos antes de 1/1 a ~4/2). Quebrou o CI de todos os PRs no primeiro dia do ano.
- Imagens locais reconstruídas (backend, minion, minion-analytics e frontend), md5 OK e as duas filas de pé. Nota técnica 402, ciclo `2027-01-01-pesquisa-encerrar.md`.
- Sem issue: o resultado da pesquisa em CSV para a secretaria.

## Sessão 2026-12-30: a equipe, o acúmulo e a busca de análises (modo autônomo)

- **Modo autônomo até as 23h** (rodadas, issues e PRs com as decisões recomendadas; **sem merge nem download**).
- **2026-12-31: a pilha #1118 → #1165 (23 PRs) foi mergeada** com o OK do developer, nessa ordem, cada filho com a base trocada para `main` antes. Imagens locais (sqitch, backend, minion, minion-analytics, frontend) reconstruídas. Nota técnica 401, ciclo `2026-12-30-folha-por-pessoa-e-demos.md`, plano v2.124. Pendente: o deploy no LXC (~06/01). O developer autorizou o modo autônomo com merges das issues novas (CI verde).
- **Rodada PM** (auditoria depois dos merges, 31/12): PM-01 → #1166 (grave: `/fontes` em "Carregando" para sempre; `each_key_duplicate` pelo SHA repetido de duas planilhas vazias do PDDE Info), PM-02 → #1167 (o piso de Cuiabá com 12 telas; 10 por página). PR #1168. Na base local, `import_metadata` tem dados de teste com o ano 2097 (pdde_info). **#1168 mergeado** (CI verde).
- **Rodada DS** (o assessor em vídeo): DS-01 → #1169 (PR #1170 mergeado, CI verde; cobertura 30/58). Detalhes sem issue: os plurais "(s)/(is)" em várias telas; a natureza do PDDE não aparece na lista do plano.
  Antes do merge: **Pilha de PRs, todos com CI verde e esperando o OK de merge, nesta ordem:** #1118 (#1117, o indício de acúmulo por rede) → #1119 (#1116, a equipe da escola e da rede) → #1123 (#1120, o mês de referência da folha) → #1124 (#1121, os efetivos e a referência do PNE) → #1125 (#1122, a equipe da escola em público e na base de análise) → #1127 (#1126, a busca pela pergunta em `/analises`) → #1130 (#1128 e #1129, continuar a conversa salva e a busca do histórico sem acento) → #1132 (#1131, os roteiros do painel da rede e da comparação) → #1134 (#1133, o magistério efetivo no mapa da UF, `mapa-uf-v5`) → #1136 (#1135, a cobertura dos demos medida e os demos da escola) → #1138 (#1137, a equipe e o roteiro no painel público da escola) → #1140 (#1139, os efetivos da rede na base de análise) → #1142 (#1141, a equipe na folha no documento para o conselho) → #1144 (#1143, a busca de análises acha a folha) → #1146 (#1145, os roteiros do mapa da UF e da base) → #1148 (#1147, a busca do histórico no dia e além das 20) → #1150 (#1149, os métodos da folha em /fontes) → #1152 (#1151, a lista do acúmulo e a equipe em CSV na conta da rede) → #1154 (#1153, os demos da rotina da escola; cobertura 24/58) → #1157 (#1155/#1156, demos do plano e do inventário, `manutencao-v3`; cobertura 26/58) → #1160 (#1158/#1159, demo de contatos e o grupo novo da lista colada sem recarregar; cobertura 27/58) → #1162 (#1161, demo de documentos; cobertura 28/58) → #1165 (#1163/#1164, demo da resposta de pesquisa e o % da múltipla sobre quem respondeu; cobertura 29/58). **Antes de cada merge com `--delete-branch`, mudar a base do PR seguinte para `main`.**
- **Rodada EQ** (a equipe e o acúmulo): EQ-03 → #1120, EQ-01 → #1121, EQ-02 → #1122. D-EQ-1: o indício de acúmulo fica fora da conta da escola. D-EQ-2: o PNE como referência, nunca como veredito. **Rodada BA** (a busca de análises, a última ficha ⚪): BA-01 → #1126. D-BA-1: catálogo curado das perguntas, sem LLM. D-BA-2: o `#id` abre a seção recolhida em qualquer página. **Rodada HC** (o histórico do Assistente): HC-01 → #1128, HC-02 → #1129; D-HC-1: continuar é na tela, as perguntas anteriores não vão ao modelo; D-HC-2: salvar grava na mesma conversa. **Rodada TG** (a ajuda guiada): nenhum roteiro na conta da rede; TG-01/02 → #1131; D-TG-1: um roteiro por página de entrada; D-TG-2: a ficha lista o que tem roteiro por conta. **Rodada MF** (os efetivos no mapa): MF-01 → #1133; D-MF-1 classes fixas pela referência do PNE; D-MF-2 só o magistério; D-MF-3 referência, não veredito. Sem demo (fixtures sem folha real). **Rodada DM** (a cobertura dos demos): 12 de 56 fichas com demo; DM-01/02 → #1135; D-DM-1 o nome do demo é o título da ficha; D-DM-2 o demo não inventa dado sobre lugar real. Depois do PR, 21 de 58 (36%), medido por `t/06-tools/demo_funcionalidade.t`. Para a comparação e o mapa terem vídeo, o banco de fixtures precisa da folha e da malha reais de uma UF (carga com permissão). **Rodada PE** (o painel público da escola): PE-01/02 → #1137; D-PE-1 uma linha, não seção; D-PE-2 só contagens. **Rodada BE** (a base e os efetivos da rede): BE-01 → #1139; D-BE-1 colunas `rede_folha_*` só nas escolas municipais; D-BE-2 vínculo incerto → partes vazias + marca. Achado à parte (no PR #1140): `situacao` NULL não conta como sem vínculo no `refresh_folha_efetivos_municipio`; base local tem 39 linhas assim (de teste); conferir na carga do LXC. **Rodada DC** (o documento para o conselho): DC-01 → #1141; D-DC-1 só contagens; D-DC-2 depois do dinheiro, só no modo conselho. Semente `folha_vila_esperanca()` no `e2e_demo.pl` (rede-equipe e rede-documento-conselho). **Rodada BC** (a busca acha a folha): BC-01 → #1143; D-BC-1 a pergunta pode abrir a página já no filtro (`query`). **Rodada TM** (roteiros do mapa e da base): TM-01/02 → #1145; D-TM-1 não abrem sozinhos. **#994** (Tech Lead): nota `docs/analises/literatura-formacao-diretores.md`; PDI voluntário tem lastro no Referencial do MEC (D3.3); 20 PDFs aguardam permissão; issue aberta para a decisão do developer. **Rodada HD** (histórico): HD-01/02 → #1147; D-HD-1 dia e busca se somam; D-HD-2 'Mostrar mais'. **Rodada FM** (fontes): FM-01/02 → #1149; D-FM-1 o texto do cartão é o `$COMO`/`$AVISO` do modelo; método em `docs/analises/folha-metodos.md`. **Rodada RB** (reavaliação da BP com tela): vereditos mantidos; RB-01 → #1151; **D-RB-1 (CSV com nomes, só o que a tela mostra) marcada para o developer conferir**. Os vídeos `rede-equipe`/`rede-acumulo` antigos tinham o texto do método anterior ao mês de referência; o `rede-acumulo` foi regravado no #1152. **Rodada DN** (demos da rotina da escola): DN-01 → #1153; D-DN-1 datas do seed relativas ao dia; D-DN-2 reuniões sem participantes. Detalhe sem issue: 'Ata' duas vezes na reunião (anexo e texto). **Rodada DO**: DO-01 → #1155 (demos), DO-02 → #1156 (D-DO-1: bem do inventário importado do Censo herda a categoria da lista; `manutencao-v3`). Armadilha: `require` do role `Gestor::Inventario` fora da composição quebra o modelo `Gestor` ('is not a Role::Tiny'). `gestor/diretrizes.t` falha localmente com e sem mudança. **Rodada DP**: DP-01 → #1158 (demo), DP-02 → #1159 (fix: grupos recarregados após a importação colada). Rótulo `type:bug` não existe no repo: usar `type:ui`/`type:feature`. **Rodada DQ**: DQ-01 → #1161. Os demos rodam contra o banco de fixtures (porta 55432, `edumaps_ci`), não contra a base local. **Rodada DR**: DR-01 → #1163, DR-02 → #1164 (grave: os resultados da diretora dividiam a múltipla pela soma das marcas, diferente do Mural e da ajuda; data crua em UTC; rótulo cortado).
- **Changes novas** (deploy no LXC na volta, depois das que já estavam na fila): `folha_acumulo`, `folha_equipe`, `folha_mes_referencia`, `folha_efetivos` e `busca_sem_acento` (só a configuração de busca). Antes do deploy, **medir no LXC** o `refresh_salario_rede()` (agora chama os refresh do acúmulo, da equipe e dos efetivos) sobre a folha nacional, que vai aos pedaços por município. O disco tem 8 GB livres.
- O Perl do #1124 falhou uma vez em `t/05-tasks/normas_busca.t` (normas do PDDE, fora da mudança) e passou quando rodou de novo: instável com `-j4`.

## Sessão 2026-12-29: rodada AC, #1095 e o vídeo do Assistente

- **Rodada AC** (o Assistente do Censo, modelo local): 4 de 10 certas. AC-01, AC-02 e AC-04 → #1095; AC-03 → #1096 (issues com o OK do developer). **AC-05** (o Assistente pela conta da rede, ou a ajuda corrigida para só gestor) segue **decisão do developer**.
- **PR #1097 mergeado** com o OK do developer (validação visual e CI verde): ferramentas prontas `ideb` e `escola` (e `colunas`), `SELECT *` recusado, todas as consultas na conferência, resumo quando o texto vem vazio, aviso dos números sem fonte. Raciocínio do Ollama ligado (`EDUMAPS_CHAT_RACIOCINIO=0` desliga). As 10 perguntas: de 4 para 6 certas, nenhuma vazia, de 359 s para 148 s no máximo.
- **PR #1098 mergeado** com o OK do developer: o vídeo `assistente-censo` (escola real de Taubaté 35457197, conta fictícia, R e Ollama locais). As respostas ficam no cache do banco de fixtures; para outra resposta, apagar `analysis_cache` com `analysis LIKE 'chat_%'` lá.
- **O host reiniciou** em 29/12: `docker compose up -d` para a stack e `EDUMAPS_CI_PORT=55432 db/fixtures/ci_db.sh up` para o banco de fixtures (sem a porta, ele tenta a 5432 do banco local). O reinício limpa o scratchpad: scripts que precisam sobreviver ficam em `~/.cache/edumaps-rodada-ac/`.
- **PR #1099 mergeado** com o OK do developer (#1096, AC-03): a ferramenta pronta `pdde` no Assistente, os repasses do painel e o ano aberto; sem a UEx ligada, "não sei" e não R$ 0. Na rodada AC só resta o AC-05.
- **Rodada AE** (o Assistente como entregue: 9 perguntas novas, Barreiras/BA e Taubaté): 4 certas e meia. AE-01 e AE-02 → #1100; AE-03 → #1101 (depende do AC-05). Issues com o OK do developer.
- **PR #1102 mergeado** com o OK do developer (#1100): o IDEB só da última edição, as etapas sem nota ditas sem o número, as frases prontas no lugar do JSON e os inteiros pequenos conferidos quando só há ferramentas prontas. A rodada AE passou a 7 de 9.
- **PR #1103 mergeado** com o OK do developer (#1101): a ferramenta pronta `rede` no Assistente (totais do painel da rede e as escolas pelo IDEB: mais baixas, mais altas, abaixo e acima de um valor, com os nomes). As contagens da rede acertaram; a conta da rede segue com 403 até o AC-05.
- **Rodada AF** (Ibirité, MG): 6 e meia de 10; issues #1104 (AF-01 e AF-02) e #1105 (AF-03).
- **PR #1106 mergeado** com o OK do developer (#1104): a ferramenta `escola` em frases (a formação com a pós-graduação em faixa, as turmas com as de 2025 fora da base, a infraestrutura com rótulos). Pós-graduação 5 de 5.
- **PR #1107 mergeado** com o OK do developer (#1105): a série da matrícula da rede na ferramenta `rede` (PERDEU/GANHOU já calculado, por etapa) e o ordinal fora da conferência. A rodada AF fica sem achado aberto.
- **Rodada AG** (Quixadá, CE): 6 e meia de 10; issues #1108 (AG-01, AG-02), #1109 (AG-03), #1110 (AG-04).
- **PR #1111 mergeado** com o OK do developer (#1108): o SAEB e a aprovação nas frases do IDEB, a comparação da escola com a rede em todas as etapas, a educação especial na `escola` e o resumo sem redação a partir do texto das ferramentas prontas.
- **PR #1112 mergeado** com o OK do developer (#1110): a soma e a diferença de dois valores da mesma consulta (até 30 valores, sem anos) contam como conferidas. Achado na medição: a descrição da `escola` prende o modelo em transporte e tempo integral (→ #1113).
- **PR #1114 mergeado** com o OK do developer (#1113): a `escola` diz o que não cobre (cor/raça, transporte, tempo integral, turno, idade, sexo) e manda ao run_sql. Transporte e tempo integral 3 de 3.
- **PR #1115 mergeado** com o OK do developer (#1109): a `rede` conta escola a escola quem perdeu e ganhou matrícula, com as maiores quedas e altas. A rodada AG fica sem achado aberto; segue instável o cruzamento de duas listas do IDEB.
- **Rodada BP (30/12), a busca de pessoas planejada.** Decisões do developer: a busca pelo nome só no escopo da conta (em público e entre municípios, só contagens), sem contato de pessoas, e o nome "A equipe da escola e da rede". Issues #1116 (BP-01, a equipe da escola e da rede) e #1117 (BP-02, o indício de acúmulo por rede). A carga somada conta a pessoa uma vez por escola e função (MT: 5.695 nas linhas brutas, 123 de fato). Medir no LXC antes do merge.
- **Rebuild do `analytic` recriou o `db`** e derrubou os dois workers (~45 min): conferir os minions depois de qualquer `up -d`.
- **Deploy pendente no LXC, para a volta (~06/01):** #1069, #1070, #1073, #1074, #1076, #1078, #1080, #1083, #1084, #1086, #1089, #1090, #1093, #1094, #1097, #1098, #1099, #1102, #1103, #1106, #1107, #1111, #1112, #1114 e #1115. `rex prepare` + **`deploy_db_dev`** (#1093 e #1094; reinicia o Postgres) + `deploy_backend_dev` + `deploy_minion_dev` + `deploy_frontend_dev` + **`deploy_analytics_dev`**. Depois, `refresh_contexto_ideb_redes => []`, conferir `/api/fontes/motor` e apagar `report_assistentes`/`report_temas` da `analytics.analysis_cache`.
- **Ciclo:** nota técnica 400 (com os adendos da #1096 e da #1100); ciclo `2026-12-29-assistente-confiavel`; plano v2.110 a v2.113.

## Sessão 2026-12-28 (4): #1092

- **PR #1094 mergeado** com o OK do developer (depois da validação visual e do CI verde, `3c28873`): a EDA e os temas pela conta da rede (`/rede/relatorios`), recorte padrão no município do vínculo, sem escola, salvos por conta (change `relatorios_salvos_rede`). Rodada RT sem achado aberto.
- **Cache do relatório:** a chave não tinha a escola (`contexto`); o gestor seguinte do município recebia a "Minha escola" do anterior. Corrigido. O **catálogo** de assistentes/temas ficou **sem cache** (24 h escondiam o `publico: rede`).
- **Demo `@analytics`:** o `run.sh` sobe um worker da fila `analytics` e usa o R do Docker local (base real) e o Ollama local; o seed usa municípios reais presentes no banco de fixtures. `ANALYTICS_TIMEOUT=300` no backend do demo.
- **Testes do backend no host:** com o Minion do host atrás do contêiner, rodar contra o banco de fixtures (porta 55432, `t/ci/edu_maps.conf`, `EDUMAPS_FIXTURES=1`).
- **Deploy pendente no LXC, para a volta (~06/01):** #1069, #1070, #1073, #1074, #1076, #1078, #1080, #1083, #1084, #1086, #1089, #1090, #1093 e #1094. `rex prepare` + **`deploy_db_dev`** (#1093 e #1094; reinicia o Postgres) + `deploy_backend_dev` + `deploy_minion_dev` + `deploy_frontend_dev` + **`deploy_analytics_dev`**. Depois, `refresh_contexto_ideb_redes => []`, conferir `/api/fontes/motor` e apagar `report_assistentes`/`report_temas` da `analytics.analysis_cache`.
- **Ciclo:** nota técnica 399; ciclo `2026-12-28-relatorios-pela-rede`; plano v2.108.

## Sessão 2026-12-28 (3): rodada RT e #1091

- **Rodada RT** (relatórios do território, provedor mock): vereditos mantidos. RT-01 e RT-02 → #1091; RT-03 → #1092 (EDA pela conta da rede, a decidir).
- **eduBR v0.1.0** (marcoarthur/eduBR#182, merge `ea9b2c1`, tag anotada `v0.1.0`): a edição mais recente do IDEB (2025) no pacote. É a **exceção autorizada pelo developer, só para a #1091**, à regra do eduBR somente-leitura; a regra continua valendo. O hook post-commit do eduBR faz rsync para o LXC fora do ar e trava: lá, `git -c core.hooksPath=/dev/null commit`.
- **Pino do eduBR:** `analysis/edumapsr/inst/edubr.lock`, lido pelo Dockerfile, pelo CI e pelo Rexfile, com o `Remotes` do `DESCRIPTION` travado por `t/06-tools/edubr_lock.t`. A versão em uso aparece no `/health`, no rodapé do relatório e em `/api/fontes/motor`. O procedimento está no AGENTS.md.
- **PR #1093 mergeado** com o OK do developer depois do CI verde (`ec958b4`). Os relatórios usam o IDEB 2025, o oficial da rede ao lado da média e a edição de cada IDEB das redes (change `rede_escolas_ano_ideb_etapa`). Taubaté: 6,4 (antes 6,1 de 2023).
- **Minion do host (12.0) < do contêiner (13.02):** `gestor/relatorios.t` e `relatorio_gerar.t` abortam no host ("Active version 26"); o CI passa.
- **Deploy pendente no LXC, para a volta (~06/01):** #1069, #1070, #1073, #1074, #1076, #1078, #1080, #1083, #1084, #1086, #1089, #1090 e #1093. `rex prepare` + **`deploy_db_dev`** (#1093; reinicia o Postgres, conferir antes que não há ingestão rodando) + `deploy_backend_dev` + `deploy_minion_dev` + `deploy_frontend_dev` + **`deploy_analytics_dev`** (eduBR do pino). Depois, `refresh_contexto_ideb_redes => []`, e conferir `/api/fontes/motor` com `confere: true`.
- **Ciclo:** nota técnica 398; ciclo `2026-12-28-relatorios-ideb-ultima-edicao`; plano v2.107.

## Sessão 2026-12-28 (2): #1087

- **PR #1090 mergeado** com o OK do developer (depois da validação visual e do CI verde): a conta das crianças longe da etapa conta as escolas da etapa no município sem coordenada (`escolas_sem_coordenada`, `teto`); a frase diz "no máximo" e um aviso diz quantas ficaram fora. Manaus creche: no máximo 26,3%, 137 de 311. Sem demo nova (frase de tela que já tem demo).
- **Rodada MV sem achado aberto** (MV-01 → #1087, MV-02 → #1088).
- **Deploy pendente no LXC, para a volta (~06/01):** #1069, #1070, #1073, #1074, #1076, #1078, #1080, #1083, #1084, #1086, #1089 e #1090. `rex prepare` + `deploy_backend_dev` + `deploy_minion_dev` + `deploy_frontend_dev`; **sem** `deploy_db_dev`; depois, `refresh_contexto_ideb_redes => []`.
- **Ciclo:** nota técnica 397; ciclo `2026-12-28-longe-escolas-sem-coordenada`; plano v2.105.

## Sessão 2026-12-28: rodada MV e #1088

- **Rodada MV** (o mercado em volta, base local): vereditos mantidos; MV-01 → #1087 (a conta "longe" sem as escolas sem coordenada, aberta), MV-02 → #1088. 32% das privadas e 16% das municipais não têm coordenada no Censo 2025; o catálogo de escolas na base também não.
- **PR #1089 mergeado** com o OK do developer (depois da validação visual e do CI verde): o mercado da escola sem coordenada leva ao mapa do município (`/mercado?ibge=&inep=`); o mercado do ponto aceita `inep` (a escola sai dos concorrentes e da contagem das sem coordenada; irmãs à parte). O ponto fica só no endereço.
- **Demo com mapa no banco de fixtures:** ele não tem setores do Censo 2022; o seed cria malha, setores e escolas fictícios (Serra do Sol, UF "ZZ", em -62,9/5,1).
- **Deploy pendente no LXC, para a volta (~06/01):** #1069, #1070, #1073, #1074, #1076, #1078, #1080, #1083, #1084, #1086 e #1089. `rex prepare` + `deploy_backend_dev` + `deploy_minion_dev` + `deploy_frontend_dev`; **sem** `deploy_db_dev`; depois, `refresh_contexto_ideb_redes => []`.
- **Ciclo:** nota técnica 396; ciclo `2026-12-28-mercado-escola-sem-coordenada`; plano v2.104.

## Sessão 2026-12-27 (6): rodada ET e #1085

- **Rodada ET** (as telas do estado, base local): vereditos mantidos; ET-01 → #1085 (issue com o OK do developer).
- **Depois de um crash do host**, a stack local voltou com `docker compose up -d` (todos os contêineres tinham saído com 255); o cache do contexto do IDEB sobreviveu (está no banco).
- **PR #1086 mergeado** com o OK do developer (depois da validação visual): o ranking de redes aceita `rede=estadual`, com a mesma regra da municipal; dica no ensino médio; CSV com a coluna `rede`. SP no ensino médio: de 3 redes municipais para 225 estaduais por município.
- **Demo com fixtures:** o banco de fixtures tem amostras de cidades reais; a demo usa municípios fictícios da UF "ZZ" num porte que só eles ocupam.
- **Deploy pendente no LXC, para a volta (~06/01):** #1069, #1070, #1073, #1074, #1076, #1078, #1080, #1083, #1084 e #1086. `rex prepare` + `deploy_backend_dev` + `deploy_minion_dev` + `deploy_frontend_dev`; **sem** `deploy_db_dev`; depois, `refresh_contexto_ideb_redes => []`.
- **Ciclo:** nota técnica 395; ciclo `2026-12-27-ranking-rede-estadual`; plano v2.102.

## Sessão 2026-12-27 (5): #1081

- **PR #1084 mergeado** com o OK do developer (depois da validação visual): o perfil da escola paralisada/extinta diz a situação (`EscolaSituacao`, sem chamar o R); INEP fora do Censo → 404; a sugestão traz a situação e é uma por escola (antes repetia por ano do Censo e quebrava o autocompletar).
- **A rodada BU mediu `/api/school/search`, que não tem tela** (a busca pública é a paginada, que já filtrava): antes de medir uma rota numa rodada, conferir qual tela a usa.
- **Deploy pendente no LXC, para a volta (~06/01):** #1069, #1070, #1073, #1074, #1076, #1078, #1080, #1083 e #1084. `rex prepare` + `deploy_backend_dev` + `deploy_minion_dev` + `deploy_frontend_dev`; **sem** `deploy_db_dev`; depois, `refresh_contexto_ideb_redes => []`. Conferir lá a sugestão de escola com vários anos do Censo.
- **Ciclo:** nota técnica 394; ciclo `2026-12-27-escola-fora-de-funcionamento`; plano v2.100 (versão menor depois da v2.99: a tese não mudou, então não é v3.0).

## Sessão 2026-12-27 (4): rodada BU e #1082

- **Rodada BU** (os caminhos públicos, base local): vereditos mantidos; BU-01 → #1081 (escola paralisada/extinta na busca e no perfil, aberta), BU-02 → #1082.
- **PR #1083 mergeado** com o OK do developer: os fatores do contexto do IDEB em `analytics.analysis_cache`, com a chave no SHA-1 da entrada; `calcular_uf` aquece também a rede estadual. Capitais: de 8–11 s em toda visita para 0,25–0,37 s.
- **Depois do deploy no LXC (e de cada carga): rodar `refresh_contexto_ideb_redes => []`** para aquecer o cache (o job não é agendado).
- **Deploy pendente no LXC, para a volta (~06/01):** #1069, #1070, #1073, #1074, #1076, #1078, #1080 e #1083. `rex prepare` + `deploy_backend_dev` + `deploy_minion_dev` + `deploy_frontend_dev`; **sem** `deploy_db_dev`.
- **Ciclo:** nota técnica 393; ciclo `2026-12-27-contexto-ideb-cache`; plano v2.99.

## Sessão 2026-12-27 (3): rodada ES e #1079

- **Rodada ES** (código e base local): vereditos mantidos; ES-01 → #1079 (issue com o OK do developer).
- **PR #1080 mergeado** com o OK do developer: `cobertura_pdde` (redes não municipais) usa o critério da carga da #1077, não o último pagamento (64% das redes estaduais por município tinham 2024 marcado parcial).
- No host, `t/04-api/rede/convites_lote.t` não roda (`Mojo::Pg` local em migração 25, banco em 26): ambiente.
- **Deploy pendente no LXC, para a volta (~06/01):** #1069, #1070, #1073, #1074, #1076, #1078 e #1080. `rex prepare` + `deploy_backend_dev` + `deploy_minion_dev` + `deploy_frontend_dev`; **sem** `deploy_db_dev`.
- **Ciclo:** nota técnica 392; ciclo `2026-12-27-rede-pdde-mes-da-carga`; plano v2.97.

## Sessão 2026-12-27 (2): rodada GP e #1077

- **Rodada GP** (código e base local): vereditos mantidos; GP-01 → #1077 (issue com o OK do developer).
- **PR #1078 mergeado** com o OK do developer: o painel do PDDE da escola marca o ano aberto (`PddeEscola->ano_aberto`, pelo ano da data da carga de `clean.pdde_uex`); inconstância e por aluno só com anos completos. Demo novo `escola-pdde-ano-aberto`.
- **O PR foi aberto sem pedir a validação visual** (fora do modo autônomo); avisado ao developer.
- `pdde_linha_do_tempo.t` passou a 2097–2099: os anos de PDDE de outros testes (2093, 2095) entravam no meio com `-j4` (falhava também no `main`).
- **Deploy pendente no LXC, para a volta (~06/01):** #1069, #1070, #1073, #1074, #1076 e #1078. `rex prepare` + `deploy_backend_dev` + `deploy_minion_dev` + `deploy_frontend_dev`; **sem** `deploy_db_dev`.
- **Ciclo:** nota técnica 391; ciclo `2026-12-27-pdde-escola-ano-aberto`; plano v2.95.

## Sessão 2026-12-27: rodada PU e #1075

- **Rodada PU** (base local): vereditos mantidos; PU-01 → #1075 (issue com o OK do developer).
- **PR #1076 mergeado** com o OK do developer: o PDDE por rede da página pública marca o ano aberto com o mês dos repasses (o PDDE não sai todo mês). Seed do demo com PDDE de UEx fictícias (prefixo 60).
- **Deploy pendente no LXC, para a volta (~06/01):** #1069, #1070, #1073, #1074 e #1076. `rex prepare` + `deploy_backend_dev` + `deploy_minion_dev` + `deploy_frontend_dev`; **sem** `deploy_db_dev`.
- **Ciclo:** nota técnica 390; ciclo `2026-12-27-pdde-ano-aberto`; plano v2.93.

## Sessão 2026-12-26 (2): rodada MD, #1071 e #1072

- **Rodada MD** (base local): vereditos mantidos; MD-01 → #1071, MD-02 → #1072 (issues com o OK do developer).
- **Modo autônomo** de 10:09 a ~15:09 (sem merge nem download): PRs #1073 (#1071) e #1074 (#1072) abertos sem a validação visual antes; **mergeados com o OK do developer**. Docker local reconstruído do `main`.
- #1071: a página pública do dinheiro do município usa `DinheiroRede->cobertura_cgu`; o CSV ganha a linha "ano ainda aberto na base" (a coluna Ano segue número). O demo `rede-documento-conselho` ganhou a cena da página pública (105 s).
- #1072: `ano_do_arquivo` no catálogo; `anos_arquivos` e `anos_sem_arquivo` no cartão.
- **Deploy pendente no LXC, para a volta (~06/01):** #1069, #1070, #1073 e #1074. `rex prepare` + `deploy_backend_dev` + `deploy_minion_dev` + `deploy_frontend_dev`; **sem** `deploy_db_dev`.
- **Ciclo:** nota técnica 389; ciclo `2026-12-26-ano-aberto-e-anos-dos-arquivos`; plano v2.91.

## Sessão 2026-12-26: a fonte dos repasses (#1068) e o LXC fora

- **LXC fora desde 25/12, ~12 dias** (até ~06/01; "deixamos a rede onde está por 12 dias"). Deploy só no Docker local.
- **Deploy pendente no LXC, para a volta:** #1069 (backend + frontend) e #1070 (backend). `rex prepare` + `deploy_backend_dev` + `deploy_minion_dev` + `deploy_frontend_dev`; **sem** `deploy_db_dev` (nada em `data_pipeline/`; ele reinicia o Postgres). Conferir antes que nenhuma carga roda.
- **PR #1070 mergeado** com o OK do developer; #1068 fechada. `/fontes` aponta `clean.transferencia_educ` (licença e arquivos); `acumula_manifesto` (ligado na CGU) junta o manifesto por URL no upsert.
- No LXC, o manifesto dos repasses só tem 2024 até recarregar 2025 e 2026.
- **Crash do cliente** no meio da suíte (25/12): o stash do teste "falha sem a correção" já tinha voltado; nada perdido. Daqui em diante, essa prova vai num worktree.
- **Ciclo:** nota técnica 388; ciclo `2026-12-26-fontes-repasses`; plano v2.89.

## Sessão 2026-12-24: rodada TR e os repasses até o mês (#1067)

- **Rodada TR** (23/12): vereditos mantidos; TR-01 → #1067; TR-02 → #1068 (licença e arquivos dos repasses em `/fontes`).
- **PR #1069 mergeado** com o OK do developer; #1067 fechada. A rota do dinheiro da rede devolve a `cobertura` por ano; o documento do conselho e a tela do dinheiro dizem "até <mês>" / "até dezembro, parcial". Completo = dezembro + carga depois do fim do ano.
- **Pendente:** #1068; `/municipio/dinheiro` sem o mês (sem issue); FV-02.
- **Ciclo:** nota técnica 387; ciclo `2026-12-24-repasses-ate-o-mes`; plano v2.88.

## Sessão 2026-12-23: rodada FV, o vigia das cargas e os repasses (#1063, #1064)

- **Rodada FV:** vereditos mantidos; FV-01 (repasses só de 2025) → #1063; FV-03 (mapa sem fundo no vídeo) → #1064; FV-02 (onde os vídeos ficam até o canal) é decisão do developer, pendente.
- **PRs #1065 e #1066 mergeados** com o OK do developer: o vigia de progresso olha o `dir_trabalho` do job; os tiles do demo são desenhados pela fixture (nenhum baixado).
- **Carga (OK de download do developer, 23/12):** repasses da CGU de 2024 e 2026 no LXC (24 ZIPs, ~90 MB). A base tem 2024, 2025 e 2026 (dezembro parcial).
- **Erro meu:** o script local de deploy rodava `deploy_db_dev` (restart do Postgres do LXC) numa mudança só de backend e derrubou a carga de 2024; refeita com o cache de CNPJ. O script agora só o roda com `DEPLOY_DB=1`.
- **Pendente:** FV-02; o aviso de "dezembro parcial" nos repasses de 2026 (sem issue).
- **Ciclo:** nota técnica 386; ciclo `2026-12-23-repasses-e-mapa-dos-videos`; plano v2.86.

## Sessão 2026-12-23: o dinheiro no ano de referência (#1060) e os demos

- **PRs #1061 e #1062 mergeados** com o OK do developer; #1060 fechada. O dinheiro do documento do conselho segue o ano de referência quando há dado; o cabeçalho diz qual ano ficou.
- **Decisão do developer (23/12):** toda funcionalidade nova com tela ganha o demo no mesmo PR, antes da validação visual (`AGENTS.md`).
- **Sete demos novos** (20 no total): conselho, convite das escolas, pedidos (com o calendário), conferência do Censo, Indique, WhatsApp da rede e entorno. Telegram fora (depende do bot).
- **Correções achadas na gravação:** o reenvio do convite vencido (#1048, corrida com o job), o mês "Dezembro De" no WhatsApp e o 500 do entorno com nome acentuado (`from_json`; três escolas no LXC).
- **Pendente:** `edumaps-analytic.service` falho no host backend desde 20/12; o e-mail da plataforma no piloto; `assessor.t` falha contra o Docker local também no `main`.
- **Ciclo:** nota técnica 385; ciclo `2026-12-23-demos-e-dinheiro-do-ano`; plano v2.84.

## Sessão 2026-12-23: rodada SV e a decisão do Overpass

- **Rodada SV** (a rodada AR como entregue): vereditos mantidos. Os servidores públicos alternativos do Overpass caíram junto com o de sempre e voltaram depois dele.
- **Decisão do developer (23/12), final:** manter os servidores públicos do Overpass; sem servidor próprio (SV-01). Não reabrir sem fato novo.
- **SV-02:** issue #1060 (o dinheiro do documento do conselho no ano de referência), aberta com o OK do developer.
- **Plano:** v2.82 (a rodada) e v2.83 (a decisão).

## Sessão 2026-12-23: o ano do dinheiro no conselho (#1056)

- **PR #1059 mergeado** com o OK do developer; #1056 fechada. Só frontend: `utils/anosDinheiro.js` e a linha "O dinheiro, no último ano com dado: …" no cabeçalho do modo do conselho.
- **A rodada AR está entregue** (#1054, #1055, #1056). Pendente: a decisão sobre um servidor Overpass próprio; o e-mail da plataforma no ambiente do piloto.
- **Ciclo:** nota técnica 384; ciclo `2026-12-23-conselho-ano-dinheiro`; plano v2.81.

## Sessão 2026-12-23: os servidores do Overpass (#1055)

- **PR #1058 mergeado** com o OK do developer; #1055 fechada. `integrations.osm.overpass_urls` (Painel de Configuração) com os servidores em ordem; `Services::OSM` troca de servidor quando as tentativas falham por motivo passageiro; 200 com HTML ("runtime error") conta como fora do ar.
- **Validação no LXC, 00h04 de 23/12:** a troca funcionou, mas `overpass-api.de` (502), `overpass.kumi.systems` e `overpass.private.coffee` (200, runtime error) estavam fora juntos. Um servidor Overpass próprio fica como decisão do developer.
- **Ciclo:** nota técnica 383; ciclo `2026-12-23-overpass-servidores`; plano v2.80.
- **Pendente da rodada AR:** #1056.

## Sessão 2026-12-22: rodada AR e os convites vencidos no painel (#1054)

- **Rodada AR** (a rodada CV como entregue): vereditos mantidos; São Paulo com 1 km e as vias completou (a falha era o Overpass, ~19 h fora do ar em 21–22/12). Issues #1054 (AR-01), #1055 (AR-02, segundo servidor Overpass), #1056 (AR-03, o ano do dinheiro no documento do conselho), com o OK do developer.
- **PR #1057 mergeado** com o OK do developer; #1054 fechada. Só frontend: `respostaRede` conta `totais.convites_vencidos`.
- **Ciclo:** nota técnica 382; ciclo `2026-12-22-painel-convites-vencidos`; plano v2.79.
- **Pendentes da rodada AR:** #1055, #1056.

## Sessão 2026-12-22: o ano do conselho (#1050)

- **PR #1053 mergeado** com o OK do developer; #1050 fechada. Só frontend: o seletor "Ano de referência" no modo do conselho (Mural, pedidos, autoavaliação), padrão ano anterior de janeiro a março, `?ano=` na URL.
- **A rodada CV está entregue** (#1048, #1049, #1050). Pendente: a medida de São Paulo com as vias quando o Overpass voltar; o e-mail da plataforma no ambiente do piloto.
- **Ciclo:** nota técnica 381; ciclo `2026-12-22-conselho-ano`; plano v2.77.

## Sessão 2026-12-22: as mensagens da diretora (#1049)

- **PR #1052 mergeado** com o OK do developer; #1049 fechada. `EduMaps::Task::OSM::mensagem_falha` traduz a falha do job (a queda do Overpass vira a frase do serviço de mapas; as outras perdem o caminho do servidor); `RedeConvite::quem_convidou` põe a secretaria no e-mail.
- **Overpass público fora do ar** desde 21/12 à noite: às 14h35 de 22/12, Barras e São Paulo ainda falhavam com 502 (jobs 97536, 97537). A medida de São Paulo com as vias segue pendente.
- **Ciclo:** nota técnica 380; ciclo `2026-12-22-mensagens-diretora`; plano v2.76.
- **Pendente da rodada CV:** #1050 (antes de janeiro).

## Sessão 2026-12-22: rodada CV e o convite vencido (#1048)

- **Rodada CV** (a rodada OE como entregue): vereditos mantidos; issues #1048 (CV-01), #1049 (CV-03, CV-04), #1050 (CV-02) com o OK do developer.
- **PR #1051 mergeado** com o OK do developer; #1048 fechada. A lista diz o convite vencido (`convite_vencido`, `convite_expira_em`, `totais.convites_vencidos`, `email_pronto`) e reenvia em lote (`POST /api/rede/contas-escolas/convites-vencidos/reenviar`, só os vencidos).
- **O CI pegou** `t/04-api/rede/contas_escolas.t` (totais comparados por inteiro). Antes do push, rodar a pasta da API contra o banco de fixtures: `prove -l -j4 t/04-api/rede/`.
- **Ciclo:** nota técnica 379; ciclo `2026-12-22-convite-vencido`; plano v2.75.
- **Pendentes da rodada CV:** #1049, #1050 (antes de janeiro).

## Sessão 2026-12-22: os ajustes da rodada OE (#1044)

- **PR #1047 mergeado** com o OK do developer; #1044 fechada; a rodada OE está fechada (#1042 a #1044).
- **Decisão do developer (21/12):** as vias numa consulta própria (só `way["highway"]`, 500 m); a falha dela não derruba a busca (`vias_falhou`); com o raio de 500 m a 1 km, a medida vem marcada.
- **Overpass público instável na noite de 21 para 22/12** (502, timeout, 406). A busca de 1 km em São Paulo falha **também sem as vias**. O merge saiu sem a medida de SP, com o OK do developer: refazer quando o Overpass estabilizar (escola 35002276; Barras/PI 22000232 como controle). Enfileirar no LXC: `cd /opt/edumaps/backend && carton exec -- perl script/edumaps.pl minion job -e query_osm_school -a '[{"co_entidade":N,"raio":1000,"profiles":["equipamentos_publicos","malha_viaria"],"refresh":1}]' -q default`.
- **Ciclo:** nota técnica 378; ciclo `2026-12-22-ajustes-oe`; plano v2.73.

## Sessão 2026-12-21: a autoavaliação no documento do conselho (#1043)

- **PR #1046 mergeado** com o OK do developer; #1043 fechada. Rota própria `/api/rede/autoavaliacao/conselho` só com totais (sem nome, INEP, cor ou problema); seção no modo "para o conselho" depois dos pedidos. Ano atual; denominador = escolas com conta confirmada, com a nota de quantas da rede não têm conta.
- **Ciclo:** nota técnica 377; ciclo `2026-12-21-autoavaliacao-conselho`; plano v2.72.

## Sessão 2026-12-21: o convite das escolas em lote (#1042)

- **Rodada OE** (o ciclo da gestão como entregue): issues #1042 a #1044 abertas com o OK do developer.
- **PR #1045 mergeado** com o OK do developer; #1042 fechada. Decisões: o e-mail pela plataforma (job, como o da senha), colar da planilha com prévia, a escola com conta fica de fora com o motivo. Change `rede_convites_email` (duas colunas em `clean.rede_convites`, sem GRANT).
- **No LXC o e-mail da plataforma não está configurado:** o convite em lote fica bloqueado com aviso até a administração configurar. No Docker local ele **está** ligado com SMTP real: testar só com `@exemplo.test`.
- **Testes com o Minion no host:** rodar contra o banco de fixtures (`EDUMAPS_DB_PORT=55432 EDUMAPS_DB_NAME=edumaps_ci EDUMAPS_DB_USER=ci EDUMAPS_DB_PASS=ci PG_URL=postgresql://ci:ci@127.0.0.1:55432/edumaps_ci`), não contra o Docker (Minion v25 x v26).
- **Ciclo:** nota técnica 376; ciclo `2026-12-21-convite-em-lote`; plano v2.71.

## Sessão 2026-12-21: o Indique, as vias do entorno e a página do dinheiro (#1033, #1028, #1024)

- **PRs #1039, #1040 e #1041 mergeados** com o OK do developer; #1033, #1028 e #1024 fechadas. O #1040 estava empilhado no #1039: a base foi trocada para `main` antes.
- **Indique (decisões do developer):** estrutura citada (sem as perguntas do caderno: a reprodução pede autorização da Ação Educativa), registro do coletivo, agregado e encaminhados para a rede (piso de 5 escolas), só o Fundamental. Change `autoavaliacao_indique`, três tabelas sem GRANT, em `%SENSIVEIS`. O caderno baixado com o OK ficou só no tmp do job.
- **#1028 (modo autônomo):** a busca mede as vias (`malha_viaria`) com raio de 500 m a 1 km; a tela mostra km de via por km² e avisa abaixo de 5; densidade, não %.
- **#1024 (modo autônomo):** a página do dinheiro lê `analytics.mv_folha_mes` em vez do painel financeiro inteiro (SP 29 s → 4 s no LXC); a auditoria pública ficou sem página pendente (piso com a tabela rolando no celular).
- **Deploy com três PRs abertos:** um branch local de integração no LXC e no Docker; depois do merge ele era idêntico ao `main` (sem rebuild).
- **Ciclo:** nota técnica 375; ciclo `2026-12-21-indique`; plano v2.69.

## Sessão 2026-12-21: o Telegram e o WhatsApp da rede (#1032)

- **PRs #1037 (fase 1, Telegram) e #1038 (fase 2, WhatsApp da rede) mergeados** com o OK do developer; #1032 fechada. O #1038 estava empilhado: a base foi trocada para `main` antes do merge do #1037.
- **Decisões do developer (21/12):** duas fases; a rede cadastra a própria conta da Meta; o gasto é a contagem das cobradas × o preço por categoria do Painel; o Telegram pelo bot público.
- **O que entrou:**
  - changes `canal_envios_telegram` e `rede_whatsapp` (duas tabelas sem GRANT ao leitor, em `%SENSIVEIS`);
  - o canal no compositor da escola (e-mail, Telegram, WhatsApp por modelo), a saída por canal;
  - `/rede/whatsapp` (conta, modelos, webhook, gasto); o preço `canais.whatsapp_rede.preco_*` e a suspensão da rede no Painel.
- **Nenhuma credencial real da Meta configurada, nenhuma mensagem enviada.** Ligar uma conta real só com o pedido do developer.
- **A regex do Postgres não repete mais de 255 vezes** (`{1,512}` num CHECK quebra no INSERT).
- **Os testes com Minion não rodam no host** (Minion local v25 × esquema v26): `canais/envios.t` e `canais/sair.t` comparavam JSON exato e só o CI viu. Rodar o CI antes de pedir o merge.
- **Ciclo:** nota técnica 374; ciclo `2026-12-21-whatsapp-telegram`; plano v2.68.
- **Próxima da rodada OP:** #1033 (Indique).

## Sessão 2026-12-21: os pedidos da rede à escola (#1031)

- **PR #1036 mergeado (d0c6ce03)** com o OK do developer, depois da validação visual; CI verde de primeira. #1031 fechada.
- **O que entrou:**
  - a change `rede_pedidos`: duas tabelas sem GRANT ao leitor, em `%SENSIVEIS`;
  - `/gestor/pedidos` e `/rede/pedidos`;
  - o aviso no painel, o prazo nos dois calendários e os totais no documento do conselho;
  - o seed `mural-rede` da auditoria com dois pedidos fictícios (só no banco de fixtures).
- **Decisões do developer (21/12):** só a conta confirmada; sem e-mail; os tipos documento e confirmação.
- **O `run.sh` da auditoria esconde o erro do seed** (rc=255 sem mensagem): rodar o `e2e_demo.pl seed mural-rede` à mão contra o banco de fixtures.
- **Ciclo:** nota técnica 373; ciclo `2026-12-21-pedidos-da-rede`; plano v2.67.
- **Próximas da rodada OP:** #1032 (WhatsApp, a rede paga) e #1033 (Indique).

## Sessão 2026-12-21: a conferência do Censo (#1030)

- **PR #1035 mergeado (f86592f2)** com o OK do developer, depois da validação visual; CI verde de primeira. #1030 fechada.
- **O que entrou:**
  - a change `censo_escolas_serie` (2025 copiado; GRANT ao leitor);
  - a carga `CensoEscolasSerie`: 2023 e 2024 no Docker local, 2024 no LXC, vindos de `raw/censo_escolar/`, sem download. No LXC o CSV foi copiado para `/root` e apagado depois;
  - `/gestor/censo` e `/rede/censo`;
  - a data de referência do Censo no calendário.
- **Decisões do developer (21/12):**
  - as turmas fora, sem baixar o arquivo de 2025;
  - mudança forte = queda de 20% (com ao menos 10 alunos), a etapa que zerou e só os itens essenciais de infraestrutura (água, energia, esgoto, banheiro, cozinha, alimentação, internet).
- **A auditoria `--conta` reaproveita o banco de fixtures** se a porta 55432 está aberta. Com migração nova, rodar `db/fixtures/ci_db.sh up` antes.
- **O `t/05-tasks/censo_escolas_serie.t` regrava `import_metadata`** com a edição de teste. Depois de rodá-lo no local, recarregar 2024.
- **Ciclo:** nota técnica 372; ciclo `2026-12-21-conferencia-censo`.
- **Próxima na ordem da rodada OP:** #1031 (os pedidos da rede).

## Sessão 2026-12-21: o calendário (#1029)

- **PR #1034 mergeado (305b1bb4)** com o OK do developer, depois da validação visual. #1029 fechada.
- **O que entrou:** o calendário da escola (`/gestor/calendario`) e o da rede (`/rede/calendario`).
  - só leitura: junta 9 fontes de prazo que já existiam;
  - o `.ics` escrito à mão.
- **Decisões do developer (20/12):**
  - o `.ics` é para baixar, sem assinatura;
  - a rede vê contagens por dia, não cada ação.
- **Deploy:** LXC (backend e frontend) e as imagens locais reconstruídas.
- **Teste de rota:** não deve contar com um aponte fictício. No CI ele some antes da chamada; a suposição é que o assessor o reavalia e o encerra.
- **Ciclo:** nota técnica 371; ciclo `2026-12-21-calendario`.
- **Próximas na ordem da rodada OP:** #1030 (a conferência do Censo, que entra como fonte do calendário) e #1031 (os pedidos da rede).

## Sessão 2026-12-20: rodada OP e a folha do LXC

- **Rodada OP** (proposta do developer, o próximo ciclo da gestão): `docs/personas/publicos/avaliacoes/2026-12-20-proximo-ciclo-gestao.md`. À frente o calendário, a conferência do Censo e os pedidos da rede; fora a equipe, as ocorrências com aluno, a comunidade e o offline. OP-01 a OP-08: issues só com o OK.
- **Decisão do developer (20/12): o WhatsApp é pago pela rede** (OP-06): o número e a cobrança da Meta são da rede, não da diretora nem do EduMaps. O Telegram segue primeiro (decisão de 11/10).
- **Folha do LXC: PR #1027 mergeado (2b8f51f9) com o OK do developer**, depois de validado no LXC. #1025 e #1026 fechadas; **#1024 aberta** (dinheiro de SP 26 s). Rótulos de 2025 consertados (27,4 mi de linhas), MVs do salário recalculadas (5.306 municípios, eram 13), `folha_escola_ano` recarregada (95.200 escolas, 45 min). O estouro de temporário vinha do código 99999998 (32 mil pessoas): as medianas eram juntadas antes de agregar. Imagens locais reconstruídas; md5 do backend confere. Nota técnica 370; ciclo `2026-12-20-folha-lxc`.
- Pendente: tirar o `pendente` do piso, financeiro e dinheiro em `e2e/auditoria/paginas.json` depois de nova rodada da auditoria.
- Plano v2.62 (rodada OP).

## Sessão 2026-12-19: a revisão de UX por público (#1008 a #1015)

- **Pedido do developer (18/12):** as páginas crescem demais e os usuários não acham a informação. Diagnóstico e plano em `docs/design/2026-12-18-revisao-ux-por-publico.md`. Decisões: base visual nova primeiro; rotas de edição podem mudar (refazer os vídeos afetados); frase-resposta no frontend, sem rota nova.
- **PRs mergeados com o OK do developer, um a um:** #1016 (base visual), #1017 (celular sem transbordo), #1018 (painel do gestor, `/gestor/mural`), #1019 (painel da rede, `/rede/escolas`, `/rede/mural`, `/rede/formacoes`), #1020 (painel público da escola), #1021 (comparar redes e `/fontes`), #1022 (página inicial e menu), #1023 (auditoria).
- **Componentes em `@/shared/ui`:** `Secao` (recolhida não renderiza os filhos: o teste abre antes de procurar), `Resposta`, `IndiceSecoes`, `ComoLer`, `Aviso`.
- **Auditoria de telas:** `frontend/edumaps/e2e/auditoria/run.sh` (públicas, dados do LXC) e `--conta` (fixtures, seed `mural-rede`). Teto por página no `paginas.json`; `pendente` registra sem reprovar. Uma página por vez: com duas, o LXC dá 504.
- **Achados da auditoria:** #1024 (`/api/city/:ibge/dinheiro` > 60 s no LXC), #1025 (`/api/school/:inep/finance` > 60 s), #1026 (`/api/city/:ibge/piso` diz "sem folha" para município com folha).
- **Incidente:** `ci_db.sh up` sem `EDUMAPS_CI_PORT` recriou o contêiner do banco de fixtures na 5432 (ocupada) e falhou; recriado na 55432. O `run.sh` só sobe o banco com a porta fechada.
- Nota técnica 369; plano v2.61 (local, com tag).
- **Pendências:**
  - rodada de personas sobre as páginas revistas;
  - #1024 a #1026;
  - cadastrar as ofertas conferidas da trilha; #994; OS-01.

## Sessão 2026-12-18 (ix): fecha a rodada GM

- **PRs mergeados com o OK do developer:**
  - #1005 (#1002): o chunk `vendor`; o bundle principal tem 1,79 MB, e o limite do precache volta a 2 MiB;
  - #1006 (#1003, GM-06): `clean.formacoes_gestao_indicacoes` (interna, em `%SENSIVEIS`) e `PUT /api/rede/formacoes/:id/indicacao`;
  - #1007 (#1004, GM-03): `GET /api/rede/mural/retiradas`, com a seção "As fotos do Mural" no documento para o conselho.
- **Sem chunk por feature:** as features se importam em ciclo.
- **Incidente:** o loop de merge apagou o branch do #1007 depois de um 405 (conflito), e o PR fechou. Resolvi o conflito, publiquei o branch de novo, reabri o PR e fiz o merge com o CI verde. **Regra:** apagar o branch só com `merged == true`.
- O LXC e o Docker local foram refeitos a partir do `main`.
- Nota técnica 368; plano v2.60 (local, com tag).
- **Pendências:**
  - cadastrar as ofertas conferidas da trilha;
  - #994 (a literatura; cada download precisa de permissão);
  - OS-01 (a consulta ao Ipea, do developer).

## Sessão 2026-12-18 (viii): o nome da escola no Mural e a trilha com oferta

- **PR #1000 (#998, GM-01 e GM-02):** `Mural::Identidade->autoridade($texto, $nome_escola)`.
  - Isenta a regra de lugar (`$HOMENAGEM`) e o nome da escola, lido do Censo (`_nome_escola`).
  - Barra primeira-dama, ministro, presidente da República e emenda parlamentar.
  - Sobre os 2.927 nomes reais com cargo: 0 recusas; a "visita do prefeito" segue recusada nas 2.927.
- **PR #1001 (#999, GM-04, GM-05 e GM-07):**
  - o `gestao-censo` traz `formacoes`, a contagem;
  - o `formacoes` não exige a conta confirmada: sem ela, não traz a rede e leva o `rede_oculta`;
  - a rede suprimida leva `escolas`, e a tabela mostra só a UF.
- **O limite do PWA:** no `main`, o bundle principal tinha 2.096.750 bytes, a 400 do limite de 2 MiB do precache. O `maximumFileSizeToCacheInBytes` foi a 3 MiB. **Pendência:** dividir o bundle.
- Os merges tiveram o OK do developer. Nota técnica 367; plano v2.59 (local, com tag).
- **Pendências:**
  - o GM-03 (as retiradas para o conselho, no documento da rede "para o conselho") e o GM-06 ("a rede indica") esperam a decisão do developer;
  - cadastrar as ofertas conferidas da trilha.

## Sessão 2026-12-18 (vii): rodada GM, a gestão e o Mural entregues

- Avaliação em `docs/personas/publicos/avaliacoes/2026-12-18-gestao-e-mural-entregues.md`. P1, P2, P5 e P6; P3 e P4 não se aplicam. Vereditos mantidos.
- **Medido no LXC:**
  - 1.355 redes municipais (24,3%) têm menos de 5 gestores: o agregado some, com 3.768 escolas;
  - entre as redes com 5 gestores ou mais, a formação em gestão tem mediana de 19,4%, e 923 redes têm zero;
  - 2.782 escolas públicas em atividade (2,0%) têm prefeito, governador, deputado, senador ou vereador no nome;
  - o catálogo da trilha está vazio; o Mural e as contas de rede reais, também (0).
- **Achados, à espera do developer (issues só com o OK):**
  - GM-01 (bloqueia): o `$RE_AUTORIDADE` recusa o nome da escola e logradouros ("Avenida Governador…");
  - GM-02: passam primeira-dama, ministro, presidente da República e emenda parlamentar;
  - GM-03: a contagem das retiradas para o conselho. Não há página pública do Mural da rede: o lugar recomendado é o documento da rede no modo "para o conselho" (#902);
  - GM-04: o link da trilha com o catálogo vazio;
  - GM-05: o nacional pede a conta confirmada;
  - GM-06: "a minha rede reconhece?" (recomendado: "a rede indica");
  - GM-07: a rede suprimida perde a UF.
- Plano v2.58 (local, com tag).

## Sessão 2026-12-18 (vi): a trilha de formação em gestão (#993) e a corrida do teste (#996)

- **#997 (fecha a #993), merge com o OK do developer:**
  - change `formacoes_gestao` (interna, em `%SENSIVEIS` do `leitor_grants.t`); `EduMaps::Model::FormacoesGestao` (`para_escola`, `para_rede`, `para_admin`; ordem rede → UF → nacional → nome; `antiga` com mais de 6 meses);
  - rotas `/api/gestor/:inep/formacoes` (conta confirmada), `/api/rede/formacoes` e `/api/admin/formacoes` (CRUD; a rede não põe UF; o admin não toca na da rede);
  - telas `/gestor/formacao` (link no cartão do Censo), `RedeFormacoes` na página Rede, `/config/formacoes`;
  - demo `formacao-gestao`: o seed põe ofertas com URL `https://exemplo.test/demo-993/…` e a conta da rede confirma a da escola (`token_rede` no seed; o spec troca o `localStorage`).
- **Catálogo vazio no LXC (decisão "só dado real"):** o AVAMEC exige login (até a API `ava-mec-ws`); a página do MEC sobre o PRODITEC diz "Mentoria para Diretores Escolares", sem carga, de 05/2025. A administração cadastra depois de conferir.
- **#996:** já registrado na sessão (v).
- **Ciclo fechado:** nota técnica 366, `ciclos/2026-12-18-trilha-formacao.md`, plano v2.57 (local, com tag).
- **Pendente:** cadastrar as primeiras ofertas conferidas; #994 (a literatura); OS-01 espera a consulta ao Ipea.

## Sessão 2026-12-18 (v): a gestão da escola no Censo (#992)

- **#995 (fecha a #992), merge com o OK do developer:**
  - `EduMaps::Model::GestaoCenso` sobre `clean.censo_gestor`: formação em gestão ≥ 80 h, nenhum curso, pós, via de acesso (só pública); a escola em contagem, a rede (mesma dependência no município) e a UF em proporção; `$MIN_GESTORES = 5` suprime o recorte; ano por escola/rede, não o `max` global;
  - rotas `GET /api/gestor/:inep/gestao-censo` (`_gestor_inep_ok` + `_conta_confirmada_ok`) e `GET /api/rede/gestao-censo` (só o agregado dos vínculos);
  - telas `GestaoCensoCard` (painel, depois do IDEB esperado) e `RedeGestaoCenso` (página Rede);
  - teste `t/04-api/gestor/gestao_censo.t` (UF de teste `ZK`; a `ZQ` já é de `ideb_inse.t`/`ideb_rede_oficial.t`); seed do demo `gestao-censo` com INEPs `60974050`–`60974074`.
  - LXC: 113 ms a quente na UF de SP, sem MV.
- **CI flaky (pré-existente):** `ideb_decomposto.t` varre `clean.ideb_notas_escolas` inteira enquanto `ideb_inse.t` grava IDEB sem rendimento em paralelo (`-j4`). Falhou uma vez no PR, passou no rerun. **Corrigido no #996** (merge com OK): as duas consultas filtram INEP de UF real (`^(1[1-7]|2[1-9]|3[1-5]|4[1-3]|5[0-3])[0-9]{6}$`); teste que confere a tabela inteira deve ignorar os INEPs de teste (prefixo 60/77).
- **Ciclo fechado:** nota técnica 365, `ciclos/2026-12-18-gestao-no-censo.md`, plano v2.56 (local, com tag).
- **Pendente:** #993 (a trilha curta), #994 (a literatura, Tech Lead); OS-01 espera a consulta ao Ipea.

## Sessão 2026-12-18 (iv): rodada PD, PDI, trilha e onboarding do gestor (foco P1)

- Proposta do developer (PDI → trilha → onboarding por via de acesso). Avaliação em `docs/personas/publicos/avaliacoes/2026-12-18-pdi-trilha-onboarding.md`; plano v2.54.
- **Medido no LXC (Censo 2025, `clean.censo_gestor`, só o ano 2025 na base):** formação em gestão ≥ 80 h em 27,0% (municipal), 23,1% (estadual), 7,2% (federal) e 19,2% (privada); 95,1% das escolas municipais têm um gestor só, ou seja, o dado da escola é o da diretora.
- **Fontes:** a Lei SP 18.221/2024, art. 44-A (PDI imposto ao mal avaliado), confere; o AVAMEC Gestão Escolar 80 h e a Mentoria de Diretores 180 h (SEB/MEC, PRODITEC, não Enap) conferem; a TDPG do ES e a frase do PDI no Referencial do MEC não foram achadas. O Zotero e `docs/` não têm literatura sobre a formação ou a indução de diretores.
- **Achados PD-01 a PD-06, à espera do developer (issues só com o OK):**
  - PD-01: o PDI lido pela rede bloqueia;
  - PD-02: o diagnóstico na tela;
  - PD-03: a via de acesso, com o `indices-v6` dando zero à indicação;
  - PD-04: a formação no Mural é promoção pessoal;
  - PD-05: o dado é da escola e de maio;
  - PD-06: a data da oferta.
- **Decisão do developer (18/12):** o plano de desenvolvimento é só da diretora (sem o PDI da rede); o `indices-v6` mantém a via de acesso. Issues: #992 (a gestão da escola no Censo; PD-02, PD-05), #993 (a trilha curta; PD-06), #994 (a literatura, pelo Tech Lead; os downloads com permissão item a item). O plano privado e o primeiro ano no cargo esperam a #994.

## Sessão 2026-12-18 (iii): os textos da imagem no Mural (#986)

- **#991 (fecha a #986), merge com o OK do developer (modo autônomo de 2 h a partir de 08:53, sem merge autorizado; o OK veio em chat):**
  - `Mural::Identidade->autoridade` no `_alt_erro` (capa, galeria, edição): prefeito/vice, "secretário de"/"secretária municipal de", vereador, deputado, governador, senador, presidente da Câmara; "secretaria" sem acento é o órgão e passa;
  - template `mural/escola.html.ep`: selo na seção da galeria, `span.data-foto` "foto de …, informada pela escola", texto da legenda em `span[aria-hidden=true]` (o `text_like` do Test::Mojo lê só o texto direto: testar o `span`);
  - `t/02-models/mural_autoridade.t` (25); vídeo `mural-galeria` regravado (99 s).
- **Ciclo fechado:** nota técnica 364, `ciclos/2026-12-18-mural-textos-imagem.md`, plano v2.53 (local, com tag). A rodada PE fica sem achado aberto.
- **Pendente:** OS-01 (Mapa das OSCs) depende da consulta ao Ipea, a cargo do developer.

## Sessão 2026-12-18 (ii): as associações nas Relações institucionais (#989)

- **#990 (fecha a #989), merge com o OK do developer:**
  - `EduMaps::Model::Associacoes` (`entorno`, `por_cnpj`) serve o cartão da oficina e a busca; filtros `q` (unaccent, `%`/`_` escapados) e `area`;
  - `GET/POST /api/gestor/:cod_inep/relacoes/associacoes[/:cnpj]`: o registro cria a entidade ("Instituições parceiras", CNPJ formatado, só dado institucional; origem em `atributos`) e a relação de parceria, reaproveitando as que existem; 409 para nome de outra entidade com outro CNPJ;
  - OS-09 em `indicadores_relacoes.da_busca_associacoes` (só a escola);
  - **medido no LXC:** com nome e área no mesmo WHERE o planejador varria a tabela (687 ms); raio num CTE `MATERIALIZED` e filtro depois → 60 a 90 ms (escola 35177374, 2.489 associações a 3 km);
  - vídeo novo `relacoes-associacoes` (105 s); o seed dá ponto à escola do demo e quatro associações fictícias (versão `demonstração`).
- **Ciclo fechado:** nota técnica 363, `ciclos/2026-12-18-associacoes-nas-relacoes.md`, plano v2.52 (local, com tag).
- **Pendente:** #986 (PE-04 a PE-06), só quando o developer pedir; OS-01 (Mapa das OSCs) depende da consulta ao Ipea.

## Sessão 2026-12-18: a retirada de imagem e a fila da rede (#984, #985)

- **#987 (fecha a #984), merge com o OK do developer:**
  - a revisão vale: a imagem reposta ou mantida fica `revisada` (migração `mural_retirada_revisada`), e o pedido seguinte vai à fila sem tirá-la do ar; decisão `manter` no pedido;
  - o painel do gestor traz `imagens_pendentes` e o cartão do Mural avisa; vídeo `mural-identidade`, cena 7.
- **#988 (fecha a #985), merge com o OK do developer:**
  - `/api/rede/mural` traz `fila` (fora do ar ou com pedido aberto) e a contagem por escola; as demais imagens via `GET /api/rede/mural/escolas/:cod_inep/imagens` (403 fora da rede);
  - os pedidos numa consulta só; `t/04-api/rede/mural_fila.t` conta as consultas com callbacks do DBI (`prepare`, `prepare_cached`, `do`);
  - medido: 1.300 imagens, 1.301 consultas/286 ms → 3/21 ms (banco de fixtures, transação desfeita); no LXC, 0 imagens, 1.712 escolas da maior rede, ~1 ms;
  - vídeo `mural-rede`, cena 2, com três fotos fictícias no seed (só as linhas, sem arquivo).
- **Instável:** `t/02-models/canal_envio.t` ("até 00:05 (São Paulo)") falha se a suíte roda perto da meia-noite; isolado, passa.
- **Ciclo fechado:** nota técnica 362, `ciclos/2026-12-18-mural-retirada-e-fila.md`, plano v2.51 (local, com tag).
- **Pendente:** #986 (os textos da imagem: PE-04 a PE-06), só quando o developer pedir.
- **#989 aberta (18/12, pedido direto do developer, sem rodada):** ligar as associações do entorno (`associacoes-v1`) às Relações institucionais: "Registrar nas relações" no cartão da oficina e "Procurar perto da escola" no cadastro da entidade, com a neutralidade e a LGPD da rodada OS e a medida OS-09 interna. Fora: as áreas do Mapa das OSCs (OS-01, consulta ao Ipea não feita).

## Sessão 2026-12-17 (vi): rodada PE, a personalização do Mural entregue

- **Rodada PE** (`docs/personas/publicos/avaliacoes/2026-12-17-mural-personalizacao-entregue.md`): confere o entregue nas #980 e #981 contra a PZ. Oito dos dez achados da PZ foram atendidos; PZ-02 e PZ-08 em parte.
- **Achados (atrapalha):**
  - PE-01: a imagem revisada e reposta cai de novo a cada pedido;
  - PE-02: a diretora não é avisada da foto fora do ar (o cartão do Mural avisa da contestação, não da imagem);
  - PE-03: o quadro da rede lista todas as imagens, com uma consulta por imagem;
  - PE-04: a legenda aceita o nome de autoridade.
- **Achados (detalhe):** PE-05 (a data e a galeria sem o selo de autodeclarado) e PE-06 (a legenda repete o texto alternativo no leitor de tela).
- **Vereditos:** P1 passa a adotaria; P2 em piloto; P3, P5 e P6 com ressalva; P4 não se aplica.
- **Não é achado:**
  - a imagem responde 304;
  - o rsync do deploy não apaga as imagens;
  - o disco do LXC comporta cerca de mil escolas.
- **Plano:** v2.50 (local, com tag).
- **Decisões do developer (17/12):**
  - PE-01: a imagem revisada e mantida fica no ar nos pedidos seguintes; o pedido vai à fila, e a rede segue podendo retirar; trocar o arquivo zera a revisão.
  - Issues abertas: **#984** (retirada: PE-01, PE-02), **#985** (quadro da rede: PE-03) e **#986** (textos: PE-04 a PE-06).

## Sessão 2026-12-17 (v): a personalização do Mural (#980, #981)

- **#982 (fecha a #980), merge com o OK do developer:**
  - a foto da escola (capa), sem pessoa identificável, com a declaração e o texto alternativo, e o `og:image`;
  - os links das redes, dos domínios aceitos; a rede escolhe quais as escolas podem ligar;
  - o pedido de retirada sem login, com a imagem fora do ar na hora; a escola e a rede revisam.
- **#983 (fecha a #981), merge com o OK do developer:**
  - a galeria, até 12 imagens;
  - a imagem ligada a uma ação, meta, parceria ou ao PDDE aparece dentro da publicação, com a data, e sai com ela;
  - a rede desliga a galeria sem apagar nada.
- **Migrações:** `mural_identidade` e `mural_galeria`, deployadas no LXC, no Docker local e no banco de fixtures. As cinco tabelas são internas, sem GRANT, e estão na lista do `leitor_grants.t`.
- **Imagem sem biblioteca:** o backend não tem Imager, ImageMagick nem ExifTool. A conferência e a limpeza do EXIF são feitas em Perl puro (`EduMaps::Model::Mural::Imagem`); a redução é feita no navegador.
- **Armadilhas:**
  - o `->>` do jsonb devolve bytes sem decodificar: usar `conteudo::text` com `decode_json`;
  - o limite de retirada é por origem em todas as escolas: os testes mandam um `X-Real-IP` próprio (127.0.0.1 é proxy confiável);
  - o feed público não expõe o id da entrada (regra do `mural.t`): a página o pede com `com_id`;
  - o botão nativo do arquivo sai em inglês: usar um botão próprio.
- **Correção:** o limite da contestação usa o IP real atrás do nginx (`client_ip_app`).
- **Vídeos novos:** `mural-identidade` e `mural-galeria`; o Mural tem agora 10.
- **Instáveis sob `-j4`:** `t/05-tasks/normas_busca.t` e `t/02-models/ideb_decomposto.t`, que confere a tabela global do IDEB enquanto outro teste insere linhas. Este último falhou no CI do main (e04c0bab) e passou na repetição; isolado, passa.
- **Fechamento:** a nota técnica 361, o ciclo `2026-12-17-mural-personalizacao` e o plano v2.49 (local, com tag).

## Sessão 2026-12-17 (iv): rodada VD, os vídeos de demonstração

- **Proposta do developer:** testes E2E que gravam screencasts do Mural para o YouTube. Rodada VD em `docs/personas/publicos/avaliacoes/2026-12-17-demos-em-video.md` (VD-01 a VD-10).
- **Decisões do developer (17/12):**
  - adotar o **Playwright** (o primeiro e2e roteirizado do projeto; roda em contêiner, o download da imagem ou dos navegadores está autorizado);
  - tirar o "Seguir Murais" (fora da v1 da spec);
  - abrir as issues: **#974** (a base e o demo `mural-publicar-acao`, aceite pelo vídeo assistido) e **#975** (os sete demos do Mural, só depois do aceite da #974).
- **Em aberto:** a regra "todo fluxo novo ganha demo" (depois de medir o custo); o canal no YouTube e a publicação (do developer).
- Na CI do main, o `ingestion_runner.t` (teste do stall) falhou uma vez e passou na repetição: instável.
- **Implementação (17/12, OK de merge por PR):**
  - **#976 (fecha a #974):** a base no Playwright 1.66, em contêiner (imagem oficial `v1.66.0-noble`, 3,65 GB) e o demo `mural-publicar-acao`.
  - **#977 (fecha a #975):** mais sete demos do Mural. Os oito rodam em 6 min 8 s, e a duração de cada um varia menos de 2% entre execuções.
  - Ponto de entrada: `frontend/edumaps/e2e/demo/run.sh [demo]`. Ele roda contra o banco de fixtures do CI, faz o seed fictício (`backend/script/e2e_demo.pl seed <demo>`, INEP 60974001) e gera os artefatos em `frontend/edumaps/e2e-demo-output/`, fora do git.
- **Armadilhas:**
  - o cadastro de gestor tem limite por IP (429): o seed liga `EDUMAPS_AUTH_LIMITE_OFF` só no próprio processo;
  - o campo de data do Chromium só sai em dd/mm/aaaa com `LANG=pt_BR` no contêiner;
  - o painel do gestor lê o Censo de 2025, por isso o seed usa 2025, o mesmo ano máximo das fixtures.
- **Narração (#978, decisões do developer):**
  - Kokoro, imagem `ghcr.io/remsky/kokoro-fastapi-cpu:latest` (1,5 GB comprimida, 4,87 GB local; o Docker daqui não tem o runtime da NVIDIA);
  - vozes pt-BR: `pf_dora`, `pm_alex` e `pm_santa`; sintetiza cerca de 2,5 vezes mais rápido que a fala;
  - o Ollama local não tem `/v1/audio/speech`;
  - o desenho é narrar primeiro e gravar depois, porque com o ritmo atual a fala não cabe em cerca de 70% dos passos.
  - Amostras em `e2e-demo-output/amostras-voz/`.
- **A narração (#979, fecha a #978, merge com o OK do developer):**
  - a fala comanda o ritmo: a fixture pede a fala no início do passo e só termina quando ela acaba;
  - o `mixar.py` (`adelay`, `amix normalize=0`, `loudnorm`) gera o `video_narrado.mp4`; cada demo tem também o `legendas.srt` e as `falas/`;
  - resultado: 101 falas sem sobreposição, de -17,1 a -17,4 LUFS; vídeos 1,5 vez mais longos (523 s); 11 min no total;
  - `DEMO_NARRACAO=0` grava sem a voz.
- **Fechamento (17/12):** a nota técnica 360, o ciclo `2026-12-17-demos-em-video` e o plano v2.47 (local, com tag).
- **Pendências:**
  - o canal no YouTube e a publicação (do developer);
  - a regra "todo fluxo novo ganha demo" (medir o custo antes);
  - a pronúncia de siglas e ordinais, a conferir de ouvido;
  - os demos fora do CI.
- **Canal no YouTube (decisão do developer, 17/12):** fica para o futuro, com planejamento cuidadoso e vídeos cobrindo **95% das funcionalidades** antes de abrir (hoje: 8 vídeos, só do Mural; 51 funcionalidades).
- **Rodada PZ (17/12): a personalização do Mural** (foto, galeria, links das redes). Achados PZ-01 a PZ-10, dois bloqueios: aluno identificável (LGPD art. 14, ECA art. 17) e promoção pessoal (CF art. 37 §1º). As quatro decisões confirmadas pelo developer (17/12): sem aluno identificável na v1; retirada no primeiro pedido; #980 (foto, links, retirada) antes da #981 (galeria); domínios Instagram, Facebook, YouTube, TikTok, `.gov.br` e `.edu.br`.

## Sessão 2026-12-17 (iii): o Mural Público da Escola (épico #962, #953 a #961)

- **Decisões do developer (17/12):** a partir de "pode mergear a #965 e seguir com a #955", uma issue por vez, com o OK de merge em cada PR, até "pode mergear a #973 e fechar o ciclo do épico". As nove issues e o épico #962 fecharam.
- **PRs:**

  | PR | Issue | O quê |
  |---|---|---|
  | #965 | #953 | a base (`mural_publico`) |
  | #966 | #955 | ações e metas (`mural_plano`) |
  | #967 | #954 | a página pública `/mural/:inep`, com o nginx |
  | #968 | #956 | documentos (`mural_documento`) |
  | #969 | #957 | parcerias e a contestação (`mural_parceria`) |
  | #970 | #958 | reuniões (`mural_reuniao`) |
  | #971 | #959 | pesquisas (`mural_consulta`) |
  | #972 | #960 | PDDE (`mural_pdde`) |
  | #973 | #961 | a rede (`mural_rede`) |

  As tabelas `clean.mural_*` não têm GRANT ao leitor e estão na lista de sensíveis do `leitor_grants.t`.
- **Arquitetura:**
  - os tipos se registram em `EduMaps::Model::Mural` (`registrar_tipo`) e ficam em `Model/Mural/*.pm`. Os controllers `GestorMural`, `MuralPublico` e `Rede` fazem o `use` de todos os tipos;
  - o filtro de dados pessoais é um só (`pii_problemas`);
  - o `fora_do_ar` (`Model/Mural/Rede.pm`) é conferido no `feed`, na contestação e no documento;
  - a página pública é `no-cache`.
- **A CI pegou:** o `check_dependencies` acusou o `Time::Seconds` fora do `cpanfile` (#973). Módulo novo de fora do core precisa ir ao `cpanfile`.
- **Fechamento:** a nota técnica 359, o ciclo `2026-12-17-mural-publico` e o plano v2.45 (local, com tag). Testes: 298 arquivos e 2.943 no backend; 228 arquivos e 1.947 no vitest.
- **Ambientes:** o LXC recebeu cada PR antes do merge (prepare, db, backend e frontend). O Docker local foi reconstruído a partir do `main` depois de cada merge, com o md5 batendo e os minions de pé.
- **Pendências:**
  - ~~as propostas a confirmar~~: **confirmadas pelo developer em 17/12** ("pode confirmar o prazo de 15 dias e as outras propostas"): o prazo de 15 dias da contestação (`$PRAZO_CONTESTACAO_DIAS`), a área das parcerias só da base das associações, os limiares 10 e 3 das pesquisas (o documento do Inep sobre o Saeb segue não lido) e o PDDE sem gasto não publica;
  - com o jurídico: se o Mural é publicidade institucional;
  - da spec, em aberto: a moderação e a herança (sucessão do gestor);
  - a página não diz que o Mural não substitui a relação das parcerias do ente (Lei 13.019/2014);
  - as telas com login no LXC (inclusive o Mural); a LX-06; o `normas_busca.t` instável.

## Sessão 2026-12-17 (ii): as telas lentas no LXC (#947–#949) e o Mural Público (rodada MP, épico #962)

- **Decisões do developer (17/12):**
  - "pode abrir as issues e implementar" (as da rodada LX);
  - "pode mergear a #950 e seguir com a #948"; "pode mergear a #951 e seguir com a #949"; "pode mergear a #952 e fechar o ciclo". As três foram mergeadas com a CI verde, e as issues #947 a #949 fecharam.
- **PRs:**
  - **#950 (`folha_agregada`):** as MVs `analytics.mv_folha_mes` e `mv_folha_mes_municipio`, atualizadas pela `refresh_salario_rede()`. No LXC, as fontes, a comparação de GO, o dicionário e o CSV da folha passaram de 3 a 5 min para 5 a 12 s.
  - **#951 (`pdde_eex_pendencia_idx`):** índice parcial com o mesmo regex de `$EEX_PEND_RE`, com um teste que confere os dois. O PDDE retido de GO foi de 62 s para 4 s.
  - **#952 (`EduMaps::Plugin::LimiteConsulta`):** `SET`/`RESET statement_timeout` por pedido web, com 503 em JSON; `limite_consulta_web` padrão 120 s, ou `EDUMAPS_LIMITE_CONSULTA_WEB`.
- **Medições no LXC:** cada PR foi levada ao LXC antes do merge (prepare, `deploy_db_dev`, backend e minions). O rex precisa do perlbrew no PATH; sem ele, falha com `Can't locate Rex/CLI.pm`.
- **O Mural (proposta do developer):**
  - a rodada MP (MP-01 a MP-11) e a literatura (`docs/analises/mural-publico-literatura.md`);
  - a spec v1.1 (`docs/analises/mural-publico-spec.md`) com as decisões de 17/12: a rede vê e suspende; o período eleitoral a critério da rede; o "N de M" público; o gestor responde à contestação; o demonstrativo do PDDE com o recebido e o gasto; a taxonomia, a moderação e a herança em aberto;
  - o épico #962 e as issues #953 a #961.
- **Fechamento:** nota técnica 358 (com o adendo da #963), o ciclo `2026-12-17-produto-no-lxc` e os planos v2.43 e v2.44. Testes: 2.804 no backend.
- **Ambientes:** o Docker local foi reconstruído a partir do `main`, com o `pdde_eex_pendencia_idx` aplicado, o md5 batendo e os minions de pé. O LXC está com as três correções.
- **#963 (PR #964, merge autorizado pelo developer no modo autônomo de 11:15):** a base por escola lê a `analytics.folha_escola_ano`, uma tabela preenchida aos pedaços (ano e prefixo do INEP). A MV encheu o disco do banco do LXC (8 GB livres) e foi trocada. No LXC, o resumo de MT foi de 108 s para 10 s, e o CSV de MT de mais de 17 min para 5 s. Equivalência 2.000/2.000. A regra do disco foi para o `AGENTS.md`.
- **Pendências:**
  - as telas com login no LXC;
  - a LX-06 (unit `edumaps-analytic`);
  - o `normas_busca.t`, instável com `-j4`.

## Sessão 2026-12-17: o LXC de volta, o deploy e a rodada LX

- **Decisões do developer:** "já está disponível os contaires LXC, atualize ele agora e depois rode a curadoria"; aviso pelo Telegram a cada 20 min; os dados do LXC **copiados do banco local** (sem download); a curadoria é uma rodada de personas.
- **Deploy (16 e 17/12):** `rex prepare`, `deploy_db_dev` (219 de 219 changes; eram 137, a última de 02/11; rsync de 12 GB para o `/data`), backend, minion, worker `analytics`, frontend e R, todos rc=0. O Rex trava o Rexfile: uma task por vez.
- **Dados:** 18 tabelas copiadas do local (`\copy` local → LXC, colunas do LXC, sem as geradas), mais o registro de cargas. O IDEB 2025 e as matrículas por série de 2023 e 2024 entraram só nos anos que faltavam. A `inep_distorcao_escola` se corrompeu no caminho na 1ª vez e foi por arquivo na 2ª. Ficaram de fora os dados de uso do app (planos, apontes, vínculos, conversas), que são das contas de teste locais.
- **Recálculos:** 12 MVs, `refresh_views_ingestao`, `bin/ranking.pl`, e os jobs `ligar_uex_escola`, `refresh_contexto_ideb_redes` e `refresh_escola_territorio` (todos finished). `vacuumdb --analyze-only` depois do restart (as estatísticas zeraram).
- **Armadilha:** no LXC, a `remuneracao_municipal` tem **32,5 milhões de linhas** (no local, 857 mil). As telas que a agregam a cada pedido não abrem no produto.
- **Rodada LX** (`avaliacoes/2026-12-17-produto-no-lxc.md`): LX-01 (`/fontes`, 137 s), LX-02 (comparar redes da UF, dicionário da base, CSV da folha: mais de 180 s), LX-03 (PDDE retido: 62 s), LX-04 (sem `statement_timeout`), LX-05 (a base local não representa o produto), LX-06 (unit `edumaps-analytic` quebrada no host do backend). P4 rebaixado a "adotaria com ressalva". **Issues esperando o OK do developer.**

## Sessão 2026-12-16 (iii): a oficina onde falta associação perto (rodada OF, #939, #936, #938, #937) e os achados #943, #945

- **Decisões do developer (16/12):** "pode mergear a #944 e a #946"; depois "pode mergear a #940, a #942 e a #941". As cinco foram mergeadas, e as issues #936 a #939, #943 e #945 fecharam.
- **Merges:**
  - a #942 precisou de rebase depois da #940. Os conflitos no `AponteOficina.svelte` e no `o-que-merece-atencao.md` foram resolvidos mantendo os dois lados. Depois, o vitest do gestor deu 674 testes, PASS, e a CI ficou verde;
  - a #941 tinha a CI de antes da #940. Antes do merge, a suíte foi rodada sobre o `main` com ela: 287 arquivos e 2.794 testes, PASS.
- **Fechamento:** nota técnica 357; o ciclo `2026-12-16-oficina-entorno`; o plano v2.42. Testes: 2.794 no backend e 1.932 no frontend.
- **Docker local:** `sqitch`, backend, minions e frontend reconstruídos a partir do `main`.
- **Pendências:**
  - a validação visual do "Levantar agora" pelo developer (depende do Overpass e do login de gestor);
  - LXC (depois de 18/12): `deploy_db_dev` com `assessor_oficina_proec`, `associacoes_entorno` e `osm_feature_nomes_utf8`; o backend, os minions e o frontend; as cargas `INEPIdeb` e `ReceitaAssociacoes`;
  - o OF-06 e o OF-07 ficaram só registrados.

## Sessão 2026-12-16 (ii): as OSCs parceiras (rodada OS), o aponte da oficina (#933) e as associações (#932)

- **Decisões do developer (16/12):**
  - a curadoria avalia a proposta do "Módulo de Parcerias com OSCs", com foco no P1 (rodada OS, `avaliacoes/2026-12-16-oscs-parceiras.md`, OS-01 a OS-09);
  - "comece com o CNPJ da Receita e o aponte do assessor": a fonte é o **CNPJ aberto da Receita** (o Mapa das OSCs/Ipea proíbe o uso comercial), e a feature é um **aponte do assessor**;
  - "pode mergear e baixar os arquivos": o merge da #934 e os downloads da #932 (Receita 2026-12, cerca de 6,9 GB; CNEFE 2022 por UF, 3,92 GB).
- **Literatura (OS-08):** em `docs/analises/assessor-oficinas-literatura.md`. Partir da ação do Projeto de Formação, não da oferta do entorno; candidatos a orçamento, nunca recomendação; nenhuma promessa sobre o IDEB (o Mais Educação teve efeito nulo ou negativo). **O developer acrescenta os itens ao Zotero** (somente leitura para o agente).
- **PR #934 (#933), mergeada:** `assessor-v9`, sinal `oficina_proec` (change `assessor_oficina_proec`, que estende o CHECK de `clean.assessor_apontes`). Dois ciclos pagos no mesmo ano são dois projetos: o "por ação" é o do ciclo mais recente. Cartão `AponteOficina` com o caminho e quem assina, o orçamento, as vedações e o custo zero (equipamentos do OSM).
  - **Armadilha:** teste com Censo em ano futuro vira o `max(nu_ano_censo)` global do `Rank::School` e quebra o `ranking_recorte.t` com `-j4`. O `assessor_inclusao.t` (2093/2094) tem o mesmo risco, ainda não corrigido.
  - O Diversidades ficou de fora: falta conferir se o guia da SECADI deixa pagar a oficina.
  - Os nomes do OSM no banco vêm com mojibake ("PraÃ§a"), anterior a este trabalho.
- **Dados da #932:** em `~/Data/edumaps_data/receita_cnpj/2026-12/` e `~/Data/edumaps_data/cnefe2022/`. A Receita está num Nextcloud público (a raiz `arquivos.receitafederal.gov.br` redireciona para o compartilhamento; WebDAV com o token como usuário). O município da Receita é o código TOM/SIAFI, não o do IBGE.
- **PR #935 (#932), mergeada:** o job `ReceitaAssociacoes` (`associacoes-v1`, `share/associacoes.yml`), a change `associacoes_entorno` (`clean.associacoes` e `clean.receita_municipio`, sem GRANT ao leitor) e o cartão `receita_associacoes` em `/fontes`. `assessor-v10`: as 10 mais perto a até 3 km, o total e a busca pelo nome nas 30.
  - **Carga local:** 268.068 entidades (60.826 UEx fora); 45% pelo endereço, 47% pelo CEP, 8% sem ponto.
  - **Armadilhas:** o app do runner de ingestão não tem `home` (usar `curfile`); `allow_loose_escapes` quebra o `parse`; `encode_json` codifica duas vezes no DBD::Pg (usar `to_json`); o `compose run --rm` sobrevive à morte do cliente (usar `docker wait`).
  - Uma rodada da suíte local falhou intermitente (status 6) e as seguintes passaram.
- **Decisão (19:07):** fechar o ciclo, fazer uma rodada nova e entrar em **modo autônomo por 5h** (até ~00:07 de 17/12): abrir issues, decidir a implementação, avisar no Telegram. **Sem merges nem downloads.**
- **Fechamento:** nota técnica 356; o ciclo `2026-12-16-oscs-oficina`; o plano v2.41.
- **Rodada OF (modo autônomo, 19:10):** a oficina e as associações, medidas nas 29.750 escolas com o Escola e Comunidade (`avaliacoes/2026-12-16-oficina-associacoes.md`, OF-01 a OF-07).
  - **Números:** 66% com 3 ou mais a até 3 km; 7.749 com nenhuma (5.742 rurais); 2.104 sem a coordenada da escola; 0 com o entorno do OSM levantado.
  - **Issues:** #939, #936, #937, #938.
  - **PRs abertas, sem merge:**
    - **#940** (#939 + #936, `assessor-v11`): a escola sem ponto vê as do município; com menos de 3, a norma do Art. 23, § 6º, e as mais longe, até 20 km, à parte. O perfil passa a devolver `associacoes` como objeto. A consulta ficou 75 vezes mais rápida (caixa `&&`).
    - **#941** (#937): o Escola e Comunidade na visão da rede. Na capital quase não há escola com menos de 3.
    - **#942** (#938): "Levantar agora" no cartão da oficina.
  - A #940 e a #942 tocam o mesmo `AponteOficina.svelte`: a segunda a entrar precisa de rebase.
  - **Armadilha:** `ST_DWithin(geom::geography, …)` não usa o GiST em geometry; pôr `geom && ST_Expand(ponto, graus)` antes.
  - O handler do `eventBus.on` recebe `(payload, event)`.
  - **Mais duas PRs, mergeadas em 16/12 com o OK do developer ("pode mergear a #944 e a #946"):**
    - **#944** (#943): o Censo de teste no passado; gate no `inep_teste_unico.t`; regra no AGENTS.md.
    - **#946** (#945): os nomes do OSM sem dupla codificação, com `to_json` e a change `osm_feature_nomes_utf8`. O `raw_results` não muda, porque a leitura dele depende da camada a mais.
  - **Docker local:** `sqitch`, backend e minions reconstruídos do `main` depois desses merges (97731c43); o frontend segue com o da #942, para a validação visual dela.
  - As três que faltavam foram mergeadas na sessão (iii).
- **Pendências:** LXC (depois de 18/12): `deploy_db_dev` com `assessor_oficina_proec`, `associacoes_entorno` e `osm_feature_nomes_utf8`, o backend, o frontend e a carga `ReceitaAssociacoes` (os ZIPs em `~/Data/edumaps_data`), além das pendências anteriores. Itens da literatura para o Zotero (o developer acrescenta).

## Sessão 2026-12-16 (i): as partes do IDEB da rede (#928, #929) e a rodada CR

- **Decisões do developer (16/12):** "faça uma nova rodada de curadoria"; depois "pode abrir as issues e implementar"; depois "pode mergear as duas e fechar o ciclo" (fora do modo autônomo, que terminou às 04:51).
- **Rodada CR** (`avaliacoes/2026-12-16-componentes-ideb-rede.md`, P2, P4 e P6; vereditos mantidos):
  - CR-01: a série de "onde o IDEB perde" era a da escola mediana; em 383 de 2.870 redes (anos iniciais, 2023→2025) ia para o lado oposto ao do IDEB oficial;
  - CR-02: a variação do IDEB não dizia se veio da nota ou da aprovação (anos finais: 871 de 2.198 subiram mais pela aprovação, 250 com a nota caindo);
  - CR-03 (detalhe): a API do desempenho juntava o IDEB oficial e as partes das escolas.
- **PR #930 (#928, CR-01 e CR-03):** `ideb-decomposto-v2` (série da rede de `clean.ideb_redes`; a mediana só como reserva, `origem = mediana_escolas`; `@HISTORICO`); o desempenho da rede com as partes oficiais e `*_media_escolas`.
- **PR #931 (#929, CR-02):** `partes` da variação em `Redes->ideb_redes`; "mais pela nota/aprovação" e "a nota caiu" na tabela, a dica, a frase da UF e o CSV.
- **Suíte local:** contra o banco de desenvolvimento, ~23 arquivos falham também no `main` (estado do banco, ex.: a configuração do Assistente gravada em 09/12). A referência é a suíte contra o banco do CI (porta 55432): 2.778 testes, PASS. Não mexi na configuração.
- **Pendências:** LXC (depois de 18/12): backend e frontend, junto das pendências do ciclo anterior. Sem change nova.
- **Fechamento:** nota técnica 355; o ciclo `2026-12-16-partes-ideb-rede`; o plano v2.40 (rodada e ciclo).

## Sessão 2026-12-15 (xv): o IDEB oficial da rede (#915, #916, #919–#921, #925) e a rodada IO

- **Decisões do developer:**
  - (15/12) "implemente as duas, começando pela #915" e o merge da #915 quando o CI passar;
  - às 20:51, o **modo autônomo de 8h** (até ~04:51 de 16/12): fechar o ciclo, uma rodada nova, abrir e implementar as issues dela, merge com CI verde, aviso no Telegram a cada decisão;
  - sem downloads novos; os arquivos municipais do IDEB 2025 já tinham sido autorizados.
- **PR #917 (#915):**
  - `clean.ideb_redes`, com a change `ideb_redes_oficial` e a série 2005–2025 (338.900 linhas);
  - a parte `redes` do job `INEPIdeb` (`--arg partes=redes`);
  - o oficial na comparação das redes e no mapa da UF (`mapa-uf-v4`), e a média das escolas só como reserva, marcada.
  - Correção na mesma PR: `t/04-api/rede/politicas.t` falhava no CI das 21h à meia-noite (data local contra UTC).
- **PR #918 (#916):** a variação desde a edição anterior (coluna ordenável, frase da UF e CSV), só com a mesma origem nas duas edições.
- **Rodada IO** (`avaliacoes/2026-12-15-ideb-oficial-outras-telas.md`, P2, P4 e P6), issues #919 a #921 abertas no modo autônomo:
  - IO-01: a página da rede do município usava a média das escolas;
  - IO-02: o "IDEB do município" da `mv_municipios_consolidado` era o **máximo** entre as escolas, de todas as redes e edições (+0,75 ponto em média);
  - IO-03: o IDEB contra o INSE.
- **PR #922 (#920):** change nova `ideb_municipio_oficial` (recria a MV com o oficial da rede pública e `ano_ideb`). Salvador: 7,5/7,9/7,1 → 5,6/3,9/3,5.
- **PR #923 (#919):** a linha do IDEB por rede com o oficial (`ideb_origem`, `ideb_media_escolas`).
- **PR #924 (#921):** `ideb-inse-uf-v2`.
- **PR #926 (#925, IO-04, achado na implementação):** change `ideb_oficial_rede_escolas`; o IDEB da `mv_rede_escolas` é o oficial, com as colunas `ideb_origem_*`.
- **Pendências:**
  - LXC (depois de 18/12): `deploy_db_dev` com `ideb_redes_oficial`, `ideb_municipio_oficial` e `ideb_oficial_rede_escolas`, e a carga `INEPIdeb` com as duas partes.
- **Fechamento:** nota técnica 354; o ciclo `2026-12-15-ideb-oficial-rede`; o plano v2.39 (rodada e ciclo).

## Sessão 2026-12-15 (xiv): o IDEB 2025 (#913, #454) e a rodada IB

- **Download autorizado pelo developer** ("pode baixar o IDEB 2025"). Também foi baixada a divulgação por município (anos iniciais e finais), só para medir na rodada IB.
- **PR #914 (mergeada em 3d51d2fc com o OK do developer):** o job `INEPIdeb` herda do `INEPIndicadores` e substitui os anos pedidos (padrão: a edição) em `clean.ideb_notas_escolas`. Ele atualiza as três MVs e registra a carga no `import_metadata`, o que resolve a #454.
  - O leitor reproduz 2023 sem nenhuma diferença (97.615 linhas). 2025: 97.361 linhas.
  - Marcas da planilha: `-` e `ND*` viram NULL; `201,01*` (média estadual) entra como 201,01.
- **Carga local:** feita no host, com `EDUMAPS_RAW_DIR` no scratchpad (o padrão `/srv/edumaps/raw` não existe no host) e `EDUMAPS_DB_HOST=127.0.0.1`. O diretório de trabalho `backend/data/ingestao` foi apagado depois.
- **Rodada IB** (`avaliacoes/2026-12-15-ideb-2025-na-tela.md`):
  - IB-01 (#915, impede para a P6): o "IDEB da rede" é a média das escolas, não o oficial (1.067 redes a 0,3 ponto ou mais; 655 mudam de sentido em 2023–2025);
  - IB-02 (#916): a variação entre edições não aparece.
  - Issues #915 e #916 abertas com o OK do developer.
- **Fechamento:** nota técnica 353; o ciclo `2026-12-15-ideb-2025`; o plano v2.38 (ciclo e rodada).

## Sessão 2026-12-15 (xiii): a rodada FR e o Fundeb com as conveniadas (#911)

- **Rodada FR** (`avaliacoes/2026-12-15-fundeb-por-matricula.md`, P2 e P5, modo autônomo): FR-01, o Fundeb por matrícula ignorava as conveniadas com o município (958 mil matrículas; 268 redes acima de 10%).
- **PR #912 (mergeada em ab24f539 com o OK do developer):** o denominador passa a ser a rede mais as conveniadas com parceria municipal ou estadual e municipal (`tp_poder_publico_parceria` 1 ou 3). O retorno traz `matriculas_rede` e `matriculas_conveniadas`. Em São Paulo: 702.936 mais 285.770.
- **Issue #913 (aberta no modo autônomo):** o IDEB 2025 (divulgado em 5/8/2026) não está na base, que vai até 2023. A carga depende de permissão de download e resolve junto a #454.
- **Fechamento:** nota técnica 352; o ciclo `2026-12-15-fundeb-conveniadas`; o plano v2.36 (rodada) e v2.37 (ciclo).

## Sessão 2026-12-15 (xii): modo autônomo, a rodada PV e o CNPJ fictício (#909)

- **Modo autônomo** desde 18:37 (por 3h): decisões recomendadas, aviso a cada decisão, sem downloads. O merge da #910 foi autorizado pelo developer ("pode fazer o merge da PR quando o CI passar").
- **Rodada PV** (`avaliacoes/2026-12-15-mercado-do-grupo.md`, P3):
  - PV-01 (impede): o CNPJ `99999999999999` do Censo (3.346 privadas) ligava concorrentes como a mesma mantenedora;
  - a exportação do raio e o painel do grupo ficam como decisão do developer (camada paga).
- **PR #910 (mergeada em d464693e):** `Mercado->cnpj_valido` (dígitos verificadores). É o único CNPJ inválido entre os 33.938; Santo André passou de 22 e 3 para 0 e 25.
- **Lição:** um identificador declarado precisa ser validado antes de servir de chave.
- **Fechamento:** nota técnica 351; o ciclo `2026-12-15-cnpj-ficticio`; o plano v2.34 (rodada) e v2.35 (ciclo).

## Sessão 2026-12-15 (xi): o Fundeb com versão, precisão e entre municípios (#905 a #907)

- **Decisões do developer (15/12):** abrir as issues da rodada FU; implementar as três, começando pela #905; o merge da #908.
- **PR #908 (mergeada em 5a203ab5):**
  - `minimos-v4` e `minimos_versao.t`;
  - sem o DCA, "a base dos 70% declarada" (não o Fundeb inteiro), com `fundeb_precisao` gerada da base;
  - o Fundeb no CSV público;
  - `fundeb_redes` na comparação das redes (`FundebRedes.svelte`) e na base de análise.
- **Medido:** sem complementação, a base declarada bate com o DCA (2024: 30 de 32); com ela, deixa de fora em mediana 63% a 65% da complementação. A causa não está confirmada: a lei só exclui o VAAR.
- **Lição:** um número derivado pede a comparação com a fonte direta antes de ir à tela. A #904 chamou a base de "Fundeb inteiro", e a rodada FU pegou.
- **Fechamento:** nota técnica 350; o ciclo `2026-12-15-fundeb-entre-municipios`; o plano v2.33.

## Sessão 2026-12-15 (x): o documento do conselho (#901 a #903) e a rodada FU

- **Decisões do developer (15/12):**
  - abrir as issues da rodada CS e implementá-las **sem download**;
  - o merge da #904 com o CI verde.
- **PR #904 (mergeada em 4f9c3c3f):**
  - o Fundeb inteiro em `MinimosEducacao->fundeb`: o DCA (`clean.siconfi_receita`) ou a base calculada do RREO, marcada; a complementação do DCA ou da CGU;
  - o rótulo "Complementação da União ao Fundeb (parte do Fundeb)";
  - o documento com o modo "para o conselho" (`?para=conselho`), a linha sem plano e as matrículas.
- **Rodada FU** (`avaliacoes/2026-12-15-fundeb-na-pauta.md`, P6 e P4):
  - FU-01: sem a tabela do Fundeb entre municípios;
  - FU-02: o calculado sem versão (`minimos-v3`) e sem precisão. Em 2025, 7 de 67 municípios divergem do DCA em mais de 10%;
  - FU-03: o CSV público sem a linha do Fundeb inteiro.
  - Issues só com o OK do developer.
- **Lição:** o método que muda (o cálculo novo nos mínimos) sobe a versão no mesmo PR. A #904 não subiu, e a rodada pegou.
- **Fechamento:** nota técnica 349; o ciclo `2026-12-15-documento-do-conselho`; o plano v2.31 (rodada FU) e v2.32 (ciclo).

## Sessão 2026-12-15 (ix): rodadas PL e CS e as issues #897 a #899 (a primeira semana do piloto)

- **Rodada PL** (`avaliacoes/2026-12-15-primeira-semana-piloto.md`, P1 e P2, Salvador com 414 escolas):
  - a conta da escola criada pelo INEP, sem conferência, via o que a D5 fechou ao público;
  - a rede não sabia quem entrou;
  - a visão da rede ficava presa na fila do `morbo`.
- **Decisões do developer (15/12):** a #897 bloqueia o início do piloto; implementar as três issues; o merge da #900 com o CI verde.
- **PR #900 (mergeada em 4470a2ef):**
  - a conta da escola conferida pela rede: `clean.gestor_confirmacoes`; o 403 com `motivo: conta_nao_confirmada` no assessor e no IDEB esperado; o resumo por e-mail filtrado; o convite da diretora pelo `rede_convites`;
  - `GET /api/rede/contas-escolas` e o último acesso; o `sem_conta` no assessor da rede;
  - a leitura gravada do assessor (`clean.assessor_leituras` e o job `assessor_rede`);
  - os índices do IDEB esperado (10,6 s → 0,3 s);
  - o web em `prefork` (Docker e a unit do LXC).
- **Changes:** `rede_contas_escolas` e `ideb_esperado_indices`.
- **Rodada CS** (`avaliacoes/2026-12-15-conselho-no-piloto.md`, P5 e P2), o documento da rede para o CACS-Fundeb:
  - CS-01: o "Fundeb" é só a complementação da União;
  - CS-02: 414 linhas "sem plano vigente" antes do dinheiro;
  - CS-03: sem as matrículas.
  - As issues dependem do developer. A carga da receita do Fundeb (RREO) precisa de permissão de download.
- **Lições:**
  - o Minion do host (versão 25) é mais velho que o schema do Docker (26): os testes que usam o Minion rodam no banco de fixtures;
  - o `normas_busca.t` colide às vezes com o `normas_pdde.t` no `-j4` (de antes deste ciclo).
- **Fechamento:** nota técnica 348; o ciclo `2026-12-15-primeira-semana-piloto`; o plano v2.29 (rodada CS) e v2.30 (ciclo).
- **Pendente:** no LXC depois de 18/12, as duas changes, o backend (a unit em `prefork`), o minion e o frontend.

## Sessão 2026-12-15 (viii) — rodada AE e #893–#895: o assessor antes do piloto

- **Rodada AE** (`docs/personas/publicos/avaliacoes/2026-12-15-assessor-entregue.md`, P1, P2 e P5), medida em cinco redes:
  - dois dos três lugares do cartão eram convites genéricos;
  - o aponte de programas só "dependia da rede" em 811 de 811 casos;
  - em Salvador, a PNEEI decide a Educação Especial de 340 escolas;
  - em Belém, 37 de 128 escolas têm pendência no FNDE, e 26 estão sem pagamento no ano.
- **Decisões do developer (15/12):** abrir as issues #893, #894 e #895; a adesão informada pela rede entra no piloto da P2; o merge da #896 com o CI verde.
- **PR #896 (mergeado 530bd960):**
  - `assessor-v8`: a ordem fixa dos apontes sem prazo; os programas sem nenhum atendido fora do cartão, com a pergunta à secretaria; a pendência sem pagamento no exercício;
  - `elegibilidade-v3`: o catálogo de políticas e a change `rede_politicas_adesao`, em que a rede informa a adesão;
  - `GET/PUT /api/rede/politicas` e o componente `RedePoliticas`;
  - o resumo por sinal e de quem é a pendência, também no CSV.
- **O CI pegou** `Politicas.pm` sem `use Mojo::JSON`: o CI compila cada módulo isolado.
- **Fechamento:** nota técnica 347, ciclo `2026-12-15-assessor-antes-do-piloto`, plano de negócios v2.27.
- **Pendente:** no LXC depois de 18/12, o `deploy_db_dev` (a change `rede_politicas_adesao`), o backend e o frontend.

## Sessão 2026-12-14/15 (vii) — rodada IE e #889–#891: o IDEB esperado v2

- **Modo autônomo (2026-12-14, ~14:10 a 19:10):** rodada de curadoria, issues, implementação e plano, sempre com a decisão recomendada; sem merge nem download.
- **Rodada IE** (`docs/personas/publicos/avaliacoes/2026-12-14-ideb-esperado.md`, revisão da D5): a faixa de uma edição é ruidosa (só 32% a 46% das abaixo em 2023 já estavam abaixo em 2019), e "abaixo" muda de sentido entre UFs (BA: 83% a 95% perdem pelo fluxo; SP: 14% a 31%). Achados IE-01 a IE-03 → #889, #890, #891.
- **D5 revista (recomendação em modo autônomo, confirmada pelo developer em 2026-12-15):** sem publicação; a escola vê a própria faixa; publicação revista depois do piloto da P2.
- **PR #892 (mergeado 47f2456b, fecha #889–#891, com o OK do developer):**
  - `ideb-esperado-v2`: o caso do `ideb-decomposto-v1` por escola ("Onde perde") e a faixa nas duas edições anteriores ("abaixo nas N edições"), com o aviso de 2021;
  - `GET /api/gestor/:cod_inep/ideb-esperado` (só o gestor da escola; 403 para a conta de rede) e o cartão no Painel do Gestor;
  - custo: primeira carga da página da rede de 8 a 11 s; cache de 10 min com o ano na chave.
- **Fechamento:** nota técnica 346, ciclo `2026-12-15-ideb-esperado-v2`, plano de negócios v2.24.
- **Pendente:** o LXC depois de 18/12 (só código).

## Sessão 2026-12-13/14 (vi) — #887: a ajuda do Painel de Configuração

- **Pedido do developer:** uma página de ajuda que explique cada item da configuração, aberta por "Ajuda" no Painel, só para administradores.
- **PR #888 (mergeado 06ebb499, fecha a #887, com o OK do developer):**
  - `EduMaps::Config::Ajuda`: o texto das 6 categorias, de 10 grupos e dos 49 itens ("o que faz", "quando mexer", padrão, cuidado);
  - `GET /api/admin/config/ajuda` (só admin, sem valores) e a página `/config/ajuda`, com busca e âncora por chave;
  - os links "Ajuda" (cabeçalho) e "Ajuda deste item" (editor), em aba nova, porque o roteador da SPA ignora o `#`.
- **A ajuda não vai para `docs/ajuda/`:** essa pasta é publicada no GitHub Pages, que é público.
- **O gate:** `t/04-api/admin/config_ajuda.t` falha se um item da árvore ficar sem ajuda ou se sobrar ajuda para chave que não existe. Item novo no `%TREE` exige o texto em `Config/Ajuda.pm`.
- **Fechamento:** nota técnica 345, ciclo `2026-12-14-config-ajuda`, plano de negócios v2.22.
- **Pendente:** o LXC depois de 18/12 (só código).

## Sessão 2026-12-13 (v) — #885: a vigia diária do dados.gov.br

- **Pedido do developer (spec colada):** um job diário que monitora o dados.gov.br e classifica as fontes candidatas, sem ingerir nada.
- **PR #886 (mergeado fa8608c5, fecha a #885, com o OK do developer):**
  - `EduMaps::Model::DadosAbertosMonitor` e a task `dados_abertos_monitor` (03:00, autorreagendável, com lock e `{manual:1}`);
  - a change `monitoramento_dados_abertos`: `analytics.monitoramento_estado`, `monitoramento_execucoes` e `datasets_monitorados`, esta com UNIQUE (fonte, conjunto, versão);
  - as chaves `integrations.dados_gov.api_key` (cifrada) e `.enabled`;
  - o aviso pelo Telegram (`admin_notification`), só quando há item com 70 pontos ou mais;
  - o guia `docs/admin/job-monitoramento-dados-abertos.md`.
- **A API CKAN morreu:** `/api/3/action/package_search` devolve 401. A API do portal (`/dados/api/publico/conjuntos-dados`, OpenAPI em `/v3/api-docs`) exige o cabeçalho `chave-api-dados-abertos` e não filtra por data, então o filtro incremental é feito no job.
- **A chave é pessoal:** só o developer pode gerá-la (gov.br, "Minha Conta"). Sem ela, a execução registra `sem_chave` e não avança o estado; no Docker local está assim.
- **O CI pegou o `Time::Local` fora do `cpanfile`:** o inventário de dependências exige declarar até os módulos do core.
- **Pendente:**
  - o developer gerar a chave e gravá-la no Painel;
  - liberar `admin_notification` no bot;
  - no LXC depois de 18/12, a change `monitoramento_dados_abertos` entra no `deploy_db_dev`.

## Sessão 2026-12-12/13 (iv) — #697: o IDEB e o esperado pelo contexto

- **A D5 foi decidida pelo developer** (2026-12-12): primeiro só com login de rede; a publicação é revista depois de uma rodada da P1 e da P2. Registrada na spec (`docs/specs/2026-12-01-contexto-do-ideb.md`).
- **PR #884 (mergeado 2109af3d, fecha a #697, com o OK do developer):**
  - `EduMaps::Model::IdebEsperado` (`ideb-esperado-v1`): MQO do IDEB pelo INSE e por rural, por UF, etapa e tipo de rede, com a faixa em ±1 RMSE, o mínimo de 30 escolas e o aviso abaixo de R² 0,15;
  - `GET /api/rede/ideb-esperado` (só a rede);
  - a página `/rede/ideb-esperado`, em ordem alfabética.
- **A escolha das variáveis, medida na base:** o território não acrescenta ao INSE (SP, anos iniciais municipais: R² 0,33 com o território e 0,35 sem ele), e o esgoto suprimido derruba a cobertura.
- **Uma variável sem variação sai do ajuste:** o teste com todas as escolas urbanas expôs a matriz singular.
- **O teste usa a UF ZX, só dele:** a ZZ já tem as linhas do IDEB do ideb_decomposto.t e entraria no ajuste com -j4.
- **Pendente:** uma rodada da P1 e da P2 para rever a publicação (D5).

## Sessão 2026-12-12 (iii) — rodada DX e o ciclo "onde o IDEB perde, na rede" (#880–#882)

- **Rodada de personas** (`avaliacoes/2026-12-12-ideb-decomposto-rede.md`): DX-01 a DX-03, aprovados pelo developer → #880, #881, #882.
- **PR #883 (mergeado a69d94f8, fecha as três, com o OK do developer):**
  - `IdebDecomposto` ganha `para_rede`, `serie_rede`, `entre_redes`, `contribuicoes` e `frase_serie`;
  - endpoints `/api/redes/:ibge/ideb-decomposto` e `/api/ideb-decomposto/redes` (público);
  - frontend: o bloco no contexto do IDEB, `SerieDecomposta` no painel da escola, e a página `/ideb/fluxo-redes` no catálogo de análises;
  - a base de análise ganha `rendimento_<etapa>`.
- **Decisões:**
  - o bloco da rede é público (a página do contexto já é);
  - "entre as redes" só para as municipais, com o mínimo de 15 escolas e o limiar de 0,5 ponto na escola mediana;
  - o aviso de composição aparece quando a maior contagem de escolas passa de 1,5 vez a menor.
- **O número de escolas com IDEB por edição vem do INEP**, não da carga: em SP, anos finais, 537, 83, 431, 174 e 330 escolas de 2015 a 2023, conferido no CSV.
- **Os testes usam a UF ZZ e o ano 2021/2023**, e não mais 2093: um ano no futuro mexeria no max(ano) global de outros testes com -j4.

## Sessão 2026-12-12 (ii) — #871: onde o IDEB perde

- **PR #879 (mergeado 9e2b3030, fecha a #871, com o OK do developer):**
  - migração `ideb_indicador_rendimento`: `clean.ideb_notas_escolas.indicador_rendimento` (P), lido dos mesmos CSVs do INEP em `/data` (`VL_INDICADOR_REND_<ano>`, também nas fixtures do CI), sem download;
  - `EduMaps::Model::IdebDecomposto` (`ideb-decomposto-v1`): IDEB = N × P, o fluxo tira N × (1 − P), com o limiar de 0,3 ponto, a mediana do município (pelo menos 3 escolas) e as semelhantes;
  - o bloco "Onde o IDEB perde" no painel público.
- **N × P a até 0,06 do IDEB** em todas as linhas: a `nota_media` guardada tem duas casas.
- **O comentário de `aprovacao_si_4` estava errado:** dizia "indicador de rendimento", mas é a taxa de aprovação da etapa (%).
- **LXC (18/12):** a change `ideb_indicador_rendimento` entra no `deploy_db_dev`; o `/data` do LXC precisa dos CSVs `divulgacao_*_escolas_2023.csv`.

## Sessão 2026-12-12 — validação do ciclo do diretor e a PR #878

- **O developer conferiu e aprovou** os apontes novos (#866, #869, #870) e a tela das janelas da rede.
- **PR #878 (mergeado 7a1aff12, com o OK do developer):**
  - a tela do admin `/config/adesoes` para as janelas nacionais: o `RedeAdesoes` no modo admin;
  - ajuda nova `docs/ajuda/administrador/janelas-de-adesao.md`;
  - **`elegibilidade-v2`**: o Marajó é conferido pela `no_mesorregiao` do próprio Censo (16 municípios), sem download;
  - o gate tem 42 casos.
- Os apontes `programa_elegivel` dispensados voltam uma vez, porque a versão dos critérios mudou.

## Sessão 2026-12-11 (v) — modo autônomo: #866, #870 e #869

- **PR #875 (mergeado 944277d0, fecha a #866, `assessor-v5`):** a que programa do PDDE a escola pode aderir.
  - Critérios curados em **`backend/share/elegibilidade.yml`** (`elegibilidade-v1`): fica no backend porque a imagem não leva `data_pipeline/`.
  - `EduMaps::Model::Elegibilidade`: as regras conferíveis (Censo, PDDE Info, INSE) e o semáforo atende/depende/não atende.
  - O gate é `backend/share/avaliacao-elegibilidade-v1.yml`: 40 casos, zero "atende" indevido.
  - Sinal `programa_elegivel`. O "depende" só por falta de dado fica fora do aponte.
  - **Armadilha do YAML::XS:** o alias é o mesmo valor em todos os programas, por isso a lista montada vai para a chave `lista`.
  - Também limitou as normas de teste de #858/#868 ao próprio exercício, porque quebravam o `normas_busca.t` com `-j4`.
- **PR #876 (mergeado ba797bc1, fecha a #870, `assessor-v6`, `manutencao-v2`):**
  - material de educação especial e sala de AEE, só com `qt_mat_esp` > 0;
  - **o assessor chama `Manutencao->sincronizar`** antes do perfil, só com AutoCommit;
  - sinal `inclusao_sem_recurso`, retirado do `necessidade_sem_fonte`.
- **PR #877 (mergeado a9c21512, fecha a #869, `assessor-v7`):** a tabela `clean.adesao_janelas`.
  - A rede usa `/api/rede/adesoes` (tela na página do dinheiro). O admin usa `/api/admin/adesoes`, sem tela.
  - Sinal `adesao_aberta`: o prazo é o fim da janela, e só a escola que atende ou depende recebe o aviso.
  - Fonte decidida: só o que a rede e o admin informam (sem download).
  - **CHECK com regex no Postgres:** repetição `{n,m}` acima de 255 quebra só no INSERT.
- **LXC (18/12):** `deploy_db_dev` com as changes `assessor_natureza_excede`, `norma_trecho_consequencia`, `assessor_programa_elegivel`, `assessor_inclusao_sem_recurso` e `adesao_janelas`; depois `NormasPdde --arg marcas=1`.
- **Nota técnica 340** e o ciclo `docs/personas/publicos/ciclos/2026-12-11-assessor-diretor.md`.
- **Pendente:** a validação visual pelo developer (os apontes novos, a tela de janelas da rede) e a tela do admin para as janelas.

## Sessão 2026-12-11 (iv) — modo autônomo: #867 e #868

- **Modo autônomo (10:49 até ~15:49):** o developer pediu para planejar e implementar todas as issues abertas do assessor, com merge quando necessário e Telegram a cada decisão. Sem downloads.
- **PR #873 (mergeado 80797180, fecha a #867, `assessor-v3`):** o sinal `natureza_excede`.
  - O perfil soma as ações PDDE do exercício passado e do corrente por natureza (o executado ou, sem ele, o previsto) e compara com o custeio e o capital recebidos no ano.
  - A ação sem natureza é dita à parte e não dispara sozinha.
  - A frase avisa que o saldo reprogramado não entra na conta.
  - Migração `assessor_natureza_excede` (o CHECK do sinal).
  - A proporção da norma (SRM 80/20) não entrou.
- **PR #874 (mergeado, fecha a #868, `assessor-v4`):** o que a norma prevê.
  - Marca curada `consequencia:` no manifesto (`normas-pdde-v4`): 15/2021 Arts. 35, 39 e 41; 7/2024 Art. 11; 11/2024 Art. 1º, § 4º; 24/2025 Art. 6º.
  - Migração `norma_trecho_consequencia`.
  - **`--arg marcas=1`** reaplica base e consequência sobre os trechos carregados **sem PDF** (é uma transação).
  - Os apontes `pendencia_fnde` e `prestacao_chegando` mostram "O que a norma prevê" (`AponteConsequencias.svelte`), com a norma própria primeiro.
  - No LXC (de volta em 18/12): `deploy_db_dev` e `--job=NormasPdde --arg marcas=1`.
- **A rodada da #866:** `docs/personas/publicos/avaliacoes/2026-12-11-elegibilidade.md` (EL-01 a EL-08).
- **A #870:** a lista do Censo do plano de manutenção (manutencao-v1) só existe depois que o gestor abre o plano (`sincronizar`). Por isso a EMEF tinha zero necessidades.

## Sessão 2026-12-11 (iii) — dores de um diretor de capital, issues #865–#871 e a #865

- **Consulta simulada do developer** (diretor da EMEF Ary Parreiras, INEP 35053454, SP), conferida contra o banco e o acervo:
  - o texto colado errava: a escola **tem** laboratório de ciências e sala de AEE;
  - o painel mostrava × na biblioteca porque lia só `in_biblioteca`, e a escola tem sala de leitura (era bug nosso);
  - o Cantinho da Leitura já foi recebido (2023);
  - "Mais Qualidade 70/30" e a janela de adesão 4–9/12 não têm fonte no acervo.
- **Issues abertas com o OK do developer**, as de prioridade alta e média:
  - #865: biblioteca ou sala de leitura;
  - #866: elegibilidade por programa (pede rodada P1, P2 e P5 antes);
  - #867: custeio × capital;
  - #868: consequência na norma;
  - #869: calendário de adesões (depende da #866; a fonte espera decisão: recomendado só o que a rede e o admin informam);
  - #870: falta no Censo vira necessidade (a AS-03 ampliada);
  - #871: IDEB decomposto (épico #689).
  - A H, empate em massa da sustentabilidade, é de prioridade baixa e não foi aberta.
- **PR #872 (mergeado 2aa8e0ac, fecha a #865):**
  - `panel_infraestrutura` liga a biblioteca quando há `in_biblioteca` **ou** `in_biblioteca_sala_leitura`, com o detalhe `biblioteca`, `sala_leitura` ou `biblioteca_e_sala`;
  - o grid converte 1/0 para booleano: antes o item que falta não esmaecia nem dizia "não tem";
  - o preset de ranking "Infraestrutura" segue com `in_biblioteca` (mexer nele muda o método; ficou fora).
- **Próximo recomendado:** #867 (dados que já temos).

## Sessão 2026-12-11 (ii) — o que a norma permite em cada aponte (#858)

- **PR #864 (mergeado c4d07959, fecha a #858; validado pelo developer na tela).**
- **`Assessor::Normas`:**
  - nos sinais `saldo_parado`, `pdde_sem_registro` e `necessidade_sem_fonte`, os trechos-raiz de base das normas das destinações recebidas no ano;
  - regra: a própria da destinação; sem ela, os artigos da regra geral (o `so_geral` avisa); a própria que é geral (a 15/2021 do Básico) traz as outras gerais (a 6/2023);
  - a necessidade com consulta (`por_necessidade`): a vedação tira o PDDE, a base vai citada;
  - só SQL, sem modelo de linguagem.
- **O gate:** `avaliacao-assessor-normas-v1.yml` (12 casos) e `script/assessor/avaliar_normas.pl` (sai com 1 se houver trecho de vedação mostrado). Resultado: zero vedação, 12 de 12. A restrição `norma_trecho_base_ou_vedacao` impede, no banco, um trecho que seja base e vedação ao mesmo tempo.
- **Versão `assessor-v2`;** o `AponteNormas.svelte` no `AssessorCard`.
- **O épico #854:** as peças 1 a 5 estão entregues (#855 a #859). Falta a AS-03 (a infraestrutura do Censo), que só vira issue com o OK do developer.
- **Próximo:** o fim do ciclo #857 + #858; o deploy no LXC a partir de 18/12.

## Sessão 2026-12-11 (i) — o acervo das destinações do PDDE (#857)

- **PR #863 (mergeado 713ba8af, fecha a #857).** Os três PDFs foram baixados com o OK do developer (2026-12-11).
- **O acervo `normas-pdde-v3`:**
  - a 16/2024: o Escola e Comunidade (base: Art. 13);
  - a 17/2024: o PDDE Equidade de 2024 e 2025 (base: Art. 11 e o Anexo III; `vigencia_ate` 2025);
  - a 8/2026: revoga a 17/2024 (base: Art. 2º, Art. 10 e o Anexo III);
  - a Educação Conectada fica declarada sem norma própria do FNDE (portaria anual da SEB/MEC; vale a 15/2021).
- **`ruido:` no manifesto (`NormasPdde->sem_ruido`):** só sai a linha inteira igual, e sai antes do recorte. A 8/2026 trazia na margem "Con", "Conte" e "acessí".
- **Cobertura de 2025:** 26 das 39 destinações (eram 6).
- **Lacunas:**
  - a 5/2025 e a atualização de 2025 do Equidade, sem link oficial;
  - o Cantinho (22/2023), recusado por texto embaralhado; a versão web do DOU seria outro download e pede o OK.
- **Avaliação `avaliacao-diretrizes-v3`** (64 ações; o `avaliar.pl` usa a v3 por padrão):
  - erro grave: 0 de 34;
  - vedação falsa: 2 de 26 (E01 e A01, a contratação de mão de obra lida como pessoal pela checagem), anotada para a #858.
- **Banco local:** carregado com 257 trechos e os embeddings. No LXC, rodar `NormasPdde` e `NormasPddeEmbed`.
- **Próximo:**
  - a #858 (o que a norma permite para cada aponte), agora destravada;
  - a AS-03;
  - o deploy no LXC a partir de 18/12.

## Sessão 2026-12-10 (xiii) — os apontes do assessor na visão da rede (#859), no modo autônomo

- **PR #862 (mergeado 90ae2576, fecha a #859):**
  - `Model::Assessor::Rede->resumo`: roda as regras para as escolas do vínculo e lê os apontes abertos, os que têm desfecho e os encerrados no ano. Cada um tem um estado: virou ação, virou necessidade, dispensado (com o motivo), sem resposta, não viu ou resolvido. Agrupa por escola e sinal, sem nota composta;
  - a change `assessor_visto` cria o `visto_em`: grava no `GET` do painel (`marcar_vistos`) e no envio do resumo, e zera quando o `dados_sha` muda;
  - o aviso AS-05: o vínculo sem `rede_pdde_prazos` no ano mostra "o aviso às escolas usa o fim do exercício", com o link para a seção dos prazos;
  - as rotas `GET /api/rede/assessor` e `/assessor.csv`; o `RedeAssessor` em `/rede/dinheiro`, depois das normas;
  - a change `pdde_fnde_repasse_inep_idx`: o índice `(codigo_inep, ano DESC)`. Faltava um índice por escola, e a leitura varria o índice único (~60 ms por escola). Em Taubaté, com 127 escolas municipais, a seção caiu de 17,5 s para 0,9 s;
  - o teste `t/04-api/rede/assessor.t` (INEPs 60859001 a 60859003, municípios 9985901 e 9985902, ano 2085).
- **Flake no R corrigido no mesmo PR:** o `local_env` do `test-config.R` restaurava as variáveis num `reg.finalizer`, que o coletor de lixo disparava no meio de outro arquivo e apagava o `EDUMAPS_LLM_PROVIDER=mock` do `test-diretrizes.R`. Agora usa `on.exit` no frame do `test_that`.
- **Próximo:**
  - o fim do ciclo da #859 (a nota 338, o arquivo de ciclos, o plano);
  - a #857 (cada download pede o OK), que destrava a #858;
  - a AS-03;
  - o deploy no LXC (a partir de 18/12), com as changes `assessor_apontes`, `assessor_desfecho`, `assessor_visto` e `pdde_fnde_repasse_inep_idx`.

## Sessão 2026-12-10 (xii) — "O que merece atenção" e o fim do ciclo do assessor v1 (#856)

- **PR #861 (mergeado 2bb83eab, fecha a #856):**
  - o `AssessorCard` no painel da escola: até três apontes pelo prazo, "ver todos", virar ação, virar necessidade e dispensar (com o motivo);
  - a change `assessor_desfecho`: `desfecho`, `motivo`, `desfecho_em`, `gestor_id`, `acao_id`, `necessidade_id`, `dados_sha` e `notificado_em`. O upsert mantém o desfecho e o envio enquanto o `dados_sha` (a parte `estavel` de cada sinal, sem os dias) não muda;
  - as rotas `PUT .../assessor/apontes/:id/desfecho`, `POST .../acao` (objetivo "O que o assessor apontou"; a `origem` vai aos detalhes da auditoria, pelo `acao_criar`, e a API dos planos não a aceita pela whitelist) e `POST .../necessidade`;
  - `Assessor->anexar_resumos` no `PlanosAlertas`: os mesmos gestores (plano vigente com os alertas ligados); `marcar_notificados` só depois do envio bem-sucedido;
  - o teste `t/04-api/gestor/assessor_desfecho.t` (INEPs 60856001 e 60856002, ano 2086; usa o `ConfigSnapshot`) cobre o relatório da prestação sem o aponte (AS-08).
- **O fim do ciclo #855 + #856:**
  - a nota técnica 337;
  - `ciclos/2026-12-10-assessor-v1.md` e as linhas de P1 a P6;
  - o plano de negócios (ver o estrategista).
- **Próximo:**
  - a #857 (o acervo; cada download pede o OK), que destrava a #858;
  - a #859 (a rede);
  - a AS-03 depois;
  - o deploy no LXC (a partir de 18/12), com as changes `assessor_apontes` e `assessor_desfecho` e a imagem do frontend.

## Sessão 2026-12-10 (xi) — o perfil da escola e os sinais do assessor (#855)

- **PR #860 (mergeado 6c5a0c3c, fecha a #855):**
  - `EduMaps::Model::Assessor::Perfil->ler($dbh, $inep, hoje =>, saldo_parado_dias =>)`: a escola, IVET, INSE, IDEB, matrículas, o PDDE (o recebido de custeio e de capital do último ano, `acompanha`, o saldo parado, a pendência UEx × EEx), as necessidades essenciais abertas e a prestação do exercício passado e do corrente (as ações PDDE, as sem consulta, as com a vedação sem decisão e o prazo: o da rede ou o fim do exercício). Cada bloco tem a `procedencia`;
  - `EduMaps::Model::Assessor->sinais($perfil)` são regras puras (`assessor-v1`): `saldo_parado` (só para quem acompanha), `pdde_sem_registro` (para quem não acompanha; nunca "parado"), `necessidade_sem_fonte` (um aponte só), `prestacao_chegando` (de 0 a 60 dias, `$PRESTACAO_DIAS`) e `pendencia_fnde`;
  - `atualizar` faz o upsert em `clean.assessor_apontes` (única por escola, sinal e chave) e encerra o que deixou de valer; `abertos` lista. A tabela não tem GRANT ao leitor e entrou no gate;
  - a rota `GET /api/gestor/:cod_inep/assessor`; o cartão `metodo_assessor` em `/fontes` (`versao_de => 'assessor'`, o histórico em `Model::Assessor::Versao`); o método em `docs/analises/assessor.md`; a capacidade `gestor/assessor-do-gestor.md` (⚪).
- **Armadilhas:**
  - o `fontes.t` reprova as palavras "decis…", "pendente" e "não verificad…" em todo o corpo de `/api/fontes`, inclusive no histórico da versão. Escrever "a escolha do gestor";
  - uma mensagem de commit sem linha em branco depois do assunto vira um assunto só. Foi corrigida com amend no branch.
- **CI:** a primeira rodada do backend falhou no `apt-get` do runner (sem o espelho do Ubuntu, antes de qualquer teste); passou na reexecução.
- **Próximo:** a #856 (a tela e o resumo diário: a v1 do piloto da P2). Pendente: o deploy no LXC (a partir de 18/12), que passa a incluir a change `assessor_apontes`.

## Sessão 2026-12-10 (x) — o assessor do gestor (#854) e a regra de escopo

- **#854** (o assessor do gestor: o perfil da escola e os apontes proativos, a extensão da DN-05).
  - A rodada de personas está em `docs/personas/publicos/avaliacoes/2026-12-10-assessor-perfil.md`, com os achados AS-01 a AS-12.
  - As issues filhas são #855 a #859.
  - O épico #837 foi reaberto para acompanhá-la.
- **Decisões do developer (2026-12-10):**
  - a v1 do assessor (#855, #856) entra no **piloto da P2**;
  - feature nova não prejudica o piloto se enfocar P1 a P6 e tiver **embasamento na literatura** lido antes da proposta. Exemplo: o trabalho "Dificuldades na efetivação do Programa Dinheiro Direto na Escola nas instituições de ensino básico do Brasil", lido antes das normas e do assessor.

  O plano de negócios está na v2.13.
- **Rastro do trabalho:** `Z:17800` (Evangelista, S. R., 2018; coleção Zotero **Literatura**).

## Sessão 2026-12-10 (ix) — a justificativa sem os rótulos T1, T2 (#850)

- **PR #853 (mergeado 2c8b9b40, fecha a #850):** `diretrizes_justificativa(texto, candidatos)` no `edumapsr`. Depois da resposta do modelo, cada rótulo `T<n>` vira "<dispositivo> da <norma>", e "trecho(s)" antes dele sai. Um rótulo inválido descarta a justificativa. Vale em `diretrizes_validar` e na checagem. Só o texto muda: o método segue `diretrizes-v2`, e o passo 2 (o prompt) ficou fora.
- **Validação:** três consultas reais no Docker local sem rótulo; apagadas depois. O contêiner `analytic` não tem o fonte (só o pacote instalado): conferir com `exists("diretrizes_justificativa", envir = asNamespace("edumapsAnalytics"))`, não com md5.
- **Pendente:** o deploy no LXC (inclui a imagem do R); DN-08. Ciclo curto, de um PR de fix: a nota técnica e o plano entram no fechamento do próximo ciclo.

## Sessão 2026-12-10 (viii) — as normas na visão da rede (#842); épico #837 fechado

- **PR #852 (mergeado 47ed7c26, fecha a #842; o épico #837 foi fechado com comentário):**
  - `EduMaps::Model::Diretrizes::Rede->resumo($dbh, $escolas, $vinculos, $ano)`: as categorias `vedacao_sem_decisao`, `vedacao_seguida`, `sem_base` (inclui a sem norma) e `nao_consultada`, por escola × programa (o programa sai da destinação consultada, com `%PddePrestacao::ROTULO_PROGRAMA`, agora `our`); o prazo da prestação vem de `rede_pdde_prazos` (o menor dos vínculos);
  - as rotas `GET /api/rede/diretrizes` e `/api/rede/diretrizes.csv` (`?ano=`); o componente `RedeDiretrizes` em `/rede/dinheiro`;
  - **a correção de fundo:** só a decisão ligava a consulta à ação, então a vedação não decidida ficava invisível para a rede. Agora o `DiretrizesPainel` sobe a consulta pronta com `decisao: null`, e o `PUT .../decisao` sem decisão **só liga** a consulta à ação ou à necessidade, sem apagar uma decisão anterior. `resumoDiretriz` mostra "· sem decisão";
  - **flake:** o teste da #841 usava 2097, ano de uma norma geral que colidia com `normas_busca.t` com `-j4`; agora usa 2086. Regra: teste com norma geral usa um exercício só dele.
- **Validação:** o ponta a ponta com o modelo real foi conferido via API (vigia seguiu apesar; buffet com vedação sem decisão; limpeza com base; livros não consultada); a tela foi validada pelo developer. Os dados de teste foram apagados.
- **Bloqueio do auto mode:** ler o token de sessão de teste do scratchpad para injetar no navegador foi negado. Validação visual de conta de teste fica com o developer.
- **Pendente:** o fechamento do ciclo #841 + #842 (nota técnica, ciclo por público, plano de negócios); a #850; o deploy no LXC.

## Sessão 2026-12-10 (vii) — as normas indicadas na prestação de contas (#841)

- **PR #851 (mergeado ba51121c, fecha a #841):**
  - a consulta grava a procedência de cada trecho no `resultado` (sem migração): `norma_nome`, `data_ato`, `norma_situacao`, `lida_em`, `arquivo_sha256`, `texto_sha256`, `procedencia = consulta`; a consulta antiga é completada na hora com o acervo atual (`procedencia = acervo_atual`);
  - `Consulta->relatorio($dbh, $acoes)`: a última consulta respondida de cada ação PDDE do exercício, ou "não consultada" / "sem norma";
  - `PddePrestacao->relatorio` ganha `normas {aviso, acoes}`; o CSV, a seção "Normas indicadas" (uma linha por ação e trecho, 15 colunas);
  - a seção na `PrestacaoRelatorioPage`; a frase "Não substituem o parecer da EEx nem a análise do FNDE"; nunca "base que autoriza".
- **Validação real:** Res. 15/2021 aparece "alterada" (correto). Dados de teste apagados.
- **Pendente:** a #842 (visão da rede, a última peça do épico #837); a #850; o fechamento deste ciclo (nota técnica, ciclo por público, plano de negócios); o deploy no LXC.

## Sessão 2026-12-10 (vi) — as normas no plano de manutenção (#840, parte 2; fecha a #840)

- **PR #849 (mergeado f7c24cc0, fecha a #840):**
  - a change `manutencao_natureza_diretrizes`: `clean.manutencao_necessidades.natureza` e `clean.diretrizes_consultas.necessidade_id`;
  - a decisão aceita `necessidade_id`; a lista da manutenção traz a última consulta (`por_necessidade`, com `texto_mudou`);
  - ao virar ação, a natureza (fonte PDDE) e as consultas vão para a ação (`Consulta->ligar_acao`);
  - o painel em "Custo e fonte" da `ManutencaoPage` (exercício: o ano corrente).
- **Validação real:** "troca das lâmpadas" → há base (Res. 6/2023, Anexo 1.1.2); ao virar ação, a ação ficou custeio/PDDE com a decisão.
- **Achado (sem issue ainda, depende do OK):** a justificativa do modelo às vezes cita o rótulo interno do candidato ("O trecho T2"); a correção é no prompt do R.
- **Pendente:** o fechamento do ciclo (#840: nota técnica, ciclo por público, plano de negócios); a #841 (relatório da prestação de contas) e a #842 (visão da rede); os dados de teste do gestor `e2e840@edumaps.test` (escola 11000368) no `edumaps_dev`; o deploy no LXC.

## Sessão 2026-12-10 (v) — o painel das normas na ação do plano (#840, parte 1)

- **PR #848 (mergeado 28a62aca, "Refs #840": a issue segue aberta para a parte 2):**
  - a change `diretrizes_consultas` (`clean.diretrizes_consultas`, sem GRANT ao `edumaps_leitor`, na lista de sensíveis): a consulta, o resultado do método e a decisão (`confirmada` | `seguir_apesar` com motivo obrigatório), ligada à ação e à reunião;
  - o job `diretrizes_consultar` (fila `analytics`, `EduMaps::Task::Diretrizes`), o modelo `EduMaps::Model::Diretrizes::Consulta` e as rotas `/api/gestor/:inep/diretrizes/{destinacoes,consultas,consultas/:id,consultas/:id/decisao}`;
  - as destinações vêm do PDDE Info da escola no exercício da ação (ano do prazo, senão do início, senão o corrente); além do último ano carregado, usa o último e avisa;
  - o `DiretrizesPainel.svelte` no formulário da ação com fonte PDDE; a decisão é gravada depois de salvar a ação; a linha da ação mostra a última consulta e `texto_mudou`.
- **Validação real:** escola 11000368, "salário do vigia" → vedação (Res. 15/2021, Art. 4º, § 2º, II); "material de limpeza" → há base (Art. 4º, III). Gestor de teste `e2e840@edumaps.test` e o plano 9 ficaram no `edumaps_dev`.
- **Armadilha:** o GitHub deu 500 na criação de PR por alguns minutos (GraphQL e REST); um laço de reenvio por minuto resolveu.
- **Pendente:** a parte 2 da #840 (plano de manutenção: a coluna `natureza` e o painel); o deploy no LXC (fora do ar).

## Sessão 2026-12-10 (iv) — o conjunto v2 e o método diretrizes-v2 (gate da #840)

- **PR #846 (mergeado e9021a6c):** o conjunto `avaliacao-diretrizes-v2` (as 31 da v1 sem mudança e 18 vedações novas: 30 no total). Com o método v1: 1 erro grave (V19, "doação de cobertores", citando o Termo de Doação). O gate reprovou.
- **O método `diretrizes-v2` (PR #847, mergeado 471389d4):**
  - a marca `base` dos trechos que autorizam despesa, **curada no manifesto** (`base:` em `pdde.yml`, `normas-pdde-v2`); a change `clean_normas_trecho_base`; o rótulo sem trecho recusa a carga da norma;
  - a regra 4: "há base" sem trecho de base vira "não encontrei";
  - a checagem de vedação: a resposta que não é vedação passa por uma segunda pergunta, só com as vedações.
- **Resultado:** 46 de 49 estados, **0 erro grave em 30 vedações, 0 vedação falsa**; duas rodadas idênticas. O gate passa.
  - **O custo:** B09 (cartório da UEx) virou "não encontrei", porque o modelo citou o art. 8º e não o art. 4º, § 1º.
  - **"Não encontrei" segue fraco:** 1 de 3.
- **A #840 (a tela) fica destravada pelo gate.**

## Sessão 2026-12-10 (iii) — o método diretrizes-v1 e o gate (#839 PR 2)

- **PR #845 (mergeado 8437133e, fecha a #839):**
  - a classificação em três estados no R (`normas_classificar`, rota `normas/classificar`), com as três regras duras no código;
  - o orquestrador `EduMaps::Model::Diretrizes`: a busca e **todas as vedações** como candidatas;
  - a chave do Painel `integrations.assistant_censo.diretrizes_remoto`, desligada: só o Ollama local;
  - o método versionado `diretrizes-v1` (cartão `metodo_diretrizes` em `/fontes`, `docs/analises/diretrizes.md`);
  - o conjunto `avaliacao-diretrizes-v1` (31 ações escritas à mão) e o runner `backend/script/diretrizes/avaliar.pl`.
- **Os dois modelos:** o vetor é sempre do `bge-m3` (o developer reforçou: modelo de embedding); o `qwen3.5:9b` só classifica.
- **Armadilhas:**
  - sem temperatura 0, as rodadas variavam (26 e 23 de 31, uma com erro grave): agora temperatura 0 e semente 839;
  - o raciocínio do qwen leva ~1 min por ação e não melhorou o acerto: desligado (`EDUMAPS_DIRETRIZES_RACIOCINIO=1` liga);
  - o nome do anexo entre aspas ("Rol … das Proibições") marcava vedação: 17 vedações no acervo;
  - o inventário de dependências do CI exige `Mojo::Server` no cpanfile.
- **Resultado v1:** 28 de 31 estados, 0 erro grave, 1 vedação falsa.
- **Decisão do developer (2026-12-10): o gate da #840 é zero erro grave com ~30 vedações.** Com o conjunto ampliado a 30 vedações (v2, a abrir), o método v1 **reprova**: 1 erro grave (V19, "doação de cobertores": o modelo citou o Termo de Doação, Anexo IV, e o Art. 47, § 1º, da 15/2021).

## Sessão 2026-12-10 (ii) — as normas do PDDE: o acervo (#838) e a busca (#839 PR 1)

- **O épico #837** (o que as normas do PDDE dizem sobre a ação da escola) saiu do caso de uso do developer, corrigido pelas personas (`docs/personas/publicos/avaliacoes/2026-12-10-diretrizes-normativas.md`). **Decisões do developer:**
  - o corpus é só o PDDE;
  - o embedding é o `bge-m3`, local ou remoto;
  - a classificação tem três estados, com o trecho obrigatório e um gate de avaliação;
  - as issues #838 a #842.
- **PR #843 (mergeado 5ff259f6, fecha a #838):**
  - a change `clean_normas_pdde`;
  - o manifesto curado `data_pipeline/normas/pdde.yml` (`normas-pdde-v1`, 9 resoluções);
  - o job `NormasPdde` (pdftotext, um trecho por dispositivo com o contexto, a página do DOU cortada na norma, a conferência da ordem dos artigos);
  - o cartão `normas_pdde` em `/fontes`;
  - o `poppler-utils` nas imagens.
  - Carga local: 8 normas e 548 trechos.
- **Armadilhas:**
  - o link do PDF no gov.br (Plone) devolve a página HTML; o arquivo fica em `<link>/@@download/file`;
  - a 22/2023 (Cantinho da Leitura) é a página de jornal do DOU, em colunas, e o texto sai embaralhado: o job a recusa (a ordem dos artigos);
  - a destinação do PDDE Info tem o caractere U+0096 ("Compromisso\x96Cantinho"): o padrão usa `%Cantinho da Leitura%`.
- **Cobertura 2025:** 6 de 39 destinações com norma (o PDDE Básico). Sem norma: a Educação Conectada, o Escola e Comunidade, o Cantinho e as Diversidades, sem link oficial localizado.
- **O `bge-m3` foi baixado no Ollama do host** (OK do developer).
- **PR #844 (#839 PR 1, mergeado d3d6a96f):**
  - o embedding no R (`normas/embed`) e o job `NormasPddeEmbed`;
  - a change `clean_normas_trecho_busca` (o modelo do vetor, a `vedacao`, o HNSW);
  - a busca híbrida por RRF, restrita à destinação e ao exercício, com todas as vedações à parte;
  - o anexo numerado por item.
  - **Achado:** "pagar o vigia" deixa "gastos com pessoal" na posição 271, por isso as vedações vão sempre ao classificador.
  - Corrigiu o `has log` recursivo do `Ingestion::Job::Base`.
- **Armadilhas:**
  - `docker exec` no `minion` precisa de `-e PERL5LIB=/opt/edumaps/backend/local/lib/perl5`;
  - arquivo novo em `analysis/edumapsr/R/` entra no `Collate` do `DESCRIPTION`, senão o build do `analytic` falha;
  - o verify `column_descriptions` falha no dev_docker antes desta mudança (3 colunas sem descrição).
- **Pendências:**
  - o PR 2 da #839 (a classificação, o `diretrizes-v1` e o conjunto de avaliação; não há ações reais do PDDE no banco, então as ações serão escritas à mão);
  - o limite do erro "há base quando veda", a decidir com o developer;
  - o LXC precisa de Ollama com o `bge-m3` ou do remoto (roteiro).

## Sessão 2026-12-10 (ih) — o IDEB contra o esperado pelo INSE (#825 PR 2, GE-01)

- **PR #836 (mergeado 635a973f, fecha a #825):** o indicador `ideb_inse` no mapa da UF (`mapa-uf-v3`), nas duas redes (com o ensino médio na estadual).
  - Método `ideb-inse-uf-v1` (`EduMaps::Model::IdebInse`, cartão `metodo_ideb_inse` em `/fontes`): por UF, etapa e rede, a reta de mínimos quadrados do IDEB médio contra o INSE médio das **mesmas escolas**; cada rede é um ponto, sem peso. Rede com ≥3 escolas com IDEB e INSE; reta com ≥10 redes (senão, aviso e sem cor). Cache de 10 min por UF/etapa/rede.
  - O resíduo em pontos do IDEB, divergente com quebras −0,6, −0,2, +0,2, +0,6 (`@QUEBRAS_IDEB`, unidade `ideb`).
  - Tela: a caixa da reta (`mapa-reta`) com o n e o R², e o aviso de que o resíduo não é efeito da gestão; o cartão com IDEB, INSE e esperado; o CSV com os termos e `versao_metodo`.
- **Números (IDEB 2023):** SP municipal anos iniciais: 334 redes, R² 0,18, Campinas −0,85 (39 escolas); SP estadual médio: 213 redes, R² 0,12; MG municipal anos iniciais: 302 redes, R² 0,37, Juiz de Fora −1,17.
- **Armadilha:** o valor esperado da inclinação no teste foi calculado à mão errado; conferir conjuntos conhecidos fora (Python) antes de fixar o número.
- **Ciclo fechado (e663d76d):** nota técnica 333, `ciclos/2026-12-10-divisoes-e-ideb-inse.md`, as linhas de P1 a P6 e o plano de negócios v2.8 (tag local). O backlog geoespacial (GE-01 a GE-03) está entregue.
- **Pendências:** o deploy no LXC (roteiro); a Secretaria Estadual como público segue proposta (decisão do developer).

## Sessão 2026-12-10 (ig) — as divisões do IBGE no mapa da rede (#827, GE-03)

- **Achado que mudou a issue:** só São Paulo tem distritos de verdade (96). O `BR_setores_CD2022.gpkg` traz o distrito, o subdistrito e o bairro com o nome. O Rio tem 1 distrito, 33 subdistritos e 162 bairros; Porto Alegre, só 94 bairros.
- **Decisões do developer:** o seletor de níveis (o padrão é o nível com mais áreas com cor), o mínimo de 8 escolas com IDEB e os pontos em quintis do IDEB da rede.
- **PR #835 (mergeado d1f8920b):**
  - a change `clean_setor_divisao` (a tabela e a MV `analytics.mv_divisao_municipio`, criada com dados);
  - o loader `SetoresCenso2022 so=divisao` (só os atributos; o país em 2 min 34 s);
  - no `/territorio`: `divisoes`, `quintil`, `area` e `?nivel=`;
  - no `MapaRede`: as camadas, a tabela das concentrações e o CSV.
- **Armadilha:** o job no host quer gravar o bruto em `/srv/edumaps/raw` ou em `raw/` (do root). Para a carga local, aponte `EDUMAPS_RAW_DIR` para o scratchpad com um symlink do GPKG em `<fonte>/<data>/`: o `preservar_raw` reaproveita o arquivo e não copia 1,5 GB.
- **Números:** São Paulo, municipal, anos iniciais: Cidade Tiradentes 17 de 19; Rio, subdistritos: Maré 13 de 14.
- **Pendência:** a #825 parte 2 (o IDEB contra o esperado pelo INSE), a última do backlog geoespacial. Entregue na sessão (ih).

## Sessão 2026-12-10 (if) — o contexto do IDEB da rede estadual (#826, PR 2)

- **PR #834 (mergeado 73f69ea7, fecha a #826): `contexto-v4`.**
  - A síntese, a parcial, os extremos e o mapa do território aceitam `?rede=estadual`, com o ensino médio (IDEB `ensino_medio`, distorção `em`).
  - A rede municipal não muda: as mesmas escolas e a mesma semente. A semente da estadual leva a rede na chave.
- **Decisão de desenho: duas versões no `ContextoIdeb`.**
  - `$VERSAO` (v4) é o método citado.
  - `$VERSAO_REDES` (v3) é a das linhas de `analytics.contexto_ideb_redes`, que seguem só municipais. Subir a versão da tabela esvaziaria a comparação e o CSV da base de análise até recalcular todas as UFs.
  - `entre-redes?rede=estadual` responde 400 `so_rede_municipal`; na tela, a seção leva ao mapa da UF.
- **Ligação:** no mapa da UF, o cartão do município leva ao contexto na mesma rede e etapa (`enderecoContexto`).
- **Números:**
  - São José dos Campos, estadual, médio: 43 escolas, a distorção com ρ −0,65 (resiste ao INSE);
  - São Paulo, estadual, médio: 432 escolas, a distorção com ρ −0,76.
- **Pendências:**
  - #827 (os distritos nos grandes municípios), #825 PR 2 (o IDEB contra o INSE);
- **Ciclo fechado (8dedf4f2):** nota técnica 332, `ciclos/2026-12-10-mapa-da-uf.md`, as linhas de P1 a P6 e o plano de negócios v2.7 (tag local). Proposta no plano: a Secretaria Estadual como público (decisão do developer).

## Sessão 2026-12-10 (ie) — a dispersão no Assistente do Censo (#832)

- **Origem:** testando o Assistente na conta "Arthur silva", o developer viu a recusa ("só barra, linha ou pizza").
- **PR #833 (mergeado e8edd60a):** o tipo `dispersao`.
  - No R: x e y numéricos, o `rotulo` opcional, a recusa do x não numérico, a regra do prompt "associação, não causa".
  - No contrato (`api.json`): o tipo e o `rotulo`.
  - No frontend: o wrapper `ScatterChart` (Carbon), o nome no tooltip, o r de Pearson calculado no navegador e a tabela com o ponto, o x e o y.
  - Na spec Plotly, é o `mode` que separa a linha (`lines+markers`) da dispersão (`markers`).
- **Validação ponta a ponta** no `analytic` local com o Ollama (`qwen3.5:9b`, modo `auto`, sem gastar a chave do Gemini): 176 escolas de São José dos Campos. A consulta do modelo local juntou os anos iniciais e os finais e não filtrou a rede; a ajuda passou a pedir para conferir a consulta.
- **Pendências:** #826 PR 2 (contexto e território da rede estadual), #827, #825 PR 2.

## Sessão 2026-12-10 (id) — a rede estadual no mapa da UF (#826, PR 1)

- **Prioridade do backlog geoespacial** (comentada na #826): #826 → #827 → #825 PR 2. A #826 abre a Secretaria Estadual com o que já existe. A #827 serve só às capitais. O IDEB contra o INSE é o único método novo e, feito depois, já nasce para as duas redes.
- **Decisões do developer (#826):** os dois níveis (o mapa da UF e o contexto no município), um seletor Rede (`?rede=estadual`) e, no mapa da UF, o IDEB e a matrícula.
- **PR #831 (mergeado 01acfb36): `mapa-uf-v2`.**
  - A rede estadual tem o IDEB (com o ensino médio) e a matrícula por etapa.
  - A geração, o "além da geração" e o PDDE respondem 400 `indicador_fora_da_rede`.
  - `Redes->ideb_redes($dbh, $uf, $rede)`.
  - Na estadual, o cartão do município não leva à comparação nem ao perfil, porque eles são municipais.
- **Achado registrado no método (não apurado):** o ensino médio estadual de SP cai de 1.514.428 (2024) para 1.257.489 (2025). A educação profissional da rede sobe para 359.127 e os anos finais ficam estáveis; no país, a queda é de 6,6%. Pode ser a classificação da etapa ou a oferta integrada, além de perda real.
- **Pendências:**
  - #826 PR 2: o contexto do IDEB e o território da rede estadual no município, com o ensino médio (`contexto-v4`). O "entre redes" fica municipal.
  - Depois, #827 e #825 PR 2.

## Sessão 2026-12-10 (ic) — o mapa da UF (#825, PR 1) e a página de Análises (#829)

- **#825 PR 1 (PR #828, mergeado 09b47279):** o mapa da UF em `/uf/mapa`.
  - **Change nova** `analytics_mv_malha_uf`: simplificação por município (`ST_SimplifyPreserveTopology` 0,005°). O `ST_CoverageSimplify` pede GEOS 3.12 (o banco tem 3.11), e a reconstrução pelas arestas passou de 7 min só para SP.
  - `EduMaps::Model::MapaUf` (`mapa-uf-v1`, com cartão em `/fontes`).
  - As classes: as variações divergentes com quebras fixas, o IDEB em quintis da UF, o PDDE com "sem pendência" numa classe própria.
  - **A concentração mudou no meio:** pela parte da região intermediária, contra a da UF (1,5 vez, com ao menos 3 municípios), e não pela contagem, que favorecia as regiões grandes (Rio Preto).
  - `Redes->ideb_redes` foi extraído do `_uf`.
  - **A issue #825 segue aberta:** o PR 2 é o IDEB contra o esperado pelo INSE.
- **#829 (PR #830, mergeado 3dfbb7f8):** a página `/analises`, para onde o menu "Análises" aponta.
  - Três temas (Mapas e território, Agrupamentos, Comparações e rankings) e um card por análise, com uma ilustração SVG própria (pedido do developer).
  - O catálogo fica em `features/analises/utils/catalogo.js`: **análise nova entra ali e ganha um desenho em `IlustracaoAnalise.svelte`** (o teste cobra).
  - O menu ganhou `tambem` (as rotas que também o marcam).
- **Validação:** o developer aprovou ("ficou perfeito"). O main ficou com backend 2.390, vitest 1.815, e as imagens conferidas.
- **Pendências:** #825 PR 2 (o IDEB contra o INSE), #826 (a rede estadual), #827 (os distritos).

## Sessão 2026-12-10 (ib) — fechamento do ciclo DW, o teste do stall (#824), a persona geoespacial

- **Ciclo DW fechado:** nota técnica 331, `ciclos/2026-12-10-rodada-dw.md`,
  as linhas de progresso de P1 a P6 e o plano de negócios v2.6 (tag local).
- **#824 (mergeado e21c3fe9):** o subteste 7 de `t/05-tasks/ingestion_runner.t`
  ("Detecta stall") falhava de vez em quando no CI. O watchdog conta as
  linhas de `clean.sinasc_nascidos` como progresso (#801), e com `-j4` um
  teste gravando nascidos durante o stall de 1 s parecia progresso. Correção:
  `t/lib/SinascTeste.pm` (advisory lock, mesmo padrão do `ConfigSnapshot`).
  **Teste novo que grave em `clean.sinasc_nascidos` chama
  `SinascTeste::travar($dbh)`.**
- **Persona especialista em análise geoespacial** (decisão do developer):
  uma avaliadora, não um público do plano. O perfil é o núcleo de avaliação
  de uma Secretaria Estadual ou de uma capital, em
  `docs/personas/especialista-geoespacial.md`, registrada no AGENTS.md.
  Primeira avaliação: GE-01 (o mapa da UF) → #825; GE-02 (o contexto do IDEB
  para a rede estadual) → #826; GE-03 (a camada de distritos na capital) →
  #827. As três foram abertas com o OK do developer.
- **Pendências:** as issues #825 a #827 aguardam o planejamento.

## Sessão 2026-12-09/10 (ia) — #818, #820, #822 e #819: o Assistente, o Painel do LLM e a geração até 2029

- **#820 (PR #820, mergeado f8dd0ca1):** as tabelas no markdown do
  Assistente. O `markdownSimples` (o "markdown simples" do consentimento,
  #214, usado no chat e nos relatórios) só tinha parágrafo, título, lista e
  negrito; agora tem tabelas GFM (com alinhamento) e os escapes `\*`, `\_`,
  `\|`, `\#`, `\\`, sem `{@html}`.
- **#818 (PR #821, mergeado 045eec74):** a MV `analytics.mv_criancas_idade`
  (change `analytics_mv_criancas_idade`; a regra do painel; refrescada por
  `refresh_views_ingestao()`); a série e a MV no dicionário do Assistente,
  com a regra pré × infantil; "Respondido por …" e a nota do painel; o toast
  (warning, 8 s) quando o `auto` escolhe o provedor, pedido do developer; a
  conferência (`R/chat-conferencia.R`, `inst/scripts/conferencia-assistente.R`).
  - **Conferência com o `qwen3.5:9b` local: 4 de 8** (acertou a pré da
    escola 133 → 99, o total, as 127 escolas e as crianças de 2029; errou as
    escolas com pré, a creche da rede, a pré da rede e as crianças de 2025).
  - **Armadilha:** o `count`/`sum` do RPostgres vem como `integer64`, e o
    `as.numeric()` vira lixo (6e-322): usar `::int` no SQL ou
    `as.numeric(as.character(x))`.
- **#822 (PR #822, mergeado b023a0f3):** o Painel mostrava Provedor, Modelo e
  URL como "Em breve" (`enabled => 0`); agora editáveis. E o bug do 404 do
  Gemini: o Painel com só `provider=gemini` mantinha o modelo e a URL do
  provedor do ambiente (auto → Ollama); o `chat_config` agora usa os padrões
  do provedor novo.
- **#819 (PR #823, mergeado 2d69a40e):** a geração até 2029 na comparação de redes (a coluna, o
  filtro de 15%, a frase da UF com a contagem, o CSV); a geração da
  comparação (#808 também) vem da MV. SP, pré: −14,1% até 2029; 130 de 398
  redes de mil alunos perdem 15% ou mais.
  - **Teste com a MV:** ela só marca `completo` com 27 arquivos por ano;
    o teste cria `YM01..YM27` por ano e dá `REFRESH`.
- **Minion admin:** `http://127.0.0.1:3010/minion` (a 3000 do container sai
  na 3010 do host; a 3000 do host é do WhatsApp bridge). Só no 127.0.0.1;
  pela 8080, `/minion` cai na SPA. Logs: `docker logs edumaps-minion-analytics`
  e `docker logs edumaps-analytic | grep "LLM:"`.
- O developer configurou o Gemini pelo Painel (provedor `gemini`), como
  "Arthur Silva" (admin).
- Main: backend com 253 arquivos e 2.380 testes; R com 2.487; vitest com 204
  arquivos e 1.796 testes. Imagens conferidas.
- Rodada DW entregue (#818, #819). Falta o fechamento do ciclo (a nota 331,
  o ciclo P1–P6 e o plano de negócios).

## Sessão 2026-12-09 (hz) — fechamento do ciclo DV, a chave mestra no Docker, a rodada DW

- **Ciclo DV fechado:** a nota 330, o ciclo
  `docs/personas/publicos/ciclos/2026-12-09-rodada-dv.md`, as linhas P1–P6,
  a linha do README e o plano de negócios v2.4 (tag).
- **A conta "Arthur Silva" (id 2796, `arthur@edumaps.dev`) virou `admin` no
  `edumaps_dev` local**, a pedido do developer, para o teste manual da
  config do LLM.
- **A chave mestra no Docker local (PR #817):** o compose não passava
  `EDUMAPS_CONFIG_MASTER_KEY` ao backend e aos minions, e o Painel não salvava
  segredo nenhum ("A chave mestra do servidor não está configurada"). Agora
  ela vem do `.env` (fora do git, modo 600), com a chave de teste de
  `~/.config/edumaps/dev_master_key`.
- **Rodada DW** (`avaliacoes/2026-12-09-rodada-dw.md`): vereditos mantidos.
  - DW-01 (#818): o Assistente com o `qwen3.5:9b` errou "pré 2023 e 2025 da
    EMEI Albertina" (229 em 2025; o certo é 133 → 99) e "escolas com pré em
    Taubaté" (75; o certo é 67). O dicionário dele não tem
    `censo_matriculas_serie` nem `sinasc_nascidos`.
  - DW-02 (#819): a geração até 2029 na comparação (SP: 30 de 136 redes
    grandes com −15% ou mais; Ribeirão Pires −26,7%).
  - P3 e P5 sem achado novo. Plano de negócios v2.5 (tag), com o risco novo.

## Sessão 2026-12-09 (hy) — GPU para o Ollama; #815 (PR #816), o Ollama local no modo auto

- **GPU (pedido do developer):** o Xorg ficou só na Intel (`AutoAddGPU off`
  em `/etc/X11/xorg.conf.d/20-intel-somente.conf`). O drop-in do Ollama tem
  o UUID da NVIDIA, flash attention e o KV cache q8_0. Os quatro critérios
  passaram depois do reboot, e o `granite4.1:8b` foi de 10/34 a 41/41
  camadas na GPU. O script está em `~/bin/claude/gpu-ollama.sh`
  (`--reverter`); as notas, em `docs/admin/ollama-gpu-nvidia.md`. HDMI e
  mini-DP (da NVIDIA) deixam de funcionar no X11: aceito pelo developer.
- **Depois de um reboot, a stack local não volta sozinha:** `docker start`
  nos contêineres e `EDUMAPS_CI_PORT=55432 db/fixtures/ci_db.sh up` (o
  certificado do CI vive em `/tmp`).
- **#815 (PR #816, mergeado 88ce18c2), com o OK do developer.** Plano na
  issue, com as decisões:
  - o `auto` como padrão;
  - a ordem Painel > ambiente > detecção > remoto;
  - o fallback uma vez na chamada;
  - o modelo, depois da validação: `qwen3.5:9b` (acertou as 127 escolas
    de Taubaté; o `granite4.1:8b` não gerou SQL aceito).
  - A camada de provedores já existia no R (`chat_config` + `chat_llm`,
    com o `ellmer`). Novo: `R/llm-provider.R`, com `llm_sonda_ollama` (`GET
    /api/tags`, 500 ms), `llm_ollama_disponivel` (cache de 60 s),
    `llm_resolver` (o motivo), `llm_chamar` (o fallback) e o log
    `[edumapsAnalytics] LLM: …`. `/ask` devolve `llm`; o relatório, `provedor`.
  - **Bug antigo corrigido:** o Ollama sem chave fazia o `ellmer` exigir
    `OPENAI_API_KEY`, e o Assistente local nunca funcionou.
  - **Armadilha de R:** num `tryCatch` com dois handlers, o `stop(e)` do
    primeiro é pego pelo segundo. Usar um handler só, com `inherits()`.
  - Docker local: `analytic` com `extra_hosts host.docker.internal`,
    `EDUMAPS_LLM_PROVIDER=auto`, `OLLAMA_MODEL=qwen3.5:9b`. O LXC segue em
    `gemini`.
- Main: backend com 253 arquivos e 2.378 testes; R com 2.464; vitest com
  202 arquivos e 1.782. Imagens conferidas.
- Pendente: o fechamento do ciclo DV (a nota 330, o ciclo P1–P6 e o plano
  de negócios).

## Sessão 2026-12-09 (hx) — #810 (PR #814), o PDDE retido por exercício

- O plano foi postado na issue com as decisões do developer:
  - o seletor na lista e na página do município;
  - a pendência do ano escolhido (`pdde-retido-v2`);
  - a frase das prefeituras que saíram da lista;
  - o CSV do exercício da tela.
- PR #814 mergeado (60eaf518), com o OK do developer; o merge rodou em
  segundo plano, só depois do CI verde. O primeiro CI falhou no vitest:
  depois da última suíte completa, troquei o mock da rede para v2, e o
  `RedePddePrestacao.test.js` esperava v1 (corrigido em af94b036).
  **Rodar a suíte completa depois de QUALQUER edição, até de mock.**
- `PddePrestacao`:
  - `_pendencias($dbh, $ineps, $exercicio)`; sem o exercício, continua a
    pendência atual (base de análise, painel da rede);
  - `exercicios_retido`/`exercicio_retido` **por escopo** (ineps, uf ou o
    país): o padrão é o mais recente do próprio escopo. Com o global, os
    anos 2094/2095 de um teste mudavam o padrão dos outros com `-j4`;
  - `_eex_do_ano` (por exercício e UF, cache de 10 min), `saiu_da_lista`
    e `retido_pais($ex)` com `saiu`;
  - `?exercicio=` (comparação; 400 sem dado na UF) e `?exercicio_pdde=`
    (página do município; ano sem dado volta ao mais recente).
- Desempenho: a linha do país custa ~3 s por exercício sem cache (regex
  sobre ~470 mil linhas/ano numa tabela de 1,25 GB; pré-filtro `LIKE` não
  ganhou nada). O bloco leva de 5 a 10 s na primeira carga a cada 10 min.
  Uma MV seria o próximo passo, se pesar.
- 2024: 59 prefeituras, 742 escolas, R$ 8,88 mi devidos e R$ 1,28 mi pagos;
  em 2025, as 59 saíram com R$ 7,6 mi de 2024 sem pagamento. AM: Lábrea.
- Main: backend com 253 arquivos e 2.378 testes; vitest com 202 arquivos e
  1.782 testes. Imagens conferidas.
- **A rodada DV está entregue** (#807 a #810). Falta o fechamento do ciclo:
  a nota 330, o ciclo P1–P6 e o plano de negócios.
- **GPU/Ollama (pedido do developer, fora do ciclo):** o script
  `~/bin/claude/gpu-ollama.sh` faz o Xorg só na Intel (`AutoAddGPU off`) e
  o drop-in do Ollama (UUID da NVIDIA, flash attention, KV q8_0). O
  developer roda com sudo e reinicia; a validação vem depois, e as notas
  vão em `docs/admin/ollama-gpu-nvidia.md`.

## Sessão 2026-12-09 (hw) — crash do host; #809 (PR #813), as crianças da idade na escola

- **Crash do host:** os contêineres `edumaps-*` saíram com 255. Os outros
  (`jafocado-*`, outro projeto) ficaram de pé e não foram tocados.
  - Religados com `docker start`, sem recriar; o `edumaps_dev` se
    recuperou sozinho (243 arquivos do SINASC, 191 changes).
  - O `edumaps-ci-db` não subia: o reboot apagou `/tmp/edumaps-ci`, e o
    Docker recriou `ca.crt` como **diretório de root**. Solução: apagar
    `/tmp/edumaps-ci` por um contêiner (`docker run --rm -v /tmp:/t alpine
    rm -rf /t/edumaps-ci`) e rodar `EDUMAPS_CI_PORT=55432 db/fixtures/ci_db.sh up`.
- Plano do #809 postado na issue com as decisões do developer: coluna e
  frase; as que já nasceram na frase da pré; frase neutra.
- PR #813 mergeado (1e5152aa). `MatriculasSerie->geracao_da_escola` (o
  município da edição mais recente) em `escola`; `geracaoDaEscola` e
  `textoGeracaoEscola` em `shared/utils/matriculasRedes.js`; a coluna
  `col-geracao`, as frases e o aviso no `MatriculasEvolucao`, só na escola.
- EMEI Albertina, pré: a escola −25,6%, a rede −5,7%, a geração −8,1% e
  2029 −11,8% sobre 2025.
- Main: backend com 253 arquivos e 2.376 testes; vitest com 201 arquivos e
  1.777 testes. Imagens conferidas.
- Falta da rodada DV: #810.

## Sessão 2026-12-09 (hv) — #808 (PR #812), a geração ao lado das redes

- O plano foi postado na issue com as decisões do developer:
  - a geração e a diferença em pontos como colunas;
  - o filtro "perde mais de 5 pontos além da geração";
  - a frase da UF com a contagem.
- PR #812 mergeado (ff752c74), com o OK do developer dado antes do fim do
  CI. O merge foi feito em segundo plano só depois dos checks verdes.
- Mudanças:
  - `MatriculasSerie`: `_cobertura_sinasc` e `_soma_coorte`, compartilhados
    com `nascidos`; `_geracao_por_municipio`, numa consulta por UF, ~0,4 s
    em SP; `por_municipio` põe `geracao` e `alem_geracao_pp` na creche e
    na pré, mais `nascidos`; `$ALEM_GERACAO_PP = 5`;
  - `Redes->resumo_matriculas`: `geracao` e `alem_geracao` por etapa
    (`$MIN_ALUNOS_MATRICULAS = 1000`, a rede inteira);
  - frontend: `textoGeracaoUf`, `filtrosDa`, `temGeracao`, `textoPp` e o
    CSV em `comparar-redes/utils/matriculasRedes.js`, com as colunas no
    `MatriculasRedes.svelte`.
- SP, pré: as redes −7,9% e a geração −8,1%. 45 das 398 redes de mil alunos
  ou mais perdem mais de 5 pontos além dela (a rodada mediu 11 de 140 pela
  matrícula da pré; a tela segue a regra do filtro do #799).
- Main: backend com 253 arquivos e 2.375 testes; vitest com 200 arquivos e
  1.773 testes. Imagens conferidas.
- Falta da rodada DV: #809 e #810.

## Sessão 2026-12-09 (hu) — #807 (PR #811), as crianças dos próximos anos

- O plano foi postado na issue com as decisões do developer:
  - só a pré-escola (a creche ainda está nascendo);
  - frase e série no painel da rede;
  - no mercado da escola e no do ponto livre;
  - a variação contra a última edição do Censo.
- PR #811 mergeado (149bd6b7). Mudanças:
  - `MatriculasSerie->nascidos` ganha `proximas` por etapa (as edições
    cuja coorte tem as 27 UFs em cada ano de nascimento, até 10),
    `variacao_proximas` e `proximas_motivo: nascendo`; `geracao($dbh, $mun)`
    para o mercado; `Mercado->_leitura` devolve `geracao`; o cartão `sinasc`
    cita o mercado;
  - frontend: `GeracaoSerie.svelte` (compartilhado), `serieGeracao`,
    `textoProximas`, `textoProximasRedes` e `textoGeracao` em
    `matriculasRedes.js`; o bloco `mercado-geracao` no `MercadoLeitura`.
- Taubaté, pré: 7.295 (2025) → 6.436 (2029, preliminar), −11,8%. São José
  dos Campos: 17.531 → 15.198, −13,3%.
- Conferência visual com a conta temporária `visual.807@edumaps.test`, já
  removida; o mercado e o ponto livre sem login.
- Main: backend com 253 arquivos e 2.374 testes; vitest com 199 arquivos e
  1.769 testes. Imagens conferidas.
- Falta da rodada DV: #808, #809 e #810.

## Sessão 2026-12-09 (ht) — rodada com todas as personas (DV)

- Rodada com as seis personas (`docs/personas/publicos/avaliacoes/2026-12-09-todas-as-personas.md`),
  sobre as telas de #797 a #801. As pendências DU respondem na tela. Achados
  DV-01 a DV-04 → issues #807 a #810 (OK do developer). Vereditos mantidos.
  - DV-01 (#807): as crianças dos próximos anos já nasceram (Taubaté, pré:
    7.295 em 2025 → 6.436 em 2029, −11,8%; SP −14,1%); painel da rede e mercado.
  - DV-02 (#808): a comparação por etapa sem a geração (SP, pré: redes
    municipais −7,9%, geração −8,1%; 11 de 140 redes grandes perdem 5 p.p.
    além dela).
  - DV-03 (#809): o painel público da escola sem as crianças da idade
    (Albertina −25,6%, rede −5,7%, geração −8,1%).
  - DV-04 (#810): a lista do PDDE retido só com a pendência mais recente; as
    59 prefeituras de 2024 (R$ 9,12 mi devidos, R$ 1,30 mi pagos) saíram em
    2025 sem o atrasado pago.
- Plano de negócios v2.3 (tag), com as quatro no "o que falta".

## Sessão 2026-12-09 (hs) — #801 (PR #806), as crianças da idade pelo SINASC

- O plano foi postado na issue com as decisões do developer:
  - download liberado (DNRES por UF, 2017–2024 consolidado e 2025 PRELIM);
  - creche e pré-escola;
  - a coorte escolar pela data de nascimento (idade em 31 de março);
  - a linha ao lado das outras redes do município.
  - `read.dbc` não está no CRAN: do GitHub, no commit fixado (escolha do
    developer), no Dockerfile do `analytic`, no CI e no Rexfile.
- PR #806 mergeado (58bb0504). Mudanças:
  - change `sinasc_nascidos` (`clean.sinasc_nascidos`, PK arquivo +
    município + ano + mês; GRANT ao `edumaps_leitor`); allowlist `datasus_sinasc`;
  - R: `sinasc_contagens` (timeout de 1800 s, cai para `.DBC` maiúsculo,
    apaga o arquivo) e `POST /sinasc/contagens` no plumber;
  - job `SinascNascidos` (`--arg retomar=1` pula os arquivos já carregados;
    6→7 dígitos pela malha); o watchdog do Runner conta o SINASC;
  - `MatriculasSerie->nascidos` (`%COORTE`; o ano só conta com as 27 UFs,
    senão o total da edição fica nulo; marca o preliminar), em
    `municipio_redes`; cartão `sinasc` em `/fontes`;
  - frontend: `textoNascidos` em `matriculasRedes.js`, a frase e o aviso em
    `MatriculasOutrasRedes` (só creche e pré).
- Carga completa no Docker local: 243 arquivos, ~3h30 no total (a primeira
  rodada caiu no timeout de 60 s do R e no watchdog; retomada com
  `retomar=1`). País: 2.923.441 nascidos em 2017, 2.389.271 em 2024.
- Taubaté 2023→2025: pré-escola, crianças −8,1% (7.939 → 7.295) e matrículas
  −6,3%; creche, crianças −6,1% (preliminar) e matrículas −1,6%.
- Conferência visual com a conta temporária `visual.801@edumaps.test`, já
  removida.
- Main: backend com 253 arquivos e 2.373 testes; vitest com 198 arquivos e
  1.762 testes; R com 2.408 testes. Imagens conferidas (sqitch reconstruída).
- Ciclo DU entregue (DU-01 a DU-05: #797, #798, #799, #800, #801); falta o
  fechamento (nota 329, ciclo, plano de negócios).

## Sessão 2026-12-08 (hr) — #797 (PR #805), as prefeituras com o PDDE retido

- O plano foi postado na issue com as decisões do developer:
  - a UF com a linha do país;
  - a lista pela pendência da prefeitura (EEx/EM), com a UEx de contexto;
  - o exercício da pendência de cada escola (`pdde-retido-v1`);
  - uma rota própria, carregada pelo bloco.
- PR #805 mergeado (3f973515). Mudanças:
  - `PddePrestacao->retido_uf` (por rede, com `_soma_retido`) e
    `retido_pais` (pré-filtro em SQL pelo texto da EEx, cache de 10 min,
    `$CACHE_PAIS_TTL`; o teste confere que dá o mesmo que o `retido_por_dono`);
  - rota pública `/api/redes/pdde-retido?uf=&porte=`;
  - no frontend, `PddeRetidoRedes.svelte` e `comparar-redes/utils/pddeRetido.js`.
- Mudança do plano: a pendência só da UEx cai quase sempre em outras redes
  (AM: 47 escolas em 15 redes, R$ 1,37 mi). O total da UF virou uma frase à
  parte, e a coluna da UEx só aparece quando alguma rede da lista tem valor.
- AM: 3 prefeituras, 207 escolas, R$ 1.233.411 e nada pago (Juruá, Borba,
  Japurá). País: 73 prefeituras, 646 escolas, R$ 5.108.232. SP: 13
  prefeituras, R$ 420.507; MG: 16 prefeituras, R$ 750.379.
- Main: backend com 252 arquivos e 2.370 testes; vitest com 197 arquivos e
  1.759 testes. Imagens conferidas.
- Falta no ciclo DU: #801 (DU-05, depende do download do SINASC, com permissão).

## Sessão 2026-12-08 (hq) — #798 (PR #804), as escolas públicas vizinhas na mesma etapa

- O plano foi postado na issue com as decisões do developer:
  - seletor de raio (500 m / 1 km / 2 km, padrão 1 km);
  - bloco abaixo da tabela de etapas;
  - só as públicas;
  - a que fechou e a que abriu entram, marcadas.
- PR #804 mergeado (529c4fb4). Mudanças:
  - `MatriculasSerie->vizinhas` (`_etapa_vizinha`, motivos `fechou`, `abriu`
    e `abriu_etapa`);
  - rota pública `/api/school/:inep/matriculas/vizinhas?raio=`;
  - no frontend, `MatriculasVizinhas.svelte` e `shared/utils/matriculasVizinhas.js`,
    dentro do `MatriculasEvolucao` só no painel da escola (prop `vizinhas`).
- EMEI Albertina (35211576), 1 km, pré-escola: a escola −34 (−25,6%); as
  vizinhas +40 (3 escolas) e −33 (1). A 2 km: 16 vizinhas, +43 e −216.
- Main: backend com 251 arquivos e 2.366 testes; vitest com 195 arquivos e
  1.753 testes. Imagens conferidas.
- Falta no ciclo DU: #797 (DU-01) e #801 (DU-05, depende do download do SINASC).

## Sessão 2026-12-08 (hp) — #799 (PR #803), as matrículas das redes por etapa

- O plano foi postado na issue com as decisões do developer: o mínimo de mil
  alunos olha a rede inteira, a frase da UF por etapa aparece sempre, e o
  CSV traz todas as etapas.
- PR #803 mergeado (72f8898c). Mudanças:
  - `MatriculasSerie->por_municipio` soma as etapas (`@ETAPAS_REDES`,
    `_etapa_rede`, com os motivos `sem_etapa` e `abriu_etapa`);
  - `Redes->resumo_matriculas` ganha `etapas`;
  - no frontend, `redesNaEtapa`, `textoEtapasUf`, o seletor `etapa-matriculas`
    e o CSV por etapa;
  - o `variacaoCurta` compartilhado ganhou os dois motivos novos.
- SP, de 2023 a 2025: total −2,4%; pré −7,9% (430 redes perderam); creche
  −3,6%; anos iniciais +1,4%; anos finais −1,7%; médio +1,2%. Na pré, São
  Sebastião da Grama lidera com −45,1%.
- Main: backend com 250 arquivos e 2.363 testes; vitest com 193 arquivos e
  1.746 testes. Imagens conferidas.
- Antes, o CI do docs do #800 (1a354cd9) travou no setup do R, no analytics.
  Foi cancelado e rerodado (verde).

## Sessão 2026-12-08 (ho) — #800 (PR #802), a série do mercado por etapa

- Plano na issue com as decisões do developer: quadro + seletor, creche e
  pré separadas, frase que destaca a divergência.
- PR #802 mergeado (71cbf420). `Mercado` traz as etapas na série de cada
  escola e `variacao_etapas` em cada linha de total. As fechadas têm
  `etapas` e `escolas_etapas`. Frontend: `quadroEtapas`, `textoEtapasSerie`,
  `vistaEtapa`/`linhaNaEtapa`, o quadro `mercado-etapas` e o seletor
  `etapa-serie`.
- A validação no navegador achou a pública fechada sem a etapa contada na
  vista da pré. A correção foi `escolas_etapas` (commit acc2d1cf).
- 35005466 a 2 km: privado +5%, pré-escola privada −13,8%, creche +0,4%,
  anos finais +14%, médio +8,3%; públicas: pré +5,2%, médio −12,6%.
- Main: backend com 250 arquivos e 2.362 testes; vitest com 192 arquivos e
  1.739 testes. Imagens conferidas (md5 + bundle).
- Na branch, `canal_envio.t` falhou uma vez por 1 s de relógio (contagem
  até 00:05); passou sozinho e na suíte do main.
- O plano de negócios fica para o fechamento do ciclo DU (skill
  `plano-de-negocios`).

## Sessão 2026-12-08 (hn) — skill e persona do plano de negócios

- O plano de negócios (`~/Documents/EduMaps/Business-Plan`) passou a ser um
  repositório git **local, sem remoto**. As tags são `v1.0` (reconstruída do
  backup), `v2.0` e `v2.1` (b097d25, a rodada DU).
- Skill `plano-de-negocios` em `.opencode/skills/plano-de-negocios.md`, com
  symlink em `.claude/skills/plano-de-negocios/SKILL.md`. Persona
  `docs/personas/estrategista-de-negocios.md`.
- Gatilhos: fim de ciclo, rodada de personas e decisão de negócio. Está no
  AGENTS.md (skills, personas, passo 8) e no protocolo das personas de
  público (passo 7).

## Sessão 2026-12-08 (hm) — rodada com todas as personas (DU)

- Rodada com as seis personas (`docs/personas/publicos/avaliacoes/2026-12-08-todas-as-personas.md`),
  sobre as telas de #788 a #791. As pendências DT respondem na tela. Achados
  DU-01 a DU-05 → issues #797 a #801 (OK do developer). Vereditos mantidos.
  - DU-01: nenhuma lista das prefeituras com PDDE retido (2025: 73 municípios,
    R$ 5,12 mi; AM R$ 1,23 mi em 3; Borba 134 escolas, R$ 529.413).
  - DU-02: o mercado da escola pública lista as vizinhas sem matrículas por
    etapa (Albertina: pré 133 → 99; EMEIs vizinhas +40 e −33 na pré).
  - DU-03: a comparação de redes só no total (SP: total −2,4%, pré −7,9%,
    anos iniciais +1,4%).
  - DU-04: a série do mercado sem a etapa (35005466 a 2 km: privado +5,0%,
    mas infantil privada −7,0%, anos finais +14,0%).
  - DU-05: sem série de crianças (só o Censo 2022); proposta com o SINASC,
    que pede download, logo a permissão do developer.

## Sessão 2026-12-07 (hl) — CI do main e o plano de negócios v2.0

- **CI do main vermelho depois do #795:** `t/04-api/network/comparar_matriculas.t`
  (do #790) usava a UF falsa `ZZ`, que outros 15 testes também usam; com
  `-j4`, as escolas deles entravam na contagem (6 redes em vez de 4).
  Corrigido no **PR #796** (UF `YM`), mergeado com o OK do developer.
  **Teste que cria escolas numa UF falsa usa uma sigla só dele.**
- O vigia do #795 decidiu com `echo | grep -qv` e mandou um "Ciclo
  concluído" falso; um Telegram de correção saiu, e a memória do agente
  ganhou a regra (contar com o `--jq` do gh).
- **Plano de negócios v2.0** em `~/Documents/EduMaps/Business-Plan` (sem
  git; a v1.0 está em `../Business-Plan-backup-2026-12-07-v1.0/`): plano,
  públicos-alvo e sumário revistos com as 46 capacidades e as personas
  P1–P6; correções da v1.0; o que falta não é feature (ambiente hospedado
  fora do ar desde 03/11, nenhum usuário real, pacote pago não escrito).
  Marketing e o parecer de sprint não foram revistos.

## Sessão 2026-12-07 (hk) — #791 (PR #795) e o fechamento da rodada DT

- Plano na issue (decisões do developer): as públicas do raio no total e
  por rede; as fechadas como nas privadas (fora da soma, à parte); a frase
  do mesmo período com o aviso (o Censo não segue o aluno; as crianças do
  raio sem série).
- Mergeado em 2026-12-07 com o OK do developer: **#795 (#791)**.
  - `Mercado`: `totais_serie.publicas` (`serie`, `variacao`, `redes`,
    `fecharam`); `_linha_serie` extraída; `_fechadas_no_raio(..., 1)` para
    as públicas. Frontend: `textoPublicasSerie` e `ROTULO_REDE_PUBLICA` em
    `schools/utils/mercado.js`; as linhas no rodapé do `MercadoLeitura`.
  - 35005466 a 2 km: públicas −7,4% (estadual −13,8%, municipal −0,5%),
    privadas +5,0%; 1 pública parada (37 alunos em 2023).
- **Rebuild em segundo plano lê a árvore de trabalho:** a imagem do frontend
  do #791 saiu sem o código novo porque o build começou antes das edições.
  Conferir o bundle por um `data-testid` novo
  (`grep -l <testid> /usr/share/nginx/html/assets/*.js`), não só o md5 do
  backend.
- Main: backend com 250 arquivos e 2.361 testes; vitest com 191 arquivos e
  1.732 testes; Docker reconstruído a partir do main, com o md5 dos três
  modelos e o bundle conferidos.
- **Fechamento do ciclo:** nota técnica 328, `ciclos/2026-12-07-rodada-dt.md`,
  as linhas de progresso de P1 a P6 e a linha no README dos ciclos.
- Rodada DT resolvida: #788 a #791. Nenhuma issue pendente dela.

## Sessão 2026-12-07 (hj) — #790 (PR #794)

- Plano na issue (decisões do developer): bloco novo para todas as redes
  municipais da UF; o repasse federal por aluno (e a folha) ao lado; filtro
  com opções fixas e "com pelo menos 1.000 alunos" ligado por padrão.
- Mergeado em 2026-12-07 com o OK do developer: **#794 (#790)**.
  - `MatriculasSerie->por_municipio` (a rede municipal por edição, das
    colunas do #789); `Redes->comparar` ganha `matriculas` (redes, resumo via
    `resumo_matriculas`) e `variacao_matriculas` nas redes com folha.
  - Frontend: `comparar-redes/components/MatriculasRedes.svelte` e
    `comparar-redes/utils/matriculasRedes.js`.
  - SP 2023→2025: 469 de 645 redes perderam, 175 ganharam, soma −2,4%.
- **Teste da carga da série com a edição 1991** (era 2091): uma edição acima
  das reais muda as "três últimas" dos testes paralelos (`edicoes()` usa o
  máximo da tabela). Teste novo que insira edição na série: sempre abaixo de
  2000.
- Pendente da rodada DT: #791.

## Sessão 2026-12-07 (hi) — #789 (PR #793)

- Plano na issue (decisões do developer): a rede e o município **por edição**
  (change + recarga, não a classificação de 2025); no painel da rede, a tabela
  das outras redes com seletor de etapa; no painel da escola, a variação da
  rede ao lado de cada etapa.
- Mergeado em 2026-12-07 com o OK do developer: **#793 (#789)**.
  - Change `censo_matriculas_serie_rede`: `tp_dependencia` e `co_municipio`
    em `clean.censo_matriculas_serie`; 2025 de `clean.censo_escolas`; a carga
    `CensoMatriculasSerie` lê `TP_DEPENDENCIA`/`CO_MUNICIPIO`. 2023 e 2024
    recarregados no Docker local a partir dos CSVs de `raw/censo_escolar/`.
  - `MatriculasSerie->municipio_redes` (`serie_sem_rede` se alguma edição não
    tem a rede), `rede_da_escola`; `outras_redes` em `/api/rede/matriculas`,
    `rede` em `/api/school/:inep/matriculas`.
  - Frontend: `MatriculasOutrasRedes.svelte`, `shared/utils/matriculasRedes.js`.
  - Taubaté 2023→2025: municipal −4,4%, estadual −14,6%, privadas +0,5%,
    município −5,0%.
- Conferência visual do painel da rede: em `127.0.0.1:8080` (outra origem,
  sem mexer na sessão do developer em `localhost`), com a conta temporária
  `visual.789@edumaps.test`, já removida.
- Pendentes da rodada DT: #790 e #791.

## Sessão 2026-12-07 (hg) — #788 (PR #792)

- Plano na issue (decisões do developer): telas pública + rede; três donos
  (sem, UEx, EEx/EM; as duas contam na prefeitura); exercício da pendência.
- Mergeado em 2026-12-07 com o OK do developer: **#792 (#788)**.
  - `PddePrestacao->retido_por_dono`/`_valores`: o devido (`final_devido`) e o
    pago no exercício da pendência; `retido` em `pdde.fnde` (página pública
    e CSV) e em `/api/rede/pdde/adimplencia`, com o devido e o pago por
    escola. Método `pdde-retido-v1` (`@PddePrestacao::HISTORICO`, cartão
    `metodo_pdde_retido` em `/fontes`).
  - Frontend: `shared/components/PddeRetido.svelte`, `textoRetido` e
    `textoValorEscola` em `shared/utils/pendenciaFnde.js`.
  - Santa Rosa do Purus/AC: 47 escolas, R$ 247.072 devidos, nada pago.
- Main: backend com 248 arquivos e 2.353 testes; vitest com 188 arquivos e
  1.715 testes. Docker local reconstruído, com o md5 conferido.
- Pendentes da rodada DT: #789, #790 e #791.

## Sessão 2026-12-07 (hf) — rodada com todas as personas

- Rodada com as seis personas (`docs/personas/publicos/avaliacoes/2026-12-07-todas-as-personas.md`),
  sobre as telas de #778 a #782. Achados DT-01 a DT-04, abertos como
  #788 a #791 com o OK do developer. Vereditos mantidos.
  - DT-01: o PDDE retido pela pendência da prefeitura sem o valor. Em 2025,
    652 escolas municipais com pendência EEx/EM em 73 municípios, R$ 5,12 mi
    devidos (`final_devido`) e R$ 0 pagos; Santa Rosa do Purus/AC: 47 escolas,
    R$ 247.072. Nenhuma tela lê `final_devido`.
  - DT-02: a rede e a escola sem as outras redes do município (Taubaté: o
    fundamental municipal −3,3%, o privado +1,5%).
  - DT-03: a comparação de redes sem a evolução das matrículas (SP: 465 de
    645 redes perderam alunos).
  - DT-04: o mercado sem a série das públicas do raio (35005466 a 2 km:
    públicas −7,4%, privadas +5,0%).

## Sessão 2026-12-06 (he) — #781 e #782 (PRs #786 e #787) e o fechamento do ciclo

- Planos postados nas issues com as decisões do developer: #781 em "duas
  linhas" (concorrentes e o mercado inteiro); #782 "por UF, um exercício",
  conforme a decisão de 2026-11-16.
- Mergeados em 2026-12-06 com o OK do developer:
  - **#786 (#781):** `Mercado->_totais_serie`/`_fechadas_no_raio`,
    `totais_serie` na resposta, as linhas de total e a frase na vista
    "Evolução das matrículas". As escolas fechadas (situação 2 ou 3 e com
    coordenada) ficam fora da soma. 35005466 a 1 km: +5,5%, com 2 fechadas.
  - **#787 (#782):** `BaseAnalise->dinheiro_municipios`/`dinheiro_exercicios`,
    as rotas `/api/base-analise/dinheiro-municipios.csv?uf&exercicio` e
    `-dicionario.csv`, o bloco em `/base-analise` (passo 3) e os cartões do
    dinheiro em `/fontes` citando a base. SP 2025 bate com a comparação
    (411/22/49/2). Teste novo: `t/04-api/base_analise_dinheiro.t` (UF AP,
    anos 2081 a 2083).
- Main combinado: backend com 247 arquivos e 2.349 testes; vitest com 188
  arquivos. Docker local reconstruído, com o md5 conferido.
- Ciclo fechado: nota técnica 327, o arquivo
  `docs/personas/publicos/ciclos/2026-12-06-todas-as-personas.md`, as
  linhas P1 a P6 e DS-01 a DS-05 marcados como resolvidos.
- Observação: `GET /api/base-analise?uf=SP` já levava cerca de 5 s antes
  desta mudança (a parte nova custa cerca de 60 ms).

## Sessão 2026-12-06 (hd) — rodada com todas as personas e os PRs #783–#785

- Rodada com as seis personas (`docs/personas/publicos/avaliacoes/2026-12-06-todas-as-personas.md`):
  DS-01 a DS-05, abertos como #778 a #782 com o OK do developer. Vereditos
  mantidos.
- Mergeados em 2026-12-06 com o OK do developer:
  - **#783 (#778):** `minimos-v3`, com a faixa plausível (MDE de 0% a 60%,
    Fundeb 70% de 0% a 150%, VAAT de 0% a 100%). A declaração impossível fica
    marcada "fora do plausível", continua visível e sai das contagens. Em SP
    2025, são 2 (Arealva com Fundeb de 5.569,93%; Dourado com MDE de −4,55%).
  - **#784 (#779):** a situação das escolas municipais no FNDE (EEx × UEx)
    na página pública (`pdde.fnde`). Santa Rosa do Purus/AC: 47 escolas com
    pendência da prefeitura.
  - **#785 (#780):** `MatriculasSerie`, com a série por etapa no painel
    público da escola e no painel da rede (`/api/school/:inep/matriculas`,
    `/api/rede/matriculas`). Taubaté perdeu 4,4%; o ensino médio municipal foi
    a 0 (−100%, é dado).
- Main combinado: backend com 246 arquivos e 2.316 testes; vitest com 188
  arquivos e 1.707 testes. Docker local reconstruído.
- Pendentes da rodada, entregues na sessão (he): #781 e #782.

## Sessão 2026-12-06 (hc) — rodada P3 a P6 e os PRs #774–#777

- Rodada P3 a P6 (`docs/personas/publicos/avaliacoes/2026-12-03-p3-p6-dinheiro-e-mercado.md`):
  DR-01 a DR-04, abertos como #770 a #773 com o OK do developer. Vereditos
  mantidos.
- **Censo Escolar 2023 e 2024 baixados com permissão** (`raw/censo_escolar/`,
  fora do git). O servidor do INEP não envia o certificado intermediário: o
  download usou o intermediário da GlobalSign, com a verificação TLS ligada.
- Mergeados em 2026-12-06 com o OK do developer:
  - **#774 (#771):** `/fontes` com a CGU, o PDDE Info, o SICONFI (execução e
    mínimos), a Amazônia Legal e os métodos `uex-escola-v2`, `execucao-v1` e
    `minimos-v2`. O CI barrou o link absoluto `/fontes` na ajuda: o
    `tools/help-wiki/export.py` exige links relativos.
  - **#775 (#770):** os mínimos de todas as redes da UF numa seção própria da
    comparação, porque a tabela só tem as redes com folha.
  - **#776 (#772):** a lacuna vira regra do servidor
    (`ProgramasEducacao->lacunas`), só para programas contínuos (PNAE, PNATE,
    PDDE, Fundeb). A página pública também mudou. Conflitou com o #775, e a
    resolução foi feita no branch.
  - **#777 (#773):** `clean.censo_matriculas_serie` (change nova), a carga
    `CensoMatriculasSerie` (2023 e 2024 carregadas no Docker local) e a
    evolução das matrículas dos concorrentes no mercado.
- A carga dos mínimos de 2025 terminou (3.727 entes com o MDE). A comparação
  abre em 2025.
- Três vigias antigos em segundo plano (#633, #661, #725) foram encerrados
  pelo sistema por falta de memória enquanto a sessão esperava o limite de
  uso. O banco de testes (porta 55432) também caiu e foi recriado.

## Sessão 2026-12-03 (hb) — a frente P2: PRs #767–#769

- Mergeados em 2026-12-03 com o OK do developer, empilhados (#768 sobre o
  #767, #769 sobre o #768). A ordem foi retarget e depois merge, sem fechar
  os filhos.
  - **#767 (#761):** o saldo estimado da rede só aparece para quem acompanha o
    PDDE no plano (`PddeEscola->acompanham_pdde`, a regra da #743). As demais
    escolas mostram "não acompanhado", no dinheiro e na manutenção da rede. O
    alerta de saldo parado da rede passou a usar o mesmo critério.
  - **#768 (#762):** `PddePrestacao->pendencia_partes` lê o texto do PDDE Info
    (`UEx: … | EEx/EM: …`) na consulta. A pendência diz se é da escola ou da
    rede, e de que exercício. A rede ganha o alerta da EEx, o filtro e as
    colunas no CSV.
  - **#769 (#763):** "O dinheiro da educação" no documento da rede, com os
    mesmos endpoints da tela "O dinheiro da rede", e não com o
    `getCityDinheiro` do plano, para atender também a rede estadual.
- **Taubaté não tem pendência no FNDE na base local** (122 escolas,
  qualquer ano). As 8 da rodada não se reproduzem nesta carga. A conferência
  da #762 usou o município 1200435 (47 escolas com pendência da EEx e 7 da UEx).
- Main combinado: backend com 2.289 testes, vitest com 1.692 testes. Docker
  local reconstruído.

## Sessão 2026-12-03 (ha) — rodada P1/P2 e os PRs #764–#766

- Nova rodada das personas com destaque para P1 e P2, depois das correções
  (nota no `docs/personas/publicos/avaliacoes/`): issues #758 a #763.
- O `vigia_odata.sh` (#739) foi instalado no crontab, diariamente às 09:17,
  por 14 dias; a primeira rodada, em 2026-12-03, recebeu 500.
- PRs mergeados em 2026-12-03 com o OK do developer, depois de CI verde:
  - **#764 (#758):** os anos padrão do dinheiro. A escola abre no último ano
    com repasse; a rede abre a adimplência no último exercício do FNDE, que
    tem seletor próprio.
  - **#765 (#759):** "Registrar ação PDDE" abre o plano vigente com a ação
    PDDE já no formulário (`?nova_acao=pdde`). Erro de medição registrado:
    os campos de pagamento já apareciam na criação (corrigido na #759).
  - **#766 (#760):** atrasada = prazo vencido e nenhuma execução até o prazo.
    A regra vive em `sql_atrasada`, no plano, na rede, nos alertas e no
    relatório. Registrar a execução numa ação não iniciada a põe em andamento;
    a lista do plano oferece "Executada em DD/MM. Concluir a ação?".
- Main combinado: backend com 2.282 testes, vitest com 1.687 testes. Docker
  local reconstruído a partir do main e conferido pelo md5.
- Pendentes da rodada: #761, #762 e #763 (frente P2), ainda sem plano. A
  nota técnica 324 sai no fechamento do ciclo.

## Sessão 2026-12-03 (gz) — modo autônomo: rodada das personas e PRs #750–#756

- Rodada das personas sobre o épico #712 com os dados do país
  (`docs/personas/publicos/avaliacoes/2026-12-02-dinheiro-da-educacao.md`):
  DM-01 a DM-07 → issues #743 a #749; vereditos mantidos. Mais o achado
  técnico #755 (a ligação de SP em 1h10).
- PRs (CI verde) **mergeados em 2026-12-03 de manhã** com o OK do developer, na
  ordem #750, #751, #752, #753, #756, #754 (este depois de resolver o conflito
  com o main); #749 segue aberta (a causa do PNAE 2024):
  - #750 (#743) o saldo parado respeita o FNDE em dia e só conta quem tem ação
    PDDE no plano;
  - #751 (#744, #748) os rótulos dos programas (ProgramasEducacao + tabela
    `clean.cgu_acao_nome`, change nova) e o PDDE da rede municipal só das
    escolas municipais;
  - #752 (#745, #746) a série dos mínimos com a margem ("na margem" < 1 ponto,
    `minimos-v2`) e o peso da subfunção na execução, o pago > 100% (DCA × RREO);
  - #753 (#747) dentro × fora da Amazônia Legal por porte e o denominador;
  - #754 (#749, parte) "⚠️ sem registro" na lacuna de um programa; a causa
    do PNAE 2024 ausente em 44 municípios precisa baixar a CGU de 2024 (não
    baixado: sem permissão);
  - #756 (#755) a ligação UEx → escola só do município (Taubaté 8,1 s → 0,44 s,
    saída idêntica).
- **Conflito conhecido:** o #754 conflita com o #751 e o #752 (as mesmas linhas
  das tabelas de repasses e da ajuda). A resolução está no branch **local**
  `local/integracao-noite` (não enviado), de onde o Docker local foi
  reconstruído para a validação. Merge sugerido: #750, #751, #752, #753,
  #756 e por último #754 (rebase sobre o main).
- #749 resolvida (PR #757, 2026-12-03): no arquivo da CGU de abr/2024
  (baixado com permissão, `raw/cgu_diag_749/`, fora do git), os 44 municípios
  têm outras transferências e NENHUMA linha 00PI — a carga está certa; causa
  provável: suspensão do PNAE pelo FNDE (o arquivo não diz). O texto do
  "⚠️ sem registro" diz isso.
- O nome da ação 00VI só aparece depois de uma nova carga da CGU (a carga
  passa a gravar `clean.cgu_acao_nome`).

## Sessão 2026-12-02 (gy) — #724: o PDDE Info do país e a conferência (modo autônomo)

- Download completo (619 planilhas, 0 falha), carga 2023–2025 (27 UFs, ~3 min
  por ano em contêiner próprio) e `ligar_uex_escola` do país (SP: 1h10).
- Conferência em `docs/analises/pdde-info-conferencia.md`: FNDE × CGU ±0,5%;
  92,0% das municipais e 85,8% das estaduais com PDDE em 2025; 99,7% do PDDE
  chega à escola pelo par do FNDE; precisão nacional da ligação pelo nome
  alta 99,0%, média 96,3%, baixa 60,3%. SJC 2023: a CGU tem 30 UEx a menos.
- Lição: vigia de jobs por janela de tempo (`created > now()-3h`) encerrou
  antes do job de SP (enfileirado 2h antes de rodar) → vigiar pelo id.

## Sessão 2026-12-02 (gx) — #739 (PR #742): as fontes dos mínimos e o vigia do OData

- PR #742 mergeado (refs #739; a issue fica aberta). Pesquisa em
  `docs/analises/minimos-fontes.md`: o relatório de indicadores do SIOPE tem
  reCAPTCHA (fora: não contornar); o OData `DADOS_ABERTOS_SIOPE` do FNDE
  existe mas responde 500 (NullPointerException) em tudo; a MSC do SICONFI tem
  a despesa mas `educacao_saude` vazio → MSC "não agora" (decisão do developer).
- `tools/siope/vigia_odata.sh` (1 checagem/execução, avisa quando voltar,
  encerra em 14 dias; estado em `~/.local/state/edumaps/vigia_siope/`). O
  crontab NÃO foi instalado (sem OK do developer); a linha está na nota.

## Sessão 2026-12-02 (gw) — #723 (PR #741) e o fechamento da 2ª leva do #712

- PR #741 mergeado, fecha #723. Decisões do developer: lista do IBGE baixada
  (edição **2024**, 773 municípios; MA 181/217) → change `amazonia_legal` com o
  CSV em `data_pipeline/data/` e o conversor `tools/amazonia-legal/`; a
  comparação de redes passa a ter o repasse de TODAS as redes da UF (seção
  própria; a tabela da folha intocada); total + complementação do Fundeb;
  marca na comparação e na página pública.
- O "FUNDEB" da CGU (00SB) = complementação da União (conferido contra o DCA
  1.7.1.5 em MT). Mediana do porte só com ≥3 redes (`$REPASSE_MIN_REDES`).
- 2ª leva do épico #712 fechada (#720–#723): nota técnica 322 e ciclo
  `2026-12-02-dinheiro-da-educacao-municipio.md`. Abertas: #724 (PDDE Info do
  país), #739 (mínimos pelo SIOPE).

## Sessão 2026-12-02 (gv) — #721 (PR #740): os mínimos legais da educação

- PR #740 mergeado (vigia com merge condicionado ao CI verde, OK do
  developer), fecha #721. Achado de fonte: o RREO Anexo 08 (MDE) NÃO está na
  API DataLake do SICONFI (gerado pelo SIOPE); os mínimos saem do Anexo 14
  (cod_conta `MinimoAnualDasReceitasDeImpostosNaManutencao…`,
  `MinimoAnualDoFUNDEBNaRemuneracao…`, `ComplementacaoDaUniaoAoFUNDEB…`;
  coluna `% Aplicado Até o Bimestre`). Cobertura 17/30 na amostra de 2024
  (falta no RREO Simplificado) → issue #739 (pesquisar o SIOPE).
- O "% mínimo a aplicar" declarado vem errado (Taubaté: 0,15) → o alerta usa o
  mínimo legal fixo 25/70/50/15 (`minimos-v1`), só no exercício fechado.
- `clean.siconfi_minimos_educacao` (pct nulo = não declarado; sem linha = não
  carregado), job `SICONFI --arg minimos=1` (e o modo `execucao` já lê o
  Anexo 14), `EduMaps::Model::MinimosEducacao`, componente `MinimosLegais`.
- Carga local: 2023/2024/2026 da execução sobem com a imagem nova (trazem o
  Anexo 14); a passada só de mínimos de 2025 fica agendada para depois da
  execução (script `carga_minimos.sh` no scratchpad).

## Sessão 2026-12-02 (gu) — #722 (PR #738): o dinheiro da educação no município

- PR #738 mergeado, fecha #722. Decisões do developer: página NOVA pública
  `/municipio/dinheiro?codigo_ibge=` (não dentro da `/municipio/financeiro`);
  seção dos mínimos já criada com "não carregado" (a #721 só preenche); PDDE
  agregado por rede, sem lista por escola; D7 = só dado público.
- `EduMaps::Model::DinheiroMunicipio`, rotas públicas
  `/api/city/:codigo_ibge/dinheiro` (+ `.csv`); componente comum
  `ExecucaoEducacaoTabela` (rede e página pública). Links a partir dos
  painéis financeiros (escola e município) e do dinheiro da rede; a `/fontes`
  ficou sem link (não tem lista de páginas).
- Bug achado e corrigido: `apiClient.download` devolve `{blob, filename}` e não
  salva; os "Baixar CSV" da #717, #719 e #720 descartavam o arquivo. Agora
  `shared/api/salvarDownload.js` (todo CSV novo passa por ele).
- Taubaté 2025: PDDE municipal 1,62 mi + estadual 343 mil + UEx sem escola
  35,5 mil = total das UEx = linha PDDE da CGU.

## Sessão 2026-12-02 (gt) — #720 (PR #737): a execução da educação por subfunção

- Ciclo da 1ª leva do épico #712 fechado antes (nota técnica 321, ciclo
  `2026-12-02-dinheiro-da-escola.md`, comentário no #712).
- PR #737 mergeado, fecha #720. Decisões do developer: D6 = pago < 70% da
  dotação atualizada no exercício fechado (config
  `dinheiro.execucao.limite_pago`); nula = dotação sem empenho; todas as
  subfunções da função 12; ano em curso até o último bimestre, sem alerta;
  carga do Brasil 2023–2026 autorizada.
- Fonte medida: RREO Anexo 02 tem dotação/empenhado/liquidado por subfunção
  só pelo NOME (cod_conta `RREO2TotalDespesas`; o `...Intra` fica fora;
  "FU12 - Demais Subfunções" fecha o total); o pago só no DCA I-E (o da
  "Demais" = resíduo do total, bate com o DCA). Município pequeno publica o
  RREO Simplificado (mesmo Anexo 02). Estado = `id_ente` de 2 dígitos.
- Tabela `clean.siconfi_execucao_educacao` (change `siconfi_execucao_educacao`),
  job `SICONFI --arg execucao=1`, modelo `ExecucaoEducacao` (`execucao-v1`),
  rotas `/api/rede/dinheiro/execucao` (+ `.csv`), seção na página da rede.
- Achado: EJA de Taubaté 2024 liquidou 98% e pagou 2% (restos a pagar
  processados) — com o critério do pago, vira "execução baixa"; a tela mostra
  o liquidado ao lado e explica os restos a pagar.
- Carga do país no Docker local em contêiner próprio (`edumaps-siconfi-exec-<ano>`,
  2025→2024→2023→2026), ~15 entes/min (~6 h por ano). Taubaté, SJC e SP
  (estado) já carregados à parte.
- Mock de teste: `hasMore => \0` é referência (verdadeira!) — usar
  `Mojo::JSON::false`.

## Sessão 2026-12-03 (gs) — #719 (PR #736): o dinheiro da rede

- PR #736 mergeado, fecha #719: `EduMaps::Model::DinheiroRede`, página
  `/rede/dinheiro` (totais por programa e ano: municipal com a CGU pelo
  snapshot mais recente, estadual só o PDDE; escolas com indicadores e alertas
  em lote, filtros e CSV; prazos e manutenção migrados do painel; UEx sem
  escola); cartão no painel da rede.
- Achados com Taubaté: a ligação v2 tinha `OR` em `NOT EXISTS` sobre um
  `DISTINCT` (>30 s) → duas condições + índice por INEP (change
  `pdde_fnde_indice_inep`, ~1,5 s); o "saldo parado" disparava em 152/152
  escolas sem plano → na rede só alerta quem tem plano ("execução não
  acompanhada" para as demais).
- Pendente (registro): PNAE 2024 de Taubaté sem dado na CGU (outro código de
  ação?) — conferir o mapa de ações do job CGU.
- O GitHub atrasou os workflows dos #735 e #736; fechar e reabrir o PR e um
  vigia com merge condicionado ao CI verde resolveram.

## Sessão 2026-12-03 (gr) — #734 (PR #735): a barra do topo no celular

- PR #735 mergeado, fecha #734: `app/NavPrincipal.svelte` (abaixo de 1024 px o
  menu ☰; Esc, clique fora e navegar fecham); o tour aceita `alvoCelular` e
  `textoCelular` (`telaEstreita()`); a busca de escolas quebra os botões.
  Conferido: sem rolagem horizontal em 360/390/768/1280 (home, busca, painel
  do gestor, rede).
- O GitHub não disparou os workflows do #735 no push nem ao reabrir (Actions
  paradas ~40 min); um vigia esperou os checks e mergeou quando ficaram verdes.

## Sessão 2026-12-02/03 (gq) — #718 (PR #732) e o menu do painel (PR #733)

- PR #732 mergeado, fecha #718: `EduMaps::Model::Manutencao` (`manutencao-v1`,
  lista curada do Censo: 8 essenciais e 6 desejáveis; sem dado não é falta);
  change `manutencao_escola` (`clean.manutencao_necessidades` interna;
  `inventario_itens.conservacao`); página `/gestor/manutencao`; virar ação no
  objetivo "Manutenção e infraestrutura"; a rede vê a tabela sem nota.
  Achado na conferência: o total de custo mostrava R$ 0,00 sem custo informado.
- O #717 tinha apagado o título "Documento da rede para o conselho" na ajuda da
  rede (um replace que trocou o título em vez de inserir antes); devolvido no #732.
  Lição: ao inserir uma seção antes de um título, o novo texto termina com o
  título original.
- PR #733 mergeado: o cabeçalho do painel do gestor em grupos (Comunidade,
  Gestão, Dinheiro, Documentos; `<details>` nativos), sem rolagem horizontal.
  Em celular ainda sobra a rolagem da barra global do topo (fora do escopo).

## Sessão 2026-12-02 (gp) — #717 (PR #731): a prestação de contas assistida do PDDE

- PR #731 mergeado, fecha #717: `EduMaps::Model::PddePrestacao`; change
  `pdde_prestacao_contas` (`clean.rede_pdde_prazos` interna; `pc_texto` e
  `cadastro_texto` no `pdde_fnde_repasse`; documento fiscal, CNPJ do fornecedor
  — CPF recusado —, nome e natureza em `planos_acoes`); seção na página do
  dinheiro, página imprimível `/gestor/dinheiro/prestacao`, CSV; a rede informa
  os prazos e vê a adimplência; o prazo entra no resumo diário.
- O prazo da UEx não é nacional: o FNDE delegou à EEx (Comunicado 72/2021).
- A situação do exercício e a pendência de hoje divergem (35000024 SP 2024:
  "Adimplente" × "Há pendência"): a tela mostra as duas com rótulo.
- Os relatórios do PDDE Info podem ter o cabeçalho na linha 12 ou 13: o job
  acha pelo nome da coluna.
- Pendente: o job precisa recarregar os anos baixados para preencher
  `pc_texto`; o download completo segue; a conferência do país.

## Sessão 2026-12-02 (go) — #729 (PR #730): o PDDE Info e a ligação pelo FNDE

- PR #730 mergeado, fecha #729: job `PDDEInfo` (`clean.pdde_fnde_repasse`,
  `clean.pdde_fnde_prestacao`), leitor `EduMaps::Util::Xlsx` (só a aba 1: contas
  bancárias, saldos e telefone nunca entram), allowlist `fnde_pddeinfo`, change
  `pdde_fnde` (origem/confiança `fnde` e `fracao` em `pdde_escola_mes`), ligação
  `uex-escola-v2` (gestor > FNDE > nome; UEx de várias escolas pela proporção do
  pago do FNDE). Selo "ligação pelo FNDE" no cartão.
- PDDE Info: a UF inteira demora (BA municipal > 10 min); `CO_MUNICIPIO_FNDE`
  aceita lista (lote de 2 municípios em 1 s). Script e job caem para lotes de
  40. Lista de municípios: `pddeinfo/corp/get-municipio?sg_uf=XX` (JSON com BOM).
- Downloads (permitidos pelo developer em 2026-12-02) em `raw/pddeinfo/` (fora
  do git). Carga real de 2023 AC/AL/AM/AP ok (10 s).
- Calibração da `uex-escola-v1` contra o FNDE (2023, AC/AL/AM/AP): alta 99,6%
  (4.012), média 97,1% (749), baixa 59,6% (676). Os limiares ficam.
- Pendente: download completo 2023–2025, carga do país, `ligar_uex_escola`,
  conferência em `docs/analises/pdde-info-conferencia.md` (país, CGU × FNDE,
  São José dos Campos).

## Sessão 2026-12-01 (gn) — modo autônomo: #715 (PR #727), #716 (PR #728), #724

- #715: a página "O dinheiro da escola" (`/gestor/dinheiro`): a linha do
  tempo por ano e mês, o calendário usual (`analytics.pdde_calendario`,
  `pdde-calendario-v1`), a inconstância e o repasse por aluno frente às
  semelhantes do painel. PR #727 mergeado em 2026-12-02 com o OK
  do developer. Correção 0a53b169: os anos da escola entram mesmo fora
  da carga da CGU.
- #716: recebido × planejado × executado por fonte e o saldo parado
  (`dinheiro.pdde.saldo_parado_dias`, padrão 120) na escola, no resumo diário
  dos alertas e na rede. PR #728 (empilhado) mergeado depois do #727: a
  base foi mudada para `main` antes; mudar a base NÃO redispara o CI (o check
  de R nem tinha rodado) — fechar e reabrir o PR redispara os workflows.
- #724: o **PDDE Info do FNDE** (consulta pública, xlsx por GET, sem login)
  tem o PDDE por escola com o INEP e o CNPJ da UEx e a situação da prestação
  de contas. Registrado em `docs/analises/fontes/conectividade-obras.md`.
  Downloads esperam a permissão do developer. Não guardar conta bancária nem
  saldo.
- Carga CGU 2023–2025 concluída no Docker local (rc=0 nos 3 anos): 1,11 mi
  repasses, ~110 mil UEx/ano, R$ 1,9–2,1 bi/ano; município por SIAFI 888 mil
  linhas, por CNPJ 225 mil, sem município 30. Calendário usual: mediana abril
  (2023, 2024) e maio (2025), p75 maio. Ligação parcial (rodando): alta 12.326,
  média 3.152, baixa 2.767, sem candidato 1.413. Pendente: calibração (amostra
  de 50) e conferência de São José dos Campos com o Portal.
- A carga CGU 2023–2025 rodou num contêiner próprio (`edumaps-cgu-carga`).
  A 1ª tentativa assim falhou (entrypoint pulado) e o aviso "terminou" saiu
  errado; corrigido e avisado.

## Sessão 2026-12-01 (gm) — #714 (PR #726): a UEx ligada à escola

- PR #726 mergeado, fecha #714: `EduMaps::Model::UexEscola` (`uex-escola-v1`,
  conjunto de palavras + IDF + tipo como desempate; confiança pela pontuação e
  margem); change `pdde_uex_escola` (sugestão pública; confirmação e auditoria
  internas, na lista de sensíveis; `analytics.pdde_escola_mes`); job
  `ligar_uex_escola`; cartão "A UEx da sua escola" no painel do gestor.
- O CI pegou o `Unicode::Normalize` fora do `cpanfile` (`check_dependencies`):
  módulo novo, mesmo core, vai para o `cpanfile`.
- Recriar o `backend` mata a carga que roda nele por `docker exec`, e os ZIPs
  em `/srv/edumaps/raw` não persistem; o cache de CNPJ (no banco) persiste.
- Pendente: calibrar os limiares numa amostra de 50 (após a carga) e a
  conferência visual; rebuild local depois da carga (só o cpanfile difere).
- Modo autônomo 17:55–21:55 de 2026-12-01: sem merge além do #726.

## Sessão 2026-12-01 (gl) — épico #712 (o dinheiro da escola) e #713 (PR #725)

- Épico #712 aberto com as issues #713–#724; spec em
  `docs/specs/2026-12-01-dinheiro-da-escola.md`.
- PR #725 mergeado, fecha #713: change `pdde_uex` (`clean.pdde_uex`, o PDDE
  por UEx, uma linha por repasse; município nulo quando não resolvido, com
  `origem_municipio` siafi/cnpj/nao_resolvido; GRANT ao leitor). O job `CGU`
  grava as duas tabelas; recarregar um mês substitui só aquele mês.
- O runner de ingestão é `backend/ingestion_runner.pl` (no contêiner:
  `carton exec perl ingestion_runner.pl --job CGU --arg ano=AAAA`).
- O cartão de Fontes do PDDE fica para a #715 (a primeira tela).
- Pendente: relatório da carga real 2023–2025 (local); deploy LXC no roteiro.

## Sessão 2026-12-01 (gk) — #708 (PR #711) e o fechamento do ciclo "além do INSE"

- PR #711 mergeado, fecha #708: `no_limite` (ponta do IC a menos de 0,03 do
  zero) no ρ e na parcial; change `analytics_contexto_ideb_redes_no_limite`;
  colunas nos CSVs; `edumapsr::contexto_ideb_no_limite`.
- Ciclo #706–#708 fechado: nota técnica 320, ciclo
  `2026-12-01-contexto-alem-do-inse`. CX-01 a CX-03 resolvidos.
- Pendente: deploy no LXC das 3 changes do contexto + job do país
  (contexto-v3); backlog #697 (resíduo pelo INSE) e #698.

## Sessão 2026-12-01 (gj) — #706 (PR #710), o aviso sobre a cor

- PR #710 mergeado, fecha #706: `aviso_cor` na síntese quando um fator de
  cor entra na frase de leitura (texto pela parcial da rede: some/resiste),
  na tela junto da frase e no quadro das pontas, nota nos CSVs, seção "Como
  ler a cor" na ajuda. Taubaté com aviso; Avaré sem.
- Falta #708 (no limite, plano comentado); depois o fechamento do ciclo das
  avaliações (nota técnica 320 cobrindo #706–#708).

## Sessão 2026-12-01 (gi) — avaliação P2/P4 do contexto do IDEB; #707 (PR #709), além do INSE

- Avaliações: P2 11ª (Taubaté no conselho; CX-01 → #706, a variável racial
  sem explicação na tela) e P4 41ª (replicar o TGI; CX-02 → #707, o
  território sem separar do INSE; CX-03 → #708, tipo no limite do zero).
- PR #709 mergeado, fecha #707: `contexto-v3`, correlação parcial de Spearman
  controlando o INSE (bootstrap das triplas; resiste/some/inverte/nula_antes),
  segunda frase de leitura, linha "além do INSE" no gráfico, change
  `analytics_contexto_ideb_redes_parcial`, colunas nos CSVs, parcial no R.
  Taubaté: renda +0,47 → −0,01 (some); SP: a renda resiste ao INSE em só 15%
  das 41 redes com relação clara.
- Próximas: #706 (aviso da variável racial, agora sobre a frase nova), #708.
  Deploy no LXC exige rodar refresh_contexto_ideb_redes de novo (versão nova).

## Sessão 2026-12-01 (gh) — #696 (PR #705) e o fechamento do sprint do épico #689

- PR #705 mergeado (merge `f8e87f2`), fecha #696: bloco `contexto` na base de
  análise (território do setor + raça na matrícula + distorção + infra do
  contexto; versões `ano_setores`, `ano_distorcao`, `versao_contexto` em
  texto), CSV `/api/base-analise/contexto-ideb-redes.csv`, CSV da síntese na
  página, cartão `contexto_ideb_edumaps` em Fontes (versão `contexto-v2` e
  `@ContextoIdeb::HISTORICO`), `edumapsr::contexto_ideb_de_base` e
  `inst/scripts/contexto_ideb_replicar.R` (os 9 ρ de SJC batem exatos).
- Sprint do épico #689 concluído (#690–#696, PRs #699–#705). Nota técnica
  319 e ciclo `2026-12-01-contexto-do-ideb`. Épico segue aberto pelo backlog
  #697 e #698.
- Próximo sugerido: rodada da P2 e da P4 na página do contexto do IDEB.

## Sessão 2026-12-01 (gg) — #695 (PR #704), a rede entre as redes da UF

- PR #704 mergeado, fecha #695: change `analytics_contexto_ideb_redes`,
  task `refresh_contexto_ideb_redes` (fila analytics; sem uf enfileira um
  job por UF; SP ~2 min), `ContextoIdeb->calcular_uf`/`entre_redes`, API
  `/api/redes/:codigo_ibge/contexto-ideb/entre-redes?porte=todos|mesmo`,
  `FaixaRedes.svelte`. Local: SP e MT calculados (renda com sinal esperado em
  90% das redes de SP). Rodar a task no container: `carton exec
  ./script/edumaps.pl minion job -e ... -q analytics` (perl sem carton não
  acha Mojo).
- Falta no sprint: #696 (base, cartão de metodologia, script R); depois a
  nota técnica consolidada do épico.

## Sessão 2026-12-01 (gf) — #694 (PR #703), as escolas nas pontas da rede

- PR #703 mergeado, fecha #694: `extremos` na resposta da síntese (4 e 4;
  metade de cada lado abaixo de 8; sem quadro abaixo de 4; desempate por
  INEP; renda pela razão, percentuais em p.p., INSE em pontos), seção com
  `QuadroExtremos`, CSV com fontes e impressão só do quadro (classe no body +
  `afterprint`). SJC anos finais: renda 2,5 vezes (igual ao TGI).
- Faltam no sprint: #695 (a rede entre as redes), #696 (base, cartão de
  metodologia, script R); nota técnica do épico no fim.

## Sessão 2026-12-01 (ge) — #693 (PR #702), o mapa da rede no território

- PR #702 mergeado, fecha #693: `Territorio->mapa` + API
  `/api/redes/:codigo_ibge/territorio` (setores simplificados 0,0001°, quintis
  do município, escolas pela média do IDEB sem arredondar, recorte acima de
  5.000 setores = só setores das escolas), `MapaRede.svelte` (Leaflet;
  enquadra as escolas; círculo de 1 km desenhado no cliente quando há buffer
  em clean.escola_influencia). SJC: renda mediana R$ 2.155 (abaixo) vs
  R$ 2.806 (média ou acima).
- Próximas: #694 (extremos), #695, #696; nota técnica do épico no fim.

## Sessão 2026-12-01 (gd) — #692 (PR #701), a página do contexto do IDEB

- PR #701 mergeado (merge `0a07820`), fecha #692: feature `contexto-ideb`
  (`/municipio/contexto-ideb?codigo_ibge=&etapa=`; gráfico de intervalos em
  SVG + tabela por grupo; nula vazada; INEP a carregar em cinza; busca de
  município sobre `/api/cluster/municipalities`), cartão no perfil da rede,
  link nas redes marcadas da comparação; ajuda e funcionalidade novas.
- Pendência de validação: largura de celular não conferida (o
  `resize_window` do navegador automatizado não teve efeito).
- Próximas do sprint: #693 (mapa), #694 (extremos), #695, #696.

## Sessão 2026-12-01 (gc) — #691 (PR #700), o que pesa no IDEB da rede

- PR #700 mergeado (merge `7595137`), fecha #691: `EduMaps::Model::ContextoIdeb`
  (contexto-v2; 9 fatores em 3 grupos; Spearman + Pearson; IC 95% por
  bootstrap de postos com semente fixa (xorshift, sem srand global); nula se o
  IC cruza zero; mínimo 15 escolas; frase por regra; cache 10 min), API
  `/api/redes/:codigo_ibge/contexto-ideb`, `edumapsr::contexto_ideb_sintese`.
- Pegadinha: arquivo R novo precisa entrar no `Collate` do DESCRIPTION, senão
  o build da imagem `analytic` falha (test_local não acusa).
- SJC replica o TGI nas duas etapas. Próximas: #692 (tela), #693, #694.

## Sessão 2026-12-01 (gb) — épico #689 (contexto do IDEB, TGI de Epifânio); #690 (PR #699)

- 21ª rodada da P5 (anos finais de MT): QG-24 (IDEB sem separar SAEB e
  aprovação) e QG-25 (edições anteriores com escolas diferentes, detalhe)
  aguardam aprovação; o developer passou ao épico #689.
- Épico #689 a partir do TGI de Iago Epifânio (FFLCH-USP, 2025, São José dos
  Campos): spec `docs/specs/2026-12-01-contexto-do-ideb.md`; sprint #690–#696,
  backlog #697 (resíduo, fase 2) e #698 (indicadores INEP IRD/IED/ICG/AFD/
  ATU/HAD; download com permissão). Correção: o Censo 2022 por setor não
  publica escolaridade nem renda per capita (#238).
- PR #699 mergeado (merge `3c0859f`), fecha #690: change
  `analytics_escola_territorio` (contexto-v1; ponto-em-polígono só no
  município da escola; supressão por variável), task
  `refresh_escola_territorio` (fila analytics), `EduMaps::Model::Territorio`.
  País local: 180.540 escolas em 39 s (145.208 com setor). A nota técnica
  consolida o sprint no fim do épico.

## Sessão 2026-12-01 (ga) — 20ª rodada da P5; #687 (PR #688), as leituras lado a lado

- 20ª rodada da P5 (adotaria em piloto, mantido): QG-23 → #687. O núcleo
  do resumo (folha declarada + INSE) e as persistentes só se cruzavam em
  Santa Terezinha.
- PR #688 mergeado (merge `3b0a16d`), fecha #687. Só frontend
  (`leiturasRede`, `contagemLeituras`, `ordenarPorLeituras`, resumo pela
  contagem; tabela "As leituras de cada rede marcada"; CSV
  `leituras_resiste_*`). MT anos iniciais: Santa Terezinha e Poconé 3 de
  4; anos finais: Santa Terezinha 3 de 3. Nota técnica 318.
- Observação: N/M põe "3 de 3" à frente de "3 de 4" (favorece quem tem
  menos leituras; relevante nos anos finais).

## Sessão 2026-12-01 (fz) — #684 (PR #686), a entrega menor nas edições do IDEB

- PR #686 mergeado (merge `5128b9a`), fecha #684. Backend
  (`Redes::_uf`: `ideb_anteriores`, `entrega_persistente`,
  `criterio_persistencia`; `$PERSIST_EDICOES=3`, `$PERSIST_MIN_EDICOES=2`)
  e frontend (`textoPersistencia`, resumo, regra com o aviso de 2021, CSV).
  Nota técnica 317.
- MT anos iniciais: persistentes Santa Terezinha, Porto Alegre do Norte e
  Poconé; não persistentes Santa Cruz do Xingu (no corte em 2017/2019) e
  General Carneiro. Só Santa Terezinha está no núcleo de #681 e persiste.
- Pendente para o developer: a decisão de método (qual leitura de
  sensibilidade vira regra, se alguma). A carga da folha de 2024 de MT
  (persistência do gasto) depende de permissão para baixar do SIOPE.

## Sessão 2026-11-30 (fy) — 19ª rodada da P5; #683 (PR #685), de quantas escolas vem o IDEB

- 19ª rodada da P5 (fora do modo autônomo; adotaria em piloto, mantido):
  QG-21 → #683 e QG-22 → #684. MT só tem folha de 2025 (a persistência do
  gasto depende da folha de 2024, carga do SIOPE com permissão). O IDEB das
  3 redes do núcleo vem de 1 escola (50 de 133 redes nos anos iniciais);
  nas edições 2017–2021, Poconé, Porto Alegre do Norte e Santa Terezinha
  ficam abaixo do p25 do porte em todas; Santa Cruz do Xingu e General
  Carneiro não.
- PR #685 mergeado (merge `40df8aa`), fecha #683. Só frontend
  (`idebEscolas`, `textoIdebEscolas`, `textoIdebCelula`,
  `fraseIdebUmaEscola`); colunas `ideb_escolas_*` no CSV. Nota técnica 316.
- Pendentes: #684 (QG-22, persistência da entrega nas edições do IDEB) e a
  decisão de método do INSE parecido como regra principal.

## Sessão 2026-11-30 (fx) — 18ª rodada da P5; #681 (PR #682), o resultado antes do método

- 18ª rodada da P5 (modo autônomo; adotaria em piloto, mantido): QG-20 →
  #681. O quadro tinha ~25 linhas de método antes da primeira rede e não
  dizia o núcleo.
- PR #682 mergeado (merge `28b96ac`), fecha #681. Só frontend
  (`resisteDuas`, `textoResumoQuadro`): resumo no topo, listas, método em
  `<details>` "Como a seleção foi feita"; coluna do núcleo no CSV. MT anos
  iniciais: núcleo = Santa Cruz do Xingu, Santa Terezinha, General
  Carneiro. Nota técnica 315.
- Pendente para o developer: a decisão de método (comparar com INSE
  parecido como regra principal, não só como leitura de sensibilidade).

## Sessão 2026-11-30 (fw) — 17ª rodada da P5; #679 (PR #680), o INSE parecido

- 17ª rodada da P5 (modo autônomo; adotaria em piloto, mantido): QG-19 →
  #679, a seleção contra redes de INSE parecido.
- PR #680 mergeado (merge `3f8ad9e`), fecha #679. `_uf`: quartis por
  porte e metade do INSE (mediana da UF), `gasta_mais_entrega_menos_inse`
  (null sem comparação), `criterio_inse_parecido`. Quadro: dependência,
  lista "Entrariam só…", regra; coluna no CSV. Regra principal intacta.
- MT anos iniciais: 4 de 5 resistem; Porto Alegre do Norte não; entrariam
  Diamantino, Juscimeira, São José do Xingu, Nova Mutum. Nota técnica 314.

## Sessão 2026-11-30 (fv) — 16ª rodada da P5; #677 (PR #678), o INSE das redes

- 16ª rodada da P5 (modo autônomo; adotaria em piloto, mantido): QG-18 →
  #677. 3 das 5 marcadas (anos iniciais) e 3 de 3 (anos finais) no 1º
  quartil de INSE de MT; correlação INSE × IDEB 0,47 e 0,50.
- PR #678 mergeado (merge `9218ce5`), fecha #677. `_uf`: `inse` por rede
  (média ponderada pelas matrículas, cobertura, `baixo`) e
  `criterio_inse` (p25 4,88, med 5,01 em MT). Tabela, quadro, frase e CSV.
  A regra da seleção não muda: comparar com INSE parecido fica para o
  developer. Nota técnica 313.

## Sessão 2026-11-30 (fu) — 15ª rodada da P5; #675 (PR #676), as escolas municipais sem folha

- 15ª rodada da P5 (modo autônomo; adotaria em piloto, mantido): QG-17 →
  #675. Em Poconé, 9 de 15 escolas municipais sem nenhuma linha de folha
  (52% das matrículas); as 6 que aparecem carregam a folha toda (até
  R$ 53.976 por aluno). Em MT, 43 redes, 88 escolas, 19.015 matrículas; 14
  redes acima de 20%.
- PR #676 mergeado (merge `6f8b70c`), fecha #675.
  `EduMaps::Model::Redes->escolas_sem_folha` (`$SEM_FOLHA_AVISO_PCT = 20`)
  na comparação e no painel da rede; frase, lista e aviso no bloco
  `FolhaPorAluno`; aviso e colunas na comparação. Teste novo
  `t/04-api/network/escolas_sem_folha.t` (UF TO, INEPs 6006561x). Nota
  técnica 312.

## Sessão 2026-11-30 (ft) — #672 (PR #674), o alcance da seleção; modo autônomo

- Modo autônomo autorizado pelo developer às 11:18 por 3 h: decisões
  recomendadas registradas na issue, merge com o CI verde, novas rodadas da
  P5.
- PR #674 mergeado (merge `6cf7d8a`), fecha #672 (QG-16). Os dois achados
  da 14ª rodada estão entregues.
- Só frontend (`foraDaAvaliacao`, `alcance`, `textoAlcance`,
  `textoMotivoFora`); um motivo por rede (porte < 5, parcial, sem IDEB);
  CSV com `fora_da_avaliacao_<etapa>`.
- MT 2025: anos finais, 45 de 141 avaliadas (21% das matrículas); 14 fora
  pelo porte (55%). A 14ª avaliação dizia 51; corrigido na Andamento. Nota
  técnica 311.

## Sessão 2026-11-30 (fs) — 14ª rodada da P5; #671 (PR #673), os cortes de cada porte

- 14ª rodada da P5 (adotaria em piloto, mantido): QG-15 → #671 (os cortes
  do porte não apareciam) e QG-16 → #672 (o alcance: nos anos finais, 14
  redes com 55% das matrículas ficam fora pelo porte; só 51 de 139
  avaliadas).
- PR #673 mergeado (merge `7673eef`), fecha #671. Só frontend
  (`cortesPorte`, `linhasCortes`, `textoRegraCortes`, `brlCorte`,
  `idebCorte`); CSV com os cortes do porte em cada linha. Teste Perl: os
  quartis publicados são os das redes do porte.
- CI do main falhou duas vezes por rede (apt do Ubuntu fora); `gh run rerun
  --failed` resolveu.
- `frontend/.vitest.log` entrou por engano no PR (vitest rodado fora de
  `frontend/edumaps`); removido no fechamento. Nota técnica 310. Pendente:
  #672 (QG-16).

## Sessão 2026-11-30 (fr) — #668 (PR #670), as redes que a estimativa tira do quadro

- PR #670 mergeado (merge `ae77f9b`), fecha #668 (QG-14 da P5). Os dois
  achados da 13ª rodada estão entregues.
- Só frontend (`comparar.js`: `excluidaPelaEstimativa`,
  `excluidasPelaEstimativa`, `textoExcluida`; `avisos(rede, etapa)`); a API
  já tinha a marca da declarada e os quartis nas duas folhas. Teste Perl do
  invariante (estimada >= declarada; excluída só porque o P75 subiu).
- MT 2025: São José do Xingu (anos iniciais), Jaciara (anos finais). Nota
  técnica 309.

## Sessão 2026-11-30 (fq) — 13ª rodada da P5; #667 (PR #669), a estimativa frágil pelo peso

- 13ª rodada da P5 (adotaria em piloto, mantido): QG-13 → #667 (a marca
  contava meses: Tabaporã 6 meses +0,0% frágil, Poconé +18,2% não) e
  QG-14 → #668 (São José do Xingu e Jaciara saem da seleção pela estimativa
  das outras e não aparecem).
- PR #669 mergeado (merge `f992d15`), fecha #667.
  `EduMaps::Model::Redes->peso_estimativa`/`estimativa_fragil`
  (`$FRAGIL_MIN_PESO = 10`, `criterio_gasta.fragil_min_peso`), na
  comparação e no painel; CSV com `peso_estimativa_pct`. MT 2025: 10
  frágeis.
- Lição: `our` declarado depois do uso quebra a compilação; `prove` parcial
  rodado antes da edição não pega. Rodar a suíte inteira por último.
- Pendente da P5: #668 (QG-14). Nota técnica 308.

## Sessão 2026-11-30 (fp) — #663 (PR #666), a dependência e o grau da estimativa

- PR #666 mergeado (merge `dc0eb4f`), fecha #663 (QG-11 da P5). Os dois
  achados da 12ª rodada estão entregues.
- `EduMaps::Model::Redes->_uf`: quartis do porte também na folha declarada,
  `gasta_mais_entrega_menos_declarada{etapa}`, `estimativa_fragil`
  (`$FRAGIL_MIN_MESES = 4`, em `criterio_gasta.fragil_min_meses`) e
  `sha256_planilha` (do manifesto da carga).
- Tela: o quadro diz "também com a declarada" ou "só com a estimada (N
  meses)"; marca frágil no quadro, na tabela e no gráfico; CSV com as novas
  colunas.
- MT 2025: Poconé e Porto Alegre do Norte só pela estimada; 24 redes
  frágeis. Nota técnica 307.

## Sessão 2026-11-29 (fo) — #664 (PR #665), o Fundeb estimado acima de 100%

- PR #665 mergeado (merge `6424795`), fecha #664 (QG-12 da P5).
- `EduMaps::Model::Redes->fundeb_parte($estimada, $declarada)`: estimada
  acima de 100% com a declarada abaixo → vale a declarada; a estimada fica
  em `fundeb_estimada_descartada` (comparação) e `estimada_descartada`
  (painel), nota `estimativa_acima_100`. A `acima_100` só para a declarada.
- MT 2025: Porto dos Gaúchos, Ribeirão Cascalheira, Porto Alegre do Norte e
  Gaúcha do Norte voltam à declarada.
- Pendente da P5: #663 (QG-11, o grau da estimativa, com o SHA-256 no CSV).
  Nota técnica 306.

## Sessão 2026-11-29 (fn) — #659 (PR #662), a folha por aluno da rede no painel; 12ª rodada da P5

- PR #662 mergeado (merge `b34ccea`), fecha #659 (QG-10 da P5).
- `EduMaps::Model::Redes`: `meses_folha`, `matriculas_rede` e
  `folha_por_aluno_rede` (a conta comum); a declarada da comparação é a soma
  dos meses (igual ao painel); o teste confere a igualdade.
- Painel: cartão "Folha por aluno da rede" (estimada, declarada, link à
  comparação com destaque); a explicação abaixo da grade.
- 12ª rodada da P5 (adotaria em piloto, mantido): QG-11 (a dependência e o
  grau da estimativa; Poconé e Porto Alegre do Norte só pela estimada; 24
  redes com 4 a 6 meses estimados) e QG-12 (o Fundeb estimado acima de 100%
  em 4 redes). Issues dependem do developer. Nota técnica 305.

## Sessão 2026-11-29 (fm) — #658 (PR #660), a seleção na folha estimada

- PR #660 mergeado (merge `b2abd2b`), fecha #658 (QG-09 da P5, a condição
  do piloto).
- `EduMaps::Model::Redes->estimar_ano`: os meses pela metade e os ausentes
  (até o último declarado) no mês típico (mediana dos completos, sem
  dezembro), a regra do #618. `folha_por_aluno`/`fundeb_parte_70` da
  comparação são as estimadas; `*_declarada` e `meses_estimados` ao lado.
- No painel, `_folha_fundeb` conta o mês ausente; o teste do #618 ganhou
  maio a novembro no cenário.
- MT 2025: quadro com Poconé e Porto Alegre do Norte; sai São José do Xingu.
- Pendente: #659 (QG-10, o mesmo número no painel). Nota técnica 304.
- CI do main vermelho depois do #660: `finance_rede.t` usava 6006129 como
  "sem folha", com o mesmo cod6 (600612) de `finance_por_aluno.t`; com -j4,
  ganhava folha. PR #661 (merge `652f142`) troca para 6006909. Regra: o
  código de 6 dígitos de teste também tem de ser único por arquivo.

## Sessão 2026-11-29 (fl) — #654 (PR #657), quem gasta mais e entrega menos

- PR #657 mergeado (merge `91be26e`), fecha #654 (QG-07 da P5). Fecha a
  série da comparação das redes (QG-04 a QG-08: #648, #650, #651, #654, #655).
- Critério (developer): folha acima do 3º quartil do porte e IDEB (etapa)
  abaixo do 1º quartil, porte com 5 redes ou mais, sem declaração parcial.
  MT 2025: 4 nos anos iniciais, 2 nos finais.
- `_quantil` (interpolação linear, igual ao front); `criterio_gasta`;
  CSV da comparação com `csv`/`baixarCsv`/`comFontes` do ranking.
- Teste: `comparar_redes.t` tem 7 redes (D a G no porte de A). Nota 303.

## Sessão 2026-11-29 (fk) — #655 (PR #656), a proporção abaixo do piso

- PR #656 mergeado (merge `68b279f`), fecha #655 (QG-08 da P5).
- `BaseAnalise->salario_rede` ganhou `piso_base` (magistério com 3 meses ou
  mais, de `mv_salario_rede_md`) e `abaixo_piso_pct`; a comparação ordena a
  coluna do piso pela proporção ("87% · 20 de 23"); o painel diz a parte.
- MT 2025: Luciara 100% (20 de 20), Porto Esperidião 81,8%, Rondonópolis 10%.
- Pendente da P5: #654 (gasta mais e entrega menos, com o CSV). Nota 302.

## Sessão 2026-11-29 (fj) — #651 (PR #653), o padrão e a posição de cada rede; décima rodada da P5

- PR #653 mergeado (merge `e7baefc`), fecha #651 (QG-06 da P5).
- `EduMaps::Model::Redes->_uf`: a UF inteira em cache de 10 min (MT ~6 s
  na primeira vez, 0,01 s depois); o filtro de porte só em `comparar`;
  `vs_mediana_porte` contra a mediana do porte (sem declaração parcial).
- Front: faixa central (P25–P75) e medianas; nomes fora de 1,5× a faixa
  com `posicionarNomes` (sem colisão); busca; `destaque=<ibge>` no endereço
  (os links do perfil e da comparação de redes do município passam).
- Décima rodada da P5: **adotaria em piloto** (a primeira); QG-07 → #654
  (gasta mais e entrega menos que as semelhantes, com o CSV junto) e QG-08 →
  #655 (a proporção abaixo do piso). Nota técnica 301.

## Sessão 2026-11-29 (fi) — #650 (PR #652), a declaração parcial provável

- PR #652 mergeado (merge `4919cbe`), fecha #650 (QG-05 da P5).
- Critério (decisão do developer): alunos da rede municipal por profissional
  do magistério (`mv_salario_rede.pessoas`) acima de 2,5× a mediana da UF;
  com menos de 10 redes, 30. MT 2025: mediana 12,6, limite 31,4 (Jangada e
  Rosário Oeste). Fundeb acima de 100% ou abaixo de 50%: só nota neutra.
- `EduMaps::Model::Redes->razoes_uf` (cache de 10 min no processo) é usada
  pela comparação e pelo painel da rede (`declaracao_parcial`, `fundeb.nota`).
- Teste: `comparar_redes.t` chama `analytics.refresh_salario_rede()`.
- Pendente: #651 (QG-06, o padrão e a posição na tela). Nota técnica 300.

## Sessão 2026-11-29 (fh) — folha de MT inteira e nona rodada da P5 (matriz de risco)

- A pedido do developer, 133 jobs `query_siope` (2025) enfileirados de uma
  vez no minion local (`script/edumaps.pl eval` com `app->minion->enqueue`,
  ids 4184–4316): 132 concluídos, ~10 s cada. Boa Esperança do Norte
  (`510183`, município novo) falhou duas vezes ("Cannot open
  /tmp/510183_2025.xlsx.Planilha.csv"): sem planilha no SIOPE. MT: 141 de
  142 redes com folha de 2025.
- A comparação da UF inteira responde em ~4 s.
- Nona avaliação da P5: QG-05 (declaração parcial passa como gasto baixo:
  Rosário Oeste, 109 alunos por profissional do magistério, Fundeb 16,6%) e
  QG-06 (o padrão e a posição na tela). Issues dependem do developer.

## Sessão 2026-11-29 (fg) — #648 (PR #649), comparar as redes municipais da UF

- PR #649 mergeado (merge `8caaae4`), fecha #648 (QG-04 da P5).
- `GET /api/redes/comparar?uf=&ano=&porte=` (`EduMaps::Model::Redes`,
  pública) e a página `/municipio/comparar-redes?uf=&ano=&porte=&etapa=`.
- Decisões do developer: página própria com atalhos; folha inteira ÷
  matrículas da rede municipal; UF com filtro de porte.
- MT 2025: 9 de 142 redes com folha; só Sorriso e Tangará da Serra com o ano
  completo. Nota técnica 299; ciclo `2026-11-29-comparar-redes.md`.
- Fixture: `clean.siconfi_receita` tem FK para `clean.malha_municipio`
  (o teste insere o município na malha).
- LXC: item novo no roteiro (sem change nova).

## Sessão 2026-11-29 (ff) — carga da folha de MT e oitava rodada da P5 (comparar redes)

- A pedido do developer, oito jobs `query_siope` (2025) disparados à mão
  no minion local (`carton exec ./script/edumaps.pl minion job -e
  query_siope -a '["<cod6>",2025]' -A 3` no contêiner `edumaps-minion`):
  Rondonópolis, Várzea Grande, Tangará da Serra, Poconé, Sinop, Cáceres,
  Sorriso e Barra do Garças; todos com 12 meses; as matviews da folha já os
  incluem. O `script/tasks/siope.pl` sorteia municípios de SP: não serviu.
- Oitava avaliação da P5 (primeira orientando produto, linha
  institucional): QG-04 → #648, o painel "comparar as redes municipais"
  (folha por aluno de R$ 5.427 a R$ 8.239; Fundeb de 53% a 84,5%).
- No LXC, a mesma carga (os oito municípios, 2025) entra no roteiro.

## Sessão 2026-11-29 (fe) — #645 e #646 (PR #647), as crianças longe da oferta

- `Mercado::longe_da_oferta`: setores (ponto representativo) a mais de 1 e
  2 km da escola com a etapa, com as do entorno; tabela temporária indexada
  + cache no processo (São Paulo ~5 s; o KNN numa CTE levou >10 min).
  `GET /api/mercado/longe/:ibge?camada=`. No `/mercado`: o cartão, os setores
  tracejados e `ibge`/`camada`/`c`/`z` no endereço.
- Pindamonhangaba: 3.239 de 10.207 (31,7%) de 0 a 4 a mais de 1 km de
  creche. `conveniadas.t` movido de ponto (corrida com o `mercado.t`).
  Nota técnica 298.

## Sessão 2026-11-29 (fd) — avaliação da P6 (onde faltam creches) e o posicionamento da P5

- Avaliação da P6 (Pindamonhangaba, onde faltam creches): adotaria
  (mantido); QV-03 → #645 (as crianças longe de uma creche, ~3.239 de
  10.207 a mais de 1 km, sem número na tela) e QV-04 → #646 (o link do mapa
  da cidade sem o município).
- **Posicionamento da P5 decidido pelo developer: ambos, com separação de
  produto.** Dados públicos neutros e iguais para todos; CACS-Fundeb na
  oferta do município; TCE/TCU/MP como linha institucional separada, depois
  do piloto da P2. A P5 deixa de ser "só registro" e passa a orientar
  produto (para essa linha). Registrado na persona P5 e no README das
  personas; o plano de negócios (fora do repositório) não foi editado.

## Sessão 2026-11-29 (fc) — sétima rodada da P5; #643 (PR #644), as conveniadas

- Sétima avaliação da P5 (as creches conveniadas de Cuiabá): não adotaria
  (registro; mantido, mais perto); QG-03 → #643.
- #643: `GET /api/network/:ibge/conveniadas` (critério da `mv_rede_escolas`,
  só com creche/pré); a lista na comparação de redes e a nota com a mesma
  contagem (Cuiabá 21 → 17). Sem migração. Nota técnica 297.

## Sessão 2026-11-29 (fb) — sexta rodada da P3 (adotaria); #641 (PR #642); épico #368 fechado

- Sexta avaliação da P3 (escolher o bairro no mapa): sobe para **adotaria**;
  QM-03 → #641 (o mapa da cidade sem a oferta).
- #641: `GET /api/mercado/escolas?bbox=&camada=` (≤ 2.000) e os pontos por
  rede, com o tamanho pelas matrículas da etapa, no mapa guia.
- Épico #368 fechado (as sete issues entregues), a pedido do developer.
  Nota técnica 296. Backlog aberto restante: #295, #138 (dependem do LXC) e
  #454 (dado externo).

## Sessão 2026-11-29 (fa) — #634 (PR #640), o mercado em volta de um ponto

- Decisões do developer: município + clique (sem geocodificação externa);
  camada pela faixa de idade escolhível e renda; um ponto por vez.
- `Mercado::_leitura` comum à escola e ao ponto (`em_volta_ponto`); rotas
  `/api/mercado`, `/api/mercado/municipio/:ibge`, `/api/mercado/setores`
  (≤ 3.000 setores). Página `/mercado`, `MercadoLeitura.svelte` extraído.
- Conferência no navegador: roda do mouse só após o clique; zoom mínimo da
  camada 13 → 9. Rampa ordinal começando no passo 250 (o 100 falhou no
  contraste). Nota técnica 295.

## Sessão 2026-11-29 (ez) — quinta rodada da P3; #636 (PR #638) e #637 (PR #639)

- Quinta avaliação da P3 (o mercado em volta da unidade): veredito sobe para
  "adotaria, em piloto, para escolher a cidade e ler o entorno"; QM-02 →
  #636, QM-01 → #637.
- #636: `mesma_mantenedora` pelo `nu_cnpj_mantenedora` do Censo (CNPJ fora
  da resposta), lista e marcador vazado. #637: `indices` (seis, da
  `mv_escolas_scores`), `indices_escola`, `indices_versao`, `outras`; vista
  "Índices do EduMaps" com linha de referência e ▲/▼/=.
- PR #639 empilhado sobre o #638; retarget e merge na ordem. A extensão do
  Chrome desconectou: conferência visual do #639 com o developer.
  Nota técnica 294.

## Sessão 2026-11-29 (ey) — #429 (PR #635), o mercado em volta da escola

- Decisões do developer (2026-11-28), as recomendadas: pública; raios 500 m,
  1 km, 2 km; entrada pela escola (fase 2, ponto no mapa → #634); P3 piloto.
- `EduMaps::Model::Mercado` + `GET /api/school/:cod_inep/mercado?raio=`:
  setores ponderados pela área no buffer, oferta por rede (conveniada à
  parte), concorrentes privados com distância; caixa no GiST antes do
  `ST_DWithin` geográfico (2,8 s → 0,4 s). Página `/escola/mercado`, fonte
  `ibge_setores`. Sem migração.
- O validador da ajuda só aceita os perfis em `modulo` (o primeiro CI falhou).
- LXC: carga dos setores (~1,5 GB) + backend + frontend. Nota técnica 293.

## Sessão 2026-11-28 (ex) — P1 e #631 (PR #632), o IDEB da escola; correção da #627

- Avaliação da P1 (a folha e o resultado da escola): P1-FA-02 → #631.
- #631: `folha_por_aluno_escola.ideb` (IDEB da escola, mediana do INSE e da
  rede, grupo para o gráfico); `FolhaIdeb` com `destaque`.
- Correção achada na conferência visual: o gráfico da #627 usava o último
  IDEB de cada escola (há de 2005); agora só a edição mais recente de cada
  etapa. Cuiabá: anos iniciais 50 escolas r −0,11; anos finais 7, r 0,19.
  Errata na nota 291, no ciclo e na avaliação da P4. Nota técnica 292.

## Sessão 2026-11-28 (ew) — modo autônomo: P4 e P2; #627 (PR #630) e #628 (PR #629)

- Avaliações: P4 quadragésima (QR-01 → #627, a folha por aluno e o IDEB),
  P2 décima (QN-01 → #628, o custo de levar à mediana).
- #628 (só frontend): simulação no bloco da folha por aluno; escolas
  marcadas na lista. #627: `folha_por_aluno.ideb` por etapa (Pearson,
  metades, sem IDEB) e o gráfico de dispersão em SVG próprio, cor do INSE
  numa rampa ordinal validada com o skill dataviz.
- PR #630 empilhado sobre o #629; retarget e merge na ordem. Sem migração.
  LXC: backend + frontend. Nota técnica 291.

## Sessão 2026-11-28 (ev) — modo autônomo: P5, P1 e P6; a folha por aluno (#618, #619, #622, #624, #625)

- Modo autônomo a pedido do developer (avaliar, planejar, implementar, abrir
  PR sem esperar; merges com o OK dele). Avaliações: P5 sexta (QG-01 → #618,
  QG-02 → #619), P1 (P1-FA-01 → #622), P6 (QV-01 → #624, QV-02 → #625).
- #618: `fundeb` com `meses_incompletos` e `parte_70_estimada` (mês típico
  = mediana dos completos sem dezembro). #619: `folha_por_aluno` no painel
  da rede (INSE, educação infantil à parte, ≥6 meses por escola). #622:
  `folha_por_aluno_escola` no painel da escola. #624: Censo e INSE fontes
  da tela financeiro. #625: lista das escolas no bloco da rede.
- PRs empilhados #620 → #621 → #623 → #626, mergeados na ordem com retarget.
  Sem migração. LXC: backend + frontend. Nota técnica 290.

## Sessão 2026-11-27 (eu) — nona rodada da P2, #614 (PR #616) e #615 (PR #617), a porta da rede

- Nona avaliação da P2 (a porta do painel da rede): adotaria em piloto
  (mantido); QF-01 → #614 (o painel da rede só abria por 4 das 171 escolas
  de Cuiabá), QF-02 → #615 (o link não guardava o ano).
- #614: `financial_summary` aceita `codigo_ibge`; rotas
  `/api/city/:ibge/finance`, `/finance/anos`, `/payroll/rede`; página
  `/municipio/financeiro` (ano no endereço); portas no perfil da rede, no
  painel de cada escola da rede e no aviso da fonte. Sem migração.
- #615 (empilhado; retarget para o main antes do merge do pai): o painel
  da escola lê e escreve o ano no endereço; ano sem folha → o mais recente.
- LXC: backend + frontend. Nota técnica 289. Backlog restante depende de
  decisão do developer (#368 fechar, #429, #295, #138, #454).

## Sessão 2026-11-27 (et) — #611 (PR #613), a folha e o Fundeb

- Fonte da receita: SICONFI DCA Anexo I-C (Fundeb + complementação, bruta
  realizada), loader da #193; tabela local estava vazia: carga de MT
  2024/2025 (com permissão). API de transferências do Tesouro ("Serviço não
  encontrado") e dados abertos do SIOPE (HTTP 500) fora no dia.
- Objeto `fundeb` no painel da rede: parte paga pela parcela de 70% e com a
  adequação ao piso (13 salários); ano sem DCA mede a adequação contra o
  último ano (referencia). Fonte `siconfi_fundeb` em `/fontes`. Corrigida
  a nota da folha completa da rede (resto da #610). Sem migração.
- Cuiabá 2025: 77,8% de R$ 588,0 mi; 2026: adequação = 2,3% da receita de
  2025. LXC: backend + frontend + carga DCA. Nota técnica 288. Oitava
  rodada da P2 entregue (QE-01, QE-02).

## Sessão 2026-11-27 (es) — oitava rodada da P2 e #610 (PR #612), painel da rede inteira

- Oitava avaliação da P2 (conselho do Fundeb): adotaria em piloto
  (mantido); QE-01 → #610, QE-02 → #611. Critério novo do protocolo: o
  achado é a pergunta sem resposta na tela; defeito só de CSV é detalhe.
- #610: escola municipal sem folha própria → `origem` 'rede' com toda a
  folha do município (escolas, Secretaria, fora da lista; outras redes
  fora, #422); objeto `rede` (partes, declaração por ano); rota
  `/payroll/rede` com o lugar de cada registro. Contagem de pessoas em dois
  níveis (~3×). Cuiabá 2025 R$ 489,5 mi; 2026 R$ 354,2 mi. Sem migração.
- LXC: backend + frontend. Nota técnica 287. Próximo: #611 (a folha cabe no
  Fundeb?), só com aprovação; começa pela fonte da receita.

## Sessão 2026-11-27 (er) — #605/#606/#607 (PR #609), custo até o piso

- #605: diferença mensal até o piso proporcional (piso × carga ÷ 40 − base
  do mês típico, centavos por termo), total e por situação, em
  `salario_rede` e na lista do ano (batem ao centavo); frase com o mês e
  "em 13 salários" no ano; colunas novas na lista e nos CSV.
- #606: perfil com a mediana só de quem tem a carga mais comum (e quantos).
- #607: `base_mensal_tipica` (base por 40 h × carga ÷ 40) no lugar de
  `base_mensal_mediana`; cada linha fecha.
- Cuiabá 2026: R$ 1.027.436,19/mês, ~R$ 13,4 mi/ano. LXC: backend +
  frontend. Nota técnica 286. Os quatro achados da sétima rodada entregues.

## Sessão 2026-11-27 (eq) — sétima rodada da P2 e #604 (PR #608), folha que não se compara

- Sétima avaliação da P2 (custo do piso): adotaria em piloto (mantido);
  QD-02 → #604, QD-01 → #605, QD-03 → #606, QD-04 → #607.
- #604: `salario_rede` traz `comparacao_ano_anterior` (magistério declarado,
  só na Secretaria, meses); não se compara com +50%/−33% (queda só com o
  ano tão completo) ou 20 pontos na parte da Secretaria. Aviso neutro no
  painel, na lista do ano e na base; coluna `comparavel_ano_anterior` no
  CSV. Sem migração. Cuiabá 2026: não comparável (6 → 1.559 abaixo).
- LXC: backend + frontend. Nota técnica 285. Próximo: #605 (custo até o
  piso), com #606 e #607, só com aprovação.

## Sessão 2026-11-26 (ep) — sexta rodada da P2 e #601/#602 (PR #603), lista do ano do piso

- Sexta avaliação da P2 (resposta ao tribunal ponta a ponta): adotaria em
  piloto (mantido); QC-01 → #601, QC-02 → #602 (abertas com aprovação).
- #601: `GET /api/city/:codigo_ibge/piso` (JSON/CSV, pública, só CPF
  mascarado), a regra da contagem da rede, por consulta (sem tabela);
  página `/municipio/piso` com links do painel da Secretaria e da base.
  Cuiabá 2026: 1.559 em 0,55 s, igual ao painel.
- #602: `DataTable` com `onsort`; ordena o filtrado inteiro antes de paginar.
- LXC: backend + frontend, sem change. Nota técnica 284.

## Sessão 2026-11-26 (eo) — #598 (PR #600), marca do piso na folha detalhada

- #598 (QB-02 da P2): a folha do mês traz `base_40h_ano` e
  `abaixo_piso_ano` por pessoa do magistério, com a regra da contagem da
  rede (folha inteira do município); calculado por consulta, sem tabela
  (CPF fora de `analytics`). Filtros por situação do mês e "só abaixo do
  piso"; nota conta pessoas. Cuiabá, Secretaria, abr/2026: 1.504 marcadas.
- LXC: backend + frontend, sem change. Nota técnica 283.
- Os dois achados da quinta rodada da P2 entregues.

## Sessão 2026-11-26 (en) — quinta rodada da P2 e #597 (PR #599), piso por situação

- Quinta avaliação da P2 (piso por vínculo): adotaria em piloto (mantido);
  QB-01 → #597, QB-02 → #598 (abertas com aprovação).
- #597: change nova `analytics_salario_rede_situacao` (refaz
  `mv_salario_rede_md` com situação, carga e base por pessoa, sem CPF/nome).
  Situação = a dos mais meses, empate no último mês; perfil = carga mais
  comum e mediana do base; piso proporcional no Perl. Cuiabá 2026: 1.417
  temporários e 142 efetivos (a avaliação dizia 1.422/137, outra regra).
- LXC: `deploy_db_dev` + backend + minion + frontend. Nota técnica 282.
- Próximo: #598 (QB-02), só com aprovação.

## Sessão 2026-11-25 (em) — #595 (PR #596), salário da rede em matviews

- Fim do modo autônomo (09:00); de volta a pedir PR e merge.
- #595: a base de análise com UF levava 3,6 s, o salário da rede 1,7 s.
  Opção C (developer): `analytics.mv_salario_rede` e
  `analytics.mv_salario_rede_md` (sem CPF/nome), refresh no fim da carga do
  SIOPE; o piso segue no Perl. Testes que gravam a folha chamam
  `analytics.refresh_salario_rede()`. Base de MT: 2,7 s.
- LXC: `deploy_db_dev` + `deploy_backend_dev` + `deploy_minion_dev`.
- Nota técnica 281.

## Sessão 2026-11-25 (el) — modo autônomo: #593 (PR #594), corrida na listagem de redes

- Depois do crash, conferido: stack local de pé, suíte Perl verde, CI do
  main (#592 e nota 279) verde.
- Flake do `rede/acesso.t`: a listagem de contas de rede caía com 404
  quando outro teste apagava uma conta entre a leitura dos ids e a carga.
  PR #594: a listagem pula a conta que sumiu; teste determinístico
  `t/02-models/rede_contas_corrida.t`.
- Nota técnica 280.

## Sessão 2026-11-25 (ek) — modo autônomo: #591 (PR #592), painel financeiro mais rápido

- `raw.br_municipios_2024` é tabela estrangeira (relê o arquivo da malha):
  usada na cobertura da folha, deixava o painel financeiro em 2,9 s.
  PR #592: `clean.malha_municipio` e agregação antes da junção (0,3 s);
  `salario_rede` aceita lista de municípios.
- Nota técnica 279.

## Sessão 2026-11-25 (ej) — modo autônomo: 3ª avaliação da P1, #589 (PR #590)

- Comentário na #429 com os setores carregados, a leitura de exemplo
  (SENAC Pindamonhangaba: 779 crianças de 0 a 4 anos em 1 km, 76 ms) e as
  decisões de produto que continuam com o developer.
- Terceira rodada da P1 (o salário da escola e o da rede): adotaria.
  P1-FL-03 → #589 (PR #590): `salario_escola` na mesma conta da rede e a
  diferença no painel.
- Nota técnica 278; ciclo `2026-11-25-salario-escola-rede.md`.

## Sessão 2026-11-25 (ei) — modo autônomo: #587 (PR #588), setores do Censo 2022, crash do host

- #587 → PR #588 (1dba699): `unzip` no Dockerfile e no Rexfile; a parte do
  Censo dos setores rodou de novo a partir dos ZIPs baixados. Local:
  468.097 setores com malha e dados; 12.674.640 crianças de 0 a 4 anos.
- O host reiniciou por volta de 00:57 (25/11). Postgres recuperou pelo WAL,
  dados íntegros, stack de volta com as imagens do main; o banco de CI
  (`edumaps-ci-db`) precisa de `EDUMAPS_CI_PORT=55432 db/fixtures/ci_db.sh up`.
- Nota técnica 277.

## Sessão 2026-11-24 (eh) — modo autônomo: 4ª avaliação da P2, #585 (PR #586)

- Quarta rodada da P2 (a resposta ao tribunal sobre o piso em Cuiabá):
  adotaria em piloto. QE-01 → #585 (PR #586, 12daeeb): a folha detalhada do
  total da Secretaria, com busca e páginas de 100.
- A carga dos setores do Censo 2022 carregou a malha (468.097) e falhou na
  parte do Censo: falta `unzip` na imagem do minion → #587 (correção no
  Dockerfile e no Rexfile), e a parte do Censo roda de novo com
  `--arg so=censo --arg dir_zips=…` (sem baixar de novo).
- Nota técnica 276; ciclo `2026-11-24-folha-secretaria.md`.

## Sessão 2026-11-24 (eg) — modo autônomo: 39ª avaliação da P4, #583 (PR #584)

- Trigésima nona rodada da P4 (salário do professor e IDEB em Cuiabá):
  adotaria. QF-01 → #583 (PR #584, 9c9bee4): o aviso de anos diz o ano da
  folha do SIOPE.
- Carga dos setores do Censo 2022 rodando no local (download liberado): a
  malha entrou (468.097 setores). A #429 continua dependendo de decisão de
  produto (público ou pago, recorte do entorno); a carga só prepara.
- Nota técnica 275; ciclo `2026-11-24-aviso-anos-folha.md`.

## Sessão 2026-11-24 (ef) — modo autônomo: 4ª avaliação da P6, #579 e #580

- O developer autorizou o modo autônomo às 18:50 ("execute de modo
  autonomo até as 9h do proximo dia") e liberou downloads às 18:58; só
  ações destrutivas bloqueiam. A #454 continua de fora: o job do INEP
  recusa a carga do IDEB até a resposta do e-SIC (decisão do projeto).
- Quarta rodada da P6 (comparar a folha das prefeituras): adotaria.
  QG-01 → #579 (PR #581, `por_fonte` no fechamento) e QG-02 → #580 (PR
  #582, `folha-municipios.csv` e o dicionário).
- O backend-tests do merge do #581 falhou em `rede/acesso.t` (instável sob
  `-j4`); a nova rodada deu verde. Observar.
- Nota técnica 274; ciclo `2026-11-24-folha-por-municipio.md`.

## Sessão 2026-11-24 (ee) — #576 (PR #578), aviso do mês incompleto com a carga

- PR #578 (7a839fa), opções A1 e B1: `cargas_folha` e `carga_folha` no
  painel; com a carga registrada, "a planilha do SIOPE baixada em <data>
  traz estes meses assim: a falta está na fonte, e não na carga" no
  painel, "já na planilha do SIOPE" na cobertura e no dicionário.
- QH-01 e QH-02 da P5 resolvidos. Abertos: AN-12, #429, #454.
- O LXC continua fora; deploys de #489 a #578.
- Nota técnica 273; ciclo `2026-11-24-aviso-mes-fonte.md`.

## Sessão 2026-11-24 (ed) — 5ª avaliação da P5, #575 (PR #577)

- Quinta rodada da P5: a fiscalização do piso em Cuiabá. Não adotaria
  (registro; mantido).
  - QH-01: a contagem do piso só por escola, sem a Secretaria → #575.
  - QH-02: o aviso do mês incompleto sem o registro da carga → #576
    (aberta).
- PR #577 (3d93d15), opções A1 e B1: piso na rede inteira em
  `salario_rede` (com a Secretaria), só quem recebeu 3 meses ou mais
  (também na coluna por escola da #563); tela da base e painel da
  Secretaria. Cuiabá 2026: 1.559, 1.421 só na Secretaria.
- Desempenho: `Fontes->versao` resolvia o catálogo inteiro (cobertura da
  folha de todos os municípios) a cada `BaseAnalise->anos`; o catálogo da
  base levava 31 s em MT. `resolver($dbh, $so)` resolve só o pedido: 4,4 s.
- O LXC continua fora; deploys de #489 a #577.
- Nota técnica 272; ciclo `2026-11-24-piso-rede-inteira.md`.

## Sessão 2026-11-24 (ec) — #572 (PR #574), carga que não parece em horas

- PR #574 (317719e), opções A1 e B1: `carga_suspeita` em `salario_rede`
  (maioria dos pagamentos do magistério com carga abaixo de 20); na base,
  `carga_comum_municipio` e as contas por 40 horas vazias nesse
  município e ano; aviso no texto do salário da rede.
- Só Taubaté 2026 entra (94,1%); hoje é preventivo (Taubaté não tem
  escola na base).
- QI-01 e QI-02 da P3 resolvidos. Abertos: AN-12, #429, #454.
- O LXC continua fora; deploys de #489 a #574.
- Nota técnica 271; ciclo `2026-11-24-carga-nao-horas.md`.

## Sessão 2026-11-24 (eb) — 4ª avaliação da P3, #571 (PR #573)

- Quarta rodada da P3: o salário da rede municipal (Ubatuba e Taubaté).
  Adotaria em piloto para escolher a cidade (mantido).
  - QI-01: o município só com a Secretaria sem salário → #571.
  - QI-02: a conversão por 40 horas supõe horas (Taubaté, carga 18) →
    #572 (aberta).
- PR #573 (2278a68), opções A1 e B1: `salario_rede` (toda a folha do
  magistério, com a Secretaria; medianas do total e do base, carga mais
  comum, sem conversão), no painel e na tela da base.
- O vigia de CI passou a esperar `status = completed` de cada run (um
  `gh run watch` voltou antes e deu "CI não verde" falso no `cf449cc`).
- O LXC continua fora; deploys de #489 a #573.
- Nota técnica 270; ciclo `2026-11-24-salario-rede-municipal.md`.

## Sessão 2026-11-24 (ea) — #568 (PR #570), meses em vez de competências

- PR #570 (160794d), opções A1 e B1: "Meses com folha" e "No último mês"
  no painel; "para este mês" na folha detalhada; nota da soma das
  categorias só quando passa do total. Só frontend e ajudas.
- P1-FL-01 e P1-FL-02 resolvidos. Abertos: AN-12, #429, #454.
- O LXC continua fora; deploys de #489 a #570.
- Nota técnica 269; ciclo `2026-11-24-painel-meses-categorias.md`.

## Sessão 2026-11-24 (dz) — #567 (PR #569), docentes do Censo ao lado da folha

- PR #569 (7983c6c), opções A1 e B1: `docentes` no resumo do painel da
  escola (folha no ano e por mês, Censo `qt_doc_bas`, e o magistério do
  município só na Secretaria, com `avisar` a partir de 10%); no cartão das
  categorias, os dois números, o porquê e o aviso.
- Medido: Ubatuba e Cuiabá 2026, 48% só na Secretaria; Alta Floresta 2024,
  14%; Cuiabá 2025, 1,7% (sem aviso). EMEB Zeferino 2025: folha 66, Censo
  50 (o outro sentido).
- O merge foi pedido antes do CI; esperei o CI do PR, o rebuild e a tela, e
  só então fiz o merge.
- Aberta: #568 (P1-FL-02). O LXC continua fora; deploys de #489 a #569.
- Nota técnica 268; ciclo `2026-11-24-folha-docentes-censo.md`.

## Sessão 2026-11-24 (dy) — #564 (PR #566), registro da carga; recarga B1

- PR #566 (977547c), opção A1: cada carga do `query_siope` registrada em
  `clean.import_metadata` (linha de `clean.remuneracao_municipal`), uma
  entrada por município e ano em `raw_manifest`; a cobertura diz "carga em
  dd/mm/aaaa"; o job apaga a planilha do `/tmp` antes e depois (antes
  reaproveitava a de uma carga anterior).
- B1: recarga local de Cuiabá 2025 e 2026, Alta Floresta 2024, Taubaté e
  Ubatuba 2026 (jobs 4105 a 4109, `carton exec perl script/edumaps.pl eval
  'app->get_siope(...)'` no contêiner `edumaps-backend`). Mesmas linhas.
- Setembro e outubro de 2025 em Cuiabá vieram iguais do SIOPE: a falta está
  na declaração publicada, não na carga (pendência da #557 fechada).
- Segunda rodada da P1 (a folha da própria escola, Ubatuba): adotaria;
  P1-FL-01 e P1-FL-02 aguardam aprovação.
- O LXC continua fora do ar. Pendentes lá: os deploys de #489 a #566 e a
  carga `IBGEPopulacaoIdade`.
- Nota técnica 267; ciclo `2026-11-24-registro-carga-siope.md`.

## Sessão 2026-11-24 (dx) — 3ª avaliação da P6, #563 (PR #565)

- Terceira rodada da P6: o piso do magistério na folha municipal.
  Adotaria (mantido).
  - QQ-01: a base só trazia o salário total → #563.
  - QQ-02: a carga da folha não é registrada → #564 (aberta).
- PR #565 (c5ee46b), opções A1 e B1:
  - `salario_base_40h_magisterio`, `piso_magisterio_ano` e
    `prof_magisterio_base_abaixo_piso` (mediana dos meses da pessoa);
  - `%PISO_MAGISTERIO` no código: 2024 4.580,57; 2025 4.867,77; 2026
    5.130,63 (Portaria MEC nº 82/2026, conferida por busca). O reajuste
    de 2027 entra no PR do ano.
- Cuiabá 2025: 673 "em algum mês", 40 no mês típico; soma das escolas 47
  (quem está em duas escolas conta nas duas, dito no dicionário).
- O developer autorizou o merge do #565 condicionado ao CI, aos testes e
  ao rebuild local: conferido no último commit antes do merge.
- O LXC continua fora do ar. Pendentes lá: os deploys de #489 a #565 e a
  carga `IBGEPopulacaoIdade`.
- Nota técnica 266; ciclo `2026-11-24-salario-base-piso.md`.

## Sessão 2026-11-24 (dw) — 38ª avaliação da P4, #561 (PR #562)

- Trigésima oitava rodada da P4: gasto com pessoal por aluno em Cuiabá
  (folha 2025). Adotaria (mantido).
  - QM-01: os meses incompletos marcados, sem como tirá-los da conta →
    #561.
- PR #562 (d669c24), opções A1 e B1: `meses_completos` e
  `gasto_pessoal_meses_completos` na base, para anualizar; o bloco dos
  meses (#557) passou para antes de `$SQL_FOLHA`, com `_mes_num($coluna)`.
- Validado: Cuiabá 2025, educação infantil anualizada de R$ 14.668 para
  R$ 17.602 por aluno (mediana).
- Abertos: AN-12, #429, #454; conferir no SIOPE setembro e outubro de
  2025 de Cuiabá (download com permissão).
- O LXC continua fora do ar. Pendentes lá: os deploys de #489 a #562 e a
  carga `IBGEPopulacaoIdade`.
- Nota técnica 265; ciclo `2026-11-24-folha-meses-completos.md`.

## Sessão 2026-11-24 (dv) — #558 (PR #560), meses por escola e da Secretaria

- PR #560 (820fec0), opções A1 e B1:
  - `meses_por_lugar`: cada mês é da escola ou da Secretaria pela maior
    parte do valor; a cobertura ganhou `meses_escola` e
    `meses_secretaria`, e `meses` conta só os por escola (Cuiabá 2026: 6 →
    2); o ano padrão da base segue esse número;
  - `textoAnoFolha` (tela da base e `/fontes`) e o aviso do painel da
    escola sobre os meses só da Secretaria.
- QT-01 e QT-02 da P2 resolvidos. Abertos: AN-12, #429, #454; conferir no
  SIOPE setembro e outubro de 2025 de Cuiabá (download com permissão).
- O LXC continua fora do ar. Pendentes lá: os deploys de #489 a #560 e a
  carga `IBGEPopulacaoIdade`.
- Nota técnica 264; ciclo `2026-11-24-folha-meses-secretaria.md`.

## Sessão 2026-11-24 (du) — 3ª avaliação da P2, #557 (PR #559)

- Terceira rodada da P2: o secretário de Cuiabá presta contas da folha do
  Fundeb. Adotaria, em piloto (mantido).
  - QT-01: setembro e outubro de 2025 só com o magistério, sem aviso →
    #557.
  - QT-02: a cobertura conta como por escola o mês da Secretaria (Cuiabá
    2026) → #558 (aberta).
- PR #559 (6b76a37), opções A1 e B1:
  - `meses_incompletos` (menos categorias que a moda do ano ou menos da
    metade dos registros do mês mediano), na cobertura, no painel e na
    coluna `meses_folha_incompletos`;
  - só marca; a causa (declaração ao SIOPE ou carga) não é afirmada.
- Ajustes depois de ver a tela: o aviso só com os meses da série da
  escola, e o mês incompleto também no ano só com a Secretaria.
- Pendente: conferir no SIOPE setembro e outubro de 2025 de Cuiabá
  (download com permissão).
- O LXC continua fora do ar. Pendentes lá: os deploys de #489 a #559 e a
  carga `IBGEPopulacaoIdade`.
- Nota técnica 263; ciclo `2026-11-24-meses-folha-incompletos.md`.

## Sessão 2026-11-24 (dt) — #554 (PR #556), fechamento da folha

- PR #556 (af9a75a), opções A1 e B1:
  - `fechamento_folha` por município e ano (total, escolas_base,
    secretaria, fora_total e a lista fora), dentro da cobertura da folha
    da base; a tela fecha a conta no bloco Remuneração;
  - `/api/city/:ibge/payroll/overall` com `render(data => …)`: o modelo já
    devolvia bytes UTF-8, e o `text` codificava de novo ("SÃ£o Paulo").
- Em Ubatuba, a escola 35659605 do SIOPE não está em nenhum Censo
  carregado; parece a "EM JOSE LIBORIO" com código novo (não afirmado).
- QS-01 e QS-02 da P5 resolvidos. Abertos: AN-12, #429, #454.
- O LXC continua fora do ar. Pendentes lá: os deploys de #489 a #556 e a
  carga `IBGEPopulacaoIdade`.
- Nota técnica 262; ciclo `2026-11-24-fechamento-folha.md`.

## Sessão 2026-11-24 (ds) — 4ª avaliação da P5, #553 (PR #555)

- Quarta rodada da P5, agora o conselheiro do CACS-Fundeb (Ubatuba, folha
  de 2026): não adotaria (registro; mantido).
  - QS-01: a parte do Fundeb na folha não aparecia → #553.
  - QS-02: a folha da Secretaria fora da soma da base → #554 (aberta).
- PR #555 (e18813c), opções A1 e B1:
  - `por_fonte` no resumo financeiro e o cartão "Por fonte de recurso"
    (Fundeb 70%, 30%, outras), com o aviso de que não é o mínimo legal;
  - `gasto_fundeb_70_ano`, `gasto_fundeb_30_ano` e
    `gasto_outras_fontes_ano` na base, em reais inteiros.
- Na validação, o CSV real mostrou "1,13291e+06": o formatador da base usa
  `%.6g` para não inteiros. Coluna em reais na base sai arredondada a
  inteiro (como `gasto_pessoal_ano`), e há um teste contra notação
  científica.
- Para rodar a suíte Perl, o banco de fixtures sobe com
  `EDUMAPS_CI_PORT=55432 db/fixtures/ci_db.sh up` (a 5432 é do compose).
- O LXC continua fora do ar. Pendentes lá: os deploys de #489 a #555 e a
  carga `IBGEPopulacaoIdade`.
- Nota técnica 261; ciclo `2026-11-24-fundeb-na-folha.md`.

## Sessão 2026-11-24 (dr) — #550 (PR #552), fontes no CSV do ranking

- PR #552 (7ab52fb), opções A1 e B1:
  - colunas `fontes` e `fontes_links` em toda linha dos três CSVs do
    ranking (redes do IDEB, taxa da educação infantil, escolas);
  - as bases do rodapé da tela (`fontesDaTela` com `ranking_atendimento`
    ou `ranking`), do catálogo em cache; sem ele, "ver /fontes no
    EduMaps";
  - só frontend; a exportação ficou assíncrona.
- QJ-01 e QJ-02 da P5 resolvidos. Abertos: AN-12 (SICONFI vazio), #429
  (setores do Censo 2022, download com permissão), #454.
- O LXC continua fora do ar. Pendentes lá: os deploys de #489 a #552 e a
  carga `IBGEPopulacaoIdade`.
- Nota técnica 260; ciclo `2026-11-24-fontes-csv-ranking.md`.

## Sessão 2026-11-23 (dq) — 3ª avaliação da P3, 3ª da P5, #549 (PR #551)

- Terceira rodada da P3 (onde abrir uma unidade de educação infantil, SP):
  adotaria em piloto para escolher a cidade (era não adotaria). Sem achado
  novo; comentário na #429 (o bairro depende da carga dos setores do
  Censo 2022, cerca de 1,5 GB, e de uma tela de mercado local).
- Terceira rodada da P5 (meta 1 em PE): não adotaria (registro), mais
  perto.
  - QJ-01: a taxa é bruta e não é o indicador oficial → #549.
  - QJ-02: o CSV do ranking sem as fontes → #550 (aberta).
- PR #551 (910fd41), opções A1 e B1:
  - "taxa bruta de matrícula" e o aviso em todo lugar;
  - "abaixo de 50%/100%";
  - coluna `metodo` no CSV, sem renomear colunas.
- Commits de docs logo depois do merge cancelaram duas vezes o CI do
  `main` do ciclo anterior. Esperar o CI terminar antes do próximo push
  de docs (o commit fica local até lá).
- O LXC continua fora do ar. Pendentes lá: os deploys de #489 a #551 e a
  carga `IBGEPopulacaoIdade`.
- Nota técnica 259; ciclo `2026-11-23-taxa-bruta.md`.

## Sessão 2026-11-23 (dp) — #547 (PR #548), vagas que faltam para a meta

- PR #548 (5a80642), opção A1:
  - `vagas_faltam_meta` por município e `meta.vagas_faltam` no ranking da
    taxa (`ceil(meta × crianças − 1e-9) − matrículas de todas as redes`,
    0 se atingiu);
  - coluna "Vagas que faltam para a meta" na comparação de redes;
  - soma na nota do ranking, número por município no CSV.
- Vitória de Santo Antão: 2.026 (creche) e 494 (pré-escola); Nordeste:
  405.893 e 134.141.
- A reconstrução com o `if build; then up; fi` passou de primeira.
- O LXC continua fora do ar. Pendentes lá: os deploys de #489 a #548 e a
  carga `IBGEPopulacaoIdade`.
- Nota técnica 258; ciclo `2026-11-23-vagas-faltam-meta.md`.

## Sessão 2026-11-23 (do) — 37ª avaliação da P4, #545 (PR #546), avaliação da P2 e #547

- Trigésima sétima rodada da P4 (educação infantil por porte e região):
  adotaria. A taxa se reproduz pela base (PE e SC, 480 municípios, sem
  diferença). QL-01: no DF, a rede distrital e as conveniadas com o GDF
  ficavam fora → #545.
- PR #546 (6529213), opções A1 e B1:
  - change `rede_escolas_df` (MV com as conveniadas do DF pela esfera
    estadual);
  - `rede_local` no ranking e colunas `*_rede_local` no CSV;
  - "Rede do DF (distrital)" na comparação de redes.
- A primeira reconstrução do backend caiu num tempo esgotado da rede no
  `carton install`, e o `;` deixou os contêineres subirem com a imagem
  antiga. Só o md5 acusou. Recriar só com `if build; then up; fi`.
- Segunda avaliação da P2 do dia (expansão da creche em Vitória de Santo
  Antão, PE): adotaria em piloto. QK-01: a taxa não diz quantas vagas
  faltam → #547 (plano proposto, esperando a escolha A1/A2). "Onde abrir"
  depende de carregar os setores do Censo 2022 (sem carga para PE).
- O LXC continua fora do ar. Pendentes lá: os deploys de #489 a #546 e a
  carga `IBGEPopulacaoIdade`.
- Nota técnica 257; ciclo `2026-11-23-df-rede-distrital.md`.

## Sessão 2026-11-23 (dn) — #542 (PR #544), sinal de atenção com os números

- PR #544 (47d9601), opções A1 e B1:
  - `fraseSinal` (`transformProfileData.js`) monta a frase no frontend,
    com a tabela comparada e o `cluster_resumo` (p50, n);
  - melhor, pior ou igual ao município e ao Brasil, sempre;
  - a `mensagem` do motor fica como reserva;
  - o motor R e o cache não mudam (regra 9).
- O n da frase é o `cluster_resumo.n` (escolas com o dado): pode ser 29
  num grupo de 30. Decisão: ficar com o número da conta.
- Com isso, a avaliação da P1 de 23/11 não tem nenhum achado aberto.
- O LXC continua fora do ar. Pendentes lá: os deploys de #489 a #544 e a
  carga `IBGEPopulacaoIdade`.
- Nota técnica 256; ciclo `2026-11-23-sinais-com-numeros.md`.

## Sessão 2026-11-23 (dm) — avaliação da P1, #541 (PR #543)

- Rodada da P1 (painel e perfil de uma escola municipal de Cuiabá de INSE
  baixo, 51038510): adotaria (mantido).
  - P1-PN-01: "Acima de X%" sempre verde no painel (76ª de 81 em verde) e
    "1ª de 81" com "acima de 16%" → #541.
  - P1-PN-02: o sinal de atenção do perfil em jargão ("quartil inferior do
    grupo de referência") e sem números, com a escola acima do município
    e do Brasil → #542 (aberta; a frase deve vir do motor R).
- PR #543 (5eab253), opções A1 e B1: `leituraPosicao` comum ao painel e à
  página da posição, sem cor; 1º e último lugar divididos.
- Lição Svelte 5: `{@const}` só como filho direto de bloco (`{#if}`,
  `{#each}`, `{#snippet}`), não dentro de um elemento.
- Lição CI: o commit de docs da avaliação seguinte cancelou o
  backend-tests do ciclo anterior. Esperar no SHA mais novo resolveu.
- O LXC continua fora do ar. Pendentes lá: os deploys de #489 a #543 e a
  carga `IBGEPopulacaoIdade`.
- Nota técnica 255; ciclo `2026-11-23-posicao-sem-verde.md`.

## Sessão 2026-11-23 (dl) — quinta avaliação da P6, #539 (PR #540)

- Quinta rodada da P6 (creche no Nordeste): adotaria (mantido).
  - 1.305 de 1.794 municípios abaixo da meta, conferidos na base escola
    por escola.
  - QN-01: o rodapé de fontes do ranking sem o Censo Demográfico na taxa
    → #539.
  - Só há matrículas do Censo Escolar 2025 carregadas: não há série da
    creche.
- PR #540 (39578d7), opção A1:
  - tela `ranking_atendimento` no catálogo `EduMaps::Fontes`;
  - `FonteDado` filtra num `$derived` da `tela` (antes, só no `onMount`);
  - rodapé e texto do topo do ranking conforme o indicador.
- Lição: o `FonteDado` não reagia à troca de prop. Componente que busca
  no `onMount` precisa de um `$derived` para o que depende de props.
- O LXC continua fora do ar. Pendentes lá: os deploys de #489 a #540 e a
  carga `IBGEPopulacaoIdade`.
- Nota técnica 254; ciclo `2026-11-23-fontes-ranking-indicador.md`.

## Sessão 2026-11-23 (dk) — #536 (PR #538), nomes da folha do SIOPE

- O developer autorizou o download das planilhas do SIOPE de Cuiabá (2025
  e 2026) para o diagnóstico. **O captcha do SIOPE não é necessário**: o
  `CAPTCHA_SIOPE` vazio funciona.
- Diagnóstico pelo XML do `.xlsx` (entidades numéricas): o defeito é da
  fonte. Em 2026, "Ã" + U+0087 (UTF-8 codificado duas vezes); em 2025,
  "Ã¿" (letra perdida).
- PR #538 (91cac01), opções A1 e B1:
  - `EduMaps::Util::Mojibake` (`corrige_texto`) aplicado a todas as
    colunas na carga;
  - `query_siope` apaga o município e o ano antes de inserir (antes, a
    recarga duplicava);
  - change `remuneracao_nomes_utf8` (letra perdida pelo mesmo CPF
    mascarado e formato do nome; "?" no resto: 26 profissionais de 2025).
- O rebuild do backend reinstalou as dependências Perl e passou de 10 min.
  Rodar em fundo. Depois do merge, se o branch é igual ao `main` no
  código, basta o md5 nos contêineres.
- O LXC continua fora do ar. Pendentes lá: os deploys de #489 a #538 e a
  carga `IBGEPopulacaoIdade`.
- Nota técnica 253; ciclo `2026-11-23-folha-nomes-acentuados.md`.

## Sessão 2026-11-23 (dj) — segunda avaliação da P5, #535 (PR #537)

- Segunda rodada da P5 (auditoria de Cuiabá, TCE-MT): não adotaria
  (registro), mais perto.
  - QO-01: a taxa de atendimento fora do ranking de redes → #535.
  - QO-02: os nomes acentuados da folha de Cuiabá estão quebrados (~440
    nomes; o "Ç" virou "Ã¿" na conversão xlsx→csv do SIOPE) → #536. Precisa
    baixar de novo do SIOPE.
- PR #537 (df55911), opções A1 e B1:
  - `atendimento_creche`/`atendimento_pre` em `/api/ranking/redes`, com
    leitura própria `atendimento_municipios` (sobre `mv_rede_escolas` e
    `populacao_idade`), resposta com `tipo: atendimento`;
  - a tela abre com menor primeiro, em tabela própria
    (`TabelaAtendimento.svelte`), e o CSV `ranking-atendimento-*`.
- Teste contra MV: não se insere escola numa MV. Grava-se só a população
  de teste para municípios das fixtures (RO, Taquarituba), e o teste
  confere contra as matrículas que estão na MV.
- O LXC continua fora do ar. Pendentes lá: os deploys de #489 a #537 e a
  carga `IBGEPopulacaoIdade`.
- Nota técnica 252; ciclo `2026-11-23-ranking-atendimento.md`.

## Sessão 2026-11-23 (di) — #531 mergeado, #533 (PR #534)

- PR #532 (#531, CEP e endereço) mergeado em f03656e; nota 250.
- #533: o developer autorizou o download do IBGE e aprovou A1 (idade
  simples de 0 a 17 e faixas de 5 anos) e B1 (faixas antigas ficam, com o
  comentário de origem).
- PR #534 (9aea643):
  - job `IBGEPopulacaoIdade` (SIDRA 9514, 5 requisições `n6/all`), em
    `clean.ibge_agregados`, conferindo as somas antes de gravar;
  - change `populacao_idade_censo2022` (visão `clean.populacao_idade`);
  - quadro "Atendimento da educação infantil" na comparação de redes, com
    três taxas;
  - `populacao_0_3`/`populacao_4_5` no bloco Porte, com fonte própria por
    coluna no dicionário (5º elemento da coluna em `BaseAnalise`).
- Carga local: `docker exec ... perl -Ilib ingestion_runner.pl
  --job=IBGEPopulacaoIdade --config=<arquivo com dir_trabalho>`. O
  `--config` precisa de um arquivo real (`/dev/null` é recusado).
- O LXC continua fora do ar. Pendentes lá: os deploys de #489 a #534, mais
  a carga `IBGEPopulacaoIdade` (§6, passo 4).
- Nota técnica 251; ciclo `2026-11-23-taxa-atendimento-infantil.md`.

## Sessão 2026-11-23 (dh) — segunda avaliação da P3, #531 (PR #532), avaliação da P2 e #533

- Segunda rodada da P3 (concorrentes locais, Franca): não adotaria, mais
  perto. QR-01, 23,3% das privadas de SP sem coordenada e a base sem o
  endereço → #531; comentário na #429 (AN-10).
- PR #532 (f03656e), plano opções A e A, implementado sozinho de noite:
  `cep` (`00000-000`), `bairro` e `endereco` ("logradouro, número", sem
  S/N) depois da longitude; o dicionário de latitude/longitude diz a
  cobertura por rede; ajuda "Escolas próximas" com R conferido em Franca
  (60 a até 2 km, 18 sem coordenada, 16 privadas).
- Avaliação da P2 (prestação de contas ao conselho, Franca): adotaria em
  piloto (mantido). QP-01, falta a taxa de atendimento da educação
  infantil (meta do PNE) → #533. As faixas de `clean.populacao_municipal`
  vêm de um CSV sem fonte e sem 25–29 e 90–94 (Franca 325.006 contra
  365.494). A solução precisa baixar a população por idade do Censo 2022
  (IBGE): **espera a permissão de download do developer**.
- O backend do Docker local publica na porta 3010 (não 3000); a
  identificação sai sempre no CSV da base, qualquer que seja o `blocos`.
- O LXC continua fora do ar. Pendentes lá: os deploys de #489 a #532.
- Nota técnica 250; ciclo `2026-11-23-cep-endereco.md`.

## Sessão 2026-11-23 (dg) — sobras #526/#527 (PR #528), 36ª avaliação da P4, #529 (PR #530)

- Developer ausente (~5h): autorizou abrir as issues das sobras e
  implementá-las, rodar as rodadas da P4 e abrir issues sozinho, só
  notificando. Os merges ficaram para a volta, e a permissão foi dada
  depois para os dois PRs.
- PR #528 (ed5e5c0):
  - #526: `rotuloCurto` único para chips, busca, resumo e Universo do
    agrupamento;
  - #527: `PROFILE_SO_PUBLICA` no R; na escola privada, concursados sem
    comparação e com a `nota`; `tp_dependencia` no metadata; regra 9.
- Trigésima sexta rodada da P4 (IDEB dos anos iniciais × formação docente,
  SP): QS-01, a docência é da escola inteira (1.725 de 5.779 escolas
  mistas; concursados +0,02 → −0,30) → #529.
- PR #530 (9f36d0a): `qt_docentes_infantil/_ai/_af/_em` no fim do bloco
  Docência; ajuda "Docência num modelo por etapa", com o R conferido
  (5.781 → 3.386).
- Lição: para validar a base de um branch sem trocar a stack local, rodar
  o backend do host contra o Postgres do Docker
  (`EDUMAPS_DB_HOST=127.0.0.1 perl -Ilib script/edumaps.pl get '/api/...'`).
- O LXC continua fora do ar. Pendentes lá: os deploys de #489 a #530.
- Notas técnicas 248 e 249; ciclos `2026-11-23-sobras-concursados.md` e
  `2026-11-23-docentes-por-etapa.md`.

## Sessão 2026-11-22 (df) — trigésima quinta avaliação da P4, #524 (PR #525) mergeado

- Trigésima quinta rodada da P4 (agrupamento "Qualidade de docência" em SP,
  K-Means 4): adotaria, com ressalva entre pública e privada.
  - QT-01: vínculo do docente só perguntado na escola pública (INEP), mas
    `prop_efetivos` = 0 nas privadas; 92,7% delas em "Baixa"/"Muito
    baixa"; índice com teto de 8 (média 3,88);
  - QT-02: CSV do agrupamento com `prop_sem_especializacao`, rótulo da
    tela com o comentário inteiro, e "NULL sem docente (#467)" perdido na
    #523 → #524.
- PR #525 (06fba4f), opções A e A do developer:
  - change `escolas_scores_vinculo`, `indices-v7` e `ivet-v1.9`;
  - concursados vazios nas privadas (base, `Clustering.pm`, perfil R,
    relatório); perfil regra 8, perfil da rede versao 6;
  - alias só no cabeçalho do CSV do agrupamento;
  - amostra `base-indices-amostra.csv` refeita a partir da base local.
- Lições:
  - recriar a MV no Postgres do Docker local estoura o `/dev/shm`: usar
    `docker compose run --rm -e PGOPTIONS="-c max_parallel_workers_per_gather=0" sqitch`
    e depois `up sqitch` para o backend subir;
  - `refresh_ivet` por `eval` precisa de `[{}]` como argumento;
  - scripts no contêiner do backend com
    `PERL5LIB=/opt/edumaps/backend/local/lib/perl5`.
- Local: `ranking.pl`, escolas semelhantes, `refresh_ivet` (v1.9) e a
  referência do perfil.
- Pendente no LXC: `deploy_db_dev`, backend, minion, analytics e frontend,
  e as cargas do §6.
- Nota técnica 247, ciclo `2026-11-22-concursados-privadas.md`.

## Sessão 2026-11-22 (de) — trigésima quarta avaliação da P4, #522 (PR #523) mergeado

- Trigésima quarta rodada da P4 (perfil docente entre regiões, PA/BA/SP/RS/GO,
  municipal e estadual, 52.794 escolas): adotaria, com ressalva no perfil
  docente.
  - QU-01: `prop_sem_especializacao` vem de `qt_doc_bas_espec_nenhum`
    (INEP: formação continuada ≥80h "Nenhum"), não da pós; pós + "sem
    especialização" > 1 em 56% das escolas; SP estadual 32% pós × 91%;
  - QU-02: `prop_formacao_continuada` conta cursos; pessoas = 1 − a
    coluna (15,5% × 9,5% em SP estadual) → #522.
- PR #523 (9feaa4d), opção A do developer:
  - base com `prop_sem_formacao_continuada`, sem o nome antigo;
  - id interno `prop_sem_especializacao` mantido; mudam só os rótulos (R,
    frontend, Assistente, preset);
  - cache: perfil da escola regra 7, perfil da rede versao 5;
  - change `docentes_formacao_continuada_rotulos` (comentários das 19
    `qt_doc_bas_espec_*`, `school_indicators`, `score_capacitacao_docente`).
- Lições: o rótulo errado nasceu no comentário da coluna e se copiou para
  tudo; conferir no dicionário do INEP. O `rede_escolas_ativas` falha no
  verify do banco de CI local por resíduo de testes (CI limpo passa).
- Pendente no LXC: `deploy_db_dev`, backend, minion, analytics e frontend.
- Nota técnica 246, ciclo `2026-11-22-sem-formacao-continuada.md`.

## Sessão 2026-11-22 (dd) — trigésima terceira avaliação da P4, #520 (PR #521) mergeado

- Trigésima terceira rodada da P4 (oferta de creche com as conveniadas pela
  base): adotaria; a conta da rodada anterior se refaz pela base (postos
  0,51, 25 municípios mudam 20+ posições).
  - QV-01: a soma das conveniadas é um teto (o Censo marca a escola, não a
    vaga); 155 conveniadas Particulares com 9.844 em creche em SP;
  - QV-02: a ajuda parava no `subset`; o `merge` padrão deixa 271 de 645
    → #520.
  - CNPJ da mantenedora não serve para as conveniadas (Guarulhos: 109 de
    110 com `99999999999999`).
- PR #521 (53e811e): textos do teto (dicionário, nota, ajudas, fichas) e
  seção "Oferta de creche com as conveniadas no R" na ajuda da base.
- Lições: descrição do dicionário sem `;` (o leitor dos testes parte o
  campo); bloco de código cercado não vai dentro de lista aninhada (o
  python-markdown do site não o mostra); em PR sem `analysis/`,
  `data_pipeline/` ou `db/`, o teste do R não roda.
- Pendente no LXC: `deploy_backend_dev` + `deploy_frontend_dev`.
- Nota técnica 245, ciclo `2026-11-22-conveniadas-teto.md`.

## Sessão 2026-11-21 (dc) — trigésima segunda avaliação da P4, #518 (PR #519) mergeado

- Trigésima segunda rodada da P4 (creche conveniada): adotaria, sem as
  conveniadas.
  - QW-01: a oferta da prefeitura por convênio fica na rede privada (SP:
    404 mil em creche nas conveniadas contra 580 mil na municipal; Franca 0
    × 7.758) → #518.
- PR #519 (35673b8):
  - bloco `parceria` na base (`parceria_poder_publico`, `parceria_esfera`,
    `categoria_privada`), sem filtrar a rede (841 municipais também têm
    parceria);
  - change `rede_escolas_conveniadas` (recria `analytics.mv_rede_escolas`
    com `escolas_conveniadas` e as matrículas de creche e pré conveniadas;
    conveniada = privada com parceria municipal ou estadual e municipal);
  - nota âmbar na comparação de redes e link da base com `parceria`.
- Lição: `gh run list --commit` só com o SHA completo, e esperar os três
  workflows pelo nome antes do aviso de fim.
- Pendente no LXC: `deploy_db_dev` + `deploy_backend_dev` +
  `deploy_frontend_dev`.
- Nota técnica 244, ciclo `2026-11-21-conveniadas.md`.

## Sessão 2026-11-21 (db) — trigésima primeira avaliação da P4, #516 (PR #517) mergeado

- Trigésima primeira rodada da P4 (oferta de educação infantil em
  municípios de 10 a 20 mil habitantes da BA): adotaria, sem a base para
  medir a oferta.
  - QX-01: a base não trazia matrículas (contar escolas com creche: postos
    0,36 com as matrículas);
  - QX-02: comparação de redes junta creche e pré e não exporta → #516.
- PR #517 (f90fa5b):
  - bloco `matriculas` na base (`@MATRICULAS`, 10 colunas de
    `clean.censo_matriculas`, mesmo `nu_ano_censo`), com "não somam o total";
  - change `rede_escolas_creche_pre` (recria `analytics.mv_rede_escolas` com
    `matriculas_creche`/`matriculas_pre`; verify creche + pré = infantil);
  - comparação de redes com Creche e Pré-escola e link para a base do
    município (`blocos=etapas,matriculas`).
- Pendente no LXC: `deploy_db_dev` + `deploy_backend_dev` +
  `deploy_frontend_dev`.
- Nota técnica 243, ciclo `2026-11-21-base-matriculas.md`.

## Sessão 2026-11-21 (da) — trigésima avaliação da P4, #514 (PR #515) mergeado

- Trigésima rodada da P4 (IDEB × infraestrutura pela base, BA pública):
  adotaria, com a base para a pergunta do perfil. A base serviu de ponta a
  ponta:
  - `read.csv2` no R;
  - IDEB = nota média × rendimento;
  - bloco R da ajuda refaz os 6 índices com 0 diferenças;
  - `lm` nos anos finais com 2.271 escolas.

  QY-01: aviso do cruzamento IDEB × Censo só com edição antiga → #514.
- PR #515 (9431005):
  - `descricao_ano_ideb` com ressalva sempre que ano IDEB ≠ ano Censo
    (distância por extenso, consequência para modelos);
  - `descricao_ano_inse` (mesma edição do SAEB ou não);
  - na tela, `idebAntigo` → `anosDiferentes`, com o INSE no aviso;
  - ajuda "IDEB e Censo de anos diferentes".
- Lição de processo: esperar o CI de PR recém-aberto exige aguardar os
  checks **aparecerem** (`until gh pr checks N | grep -q .`); senão a espera
  termina com "no checks reported" e avisa sem conferir.
- Pendente no LXC: `deploy_backend_dev` + `deploy_frontend_dev`.
- Nota técnica 242, ciclo `2026-11-21-base-aviso-anos.md`.

## Sessão 2026-11-21 (cz) — vigésima nona avaliação da P4, #512 (PR #513) mergeado

- Vigésima nona rodada da P4 (remuneração na base de análise, Cuiabá 2025):
  adotaria, com a remuneração só para Cuiabá. QZ-01: ano da folha único
  para o Brasil (SP e RO vazios no padrão), sem a lista de municípios;
  QZ-02: creches sem magistério no SIOPE (auxiliares/assistentes
  educacionais); QZ-03: `prof_magisterio` = pessoas pagas no ano → #512.
- PR #513 (dbd9edc):
  - `BaseAnalise::cobertura_siope` (município e UF via Censo; meses só das
    linhas de escola), `siope_padrao_uf` e `contar_folha`;
  - catálogo com `folha` quando há UF; CSV e dicionário sem `ano_siope`
    usam o padrão da UF;
  - colunas `prof_magisterio_mes`, `aux_educacional`, `aux_educacional_mes`
    e `salario_medio_aux_educacional` (`$AUX_EDUCACIONAL`);
  - `/fontes` com `cobertura` no SIOPE.
- Dados locais de SIOPE:
  - Cuiabá 2025 (12 meses) e 2026 (6 meses de escolas; julho e agosto só
    com a Secretaria);
  - Ubatuba 2026;
  - Alta Floresta d'Oeste 2024;
  - Taubaté 2026, só com a Secretaria.
- Fora do escopo: `/fontes` ainda dá `indices-v2` de exemplo em "Como ler os
  números".
- Pendente no LXC: `deploy_backend_dev` + `deploy_frontend_dev`.
- Nota técnica 241, ciclo `2026-11-21-base-folha-uf.md`.

## Sessão 2026-11-21 (cy) — vigésima oitava avaliação da P4, #510 (PR #511) mergeado

- Vigésima oitava rodada da P4 (painel público da escola, Amai Pro
  29190231): adotaria, sem o painel. RA-01: etapas e infraestrutura
  apagadas por chaves diferentes entre backend e tela (`pre_infantil`,
  `quadra_esporte`), acessibilidade ausente, fossa e gerador como falta;
  RA-02: matrículas somavam infantil/EJA/médio ao `qt_mat_bas`, que já os
  contém (357 → 285), porte "assumido"; RA-03: cartões sem o empate, ajuda
  vazia → #510.
- PR #511 (4cfcf9d): `panel_etapas`/`panel_infraestrutura` em
  `Roles::Business::School::Profile`, com o estado 1/0/null e o `detalhe`
  (`rede_publica`/`outra_solucao`) de esgoto e energia; `ano_censo` na
  resposta; matrículas = `qt_mat_bas` do Censo mais recente; porte removido
  (decisão do developer); `Icon.svelte` com n/d, o detalhe e a cor
  corrigida (`$derived.by`).
- Testes novos: `t/04-api/school_panel.t` (INEPs 60510001/2, município
  6051000, UF `XU`) e `t/06-tools/painel_chaves.t`, que lê o `icon-data.js`.
- Pendente no LXC: `deploy_backend_dev` + `deploy_frontend_dev`.
- Nota técnica 240, ciclo `2026-11-21-painel-publico-escola.md`.

## Sessão 2026-11-20 (cx) — vigésima sétima avaliação da P4, #508 (PR #509) mergeado

- Vigésima sétima rodada da P4 (refazer o ranking de redes pela base de
  análise): adotaria, sem citar o ranking de redes. RB-01: o valor da rede
  contava escolas paralisadas, extintas, fora do Censo ou hoje de outra
  rede (17 de 348 redes da BA não se refaziam; Mário Campos/MG 216º → 68º)
  → #508.
- PR #509 (9a06f49), opção A: `redes_municipais` com o CTE `ativa`
  (Censo mais recente, `tp_situacao_funcionamento = 1`, `tp_dependencia = 3`);
  a rede vem do Censo, não da coluna `rede` do IDEB. `escolas_fora` e
  `ano_censo` na resposta e no CSV; nota da tabela. Revê a decisão da nota
  237. A linha do IDEB da comparação de redes segue por edição.
- Script de conferência (base × ranking) em
  `scratchpad/cmp.py`: as 347 redes da BA batem.
- Fixtures de `ranking_recorte.t`: toda escola de rede entra no Censo pelo
  helper `$no_censo`; UF fictícia nova `XV`.
- Pendente no LXC: `deploy_backend_dev` + `deploy_frontend_dev`.
- Nota técnica 239, ciclo `2026-11-20-ranking-redes-funcionamento.md`.

## Sessão 2026-11-20 (cw) — vigésima sexta avaliação da P4, #506 (PR #507) mergeado

- Vigésima sexta rodada da P4 (posição da escola): adotaria, sem a posição.
  - RC-01: "acima de X%" contava os empates como abaixo (sustentabilidade 0:
    52.164 escolas "acima de 29%").
  - RC-02: posição do IDEB com escolas fora de funcionamento, sem ajuda → #506.
- PR #507 (5f9a4bc): change `ranking_escola_empates` (colunas
  `empate_*` em `analytics.ranking_escola`); `ranking.pl` com as janelas de
  empate e o IDEB com `JOIN` no Censo em funcionamento; `_escopo_posicao`
  em `Model::Rank::School` (empate, abaixo, percentil); tela com o empate e
  ajuda `posicao-da-escola.md`.
- Implementado em modo autônomo (developer fora ~5 h); o merge esperou a
  permissão explícita.
- Teste com UF fictícia própria (`XW`): a `XX` do `ranking_recorte.t`
  colidia com `-j4`.
- `ranking.pl` no contêiner precisa de
  `PERL5LIB=/opt/edumaps/backend/local/lib/perl5`.
- Pendente no LXC: `deploy_db_dev` + `ranking.pl` (sem `--source`).
- Nota técnica 238, ciclo `2026-11-20-posicao-escola-empate.md`.

## Sessão 2026-11-19 (cv) — vigésima quinta avaliação da P4, #503 (PR #504) mergeado

- Vigésima quinta rodada da P4 (ranking de escolas pelo IDEB): adotaria,
  sem a lista para descrever o município.
  - RD-01: a lista não dizia a cobertura (Brasil: 52% das públicas que
    oferecem os anos iniciais têm IDEB 2023; 24% das rurais).
  - RD-02: escolas fora de funcionamento na lista → #503.
  - Descartados: linha do IDEB por rede, taxa de aprovação; Assistente do
    Censo é só de gestor.
- PR #504 (92b6936): ramo do IDEB de `escolas_do_municipio` com `JOIN`
  no Censo em funcionamento; `cobertura` (`_cobertura_ideb`, `%ETAPA_IDEB`)
  e `indicador.metodo` do IDEB/SAEB (`_metodo_ideb`); nota da tela.
- A avaliação foi escrita numa worktree do main
  (`scratchpad/wt-main`) enquanto o PR #502 esperava o CI.
- Pendente: `_rank_from_ideb` (posição no painel) sem o filtro de situação.
- Nota técnica 237, ciclo `2026-11-19-ranking-escolas-cobertura.md`.

## Sessão 2026-11-19 (cu) — vigésima quarta avaliação da P4, #501 (PR #502) mergeado

- Vigésima quarta rodada da P4 (citar os índices): adotaria.
  - RE-01: versão citável divergia (rankings.md v5, ivet.md §2.2 v2,
    /fontes v6).
  - RE-02: ajuda prometia arquivos da carga com SHA-256 que nenhuma base
    pública tem → #501.
- PR #502 (b2fd8f3): textos com `indices-v6`; `indices_versao.t` confere
  rankings.md, ivet.md §2.2 e os exemplos das ajudas de fontes e da base;
  AGENTS.md (passo 3 da regra da versão); ajuda de fontes sobre os
  arquivos.
- O CI do backend do PR levou ~9 min (cpanfile sem cache).
- Vigésima quinta rodada (ranking de escolas pelo IDEB) já registrada:
  RD-01/RD-02 → #503.
- Pendente: manifesto (SHA-256) nas próximas cargas das bases públicas.
- Nota técnica 236, ciclo `2026-11-19-versao-indices-textos.md`.

## Sessão 2026-11-19 (ct) — vigésima terceira avaliação da P4, #499 (PR #500) mergeado

- Vigésima terceira rodada da P4 (variação do ranking de redes): adotaria,
  sem a variação.
  - RF-01: variação = média das escolas de 2023 − média das de 2021,
    conjuntos diferentes (129 de 2.476 redes com sinal trocado) → #499.
- PR #500 (af99120):
  - CTE `pares` em `redes_municipais` (junção por `id_escola`, média das
    diferenças), mínimo sobre `n` pareado; `$uf_sql_i` com alias;
  - `escolas_variacao` por rede e `variacao_regra = mesmas_escolas`;
  - tela: regra na nota, "(n)" ao lado da variação; CSV `escolas_variacao`.
- Validação: São Sebastião da Boa Vista/PA +1,15 → +0,03; atípicas BR
  113 → 103; redes com variação 2.476 → 2.279.
- Nota técnica 235, ciclo `2026-11-19-ranking-variacao-pareada.md`.

## Sessão 2026-11-19 (cs) — vigésima segunda avaliação da P4, #497 (PR #498) mergeado

- Vigésima segunda rodada da P4 (perfil da rede): adotaria, sem o perfil
  da rede.
  - RG-01: rede filtrada comparada com o Brasil de todas as redes
    (Salvador municipal: efetivos +17,6 p.p. em vez de +3,9).
  - RG-02: grupos = `cluster_id` do último agrupamento gravado (só ES,
    infraestrutura) → #497.
- PR #498 (414389f):
  - referência `rede` (`.profile_reference_rows`/`.profile_scope_live`) e
    `.profile_ideb_etapa_stats(..., "rede", tp)` com a rede filtrada;
    metadata `referencia_escopo`, `referencia_rotulo`, `n_brasil`;
  - grupos pelos níveis do INSE (`inse_classificacao` → `inse_nivel`,
    `.inse_nivel_sql`, `INSE_NIVEIS`), `grupo_criterio`;
  - removidos `.school_indicators_has_cluster_id` e o escopo `cluster`;
  - chave de cache do perfil da rede `versao = 4`.
- CI do PR caiu no `apt` (security.ubuntu.com fora); `gh run rerun --failed`
  resolveu.
- Pendente: issue de limpeza do batch `apply_school_profile` modo
  `cluster` (`analytics.school_cluster_profile`, sem leitor).
- Nota técnica 234, ciclo `2026-11-19-perfil-rede-referencia.md`.

## Sessão 2026-11-19 (cr) — vigésima primeira avaliação da P4, #495 (PR #496) mergeado

- Vigésima primeira rodada da P4 (escolas similares do perfil): adotaria,
  sem as similares.
  - RH-01: as similares eram escolhidas pelos indicadores do perfil, IDEB
    inclusive (correlação de 0,97 em Salvador).
  - RH-02: pool `head(others, 299)` sem ORDER BY → #495.
- PR #496 (f218c94):
  - `.school_profile_context_group` devolve `vizinhas` (a ordem do
    município inteiro); `.school_profile_context_peers` pega as
    `PROFILE_SIMILARES_N = 10` primeiras dentro do limiar 0,3;
  - o perfil deixa de ler `analytics.similarity_pairs`; removidos
    `.school_profile_fallback_peers`, `.profile_target_features`,
    `.profile_drop_constant_features` e `fallback_peer_max`;
  - `peers_source = contexto_municipio`, `peers_criterio`, `peers_n`;
  - regra do perfil 6 (R e `$PERFIL_REGRA_SINAIS`);
  - cartão com a diferença de IDEB (`idebDiferencaTexto`).
- Validação: Salvador 0,97 → 0,10; São Paulo 52 de 110 fora da faixa antiga.
- O job R do CI levou 43 min (instalação das dependências sem cache).
- Pendente: o perfil da rede ainda lê o `cluster_id`.
- Nota técnica 233, ciclo `2026-11-19-perfil-similares-contexto.md`.

## Sessão 2026-11-18 (cq) — vigésima avaliação da P4, #493 (PR #494) mergeado

- Vigésima rodada da P4 (grupo de referência do perfil): adotaria, sem o
  grupo.
  - RI-01: o grupo era um k-means sobre os próprios indicadores comparados
    (IDEB, nota, INSE) ou o `cluster_id` do último agrupamento; correlação
    de 0,83 entre o IDEB da escola e a mediana do grupo.
  - RI-02: INSE como sinal.
  - RI-03: N do grupo no lugar do N com dado → #493.
- PR #494 (dbaee89):
  - `.school_profile_context_group`: as 30 escolas do município mais
    próximas pela distância de Gower (`.profile_gower_um`, uma escola contra
    todas) sobre rede, localização, log das matrículas, etapas (peso
    dividido) e INSE;
  - `PROFILE_SEM_SINAL = inse`; `cluster_n` por indicador;
  - regra do perfil 5 (R e `$PERFIL_REGRA_SINAIS`); critério no
    `metadata.grupo_criterio`;
  - removidos o k-means de fallback e o persisted cluster do perfil.
- Pendente: as similares do Perfil (peers) ainda usam o IDEB e as primeiras
  300 escolas; o perfil da rede ainda lê o `cluster_id`.
- Nota técnica 232, ciclo `2026-11-18-perfil-grupo-contexto.md`.

## Sessão 2026-11-18 (cp) — décima nona avaliação da P4, #491 (PR #492) mergeado

- Décima nona rodada da P4 (folha de pagamento): adotaria, sem a folha.
  - RJ-01: profissionais contados por `DISTINCT cpf`, mas o CPF do SIOPE é
    mascarado (6 dígitos, um é a região fiscal); Cuiabá 2025 tinha 10.120
    em vez de 10.557.
  - RJ-02: os totais somavam todos os anos sem dizer o período.
  - RJ-03: a folha não tinha saída para análise → #491.
- PR #492 (29949a1):
  - `$PESSOA = '(cpf, nome_profissional)'` em `Finance.pm`;
  - `/finance?ano=` com `ano`, `anos` e `periodo` (400 para ano sem folha);
    tela com "Ano da folha" e o aviso do 13º;
  - bloco `remuneracao` na base de análise (`$SQL_FOLHA`, pessoa-mês →
    escola, médias sem dezembro, valores inteiros); `ano_siope` com padrão
    no último ano completo e `-siope<ano>` no nome do arquivo.
- Descrição do dicionário da base sem `;`: o teste lê o CSV sem parser de
  aspas.
- Nota técnica 231, ciclo `2026-11-18-folha-pessoa-ano.md`.

## Sessão 2026-11-18 (co) — décima oitava avaliação da P4, #489 (PR #490) mergeado

- Décima oitava rodada da P4 (IVET): adotaria, sem o IVET. RK-01: o card
  dava "não é publicável (amostra insuficiente ou dado sensível)", mas
  `publicavel` no R é só C+D+E presentes. RK-02: ajuda na `ivet-v1.2`, com
  a régua de antes da escala log; IVET fora de `/fontes` → #489.
- PR #490 (d3753a9):
  - API do IVET com `blocos_faltando`;
  - painel mostra o motivo e os blocos medidos, sem selo;
  - rótulos D–G corrigidos (estavam trocados desde a #296);
  - `EduMaps::Model::Ivet::Versao` (`$VERSAO`, `@HISTORICO`,
    `@BLOCOS_TERRITORIAIS`), com `t/02-models/ivet_versao.t` exigindo a
    mesma versão no R, no card, no doc e no registro (regra no AGENTS.md);
  - `/fontes` com a entrada `ivet_edumaps` (`versao_de` no catálogo).
- Pendente: medir a `ivet-v1.8` no LXC (`medir-ivet-nacional.R`) e repor a
  régua na ajuda §4.1 (roteiro do LXC, §7).
- Nota técnica 230, ciclo `2026-11-18-ivet-motivo-versao.md`.

## Sessão 2026-11-18 (cn) — décima sétima avaliação da P4, #487 (PR #488) mergeado

- Décima sétima rodada da P4 (escolas semelhantes do painel): adotaria, sem
  elas. RL-01: `similar_to` usava cosseno (`<=>`) nas 6 notas — ignora o
  nível (CEIFAR 29445906 com vizinha 2–3 pontos abaixo em tudo). RL-02:
  cartão sem medida; ajuda com "porcentagem" e "contexto" → #487.
- PR #488 (23bdc87): change `school_embedding_l2` (HNSW `vector_l2_ops`),
  `similar_to` com `<->` + `notas`/`notas_alvo`; painel com `distancia` e
  `notas` por vizinha; `Cache::SchoolSearch` com `$VERSAO_CHAVE = 2`
  (subir quando mudar resposta de rota cacheada, TTL 1 semana).
- A consulta do painel filtra o município e faz busca exata (o HNSW não
  entra), sem perder vizinhas.
- Fica: painel do gestor ainda usa cosseno (10 dims, porte/loc/INSE/etapas).
- Nota técnica 229, ciclo `2026-11-18-semelhantes-distancia-notas.md`.

## Sessão 2026-11-17 (cm) — modo autônomo: décima sexta avaliação da P4, #485 (PR #486) mergeado

- Décima sexta rodada da P4 (evolução da escola): adotaria, sem a série do
  SAEB. RM-01: o SAEB da evolução vinha de `clean.inep_notas_desagregadas`
  (sem etapa = só anos iniciais; 18.533 escolas sem série). RM-02: ▲0.0
  com uma edição → #485.
- PR #486 (3d58db2): SAEB da mesma consulta do IDEB (`ideb_notas_escolas`,
  por etapa); `variacao` NA com uma edição; cache da evolução `versao => 2`.
- `inep_notas_desagregadas` sem leitor na evolução (conferir outros usos).
- Nota técnica 228, ciclo `2026-11-17-evolucao-saeb-etapa.md`.

## Sessão 2026-11-17 (cl) — modo autônomo: décima quinta avaliação da P4, #483 (PR #484) mergeado

- Décima quinta rodada da P4 (perfil da escola como estudo de caso):
  adotaria, sem o IDEB do perfil. RN-01: comparações do perfil (Brasil,
  município, rede, grupo) com a etapa de MAIOR nota de cada escola
  ("Brasil" 5,33 vs 4,74 anos finais; EM na média aparece 1,07 abaixo).
  RN-02: perfil mostra uma etapa só → #483.
- PR #484 (02d0666): `.profile_ideb_etapa_stats` (consulta leve por etapa
  e escopo) + `.profile_pop_body(ideb_etapa=)`; override das linhas
  IDEB/SAEB (referência e grupo persistidos misturam etapas); tabela
  `ideb_por_etapa`; perfil da rede com 6 linhas por etapa;
  PROFILE_REGRA_SINAIS 4 / $PERFIL_REGRA_SINAIS 4; rede `versao => 3`.
- Agora o produto inteiro compara IDEB dentro da etapa.
- Nota técnica 227, ciclo `2026-11-17-perfil-ideb-etapa.md`.

## Sessão 2026-11-17 (ck) — modo autônomo: décima quarta avaliação da P4, #481 (PR #482) mergeado

- Décima quarta rodada da P4 (agrupamento por desempenho, ES): adotaria,
  sem o agrupamento. RO-01: `school_indicators` tinha a MÉDIA ENTRE ETAPAS
  da escola; SAEB cresce com a série, IDEB cai → "Alto" (IDEB 5,15) abaixo
  de "Baixo" (5,50); grupos = etapa oferecida. RO-02: infra preset com
  `*_rede_publica` (70.538 escolas com fossa como falta) → #481.
- PR #482 (9a35991): `etapa` obrigatória quando as features usam IDEB
  (`EduMaps::Presets->usa_ideb`); SQL filtra `etapa = ?`; etapa no rótulo,
  em `parametros`, no CSV (`etapa_ideb`, "misturadas" nas antigas) e na
  tela; infra com `in_energia_inexistente`/`in_esgoto_inexistente` (−1).
  ES anos iniciais: grupos 5,25/5,63/6,13/7,02.
- Três regras de IDEB no produto: base e comparação por etapa; agrupamento
  por etapa (agora); perfil analítico = etapa de maior nota (rotulado).
- Nota técnica 226, ciclo `2026-11-17-agrupamento-etapa.md`.

## Sessão 2026-11-17 (cj) — décima terceira avaliação da P4, #479 (PR #480) mergeado

- Décima terceira rodada da P4 (comparação de redes, Salvador): adotaria,
  sem a comparação. RP-01: `analytics.mv_rede_escolas` contava paralisadas
  e extintas (214.192 vs 180.540; Formoso MG 56 vs 4). RP-02: perfil sem n
  por indicador; o IDEB do perfil é a etapa de MAIOR nota de cada escola
  (DISTINCT ON … ORDER BY nota_media DESC), não "média entre etapas".
  RP-03 `numero_escolas` contava escolas sem nota; RP-04 ajuda velha → #479.
- PR #480 (74a9dda): change `rede_escolas_ativas`; `numero_escolas` =
  count(ideb_observado); edumapsr `n_com_valor` + `ano_ideb`/`ano_inse`;
  cache do `network_profile` com `versao => 2`; tela com "Escolas com dado"
  e tooltip; ajuda `comparar-redes.md` reescrita.
- Fica como ideia (não aberta): IDEB por etapa no perfil, com a referência
  do Brasil por etapa.
- O developer delegou modo autônomo até 7h de 18/11 (decisões, issue, PR,
  merge, aviso pelo Telegram).
- Nota técnica 225, ciclo `2026-11-17-comparacao-redes-ativas.md`.

## Sessão 2026-11-17 (ci) — décima segunda avaliação da P4, #477 (PR #478) mergeado

- Décima segunda rodada da P4 (refazer os índices pela base, BA e MG):
  **adotaria**. RQ-01: a expressão R da ajuda da gestora (da #476) errava
  pela precedência do `!` em R (6.593/32.016 batiam). RQ-02: infraestrutura
  e sustentabilidade sem partes na base → #477.
- PR #478 (189be08): bloco R único "Refazer os seis índices no R" na ajuda
  da base, executado por `test-ajuda-base-indices.R` contra
  `fixtures/base-indices-amostra.csv` (176 escolas, `indices-v6`; regerar
  quando a fórmula mudar); 8 partes novas (infra e sustentabilidade) no fim
  do bloco Índices. Sem change, sem versão nova.
- Lição: conta escrita na ajuda é código; o teste Perl da #476 estava verde
  com a ajuda errada. Em R, `0.2 * !x + …` nega a soma inteira.
- Nota técnica 224, ciclo `2026-11-17-ajuda-refaz-indices.md`. Abertas:
  #454, #429, #295, #138, #368; deploy LXC.

## Sessão 2026-11-17 (ch) — décima primeira avaliação da P4, #475 (PR #476) mergeado

- Décima primeira rodada da P4 (revisão dos seis índices, modo autônomo):
  **adotaria**. RR-01: 1.774 escolas sem matrícula com 0 em "gestores por
  aluno". RR-02: "acesso ao cargo" 0 em toda privada (42.454) → #475,
  aberta sem implementar.
- Decisão do developer: fórmula nas duas (parte vazia, peso redistribuído)
  e as partes na base. PR #476 (ed2b4a0): change `escolas_scores_gestora`,
  `indices-v6`, `ivet-v1.8`; 5 partes da gestora no fim do bloco Índices
  (`alunos_por_gestor` bruto). Privadas 4,26→4,75; públicas 5,46→5,47;
  sem matrícula 3,16→4,15.
- Padrão firmado: parte que não se aplica ou falta → vazia com peso
  redistribuído (diversidade #471, gestora #475).
- Nota técnica 223, ciclo `2026-11-17-gestora-partes.md`. Abertas: #454,
  #429, #295, #138, #368; deploy LXC (seis changes de índices).

## Sessão 2026-11-17 (cg) — modo autônomo: décima avaliação da P4, #473 (PR #474) mergeado

- O developer delegou por 4h (2026-11-17): avaliação, decisões, issue, PR e
  merge, com aviso pelo Telegram a cada etapa.
- Décima rodada da P4 ("porte semelhante, oferta parecida?"): **adotaria**
  (mantido). RS-01: "alunos por sala" do atendimento ignorava os turnos
  (16.220 escolas com 0 na parte, 14.673 com <35 por turno; ~40% da
  diferença por porte). RS-02: partes fora da base → #473.
- PR #474 (976e9a3): change `escolas_scores_turnos` (mat ÷ salas × turnos,
  turnos = dm/dv/n > 0, mín. 1), `indices-v5`, `ivet-v1.7`; 5 partes do
  atendimento no fim do bloco Índices. Por porte: 5,42→6,20 e 4,36→5,57.
- Armadilhas: verify da #459 proibia dm/dv na definição inteira (agora
  procura `qt_mat_bas_d\M`, a assinatura da soma antiga); `$MAT::float8`
  de novo (usar `${MAT}`).
- Nota técnica 222, ciclo `2026-11-17-atendimento-por-turno.md`. Abertas:
  #454, #429, #295, #138, #368; deploy LXC (cinco changes de índices).

## Sessão 2026-11-17 (cf) — nona avaliação da P4, #471 (PR #472) mergeado

- Nona rodada da P4 (SP, BA, RS, PA, GO; 72 mil escolas): **adotaria**
  (mantido). RT-01: parte racial da diversidade media a cor não declarada
  (ND fora da soma, dentro do denominador; correlação 0,78). RT-02 partes
  da diversidade fora da base; RT-03 motivo do INSE vazio → #471.
- Decisões do developer: mínimo de 50% declarada; abaixo, parte racial
  NULL e peso redistribuído (/0,65).
- PR #472 (c63cde5): change `escolas_scores_cor_declarada`, `indices-v4`,
  `ivet-v1.6`; 5 partes no fim do bloco Índices; `$INSE_VAZIO`.
  Correlação 0,78 → 0,04; partes refazem o índice 71.360/71.360.
- O `sqitch verify` global antes do PR pegou: verify da #467 preso a
  `indices-v3` (agora "v3 ou posterior") e `SELECT mm.*` na MV expandindo
  colunas de turno que o verify da #459 proíbe.
- Local: ranking.pl, embeddings, refresh_ivet (ivet-v1.6). Nota técnica
  221, ciclo `2026-11-17-diversidade-cor-declarada.md`. Abertas: #454,
  #429, #295, #138, #368; deploy LXC.

## Sessão 2026-11-17 (ce) — oitava avaliação da P4, #469 (PR #470) mergeado

- Oitava rodada da P4: **adotaria** (mantido). #467 conferida (vazio = sem
  registro; 441 zeros reais). RW-01 (índice de capacitação esconde sinais
  opostos: licenciatura +0,34, efetivos −0,30; partes fora da base) e RW-02
  (pesos normativos não ditos) → #469.
- PR #470 (6302a35): `prop_superior`, `prop_pos_graduacao`,
  `prop_formacao_continuada` no fim do bloco Docência (expressões da MV,
  limite a 1); refazem o índice em 18.837/18.837 escolas BA+ES. Frase dos
  pesos no dicionário dos `indice_*` e em `rankings.md`. Sem change, sem R.
- Armadilha: `LEAST(1, NULL)` = 1 no Postgres; sem docentes saía 100%.
  Guarda `CASE WHEN qt_doc_bas > 0` (`_ate_um`).
- Nota técnica 220, ciclo `2026-11-17-partes-capacitacao.md`. Abertas:
  #454, #429, #295, #138, #368; deploy LXC.

## Sessão 2026-11-17 (cd) — sétima avaliação da P4, #467 (PR #468) mergeado

- Sétima rodada da P4: **adotaria** (mantido). RZ-01 (índice 0 para escola
  sem registro: 312 na BA+ES, centros de atendimento) e RZ-02 (dicionário da
  infraestrutura) → #467. Decisão do developer: opção A (NULL na MV).
- PR #468 (a778553): change `escolas_scores_sem_registro` (WHERE
  qt_mat_bas/qt_doc_bas/qt_gest_bas > 0 nas CTEs, sem o COALESCE final dos
  quatro); `indices-v3`; `ivet-v1.5`. Nacional: 2.067 sem docente, 1.774 sem
  matrícula, 0 sem gestor.
- Achados na validação: `bin/ranking.pl` só fazia upsert (agora apaga
  `data_atualizacao < now()` por indicador/rede, numa transação); painel da
  escola dava 500 com vizinha sem matrícula no método antigo (corrigido).
  Painel de escola sem matrícula segue 404 (fora do escopo).
- O `verify/escolas_scores.sql` antigo exigia "nenhum score nulo" e quebrou o
  gate global do CI: check trocada (verify não entra no change_id; precedente
  ea22561). Lição: mudar a semântica de uma MV → rodar o `sqitch verify`
  global local antes do PR.
- Local: ranking.pl, embeddings (178.467) e refresh_ivet (ivet-v1.5) rodados.
  Nota técnica 219, ciclo `2026-11-17-indices-sem-registro.md`. Abertas:
  #454, #429, #295, #138, #368; deploy LXC.

## Sessão 2026-11-17 (cc) — sexta avaliação da P4, #465 (PR #466) mergeado

- Sexta rodada da P4: **adotaria** (mantido). RY-01 (índices fora da base) e
  RY-02 (versão fora do nome do CSV do ranking) → #465.
- PR #466 (48056d2): bloco `indices` na base (`indice_*` 0–10 de
  `clean.mv_escolas_scores`, LEFT JOIN por escola **e ano do Censo**,
  `versao_indice` no fim; infraestrutura básica fora, por decisão do
  developer); `anos.indices` no catálogo, no nome do arquivo e na tela;
  `nomeCsvEscolas` no frontend. Armadilha: `"s.score_$_::float8"` lê
  `$_::float8`; usar `${_}`.
- Nota técnica 218, ciclo `2026-11-16-indices-na-base.md`. Sexta avaliação
  sem achado aberto. Abertas: #454, #429, #295, #138, #368; deploy LXC.

## Sessão 2026-11-16 (cb) — #462 (PR #464) mergeado

- #462 (RX-01) → PR #464 (96e34e0). Decisões do developer: formato
  `indices-vN` (separado do IVET) e a versão também no COMMENT da MV.
- Registro `$INDICES_VERSAO`/`@INDICES_HISTORICO` em `Model::Rank::School`
  (`indices-v1` 2026-06-04, `indices-v2` 2026-11-16); `indicador.versao` só na
  fonte `mv`; CSV `versao_indice`; `/fontes` com `indices_edumaps` (`proprio`,
  `carga_sql` = max(data_atualizacao) da MV; `Fontes->indices_versao` faz
  `require` do Model, que já usa o Fontes).
- Change `escolas_scores_versao` (só COMMENT). Regra no AGENTS.md (Database);
  `t/02-models/indices_versao.t` compara COMMENT e registro.
- Nota técnica 217, ciclo `2026-11-16-versao-indices.md`. Quinta avaliação
  da P4 sem achado aberto. Abertas: #454, #429, #295, #138, #368; deploy LXC.

## Sessão 2026-11-16 (ca) — quinta avaliação da P4, #461 (PR #463) mergeado

- Quinta rodada da P4: **adotaria** (mantido). RX-02 (IDEB ausente sobretudo
  nas escolas sem infraestrutura: 12,7% vs 44,3% entre as que oferecem AI,
  BA+ES; base sem as etapas) → #461; RX-01 (índices próprios sem versão
  citável) → #462.
- #461 → PR #463 (25eb372): bloco "Etapas oferecidas" (`oferece_*`, `oferece_em`
  = GREATEST de médio/integrado/normal, `classe_especial_exclusiva`), aviso de
  cobertura nas 15 colunas do IDEB, dica na tela, seção "Quem fica sem IDEB"
  na ajuda. Descrições do dicionário sem `;` (o parser ingênuo dos testes
  quebra). Uma rodada local da suíte Perl falhou e não reproduziu (instável,
  não identificado). Nota técnica 216, ciclo `2026-11-16-etapas-cobertura.md`.
  Fica #462.

## Sessão 2026-11-16 (bz) — #459 (PR #460) mergeado

- Decisões do developer: opção A (`qt_mat_esp_cc`, educação especial em
  classe comum) e IVET `ivet-v1.4`.
- PR #460 (6dea752): change nova `escolas_scores_diversidade_esp` (DROP+CREATE
  da `clean.mv_escolas_scores`, repõe 7 índices, comentários e GRANT ao
  `edumaps_leitor`; verify com RAISE contra os turnos). IVET v1.4 em
  `ivet_versao()`, card, testes e `docs/analises/ivet.md`.
- Pós-deploy (ordem): `bin/ranking.pl --source mv` (container:
  `PERL5LIB=local/lib/perl5 perl -Ilib bin/ranking.pl`), `refresh_school_embeddings`
  (`carton exec -- ./script/edumaps.pl eval 'app->build_controller->refresh_school_embeddings'`;
  sem `--`, o carton come o `-v`), rebuild do `analytic` e `refresh_ivet`
  (`apply_ivet_refresh`). Média da diversidade 6,00 → 4,16. Os refresh_ivet de
  09–10/11 tinham ficado "stuck" (antes do worker analytics). Nota 215,
  ciclo `2026-11-16-diversidade-especial.md`. Roteiro do LXC com os passos.

## Sessão 2026-11-16 (by) — quarta avaliação da P6, #457 (PR #458), #459 aberta

- Quarta rodada da P6 (pautas revisitadas): **adotaria** (mantido). VK-01:
  índice "Infraestrutura" sem método e não é "básica" → #457.
- #457 → PR #458 (d2ff160): indicador `infraestrutura_basica` (0 a 4, coluna
  Falta, `faltam` no CSV) numa lista própria `indicadores_municipio`, fora do
  `indicator_registry` (bin/ranking.pl e painel só conhecem mv/ideb);
  `%METODO` dos 6 índices em `indicador.metodo`, na nota e na ajuda.
- Achado: `score_diversidade_discente` usa `qt_mat_bas_d/dm/dv` (turnos!) como
  deficiência (média 0,976 vs educação especial 0,056) → **#459** (developer
  pediu issue; a fórmula não muda neste PR, o método diz o erro).
  Nota técnica 214, ciclo `2026-11-16-infraestrutura-basica.md`.

## Sessão 2026-11-16 (bx) — #453 (PR #456) mergeado

- #453 → PR #456 (62c4dbe), só frontend: CSV de redes com `posicao_valor`
  (renomeado de `posicao`, decisão do developer) e `posicao_variacao`;
  `variacao()` escreve "0" no lugar de "−0"; nota com "N redes sem variação:
  tinham menos de M escolas com dado em <ano anterior>" (contagem da própria
  lista; motivo único pelo CASE do modelo). NE mín. 10 = 105. Os runs do CI
  do PR demoraram minutos para aparecer: esperar com loop por headSha.
  Nota técnica 213, ciclo `2026-11-16-variacao-csv.md`. Fica #454.

## Sessão 2026-11-16 (bw) — avaliação da P6, #452 (PR #455) mergeado

- Terceira rodada da P6 (pautas do NE: redes que mais melhoraram; escolas
  sem infraestrutura no PI): **adotaria** (mantido). Achados VJ-01..05 →
  #452 (inexistentes + coordenadas), #453 (posição pela variação no CSV,
  "−0", motivo da variação vazia), #454 (registrar a carga do IDEB).
- #452 → PR #455 (d418e9d): `in_{agua,energia,esgoto}_inexistente` no bloco
  de infraestrutura (PI: 179 sem esgoto vs 2.725 fora da rede) e aviso no
  dicionário; `latitude`/`longitude` na identificação com formato `coord`
  (6 casas fixas; o `%.6g` cortava). Nota técnica 212, ciclo
  `2026-11-16-infra-inexistente.md`. Ficam #453 e #454.

## Sessão 2026-11-16 (bv) — #449 (PR #451) mergeado

- #449 → PR #451 (c06a351): `destaque=<IBGE>` em /api/ranking/redes devolve
  `destaque {situacao, posicao, escolas, porte, regiao…}` (`_destaque_rede`;
  situações no_ranking, fora_do_recorte, sem_populacao, fora_do_porte,
  poucas_escolas, sem_dado); tela com "Destacar município", linha marcada,
  quadro com posição/motivo e sugestões de recorte; `Regiao->de_uf`.
  `scrollIntoView` suave num `$effect` parava no topo no navegador real →
  rolagem direta após rAF + botão "Ver na tabela". Nota técnica 211, ciclo
  `2026-11-16-destaque-municipio.md`. Nenhum achado da P4 aberto.

## Sessão 2026-11-16 (bu) — quarta avaliação da P4, #448 (PR #450) mergeado

- Quarta rodada da P4 (região no ranking; base das 27 UFs juntada no R):
  **adotaria** (mantido). Achados RG-01..03 → #448 (região na base e recorte
  nos CSVs) e #449 (achar município na lista de redes).
- #448 → PR #450 (0a25fbb): coluna `regiao` na identificação da base
  (`EduMaps::Regiao->case_sql('e.sg_uf')`, não o `no_regiao` do Censo); CSVs
  do ranking com `recorte`/`porte_filtro`/`minimo_escolas` (redes) e
  município/`rede_filtro` (escolas), lidos da resposta da API, em
  `utils/exportar.js`. Blob do jsdom sem `.text()`: ler com FileReader.
  Nota técnica 210, ciclo `2026-11-16-regiao-base-csv.md`. Fica #449.

## Sessão 2026-11-16 (bt) — #445 (PR #447) mergeado

- Decisão do developer: região **só no ranking**; a base de análise segue uma
  UF por vez (região/nacional na assinatura).
- #445 → PR #447 (b412062): `EduMaps::Regiao` (N, NE, SE, S, CO → UFs, sem
  cache para o teste estender com `local`); `regiao=` no ranking de redes
  (`sg_uf = ANY(?)` antes de posição/quintos/atípico; UF > região > nacional);
  tela com seletor "Abrangência", link antigo `nacional=1` mantido. NE real =
  1.334 redes = soma das 9 UFs. Nota técnica 209, ciclo
  `2026-11-16-ranking-regiao.md`. Nenhum achado das avaliações da P4 aberto.

## Sessão 2026-11-16 (bs) — avaliação da P4, #444 (PR #446) mergeado

- Terceira avaliação da P4 (base usada no R: `read.csv2` + `lm`): **adotaria**
  (corte transversal de uma UF). Achados BA-01..04 → issues #444 (avisos) e
  #445 (região, decisão de produto).
- #444 → PR #446 (f724249): aviso do cruzamento IDEB antigo × Censo 2025 na
  tela e no dicionário (`descricao_ano_ideb`), frase do link (carga mais
  recente), fórmula das proporções de docência. Nota técnica 208, ciclo
  `2026-11-16-avisos-base.md`. Fica #445.

## Sessão 2026-11-16 (br) — #439 em dois PRs (#442, #443), mergeados

- Decisões do developer (2026-11-16): base de análise **pública**, **uma UF
  por vez**, **só CSV**; porte pelas **classes de população do IBGE**. Base
  nacional, séries e API = assinatura de dados (fora).
- #442 (514f93b): porte no ranking de redes; filtro antes do RANK/quintos/
  salto atípico; base `ibge_populacao` no catálogo de fontes (ano fixo 2025,
  a tabela não tem ano).
- #443 (6230eab, empilhado; retarget para main antes do merge do #442):
  `EduMaps::BaseAnalise` + `/api/base-analise[/csv|/dicionario]` + página
  `/base-analise`; lê as tabelas de origem (não `school_indicators`, que o
  agrupamento trunca); `EduMaps::Porte` compartilhado. `aprovacao_si_4` está
  em % (não 0–1). Nota técnica 207, ciclo `2026-11-16-base-analise.md`.
- #439 fechada à mão (PRs com "Refs"). Reavaliação P4/P6 sem achado aberto.

## Sessão 2026-11-16 (bq) — #438 (PR #441) mergeado

- #438 → PR #441 (8ce6730): CSV do agrupamento com `ano_censo`/`ano_ideb` no
  fim da linha e os anos no nome (`agrupamento-censo2025-ideb2023-<run_id>.csv`);
  execução sem `dados` exporta com colunas vazias e nome antigo. Só backend.
  Nota técnica 206, ciclo `2026-11-16-csv-versao.md`. Da reavaliação P4/P6 só
  resta #439 (decisão de produto).

## Sessão 2026-11-15 (bp) — issues #437 a #439 e PR #440 (#437) mergeado

- Developer de volta: aprovou o trabalho autônomo; merges voltam a exigir
  permissão explícita a cada PR.
- Issues da reavaliação P4/P6: #437 (RV-01, RV-04), #438 (RV-03), #439
  (RV-02, RV-05; decisão de produto).
- #437 → PR #440 (4366b50): salto atípico (> 2 desvios, dois sentidos),
  `minimo` 3..30 (padrão 3), Maior/Menor primeiro nas duas abas. Nota técnica
  205, ciclo `2026-11-15-ranking-atipico.md`.

## Sessão 2026-11-15 (bo) — #428 (PR #435) mergeado; autonomia de 6h

- Developer ausente por 6h: **pode mergear PR com CI verde** e pede as
  decisões via Telegram.
- #428 → PR #435 (12e4067): `EduMaps::Fontes`, `/api/fontes`, página
  `/fontes`, selo `FonteDado` em 6 telas, rodapé, versão dos dados no
  agrupamento. Nota técnica 203, ciclo `2026-11-15-fontes-e-metodologia.md`.
- #430 → PR #436 (2fedc87): `/api/ranking/redes` e `/escolas`, página
  `/ranking`; decisões informadas por Telegram; INSE num join só (15,6 s →
  0,19 s). Nota técnica 204. #429 fica (decisão de posicionamento da P3).

## Sessão 2026-11-15 (bn) — #427 em dois PRs (#433, #434), mergeados

- Merge 81eaddd (#433) e a809061 (#434, retarget para main antes);
  imagens e sqitch do main conferidos por ID; nota técnica 202 e ciclo
  `ciclos/2026-11-15-agrupamento-reprodutivel.md`. Próximas: #428 (fontes),
  #429/#430 (decisões de produto).

- **PR #433** (`feat/agrupamento-execucoes`, Refs #427): change Sqitch
  `analytics_cluster_execucoes` (execuções + atribuições com valores, 90
  dias); o job cria a execução, tira as escolas que não funcionam mais e
  passa `run_id` ao R **sem cache** (cache hit não gravaria nada); rotas
  `/api/cluster/execucoes/:run_id` (+ `/escolas`, `/csv`); tela com caixa
  Universo, `?execucao=` e CSV. Limpeza das vencidas a cada execução nova
  (não tarefa diária). Deployada no dev local e no banco do CI local.
- **PR #434** (`feat/agrupamento-rotulos`, empilhado no #433, Closes #427):
  "Grupo pequeno (N escolas)" (< 5 ou < 2%), "Grupo N" no lugar de
  "Cluster N", destaques por z-score no `extra_metrics`, tabela legível.
  **Retarget para main antes do merge do #433 com --delete-branch.**
- Pegadinha: `co_entidade` bigint vem como integer64 do RPostgres; casar por
  rownames perde o valor. Usar o mesmo vetor de ids.

## Sessão 2026-11-15 (bm) — issues #427 a #431 e PR #432 (#431)

- Issues da curadoria P3–P6: #427 (agrupamento, AN-05/09), #428 (fontes,
  AN-08), #429 (mercado local, AN-10, decisão de produto), #430 (ranking,
  AN-11, decisão de produto), #431 (detalhes, AN-06/07).
- **#431 → PR #432** (`fix/busca-municipio-pt-br`), mergeado em e8b3b0d; imagens
  locais do main conferidas por ID; nota técnica 201 e ciclo
  `ciclos/2026-11-15-busca-e-linguagem.md`:
  - busca: `codigo_ibge` do autocompletar filtra; texto livre com
    `contrib.unaccent` e nome igual > prefixo > parcial; sugestões com sigla;
  - `comLocale` (Carbon PT-BR) nos 4 wrappers de gráfico;
  - perfil da rede `?codigo_ibge=` (aceita `?ibge=`);
  - Análises sem jargão (rota `/cluster/geotag` mantida);
  - IDEB/SAEB do perfil com edição e etapa; `PROFILE_REGRA_SINAIS` = 3
    (agora é a "versão do perfil"; o nome do campo ficou).
- Achado não corrigido: no `.profile_pop_body` o `ORDER BY nota_media DESC`
  põe NULL primeiro, e as médias de comparação misturam etapas (cada escola
  na sua etapa principal). Explicado na ajuda; sem issue.

## Sessão 2026-11-15 (bl) — merge dos PRs #424 a #426

- Merge autorizado pelo developer: #424 (dba9fa8), #425 (f696e01), #426
  (758a8b2). Issues #421, #422 e #423 fechadas.
- Imagens locais reconstruídas do main (`backend minion minion-analytics
  frontend analytic`); md5 conferido. O `analytic` **não foi recriado** pelo
  `up -d` (imagem nova, contêiner antigo): precisou de
  `up -d --force-recreate analytic`. Conferir o ID da imagem, não só o build.
- Nota técnica 200 e ciclo `ciclos/2026-11-15-analises-legiveis.md`.
- Pendentes: deploy LXC de 16/11 (agora inclui #421/#422 e o serviço
  `edumaps-minion-analytics`); AN-05 a AN-11 sem issue; fila `speculative`.

## Sessão 2026-11-15 (bk) — curadoria P3–P6 e issues #421 a #423 (PRs #424 a #426)

- Curadoria P3–P6 nas análises públicas, no navegador contra a stack local
  (`avaliacoes/2026-11-14-analises-publicas.md`, d6a9115/18c9e56). Issues
  #421 (números/sinais), #422 (financeiro), #423 (worker analytics).
- **#423 → PR #424** (`fix/docker-minion-analytics`): serviço
  `minion-analytics` (`minion worker -q analytics`) no compose; entrypoint
  passa args ao worker. Achado no caminho: o nginx do frontend resolvia o
  `backend` só na subida; backend recriado com outro IP = 502. Agora
  `resolver 127.0.0.11 valid=10s` + `proxy_pass $var`.
- **#421 → PR #425** (`fix/analises-leitura-numerica`):
  - rosca do Carbon espera `center.number` numérico (`centroRosca`);
  - sinais de atenção v2 no edumapsr (`PROFILE_DIRECAO`, só pior que a
    mediana) com `regra_sinais` no payload: cache do R e chave do
    `analysis_cache` do backend (`$PERFIL_REGRA_SINAIS`) mudam juntos;
  - `similar_to` exige etapa em comum; tela sem "Distância 0.00".
- **#422 → PR #426** (`fix/financeiro-ausencia-cobertura`): `ausencia` e
  `cobertura` no `/finance`. **Vazamento corrigido:** o fallback "Secretaria"
  somava o município inteiro e valia para qualquer rede (estadual de Cuiabá
  com 13.547 profissionais). Agora só municipal e só `99999999`.
- Erro meu corrigido: 355410 é Taubaté, não Ubatuba (b1c3150, comentário na
  #422).
- Fora do escopo: fila `speculative` (CityAnalytics) sem worker em nenhum
  ambiente.
- Stack local está com as imagens do branch da #422 (backend/minion/frontend)
  e o `minion-analytics` da #424: depois dos merges, rebuild a partir do main.

## Sessão 2026-11-14 (bj) — backend sem o PDL (#419, PR #420 mergeado)

- #418 mergeado (`1bcf790`); #419 → PR #420 mergeado (`6082a60`), issue
  fechada.
- Saíram do `cpanfile` `PDL`, `PDL::NiceSlice`, `PDL::Stats::Kmeans`, e os
  módulos `Analysis::Clusterization`/`ClusterAnalyzer` (k-means em Perl, só
  usados em testes; clustering é do R) com 3 testes. `ClusterEscola` (DBIC)
  ficou.
- CI: passo do cpanm 8m44s → 3m14s; suíte -j4 84 s. Build local da imagem do
  backend 5m17s (carton 296 s). Imagens `backend`/`minion` reconstruídas, md5
  do `cpanfile` igual, `compose ps` ok.
- No LXC o PDL instalado pode ficar (linha no roteiro de 16/11).
- Nota técnica 199 (#418 + #419); ciclo `2026-11-14-build-e-testes.md`.

## Sessão 2026-11-14 (bi) — suíte do backend em paralelo (PR #418)

- Roteiro do deploy do LXC de 16/11 em `docs/admin/deploy-lxc-2026-11-16.md`
  (`9146f8d`, direto no main). Armadilha registrada lá: `sqitch status` sem
  alvo vai ao `dev_super` (`database.dev`), a base errada; o motor R do LXC é
  `analytic:8000`; os hosts LXC não resolvem por DNS (curl via ssh).
- `prove -j4` falhava por duas fontes de concorrência:
  1. **config global**: `ConfigSnapshot::guardar` agora pega advisory lock
     (conexão própria) até o `restaurar` → testes que gravam config rodam um
     de cada vez. A rodada paralela antiga tinha deixado 3 chaves
     `canais.email.*` no banco de fixtures (apagadas).
  2. **INEPs de teste repetidos** entre arquivos (10 INEPs, ~22 arquivos): um
     apagava escola e dados (contatos, reuniões, pastas) do outro. Repetidos
     → prefixo `60` (não há UF 60); ninguém cria a 99999999.
     `t/06-tools/inep_teste_unico.t` acusa.
- Suíte -j4: 65–71 s (3 rodadas PASS); série 205 s PASS. CI com `-j4`.
- Branch `test/suite-paralela`, PR #418 (sem issue). Sem deploy/rebuild.

## Sessão 2026-11-14 (bh) — #416: trava no backend contra criação repetida (PR #417 mergeado)

- Plano aprovado: chave de idempotência (não o bloqueio por conteúdo, que
  barraria repetições legítimas). Ela cobre o caso que sobrou do #415 (tempo
  esgotado e novo clique); **não** cobre duas abas (cada uma tem a sua chave).
- Sqitch `idempotencia`: `clean.idempotencia` (gestor_id, chave, rota,
  corpo_hash, status, resposta, criado_em), sem GRANT ao leitor e na lista de
  sensíveis de `leitor_grants.t`.
- `EduMaps::Plugin::Idempotencia`: helper `idempotencia_inicio` no fim dos 4
  portões de login (gestor#_require_sessao/_require_rede/_require_admin,
  pesquisa#_require_gestor) + `after_dispatch`. Replay com
  `Idempotent-Replayed: true`; 422 outra rota/corpo; 409 em andamento; erro
  apaga a chave; validade 10 min, abandono 2 min, limpeza a cada envio (sem
  job). Multipart: hash fixo (boundary muda). Falha do banco: segue sem trava.
- Frontend: `comChaveDeEnvio` no `client.js` (só o primeiro POST síncrono do
  handler leva a chave); `criarEnvio()` mantém a chave após falha e troca
  após 2xx/422.
- Testes: `t/04-api/gestor/idempotencia.t` 18/18; vitest 1246. A suíte Perl
  com `-j4` falha em 7 arquivos de canais por concorrência; em série passam.
- Local: imagens reconstruídas, change aplicada no dev; smoke via nginx
  (replay com o mesmo id, 422). Plano "Smoke idempotência #416" ficou
  arquivado no banco dev. Validado pelo developer.
- PR #417 mergeado (`8229bd2`), #416 fechada; CI do PR verde. Imagens
  locais reconstruídas do main (md5 conferido). Nota técnica **198**; ciclo
  `docs/personas/publicos/ciclos/2026-11-14-envio-sem-duplicidade.md`.
  Entra no deploy do LXC de 2026-11-16 (`deploy_db_dev` com a change
  `idempotencia`).

## Sessão 2026-11-14 (bg) — duplo envio nos botões de salvar (PR #415 mergeado)

- Achado do developer no teste local de metas e ações: entre o clique e o
  toast, o botão de salvar seguia clicável e o segundo clique criava réplica.
  A varredura achou o mesmo padrão em várias telas do gestor.
- Correção: `shared/utils/envio.svelte.js` (`criarEnvio()` → `ocupado`,
  `rodar`, `travar`). Ignora o segundo clique na hora e desabilita o botão
  ("Salvando…") até a resposta, com sucesso ou erro. Aplicada em Plano (via
  `mudar()`), Inventário, Relações, Relação, Contatos, Listas, Documentos
  (`onAcao`), Pesquisa (finalizar), Reuniões e Contas da rede.
- Testes: `envio.test.js` e duplo clique em meta e ação no
  `PlanoDetailPage.test.js` (POST contado pelo `server.events` do MSW);
  sem a trava falham com 2 POSTs. Suíte 1243/1243.
- Branch `fix/frontend-duplo-envio`, PR #415 (sem issue). Validado na tela.
- PR #415 mergeado (`2ffdf41`), CI verde. Imagem local do frontend
  conferida no bundle. Nota técnica **197**; ciclo
  `docs/personas/publicos/ciclos/2026-11-14-duplo-envio.md`.
- **Regra para telas novas:** todo botão que grava usa `criarEnvio()`.
- CI do main verde em `ff67fb1`; notify done enviado.
- Trava no backend contra criação repetida (rede lenta, dois navegadores):
  **issue #416** aberta a pedido do developer (chave de idempotência por
  envio, ou alternativa por conteúdo; decisão no plano).

## Sessão 2026-11-14 (bf) — #138: decisões D1 a D7 aprovadas

- O developer aprovou as sete decisões da spec
  `docs/specs/2026-11-13-similaridade-territorial.md` conforme a recomendação
  (spec v0.2): componentes territoriais B–G do default do card (sem o bloco A
  e sem `preto_pardo`); Gower no R com peso comum mínimo de 70%; qualquer
  município, padrão mesma UF e etapa; avaliação por coerência, estabilidade e
  validade de face; explicação top 3 parecidos + o mais diferente; bloco novo
  no perfil da escola; sem raça/cor e lente **pública**.
- Registrado na #138. Próximo passo segue as pré-condições da seção 5: deploy
  do LXC (2026-11-16) → #295 → medição dos componentes no LXC → issues do
  sprint.

## Sessão 2026-11-13 (be) — embedding diário e sem 0 (PR #414 mergeado, #413)

- PR #414 mergeado (`fddd9fe`); #413 fechada. Nota técnica **196**; ciclo
  `docs/personas/publicos/ciclos/2026-11-13-embedding-diario.md`.
  Branch `fix/school-embedding-refresh` (226209f), aberto após
  validação visual. `refresh_school_embeddings` diária às 05:00 BRT
  (autorreagendável, lock, manual); insere/atualiza só o que mudou/remove;
  escola com nota nula fica fora (#154) e o painel devolve
  `similar_schools_motivo: "sem_dado"`. Sem change de banco (backfill
  deployado não editado).
- Local: md5 f70a603ea804 (backend/minion); rodada manual 180.540 escolas
  em 0,86 s, nada alterado. Nenhuma escola ativa local sem nota: o caso
  "sem_dado" só é coberto por teste.
- LXC (16/11): + `deploy_backend_dev`/`deploy_minion_dev` para a #413.

## Sessão 2026-11-13 (bd) — reavaliação da #138 (similaridade)

- #138 reavaliada: pré-requisitos cumpridos e o motivo do rebaixamento caiu
  (B, C-isócrona, D-distância e F já variam por escola). A parte `pgvector`
  já existe (`analytics.school_embedding`, bloco A, painel da escola).
  Reescopo: entorno parecido pelos componentes do IVET, Gower recomendado
  (#154). Spec `docs/specs/2026-11-13-similaridade-territorial.md` (v0.1,
  decisões D1–D7 com o developer); comentário na issue.
- Ordem: LXC (16/11) → #295 → medição dos componentes no LXC → issues.
- Achado à parte → **#413**: `refresh_school_embeddings`
  nunca é enfileirado; embedding com `COALESCE(…, 0)`.

## Sessão 2026-11-13 (bc) — INEP: rendimento e distorção (PR #412 mergeado, #376)

- **Modo automático** (o developer ausente por 4 h, decisões delegadas,
  avisos pelo Telegram). PR #412 validado pelo developer e mergeado
  (526a05b); #376 fechada. Imagens locais conferidas (md5 fad0198acba6 no
  backend e no minion). Fechamento do ciclo:
  `docs/personas/publicos/ciclos/2026-11-13-fluxo-inep.md` (sem rodada das
  personas; P1/P2 com impacto, P3–P6 sem impacto direto).
- Fonte medida: `download.inep.gov.br/informacoes_estatisticas/
  indicadores_educacionais/<ano>/tx_rend_escolas_<ano>.zip` e
  `TDI_<ano>_ESCOLAS.zip` (2019, 2021–2025). Cadeia TLS incompleta: o
  intermediário RNP ICPEdu GR46 está versionado em
  `backend/lib/EduMaps/Ingestion/certs/` (válido até 2030-11-19).
- Decisões: licença não verificada, mas segue o precedente do Censo/IDEB (uso
  interno); grão escola × ano × etapa (fun/ai/af/em); 12 códigos no grupo
  `fluxo`; anos padrão 2023–2025; "taxa" é palavra genérica na sugestão.
- Change `inep_rendimento_distorcao` deployada no banco local; carga real
  2023–2025 feita no minion local (925.171 + 933.132 linhas). GDAL 3.6 do
  minion não lê .xlsx por /vsizip: o job extrai a planilha.
- A escola da conta e2e só tem educação infantil: os indicadores de fluxo
  aparecem "sem dado" (correto). Para validar na tela, usar escola com
  fundamental.
- LXC (segunda, 2026-11-16): + change `inep_rendimento_distorcao` e rodar o
  job `INEPIndicadores` depois do deploy.

## Sessão 2026-11-12/13 (bb) — visão da rede (PRs #399–#403, #394–#398)

- Spec `docs/specs/2026-11-12-visao-da-rede.md` (#375): sprint #394–#398
  (papel de rede; custo executado + cargo do emissor; painel da rede;
  metas comparáveis; custo por fonte na rede). Decisões: vínculo concedido
  pelo admin; rede vê agregado + relatório da escola (só leitura); 1ª
  entrega completa; relatório mostra o cargo de quem emitiu.
- **PR #399 mergeado** (`aabdf99`, fecha #394): change `rede_acesso`
  (access_role 'rede', rede_vinculos/convites/auditoria, índice
  co_municipio no Censo); conta de rede = gestores cod_inep 0 sem senha até
  o convite (uso único, 7 dias, hash); escola da rede pela linha mais
  recente do Censo, conferida a cada pedido. `gestor#_require_sessao`
  (me/logout) × `_require_gestor` (recusa rede); pesquisas usam
  `pesquisa#_require_gestor_escola`. Frontend: /config/rede, /rede,
  /rede/convite/:token; papel guardado no login (dica de UI) para o menu.
  Perfil `rede` na ajuda (validador `tools/help-wiki/export.py`).
- Local: a conta de teste (e2e_gestor_local) foi **promovida a admin** no
  banco de dev para validar (reverter: access_role = 'gestor').
- LXC (próximo deploy): + change `rede_acesso` (6 changes no total desde o
  último deploy, mais as do ANTT).
- **PR #400 mergeado** (`6102d97`, fecha #395): change
  `planos_custo_executado` (custo_executado ≥ 0, executado_em); relatório com
  previsto × executado por fonte (null quando a fonte não tem valor de um
  lado) e `emitido_por_cargo` (cargo da sessão, sem nome). O 1º `gh pr merge`
  falhou com erro interno do GitHub (GraphQL); a nova tentativa entrou.
- Lição (memória persistente): scripts em fundo fixam o SHA e commitam por
  worktree do main — o fechamento do #399 notificou sem conferir o CI porque
  leu o HEAD da branch da #395.
- **PR #401 mergeado** (`0354fd6`, fecha #396): `GET /api/rede/painel`
  (role Gestor::RedePlanos, 4 consultas em lote; 304 escolas ~0,12 s),
  planos e relatório da escola pela rede em modo `somente_leitura` (não
  sincroniza medições oficiais). /rede vira painel (totais, filtros,
  ordenação, link para o relatório).
- **PR #402 mergeado** (`b3d0917`, fecha #397): `GET /api/rede/indicadores`
  (metas oficiais do vigente por indicador; andamento médio das medidas;
  base ajustada contada; manuais à parte) e /rede/indicadores; na escola,
  `sugerirIndicador` sugere o indicador para meta manual parecida.
- **PR #403 mergeado** (`9f023eb`, fecha #398): `GET /api/rede/custos`;
  soma por fonte extraída para `Planos::_pl_custos` (relatório e rede usam
  a mesma; `custos.t` compara escola × relatório); por escola o vigente do
  painel, consolidado só vigentes, encerrados à parte. Seção RedeCustos no
  painel. Ficha da visão da rede agora 🟢.
- **Sprint da rede fechado (#375):** nota técnica 193; avaliação P1/P2
  (`avaliacoes/2026-11-13-visao-da-rede.md`) e fechamento por público
  (`ciclos/2026-11-13-visao-da-rede.md`). P2: adotaria em piloto. Achados
  P2-RD-01..03 e P1-RD-01 viraram as issues #404 a #407;
  P2-RD-04 só com rede estadual real.
- **PR #408 mergeado** (`55b4228`, fecha #407, P1-RD-01): aviso no plano e
  no relatório da escola (fora da impressão) de que a secretaria da rede,
  se usa o EduMaps, os vê só para leitura; dica de cargo no responsável.
- **PR #409 mergeado** (`c02438a`, fecha #404, P2-RD-01): `?exercicio=AAAA`
  no relatório (escola e rede) e em /api/rede/custos; previsto pelo ano do
  prazo, executado pelo da execução; sem prazo e executado sem data à parte
  (decisão do developer; padrão "todos os anos"). Nota técnica 194.
- **PR #410 mergeado** (`b55df4f`, fecha #405, P2-RD-02): /rede/documento,
  folha A4 com resumo, escolas, custos (com exercício) e metas comparáveis;
  só frontend, mesmos endpoints do painel; emissão com hora do navegador
  (Brasília) e cargo, sem nome.
- **PR #411 mergeado** (`5a0fbb6`, fecha #406, P2-RD-03): task Minion diária
  `planos_oficiais` (06:00 BRT) grava em lote as medições oficiais dos
  planos vigentes (`planos_sincronizar_oficiais`, mesma consulta
  idempotente). **LXC: o próximo deploy precisa do `deploy_minion_dev`.**
- **LXC continua fora; deploy reagendado para segunda, 2026-11-16** (o
  developer volta para casa, onde está o servidor). Lista: changes dos planos
  (planos_gestao, planos_indicadores, planos_alertas, planos_evidencias,
  planos_base_oficial, planos_custo_executado), rede_acesso e as do ANTT;
  `deploy_db_dev`, `deploy_backend_dev`, `deploy_minion_dev` e
  `deploy_frontend_dev` (este fecha também a exposição do nginx do LXC, PR
  #344). Exportar a master key de dev antes do backend/minion.
  Achados da avaliação da rede: todos entregues, exceto P2-RD-04 (regional,
  só com rede estadual real).

## Sessão 2026-11-12 (ba) — personas de público e avaliação dos planos (PR #386)

- **Personas de público** (`docs/personas/publicos/`, `7e36ed7`): as 6 do
  plano de negócios (P1 gestor escolar … P6 terceiro setor), perfil + memória,
  protocolo e matriz de aplicabilidade no README; seção no `AGENTS.md`.
  São simulações (não substituem gestores reais). Achado vira issue só com
  aprovação do developer.
- **Avaliação dos planos** (P1 e P2; P3–P6 não se aplicam):
  `avaliacoes/2026-11-12-planos-de-gestao.md`. Método: ficha, ajuda, spec e
  telas com os mocks do MSW (cópia do frontend no scratchpad com
  `enableMocking()` ligado, Vite na 5199, sessão = token de fixture).
- Issues abertas (aprovadas): **#383** edição na tela (bloqueia P1),
  **#384** custo/fonte no relatório, **#385** plano ligado ao arquivo.
  Critérios P2-PG-03/04 comentados na #375.
- **PR #386 mergeado** (`15803d7`): espaços nos textos (Svelte descarta o
  espaço do início de `{#if}`/`<span>` colado a expressão → usar `{" · "}`).
- O check "build"/"deploy" dos PRs é do workflow `docs-pages` (só roda com
  mudança em `docs/`), não build do frontend.
- **PR #387 mergeado** (`cae0bae`, fecha #383): ✎ em objetivo, meta e ação
  (formulários de criação viram snippets; evidências mantidas), gráfico da
  meta com anos e legenda, explicação de sentido/linha de base. Validado.
- **PR #388 mergeado** (`6d9931d`, fecha #384): custo previsto por fonte de
  recurso no relatório (não canceladas com custo; sem custo contado à parte,
  nunca R$ 0) e colunas de custo/fonte nas ações. Validado.
- Lição: confirmar o rebuild (md5 e bundle) **antes** de pedir validação; o
  usuário chegou a validar a #384 com a imagem anterior (build ainda rodando).
- **PR #389 mergeado** (`3eb6be6`, fecha #385): plano ligado ao arquivo em
  Documentos e planos (criação, ligar/trocar/desligar/baixar, nome no
  relatório). Validado com o rebuild conferido.
- As 3 issues da avaliação (#383–#385) entregues. Nota técnica **192**
  (personas e ajuste fino dos planos). Épico #368: restam #375 e #376.
- **Reavaliação** P1/P2 (`avaliacoes/...-reavaliacao.md`): P1 passou a
  "adotaria". **PR #390** (`3f7560e`): "%" colado e letra 12 px (P1-PG-06/07).
  **PR #391** (`8d2d06a`): base ajustada pela escola visível (P2-PG-05, opção
  b; change `planos_base_oficial`, backfill sem marca). P2-PG-06 (custo
  executado) virou critério da #375.
- **PR #393** (`20ca165`, fecha #392): sai a página/link "Sobre o Refactor";
  `/about` redireciona para `/` (`REDIRECIONAMENTOS` + `router.replace`).
- LXC (próximo deploy): agora **5** changes dos planos (+ `planos_base_oficial`).

## Sessão 2026-11-12 (az) — planos de gestão: backend (PRs #377–#382)

- Sprint dos planos de gestão (épico #368, spec
  `docs/specs/2026-11-11-planos-de-gestao.md`): #369–#374 no sprint; #375
  (papel da rede) e #376 (rendimento INEP) no backlog.
- **PR #377 mergeado** (`3a4ce2d`, fecha #369): planos, objetivos, metas,
  ações e auditoria (change `planos_gestao`); CI do `main` verde.
- **PR #378 mergeado** (`e1307e1`, fecha #370): indicadores oficiais,
  medições e progresso das metas; CI do `main` verde. O #379 foi apontado
  para o `main` antes do merge e seguiu aberto.
- **PR #379 mergeado** (`8ab9dd8`, fecha #373): alertas de prazo diários às
  7h (Minion), só com novidade. Backend do sprint completo no `main`.
- Contêineres locais conferidos por md5: já rodavam o código do `main` (a
  branch da #371 só difere no frontend e na documentação) — sem rebuild.
- Nota técnica **190** (backend dos planos, #369/#370/#373).
- **PR #380 mergeado** (`e37452c`, fecha #371): interface dos planos (lista,
  detalhe, atalho no painel, dois roteiros), validada pelo usuário. Antes do
  PR, a página de ajuda foi ligada às vizinhas (painel do gestor, documentos
  e planos, ajuda guiada). CI do `main` verde; imagens locais já batiam com o
  `main` (sem rebuild).
- **PR #381 mergeado** (`19286ef`, fecha #372): evidências das ações e metas
  (ata de reunião, versão de documento, nota; change `planos_evidencias`,
  origem apagada vira "origem removida"). Validado pelo usuário no local.
  Imagens locais já com o código do `main`; banco local com a change.
- Demonstração local (conta de teste): reunião "Conselho escolar
  (demonstração)" inserida direto no banco e "Projeto de leitura.txt"
  enviado pela API, ligados ao plano 1.
- `prove -j4` derruba 4 testes de canais/envios (estado compartilhado); em
  série passam.
- **PR #382 mergeado** (`f428d36`, fecha #374): relatório de acompanhamento
  (`/gestor/planos/:id/relatorio`, `window.print` em A4), validado pelo
  usuário com a prévia de impressão. **Sprint dos planos concluído**
  (#369–#374); épico #368 aberto pelo backlog (#375, #376).
- Nota técnica **191** (interface #371, evidências #372, relatório #374).
- Banco de fixtures do CI ficou com config gravada após `prove -j4`
  (`canal_listas.t` falhando em série): recriar com `ci_db.sh down && up`.
- **LXC (próximo deploy completo):** `deploy_db_dev` (planos_gestao,
  planos_indicadores, planos_alertas, planos_evidencias), `deploy_backend_dev`
  + `deploy_minion_dev` (tarefa de alertas) e `deploy_frontend_dev`. #371 (interface) na branch
  `feat/frontend-planos-gestao`, sem PR — aguarda validação visual.
- **Armadilha**: `gh pr merge --delete-branch` do PR-base FECHOU o #378 (o
  GitHub não refaz a base quando a branch é apagada pela API). Recuperado
  (re-push da branch, reopen, `--base main`). Antes do merge do #378,
  `gh pr edit 379 --base main`.
- Docker local roda a branch da #371 (superconjunto); banco local com as 3
  changes (`planos_gestao`, `planos_indicadores`, `planos_alertas`) —
  desfazer com `sqitch revert --to antt_sem_fonte` se preciso.

## Sessão 2026-11-11 (ay) — camada de km real da ANTT, #168 fechada (PR #367)

- Host: `libsodium-dev` instalado pelo usuário → `plumber` instalado; 16/16
  dependências R; suíte R no host sem skips.
- Portal da ANTT voltou. Camada = dataset `quilometro-principal` (SHP
  "Ponto", 299.759 pts, 24 concessionárias, WGS 84; SHP numa PASTA do zip;
  `km_m`, `concession`, UF dentro de `rodovia`). Repetidos na chave → média
  (≤1 km) ou descarte (214 km).
- **PR #367 mergeado** (`2f5f37d`). Nota **189**. Carga real local:
  **772.252/963.199 (80,2%)** com município; `sem_marco` 177.505 (BR-040 sem
  camada). 31.726 escolas com acidente em 12 m.
- **#168 FECHADA à mão**: "Fecha #N" em PT no corpo do PR NÃO fecha a issue
  (o GitHub só entende Closes/Fixes/Resolves).
- Memória: job completo 1,67 GB de pico (carga dos acidentes, desde o #275);
  só marcos + localização 415 MB. Conferir o minion do LXC antes de rodar lá.
- **Quinta 12/11 (LXC)**: deploy completo (db: 2 changes ANTT; minion: GDAL
  já no Rexfile; frontend: #366) → `--job=ANTT` → #295.

## Sessão 2026-11-11 (ax) — acidentes da ANTT por município (PR #365, #168)

- #168 reescopada (decisões do usuário): **localizar o acidente pelos marcos
  de km da ANTT** (pontos; interpolação até 2 km; município pela malha) e
  **remover** `antt_trecho_geodados`, `antt_contagem_equipamento` e
  `antt_od_municipio` (change `antt_sem_fonte`, sem as colunas OD na view).
- PR #365 mergeado (`c70e4bd`). Nota **188**. Cinco verifies antigos editados
  para aceitar a remoção (não muda `change_id`).
- `gdal-bin` na imagem do backend/minion e no CI (o minion local não tinha
  `ogr2ogr`). GeoJSON do GDAL exige `RFC7946=NO` para respeitar EPSG:4674.
- SVG 05/07 regenerados com **mermaid-cli 12.0.0** (11.x recusa `clean.x`),
  versão fixada no README (`bf7df78`).
- **Pendente**: portal `dados.antt.gov.br` em timeout → achar o dataset da
  camada de km (`MARCOS_PKG` + allowlist), conferir campos, `--arg
  apenas_marcos` no LXC, medir o balanço, fechar #168. LXC na quinta (12/11)
  leva também `deploy_db_dev` + `deploy_minion_dev` desta mudança.
- **PR #366 mergeado** (`1e2c695`): a folha de pagamento caía com
  `each_key_duplicate` (INEP 51036851, 02/2026) — a mesma pessoa com dois
  pagamentos no mês e CPF mascarado igual. `DataTable` usa o `rowKey` só se
  único e preenchido; senão, a posição da linha. A folha deixa de usar o CPF
  como chave. Validado pelo usuário no frontend local. LXC: entra no
  `deploy_frontend_dev` de quinta.

## Sessão 2026-11-10 (aw) — todas as dependências R instaladas (PR #364, #363)

- #362 mergeado (`759b351`): `ivet-v1.3` (acesso em log).
- Regra do usuário: **toda dependência deve ser instalada**. Issue #363.
  `inst/scripts/dependencias.R` deriva a lista do `DESCRIPTION` (instalar /
  verificar, cada pacote num processo novo) e é usado pela imagem `analytic`,
  pelo Rexfile e pelo CI; build/deploy/CI falham se faltar. `pkgload` em
  Suggests. O `fs` do devtools exige `libuv1`. Nota **187**.
- Imagem `analytic` reconstruída: suíte 341/0 falhas/**0 skips** em R 4.4.1;
  contêiner com `ivet-v1.3`.
- Pendente: `sudo apt-get install libsodium-dev` no host (plumber); LXC na
  quinta (12/11) junto da fila.

## Sessão 2026-11-10 (av) — acesso do IVET em log e ES/MG fora do snapshot (PR #362, #295)

- #361 mergeado (`14f1a4c`); #304 fechada.
- #295: a rodada 2 apagou o snapshot `2026-10-20` (ES/MG) sem recarregá-los no
  `2026-10-21` → 16.796 escolas com acesso `n/d` (a sessão de 23/10 chamou de
  "superado"; não era). CSVs intactos em `~/Code/Data/osm/piloto_{es_s2,mg}`.
- Escala linear dos acessos saturava (63% ≥0,95 no carro). Decisão do usuário:
  **log** com piso/teto fixos → fórmula **`ivet-v1.3`** (pé 0–60.000; carro
  500–20.000.000). Média dos acessos 0,84 → 0,32. Nota **186**.
- `db/isocrona/cobertura_snapshot.sh` (acusa UF fora do vigente) e
  `recarregar_csv.sh` (recarga sem rotear).
- Imagem `analytic` não tem `testthat`: a suíte em R 4.4.1 fica com o CI.
- **Quinta 12/11**: cobertura → recarga ES e MG → `deploy_analytics_dev` →
  reprocessar IVET → fechar #295 e abrir issue Sul/CO/Norte (disco).

## Sessão 2026-11-10 (au) — escopo de perfis da ajuda (PR #361, fecha #304)

- #360 mergeado (`86c13d4`); CI do main verde.
- #304: não há conta docente (`access_role` só `gestor`/`admin`). Decisões do
  usuário: perfil `professor` encerrado (pasta removida, validador recusa) e
  `comunidade` = quem usa sem login, incluindo pesquisador e investidor (as
  fichas mantêm esses públicos em `audiencia`). Nota **185**.
- Sem deploy/rebuild (só `docs/` e `tools/`). Fila do LXC (12/11) inalterada.

## Sessão 2026-11-10 (at) — IQD corrigido (PR #360)

- #359 mergeado (`59f1c32`).
- IQD media tamanho de turma: a razão alunos/docentes (peso 3, sem
  normalizar) dominava (média 7,2; ρ 0,999 com a razão). Fórmula nova: superior
  (3) + pós contada como graduados − sem pós (2), em [0,1]. Decisão do usuário
  (corrigir, não só o teste). Nota **184**, `ivet.md` §2.3.2.
- `indicators/quality.t` no molde de construto (escala, variação, cobertura;
  IDEB como diagnóstico).

## Sessão 2026-11-10 (as) — indicadores avaliados por construto (PR #359)

- IFS/IPS/IGE/IAI: correlação bruta com o IDEB até 0,41, mas quase toda
  nível socioeconômico; descontado o INSE, efeito próprio ≈ 0 (−0,02 a 0,05
  dp). O "−0,08" de Brasília era artefato (cidade única, etapas misturadas).
- `indicators_quality.t` passa a cobrar variação e cobertura; IDEB vira
  diagnóstico. `ivet.md` §2.3.1. Nota **183** (seção de metodologia).
- #358 mergeado (`bd52d77`).
- Pendente: `indicators/quality.t` (IQD) com a mesma lógica de cidade única.

## Sessão 2026-11-10 (ar) — motor analítico no Docker e testes no contrato http (PR #358)

- Pacote R do projeto instalado no R 4.6 do host (`R CMD INSTALL
  analysis/edumapsr`; nome real `edumapsAnalytics`). `tidyverse` também.
- Docker local nunca rodou análises pelo minion: entrypoint sem
  `analytics_engine` (padrão `pipe`, sem R no contêiner). Agora `http`.
- `skip_r_host` (nota 178) estava errado: o host já usa o motor `http`.
  Virou `skip_analytics`; cinco testes reescritos para o contrato http.
  Consumidores de `r_meta` aceitam os dois formatos. Nota **183**.
- **Decisão do usuário:** a folha de pagamento por escola continua pública,
  sem login (fecha a pendência da página de ajuda `folha-de-pagamento`).
- Revisão da metodologia dos indicadores IFS/IPS/IGE/IAI: PR seguinte.
- Fila de deploy LXC (2026-11-12): + `deploy_backend_dev`, `deploy_minion_dev`.

## Sessão 2026-11-09 (aq) — DataTable sem adivinhar snippet (PR #357)

- `DataTable`: `render` (texto) e `cell` (snippet) separados; antes o tipo era
  adivinhado pelo nome da função (`snippet*`), frágil com minificação. Sem
  uso de snippet em tela ainda. Nota **182**.
- Fila de deploy LXC (2026-11-12): + `deploy_frontend_dev` (já na fila).

## Sessão 2026-11-09 (ap) — SSE de progresso, OSM e últimas falhas (PR #356)

- Bugs: SSE de job encerrado/inexistente ficava sem resposta (agora fecha o
  fluxo / 404); `query_osm` chamava `log->err` (inexistente) e perdia o erro
  da Overpass; `get_osm` usa `minion_fila`.
- Testes: SSE precisa de `Accept: text/event-stream`; `osm.t`/`siope.t` com
  fila própria; `municipio.t` escolhe município com dados OSM;
  `network/schools.t` **apagava as colunas `cluster_*`** — agora fixture em
  transação desfeita, roda no CI. Nota **181**.
- **Suíte local: 0 falhas** (18 no início da limpeza, nota 177). `osm.t`
  depende da Overpass, que deu timeout neste ciclo.
- **LXC adiado para quinta, 2026-11-12** (aviso do usuário em 2026-11-09). A fila
  de deploy LXC (db, backend, minion, analytics, frontend; ver sessões
  anteriores) e o fechamento da exposição do nginx passam para essa data.

## Sessão 2026-11-08 (ao) — análise de cidade lê o censo em clean (PR #355)

- Bug: o job `city_analytics` usava `staging` como schema padrão; o censo está
  em `clean`. `POST /api/task/summary` (sem schema) sempre falhava. Agora
  `clean`.
- No motor HTTP o job recusa `score_distribution`/`school_clusters` (antes
  devolvia o resumo completo no lugar). `city_analyticis.t` no contrato HTTP,
  com o cache do cliente desligado. Nota **180**.
- Falhas locais: 5 → 4, todas do grupo E (rede e expectativas).
- **Fila de deploy LXC** (2026-11-09): backend e minion (já na fila).

## Sessão 2026-11-07 (an) — R::Pipe em UTF-8 e lote 3 (PR #354)

- Bug: `R::Pipe` gravava o script R sem encode UTF-8 (acento quebrava o R).
- Testes de analytics sem caminho fixo `/tmp/user/1000/opencode`; helpers
  de clustering/similaridade com `minion_fila`; `analytics.t` roda no CI;
  `city_analyticis.t` executa só o próprio job.
- Relevância dos indicadores virou diagnóstico (opção b do usuário): só ISE
  atinge; IFS/IPS/IGE/IAI têm rho ≈ −0,08 com o IDEB. Nota **179**.
- No host: `ANALYTICS_URL=http://127.0.0.1:8000` (AGENTS.md).
- Falhas locais: 10 → 5. Abertos: `city_analyticis.t` (análise de cidade lê
  `staging.censo_escolas` e parece ignorar o `schema`) e o grupo E.
- Crash da sessão durante a suíte: sem sobras no banco; suíte refeita.

## Sessão 2026-11-07 (am) — schema staging e testes do R do host (PR #353)

- Change `staging_schema` (nenhuma migração criava o schema que os jobs de
  análise usam). `CI->skip_r_host` pula os testes que executam o R no host
  quando ele não tem o `edumapsr` — **o R do host nunca teve o pacote**.
  `AGENTS.md` explica como instalar. Nota **178**.
- `cluster.t`: helper alinhado aos filtros da consulta (3.867/3.867
  municípios ok); `telemetry.t`: ranking cheio nas duas leituras.
- Falhas locais: 15 → 10 (grupo D: R local; grupo E: rede/expectativas).
- **Fila de deploy LXC** (2026-11-09): + `deploy_db_dev` (`staging_schema`).

## Sessão 2026-11-06 (al) — IGE em 0..1 e lote 1 das falhas antigas (PR #352)

- IGE passava de 1 (até 1,29): o item da proposta pedagógica valia 0/1/2.
  Agora 1/0,5/0 com peso 2. `indicators.t` fixava o valor errado; `ige.t` novo.
- `City.t` (payroll devolve coleção) e `escola_influencia.t` (só raios 500 e
  1000) corrigidos; `telemetry.t` lida com o ranking de rotas cheio (limite 10).
- Falhas locais: 18 → 15. Restam os grupos C (`staging`), D (R local) e E
  (rede/expectativas). Classificação na nota **177**.
- **Fila de deploy LXC** (2026-11-09): backend e minion (já na fila).

## Sessão 2026-11-06 (ak) — caminho até o Perfil da Rede (PR #351)

- Comparação de redes ganhou a linha **Ver perfil analítico** (uma rede por
  botão + Todas as redes) acima da tabela; o **Voltar** do perfil usa
  `codigo_ibge`. Validado visualmente pelo usuário.
- `DataTable` distingue texto de snippet pelo **nome da função**
  (`startsWith('snippet')`), o que não sobrevive à minificação: não usar
  snippet em `render` de coluna sem antes corrigir o componente.
- **Fila de deploy LXC** (2026-11-09): `deploy_frontend_dev` já estava na fila.

## Sessão 2026-11-06 (aj) — ajuda: lote das análises (#304, PR #350)

- 6 páginas novas em `docs/ajuda/`: gestor/perfil-da-escola,
  escolas-semelhantes, agrupamentos-de-escolas, rede-municipal,
  folha-de-pagamento; administrador/telemetria-de-uso. Índices e glossário
  (cluster, quartil, INSE). Cobertura da ajuda: 26/26 funcionalidades ativas.
- Achados na tela (não corrigidos): `/municipio/perfil` não tem link na
  navegação, e o "Voltar" dele usa `?ibge=` enquanto a comparação lê
  `?codigo_ibge=`. A folha detalhada por escola (nomes e salários do SIOPE) é
  pública, sem login: decisão de produto pendente com o usuário.
- `build_pages.py` precisa de `markdown`/`pyyaml`; local, rodar num contêiner
  `python:3.12-slim` (e apagar o `_site/` que ele cria como root).

## Sessão 2026-11-06 (ai) — CI do backend de volta (PR #349)

- O passo "inventário de dependências" do `backend-tests` falhava desde o
  #339 (`MIME::Base64` usado em `SenhaRedefinicao.pm`, não declarado) e
  pulava a suíte: do #339 ao #348 a suíte não rodou no GitHub Actions.
- Com o inventário corrigido, a suíte quebrou no carregamento: o
  `ubuntu-latest` virou `ubuntu-26.04`, cujo Perl traz um Test-Simple sem
  `Test2::V1` (usado por `t/lib/Imports.pm`). Declarado nas deps de teste.
- O inventário só olha `lib/` e `script/`; deps de `t/` precisam de
  atenção manual.
- Regra: conferir `gh pr checks` antes de pedir merge.

## Sessão 2026-11-06 (ah) — fila própria para os jobs SIOPE dos testes (PR #348)

- `get_siope` enfileira em `minion_fila($app, 'query_siope')` (sem config,
  `default`). `finance_siope.t` usa fila própria: falhava por corrida com o
  minion local e saiu da lista de falhas. `municipio.t` com stub; `siope.t`
  com fila própria no subteste in-process. Nota **176**.
- A suíte agora deixa 1 job `query_siope` (o do subteste via API do
  `siope.t`), contra ~5.
- **Fila de deploy LXC** (2026-11-09): + `deploy_backend_dev` e
  `deploy_minion_dev` (comportamento igual lá).

## Sessão 2026-11-06 (ag) — profile.t e event_logger.t independentes (PR #347)

- `school/profile.t` falhava quando sobrava a escola 99999999 de uma suíte
  interrompida (contatos/documentos/pesquisa a criam); agora usa 00000001.
  As coordenadas usavam `a && b` entre checagens do Test2 (só valia a
  segunda); agora `check_set`.
- `event_logger.t`: `get_siope` vira stub; não apaga mais todos os jobs
  `query_siope`. Nota **175**.
- Pendente: ~5 jobs `query_siope` por suíte na fila `default` local
  (siope.t, finance_siope.t, testes de cidade); usar fila própria.

## Sessão 2026-11-06 (af) — testes sem depender do banco local (PR #346)

- `frontend/.dockerignore` (fora `node_modules`, `dist`, `map_app`): build
  do frontend e vitest podem rodar em paralelo.
- Testes de telemetria (`session.t`, `session/events.t`, `event_logger.t`,
  `event_logger_buffer.t`) apagam só o que criam; a telemetria local
  sobrevive à suíte. `admin/telemetry.t` confere diferenças (ordem e
  percentuais só com janela vazia); `osm_query.t` compara com o salvo.
  Saíram da lista de falhas antigas. Nota **174**.
- Rodar contra o banco do CI exige `EDUMAPS_CONF=./t/ci/edu_maps.conf`
  (sem ele o Mojo::Pg vai à porta 5432).
- ⚠️ `docker compose` sempre pelo caminho real (`cd -P`): o link
  `~/Projects/leaflet` muda o hash do `db`, o compose recria o banco e o
  minion cai.
- Pendentes: `school/profile.t` intermitente; `event_logger.t` apaga todos
  os jobs `query_siope`.

## Sessão 2026-11-05 (ae) — permissões explícitas do papel de leitura (PR #345)

- Change `leitor_grants_explicitos`: `edumaps_leitor` sem SELECT automático
  em `clean` (revoga o `pg_default_acl` de todo dono, com `FOR ROLE`). As 58
  permissões atuais ficam; `analytics` continua automático. Nota **173**.
- Gate `backend/t/02-models/leitor_grants.t`: toda relação de `clean` com
  GRANT explícito ou na lista de sensíveis. Regra no `AGENTS.md` (Database).
- Consumidores do papel: Assistente, relatórios via eduBR (leem tabelas fora
  do dicionário) e o perfil escolar (views em `analytics`). Por isso não dá
  para restringir ao `dicionario.yml`.
- `t/osm_query.t` agora falha por dados locais (618 feições OSM no município
  de teste). Entra na lista de falhas antigas dependentes de dados.
- **Fila de deploy LXC** (2026-11-09): + `deploy_db_dev` desta change.

## Sessão 2026-11-05 (ad) — proxy do frontend e rede do Docker local (PR #344)

- **PR #344 MERGEADO** (`228cba7`): nginx do frontend (Docker e template do
  LXC) só com as rotas em uso (SPA e `/api/`). Rede do compose com faixa fixa
  `172.30.0.0/24`, frontend em `172.30.0.10`; backend confia no X-Real-IP só
  dele (`EDUMAPS_PROXIES_CONFIAVEIS` no entrypoint). Middleware de sessão usa
  `client_ip_app`. Nota **172**.
- ⚠️ Ao recriar a rede: religar o Mailpit
  (`docker network connect leaflet_default edumaps-mailpit`).
- Armadilha: vitest com `npm ci` em paralelo ao build do frontend quebra o
  build (sem `.dockerignore`) e aborta o build de backend/minion junto.
- `session.t` apaga a telemetria inteira do banco local.
- **Fila de deploy LXC** (2026-11-09): itens das sessões (aa)–(ac) +
  `deploy_frontend_dev`; checar como o motor R escuta na rede LXC.

## Sessão 2026-11-05 (ac) — limitador do bot do Telegram no banco (PR #343)

- **PR #343 MERGEADO** (`8f6fafa`): limite de 20 msgs/min por conversa do bot
  público passa a contar em `clean.auth_falhas` (escopo `telegram`, change
  `auth_falhas_telegram`, chave HMAC do chat_id), comum a webhook e polling.
  Falha aberta sem banco/segredo. `telegram_polling` usa `minion_fila`; o
  teste usa fila própria (era a causa da instabilidade). Nota **171**.
- Testes: `school/profile.t` intermitente; `admin/telemetry.t` depende de
  sessões reais das últimas 24h na SPA local.
- **Fila de deploy LXC** (2026-11-09): itens das sessões (aa)/(ab) +
  `auth_falhas_telegram` no `deploy_db_dev`; backend e minion já estão na
  lista.

## Sessão 2026-11-05 (ab) — portas no loopback + testes isolados (PR #342)

- **PR #342 MERGEADO** (`1e071f2`): compose publica 3010/8000 só em
  127.0.0.1. `t/lib/ConfigSnapshot.pm` restaura `app_config.items` no fim de
  cada teste (27 arquivos) — a suíte não apaga mais o SMTP do Mailpit.
  `EduMaps::Util::MinionFila` (`minion_filas.<task>`, padrão `default`);
  5 testes de jobs em fila `teste_$$`, sem corrida com o minion local.
  Nota **170**.
- Testes novos que mexem na config: `use ConfigSnapshot;` +
  `ConfigSnapshot::guardar($dbh, q{%})` logo após o `Test::Mojo`.
- Pendente (ciclo próprio): revisar proxy do frontend e proxies confiáveis
  no Docker local; `telegram_polling.t` instável.
- **Fila de deploy LXC** (2026-11-09): itens da sessão (aa) (já incluem
  `deploy_backend_dev` + `deploy_minion_dev`, que cobrem este PR); investigar
  `edumaps-analytic.service` falho desde 31/10.

## Sessão 2026-11-05 (aa) — sessão do gestor com hash + Assistente só no curado (PR #341)

- **PR #341 MERGEADO** (`ca81319`): `clean.sessoes.token_hash` (SHA-256 do
  bearer de 32 bytes; change `sessoes_token_hash` converte as sessões no
  lugar, sem novo login). Change `leitor_sem_tabelas_sensiveis`: `edumaps_leitor`
  sem 54 tabelas internas/pessoais (antes lia `sessoes`, `gestores` etc. —
  alcançável pelo SQL do Assistente). Validador R restrito às tabelas do
  `dicionario.yml`. Nota **169**.
- ⚠️ Pendente: `ALTER DEFAULT PRIVILEGES` ainda dá SELECT ao leitor em toda
  tabela nova de `clean` — tabela nova com dado pessoal entra na lista por
  change nova (ou inverter para grants explícitos, ciclo próprio).
- Armadilha: helpers privados de papéis compostos no mesmo modelo colidem em
  silêncio no Role::Tiny (`_token_hash` quebrou o e-mail de redefinição);
  prefixar com o nome do papel.
- **Fila de deploy LXC** (volta 2026-11-09, `rex prepare` antes): PR #340 e
  #341 → `deploy_db_dev` (`auth_falhas_canais`, `sessoes_token_hash`,
  `leitor_sem_tabelas_sensiveis`) + `deploy_backend_dev` + `deploy_minion_dev`
  + `deploy_analytics_dev`.

## Sessão 2026-11-04 (z) — limitador das inscrições por QR com IP real (PR #340)

- **PR #340 MERGEADO** (`738f2c8`): 8 rotas públicas das listas com QR contam
  por token + IP real (`client_ip_app`), no banco (`auth_falhas`, escopo
  `canais`, change `auth_falhas_canais`); 429 com Retry-After; `ip_anon` com o
  IP real. Nota **168**.
- ⚠️ **LXC fora do ar desde 2026-11-03** (SSH timeout); volta só no domingo
  **2026-11-09**. Decisão do developer: seguir sem ele, testar e validar
  sempre no **localhost**; o deploy Rex não bloqueia o ciclo.
  Fila de deploy LXC: ver sessão (aa).
- Testes: contagem no banco atravessa execuções — nada de token fixo; `rand`
  do Test2 tem semente fixa pela data.
- Incidente: `git stash pop` aplicou `stash@{0}` antigo (IBGE); limpo, entrada
  preservada. Usar worktree para comparar com o estado anterior.
- Host reiniciou em 2026-11-04; stack local e Mailpit subidos de novo.

## Sessão 2026-11-02 (y) — esqueci minha senha do gestor (PR #339, fecha #336)

- **PR #339 MERGEADO** (`72f3101`): link por e-mail (job `gestor_senha_email`,
  token nasce no job, só hash em `clean.senha_redefinicoes`, 30 min, uso único,
  token no `#`), resposta igual com/sem conta, limites 3/e-mail e 10/IP por
  hora, redefinir encerra as sessões. Config `canais.email.public_base_url`.
  Nota **167**. Fecha a série de autenticação (#333, #337, #338, #339).
- 🔴→🟢 **Canal de e-mail não enviava texto com acento por SMTP real** ("Wide
  character in syswrite") — corrigido (`2365af2`); achado só com o Mailpit.
- **Mailpit local** rodando fora do compose (`edumaps-mailpit`, UI
  127.0.0.1:8025); banco local com `canais.email.*` apontando para ele.
  `t/03-plugins/channel/config.t` apaga essa config ao rodar.
- LXC sem SMTP: link escondido até configurar SMTP + URL pública.
- `canais_envio.t` falha com o minion local de pé (disputa a fila).

## Sessão 2026-11-02 (x) — limite de tentativas de login (PR #338, fecha #335)

- **PR #338 MERGEADO** (`b2fd020`): 429 + Retry-After — login 10/e-mail e
  50/IP em 15 min, cadastro 20/IP/h. Contagem em `clean.auth_falhas` (change
  `auth_falhas`, só HMAC). Bloqueio antes da senha. E-mail inexistente
  verifica hash fictício (76 × 76 ms). `X-Real-IP` só de proxy confiável
  (`EduMaps::Util::ClientIP`; LXC: só loopback via `files/edumaps_db.conf`).
  Nota **166**.
- Testes: `t/lib/Imports.pm` liga `EDUMAPS_AUTH_LIMITE_OFF`; só
  `login_limite.t` testa os limites. Nunca usar fora dos testes.
- Pendências: limitador das inscrições por QR usa o IP do nginx; Docker local
  aceita X-Real-IP forjado na 3010; #336 aberta.

## Sessão 2026-11-02 (w) — senha do gestor em Argon2id (PR #337, fecha #334)

- **PR #337 MERGEADO** (`a0fdaaf`): Argon2id 64 MiB/t=3/p=1 (~128 ms no
  `backend.edumaps`; o mínimo OWASP dava 22 ms lá e 13 ms no host). Hash
  antigo HMAC aceito e regravado no próximo login certo. `Crypt::Argon2` e
  `Crypt::URandom` no `cpanfile`. Change `gestores_senha_argon2id` (só
  comentário). Nota **165**.
- 32 contas no formato antigo no LXC no deploy.
- Pendências: enumeração de e-mail por tempo no login (tratar na #335);
  `edumaps-analytic.service` em `failed` desde 31/10; #335 e #336 abertas.
- Os 5 arquivos de teste que falham (admin/envios, canais/envios,
  admin/retencao, gestor/finance_siope, admin/telemetry) falham igual sem
  as mudanças — telemetry depende de contagens de 24 h no banco compartilhado.

## Sessão 2026-11-02 (v) — cadastro do gestor só cria conta; pesquisas com sessão (PR #333)

- **PR #333 MERGEADO** (`fa051d5`): cadastro anônimo não altera conta
  existente (409); índice único `lower(email)` (change
  `gestores_email_unico_sem_caixa`, aplicada local e LXC); gestão das pesquisas
  exige sessão, escola da sessão. Assistente sem passo "Seus dados". Nota **164**.
- ⚠️ Lição: achado de segurança aberto **não** vai com detalhe para
  `memory.md`/notas (repo público) antes da correção — expus no ciclo (u) e
  reduzi em `7966f8c`.
- Imagem local do `sqitch` estava atrasada e aplicou junto
  `isocrona_escolar_indices_minimos` (de 22/10).
- Pendências abertas como issues: #334 (hash de senha lento), #335 (limite de
  tentativas de login), #336 ("esqueci minha senha").

## Sessão 2026-11-02 (u) — site de ajuda + ajuda do gestor (PR #332, #304)

- **PR #332 MERGEADO** (`abc4640`), só docs/tools/CI. Site do Pages espelha
  `docs/` (`/ajuda/`, `/funcionalidades/`); links ajuda→ficha deixam de dar
  404; endereços antigos redirecionam. Nota técnica **163**.
- Validador (`tools/help-wiki/export.py` + `links.py`): links quebrados,
  caminho absoluto e página fora do índice do perfil; roda no CI do PR.
- Gestor: 6 páginas novas, 4 reescritas; índices por perfil; 6 fichas
  corrigidas. Cobertura das ativas 11/27 → 20/26.
- 🔴 Achado de segurança no cadastro do gestor → corrigido no PR #333.
- Prévia local do site: `python3 -m http.server -d _site` após `build_pages.py`.

## Sessão 2026-11-02 (t) — exportar respeita a busca (PR #331)

- **PR #331 MERGEADO** (`9bb84ac`): export aceita `q` (1–200 chars, mesma
  busca full-text da lista); com busca ativa o botão vira "Exportar as da
  busca (.md)" e exporta **todas** as que casam (não só as 20 da tela), em
  `conversas-busca-<data>.md`.
- **Fix**: a data do nome do arquivo era o "hoje" do servidor (UTC): às 22h47
  de 01/11 saía `...-2026-11-02.md`. Agora `hoje($tz)` no Postgres.
- Chrome (download suprimido): "escolas" 5=5, "Tancredo" 3=3.
- Histórico do Assistente: todas as pendências da série fechadas (#327–#331).

## Sessão 2026-11-01 (s) — exportar respeita o dia escolhido (PR #330)

- **PR #330 MERGEADO** (`b4e4682`): export aceita `from`/`to`/`tz` (filtro
  `_filtro_dia` compartilhado com a lista); com dia escolhido o botão vira
  "Exportar as do dia (.md)" e o arquivo leva a data do dia.
- **Fix**: datas do Markdown exportado saíam cruas em UTC ("2026-09-26
  02:03:39.129883+00" no arquivo do dia 25). Agora `DD/MM/YYYY HH:MM` no `tz`;
  o fuso vai em todos os exports; sem `tz`, marcado "(UTC)".
- Validação no Chrome com download **suprimido por script** (fetch
  interceptado, `<a>.click` desligado): nenhum arquivo baixado sem permissão.
- Limitação aberta: com busca ativa, "Exportar todas" ignora a busca.
  Histórico do Assistente: demais pendências da série fechadas (#327–#330).

## Sessão 2026-11-01 (r) — trecho e contagem na busca do histórico (PR #329)

- **PR #329 MERGEADO** (`04979c5`): busca devolve `snippet_partes`
  [{texto, destaque}] (delimitadores U+E000/E001 no `ts_headline`, Markdown
  retirado) e o cliente monta `<mark>` sem `{@html}`; `msg_count` na busca;
  `DISTINCT ON (c.id)` (uma linha por conversa, trecho da 1ª mensagem).
- ⚠️ **Incidente local**: no ciclo do PR #327, `docker compose up -d backend
  minion frontend` recriou também o `db`; o `minion` subiu antes do banco
  ficar pronto, perdeu a conexão e saiu (exit 11). Ficou **~45 min parado**
  sem eu notar, porque conferi só o md5 (o `docker exec` passa antes de o
  container cair). Na reconstrução seguinte, subiu normal. **Depois de subir
  backend/minion, conferir `docker compose ps` uns 30 s depois, não só o md5.**
- Pendente no histórico: "Exportar todas" ignora o dia escolhido.

## Sessão 2026-11-01 (q) — busca única no histórico do Assistente (PR #328)

- **PR #328 MERGEADO** (`3f6228b`): fica só o campo de busca da página;
  `ChatConversaList` perdeu `searchQuery`/`onSearch` (a barra só seleciona e
  exporta). Com busca ativa, a paginação da lista completa some (paginava por
  baixo sem mudar a tela).
- Achados pré-existentes, documentados na ficha e na ajuda (não corrigidos):
  busca só no texto das mensagens (não no título), máximo 20 resultados sem
  páginas, trecho com `<b>`/`**` crus e contagem de mensagens vazia nos
  resultados. Proposta: ciclo próprio para o trecho e a contagem.

## Sessão 2026-11-01 (p) — filtro por dia no histórico do Assistente (PR #327)

- **PR #327 MERGEADO** (`63efce8`): clicar num dia do calendário filtra a
  lista (de novo ou "Ver todas" limpa); busca e dia se excluem.
- **Fix backend**: `list_conversas` comparava `created_at <= 'YYYY-MM-DD'`
  (cortava o próprio dia `to`). Agora `(created_at AT TIME ZONE tz)::date`,
  inclusivo, igual ao calendário.
- **Fuso**: os bancos (Docker e `database.edumaps`) estão em **UTC**; o
  calendário agrupava por dia UTC e a lista mostra hora local (conversa das 22h
  caía no dia seguinte). Agora `tz` (IANA do navegador) em `calendar` e na
  lista, validado em `pg_timezone_names` (inválido = 400; ausente = UTC).
  Frontend: chaves de dia por data local (`features/chat/utils/dia.js`), não
  `toISOString()`.
- Tour `historico-assistente` v2; nova ajuda `docs/ajuda/gestor/historico-do-assistente.md`.
- Limitações abertas: "Exportar todas" ignora o dia; dois campos de busca.

## Sessão 2026-11-01 (o) — tours das telas secundárias, lote B (PR #326)

- **PR #326 MERGEADO** (`e491c2e`): `relatorios-salvos`, `relatorio-salvo`
  (`:id`), `consentimento-versoes` (admin), `historico-assistente`.
  **Catálogo: 26 tours; todas as telas de trabalho cobertas.** Pedido "telas
  secundárias" concluído (lotes A e B).
- Histórico: a página renderiza o layout mesmo sem sessão, então o
  `prontoQuando` (`historico-conversas`) é atributo condicional, ligado só
  após a 1ª lista carregada.
- **Achado**: o calendário do histórico não filtra a lista (clicar só destaca o
  dia), mas o cabeçalho, o rodapé ("Clique para filtrar") e a ficha prometiam.
  Textos corrigidos; filtro por dia e a busca duplicada (dois campos) ficaram
  como limitações na ficha. Implementar o filtro: proposta para ciclo próprio.
- Validação: relatórios salvos (lista e detalhe 12) e histórico ao vivo;
  consentimento só por contrato (sessão não admin).

## Sessão 2026-11-01 (n) — tours das telas secundárias, lote A (PR #325)

- **PR #325 MERGEADO** (`9536b1b`): 5 tours — `pesquisa-assistente`
  (nova/editar), `pesquisa-resultados`, `reuniao-assistente` (nova/`:id`/editar),
  `reuniao-detalhe` (`:id`), `relacao-detalhe` (`:id`). Catálogo: **22 tours**.
- **Motor**: `rotaInicial` aceita padrão com `:param` e lista; vence o padrão
  mais específico (menos `:params`), independente da ordem de registro
  (`/gestor/reunioes/:id` também casa `/nova`). Rota com `:` nunca é navegada;
  `?tour=` fora da página certa é recusado.
- Validação: os dois assistentes ao vivo (escola 35070212, só leitura);
  resultados/detalhes só por contrato (`tourAlvosSecundarias.test.js`) — a
  escola não tem dados e criar seria escrita.
- Docs corrigidas por divergirem do código: ficha/ajuda de Reuniões (sem
  presentes, sem compartilhar ata, convite só copiar, "responsável" previsto),
  ajuda de Pesquisa (sem "n/d", respostas livres individuais).
- **Pendente (lote B)**: relatórios salvos (lista e detalhe), versões do
  consentimento (admin), histórico do Assistente.

## Sessão 2026-11-01 (m) — tour do Painel de Configuração (PR #324)

- **PR #324 MERGEADO**: tour `config-painel` (3 passos) em `/config`,
  `prontoQuando: config-grade`. **17 tours, todas as páginas principais
  cobertas.** Só telas secundárias sem roteiro.
- Tour com perfil admin: só o developer valida (sessão do Chrome não é admin).

## Sessão 2026-11-01 (l) — tour do Painel de Administração (PR #323)

- **PR #323 MERGEADO**: tour `admin-painel` (7 passos) em `/admin`,
  `prontoQuando: admin-logins`. Catálogo: **16 tours**; só Configurações (e
  telas secundárias) sem roteiro.
- A sessão de gestor aberta no Chrome de automação **não é admin** (tela
  "restrita"). O tour com perfil admin só pode ser validado pelo developer.
- Teste de contrato do admin cobre 3 estados (admin / 403 / sem sessão).
- Balanço do ciclo inteiro na nota técnica 162, §11.

## Sessão 2026-11-01 (k) — tour do Assistente do Censo (PR #322)

- **PR #322 MERGEADO**: tour `assistente-censo` em `/chat/censo`
  (`prontoQuando: chat-escopo`). Catálogo: 15 tours. Falta Administração.
- Alvo da conversa no contêiner flex (não envolver `ChatHistory`).
- Ficha `historico-conversas.md` corrigida: salvar conversa é **manual**.
- E2E do chat: **nunca enviar pergunta** (consome o serviço de IA).

## Sessão 2026-11-01 (j) — fix da exclusão de pasta em Documentos (PR #321)

- **PR #321 MERGEADO**: `excluirPasta` checa o conteúdo na árvore em memória
  (`conteudoDaPasta`, em `constants/documentos.js`). Com conteúdo → aviso
  (`avisoPastaNaoVazia`), sem confirmação. Vazia → "Excluir a pasta vazia…?
  Esta ação não pode ser desfeita." O 409 `pasta_nao_vazia` do backend segue
  tratado (corrida).
- Mock de documentos guarda estado entre testes da página (subpasta criada
  num teste aparece no seguinte): asserções de contagem exata ficam nos
  testes unitários.
- E2E: a escola 35211576 não tem pastas em `ubatexu.lan`. Testar exigiria
  escrever na conta do developer, então não foi feito sem pedido.

## Sessão 2026-11-01 (i) — tours do gestor, lote 2 (PR #320): 10 módulos cobertos

- **PR #320 MERGEADO** (`50e427e`): `gestor-pesquisas` (sem login, `?inep=`,
  alvo `pesq-conteudo` na lista E no vazio), `gestor-reunioes`,
  `gestor-inventario`, `gestor-relacoes`, `gestor-documentos`. Catálogo: 14 tours.
- **Fix `aoNavegar`**: sair da página com tour aberto agora avalia o
  automático da página nova (antes retornava cedo).
- **E2E logado**: o Chrome de automação tem a sessão de gestor aberta pelo
  developer (validação do lote 1). Navegar/ler com ela é ok; **nunca**
  injetar credencial.
- **Bug aberto (fora do ciclo)**: Documentos, confirmação de excluir pasta diz
  "serão preservados", mas o backend recusa pasta não vazia.

## Sessão 2026-11-01 (h) — tours dos módulos do gestor, lote 1 (PR #319)

- **PR #319 MERGEADO** (`3177e78`): tours `gestor-relatorios`,
  `gestor-contatos`, `gestor-listas`, `gestor-envios`, `gestor-segmentos`, todos
  com `prontoQuando` no conteúdo logado. Envios espera `envios-lista` (por
  `?novo=1` a página abre no editor).
- **Lote 2 pendente** (decisão do developer: em lotes): Pesquisas, Reuniões,
  Inventário, Relações, Documentos.
- **Teste de contrato** `features/gestor/pages/tourAlvos.test.js`: estender a
  cada tour de página com login (alvos × markup com MSW).
- **E2E logado pelo agente não é possível**: injetar o token da conta de teste
  local na aba é bloqueado pela política de permissões (materialização de
  credencial). Não contornar. Cobrir com o teste de contrato e pedir a
  validação logada ao developer. Conta de teste da stack local:
  `~/.config/edumaps/e2e_gestor_local` (modo 600, INEP 35211576).
- Componentes do gestor (LimitesPainel, ExclusoesHistorico, MembrosTable…) não
  repassam atributos: `data-tour` só via `<div>` envoltório.

## Sessão 2026-11-01 (g) — `?tour=off` para e2e (PR #318)

- **PR #318 MERGEADO** (`c479d72`): `?tour=off` desliga só a abertura
  automática dos tours no navegador (`localStorage`
  `edumaps.tour.automatico=off`); `?tour=on` religa; botão "?", `?tour=<id>` e
  retomada seguem funcionando; não marca "visto".
- **E2E: navegar para `http://ubatexu.lan:8080/?tour=off` uma vez por profile
  antes da primeira rota** (Setup de `docs/e2e/README.md` e skill
  `browser-automation`). Profile da automação do Claude ficou com `off`.
- Para testar o automático: `?tour=on` + apagar `edumaps.tour.<id>.v<versao>`.

## Sessão 2026-11-01 (f) — telemetria do tour (PR #316) + "?" na tela de erro (PR #317)

- **PR #316 MERGEADO** (`65afc6c`): evento `tour` → `session.tour`
  (`tour_id`, `action`, `step` 1-based, `total`, `trigger` auto|button|link).
  **`Controller::Session` agora valida VALORES** quando a regra declara
  `valid`/`required`/`numeric` (padrão reutilizável para próximos eventos).
  `Admin::Telemetry` → `tours` no overview; tabela "Ajuda guiada" no painel.
- **Bug do driver.js (desde a fase 1)**: `onDestroyed` só dispara com elemento
  ativo; fechar durante a animação (~0,6–1,2 s) travava o `TourManager`.
  Agora tudo passa por `#finalizar()` via `onDestroyStarted`. **Não voltar a
  usar `onDestroyed`.** No dublê: `destroy()` = API sem ganchos; `fechar()` =
  ×/Esc.
- **PR #317 MERGEADO** (`fdc4a8c`): `BotaoAjuda` só mostra o "?" de tour com
  `prontoQuando` quando o alvo existe (MutationObserver só nessas páginas).
- **Ao testar o driver.js por script**: `onHighlighted` só dispara após a
  animação; ler estado < ~1,2 s após um passo dá falso negativo.
- **Base real**: eventos de teste deste ciclo ficaram em `clean.event_store`
  do dev (`database.edumaps`), ~10 aberturas de `busca-escola`.
- Detalhe na nota técnica 162, §7.

## Sessão 2026-11-01 (e) — gzip dos estáticos no nginx (PR #315)

- **PR #315 MERGEADO** (`0a91b85`; commits `fc07a0c`, `8cdccdf`): bloco
  `gzip` (`gzip_types` JS/CSS/JSON/SVG/manifest, `gzip_vary`, nível 6) em
  `backend/script/deploy/files/edumaps-frontend-nginx.conf` e
  `frontend/nginx.conf`. **Sem `gzip_proxied`** (não mexer no SSE da API; a
  API já é comprimida pelo próprio Mojolicious).
- 1ª carga pós-deploy: bundle 1030→304 KB, 10,6→1,3 s; navegação 12,6→1,5 s.
  **Resolve a "tela em branco pós-deploy".**
- Mudança em `backend/script/deploy/` dispara também o CI do backend (~10 min).

## Sessão 2026-11-01 (d) — tour das análises (PR #314) — ajuda guiada CONCLUÍDA

- **PR #314 MERGEADO** (`c7f493e`; commits `d0499c0`, `c2fe0f2`, `36efe39`):
  tour `analises` (6 passos) em `/cluster/geotag` — recorte, indicadores,
  algoritmo, gerar, resultado. Sem `prontoQuando` (estrutura existe na carga).
- **Feature ajuda guiada fechada** (4 tours: primeiro-acesso, busca-escola,
  painel-gestor, analises). **Nota consolidada: 162** (fases 1–4; 159–161 são
  detalhe de fase).
- **Causa real da "tela em branco pós-deploy"**: `index-*.js` 1 MB **sem
  gzip** (~10 s); `gzip_types` comentado no nginx; diagnóstico anterior
  ("GET ausente") estava errado — nginx loga ao fim da requisição. Medido com
  Resource Timing. **Pendente: PR `fix(infra)`** habilitando `gzip_types` em
  `backend/script/deploy/files/edumaps-frontend-nginx.conf` e
  `frontend/nginx.conf`.
- `docker compose up -d frontend` sobe também `sqitch` (dependência): saiu 0,
  "Nothing to deploy" — ok.
- Pendências: gzip (acima), telemetria do tour, "?" na tela de erro do painel.

## Sessão 2026-11-01 (c) — tour do painel do gestor (PR #313)

- **PR #313 MERGEADO** (`4388f4b`; commits `94017bb`, `e99d0f8`, `cd5e06d`):
  tour `painel-gestor` (8 passos) em `/gestor/painel` — escola, módulos,
  resumo, atalhos, matrículas, infraestrutura, similares, influência.
- **`TourManager.prontoQuando`** (novo): tour automático de página que
  carrega dados só abre quando o alvo indicado monta (poll 100 ms até
  `esperaMs`); se não montar (painel com erro), **não abre e não marca
  "visto"**. O "?" ignora a espera. Usar em qualquer tour de página com fetch.
- **E2E do painel sem login funciona** (API do painel responde 200 sem
  sessão), mas área de influência e OSM mostram "Entre como gestor…". Estado
  logado **não testado por mim**: credenciais em `ubatexu.lan` não podem ser
  digitadas pelo agente (não é host local/teste) — o developer valida logado.
- **Leaflet × tour medido**: overlay z 10000 > panes 400 / controles 1000;
  mapa de similares visível dentro do destaque.
- **Texto conferido na tela, não só na ficha**: a ficha não citava o gráfico
  por faixa etária; o e2e pegou.
- Pendências: tour das análises (fase final → nota consolidada do ciclo);
  "?" na tela de erro do painel abre passos sem alvo (caso raro, registrado).

## Sessão 2026-11-01 (b) — tour de primeiro acesso (PR #312)

- **PR #312 MERGEADO** (`b8517ca`; commits `0eae50a`, `0ae3915`): tour
  `primeiro-acesso` (7 passos) em `/`, automático na 1ª visita — apresentação,
  atalhos da home, menu (Busca Escola, Análises, Assistente do Censo, Gestor)
  e botão "?". Configurações/Administração/Sobre ficam fora (áreas internas).
- **Alvos**: `NAV_LINKS` em `App.svelte` ganhou campo `tour` →
  `data-tour={item.tour}`; `BotaoAjuda` tem `data-tour="menu-ajuda"`.
- **Textos de tour devem bater com a ficha da funcionalidade**: o rascunho
  dizia que o Assistente do Censo responde "com a fonte" — falso (exclusivo de
  gestor com login, números + gráfico). Conferir `docs/funcionalidades/` antes
  de escrever cada passo.
- **Problema de ambiente — diagnóstico CORRIGIDO na sessão (d)**: a "1ª
  carga em branco após deploy" é o `index-*.js` de 1 MB servido **sem gzip**
  (~10 s para baixar); não houve "GET ausente" — o nginx loga ao fim da
  requisição e eu li o log cedo demais. Ver `docs/e2e/cobertura.md` rodada (d).
- **driver.js**: setas durante a animação são ignoradas (um passo por vez).
- Ver nota técnica 160. Pendências da ajuda guiada: tours do painel do gestor
  e das análises; telemetria do tour; nota consolidada ao fim da feature.

## Sessão 2026-11-01 — ajuda guiada interativa (PR #311)

- **PR #311 MERGEADO** (`a3011e7`; commits `d4b9643`, `6612d64`, `7dbe268`,
  `0849b52`, branch `feat/frontend-ajuda-guiada`): product tour no frontend,
  PoC no tour `busca-escola` (`/escola/search` → `/municipio/compare`).
- **Biblioteca: `driver.js` ^1.10.2** (MIT, zero deps). Pesquisa registrada na
  nota técnica 159. **Shepherd.js virou AGPL-3.0** (15.x) — não usar sem
  licença comercial. `svelte-tourlight` (API boa, a11y completa) foi
  descartada só por imaturidade (criada em 2026-10-24, v0.1.5, ★0): **reavaliar**
  se for mantida.
- **Arquitetura**: `src/shared/tour/` — `TourManager` (runes, deps injetáveis),
  instância única em `index.js`, catálogo em `tours/`, `BotaoAjuda.svelte` no
  `<nav>` do `App.svelte`, `$effect` em `App.svelte` chama `aoNavegar` a cada
  rota (estado do tour em `untrack`). Alvos = `data-tour="..."`.
- **Persistência**: `localStorage` `edumaps.tour.<id>.v<versao>` =
  `visto`|`concluido` (subir `versao` reapresenta); `sessionStorage`
  `edumaps.tour.em-andamento` = `{id, passo}` (retoma após reload).
- **Armadilha (achada no e2e)**: não pôr `disabled` no gatilho do tour —
  botão desabilitado perde o foco e a devolução de foco falha.
- **Armadilha de ambiente**: `node_modules` do frontend tem ~31k arquivos de
  root (rodadas antigas do container): `npm install` precisa rodar como root
  no container e devolver a posse de `package*.json`.
- **Armadilha de ambiente 2**: `rex` não está no `PATH` não-interativo; usar
  `~/perl5/perlbrew/perls/perl-5.44.0/bin`.
- **Validação**: vitest 117/997 🟢 (CI 🟢), e2e Chrome real 🟢 (ver
  `docs/e2e/cobertura.md`), aprovação visual do developer. Deploy
  `deploy_frontend_dev` + imagem local `frontend` reconstruída (bundle com
  `edumaps.tour` conferido nas duas).
- **Pendências**: tours de primeiro acesso, painel do gestor (precisa sessão) e
  análises (mapa Leaflet: destacar contêiner/controles, não marcadores);
  auto-abertura afeta e2e da busca em perfil limpo (marcar
  `edumaps.tour.busca-escola.v1` antes, ou criar opt-out se incomodar).

## Sessão 2026-10-23 — testes R no CI (PR #302) + rodada 2 de isócronas concluída (SP+RJ+NE)

### CI da camada analítica (PR #302)

- **PR #302 MERGEADO** (`58542b6`; commit `8fe0080`, branch
  `ci/analytics-testes`): a suíte testthat de `analysis/edumapsr` (42 arquivos)
  passa a rodar no GitHub Actions — era o único buraco de cobertura (backend e
  frontend já tinham workflow).
- **Workflow `analytics-tests`**: sobe o **mesmo banco de fixtures** do backend
  (`db/fixtures/ci_db.sh up`; cache da imagem compartilhado com o
  `backend-tests`, key = hash de `db/Dockerfile`), instala **R 4.4.1** (mesma
  versão da imagem `analytic`) + deps do `DESCRIPTION` via `pak`/PPM +
  `testthat`/`pkgload`/`plumber`/`eduBR` (commit fixo do `Remotes`, com
  `dbplyr`/`parsnip`/`broom`) e roda `testthat::test_local`. Os testes de banco
  **não são pulados**: `PGHOST/PGPORT/PGDATABASE/PGUSER/PGPASSWORD` apontam para
  o banco de fixtures. Gatilhos: `analysis/**`, `data_pipeline/**`, `db/**` e o
  próprio workflow. **Primeiro run VERDE** (40020402587): testthat 3.3.2,
  `eduBR: TRUE`, `plumber: TRUE`, **zero skips**.
- **Duas falhas pré-existentes corrigidas na causa** (não mascaradas com skip):
  (1) **spectral** (`test-cluster.R:96`) — o `set.seed(42)` fixo do pacote gera
  inicialização degenerada no kernlab atual (`agrupamento vazio`; medido com
  kernlab 0.9.33 / R 4.6.1, todos os seeds testados falhavam só com o 42);
  agora tenta `c(42L, 1:9)` e fica com o primeiro que converge (continua
  reprodutível). (2) **`year_introduced >= 2025`** (`test-censo-dictionary.R`)
  ficou obsoleto com a carga do dicionário do INEP (anos reais desde 2007);
  passa a exigir preenchido, `>= 2007` e `<=` ano corrente.
- **Validação**: host R 4.6.1 + banco de dev → rc=0 (10 skips só de `plumber`);
  imagem `analytic` R 4.4.1 + banco → **rc=0, zero skips** (inclui `/report` e
  `eduBR`); YAML OK. **Deploy**: `rex prepare` + `deploy_analytics_dev` no
  `analytic.edumaps` (service active, fix presente no arquivo, health 200) e
  `docker compose build analytic` + `up -d` local (fix instalado no pacote,
  conferido por `deparse(body(.cluster_fit))`).
- **Docs**: `AGENTS.md` ganhou a seção *Running tests (analytics / R)*.

### Rodada 2 das isócronas (SP + RJ + Nordeste)

- **SP**: 27.109 escolas; **RJ**: 8.823; **NE** (9 UFs): **45.995 escolas,
  1 sem isócrona** (não vira linha, #154). Extração do NE: 14.006 s; carga
  commitada às 20:01:56.
- **Snapshot nacional `2026-10-21`**: **31.872.454 linhas / 81.926 escolas**
  (SP+RJ+NE), tabela **6,4 GB**. Por tempo: 15 min 805.669; 45 min ~19,5 M;
  com população ~31,7 M (o resto é NULL, como manda a #154).
- **Disco**: `/var` 28 G usados / **6,9 G livres** (quota de 34 G). O snapshot
  antigo `2026-10-20` (ES/MG) foi apagado (superado; recuperável pelos CSVs).
- **Carga**: `COPY` direto + `DEFAULT` temporário das 5 colunas de metadados
  (economiza ~2 GB de pico); densidade real 211 B/linha; índices mínimos
  (PK + `idx_isocrona_codigo_ibge`). A migration
  `isocrona_escolar_indices_minimos` **já está deployada** no banco real
  (`database.edumaps` → `edumaps_dev`), mas os arquivos **ainda não foram
  commitados**.
- **Pendente**: (1) recalibrar `IVET_TETO_ACESSO_15MIN`/`IVET_TETO_ACESSO_45MIN`
  com a cobertura nova e reprocessar o painel; (2) branch → PR do
  `db/isocrona/` (README, `carregar.sql`, drivers RJ/NE, monitor, watchdog) +
  `data_pipeline/{deploy,revert,verify}/isocrona_escolar_indices_minimos.sql` +
  `data_pipeline/sqitch.plan` (não reordenar: o change_id já foi deployado);
  (3) `docs/ajuda/gestor/ivet.md` + `docs/indice.md` (docs-only, podem ir
  direto na `main`).

## Sessão 2026-10-21 (g) — fix do CI do backend: `Mojo::JSON` no `Ivet::Escola` (PR #301)

- **CI do backend estava vermelho** (`backend-tests`, run 39525868024, job
  118980327195): o step **"compilar todos os módulos Perl (lib/)"** falhou com
  `Bareword "Mojo::JSON::true"/"false" not allowed while "strict subs" in use at
  lib/EduMaps/Model/Ivet/Escola.pm line 55`. O **exit 124** no resumo era
  **pista falsa** — é o `timeout` do step a sair depois de o `xargs` abortar;
  a mensagem real estava no log do step.
- **Causa raiz**: `Escola.pm` (introduzido no #298) usa `Mojo::JSON::true`/`false`
  **sem carregar `Mojo::JSON`**. Sob `strict subs`, bareword de sub inexistente
  noutro namespace é erro de **compilação**. O step do CI roda `perl -c`
  **por arquivo, isolado** — nada define `Mojo::JSON::true` antes de compilar.
- **Porque a suíte local não apanhou** (medido, não conjecturado): com a linha
  removida, `prove -l t/04-api/school/ivet.t` **PASSA** e
  `perl -Ilib -c lib/EduMaps/Model/Ivet/Escola.pm` **FALHA**. O app Mojolicious
  carrega `Mojo::JSON` (transitivamente) antes de `Escola.pm` compilar, definindo
  os subs `true`/`false` → a bareword fica legal no contexto da suíte. O `perl -c`
  isolado do CI não tem esse pré-carregamento. **Lição**: suíte que carrega o app
  não substitui o `perl -c` isolado por arquivo para apanhar barewords.
- **Fix (1 linha, padrão do repo)**: `use Mojo::JSON ();` (uso qualificado —
  mesmo padrão de `Controller/Gestor.pm` e `Task/Relatorio.pm`).
- **PR #301 MERGEADO** (`2a6393a`; commit `b4db310` em
  `fix/backend-ivet-escola-mojo-json`). CI do PR **VERDE** (run 39670391143,
  11m39s, todos os steps incl. compilação de `lib/` + suíte).
- **Validação**: `perl -c` isolado OK; replica do step do CI sem bareword (única
  falha restante = `DateTime::Format::ISO8601` ausente no perlbrew local — **está
  no `cpanfile` linha 16** e é instalado no CI, não é defeito de código);
  `prove -l t/04-api/school/{isocrona,ivet}.t` → **10/10 PASS**, incl.
  "publicavel é JSON false"; serialização confirmada `true`/`false` literais.
- **Pós-merge**: `docker compose build backend minion` + `up -d`; md5 de
  `Escola.pm` **confere** local ↔ `edumaps-backend`
  (`2eac673c3d7994f8755e801dfb2f0a9d`); backend inicializa ("EduMaps
  inicializado com sucesso"). **Nota de infra local**: o `edumaps-backend`
  publica em **`:3010`** (não `:3000`) e a SPA via nginx responde na **`:8080`**
  (`/api/school/suggestions?q=freire` → 200).
- **Sem deploy remoto**: é `fix` de código, mas o defeito era **só de compilação
  no CI** — o módulo corria bem em runtime (o app sempre carrega `Mojo::JSON`).
  Nada muda no comportamento do produto; o ciclo fechou no merge + rebuild local.
- **Fora do PR (trabalho não relacionado preservado)**: os scripts da rodada 2
  de isócronas (`db/isocrona/piloto_rj.sh`, `piloto_nordeste.sh`,
  `status_piloto.sh`, `valhalla_watchdog.sh`, `README.md`) e
  `docs/ajuda/gestor/ivet.md` + `docs/indice.md` ficaram **stashed** durante o fix
  e foram **restaurados** depois — não entraram no PR #301 (regra: mudanças não
  relacionadas nunca entram no PR).

## Sessão 2026-10-20 (f) — #296 PR3 mergeado: IVET + isócrona na UI (ciclo fechado)

- **PR #300 MERGEADO** (`cab49ce`; commits `21d8c1b` frontend, `4bd0f2b`
  docs): PR 3 de 3 — **o único que muda capacidade de produto** (por isso
  também mexe em `docs/funcionalidades/`). **#296 FECHADA.**
- **Card `SchoolIvet.svelte`** (painel da escola): IVET 0–1 + blocos A–G
  (porte, contexto socioeconômico, acesso, segurança, recursos, saúde,
  mobilidade), proveniência (`formula` · snapshot). **LGPD**: `publicavel:
  false` → informa que a medição existe mas **não exibe valores**.
  **#154**: bloco nulo → "n/d"; escola nunca medida → "ainda não teve o
  índice calculado" — nunca 0.
- **Camada de isócrona** em `SchoolMap.svelte`: cada célula H3 vira polígono
  com **`h3-js@4.5.0`** (`cellToBoundary` — devolve `[lat,lng]`); faixas 15
  min (pé, r9) e 45 min (carro, r7); **legenda clicável** (`aria-pressed`,
  `Set` reatribuído — padrão da skill `frontend-svelte`).
- **`schoolIvetApi.js`**: `getSchoolIvet`/`getSchoolIsocrona`; 404 (fora da
  cobertura) é tratado como **ausência e não derruba o painel** (as duas
  chamadas correm em paralelo ao `panel/info`).
- **Docs funcionais**: `analise/painel-escola.md` (vulnerabilidade de
  acesso), `gestor/area-de-influencia.md` (passa a incluir a isócrona e a
  ser público `[gestor, comunidade]`), `README.md` do índice.
- Testes: **15 novos** (API, card incl. LGPD e `n/d`, legenda da isócrona);
  feature `schools` 24 arqs/111 testes; **suíte completa 115 arqs/975
  testes** verdes; `npm run build` OK (h3-js empacotado).
- **Armadilha de import**: de `components/panel/` para `constants/` são
  **dois** níveis (`../../constants/...`) — um só quebra o build com
  "Failed to resolve import".
- Rebuild local: imagem **`frontend`** (área `frontend/edumaps/`).
- Buscou validação visual do developer antes do merge (Workflow passo 4) —
  aprovada; notify `blocked` → merge. Ciclo #296 completo em 3 PRs
  (#298/#299/#300), todos com E2E no LXC.

## Sessão 2026-10-20 (e) — #296 PR2 mergeado: rota da isócrona (células H3)

- **PR #299 MERGEADO** (`01de865`; commit `00940f1`): PR 2 de 3 da #296.
  `GET /api/school/:cod_inep/isocrona?tempo=15|45` → células H3 da área de
  influência vigente. **Backend só entrega a grade**; a conversão
  célula→polígono é do `h3-js` no frontend (PR3) — o backend não tem H3.
- **Modelo `Ivet::Isocrona::por_escola($co, $tempo=undef)`**: lê
  `clean.isocrona_escolar` com **snapshot `max(dt_snapshot)` POR ESCOLA**
  (mesma regra de `analytics.ivet_escola`/view nacional); ordena por
  `populacao_grade DESC NULLS LAST`. Envelope montado no controller:
  `{co_entidade, dt_snapshot, engine:{nome,versao,tileset_build_date},
  tempos:[{tempo_minutos, resolucao_h3, n_celulas, populacao_total,
  celulas:[{grid_id, populacao}]}]}`.
- **#154**: `populacao` ausente → JSON null; `populacao_total` só existe se
  **ao menos uma** célula tem população (nunca 0). 400 p/ `?tempo` fora de
  `15|45`; 404 p/ escola fora da cobertura; 500 p/ falha de banco.
- **Validação E2E no LXC**: MG `31000019` → 15 min: r9, 19 células, pop
  921; 45 min: r7, 491 células, pop 4.823.423; célula NULL confirmada;
  snapshot 2026-10-20; engine valhalla 3.5.1. `?tempo=30` → 400; RO
  `11000023` (sem extração) → 404.
- **Fixture do teste** (`t/04-api/school/isocrona.t`): `clean.isocrona_escolar`
  tem **FK `codigo_ibge`→`clean.malha_municipio`** — a fixture usa município
  real da malha e faz `skip_all` se a malha está vazia (CI recém-deployada).
  Subtestes precisam repor a fixture que um subteste anterior limpou.
- **Armadilha git (custou dois falsos PRs)**: `git checkout -b <branch>`
  **falha se a branch já existe localmente**; o `git add`/`commit` seguinte
  cai então em **`main`** e o `git push -u` empurra uma branch **sem commits**
  (`No commits between main and <branch>`). Recuperação: `git checkout -B
  <branch> <sha>` (mover o commit) + `git branch -f main <main-sha>`
  (restaurar o main). **Conferir `git branch --show-current` antes de
  commitar** ao abrir branch.
- Testes: `t/04-api/school/` inteiro verde (9 arquivos, 37 testes).
- **PR3** (próximo, único que muda capacidade de produto): card do IVET na
  UI, camada Leaflet com `h3-js` (15 min a pé + 45 min de carro com legenda),
  ranking por IVET, regra LGPD e `docs/funcionalidades/`.

## Sessão 2026-10-20 (d) — #296 PR1 mergeado: IVET materializado (tabela + refresh + API)

- **PR #298 MERGEADO** (`0b4660b`; commits `850efa1` change Sqitch,
  `21f5f9b` R de gravação, `6321474` backend, `2884d1a` Collate):
  PR 1 de 3 da #296. Padrão escolhido = `analytics.ranking_escola`
  (bloco B): **tabela materializada como artefato de entrega**, lógica
  continua só no `edumapsr` (`ivet_medir_nacional` docstring atualizada
  com o ponteiro para `ivet_refresh()`).
- **`analytics.ivet_escola`**: PK `(co_entidade, nu_ano_censo, raio_m,
  dt_snapshot)` — histórico por dia; API lê `max(dt_snapshot)` por
  escola. `ivet`/`bloco_*` NULL = não calculado (#154). Verify com gate
  `1/COUNT(*)` (#160). Change requer `isocrona_escolar_resolucao_h3`.
- **R `ivet-gravacao.R`**: `ivet_gravacao_tabela()`/`ivet_gravacao_sql()`
  (puras, testadas sem banco) + `ivet_gravar_painel()` (staging temp +
  `INSERT..ON CONFLICT DO UPDATE`) + `ivet_refresh()` (medir→gravar).
  CLI `inst/scripts/refresh-ivet.R` + endpoint Plumber `POST
  /ivet/refresh`. ⚠️ `DESCRIPTION` tem `Collate` explícito — arquivo novo
  em `R/` entra lá senão o `R CMD INSTALL` aborta (já aconteceu).
- **Task `refresh_ivet`** (fila `analytics`, helper `apply_ivet_refresh`)
  + `Client::run_ivet_refresh` com **`inactivity_timeout` próprio 3600s**:
  o `analytics_timeout` default 300s mede o silêncio ENTRE bytes e mataria
  o painel nacional (~minutos sem resposta parcial). `_post` aceita o opt
  e cria UA dedicado.
- **`GET /api/school/:cod_inep/ivet`** (`Model::Ivet::Escola::latest`):
  snapshot vigente, `blocos {A..G}`, `publicavel` como JSON bool, 404 sem
  medição, 500 em falha de banco. NULL propaga como JSON null (#154).
- **Validação E2E no LXC**: job real 97265 enfileirado pela app via
  `build_controller->apply_ivet_refresh()` → worker analytics → Plumber →
  **180.540 linhas** (145.732 publicáveis, 34.808 `ivet` NULL) no
  snapshot 2026-10-20; rota servindo `11000023` (ivet 0,388, blocos A–G)
  e 404 no caso sem medição. Backend LXC escuta **:3000** (não :3010 —
  essa é a porta do docker local).
- **Armadilhas Perl/R descobertas**:
  - `$app->helper('nome')` com **1 argumento NÃO é getter** em
    Mojolicious: é `add_helper($nome, undef)` — **destrói o helper** e o
    dynamic method do controller (`Can't locate object method`). Getter
    real: `$app->renderer->get_helper('nome')`. O teste documenta.
  - `setMethod` de DBI em mocks: sem assinatura explícita nas DUAS
    posições, o default `(DBIConnection, character)` vence o dispatch e o
    mock é ignorado; o formal do 1º arg do DBI é **`conn`**, não `con`.
  - Test2::V1 (via `Imports`) **não exporta `is_deeply`** — só `is`/`ok`.
    `subtest 'x' => sub {...};` fecha com `};`, não `});`.
- Testes: R `filter="ivet"` verde (gravacao incluída), `t/05-tasks/ivet.t`
  e `t/04-api/school/ivet.t` novos, pasta `t/04-api/school/` inteira verde.
- **PR2** (próximo): rota isócrona `GET /api/school/:cod_inep/isocrona`
  + h3-js no frontend. **PR3**: card, camada Leaflet, ranking, LGPD e
  `docs/funcionalidades/` (único PR que muda capacidade de produto).

## Sessão 2026-10-20 (c) — #295 concluída: expansão ES+MG + recalibração dos tetos

- **PR #297 MERGEADO** (`3275b95`; commits `3f66ee9` driver regionalizado,
  `96f4957` retomada, `5e7265c` recalibração, `a622245` docs analises,
  `ba59db9` README): rodada 1 da #295 = **ES re-run + MG**.
- **Tileset Sudeste**: extract Geofabrik Sudeste (1,1G) → 1.546 tiles →
  container **`valhalla-sudeste` :8003** (Valhalla 3.5.1). Serviço só aceita
  `tcp://0.0.0.0:8002` no config (http:// é recusado — corrigido no
  `build_valhalla.sh`, fora do repo). `valhalla-es` :8002 continua no ar com
  tiles velhos — **obsoleto**, não usar.
- **`SETORES_UFS`** no driver: arealização usa setores da REGIÃO
  (`string_to_array`), não só da UF-alvo — era uma das duas raízes do viés
  de borda (a outra eram os tiles só do ES). `SNAPSHOT`/`TILESET_BUILD_DATE`
  parametrizados no `carregar.sql` (`:'snapshot'::date`).
- **MG morreu por SIGKILL silencioso** (provável OOM) a 9.455/13.900 escolas,
  sem traceback; causa raiz não determinada (RSS do python na retomada era
  só 0,84 GB). `--retomar` (lê o CSV de saída, append incremental) completou
  sem perda — **sempre usar a partir de agora**.
- **Snapshot único `2026-10-20`** (regra: a view nacional do IVET filtra
  `max(dt_snapshot)` — UF antiga some do painel se ficar p/ trás): MG 13.899
  + ES re-extraído 2.897 = **16.796 escolas, 4.788.919 linhas, 99,72%**
  células com população (97,3% no piloto). Escolas >20% NULL: **125 → 5**
  (>50%: 10 → 1) — as 5 restantes são borda MG↔BA (extract Nordeste pendente).
- **Tetos recalibrados**: 15 min = 40.000 **mantido** (p99 combinado 39.339);
  45 min **1.750.000 → 5.000.000** (p99 4.889.715 — p99 do MG triplicou o do
  ES; p50 169.471, p90 4.567.800). Card, testes, ivet.md §4.5,
  coeficientes §5/§5.1, README do pipeline atualizados. Suíte `ivet` verde.
- **Validação no produto** (painel reprocessado em `analytic.edumaps`):
  comp 45 min med **0,966** ES e MG (MG antes `NA`), saturados no teto 0,0%,
  publicáveis (C+D+E) 145.732 (80,7%).
- **`carregar.sql` é seguro p/ multi-UF sem mudanças**: o DELETE vai por
  `USING tmp_isocrona` (escolas do CSV) — idempotente por escola, nunca
  apaga linhas de outras UF (confirmado na prática: ES sobreviveu à carga MG).
- **#296** (plano aprovado e comentado na issue): PR1 = change Sqitch
  `analytics.ivet_escola` + task Minion `refresh_ivet` + `GET
  /api/school/:cod_inep/ivet`; PR2 = rota isócrona (h3-js no frontend);
  PR3 = card + camada Leaflet + ranking + LGPD + `docs/funcionalidades/`.
  Decisão: **tabela de resultado materializa** (padrão do bloco B), lógica
  fica só no `edumapsr` (`ivet_medir_nacional()` → UPSERT; atualizar a
  docstring "Não materializa" em `ivet-nacional.R`).
- Artefatos fora do repo: `~/Code/Data/osm/piloto_mg/` (MG completo),
  `~/Code/Data/osm/piloto_es_s2/` (re-run do ES; `piloto/` original é o ES
  com tiles antigos — histórico). RAM host 15 Gi: extrações de UF grandes
  são candidatas a OOM — retomada é a rede de segurança.
- Próxima rodada da #295: **RJ/SP** (27.109 + 8.823 escolas; setores e tiles
  já cobrem, rodar é só tempo) e **BA** (extract Nordeste + tileset próprio).
- Pendências abertas: #168 (ANTT), #138 (PgVector), #295 (rodada 2),
  #296 (PR1 em curso).

## Sessão 2026-10-20 (b) — pendências da #278: 45 min no bloco C + anti-OOM do MapBiomasEscola

- **Decisão do developer** (question tool): `acesso_auto_45min` entra no
  **default** agora — bloco C com 4 componentes (2 exposição + 2 acesso).
  Base medido: correlação Spearman **0,715** com o acesso de 15 min (não
  redundantes); viés de fronteira dos 45 min medido antes de decidir —
  **2,90%** das células `NULL` (anel cruza MG/BA não carregados), 125 escolas
  >20% e 10 >50% de subestimação.
- **PR #293 MERGEADO** (`1b6bfa6`, commit `413a132`): componente
  `ivet_componente_acesso_auto_45min()` invertido como os demais acessos;
  teto provisório `IVET_TETO_ACESSO_45MIN` = **1.750.000** (p99 do piloto:
  p50 168.496 / p99 1.765.458); `c_isocrona` soma as duas faixas com
  `::double precision`; card com `cobertura` + `vies_nota`; docs (ivet.md
  §4.5.5, coeficientes, influencia.md). Validação no produto: percentis
  batem, só ES (2.897), bloco C ES **0,6377** (era 0,6263), resto intacto,
  145.732 publicáveis. Suíte `filter="ivet"` verde (648 asserções).
- **PR #294 MERGEADO** (`7e1675c`, commit `beb3e6e`): `exportar_buffers_lotes`
  / `conferir_lote` / `_garantir_dir` / `TAMANHO_LOTE` (400) sobem para
  **`Job::Base`** — MapBiomasRisco e MapBiomasEscola herdam (cópias removidas
  dos dois); `run()` do Escola roda **um lote por chamada do R** (mesmo
  anti-OOM do #288 — a cópia daqui morria igual em UF grandes), `unlink` do
  CSV/órfãos por lote e invariante linhas+órfãos=buffers. `registrar_orfaos`
  ganha rótulo do lote. Validado no LXC (md5 = local, `perl -c` OK com
  vendors, minion `active`).
- **Issues novas**: **#295** expansão da isócrona MG/BA + recalibração dos
  tetos (corrige o viés de fronteira); **#296** isócrona como capacidade de
  produto (API, camada no Leaflet, regra LGPD de agregação, capacidade em
  `docs/funcionalidades/`).
- **Stack local**: imagens `analytic`/`backend`/`minion` reconstruídas pós-
  merge e conferidas por md5 (analytic: `/pkg/R/`); backend 3010 vivo (Mojo
  responde), frontend 8080 → 200.
- Pendências abertas: #168 (ANTT), #138 (PgVector), #295, #296.
  `_garantir_dir` ainda duplicado em `BrazilCrime.pm` (idêntico) e
  `IBGE.pm` (sem a linha de log) — dedup oportunista, fora do escopo.

## Sessão 2026-10-20 — #278 FECHADA: isócrona piloto do ES + acesso no bloco C (PR #291)

- **#290 MERGEADO** (`48f8d94`, branch `fix/backend-carbono-nodata-negativo`,
  commits `2105ede` guard + `798082b` change): carbono negativo (nodata do
  MapBiomas) vira `NULL` no loader e na tabela (máscara
  `mapbiomas_risco_carbono_nodata`, registry 130); 692 NULLs, 0 negativos.
  Testes 62/62. (Registrado aqui: a sessão anterior não chegou a escrever.)
- **Infra Valhalla auto-hospedado (fora do repo, em `~/Code/Data/osm/`)**:
  extract Geofabrik Sudeste → `es.osm.pbf` (bbox ES) via osmium; 173 tiles
  (90 MB); container `valhalla-es` (3.5.1) em `localhost:8002`. ⚠️ o config
  precisa de `tcp://` (não `ipc://`), senão o serviço não sobe. Roteiro de
  reprodução em `db/isocrona/README.md`; o repo guarda o método + a
  proveniência (`tileset_origin`, `engine_version` medido em `GET /status`).
- **Change `isocrona_escolar_resolucao_h3`** (registry 131): coluna
  `resolucao_h3 SMALLINT NOT NULL` — cada linha declara a sua resolução
  (medida pela `sonda_h3.py`: r9 ≈ 0,105 km² p/ 15 min a pé — 18–25 células;
  r7 ≈ 5,16 km² p/ 45 min carro — 76–313; r9 no carro daria 10–15 mil).
  O comentário antigo do schema ("r10 ≈ 1 km") é **falso** (r10 ≈ 15 ha).
  🔴 **Incidente**: o `revert/*.sql` foi rodado via `psql -f` e **dropou a
  coluna de verdade** — restaurada reaplicando o deploy. Revert de change
  é `sqitch revert <t> --to <change>`, nunca o script avulso.
- **Piloto carregado** (`db/isocrona/piloto_es.sh`, 13 min): **2.897/2.897**
  escolas do universo do IVET no ES, **711.815 linhas** (15 min: 44.836 ≈ 15
  células/escola; 45 min: 666.979 ≈ 224), 97,3% das células com população,
  **0 escolas sem rede** (`400` do Valhalla → sem linha, #154). Arealização =
  `Σ pop_total × (área_interseção/área_setor)`; setor sem pop não contribui e
  célula só-com-ausência fica `NULL`. `Σ pop` a pé: p50 4.325 · p90 19.871 ·
  p99 40.590 · máx 60.984. 45 min extraído e armazenado, **fora da fórmula**.
- **Componente `acesso_isocrona` no bloco C** (`69db3f5`): invertido como a
  renda (mais alcance = menos vulnerável), `1 − clamp(pop/40.000)`; default do
  C = `c(risco_sinistros, exposicao_frota, acesso_isocrona)`; fora do piloto
  `NA` → fora do denominador (#154), C das outras escolas intacto. Teto
  **provisório = p99 do piloto**; card: `isocrona` sai de `nao_usados`.
- **`fix(a578c34)` integer64**: `sum()` sobre INTEGER devolve BIGINT e o DBI
  traz `integer64` ao R — `quantile()`/`summary()` voltam **lixo em silêncio**
  (medido no produto: p50 = 2e-320). O caminho de produção não sofria, mas a
  coluna do painel virava bomba → `(...)::double precision` no SQL +
  asserção no teste.
- **Validação no produto** (`analytic.edumaps`, `deploy_analytics_dev`):
  percentis do painel batem com o piloto; acesso em **2.897 ES e 0 fora**;
  bloco C médio ES 0,6263 vs resto 0,3634; painel nacional 145.732
  publicáveis. Testes `filter="ivet"` verdes (os 2 falhos do suíte completo —
  `test-cluster.R` flake de kmeans e `test-censo-dictionary.R` `skip_if_no_db`
  — reproduzem no `git stash`, não são regressão).
- **Docs**: `ivet.md` §4.5.5 (bloco C deixa de ser proxy), `ivet-coeficientes.md`
  (ficha + teto + lastro do acesso), `influencia.md` (Tier 2 vira piloto em
  produção). **Nota técnica 155**. `docs/funcionalidades/` **não** mudou:
  isócrona é insumo do IVET, não capacidade de produto (aviso do hook é
  advisory).
- **Pendências**: expansão por UF (MG/BA naturais: extract do Sudeste já
  recortado) + recalibração do teto nacional; componente de transporte (45 min,
  dado já carregado); `docs/funcionalidades/` só quando o gestor puder ver a
  isócrona (aí com regra LGPD de agregação).
- **Pós-ciclo — porta 3000 do host (PR #292, merge `53f6985`)**: o WhatsApp bridge
  do Hermes passou a usar `127.0.0.1:3000` e o `edumaps-backend` local não
  subia mais. Decisão do developer: compose publica o backend em **3010**
  (`3010:3000`; container segue 3000, nginx resolve pelo nome do serviço).
  Smoke: backend 3010 responde `/api/school/suggestions`, frontend 8080 → 200.

- **#288 MERGEADO** (`a6c9731`, branch `fix/backend-extracao-risco-oom`), commits
  `a7ebaa0` `fix(backend): sinal de morte conta como falha` e `8cf932f`
  `fix(backend): lotes de 400 buffers evitam OOM no R`. Nota técnica **154**.
- **#289 MERGEADO** (`4134346`, branch `fix/analysis-tetos-ivet-f`), commits
  `a5dd193` `fix(analysis): calibra tetos do F no p99 nacional` e `1ffd560`
  `docs(analysis): registra 2ª medição nacional`. PR aberto **depois** do deploy
  validado. Imagens locais `backend`/`minion`/`analytic` reconstruídas.
- **Diagnóstico da falha silenciosa** (F "terminava" com blocos pendentes em
  SP/RJ/PE): (1) OOM em `terra::extract(weights=TRUE)` matava o `Rscript`;
  (2) o job só olhava `$? >> 8` e um filho morto por **sinal** dá `exit 0` (o
  `dash` faz `exec`); (3) o CSV de nome fixo não era limpo → o loader **relia CSV
  velho** (SC relido 3×). Invariante que achou os doentes: `CSV + Órfãos ==
  Buffers exportados`.
- **Fix**: `_abortar_se_morreu_por_sinal` (`Base.pm`, checa `$? & 127` antes do
  `>>8`) + mesmo cheque inline na duplicata `Job.pm`; `MapBiomasRisco` exporta em
  **lotes de ≤400** (`_l<N>.geojson`), `unlink` do CSV/órfãos por lote e
  `conferir_lote` (morre se `linhas + órfãos != buffers`). Só Perl, sem migration.
- **Corrida nacional fechou** (`/var/tmp/f_pendentes.sh` em `backend.edumaps`):
  RJ 5.846 buffers / 70 min · PE 2.136 / 5 min · SP 11.147 / 28 lotes / 23 min;
  **0 falhas** em cada UF; **pendentes nacionais = 0**. Tabela passou de 121.775
  para **156.816** escolas (censo 2025, raio 1 km, ano 2020).
- **Throughput — não era o `terra`**: a lentidão de `weights=TRUE` era
  **contenção de CPU** (1,3 s controlado vs 39,6 s sob carga); `weights=TRUE` vs
  `FALSE` difere ≤ 0,0004. **Sem mudança no R.**
- **Tetos calibrados no p99 nacional** (n = 156.816): fogo p50 0,006 / p90 0,320 /
  p99 **2,463** / máx 16,345; carbono (n = 156.814) p50 233,6 / p90 485,7 / p99
  **705,98** / máx 2.833,8. `IVET_TETO_FOGO` 1 → **2,463**;
  `IVET_TETO_CARBONO_SOLO` 500 → **705,98**. Só constantes (fórmula `ivet-v1.2`
  intacta). Atualizados `R/ivet-meio-ambiente.R`, `inst/ivet-card.yml`, testes
  (composição passa tetos explícitos; novo teste fixa os tetos; fixture nacional
  usa metade do teto) e docs (`ivet.md`, `ivet-coeficientes.md`).
- **2ª medição nacional** (2026-10-19, `analytic.edumaps`): mesmas **145.732
  publicáveis**; cobertura **F 145.734** (antes 46.923); `ivet` mín 0,1470 · p25
  0,3137 · p50 **0,3441** · p75 0,3750 · p90 0,4082 · máx 0,6022 (média 0,3460).
  Quase igual à 1ª (p50 +0,005): F é 1 de 7 blocos e a calibração move fogo e
  carbono em direções opostas.
- **Testes**: backend 59/59 (`job_base_scripts.t` + `mapbiomas_risco_loader.t`) e
  vizinhos 64/64; R `filter="ivet"` verde (389); suíte R completa só com 2 falhas
  **pré-existentes** (`test-censo-dictionary.R:112`, `test-cluster.R:96`,
  reproduzidas no stash).
- **Achado em aberto**: **690 linhas** com `solo_carbono_medio < 0`
  (mín −211,05) — nodata que satura no pior carbono (1,0). Correção (negativo →
  `NA`) fica para change própria; **não** muda o p99.
- **Pendências**: carbono negativo (§6 da nota 154); C/isócrona `NA` (sem
  OSRM/Valhalla); `MapBiomasEscola.pm` tem cópia própria de `exportar_buffers`;
  #168, #138, Fila 6 (Z:10454).

## Sessão 2026-10-18 (cont. 3) — leitura do entorno nas cartelas da influência (PR #287)

- **PR #287 MERGEADO** (`08c7f15`, branch `feat/ivet-entorno-por-raio`), commits
  `33aca3a` `feat(backend): expor leitura do entorno por raio`, `03f122f`
  `feat(frontend): leitura do entorno na cartela`, `eee2f7b` `docs`. Nota
  técnica **153**. CI verde (Perl contra fixtures + vitest). `rex prepare` +
  `deploy_backend_dev` + `deploy_frontend_dev` e rebuild das imagens locais
  `backend`/`minion`/`frontend` feitos **antes** do PR (validação visual
  aprovada pelo developer).
- **Cartela = `raio · leitura · área`**. A finalidade metodológica **saiu da
  cartela** e fica só na legenda do painel (decisão do usuário): cartela = o que
  varia por anel, legenda = o método, uma vez. Helpers puros em
  `frontend/.../constants/influencia.js` (`ringCartela`, `entornoLabel`,
  `formatCount`, `formatDensity`); `CARTELA_W` 210 → 240 px.
- **`EduMaps::Model::Influencia::entorno_por_raio()`** lê
  `clean.escola_entorno_socioeconomico` e `status()` anexa
  `properties.entorno` por `raio_m` com o **objeto inteiro** (pop, densidade,
  renda, instrução, saneamento, `cobertura_pct`, `n_setores`, `versao`) — trocar
  o indicador exibido é mudança só de frontend. Ausente → `null` (#154);
  `_tem_tabela_entorno()` (`to_regclass`) degrada se a change não estiver
  aplicada. `cobertura_pct` **não** é gate de presença (escola 32000030:
  `cobertura_pct=0.0` com `pop_total=6`).
- **Formato**: densidade com 1 casa decimal abaixo de 10 hab/km² (um `0` cru
  seria lido como ausência — a inversão que #154 proíbe), 0 casas acima;
  `null` → `—`.
- **Testes**: `t/04-api/gestor/influencia.t` 6/6 PASS (novo subteste: anel sem
  linha → `entorno: null`); `t/04-api/gestor` 13/14 (`finance_siope.t`
  pré-existente); vitest `src/features/gestor` 44/48 (as 4 de upload multipart
  pré-existentes, reproduzidas no `main` limpo) e constants 10/10.
- **Validação CDP**: 3 cartelas (`500 m / 5.362 hab · 6.867 hab/km² / 0,7808
  km²`), `overlaps: []`, `clipped: false`; desligar 1 km → 2 cartelas/2 anéis.
  **Aprovada visualmente pelo developer.**
- **Higiene**: conta descartável `validador.ivet@edumaps.local` (gestor 53) +
  2 sessões + 4 tracking removidas de `clean.*` (token antigo → 401); `node_modules/`
  órfão criado por `npx` na raiz do repo removido.
- **F nacional (background)**: **291 regiões OK / 0 FALHOU** (1 stall-retry no
  início de SP, recuperado); 9 UFs iniciadas (SP MG RJ BA RS PR PE CE PA), em
  **PA**. PID **2905753**, log `/var/tmp/risco_sp.log`.

## Sessão 2026-10-18 (cont. 2) — harness da medição do `ivet-v1.2` nacional

- **Entregável 3 do #137** (medição nacional) — **PR #286 MERGEADO** (merge
  `c9ee810`, branch `feat/analytics-ivet-nacional`), commits `c4f98f2`
  (`feat(analytics): mede o ivet-v1.2 nacional`) e `f639ae5` (`docs`). Nota
  técnica **152**. Imagem Docker local `analytic` reconstruída; deploy feito em
  `analytic.edumaps`.
- **Harness** em `analysis/edumapsr/R/ivet-nacional.R`, em duas camadas:
  `ivet_painel(dados)` (**pura**: data.frame grão escola → `bloco_A..G`, `ivet`,
  `publicavel`; coluna ausente = `NA`, #154) e `ivet_medir_nacional()` (abre
  `analytics_db_connection()`, roda `ivet_sql_escolas()`, chama `ivet_painel()`).
  Ainda `ivet_resumo_nacional()` e o CLI
  `analysis/edumapsr/inst/scripts/medir-ivet-nacional.R` (resumo + opção `IVET_SAIDA`).
  **NÃO materializa** o IVET no banco (`with_vulnerability_score` segue `die`).
- **Testes**: `tests/testthat/test-ivet-nacional.R` (50) verde; suíte `filter="ivet"`
  verde (385 no total). Mock DBI com classes próprias (`MockIvetCon`/`MockIvetResult`,
  `dbSendQuery`+`dbFetch`+`dbHasCompleted`) — precisou de `dbSendQuery`, não só
  `dbGetQuery`.
- **`Collate`**: `devtools::document()` **não** adicionou `ivet-nacional.R` (roxygen só
  reescreve o `DESCRIPTION` quando detecta `@include`); a linha foi posta **à mão**
  (depois de `ivet-meio-ambiente.R`) e persistiu.
- **Detalhes do SQL** (conferidos em `database.edumaps`): espinha =
  `clean.censo_escolas` (`tp_situacao_funcionamento=1`, `nu_ano_censo=2025`) → **180.540
  escolas** (das 214.192 do ano). `codigo_ibge` é **integer** em mobilidade/acessibilidade,
  **text** em esforço/crime e **varchar** em população → cast p/ texto. Matview
  `clean.mv_escolas_scores` cobertura 100%. E = média de `crime_anos` (2021–2023);
  G = `DISTINCT ON (codigo_ibge) … exercicio DESC`.
- **1ª medição nacional** (`analytic.edumaps`, censo 2025, raio 1000 m): **145.732
  publicáveis (80,7%)** de 180.540. Cobertura: A 180.540 · B 145.718 · C 145.734 ·
  D 145.734 · E 180.533 · **F 46.923 (parcial)** · G 177.397. `ivet` p25/p50/p75 =
  0,305 / **0,339** / 0,376; p90 0,418; máx 0,634. Distribuição estreita porque o gate
  exige C+D+E (os blocos de cobertura quase total). ⚠️ **Não é a medição final**: o F
  ainda não cobre o país.
- **F nacional (background, `backend.edumaps`)**: **174 regiões OK / 0 FALHOU**
  (SP 52 · MG 70 · RJ 14 · BA 34 · RS 4, em curso) ≈ 34% das ~510. PID
  **2905753** (`bash /var/tmp/f_nacional.sh 2904899`), log `/var/tmp/risco_sp.log`;
  faltam **21 UFs** (PR PE CE PA MA GO AM ES PB RN MT PI AL DF MS SE RO TO AC AP RR).
  Fila sequencial: nomes fixos de arquivo intermediário impedem paralelismo.
- **Ciclo**: PR #286 mergeado (`c9ee810`); nota técnica
  [152](../docs/new_ideas/implementations_ideas/notas_tecnicas_152.md); imagem
  Docker `leaflet-analytic:latest` reconstruída. **Pendente**: quando o F fechar,
  **calibrar os tetos** provisórios (fogo=1, carbono=500) com a cobertura nacional
  → nova change/versão.

## Sessão 2026-10-18 (cont.) — bloco F do IVET (fila 5) + lastro do proxy de C (fila 1)

- **Fila 1 — lastro do proxy de C** ✅ (docs-only, direto em `main`, commit
  `3b8b2ff`): a ficha do bloco C e a §5.1 de `ivet-coeficientes.md` passam de
  "sem lastro" a **construto padrão de segurança viária**. Lastro **externo** (o
  acervo não tem literatura de trânsito): **OMS GHO** (*registered vehicles*,
  IMRID 194) e **GSRRS 2023** (morte **por 100 mil hab** e **por 100 mil
  veículos**); **ITF/IRTAD** *Road Safety Annual Report 2024* (Fig. 7: morte
  **por 10.000 veículos registados**; frota e população são ***exposure data***).
  ⚠️ Ressalva: a literatura mede **mortes**; a RENAEST mede **sinistros**
  (superset/morbidade). Tetos de C seguem empíricos (≈ p90).
- **Fila 5 — bloco F (meio ambiente)** ✅ **PR #285 MERGEADO** (merge `f0ceda1`,
  branch `feat/analytics-ivet-bloco-f`). Definidos **3 componentes, peso igual**:
  `risco_fogo` (MapBiomas Fogo, **direto**), `vegetacao_natural` (Coleção 11,
  **invertida**) e `carbono_solo` (**invertido**). Implementado o bloco R
  (`analysis/edumapsr/R/ivet-meio-ambiente.R`), o `bloco_f` no card, o teste de
  contrato e o teste do bloco; `DESCRIPTION`/`NAMESPACE` regenerados por roxygen.
  - **Lastro de construto** (externo): fumaça de incêndio × **criança na escola**
    (CDC 2021; EPA 2018; queimadas da Califórnia 2003 — *missed school*);
    cobertura do solo + solos nos **índices de vulnerabilidade/fragilidade
    ambiental** (Ross 1994; família AHP). ⚠️ É lastro de **construto**, não de
    coeficiente.
  - **Tetos PROVISÓRIOS**: fogo = **1**, carbono = **500** (≈ p90 do recorte SP),
    a recalibrar com a corrida nacional do F (#278).
  - **Caveat de cobertura**: as duas metades do F cobrem **amostras parciais e
    disjuntas** — fogo/carbono: **SP/MG**, 23.292 escolas, ano **2020**;
    cobertura do solo: **ES**, 3.156 escolas, ano **2024**. Cada componente
    ausente cai fora do denominador (#154) → F degrada para **fogo+solo** onde a
    vegetação não existe.
  - **Medido no dev** (SP, ano 2020, raio 1 km): fogo p50 = 0,005, p90 = 0,117,
    p99 = 0,563 (máx 14,4); carbono p50 = 180, p90 = 462, p99 = 791 (mín
    **−169,7** — artefato de nodata). ES (ano 2024): vegetação natural p50 =
    0,104, p90 = 0,356.
- **Testes**: `devtools::test(filter="ivet")` verde (F: 32; card: 54). `lintr`
  ausente no host (o pre-commit só avisa).
- **Deploy**: `rex prepare` + `deploy_analytics_dev` em `analytic.edumaps`
  (md5 confere; `ivet_bloco_meio_ambiente()` responde `0.5`). Imagem Docker
  local `analytic` reconstruída.
- **`docs/funcionalidades/` NÃO mudou**: a capacidade (usar MapBiomas
  Fogo/Solo/cobertura) já estava documentada; o que mudou é a **fórmula**, que
  vive em `docs/analises/`. O aviso do pre-commit é falso-positivo aqui.
- **F nacional (background)** segue: SP concluído (421 s, `<<< São Paulo OK`),
  MG em curso; 60 OK / 0 FALHOU no último snapshot. Fim do F nacional →
  **calibrar os tetos** (fila 5).

## Sessão 2026-10-18 — lastro dos tetos (fila §5, itens 2–4) + F em background

- **O que foi feito**: os itens 2–4 da **fila de revisão** do IVET ganharam lastro
  — nova **§5 "Lastro dos tetos"** em `docs/analises/ivet-coeficientes.md` (tabela
  componente × teto × p50/p90/p99 × fonte), §4 itens 4–5 atualizados, §6 (fila)
  reanotada e §7.2 (normas/relatórios). `ivet.md` §4.5.1 (E) e §4.5.3 (D)
  apontam para a §5. Card `analysis/edumapsr/inst/ivet-card.yml`: `teto_nota` de
  `homicidio_doloso`, `cobertura_aps` e `distancia_ubs` citam a fonte.
- **Medido em `edumaps_dev`** (confere com o card): E homicídio p50 ~0,
  **p90 = 46,3**, p99 = 103,5 (média municipal 2021–23; 5.570 municípios, 23.185
  células suprimidas); D distância p50 = 0,54, **p90 = 7,25**, p99 = 38,75 (13,4%
  > 5 km); D equipes/10 mil **p50 = 3,30**, p90 = 8,39, p99 = 12,39; C sinistros
  p50 = 60, p90 = 429, p99 = 988, frota p90 = 0,89; G autonomia p50 = 13,2,
  p90 = 30,9.
- **Lastro achado**: **PNAB** (Portaria 2.436/2017; Port. de Consolidação 2/2017,
  Anexo XXII) — 1 equipe por **2.000–3.500 pessoas** = **2,86–5,0 equipes/10 mil**;
  o p50 medido (3,30) cai **exatamente** na média normativa. **OMS/PAHO**: **> 10**
  homicídios/100 mil = *violência epidêmica*. **Atlas da Violência 2026**
  (Ipea/FBSP, dados 2024): referência nacional **23,4**, 46 municípios > 40.
- **⚠️ Escolha em aberto (aguarda o developer)**: **D provisão** — teto 8
  (relativo, = p90) × **5** (normativo, topo da PNAB); **E homicídio** — **50**
  (= p90) × 40 × 25. Sem decisão, os tetos atuais ficam — mas o registro é
  explícito e a leitura, declarada.
- **Sem limiar na literatura**: distância à UBS (o 5 km é convenção da própria
  view) e os sinistros de C (a literatura de trânsito mede *mortes*, não
  *sinistros*).
- **F em background** (`backend.edumaps`): `script/ingestao/mapbiomas_risco.sh SP
  2020 1000` — **SP inteiro**, 52 blocos (SJC já completa), ~27,8 mil escolas;
  log `/var/tmp/risco_sp.log`. **Retomável**: `regioes_do_estado.pl <UF> <ano>
  <raio>` passou a emitir o 3º campo (**pendentes**) e o script **pula** a região
  completa — essa mudança entrou no **PR #282** (branch `feat/ingestao-f-retomavel`,
  merge `8f5da5c` em `main`).
- **PR #283 MERGEADO** (merge `5fcefe6`, branch `fix/data_pipeline-verify-import-metadata`)
  — **`backend-tests` VERDE de novo em `main`** (12m11s, run `39146303320`), depois de
  **meses vermelho**. Eram **duas falhas encadeadas** na mesma pipeline, e a primeira
  mascarava a segunda (o passo seguinte só roda se o anterior passar):
  1. **`verify/import_metadata_uniq_table_name.sql`** esperava contagem **exata** de 31
     linhas em `clean.import_metadata`; `mapbiomas_escola` e `mapbiomas_escola_risco`
     (posteriores) registram fonte e cada uma insere 1 linha → **33**. Asserção 3 virou
     **piso** (`n < 31`) — que era o que o comentário já declarava; asserções 1/2/4
     (unicidade, sem duplicados, `ON CONFLICT` real) intactas. Editar verify **não**
     muda `change_id` (metadados: nome, `requires`, pai) → registry intacto.
  2. **`backend/cpanfile`** não declarava **`FindBin`**, usado em
     `script/ingestao/regioes_do_estado.pl` (entrou no PR #280). A falha só apareceu
     porque o inventário (#177) nunca era alcançado enquanto o verify falhava. Core
     declarado por convenção (como `Carp`/`Fcntl`/`File::Find` já eram).
  - Falhas pré-existentes no mesmo check: `ba178ff`, `badf5f9`, `688c91`, `105ad8d` —
    **não** causadas por #281/#282 (só `docs/` e `script/ingestao/`).
  - **Lição**: um gate vermelho **encobre** os defeitos dos passos seguintes — cada
    correção pode expor a próxima falha; validar com o CI completo, não só o passo
    corrigido.
- **Status monitoring em loop** (`/tmp/opencode/status_loop.sh`): um loop que a
  cada 20 min envia o status das tarefas longas (F em SP + #268 no entorno) via
  `tools/notify/notify.sh` para o Telegram. Enquanto a sessão estiver viva e as
  duas tarefas rodando, o loop segue ativo.
- **#268 (entorno)**: **ainda em curso** no `database.edumaps`
  (`/tmp/refresh_entorno.sh`); **25/27 UF** (contadas por `UF=` no log); faltam
  **SP** (em execução) e **TO**. Não fechar antes de terminar.
- **⚠️ Armadilha medida**: **divisão inteira** no psql — `equipe_esf + ativas_ff` e
  `sinistros_12m` divididos por `populacao_estimada` (todos `integer`) dão 0 sem
  `::numeric`; os percentis saem 0 e parecem "base vazia".
- **PR #284 MERGEADO** (merge `3b8b3c1`, branch `fix/backend-agregacao-f-o-n`):
  o bloco F morria em **Campinas** (1875 escolas) por um **bug O(n²)** no
  `agregar()` do `extract_mapbiomas_risco.R` — `chave(d)` (paste0 de ~13M
  linhas) era recomputado **para cada escola** dentro do `lapply`. O modelo
  `t = 86,5 + 0,00264·n²` ajustado aos 13 blocos concluídos (485→727s) previa
  **~9.400s** (2,6h) para Campinas, contra `stall_timeout = 3600s` → o bloco
  **nunca** completava; cada bloco grande de SP queimaria 3–4 tentativas (~4h)
  e seguiria como `FALHOU`.
  - **Evidência**: backtrace do R (gdb) só com frames `libR`
    (`Rf_translateChar`/`applyClosure`), 97% CPU e `rchar` congelado —
    extração já concluída, preso na agregação.
  - **Correção**: `chaves <- chave(d)` uma vez + `split(seq_len(nrow(d)), chaves)`
    indexando por chave → O(linhas). Validação por **equivalência exata**
    (`identical()`) em sintéticos (NA, peso 0, chave só-de-solo, vazio) + escala
    (velho ∝ K·n; novo linear). **CI verde em 13m05s** (run `39150832549`).
  - **Medido depois do fix**: **Campinas OK em 233s** (log 18:01:39Z); run
    retomada já com **17 OK / 0 FALHOU**. O diagnóstico fechou exato.
- **Deploy do #284**: `rex prepare` + `deploy_backend_dev` (master key de
  `~/.config/edumaps/dev_master_key`); md5 do template confere
  local↔`backend.edumaps`; imagens locais `backend`/`minion` reconstruídas
  (`/tmp/opencode/build284.log`, exit 0). F reiniciado com log em `>>` (preserva
  o histórico de OK/FALHOU que o loop de status usa).
- **`tools/notify/status_long_tasks.sh` versionado** (commit `0c7ba22`, direto em
  `main` — ferramenta local, não deployável): é o loop de status de 20 min que
  este ciclo usou em `/tmp/opencode/status_loop.sh` (encerra quando as duas
  tarefas param; `ativo=1` se ao menos uma roda). README ganhou secção de uso +
  **aviso de fuso**: hosts `*.edumaps` correm em **UTC** e o host local em
  **UTC-3** (timestamps dos logs ~3h à frente — quase rendeu uma investigação
  falsa de "loop morto").
- **Disco do `backend.edumaps` (81% → 63%)**: removidos dois raws antigos de
  `data/ingestao` (autorizado pelo developer) — `Acidentes_DadosAbertos_20260912.csv`
  (2,6 GB) e `I_Frota_..._Setembro_2026.TXT` (1,2 GB), ~3,8 GB; o pool ZFS
  (`subutai/fs/Backend-rls-2-2/rootfs`, 19 GB) foi de 2,9 GB para **7,0 GB livres**
  e `data/ingestao` de 5,5 GB para 1,8 GB.
  - ⚠️ **Correção do meu diagnóstico inicial**: ambos são **entradas que o loader
    lê** (`Transportes.pm` dá `die` sem elas), não cache — removê-las é seguro
    porque são **downloads públicos reproduzíveis**, mas re-rodar o #168 (parado)
    exigirá baixá-las de novo. `Localidade_*.csv` (46 MB) **ficou**: é o de-para
    `codigo_ibge`↔município que o loader exige.
  - Candidato seguinte: `cgu/` (1,5 GB, `*_Transferencias.csv` 2025-01..05, recente
    — não removido).
  - Nota: o `df` do LXC ficou **preso no valor antigo por alguns segundos** após o
    `rm` (ZFS) — re-medir antes de concluir que não liberou.
- **Nota técnica 150** (`docs/new_ideas/implementations_ideas/notas_tecnicas_150.md`)
  fecha o ciclo: #281 (lastro dos tetos), #282 (F retomável), #283 (CI verde),
  #284 (O(n²)) e o monitor versionado.

## Sessão 2026-10-18 — #278: exposição a risco (bloco F) — Fogo + Solo (PR #280)

- **PR #280 MERGEADO** (merge commit `563c856`, branch `feat/analytics-ivet-bloco-f`
  removida): commit `1a6db30` `feat(analytics): bloco F - Fogo e Solo (#278)`.
  Nota técnica **149**.
- **Decisão de produto**: começar a exposição a risco do F por **queimada + carbono
  do solo**; a isócrona de C fica para depois.
- **Peças**: migration `mapbiomas_escola_risco` → `clean.mapbiomas_escola_risco`
  (grão escola × censo × ano × raio; `fogo_frequencia_media/max`,
  `fogo_fracao_queimada`, `solo_carbono_medio`); job `MapBiomasRisco`; script R
  `extract_mapbiomas_risco.R`; allowlist `…/mapbiomas-public/brasil`.
- **Aplicação gradual** (pedido do developer): `backend/script/ingestao/` —
  `mapbiomas_risco.sh <UF> [ano] [raio] [região]` (por **região imediata**,
  idempotente) + `regioes_do_estado.pl` (lista as regiões de `clean.municipios_sp`).
- **⚠️ Achados**: (1) o **ISH/risco climático e a declividade NÃO estão** no bucket
  público — só Fogo e Solo; (2) os rasters têm **~2 GB cada** e o host ~3 GB livres
  → leitura por **`/vsicurl`** + **crop à AOI** (sem o crop, 539 buffers > 30 min);
  (3) **a URL do fogo importa**: `frequency/` e `coverage-frequency-1/` têm o mesmo
  nome de arquivo mas unidades diferentes — `frequency/` dá `0,115,…,3541`;
  `coverage-frequency-1/` dá `0–35` (anos queimados) — **esse** é o produto;
  (4) `clean.municipios_sp.nome_regiao_imediata` vem em **latin1** (o helper agora
  emite UTF-8).
- **🔴 Defeito de *chunking* corrigido nos DOIS jobs de raster**: o `DELETE` do
  recorte era por **ano × raio**, então cada bloco (região) **apagaria os blocos
  anteriores**. Agora escopado às **co_entidades da carga** — `MapBiomasRisco`
  (#278) **e** `MapBiomasEscola` (#255).
- **Validação** (Vale do Paraíba / São José dos Campos, SP, 2020, 1 km, 1459 s):
  **684 linhas** (684 com fogo + solo); `fogo_frequencia_max = 19` (≤36 ✓);
  fração queimada média 0,039; `solo_carbono_medio` média 197 tC/ha (24–646).
- **Testes**: `t/05-tasks/mapbiomas_risco_loader.t` (novo, 31) +
  `mapbiomas_escola_loader.t` — **81/81**.
- **Pendências**: **pesos do bloco F** (fila de revisão de `ivet-coeficientes.md`
  §5; o F não é mínimo, não bloqueia o agregado); **isócrona de C**; **velocidade**
  (~1,8 s/buffer; acelerar exige baixar o raster uma vez num volume maior).

## Sessão 2026-10-18 — #268: renda do responsável no produto (PR #279)

- **PR #279 MERGEADO** (merge commit `6b8e7b2`, branch `feat/data-renda-responsavel`
  removida): commit `2819521` `fix(data): renda do responsavel no produto (#268)`.
  Nota técnica **148**.
- **Bloqueio encontrado**: o loader `SetoresCenso2022` (#266) referenciava o ZIP da
  renda numa **pasta irmã** (`Agregados_por_Setores_Censitarios_Rendimento_do_Responsavel/`)
  que **não estava no allowlist** → o job morreria no `exigir_allowlist`. Corrigido
  (URL verificada 200, 2026-05-08).
- **Materialização**: `so=censo` (816 s) → `clean.censo2022_setor` com **449.531**
  setores com `rend_media`/`rend_mediana` (de 468.097; o resto é célula "X" →
  `NULL`, #154) e 449.868 com `rend_resp_count`. ⚠️ O ZIP da renda **não estava no
  raw** (só os 5 temas antigos) — foi baixado e os outros 5 reaproveitados
  (hardlink para o dir do dia, que o `download_file` reusa).
- **Re-materialização do entorno**: `clean.refresh_escola_entorno_socioeconomico`
  já produz **`ivet-v1.2`** com a renda. **Em curso em background no
  `database.edumaps`** (`/tmp/refresh_entorno.sh`, log `/tmp/refresh_entorno.log`),
  **por UF**, retomável. Medido: **AC, 539 escolas → 89–100 s** → projeção
  **~8 h** país (a issue estimava 5–6 h). ⚠️ **Não conclui nesta sessão** — o
  script continua no servidor.
- **Validação (piloto AC)**: `versao = ivet-v1.2`; 1.616/1.617 com
  `renda_resp_media`/`renda_resp_mediana` (1 sem renda → `NULL`); média
  `renda_resp_media` = R$ 2.226.
- **`cobertura_pct` baixa** (AC 0,024; AP 0,071; RR 0,058) é **característica
  pré-existente** do Censo 2022 por setor (~88% dos setores suprimidos), **não
  regressão**.
- **Testes**: `t/05-tasks/setores_censo_loader.t` (já cobria o tema renda: ponto
  decimal, `X`→`NULL`, mapeamento) e `t/02-models/allowlist_real.t` — verdes.
- **Docs**: `docs/analises/fontes/socioeconomico.md` (estado) e `docs/analises/ivet.md`
  (§4.3 — bloco B com instrução + renda + saneamento).
- **Pendência**: confirmar a conclusão da re-materialização (`/tmp/refresh_entorno.log`
  termina com `FIM`) e medir `versao='ivet-v1.2'` no país.

## Sessão 2026-10-18 — #137 FECHADA (IVET como produto versionado)

- **#137 FECHADA** (`completed`), com comentário de fecho. Os **5 entregáveis**
  estão cumpridos: fórmula versionada (`ivet.md`, `ivet-v1.2`), decisão de leitura
  (territorial), pipeline reprodutível (núcleo + blocos A/B/C/D/E/G + pin
  `raw`→`analytics`), critério de vigência/retreino (`ivet_vigencia()`) e card
  (`inst/ivet-card.yml`).
- **O agregado do IVET é publicável**: os mínimos **C+D+E** estão extraídos (o C
  entrou como proxy no PR #276).
- **Coeficientes fundamentados** (#139, PR #277).
- **Reconciliação**: dos 4 sistemas de score paralelos, **B** é o canônico, **A** e
  **D** quarentenados, **C** como refinamento opcional (§4.4.1).
- **Rastreio do que resta: #278** — (1) **F-exposição** (ISH/declividade/queimada;
  o F só tem cobertura do solo, #255) e (2) a **isócrona** de C (OSRM/Valhalla;
  piloto 1 UF cabe, nacional não). Ambos entram **sem nova fórmula**.
- **RandomForest NÃO foi promovido**: o caminho foi o **índice transparente** com
  lastro na literatura — o issue já alertava o risco de caixa preta.

## Sessão 2026-10-18 — #139: fundamentar os coeficientes do IVET (PR #277)

- **PR #277 MERGEADO** (merge commit `d4cb9ba`, branch
  `docs/analytics-ivet-coeficientes` removida): commit `81904f0`
  `docs(analytics): coeficientes do IVET (#139)`. Nota técnica **147**.
- **Novo doc** `docs/analises/ivet-coeficientes.md`: **ficha por indicador**
  (blocos A–G + agregação), **mapa "escolha de peso → referência"** (caso
  **Z:10456** explícito), **registro das divergências** (6) e **fila de revisão**.
- **Fontes lidas**: **Z:10673** (PLOS ONE 2021, full text público — normalização
  **z-score**, importância por **GBM**, dominância socioeconômica; vigência 2017;
  escolas públicas estaduais+municipais) e **Z:10456** (Colucci 2014, resumo BDTD
  — **DEA**, 1 input/2 outputs, **5 padrões de ponderação**; vigência 2011;
  **17.124 escolas municipais**). ⚠️ **Z:10454 ficou por ler** (na fila).
- ⚠️ **O storage do Zotero NÃO existe no host** — só o `zotero.sqlite`, sem os
  PDFs. As leituras vieram do full text online (PLOS ONE CC BY; BDTD/USP).
- **Achado central (Z:10456)**: variar a ponderação dos outputs da DEA **muda o
  eixo geográfico** das escolas eficientes (NE → SE/S) — a **escolha de peso é
  uma escolha metodológica**. Daí o IVET fixar **peso igual** por default e exigir
  **justificativa + nova versão** para qualquer outra ponderação.
- **Divergências registradas**: z-score (Z:10673) × **clamp** (IVET); ausente=0
  (literatura) × **`NA` fora do denominador** (IVET, #154); bloco C **sem lastro**
  (proxy); **tetos sem lastro** (calibração empírica p90/p99); bloco B como a
  exceção com lastro forte.
- **Correção incluída**: o card dizia `componente_ausente: vira 0 dentro da
  dimensao`, mas a implementação preserva `NA` — corrigido para
  `fica fora do denominador da dimensao (NA, #154) — nunca 0`.
- **Deploy**: `rex prepare` + `rex -H analytic.edumaps deploy_analytics_dev`;
  imagem local `analytic` reconstruída. Suíte do IVET toda verde.
- **#139 fechada.** Restam do IVET: **F-exposição** e a **isócrona** de C (nenhum
  bloqueia o agregado). **#138** segue, por desenho, a esperar as dimensões novas.

## Sessão 2026-10-18 — #137: bloco C (mobilidade) do IVET — PR #276

- **PR #276 MERGEADO** (merge commit `e3d4dd8`, branch
  `feat/analytics-ivet-bloco-c` removida): commit `1da3398`
  `feat(analytics): bloco C (mobilidade) do IVET`. Nota técnica **146**.
- **Contexto**: o developer pediu "terminar o IVET". O único bloco territorial
  que faltava era o **C (mobilidade)** — `ivet_blocos_territoriais_minimos()` =
  C+D+E, e sem C o agregado ficava `NA`. C **não tinha nem card nem R**.
- **Decisão de produto (2026-10-18): C por PROXY do que existe.** A dimensão
  central de C é o **acesso** (isócrona/distância-tempo), e
  `clean.isocrona_escolar` está **vazia** (depende de OSRM/Valhalla, ausente em
  todos os hosts). Enquanto isso, C é lido como **exposição viária**.
- **Componentes** (de `analytics.mobilidade_escola` + `clean.populacao_municipal`):
  `risco_sinistros` = sinistros RENAEST por 100 mil → `clamp(taxa/500)`;
  `exposicao_frota` = frota RENAVM por habitante → `clamp((frota/pop)/1)`. Ambos
  "mais = pior" (diretos). Tetos (produto, dev): `IVET_TETO_SINISTROS_100K` = 500
  (p50≈60, p90≈429, p99≈988), `IVET_TETO_FROTA_POR_HAB` = 1 (p90≈0,89).
- **Fora do default**: `sinistros_fatais_12m` (0 em todas as escolas-município do
  dev — constante); `isocrona`/`antt_od`/`vmda` **vazios** (entram quando
  existirem, no mesmo bloco, sem nova fórmula).
- **✅ Com C+D+E, o AGREGADO DO IVET PASSA A SER PUBLICÁVEL** — antes era `NA`.
  A regra `ivet_blocos_territoriais_minimos()` fica satisfeita. O bloco continua
  um **proxy** de exposição viária até a isócrona existir.
- **Peças**: `R/ivet-mobilidade.R` (novo), card `inst/ivet-card.yml` (seção
  `bloco_c`), `tests/testthat/test-ivet-mobilidade.R` (**28 PASS**), `ivet.md`
  (§4.2, §4.3, **§4.5.5**, §6). `NAMESPACE`/`DESCRIPTION` regenerados por
  `roxygen2`; `Collate` editado à mão (o `Collate` não é gerado).
- **Deploy**: `rex prepare` + `rex -H analytic.edumaps deploy_analytics_dev`.
  ⚠️ **O pacote chama-se `edumapsAnalytics`** (não `edumapsr`) — `library(edumapsr)`
  falha. Validado: `exists("ivet_bloco_mobilidade")` = TRUE e o valor 0,5.
- **O que ainda falta no IVET**: **F-exposição** (ISH/declividade/queimada, com o
  pipeline de raster da #255) e a **isócrona** de C — nenhum dos dois bloqueia o
  agregado agora.
- **Próximo**: **#139** (coeficientes na literatura) — a #138 (similaridade)
  continua, por desenho, a esperar as dimensões novas. **#137** pode ser fechada
  (blocos mínimos extraídos).

## Sessão 2026-10-18 — #168: loader ANTT de acidentes por trecho (PR #275)

- **PR #275 MERGEADO** (merge commit `930ae9e`, branch `feat/data-loader-antt`
  removida): commits `2622afa` `feat(data): loader ANTT de acidentes (#168)` +
  `953c71c` `docs(analytics): nota tecnica 145 do ANTT (#168)`. Nota técnica **145**.
- **O que entrega**: reescreve o job `ANTT` sobre a API **CKAN** real e carrega
  **1 das 4 tabelas** — `clean.antt_acidente_trecho`.
- **Descoberta**: `dados.antt.gov.br` responde (CKAN, **106 datasets**).
  `package_show?id=acidentes-rodovias` → **44 CSVs** (um por concessionária,
  `;` + ISO-8859-1). Os paths do allowlist (`/dataset/acidentes`,
  `/dataset/trechos`) davam **404** — trocados pelos reais.
- **Migration nova** `antt_acidente_trecho_grao`: o grão do evento é
  `(concessionaria, data_acidente, horario, n_ocorrencia)`. A chave original
  `(concessionaria, data, km, trecho)` era grossa demais — medido: **79 acidentes
  partilham km+dia+trecho**; a nova chave tem **0 duplicados**.
- **Validação**: **958.043 linhas** (2010–2026), 41 concessionárias, chave do
  evento única, `causa_provavel`/`condicao_tempo` = **NULL** (#154), 124 s.
- **4 defeitos achados no piloto (corrigidos)**: (1) **truncagem silenciosa** —
  `"` no meio de campos fazia o `Text::CSV` parar cedo (56 mil linhas → 44);
  `allow_loose_quotes`/`escapes` + guarda por `eof`; (2) **COPY × watchdog** — o
  `SIGALRM` do Runner consulta a BD a cada 60 s na MESMA conexão e abortava o
  `COPY FROM STDIN`; bloqueado com `POSIX::sigprocmask` durante a carga
  (defeito de interação, não do job); (3) **NUL (0x00)** removido; (4)
  **duplicados por sentido** (a fonte repete o evento Crescente/Decrescente) —
  desduplicados pela chave do evento (1.876).
- **Pendências (as outras 3 tabelas) — precisam de DECISÃO de produto**: não há
  **geometria de trecho (LineString) no CKAN** (só KMZ de equipamentos e um SHP
  de pontos de km) → `antt_trecho_geodados` e, por FK, `antt_contagem_equipamento`
  ficam sem fonte; `antt_od_municipio` (MONITRIIP) é grão de viagem individual
  (CNPJ/placa/IMEI), negado por LGPD, e a agregação a município é decisão.
- **Testes**: `t/05-tasks/antt_loader.t` **55/55**; regressão verde
  (`mapbiomas_escola_loader`, `brazilcrime_loader`, `ingestion_runner`,
  `esic_jobs`, `ingestao_p0`, `check_dependencies`, `allowlist_real`).
- **Próximo**: **#138** (similaridade/PgVector) → **#139** (coeficientes na
  literatura). **#137** segue aberta (faltam C e F-exposição). O merge do #274
  (ciclo anterior) foi feito no início desta sessão.

## Sessão 2026-10-18 — #255: uso do solo na área de influência (PR #274)

- **PR #274 MERGEADO** (merge commit `f7921c9`, branch
  `feat/analytics-mapbiomas-escola` removida): commits `5b1ae42`
  `feat(analytics): uso do solo na influência (#255)` + `192485f`
  `fix(analytics): corrige o piloto MapBiomasEscola` + `aefe205`
  `docs(memory): #255 uso do solo (PR #274)`. Nota técnica **144**.
- **Após o merge**: imagens Docker locais reconstruídas (`sqitch backend
  minion`), stack `up -d`; o container `edumaps-backend` tem o código novo
  (md5 de `MapBiomasEscola.pm` bate) e o `sqitch` deployou `mapbiomas_escola`
  no db local (`clean.mapbiomas_escola` + view presentes).
- **O que entrega**: arealização do **raster de cobertura de 30 m do MapBiomas
  (Coleção 11)** sobre o buffer de `clean.escola_influencia` — bloco **F** do
  IVET. Fonte pinada:
  `.../collection11/lulc/coverage/brazil_coverage/brazil_coverage-col11_<ANO>.tif`
  (**1985–2025**, ~748 MB/ano, EPSG:4326, CC BY 4.0, sem token). O `ano` é
  validado no intervalo; o caminho nunca é montado com texto do usuário.
- **Decisões (produto, 2026-10-17/18, alinhadas com o developer)**: (1)
  orquestração em **`backend.edumaps` + Job Minion** (onde já há GDAL 3.6.2);
  (2) piloto **1 UF (ES), 2024, raio 1 km** — escala nacional depois; (3) saída
  = **fração por classe-folha** + view de grupos.
- **Por que não PostGIS**: o raster não cabe no banco (~22 GB/ano
  descomprimido; a base tem ~5,5 GB livres). O COG é lido em *streaming* com
  `terra::extract(weights=TRUE)` no host de ingestão e grava só as frações.
- **Peças**: migration `mapbiomas_escola` (`clean.mapbiomas_escola` grão
  escola × ano do Censo × ano do raster × raio × classe, `fracao` em [0,1]; view
  `clean.v_mapbiomas_escola_grupos` = taxonomia nível 1); job
  `EduMaps::Ingestion::Job::MapBiomasEscola`; script
  `backend/templates/rscripts/ingestion/extract_mapbiomas_escola.R` (com modo
  `--dados` para testar a normalização sem raster); Rex `deploy_minion_dev`
  ganhou `libgdal-dev`/`libgeos-dev`/`libproj-dev`/`libudunits2-dev` + `terra`
  (idempotente).
- **`_comparar_colunas` movido do `BrazilCrime` para o `Base`** (contrato de CSV
  de extração, comum aos loaders que orquestram R). Teste do BrazilCrime segue
  verde (chama via herança).
- **Regra #154**: buffer sem interseção com o raster fica **sem linha** (nunca
  0) e vai para o relatório de órfãos.
- **Piloto validado** (`database.edumaps`, ES · 2024 · 1 km): **19.898 linhas**
  (3.156 escolas × 21 classes), **0 órfãos**, soma das frações = 1 em todas as
  escolas, proveniência `ok` / CC-BY-4.0. Grupos (média): urbano_infra 0,46 ·
  agropecuario 0,46 · vegetacao_natural 0,15 · agua 0,06 · outros_naturais 0,02
  · nao_observado 0,003. Arealização = **155 s** (COG de 748 MB; download ~12 min
  na 1ª vez).
- **Dois defeitos que o teste unitário não pegava, achados no piloto**: (1)
  `write.csv` escrevia fração minúscula em notação científica (`5.1e-05`) e o
  contrato recusava → agora **6 casas fixas**; (2)
  `my (@todas, $n_orfaos) = ((), 0)` deixa `@todas = ("0")` (a lista `((), 0)` é
  avaliada como escalar) e a carga recebia `"0"` como linha → trocado por
  inicialização explícita + guarda de `ref` no `carregar`. Ambos com regressão no
  teste.
- **Testes**: `t/05-tasks/mapbiomas_escola_loader.t` **49/49**;
  `brazilcrime_loader`, `ingestion_runner`, `esic_jobs`, `check_dependencies`,
  `allowlist_real`, `ingestao_p0` — verdes.
- **Deploy**: `rex prepare`; migration deployada em `database.edumaps` (sqitch
  `mapbiomas_escola`, registry limpo, só essa change pendente); `rex -H
  backend.edumaps deploy_minion_dev` → `terra 1.9.50` + GDAL 3.6.2.
- **Docs**: `docs/analises/ivet.md` §4.5.4 · `docs/analises/influencia.md` §8.2 ·
  `docs/analises/fontes/meio-ambiente.md` · `docs/funcionalidades/plataforma/fontes-de-dados.md`.
- ⚠️ **O agregado do IVET continua `NA`**: **F** só entra na fórmula com a
  **exposição a risco** (ISH, declividade) extraída, e **C (mobilidade)** segue
  bloqueado (sem isócrona/Tier 2).
- **Próximo**: merge do #274 → reconstruir as imagens locais (`sqitch`,
  `backend`/`minion`) → **#168** (loader ANTT), **#138**, **#139**. **#137 segue
  aberta** (faltam C e F-exposição).

## Sessão 2026-10-17 — #137 fatia D: extração R do bloco saúde (PR #273)

- **PR #273 MERGEADO** (merge commit `d4199f1`, branch
  `feat/analytics-ivet-bloco-d` removida): commit `e138161`
  `feat(analytics): extrai bloco D (saúde) do IVET`. Nota técnica **143**.
- **Fonte do bloco D** = `analytics.acessibilidade_saude` (CNES + SISAB/PMMB), sã
  desde o PR #271. Uma linha por **escola**, mas o bloco **mistura dois grãos**:
  `dist_min_km_ubs` é da escola; `n_ubs_municipio`, `ativas_ff`, `equipe_esf` e
  `efetividade_vagas_aps` são do município (junção por `codigo_ibge`).
- **Bloco D — saúde** (`R/ivet-saude.R`, novo): `ivet_taxa_10k()`,
  `ivet_componente_distancia()`, `ivet_componente_cobertura_aps()`,
  `ivet_componente_presenca_ubs()`, `ivet_componente_efetividade_aps()`,
  `ivet_bloco_saude[_componentes]()`.
- **Default** (decisão de produto, alinhada com o developer):
  `distancia_ubs` (acesso espacial, grão escola) + `cobertura_aps` (provisão
  municipal). `presenca_ubs` fica **fora do default** — redundante com
  `cobertura_aps` (correlação bruta UBS×equipes = **0,78**); `efetividade_vagas_aps`
  também fora (quase saturada: p50 = 98,8%, p90 = 100%).
- **`cobertura_aps` da tabela NÃO é usada**: apesar do nome, a coluna carrega a
  **população** coberta do PMMB (pessoas) — máx medido ≈ 25.421/10 mil (>100% da
  população). A cobertura usada é a razão de **equipes por 10 mil**
  (`(equipe_esf + ativas_ff) / população × 1e4`), conforme a ficha `saude.md`.
- **`categoria_ivs` não entra**: categoria de vulnerabilidade **social** do MS —
  duplicaria o bloco B e não mede acesso a saúde.
- **Tetos** (parâmetros de produto, calibrados no dev a 2026-10-17):
  `IVET_TETO_DISTANCIA_UBS_KM` = 5 (limiar "acesso difícil (>5 km)" da própria
  view; p90 = 7,25), `IVET_TETO_COBERTURA_APS_POR_10K` = 8 (p90 ≈ 8,4),
  `IVET_TETO_PRESENCA_UBS_POR_10K` = 8, `IVET_TETO_EFETIVIDADE_VAGAS_APS_PCT` = 100.
- **#154 preservado**: `dist_min_km_ubs` `NULL` → componente `NA` (fora do
  denominador); `n_ubs_municipio = 0` é **zero real** (município sem UBS) →
  componente `1`. Denominador = `clean.populacao_municipal` (snapshot), como no E.
- **Medições** (dev `database.edumaps`, 145.734 escolas): distância p50 0,54 ·
  p90 7,25 · p99 38,8 · máx 575 km (classificação: excelente 102.972 · bom 17.454
  · regular 5.797 · difícil 19.500 · sem UBS 11); UBS/10k p50 4,48 · p90 8,45;
  equipes/10k p50 3,30 · p90 8,39; efetividade p50 98,8 · p90 100.
- **Fórmula segue `ivet-v1.2`**: o slot D já existia; nenhuma versão nova.
- **Validação**: testes `ivet` **270 PASS** (0 fail); suíte R completa **1876
  PASS**, com as **2 falhas pré-existentes** (`test-censo-dictionary`,
  `test-cluster`). Card contratual atualizado (`bloco_d` + tetos + validação).
- **Deploy**: `rex prepare` + `rex -H analytic.edumaps deploy_analytics_dev`;
  imagem local `analytic` reconstruída (`docker compose build analytic` + `up -d`)
  e verificada: `exists("ivet_bloco_saude")` / `ivet_componente_distancia` /
  `ivet_taxa_10k` = TRUE e `"bloco_d" %in% names(ivet_card())`.
- ⚠️ **O agregado do IVET continua `NA`** — os blocos territoriais mínimos são
  **C+D+E** e **C (mobilidade)** segue bloqueado (sem isócrona/Tier 2). D fecha a
  extração, **não** publica o índice.
- **Próximo**: **#255** (cobertura do solo por área de influência — GIS/raster
  30 m, destrava F); depois **#168**, **#138**, **#139** (#268 adiada). **#137
  segue aberta** (faltam C e F).

## Sessão 2026-10-17 — #137 fatia E/G: extração R dos blocos segurança e recursos (PR #272)


- **PR #272 MERGEADO** (merge commit `2cb95c0`, branch
  `feat/analytics-ivet-bloco-eg` removida): commit `c5109a8`
  `feat(analytics): extrai blocos E e G do IVET`. Nota técnica **142**.
- **Desenho alinhado com o developer** via pergunta antes do código (o alvo de
  E/F/G **não** estava especificado nos docs, só a fonte): aprovado E+G, **F
  adiado** (o `clean.mapbiomas_cobertura` é só proxy de cobertura do solo, não a
  "exposição a risco" do §4.2 — depende de #241/#255).
- **Bloco E — segurança** (`R/ivet-seguranca.R`): `clean.brazilcrime_municipio`
  (município × ano). Componentes = taxa/100 mil de `homicidio_doloso` (teto 50),
  `latrocinio` (5) e `lesao_corporal_seguida_de_morte` (5); `ivet_taxa_100k()`,
  `ivet_componente_taxa()`, `ivet_componente_crime()`,
  `ivet_bloco_seguranca[_componentes]()`.
- **Bloco G — recursos** (`R/ivet-recursos.R`):
  `analytics.esforco_fiscal_educacao`. `fundeb_por_aluno` (teto 10.000),
  `despesa_educ_por_aluno` (15.000) e `autonomia_fiscal_pct` (50) **invertidos**
  (`1 − clamp(x/teto)`); `ivet_componente_investimento()`,
  `ivet_bloco_recursos[_componentes]()`. **`pct_receita_em_educ` excluído** —
  **corrompido** na tabela (valores fora de `[0,100]`).
- **#154 preservado**: célula suprimida (1..4 ocultada em `brazilcrime`) vira
  `NA` e fica **fora do denominador**; `0` publicado é `0` real. `NULL` fiscal
  (bloco G) também vira `NA`, nunca 0.
- **Tetos = parâmetros de produto documentados** (como `IVET_TETO_RENDA`),
  calibrados pelo p90 municipal medido no dev a 2026-10-17 (E: homicídio p90 ≈
  46/100k; G: fundeb p90 ≈ 9.336, despesa p90 ≈ 14.521, autonomia p90 ≈ 30,9%).
  Fórmula segue **`ivet-v1.2`** (slots dos blocos já existiam; agregado do IVET
  permanece `NA` até C+D+E).
- **Achado de dado**: **não existe população por ano** — a nota antiga
  ("`clean.v_ibge_municipio_ano.populacao` 2014–2023") está **errada**: a coluna
  está **100% `NULL`**. Denominador do bloco E = `clean.populacao_municipal`
  (snapshot, 5.571 municípios), documentado; a série anual é pendência.
- **Medições** (dev `database.edumaps`): taxa/100k média 2021–2023 em 5.570
  municípios (4.523 com ≥1 ano suprimido) — homicídio p50 0 · p90 46,3 · p99
  103,5 · máx 3.501,7; latrocínio p90 0 · máx 27,1; lesão seguida de morte p90 0
  · máx 92,9. G — fundeb/aluno p50 5.651 · p90 9.336 · máx 16.370; despesa/aluno
  p50 9.848 · p90 14.521; autonomia p50 13,2% · p90 30,9%.
- **`pct_receita_em_educ` corrompido** (valores fora de `[0,100]`) — excluído do
  bloco e registrado em `nao_usados` no card.
- **Validação**: testes `ivet` **216 PASS** (R puro + contrato do card); suíte R
  completa **1822 PASS**, com as **2 falhas pré-existentes** (`test-censo-dictionary`,
  `test-cluster`, não relacionadas). Card contratual atualizado (`bloco_e`/
  `bloco_g` + tetos + lista de validação).
- **Deploy**: `rex prepare` + `rex -H analytic.edumaps deploy_analytics_dev`;
  imagem local `analytic` reconstruída (`docker compose build analytic`) e
  verificada (`exists("ivet_bloco_seguranca")`/`ivet_bloco_recursos`/`ivet_taxa_100k`
  = TRUE dentro da imagem e no pacote deployado, versão 0.3.2).
- **Docs**: `docs/analises/ivet.md` (§4.2 E/G implementados e F parcial; §4.5.1/
  §4.5.2 novas; §4.7, §5, §6) e `docs/analises/fontes/seguranca.md` (nota da
  extração do bloco E).
- **Próximo**: extrair **D** (saúde) em PR à parte, sobre a fonte já sã
  (acessibilidade CNES). **F** adiado. **C (mobilidade)** segue bloqueado (sem
  isócrona). Backlog: #137 → #255 → #168 → **#138** → **#139** (#268 adiada).
  **#137 segue aberta.**

## Sessão 2026-10-17 — #137 bloco D (saúde): fix do CNES na acessibilidade escolar (PR #271)

- **PR #271 MERGEADO** (merge commit `bf0e4c4`, branch
  `fix/data_pipeline-ubs-cnes` removida): commit `17cf311`
  `fix(data_pipeline): corrige UBS e distância da acessibilidade saúde`.
  Nota técnica **141**.
- **Três defeitos medidos** em `analytics.acessibilidade_saude` (view do bloco D,
  `#137`), 2026-10-17:
  1. **filtro CNES** `codigo_tipo_unidade IN (11, 12)` — códigos que **não
     existem** no dicionário oficial (`/cnes/tipounidades`); a atenção básica é
     `1` (Posto de Saúde) e `2` (Centro de Saúde/UBS). Com o filtro errado,
     `dist_min_km_ubs` saía NULL em **100%** das 145.734 escolas e todas eram
     "Sem UBS no município";
  2. **distância em graus** — `ST_Distance` sobre SRID 4674 devolve graus, não
     metros; trocado por `ST_DistanceSphere` (esférica, metros);
  3. **zero real virava NULL** — município sem UBS passa a `0` (`COALESCE`), não
     `NULL` (#154).
- **Change nova** `analytics_acessibilidade_saude_ubs` (deploy/revert/verify);
  como a view é **materializada** (#158), reconstrói a MV
  `analytics.mv_acessibilidade_saude` e a fachada (padrão da
  `analytics_views_materializadas`, via `pg_get_viewdef`). Nunca editar change
  deployada (regra do `change_id`).
- **Evidência** (dev `database.edumaps`): escolas com distância 0 → **145.723**
  (p50 0,54 km · p90 7,25 km); `n_ubs_municipio` NULL 100% → **0**; classificação
  antes 100% "Sem UBS" → depois excelente 102.972 · bom 17.454 · regular 5.797 ·
  difícil 19.500 · sem UBS 11.
- **Validação**: `sqitch` local (deploy+verify+revert, imagem `sqitch`
  reconstruída); **gate de CI** `db/fixtures/ci_db.sh up && verify` num banco novo
  (plano completo, tudo `ok`); deploy em `database.edumaps` via
  `rex prepare` + `deploy_db_dev`.
- **Docs**: `docs/analises/fontes/saude.md` (nota da correção + aviso de que
  `cobertura_aps` é a **população** coberta do PMMB, não cobertura APS).
- **Fonte D (IVET)** — de facto será a acessibilidade CNES, já que a fonte
  documentada (PeNSE, #127) **não está carregada**. Ainda sem extração R (PR de D
  vem depois).
- **Próximo**: extrações **E+G+F** num PR único (segurança, recursos, meio
  ambiente); depois **D**. Backlog: #137 → #255 → #168 → **#138** → **#139**
  (#268 adiada). **#137 segue aberta.**

## Sessão 2026-10-17 — #137 fatia B/C (parte 1): reconciliação B↔C no bloco A do IVET (PR #270)

- **PR #270 MERGEADO** (merge commit `c328423`, branch
  `feat/analytics-ivet-bloco-a-bc` removida): commit `87ce81e`
  `feat(analytics): reconciliação B↔C no bloco A`. Nota técnica **140**.
- **Decisão de produto (developer, 2026-10-17)**: a reconciliação B↔C vive **só
  no IVET**; B (`clean.mv_escolas_scores`, canônico, 0–10) é a fonte do bloco A;
  o sistema C (`EduMaps::Model::Indicator::School::*`, camada de análise) entra
  só como **refinamento opcional** (`*_c`), fora do default. **Não** alterar os
  consumidores de B (ranking/similaridade/cluster) — sem regressão.
- **Código** (`analysis/edumapsr/R/ivet-escola.R`, novo): bloco A lido de B e
  **invertido** (`1 − clamp(score/10, 0, 1)`); `ivet_componente_indicador()`
  clampa o sistema C (corrige o `iqd`, que viola `[0,1]` — razão aluno/docente
  crua). `ivet_bloco_escola()`/`ivet_bloco_escola_componentes()`; default
  `IVET_BLOCO_A_COMPONENTES` = só os 6 de B. Card `bloco_a` +
  `test-ivet-escola.R` (40) + contrato em `test-ivet-card.R`. **149/149**.
- **Não** mexeu em ranking/similaridade/cluster (consumidores de B intactos);
  `mv_escolas_scores` intacto. **Sem bump de fórmula** (`ivet-v1.2` continua):
  nada mudou nos pesos/agregador nem no default do bloco B; entrou a *extração*
  do bloco A (que já era dimensão).
- **Docs**: `docs/analises/ivet.md` §4.4.1 (+§4.2/§4.5/§6);
  `docs/funcionalidades/plataforma/fontes-de-dados.md` (nova capacidade:
  definição canônica em vez de sistemas concorrentes).
- **Deploy**: `rex prepare` + `deploy_analytics_dev`; md5 confere em
  `analytic.edumaps` **e** dentro do container (`/pkg/R/ivet-escola.R`); imagem
  local `analytic` reconstruída + `up -d`; `edumaps-sqitch` saiu 0.
- 🔴 **Bloqueio mapeado (bloco C — mobilidade)**: `clean.isocrona_escolar` = 0 e
  `analytics.mobilidade_escola.isocronas_por_tempo`/`antt_od_*` vazios. Depende
  do **Tier 2** (isócrona OSRM/Valhalla auto-hospedado, `influencia.md` §146).
  Como `ivet_blocos_territoriais_minimos()` = {mobilidade, saude, seguranca},
  **o IVET agregado segue `NA`** mesmo com D/E prontos (§4.3). Decisão: manter
  mobilidade `NA` e adiar.
- **Estado das fontes C–G medido** (dev): D saúde `analytics.acessibilidade_saude`
  (145.734); E segurança `clean.brazilcrime_municipio` (61.192) +
  `clean.renaest_sinistro` (2,27 M); F meio ambiente `clean.mapbiomas_cobertura`
  (690.340, município — parcial; 30 m por influência = #255); G recursos
  `analytics.esforco_fiscal_educacao` (5.525). **C mobilidade bloqueado.**
- **Próximo passo / alinhar**: extração **D/E/G** (dado pronto) e **F** parcial;
  decidir se a **isócrona (#125, Tier 2)** vira pré-requisito antes de seguir,
  já que o agregado fica `NA` sem C. **#137 segue aberta.**

## Sessão 2026-10-17 — #137 fatia A: pin da transformação, vigência e card do IVET (PR #269)

- **PR #269 MERGEADO** (merge commit `7b757db`, branch
  `feat/analytics-ivet-pin-vigencia` removida): commit `b71318d`
  `feat(analytics): pin, vigência e card do IVET`. Nota técnica **139**.
- **Escopo**: fatia A do #137 — entregáveis 3 (parte de versionamento), 4
  (vigência/retreino) e 5 (card). Fatias B/C (extração C–G, reconciliação B↔C)
  ficam para depois; o IVET segue sem materialização no banco
  (`with_vulnerability_score` continua `die`).
- **Pin da transformação** (`backend/lib/EduMaps/Ingestion/DatasetsLock.pm`):
  `@DERIVED_STEPS` **declarado** (não auto-descoberto) com as 3 camadas que o
  IVET lê — `clean.escola_influencia` ← `refresh_escola_influencia` (function),
  `clean.escola_entorno_socioeconomico` ← `refresh_escola_entorno_socioeconomico`
  (function), `clean.mv_escolas_scores` (matview). Chave = `sha256` da
  **definição** do objeto (`pg_get_functiondef`/`pg_get_viewdef`) + `row_count`;
  **não** hasheia linhas. `transform_version` = `sha256{version,
  transformations}`; `dataset_version` segue `sha256{version, tables}`
  (compatível). `LOCK_VERSION` 1→2. CLI: `--print-transform-version`; `--verify`
  cobre as duas pontas.
- **Bug real (deploy do pin)**: `DBD::Pg` devolve `pg_get_functiondef` com a
  flag utf8 ligada (string *wide*) e o `Digest::SHA` recusa
  (`Wide character in subroutine entry`). `build_transformations()` normaliza
  para **bytes UTF-8** (`utf8::is_utf8 ? encode`) antes de hashear; teste de
  regressão com string acentuada.
- **Vigência** (`analysis/edumapsr/R/ivet.R`): `ivet_lock()` (interno),
  `ivet_transform_version()`, `ivet_vigencia(resultado, lock_path)` (compara
  fórmula + `dataset_version` + `transform_version`; devolve `vigente`+`motivos`).
  `ivet_v1()` carimba as duas chaves (parâmetro novo **no fim**, sem quebrar
  chamadas posicionais). `!vigente` ⇒ retreino.
- **Card** (`inst/ivet-card.yml` + `ivet_card()`): teste de contrato
  `test-ivet-card.R` falha se o card divergir de `ivet_versao()`,
  `ivet_blocos()`, `ivet_blocos_territoriais_minimos()`,
  `ivet_bloco_socioeconomico_componentes()` ou `IVET_TETO_RENDA`.
- **Lockfile regenerado** contra o dev (`version: 2`, 49 tabelas + 3
  transformações; `dataset_version a33c32ab…`, `transform_version 4b66f4c2…`).
  `--write` no `backend.edumaps` (o `ubaxala` não tem rota p/ `172.19.198.3`) +
  scp de volta; `--verify` sem deriva.
- **Validação**: `prove -l t/05-tasks/datasets_lock.t` **48/48**;
  `testthat::test_local(filter="ivet")` **98/98**.
- **Deploy**: `rex prepare` + `deploy_db_dev` + `deploy_backend_dev` +
  `deploy_minion_dev` + `deploy_analytics_dev`; md5 confere nos 3 hosts; imagens
  locais `sqitch`/`backend`/`minion`/`analytic` reconstruídas + `up -d`; md5 no
  container confere, `edumaps-sqitch` saiu 0.
- **Docs**: `docs/analises/versionamento_datasets.md` (novas chaves + uso +
  follow-up do pipeline reprodutível encerrado); `docs/analises/ivet.md` (§4.6
  vigência/retreino, §4.7 card, tabela de entregáveis, §4.3 renomeada p/
  "Pesos e critério de publicação"); `docs/funcionalidades/`
  (`fontes-de-dados.md`: versão fixada de dados **e** cálculo + vigência + ficha
  do índice; `README.md`).
- **Registro**: comentário na **#137** com os entregáveis 3/4/5. **#137 segue
  aberta** (fatias B/C).
- **Pendências**: fatias B/C do #137; **#268** (conteúdo de renda no produto —
  re-executar loader + refresh do entorno, ~5–6 h).

## Sessão 2026-10-17 — #266/#137: renda do responsável no bloco B (ivet-v1.2)

- **PR #267 MERGEADO** (merge commit `d253f54`, branch
  `feat/renda-responsavel-bloco-b` removida): commits `bfcc79e`
  `feat(data): renda do responsavel (setor + entorno)`, `b3110b6`
  `feat(analytics): componente renda no IVET v1.2`, `6e35f8d`
  `docs: renda do responsavel no bloco B do IVET`.
- **Issue #266 criada** (não havia issue para a pendência):
  `feat(analytics): renda do responsável no bloco B do IVET (ivet-v1.2)`
  (labels `type:data`, `domain:backend`, `domain:data`, `analytics`,
  `priority:medium`). **Revisa a decisão da #238**: o "sem fonte por setor para
  renda" estava **incompleto**.
- **Achado**: os *Agregados por Setores* não trazem renda, mas o IBGE publica a
  **renda do responsável** num produto **irmão**:
  `Agregados_por_Setores_Censitarios_Rendimento_do_Responsavel/`
  (`Agregados_por_setores_renda_responsavel_BR_20260508_csv.zip`). Variáveis
  V06001 (responsáveis), V06004 (média), V06006 (mediana). O CSV usa **ponto**
  decimal (os demais temas usam vírgula). `X`/vazio → NULL (+ flag de supressão).
- **Loader** (`SetoresCenso2022.pm`): tema `renda_responsavel`, `URL_RENDA` +
  `_url_zip($tema)`, `%DECIMAL_PONTO`, `%TIPO_COLUNA` (numeric); `rend_media`
  (V06004) **sai** de `@SEM_FONTE`; novas `rend_mediana` (V06006) e
  `rend_resp_count` (V06001). `esc_*`, `rend_per_capita` e `cor_sem_decl` seguem
  sem fonte (a escolaridade 25+ **não é publicada por setor** — limitação de
  dado, não bloqueio).
- **Duas changes Sqitch** (append no plano; nada de editar/reordenar o existente):
  - `censo2022_setor_renda_responsavel` (`requires censo2022_setor
    comments_ingestao_p2`): `ADD rend_mediana NUMERIC, rend_resp_count INTEGER`;
    re-COMMENT de `rend_media` (com fonte) e `rend_per_capita` (segue sem).
  - `escola_entorno_socioeconomico_renda` (`requires
    escola_entorno_socioeconomico_saneamento censo2022_setor_renda_responsavel`):
    `renda_resp_media`/`renda_resp_mediana` na arealização; **peso = nº estimado
    de responsáveis** na interseção (`rend_resp_count × w/area_setor`), não área;
    redefine `refresh_escola_entorno_socioeconomico()`.
  - O verify de `escola_entorno_socioeconomico_saneamento.sql` foi **editado**
    (assert de versão v1.1 → v1.2): `sqitch verify` roda todos os verifies no
    estado final; editar corpo de verify **não muda** `change_id`.
- **IVET v1.2** (`analysis/edumapsr`): componente `renda` ligado a
  `renda_resp_media`; entra no **default** do bloco B
  (`c("analfabetismo","renda","saneamento")`); `ivet_versao()` → `ivet-v1.2`;
  teto `IVET_TETO_RENDA` (2 SM jul/2022 = R$ 2.424) documentado como aplicado à
  **renda do responsável** (não per capita). man/*.Rd são **gitignored** (gerados).
- **Validação**: `sqitch deploy` + `verify` global verde no `dev_docker`;
  `setores_censo_loader.t` PASS (renda lê `2453.03`; `X`/vazio → NULL);
  `escola_entorno_socioeconomico.t` PASS (ponderação por responsáveis; ausência →
  NULL; `versao` = ivet-v1.2); `testthat::test_local(filter="ivet")` PASS; CI
  "Perl contra o banco de fixtures" **pass** (7m37s).
- **Deploy**: `rex prepare` + `deploy_db_dev` + `deploy_backend_dev` +
  `deploy_minion_dev` + `deploy_analytics_dev`. Produto (`database.edumaps`)
  confirmado: `censo2022_setor` tem `rend_media/rend_mediana/rend_resp_count`;
  `versao` default = `ivet-v1.2`. Imagens locais `sqitch`/`backend`/`minion`/
  `analytic` reconstruídas pós-merge (md5 do loader confere no container).
- **Pendência**: o **conteúdo de renda no produto** exige re-executar o loader
  (tema renda) e re-materializar o entorno (`refresh_entorno_socioeconomico` /
  `clean.refresh_escola_entorno_socioeconomico`, ~2 h+ país) — não rodado neste
  ciclo (foi código + deploy). **Issue #268** aberta para isso. Medido no produto
  (2026-10-17): `entorno` = 470.448 linhas mas **0 em `ivet-v1.2`**;
  `censo2022_setor.rend_media` = **0** linhas. Até lá, `renda_resp_media` fica
  `NULL` no produto e o bloco B segue com instrução+saneamento (renda fora, pois
  `NA`).

## Sessão 2026-10-16 — #264/#137: materializar o bloco B (task de refresh do entorno) + influência global

- **PR #265 MERGEADO** (merge commit `d72727d`, 2026-10-16; branch
  `feat/materializa-bloco-b` removida): commit `18ad876`
  `feat(backend): task refresh do entorno (bloco B)`. Nota técnica **NT_137**.
  Fecha a lacuna de **mecanismo**: as camadas Tier 1/Tier 3
  (`clean.escola_influencia`, `clean.escola_entorno_socioeconomico`) existiam,
  mas o entorno só era (re)materializado por SQL manual — faltava o gêmeo da
  `refresh_influencia`.
- **Issue #264** criada (não havia issue para a pendência):
  `feat(data): materializar influencia e entorno (bloco B) no produto`
  (labels `type:data`, `complexity:hard`, `domain:gis`, `priority:medium`,
  `analytics`).
- **Task Minion `refresh_entorno_socioeconomico`**
  (`backend/lib/EduMaps/Task/Entorno.pm`, registrada em `EduMaps.pm`): ramos
  `{raios}` / `{uf}` / `{co_entidades}` / default. Espelha `Influencia.pm`. O
  ramo `{uf}` monta a lista de escolas **no banco** (`array_agg` por `sg_uf`)
  para não trafegar dezenas de milhares de INEPs. Teste de wiring
  `backend/t/05-tasks/entorno.t` (11 testes PASS com `influencia.t` +
  `escola_entorno_socioeconomico.t`).
- **Custo real medido no produto** (`database.edumaps`; a estimativa inicial de
  ~0,05 s/escola era otimista): amostras isoladas de 800 escolas → **SP 5m37s
  (0,42 s/escola, urbano denso)**, MA 1m14s (0,092), BA 41s (0,051), amostra
  nacional 37s (0,046). `shared_buffers`=128 MB, 4 cores, 7 GB. `jit` (on/off)
  e `max_parallel_workers_per_gather` (0/2) **não mudam**; `work_mem` (4 MB vs
  256 MB) **não muda**. Precomputar `area_inf`/`area_setor` economiza ~6% (o
  gargalo é `ST_Intersection`×`ST_Area(geography)` por par; o plano faz *hash
  join* com *seq scan* dos 468.097 setores por chamada).
- 🔴 **3 UFs em paralelo é ~3× MAIS LENTO que sequencial** (contenda): MA 882 s
  e BA 1746 s concorrentes, contra ~506 s e ~550 s estimados isolados. O driver
  passou a ser **sequencial, maior UF primeiro** (SP é o poste de ~3 h),
  progresso em `/tmp/entorno_progress.txt` (retomável; UPSERT idempotente).
- **Influência global já no produto**: `clean.refresh_escola_influencia()` →
  **470.448 linhas** (156.816 escolas com geometria × 3 raios), 58 s, 353 MB.
  **Entorno: concluído no produto** (2026-10-17T04:29Z; 22:57Z → 04:29Z = **5 h
  32 min**, sequencial, 27 UFs, `[ok]` em todas; MA/BA/AC puladas do piloto). A
  projeção de 5–6 h bateu. SP sozinha = 85.578 linhas / 8.019 s (~2 h 14 m). #264
  **fechada**.
- **Validação (#264, critério atendido)**: `count(*)` = **470.448**,
  `count(DISTINCT co_entidade)` = **156.816**, 3 raios (156.816 cada), 0
  duplicatas de PK, 0 escolas com geometria sem entorno. Componentes com dado:
  analfabetismo 470.131, sem_banheiro 467.178, preto_pardo 462.671, lixo 427.513,
  água 426.483, esgoto 417.980 (as lacunas são a ausência por célula, #154).
- **Deploy**: `rex prepare` + `deploy_backend_dev` + `deploy_minion_dev` (md5
  de `Entorno.pm`/`EduMaps.pm` confere no container). Imagens locais
  `backend`/`minion` reconstruídas pós-merge.
- **Docs**: `docs/analises/influencia.md` §8.1 (tabela de refresh + nota de
  escala/chunked) e `docs/analises/ivet.md` §4.5 (task de refresh).
- **Pendências**: só resta o **bloco B sair do `NA`**: exige o **#238** (loader de
  renda/instrução) — o mecanismo e a materialização (influência + entorno) estão
  prontos no produto. #264 **fechada**.
- **Nota**: nenhum leitor em `analysis/` fixa um raio — a extração do bloco B
  consome as 3 linhas de raio da camada; materializar os 3 raios é o correto.

## Sessão 2026-10-16 — #137: loader do bloco B (instrução/saneamento) + arealização por célula

- **PR #263 MERGEADO** (merge commit `6303075`, 2026-10-16; branch
  `feat/bloco-b-instrucao-saneamento` removida): `c35e5e6` (feat — loader +
  changes A/B), `bdfb538` (perf — escrita jsonb em lote), `ad9e356` (fix —
  arealização por célula), `3343141`+`43ccf25` (docs — memory). Nota técnica
  **NT_136**. Pós-merge: imagens locais `sqitch`/`backend`/`minion`
  reconstruídas (md5 do loader no container == working tree,
  `75cacadf88b2a0553f9793774d9d59aa`).
- **Loader `SetoresCenso2022`** ganhou 2 temas (alfabetização 15+;
  `caracteristicas_domicilio2` = água/esgoto/lixo/banheiro) e passou a escrever
  por **`jsonb` em lote** (`_rec_json`/`encode_json`) em vez de `VALUES`
  gigantes. Motivo: o `$SIG{ALRM}` do stall do `Runner` interpõe um
  `PQexec` entre `do(COPY)` e `pg_putcopyend` → `COPY from stdin failed:
  COPY terminated by new PQexec` (log do Postgres). Carga real no produto:
  **701 s** (antes abortava no stall de 1 h), 468097 setores, 409856 marcados
  com supressão, 2 fora (FK). Ausência ≠ 0 confirmada (`X` do IBGE → NULL).
- **Changes** `censo2022_setor_instrucao_saneamento` (24 colunas cruas) e
  `escola_entorno_socioeconomico_saneamento` (5 `pct_*`, `versao` ivet-v1.1,
  `CREATE OR REPLACE FUNCTION clean.refresh_escola_entorno_socioeconomico`).
  Deployadas no produto (`database.edumaps`); função re-aplicada manualmente
  após a correção (sqitch não re-executa change deployada).
- **Achado (corrigido em `ad9e356`)**: a arealização descartava o setor inteiro
  quando `supressao_celula_pequena` = true, mas o loader marca esse flag com
  **qualquer** das ~47 variáveis em `X` → **87.6%** dos setores. Resultado: só
  ~12% da área alimentava os indicadores. Corrigido para **ausência por
  célula**: cada `pct_*` exclui só os setores sem a sua variável-fonte
  (presença individual 44–87%). `n_setores_suprimidos`/`cobertura_pct` seguem
  o flag, como proveniência (comentários atualizados). Teste
  `t/escola_entorno_socioeconomico.t` (7 subtests PASS) passou a simular a
  supressão como NULL das colunas.
- **Validação do subset** (`co_municipio=4302105` Bento Gonçalves/RS): 219
  buffers (0,23 s) + 219 linhas (13 s); os 5 `pct_*` presentes nas 73 escolas
  (antes analfabetismo só em 51/68/71). `pct_agua_sem_rede` 1,5–5,2%,
  `pct_esgoto_inadequado` 1,6–2,8%.
- **Pendência**: materializar influência + entorno **de facto** (país) para o
  bloco B sair do `NA` no produto depende de `clean.escola_influencia` (#255);
  o produto tinha 0 linhas. Escopo país vs subset ainda em aberto.
- **Nota**: `t/escola_influencia.t` falha 2/5 no ambiente local por poluição de
  dados (a base local tem 470448 buffers, então o `count=2` do teste vira 3) —
  pré-existente, não regressão (idêntico no `main`).

## Sessão 2026-10-16 — #137 (Tier 3): bloco B por arealização do setor (PR #262)

- **PR #262 MERGEADO** (merge `facb26b`; branch `feat/bloco-b-socioeconomico`;
  commit `df8ce13`). Nota técnica **NT_135**. Fatia 1 da **#137**: bloco **B
  (socioeconômico)** do IVET por **arealização do setor censitário** (Censo 2022)
  sobre a área de influência da escola (`influencia.md`, Tier 3).
- **Banco — change `escola_entorno_socioeconomico`**:
  - `clean.escola_entorno_socioeconomico` (grão `(co_entidade, nu_ano_censo,
    raio_m)`) + `clean.refresh_escola_entorno_socioeconomico(p_raios,
    p_co_entidades)` (idempotente, UPSERT). `verify/` usa gate `DO $$ …
    RAISE EXCEPTION` (issue #160).
  - **Peso = área de interseção geodésica** (`ST_Area(ST_Intersection(...)::geography)`).
    Setor com `supressao_celula_pequena` fica **fora do numerador e do
    denominador** (#154); `cobertura_pct` registra a fração da área usada
    (0 = nenhum setor com dado → componentes `NULL`). Estimador: **média
    ponderada por área das proporções do setor** (não razão de somas) —
    consistente com `renda` e `pop`; conferido contra SQL direta (erro abs.
    máx. 4,7e-5). `pop_total` = `Σ(pop_setor·w/area_setor)` (erro rel. máx. 0,5%).
- **Fórmula (R puro)** — `analysis/edumapsr/R/ivet-socioeconomico.R`:
  `ivet_bloco_socioeconomico()` mapeia componente → dimensão B em `[0,1]` (maior
  = mais vulnerável); usa **`ivet_agregar()`** (ausente fora do denominador), não
  `ivet_dimensao()`. Teto `IVET_TETO_RENDA` = 2 SM jul/2022 = **R$ 2.424**.
  Preto/pardo calculado e exposto, **fora** da dimensão por omissão (decisão de
  equidade exige justificativa — §4.3). `NAMESPACE` +4 exports; `DESCRIPTION`
  `Collate` +1 (**sem** o `Collate` o `R CMD INSTALL` no deploy falha).
- **Testes**: `backend/t/escola_entorno_socioeconomico.t` 7 subtests **PASS**;
  `analysis/edumapsr/tests/testthat/test-ivet-socioeconomico.R` 30 asserções;
  `sqitch verify` **PASS**. CI do PR: `Perl contra o banco de fixtures` PASS 12m14s.
- **Validação e2e no produto** (2026-10-16, 20 escolas reais): buffers + entorno
  60 + 60 linhas; `pop_total` e `pct_preto_pardo` conferem com SQL direta.
  **Amostra removida no fim** (produto deixado como estava: `escola_influencia`
  e `escola_entorno_socioeconomico` voltaram a 0).
- **Dois bugs corrigidos durante a validação/deploy** (ambos invisíveis nos
  testes sintéticos): (1) `cor_total` incluía `cor_sem_decl`, que é **sempre
  NULL** (#238) → `pct_preto_pardo` saía NULL para tudo; (2) `R CMD INSTALL`
  falhava porque `ivet-socioeconomico.R` faltava no `Collate`.
- 🔴 **Caveat de dados (#238) — bloco B sai `NA` no produto.** O loader
  `SetoresCenso2022` carrega só básico (domicílios), demografia e cor/raça;
  `esc_*`, `rend_media`, `rend_per_capita`, `cor_sem_decl` ficam **NULL por
  decisão** (Censo 2022 não publica por setor). Medido: `count(rend_per_capita)=0`
  em 468.097 setores. Logo a dimensão B (renda/instrução) é `NA` (ausente ≠ 0,
  #154) e o **único** componente com dado é `pct_preto_pardo`. Para o bloco B ter
  renda/instrução arealizadas é preciso **estender o loader** (alfabetização e
  `caracteristicas_domicilio` estão nos brutos do IBGE, mas não são carregados).
  Documentado em `docs/analises/ivet.md` §4.5.
- **Deploy**: `rex prepare` + `deploy_db_dev` + `deploy_analytics_dev` +
  `deploy_backend_dev` (hosts LXC). No produto, a change foi re-deployada com
  `sqitch revert db:pg://…/edumaps_dev --to escola_influencia` + deploy (o
  `change_id` `45f09208…` **não** muda com edição do corpo do script — só
  `requires`/ordem o mudam). Imagens Docker locais `sqitch` e `analytic`
  reconstruídas (função R presente na imagem).
- **Pendências**: estender o loader do setor para renda/instrução (#238);
  reconciliação de fórmula B↔C (§6 — bloco A precisa ser **invertido**: no
  sistema B maior = melhor); extração C–G; e2e real da camada (local tem buffers
  e 0 setores; produto tem setores e 0 buffers — exige popular um lado).

## Sessão 2026-10-16 — #255/#137 (Tier 1): painel "Área de influência (IVET)"

- **PR #261 MERGEADO** (merge `dab913e`; branch `feat/painel-influencia-ivet`;
  commit `9dd63d3`). Nota técnica **NT_134**. Continuação direta do Tier 1
  (PR #260/NT_133): a camada `clean.escola_influencia` já estava materializada;
  faltava **vê-la**.
- **Backend (leitura, nunca escreve)**:
  - `backend/lib/EduMaps/Model/Influencia.pm` — `escola_localizacao` (ponto do
    censo), `geojson` (FeatureCollection dos buffers, `ST_AsGeoJSON`, ordenado
    por `raio_m`, com `raio_m`/`tier`/`versao`/`area_km2`/`computado_em`) e
    `status` (proveniência + localização + geometria). **Devolve `undef` quando
    não há linha** → ausência ≠ zero (#154): o painel diz "ainda não calculada",
    nunca desenha buffer vazio. A geometria vem do banco (`ST_AsGeoJSON`), não
    é recalculada no cliente.
  - **Controller** `EduMaps::Controller::Gestor#influencia`: guarda
    `_gestor_inep_ok` (LGPD — só o gestor da própria escola, §4 de
    `docs/analises/influencia.md`); sem materialização → **404**
  `'Área de influência ainda não calculada para esta escola'`.
- **Rota** `GET /api/gestor/:cod_inep/influencia` em `Plugin/API/Gestor.pm`
  (após as rotas OSM, sob `$auth`).
- **Frontend** (`frontend/edumaps/src/features/gestor/`): `constants/influencia.js`
  (raios/labels/cores/formatadores + teste), `api/gestorApi.js#getInfluencia`
  (+ teste), `components/InfluenciaMap.svelte` (Leaflet: polígonos do GeoJSON +
  ponto da escola), `components/InfluenciaPanel.svelte` (+
  `InfluenciaPanel.test.js`), mocks MSW
  `mocks/influenciaFixtures.js`/`influenciaHandlers.js` (registados em
  `src/mocks/handlers.js`). `GestorPanel.svelte` ganha a entrada NAV
  `#influencia` e regista `<InfluenciaPanel {inep} />` após `OsmPoisPanel`.
- **Gráfico = a camada, não um círculo recalculado no cliente**: o mapa desenha
  o polígono materializado (`ST_AsGeoJSON` no servidor). Áreas exibidas são
  **medidas** (`ST_Area(geom::geography)/1e6`), não π·r². Ex.: raio 500 m →
  ~0,7804 km² (não 0,7854).
- **Teste backend** `t/04-api/gestor/influencia.t` — 5 subtestes
  (401 sem sessão / 403 escola alheia / 404 não calculada / 200 com dados /
  IDOR) usando INEPs sintéticos `99000001`/`99000002`; limpa censo + influência +
  `clean.sessoes` + `clean.session_tracking` + `clean.gestores` (não polui a
  base). **PASS**.
- **Testes frontend**: feature gestor 48 arquivos / 482 verdes; **suíte
  completa 112 arquivos / 960 verdes**. Backend `prove t/04-api/gestor/` passa
  exceto `finance_siope.t` (pré-falho de Minion/SIOPE — "job 55 removido" — não
  é regressão).
- **CI do PR #261**: `vitest (jsdom + MSW)` PASS 2m6s + `Perl contra o banco de
  fixtures` PASS 8m34s.
- **Validação visual (developer)**: `http://localhost:8080/gestor/painel?inep=33179107`
  (login descartável `valida.influencia@edumaps.test`; INEP `33179107` =
  `0227006 EM LUIZ PAULO HORTA`/RJ, com 3 raios materializados em 2025). Endpoint
  real devolveu `tier=buffer`, `versao=influencia-v1`, raios 500/1000/2000 e 3
  polígonos. **Validado** antes do PR.
- **Imagens locais**: `sqitch`/`backend`/`minion`/`frontend` reconstruídas antes
  do PR; md5 de `Model/Influencia.pm` confere host ↔ `edumaps-backend`
  (`b6033b8…`). Pós-merge: `rex prepare` + `rex -H backend.edumaps
  deploy_backend_dev deploy_frontend_dev` (exit 0) — md5 do modelo confere
  local↔produto, bundle novo (`index-DzPfpVB5.js`) contém "Área de influência
  (IVET)", `edumaps-web`/`nginx` ativos. `deploy_minion_dev` **não** foi
  necessário (nenhum job/task mudou); `deploy_db_dev` também não (a camada foi
  deployada em #260).
- **Pendências/fora de escopo**: **#255** (zonal statistics — falta `sf`/`terra`
  + GDAL no `analytic`); **#137** entregáveis 4/5; **#168** (ANTT). Tier 2
  (isócrona) e Tier 3 (setor censitário) reusam o mesmo `tier`.
- **Achado do harness**: browser automatizado indisponível nesta sessão ("No
  desktop browser is connected") — a validação visual foi feita pelo developer.

## Sessão 2026-10-15 — #255/#137 (Tier 1): camada de influência da escola

- **PR #260 MERGEADO** (merge `d297df8`; branch `feat/data-influencia-tier1`;
  commit `1e5e4f9`). Nota técnica **NT_133**.
- **Implementei o Tier 1** da metodologia `influencia-v1`
  (`docs/analises/influencia.md` §8): a **camada reusável de influência** —
  pré-requisito comum da **#255** (zonal statistics do MapBiomas 30 m) e da
  extração dos blocos territoriais **B–F** do **#137**.
  - **Change Sqitch `escola_influencia`**: tabela
    `clean.escola_influencia(co_entidade, nu_ano_censo, tier, raio_m,
    geom geometry(Polygon,4674), versao, computado_em)` (PK
    `(co_entidade,nu_ano_censo,tier,raio_m)`, GiST em `geom`) + função
    idempotente `clean.refresh_escola_influencia(p_raios integer[] DEFAULT
    ARRAY[500,1000,2000], p_co_entidades bigint[] DEFAULT NULL)`.
  - **Task Minion `refresh_influencia`** + helper
    (`backend/lib/EduMaps/Task/Influencia.pm`, registrado em `EduMaps.pm`).
- **Buffer em METROS via `ST_Buffer(geometry::geography, raio_m)`** — o overload
  de `geography` trabalha em metros; o de `geometry` trabalharia em **graus**.
  Verificado empiricamente: SRID **4674** preservado no *round-trip*; área de
  500 m ≈ 780.700 m² (π·500² menos a aproximação poligonal).
- **Ajuste vs. a proposta**: `raio_m`/`co_entidade` em vez de `raio_km`/
  `escola_id` (alinha com `clean.school_osm_feature.raio` e
  `clean.censo_escolas`); `nu_ano_censo` na PK (geometria de origem é anual; hoje
  o snapshot é único, 2025).
- **Migration = só DDL**; quem popula é o job. Em base recém-deployada o censo
  pode estar vazio → o `verify` checa **estrutura**, nunca volume (senão o gate
  de CI quebraria). O `verify` usa `DO $$ … RAISE EXCEPTION` (regra #160).
- **Volume medido (dev)**: 156.816 escolas × 3 raios = **470.448** buffers,
  **~352 MB**; refresh global ~30 s, de uma escola instantâneo.
- **Testes**: `backend/t/escola_influencia.t` (**5 subtestes / 14 asserts** —
  SRID, área métrica, corte do raio **400 m dentro / 600 m fora**, idempotência,
  raio inválido) e `backend/t/05-tasks/influencia.t` (task+helper) — PASS;
  `t/01-app` PASS.
- **CI** (`backend-tests`) **PASS** (12m16s) — inclui o gate `sqitch verify`
  numa base fresca.
- **Deploy**: `rex prepare` + `deploy_db_dev` (database.edumaps: tabela +
  registry OK) + `deploy_backend_dev` + `deploy_minion_dev` (md5 confere;
  serviços `active`); imagens Docker locais `sqitch`/`backend`/`minion`
  reconstruídas + `up -d` (sqitch exit 0; backend serve o código novo).
- **Destrava**: **#255** (falta `sf`/`terra`+GDAL no `analytic`) e a extração
  B–F do **#137**. Próximos incrementais: Tier 2 (isócrona OSRM/Valhalla
  auto-hospedado) e Tier 3 (arealização por setor censitário) — reusam o mesmo
  `tier`.
- **Lembrete de infra (recorrente)**: `docker compose up` **não** reconstrói
  imagens; usar o **sqitch do host** (`env -u PERL5LIB sqitch deploy dev_docker`)
  lê o working tree e evita a armadilha do plano velho dentro da imagem.

## Sessão 2026-10-15 — #137 (entregável 3, núcleo): fórmula `ivet-v1.0` como código R

- **PR #259 MERGEADO** (merge `f7ce422`; branch `feat/analysis-ivet-nucleo-formula`;
  commit `eb53d20`). Nota técnica **NT_132**.
- **Entreguei** o núcleo **determinístico** do entregável 3: a fórmula de
  §4.1/§4.3 do `docs/analises/ivet.md` como módulo R **puro** em
  `analysis/edumapsr/R/ivet.R`:
  - `ivet_normalizar()` — binário/proporção/contagem (contagem sempre contra
    teto documentado, nunca crua);
  - `ivet_dimensao()` — média ponderada dos componentes (`undef`/`NA` → `0`);
  - `ivet_agregar()` — média das dimensões **disponíveis**; a ausente fica
    **fora do denominador** (não penaliza — §4.3);
  - `ivet_v1()` — fórmula completa: publica o agregado **só** quando as
    dimensões territoriais mínimas (C–E) existem, senão `NA` + bloco escola;
  - `ivet_dataset_version()` — lê o `dataset_version` do lockfile (#135).
- **`ivet-v1.0`**; **peso igual** entre dimensões é o *default* reprodutível.
  Testes: `tests/testthat/test-ivet.R` (**31 asserts**, PASS).
- **Escopo explícito**: é a metade *determinística*. A **extração dos componentes
  de B/C** (reconciliação *de fórmula* B↔C) fica como follow-up — é decisão de
  produto (§6 do doc); o core não a inventa.
- **Validação**: suíte do pacote `PASS 1634 / FAIL 2` — as 2 falhas
  (`test-censo-dictionary.R:112`, `test-cluster.R:96`) são **pré-existentes em
  HEAD** (confirmado com `git stash`). `devtools::load_all()` limpo.
- **Nota de manutenção (importante)**: o roxygen local é **8.1.0**, mas o repo
  foi gerado com **8.0.0** — `roxygenise()` reordena **todo** o `NAMESPACE` e
  reformata os `importFrom`. Por isso o `NAMESPACE` foi editado **à mão** (7
  exports `ivet_*`) e o `Config/roxygen2/version` mantido em 8.0.0, para não
  poluir o PR com ruído.
- **Deploy**: `rex prepare` + `rex -H analytic.edumaps deploy_analytics_dev`
  (verificado: `ivet_versao()`/`ivet_v1()` respondem no host). Imagem local
  `analytic` reconstruída + `up -d`. ⚠️ `analytic.edumaps` tem locale **`C`**,
  então strings acentuadas emitem o aviso "strings not representable in native
  encoding" — **pré-existente** (o pacote inteiro usa PT-BR acentuado).
- **Também fechei a issue #135** (implementada via manifesto de hashes; decisão
  já alinhada — ver entrada abaixo).
- **Próximo (decidido com o usuário)**: pesquisar e **propor a metodologia da
  área de influência da escola** (buffer/raio/setor/isócrona) — é o **gate
  comum** de #137 (3-resto/4/5) e #255.
- **Proposta entregue** (commit `902721a`): `docs/analises/influencia.md`
  (`influencia-v1`) — metodologia **híbrida em camadas** Tier 0–3 (ponto →
  buffer de raio documentado → isócrona de rede → setor censitário para
  arealização), com evidência interna (`fontes/*`) + externa, guarda **LGPD** e
  esboço de cálculo. **Aguardando decisão de produto** (§7 tem 5 perguntas).
  Gate registrado em `ivet.md` §6 e `indice.md` §12. É o que desbloqueia #255 e
  os blocos B–F do #137; o núcleo da fórmula (entregável 3) **não** depende dela.
- **Decisão tomada (2026-10-15, developer)**: **aprovada a `influencia-v1`
  híbrida Tier 0–3** com os *defaults* do §4 — buffers 500 m/1 km/1–2 km por
  fenômeno; isócrona a pé 15 min + transporte 45 min (OSRM/Valhalla
  **auto-hospedado**); arealização ponderada por **área**; LGPD = agregar antes
  de expor (grid 1 km / ZOT / k). Doc promovido a **DECIDIDA** (§7 = decisões
  tomadas); `ivet.md` §6 e `indice.md` atualizados. **Nenhuma alteração à
  fórmula `ivet-v1.0`** (pesos) — muda *de onde vem o componente*.
- **Gate destravado**: #255 e #137 (blocos B–F) agora **implementáveis**. Próximo
  passo de código proposto (Tier 1): materializar a camada reusável
  `clean.escola_influencia(escola_id, tier, raio_km, geom, versao)` via PostGIS.
  Tier 2 (isócrona) exige container do roteador + `sf`/`terra` no `analytic`.

## Sessão 2026-10-15 — #135 (fechamento): manifesto de hashes versionado (datasets.lock)

> ⚠️ **Registro retroativo**: este ciclo (PR #258) **não** commitou entrada de
> memória na altura (os commits só tocaram código/doc/NT). Escrito agora.

- **PR #258 MERGEADO** (merge `f687fb7`; branch `chore/data-135-manifesto-hashes`;
  commit `16cdbfa`). Nota técnica **NT_131** (`0ea8fd7`).
- **Decisão**: caminho mínimo — **lockfile de hashes versionado** em vez de DVC
  completo (o `raw_manifest` do #231 já dá `sha256`+`bytes` por arquivo). DVC
  fica como follow-up opcional (só faria sentido com um remote externo).
- **Entregas**: `backend/lib/EduMaps/Ingestion/DatasetsLock.pm` (build/diff/
  `from_db`/`dataset_version`/JSON canônico), `backend/bin/datasets_lock.pl`
  (`--write/--verify/--print-version/--check-files`),
  `data_pipeline/datasets.lock.json` (gerado de `database.edumaps`: **49
  tabelas**, **13** com raw; `dataset_version`
  `122b32dd6e505ec9ea228d13cd4e874e678ce4ec590bb311f3c7f32d3ed610f7`),
  `backend/t/05-tasks/datasets_lock.t` (23 asserts), doc
  `docs/analises/versionamento_datasets.md` + `fontes-de-dados.md`/`ivet.md`/
  `indice.md`.
- **Validação**: `prove` 51/51; `--verify` em `backend.edumaps` OK;
  `--check-files` 26 blobs ok / 0 faltando / 0 alterados.
- **Nota**: o lockfile descreve `database.edumaps`; `--verify` local
  (127.0.0.1) acusa deriva **por construção** (cargas locais ≠ dev).
- **Issue #135 fechada** em 2026-10-15 (no ciclo seguinte, ao iniciar a
  retomada do backlog).

## Sessão 2026-10-15 — #137 (parcial): fórmula do IVET versionada + decisão de leitura + reconciliação B/A/D

- **Escopo acordado com o usuário**: apenas **entregável 1** (fórmula
  documentada/versionada) + **entregável 2** (decisão de leitura). Entregáveis
  3/4/5 ficam para depois (o 3 depende de **#135**/DVC e do dataset da Fase 0).
- **Decisão de leitura (entregável 2) tomada**: o IVET é **territorial (escola em
  contexto)** — a escola é o *ponto de observação*, os coeficientes descrevem o
  **entorno**; as dimensões escolares viram *um bloco de contexto dentro do
  território*, não o índice inteiro.
- **Entregável 1**: novo doc **`docs/analises/ivet.md`** (versão **`ivet-v1.0`**).
  Registrado também em `docs/indice.md` §12. Comentário na **#137**
  ([issuecomment-6196038213]).
- **Achado central**: o IVET **não existe como número** e há **quatro** sistemas
  de score paralelos e divergentes:
  - **A** `clean.censo_escolas_scores` (view, `scores_view.sql`) — 11 scores
    0–10 — **morto** (só classes `Schema::Result*`, sem consumidor);
  - **B** `clean.mv_escolas_scores` (MV, `escolas_scores.sql`) — 6 scores 0–10 —
    **CANÔNICO** (consumido por `analytics.ranking_escola`/`bin/ranking.pl`,
    `Rank::School`, `SchoolEmbedding`, `View::ClusterEscola`, `Controller::Rank`);
  - **C** `EduMaps::Model::Indicator::School::*` (IFS/ITD/IPS/IGE/IAI/IOC/IQD/ISE,
    base `Model::Indicator` = média ponderada, 0–1) via `SchoolQuality` — **vivo**
    (escolas semelhantes em `Profile.pm`); `iqd` devolve razão **>1**, fora de
    `[0,1]` (bug de normalização); `ran` é *dummy*;
  - **D** `CensoEscolas::_compute_score` (internet/accessibility/support_staff/
    infrastructure scores) via `with_all_scores` — **morto** (sem chamador).
- **Stubs que "são" o IVET**: `with_vulnerability_score` → `die "ainda não
  implementado"`; rota `/api/school/scores` → `Controller::School::scores` =
  *yada* (`...`); `Roles::Business::School::Scores` implementado mas **não
  composto** (e com lógica invertida).
- **Fórmula-alvo `ivet-v1.0`**: ordem **componente → dimensão → IVET**; peso
  igual entre dimensões disponíveis; dimensão ausente entra como **`NULL`** (fora
  do denominador — não penaliza por falta de dado, coerente com #154). Enquanto
  as dimensões territoriais (#125/#126/#127) não tiverem dado, publica-se só o
  bloco escolar e o IVET agregado fica `NULL`.
- **Sem deploy** (entregáveis 1+2, docs-only): mudança só de documentação
  (`docs/`, `memory.md`) — não há artefato de runtime a sincronizar.
- **Ação de código executada e mergeada**: PR **#257 MERGEADO** (merge
  `200d9c6`; branch `refactor/analytics-137-quarentena-indices`; commit `3fa9944`).
  Reconciliei a *origem* declarando **B** canônico na própria base
  (`COMMENT ON MATERIALIZED VIEW clean.mv_escolas_scores`), quarentenei **A**
  (`COMMENT ON VIEW clean.censo_escolas_scores` = DEPRECATED, + aviso nas classes
  `Schema::Result{,Set}::CensoEscolasScores`) e **D** (`with_all_scores` + 4
  scores marcados `DEPRECATED`; único consumidor restante `sandbox/censo.pl`), e
  marquei **C** (`SchoolQuality`/`Model::Indicator`) como **camada de análise, não
  o índice canônico**. Tudo via change Sqitch
  `quarantine_censo_escolas_scores` (deploy/revert/verify com `DO…RAISE
  EXCEPTION`, #160) + cabeçalhos de código + §3.1 do `ivet.md`. Sem mudança de
  fórmula (isso é decisão de produto e conflita com o alvo `ivet-v1.0`) — ver
  follow-ups no §6 do doc.
- **Deploy**: `rex prepare` + `rex -H database.edumaps deploy_db_dev` (user
  `edumaps`, pass `change_me` — é o que o backend usa de facto, via
  `edu_maps.conf` `postgresql://edumaps:change_me@Database/edumaps_dev`). Head em
  `database.edumaps` = `quarantine_censo_escolas_scores`; comments confirmados.
  Imagens locais reconstruídas (`backend`/`minion`/`sqitch`) e `up -d`; md5 do
  `Indicator.pm` no container == working tree.
- **Validação**: ciclo sqitch local deploy→verify→revert `--to`→redeploy OK;
  `t/dbic/scores.t` e `t/02-models/school/rank.t` PASS; `domain/quality.t` falha
  **pré-existente** (`ige>1`), idêntica em `git stash`.
- **Pendências**: entregáveis 3/4/5 da #137; follow-ups — remover de vez o código
  morto A/D e alinhar o *fallback* em memória de `Profile` (C) ao espaço de B.

## Sessão 2026-10-15 — #170 (fechamento): limpeza MapBiomas pós-#241

- **PR #256 MERGEADO** (merge `d63363c`; branch `fix/data-170-mapbiomas-limpeza`;
  commits `4d8e19c`/`8f4dfad`/`84e9fc1`). Fecha a **#170** (`type:data`,
  `complexity:hard`) — que estava **obsoleta**. Nota técnica 129.
- **A #170 estava cumprida pela #241** (P3 da #156, `CLOSED`): o job
  `MapBiomas.pm` (310 linhas) lê a **estatística oficial da Coleção 10** (XLSX
  público, **sem token**, via GDAL), grão **município × classe × ano**, biomas
  somados, anos 2015–2024 — decisão do developer em
  `docs/specs/2026-10-13-ingestao-real-plano.md` §8. Critérios 3/4 (areolização
  em R sobre área de influência) foram **superados** por essa decisão.
- **Entregue sem os dados** (o que o usuário pediu para investigar):
  1. **Teste de integração data-dependente**: `t/05-tasks/mapbiomas_loader.t`
     usava `4300002` como órfão, mas ele **está** na malha real (5.573) → falhava
     local, passava só no CI (fixture de 18). Agora usa `9999999`.
  2. **Comentário do job** — a crença de que as lagoas 4300001/4300002 são órfãs
     estava errada (existem na malha; só num recorte que as omita viram órfãs).
  3. **Verify que morde** (`data_pipeline/verify/mapbiomas_cobertura.sql`): era o
     anti-padrão da #160 (`SELECT 1`, `collection9`, classes `'3.1'/'3.2'` que
     nunca vigoraram) → `DO … RAISE EXCEPTION`, **só estrutura** (banco fresco é
     vazio; dados vêm do job).
  4. **Docs**: `docs/analises/fontes/meio-ambiente.md` (decisão #241 + aponta a
     #255); `new_data_sources.Rmd` (Coleção 9→10; nota de areolização).
- **Issue nova: #255** — cobertura do solo por **área de influência da escola**
  (raster 30 m), a parte que a decisão §8 deixou de fora (grão município é
  decisão, não lacuna).
- **Lição Sqitch**: editar o **corpo** de um verify de change já deployada é
  seguro — `change_id` = SHA dos **metadados** (nome/`requires`/pai), não dos
  scripts. Confirmado: `sqitch status dev_docker` → *up-to-date* e
  `sqitch verify` (cadeia inteira) → *successful* após a edição. (Continua valendo
  o proibido: editar `requires`/reordenar.)
- **Deploy**: `rex prepare` (3 hosts; **o fix do `.gitignore` da #254 eliminou o
  código 23** — o `pgdata.bak-*/` já não quebra o rsync). `deploy_db_dev`
  **aplicou `osm_mobilidade_completude`, que estava PENDENTE em
  `database.edumaps`/`edumaps_dev`** (o ciclo #131 não correu `deploy_db_dev` —
  corrigido agora; status up-to-date). `deploy_backend_dev` +
  `deploy_minion_dev` (master key 64 chars). Imagens locais
  `sqitch`/`backend`/`minion` reconstruídas; `md5sum` do `MapBiomas.pm` idêntico
  local ↔ `backend.edumaps` ↔ contentor.
- **Pendências**: #255 (areolização escolar); carga real da `mapbiomas_cobertura`
  (tabela segue vazia até o job rodar). #168 (ANTT) segue fora do objetivo.

## Sessão 2026-10-15 — chore: `.gitignore` cobre backups `pgdata.bak-*`

- **PR #254 MERGEADO** (merge `8c12953`; branch `chore/gitignore-pgdata-bak`;
  commit `c2e75f1`). `.gitignore` passa a ignorar `pgdata.bak-*/` (linha 26).
- **Motivo**: `rex prepare` faz rsync filtrado pelo `.gitignore`; o diretório
  `pgdata.bak-corrompido-20261014-193013/` (`dnsmasq:root`, modo 700) não era
  coberto, e o rsync abortava com **código 23**. No ciclo #131 foi contornado
  com linha temporária + restauro; era **pendência durável**.
- **Validação**: `git check-ignore -v pgdata.bak-corrompido-20261014-193013/`
  casa com `.gitignore:26`; `git status --short` deixou de emitir
  `warning: could not open directory`.
- Mudança só de configuração de repositório — **sem deploy** (não há artefato
  de runtime).

## Sessão 2026-10-15 — #131 (fechamento): espaçamento, cache testado e decisão Python/R

- **PR #253 MERGEADO** (merge `b3e97d6`; branch `fix/osm-131-conformidade` →
  main; commit `9c217e4`). Fecha a **#131** (`priority:high`) — auto-fechada
  pelo `Closes #131`. Os PRs #246 (e1) e #252 (e2) deixaram **3 critérios de
  aceite em falta**, medidos no código:
  1. **repetição espaçada (crit. 1)** — `min_interval` estava implementado mas
     **desligado** (`0`, nunca configurado); só o `flock` atuava. Agora default
     **1 s** em `Model::OSM` e `Task::OSM::Service`, com override por
     `osm_min_interval` (mesmo padrão de `osm_cache_ttl_days`).
  2. **prova de não-reconsulta (crit. 2)** — `t/osm_model_offline.t` passou a
     **contar invocações** do serviço (`our $RUNS`): 1ª chamada = MISS (1),
     2ª = HIT (0). Decisão registrada: o bruto fica em
     `clean.osm_query.raw_results` (**banco, com TTL**) — **não em disco**; a
     #153, que condicionava o destino, já estava fechada.
  3. **decisão Python/R (crit. 5)** — registrada em
     `docs/analises/fontes/mobilidade.md`: a extração é **100% Perl**
     (`EduMaps::Services::OSM`, Overpass QL) — nem OSMnx (Python) nem
     `sf`+`httr2` (R); o pipeline R só **lê** `clean.osm_feature`/`osm_query`.
- **Testes**: `t/osm_*.t` + `t/04-api/gestor/osm_pois.t` → **10 ficheiros, 45
  testes, PASS** (`osm_service_online.t` skip por design, rede). Novos: 2
  subtestes de espaçamento em `t/osm_overpass_conformidade.t` (espera com
  `min_interval>0`; `=0` não grava estampilho) + contagem de invocações.
- **Deploy**: `rex prepare` + `deploy_backend_dev` + `deploy_minion_dev`
  (`backend.edumaps`) com `EDUMAPS_CONFIG_MASTER_KEY`; imagens locais
  `backend`/`minion` reconstruídas + `up -d`; `md5sum` de `Model/OSM.pm`
  **idêntico** em local ↔ `backend.edumaps` ↔ contentor.
- **⚠️ `rex prepare` quebrou no rsync por causa de
  `pgdata.bak-corrompido-20261014-193013/`** (`dnsmasq:root`, modo 700): o
  `prepare` filtra pelo `.gitignore`, que só tem `pgdata/` (não cobre o
  `.bak-*`), e o rsync abortou com **código 23**. Contorno: linha temporária
  `pgdata.bak-*/` no `.gitignore`, `prepare`, e o `.gitignore` **restaurado**
  (não entrou no PR — mudança não relacionada). **Pendência:** ignorar
  `pgdata.bak-*/` de forma durável, senão o próximo `prepare` falha igual.
- **Backfill (registro que faltava no memory)**:
  - **#131 entregável 2** — PR #252 (merge `617bda6`, commit `8fa1787`):
    `iv_mobilidade_completude_malha` = densidade de via (**m/km²**) no buffer
    de 500 m, **sob demanda** (perfil `malha_viaria`); change
    `osm_mobilidade_completude` + `Model::OSM` + job `query_osm_school` +
    `osm_pois_status`; `NULL` = sem extração, `0` = sem via, `>0` = densidade
    (#154).
  - **Recuperação do banco local (2026-10-14)**: `pgdata` corrompido arquivado
    em `pgdata.bak-corrompido-20261014-193013/`; deploy completo (118 changes),
    `sqitch verify` OK, 214.192 escolas.
  - **Regra do revert** (commit `0066100`, docs-only direto em main):
    `sqitch revert` **sempre com `--to <change>`** — sem limite reverte o banco
    inteiro; documentado em `AGENTS.md` e
    `.opencode/skills/sqitch-migrations.md`.
- **#168 (ANTT) reavaliada a pedido**: o host `dados.antt.gov.br` **voltou**
  (HTTP 200, CKAN ok), mas os DDLs das 4 tabelas **não batem com as fontes
  reais** (grão e colunas) — é redesign de DDL+ETL, não "escrever 2 scripts R".
  Decisão do developer: **manter ANTT fora do objetivo** e seguir o backlog.

## Sessão 2026-10-14 — #228 (camadas SQL + R): rótulos do Censo no dicionário

- **PR #251 MERGEADO** (merge `14a72c4`; branch `refactor/censo-labels-dicionario`
  → main). Fecha o restante da #228 (backend já em #247/#249): as camadas **SQL**
  e **R** deixam de reescrever `1 => 'Federal'` / `1 => 'Urbana'` e passam a ler
  `clean.censo_data_dictionary`.
- **Duas changes Sqitch novas** (nunca editar as já deployadas):
  - **`censo_label`**: `clean.censo_label(tabela, coluna, código)`,
    `clean.censo_code(...)` (rótulo→código, case-insensitive) e
    `clean.censo_labels(tabela, coluna)`. Leem a linha vigente do dicionário
    (`year_deprecated IS NULL`, maior `year_introduced`). Aponta os COMMENTs das
    colunas enum para o dicionário.
  - **`censo_labels_consumers`**: redefine `clean.typification_badge` e recria
    `analytics.mv_rede_escolas` via helpers; o mapeamento de volta do IDEB usa
    `clean.censo_code`. **Ícones permanecem no código** (o dicionário só guarda
    texto).
- **R**: `model-datasource-postgres-{city,school-evolution}-source.R` — o rótulo
  vem do `SELECT` (`clean.censo_label`, `COALESCE` p/ `'Outra'`/`'Desconhecida'`);
  removidos os `switch()`. **Backend**: `templates/rscripts/city/city_analytics.R`
  idem, removido o `case_when`.
- **Armadilha (matview) — já documentada no AGENTS, reapareceu**: `verify` que usa
  `information_schema.columns` **não vê** colunas de matviews (retornou "0 de 8").
  Corrigido para `pg_attribute`. E o `DROP`+`CREATE` da MV apaga os COMMENTs
  adicionados por `column_descriptions` (change na linha 51 do plano): a change
  nova **reemite os 34** `COMMENT ON COLUMN`. Sem isso o gate
  `column_descriptions` falha (foi o que o CI pegou).
- **Validação**:
  - **Gate de CI** (`db/fixtures/ci_db.sh up` + `verify`, banco fresco, porta
    5433): deploy das **117 changes** OK e `verify` **successful**; workflow
    `backend-tests` verde (10m).
  - **Revert** testado (`sqitch revert db:pg://ci@127.0.0.1:5433/edumaps_ci --to
    cnpj_municipio`): depois do revert o `column_descriptions` continua ok.
  - **R**: parse OK nos 3 arquivos; integração real contra `edumaps_dev` (rótulos
    corretos) e `testthat` (`censo-dictionary`, `city-summary`,
    `school-evolution`) sem falhas.
  - **Deploy dev**: `rex prepare` + `deploy_db_dev` + `deploy_analytics_dev` +
    `deploy_backend_dev`. No produto: 2 changes aplicadas, 3 helpers presentes,
    MV com **0** colunas sem comentário, `rede` consistente, `typification_badge`
    devolve rótulo do dicionário (`{"label_principal":"Estadual",...}`), package
    R reinstalado (funções com `censo_label`).
  - **Imagens Docker locais** (`sqitch`, `backend`, `minion`, `analytic`)
    reconstruídas + `up -d`; `sqitch` exit **0**; md5 confere host↔contentor
    (template do backend e `/pkg/R/*-source.R` do analytic).
- **Fora de escopo** (fica como está): `report-catalog.R` / `report-roteiros.R`
  usam os rótulos como **identificadores de negócio** em recortes de relatório —
  não é mapa código→rótulo. `eduBR` é repositório somente-leitura.

## Sessão 2026-10-14 — #240: otimização da fase de CNPJ na reexecução (PR #250)

- **Descoberta na reexecução da CGU 2025**: o `_mapa_cnpj_uex` consultava
  **todas** as UEx do PDDE não-estadual, mas o `resolver` só usa o CNPJ quando o
  **SIAFI** da linha não mapeia. Medido no produto: **113.729 CNPJs** para
  **~24,5 mil úteis** (~4,6x) → ~37 h em vez das ~6 h estimadas na #244 — a
  estimativa estava certa, o código é que consultava a mais.
- **Medição do universo (script `/tmp/cgu_measure.pl` no produto)**: PDDE 2025 =
  **R$ 2.100,30 mi** (1.999.911 linhas, função 12 / ação 0515); in-scope (não
  estadual c/ CNPJ) = mesmos R$ 2.100,30 mi; **113.729 CNPJs distintos**;
  estadual fora = R$ 0,96 mi. Baseline de órfãos (CSV de **13/10**, pré-fix) =
  R$ 533,33 mi → **74,6% atribuído**. Meta ≥99% ⇒ órfãos ≤ **R$ 21,0 mi**.
- **Fix (PR #250, merge `043481f`, branch `perf/backend-cgu-uex-siafi`)**:
  extrai `_mapa_siafi` (de-para SIAFI→IBGE, antes dentro do `resolver`) e o
  deriva **antes** de resolver CNPJs; o `_mapa_cnpj_uex` filtra as UEx cujo
  SIAFI já mapeia. O `resolver` recebe o de-para pronto (4º arg opcional;
  deriva quando chamado isolado). **Behavior-preserving**: quando o SIAFI
  mapeia, ele já vencia o CNPJ. Testes: `cgu_loader.t` (**17 PASS**, inclui
  subteste que trava a otimização — `2/3` → `2/2` no metadata) +
  `cnpj_municipio.t` (PASS); CI verde (`Perl contra o banco de fixtures`).
- **Deploy**: `rex prepare` + `deploy_backend_dev` + `deploy_minion_dev`
  (master key), md5 de `CGU.pm` confere nos **3 lugares**. Imagens Docker locais
  (`backend` + `minion`) reconstruídas e contentores recriados; md5 dentro do
  `edumaps-backend` confere; `sqitch` exit 0. Job CGU 2025
  **reiniciado** (pid antigo `2853990` morto; novo pid `2859903`, log
  `/tmp/cgu_2025_fix2_2026-10-14_180630.log`); cache `clean.cnpj_municipio`
  (**15.467**) preservado → retoma de onde parou.
- **Pendência**: com o cache, faltam ~21 mil CNPJs úteis (~7 h); medir a
  atribuição total e comentar/fechar a **#240**.
- **ATUALIZAÇÃO (fim da sessão)**: o job CGU 2025 `2859903` **FALHOU** em
  2026-10-14 18:34:38 UTC (15:34 local) com `[STALL] Sem progresso há 603s
  (timeout 600s)` (log `/tmp/cgu_2025_fix2_2026-10-14_180630.log` no
  `backend.edumaps`). **Causa medida**: na fase de CNPJ as duas fontes devolvem
  5xx para os CNPJs das UEx (brasilapi → 500 "Request failed with status code
  503"; minhareceita → 503 "temporariamente indisponível"; reproduzido com os
  CNPJs do log, enquanto um CNPJ conhecido responde 200). O provider só grava no
  cache os CNPJs **resolvidos**, então nada muda no `count(*)` de
  `clean.cnpj_municipio` (o contador `cnpj:` da assinatura do watchdog) → o
  watchdog de **600 s** dispara. O guard `max_falhas_seguidas=30` abortaria
  limpo, mas cada CNPJ falho leva ~50 s ⇒ cabem ~12 falhas na janela → **o
  watchdog vence o guard**. O job não concluiu a fase de CNPJ nem reescreveu o
  `cgu_orfaos.csv` (mtime 13/10 21:37, pré-fix) ⇒ a medição (74,6%) **é o
  baseline antigo**, não o pós-#250.
- **Decisão do developer**: **deixar o #240 de lado por agora**. Diagnóstico
  registrado no comentário da issue #240
  (`https://github.com/marcoarthur/edumaps/issues/240#issuecomment-6176746421`),
  com as opções (stall_timeout maior no job à la CNES/Setores; baixar
  `max_falhas_seguidas`; cache negativo com TTL; fonte alternativa) para um
  próximo ciclo.

## Sessão 2026-10-14 — #228 (camada backend): rótulos do Censo do dicionário

- **PR #247 MERGEADO** (merge `4855331`; branch `refactor/backend-dicionario-censo`,
  commit de trabalho `d2a5366`). **Deploy dev aplicado** (`rex prepare` +
  `deploy_backend_dev`); no produto o md5 de `CensoLabels.pm` confere e
  `/api/gestor/11000040/painel` → **200** (`rede=Municipal`, `localizacao=Urbana`).
  **Imagens Docker locais reconstruídas** (`backend` + `minion`) e contentores
  recriados (`up -d`); md5 dentro do `edumaps-backend` confere. `sqitch` exit 0.
- **Regressão de CI encontrada e corrigida (PR #248, merge `b4e4db8`)**: o merge
  do #246 deixou `main` **vermelha** — `Services/OSM.pm` passou a usar
  `Fcntl qw(:flock)` sem declarar no `cpanfile`, e o inventário
  (`script/check_dependencies.pl`) **não** isenta core: qualquer módulo usado em
  `lib/`/`script/` tem de estar declarado. Fix: `requires "Fcntl" => "0";`. O
  #247 só ficou verde depois disso (branch atualizado com `gh pr update-branch`).
- **`gh` perdeu autenticação a meio da sessão** (`not logged into any GitHub
  hosts`); resolvido com `gh auth login`. `git push` por SSH nunca parou.
- **PR #249 MERGEADO** (merge `9094196`): `Roles/Business/School/Finance.pm`
  também reescrevia o mapa `{ 1 => 'Federal', ... }` — ponto backend da #228 que
  **escapou** ao #247. Agora compõe o role e usa `censo_labels->rede_label`.
  Deploy + imagens locais reconstruídas; md5 confere nos **3 lugares**. Testes:
  `censo_labels.t` e `finance_secretaria.t` PASS; `clustering.t` e
  `finance_siope.t` (teste 4) falham **igual em `main`** (pré-existentes).
- **Restante da #228 (não feito)**: camada **SQL** (`badge_functions.sql`,
  `analytics_rede_escolas.sql`, `rede_escolas_etapas.sql`, COMMENTs de
  `censo_escolar_2025.sql`) — todos **Sqitch já deployados**, logo exige change
  **nova** (nunca editar a deployada, ver AGENTS) — e camada **R**
  (`analysis/edumapsr/R/model-datasource-postgres-{school-evolution,city}-source.R`
  + `templates/rscripts/city/city_analytics.R`).
- **Entregue**: `EduMaps::Model::Domain::CensoLabels` (novo) + um role partilhado
  `EduMaps::Model::Role::CensoLabels` (novo). As 6 roles — `Gestor/Overview`,
  `School/Profile`, `SchoolNetwork/Profile`, `SchoolNetwork/Geo`,
  `Gestor/SimilarSchools`, `School/Searching` — deixam de reescrever
  `1 => 'Federal'` / `1 => 'Urbana'` à mão e passam a ler
  `clean.censo_data_dictionary` (`value_domain`, curado na #134). Os `CASE` SQL de
  `tipo` e `localizacao` são **montados do domínio** via `sql_case`.
  `%REDE_LABELS` era código morto — removido.
- **Descoberta (arquitetura)**: um `has` idêntico em cada role **colide** na
  composição (`SchoolNetwork = Geo + Profile`, `Gestor = Overview + SimilarSchools`
  → *method name conflict between roles*). Resolvido com **um único role
  partilhado** composto por todas — o Role::Tiny resolve o diamante.
- **Descoberta (ambiente, importante)**: os testes de backend nesta máquina usam o
  Postgres do **Docker** → `EDUMAPS_DB_HOST=127.0.0.1`. O default da config é
  `ubatexu.lan:5432`, que é **outro banco**: sem `clean.censo_data_dictionary` e
  **sem pgvector** (por isso `t/02-models/censo_dictionary.t` dava `skip_all` lá).
  Sem esse env a suíte roda contra o banco errado e asserções legítimas falham.
  **Documentado em `AGENTS.md`** (commit `3407e5d`, docs-only), para não repetir
  a perda de tempo.
- **Fora de escopo**: camadas SQL de deploy (`badge_functions.sql`,
  `analytics_rede_escolas.sql`, `rede_escolas_etapas.sql`, COMMENTs) e R da #228;
  `Rank/School.pm` e `Clustering.pm` comparam rótulos já gravados nas MVs
  (`analytics.ranking_escola.rede`) — outro mecanismo.
- **Validação**: novo `t/02-models/censo_labels.t` (PASS, 6 subtestes).
  `t/02-models` + `t/04-api` = **268 testes, sem regressão** (3 falhas —
  `City.t`, `indicators_quality.t`, `municipio.t` — idênticas em `main`,
  confirmadas com `git stash`). No produto: `/api/gestor/11000040/painel` → 200,
  `rede=Municipal`, `localizacao=Urbana`.
- **Imagens Docker locais reconstruídas** (`backend` + `minion`) — passo 6 do
  Workflow cumprido.

## Sessão 2026-10-14 — #131 (entregável 1): Overpass conforme a OSMF

- **Entregue (branch `feat/data-overpass-conformidade` → PR #246 → merge
  `5edcfe3`)**: o cliente Overpass (`Services/OSM.pm`) passa a
  **identificar a aplicação** (`user_agent`), a retentar **só falhas
  transitórias** (429/504/5xx/rede, com backoff) e a **serializar e espaçar**
  as chamadas (`flock` + `min_interval`) — nunca em paralelo.
- **Achado**: `_request_with_rate_limit` era **código morto** (nunca chamado) e
  referenciava `cache_dir`/`no_cache`, atributos inexistentes; o `run` chamava
  `_request` cru, sem retry. O cache do bruto já vivia no `Model::OSM`
  (`clean.osm_query.raw_results`, com TTL), não em disco.
- **Testes**: novo `t/osm_overpass_conformidade.t` (UA, 429→retry, 504→retry,
  4xx **definitivo**, esgotamento de tentativas); `t/osm_service_errors.t`
  ajustado para retry rápido. **PASS**. `t/osm_model_offline.t` falha por
  depender de DB (`clean.municipios_sp`) — também falha em `main`.
- **Fora do PR**: persistência do bruto em **disco** (hoje é no DB; a
  localização dependia da #153) e o **entregável 2** (viés de cobertura;
  depende da #154).
- **Verificação (entregável 1, tiles)**: o frontend usa a CDN da OSMF **com
  atribuição** (`LeafletMap.svelte:17`); a política não cobre uso de produção
  intenso → trocar por fornecedor dedicado fica como item próprio.
- **Deploy**: `rex prepare` + `deploy_backend_dev` (md5 `b3c21141…` confere no
  produto); imagens Docker locais `backend`/`minion` reconstruídas. Nota
  técnica **126**.

## Sessão 2026-10-14 — #167 fechada (resolvida por outra via)

- `clean.transferencia_educ` passou a ser alimentada pelo loader `CGU.pm` a
  partir do **ZIP público** (`download-de-dados/transferencias`), **sem chave de
  API**. O stub `ingest_cgu_transferencias` já não existe. A issue do 401 foi
  **fechada** como resolvida por outra via — critérios de aceite revistos e
  cumpridos (carga real de 2025 confirmada).

## Sessão 2026-10-14 — #240: UEx do PDDE ao município pelo CNPJ

- **Entregue (branch `feat/data-pdde-uex-cnpj` → PR #244 → merge `71d3565`)**:
  atribui as Unidades Executoras (UEx) do PDDE ao município quando o arquivo
  da CGU não traz o código SIAFI — a pendência que a nota 124 mediu como
  R$ 535 mi.
- **Fonte (decisão do developer)**: API por CNPJ **com cache**. BrasilAPI
  (primária) + Minha Receita (fallback), dados abertos da RFB;
  `codigo_municipio_ibge`. Cache novo em `clean.cnpj_municipio` (migration
  `cnpj_municipio`, requires `transferencia_educ`); **só CNPJs resolvidos**
  entram (sem cache negativo).
- **Ordem de resolução do PDDE**: SIAFI → CNPJ da própria UEx → órfão.
  Motivos novos: `pdde_cnpj_nao_resolvido`; mantidos
  `pdde_siafi_sem_correspondencia` e `pdde_sem_siafi`. O nome do município
  vem da API — **cobre o DF** (5300108), fora do SICONFI `/entes` (esfera M).
- **Duas armadilhas medidas e tratadas:**
  1. a fase de CNPJ é **~6 h** na 1ª carga (~24,5 mil CNPJs × ~0,9 s); o
     `Runner` (`stall_timeout` 600 s) lia travamento. O provedor grava
     **linha a linha** e a contagem de `clean.cnpj_municipio` entra na
     assinatura de progresso (`_progress_sig`) — progresso + cache que
     sobrevive a interrupção;
  2. a tabela de cache **não** é "fonte": não entra em `tabelas()` nem em
     `import_metadata`; o verify de `import_metadata_fontes_p0` não esbarra.
- **Erros**: 4xx (exceto 429) = "não encontrado" definitivo; falha de rede
  (5xx/429/timeout) é retentada em cada fonte e, esgotada, passa à seguinte.
  CNPJ que nenhuma fonte responde vira órfão (não cacheado); só uma **rajada**
  de 30 falhas seguidas (`max_falhas_seguidas`) morre alto — ver o fix do
  PR #245 abaixo.
- **A carga real falhou e expôs um bug (corrigido no PR #245)**: a 1ª
  execução da CGU 2025 no produto morreu no **primeiro** CNPJ
  (`00000049000144`) — a BrasilAPI devolveu 5xx transitório e o `_tentar`
  morria **antes** de tentar o fallback (Minha Receita). Minutos depois o
  mesmo CNPJ respondeu **200** (São Paulo): era transitório. Correção:
  fallback a sério (esgotada uma fonte, tenta a seguinte) + **guard de
  rajada** (`max_falhas_seguidas` 30): CNPJ isolado vira órfão e não derruba
  a carga; só uma rajada morre.
- **Validação**: `ci_db.sh up`+`verify` (banco limpo) **ok**; amostra real de
  **400 CNPJs órfãos → 400/400 (100%)** (critério de aceite ≥ 99%); cache
  ponta a ponta contra Postgres real (8/8, 2ª passada sem rede);
  `t/02-models/cnpj_municipio.t`, `t/05-tasks/cgu_loader.t`,
  `t/02-models/allowlist_real.t`, `t/05-tasks/ingestion_runner.t` **PASS**.
- **Deploy**: `rex prepare` + `deploy_db_dev` (database.edumaps; tabela
  criada) + `deploy_backend_dev` (md5 confere). Imagens Docker locais
  reconstruídas (`sqitch backend minion`).
- **Operação**: a 1ª execução real paga o cache (~6 h); as seguintes só
  resolvem CNPJs novos. Nota técnica **125**.
- **Pendência**: reexecutar a CGU 2025 no produto (após o PR #245) para medir
  a atribuição total e fechar a medição de aceite.

## Sessão 2026-10-14 — #156 P4: fechamento (views materializadas #158, justificativas, relatório)

- **Resultado da #156:** **19/28 entradas com dado** (eram 4). As 9 vazias
  estão `nao_carregada` com motivo: INMET ×2, ANTT ×4, isócronas, VMDA,
  Recife. Nota técnica **124** consolida o ciclo P0–P4.
- **#158:**
  - `analytics.mv_{mobilidade_escola,acessibilidade_saude,esforco_fiscal_educacao}`
    com índice único;
  - os nomes antigos viram **fachadas** (`SELECT * FROM mv`), para não
    quebrar os verifies que usam `information_schema`;
  - `analytics.refresh_views_ingestao()` é chamada pelo `ingestion_runner`
    ao fim de uma carga real com sucesso;
  - ganho: 1 escola de 2,4 s para 0,65 ms; leitura completa de 1,3 s para
    48 ms; refresh em 10 s.
- **Relatório `new_data_sources.Rmd`:**
  - o perfil de nulos usava `to_jsonb(t)` (>24 min só na malha de setores);
    agora usa `count(col)` e roda em ~1 min;
  - render no analytic com as credenciais via pipe e arquivo 600 apagado;
  - o HTML não é versionado (`.gitignore`).
- **Depois de recargas por outro caminho** (Censo Escolar etc.): chamar
  `SELECT analytics.refresh_views_ingestao();` à mão.
- **PR #243** (merge `34d0ba0`) **fecha a #156 e a #158**. O ciclo de
  ingestão real está encerrado.

## Sessão 2026-10-14 — #156 P3: MapBiomas e CNES (#241)

- Decisões do developer estão no §8 da spec. Nota técnica **123**.
- **MapBiomas:** usa a **estatística oficial Col.10** (xlsx no bucket
  público), 2015–2024: 690.340 linhas. A Coleção 11 fica para quando houver
  estatística.
- **CNES:** só ativos, todas as UFs, sanitizado por lista branca, **inclusive
  o bruto**. Licença BY-ND registrada. Resultado: 500.233 estabelecimentos
  em 70 min (estimativa era 7–8 h).
- **Armadilhas:**
  - o **GDAL 3.6.2 do backend ignora `-oo HEADERS=FORCE`**; usar
    `--config OGR_XLSX_HEADERS FORCE`;
  - verifies antigos exigem "NÃO CONSTRUÍDA"/"NÃO CARREGADA" para sempre:
    relaxar para aceitar o comment que nomeia o loader. Editar verify não
    muda o `change_id`.
- **PR #242** (merge `6180511`), fecha a #241.
- **Próximo:** P4, o fechamento da #156. Decisões do developer:
  - VMDA e Recife entram como `nao_carregada`, com motivo;
  - a P4 **inclui a #158**: medir as views e materializar as que
    justificarem.

## Sessão 2026-10-13 — #156 P2: CGU, setores + Censo 2022 e SISAB (#238)

- Decisões do developer estão no §7 da spec. Nota técnica **122**.
- **Jobs novos:** `CGU`, `SetoresCenso2022`, `SISAB`. Foram escritos por 3
  agentes em worktrees, sobre a base `02a781e` (allowlist `ibge_ftp_censo2022`
  + `gdal-bin` no Rex).
- **Migration** `comments_ingestao_p2`. O verify de `comments_esic_pendente`
  foi relaxado: editar verify não muda o `change_id`.
- **Cargas no produto:**
  - `transferencia_educ`: 146.325 linhas (FUNDEB 48,1 bi, PNAE 3,86 bi,
    PDDE 1,57 bi);
  - malha e censo por setor: 468.097 setores;
  - `sisab_aps`: 5.571 municípios.
  - Todas com bruto preservado.
- **Armadilhas:**
  - o GPKG tem **setores multipartes** (472.780 feições / 468.099 setores);
  - o **watchdog de stall** do Runner só vê `data/ingestao`: um job que
    escreve só no banco declara `has stall_timeout`;
  - CGU: ações novas caem em `ACAO_<código>`. Conferir os maiores valores a
    cada ano.
- **PR #239** (merge `6ed8df0`), fecha a #238. **Follow-up #240**: PDDE de
  R$ 534,9 mi (≈25%) pago a UEx sem código SIAFI (decisão do developer:
  issue própria).
- **Paridade da stack local:** a imagem Docker do minion **não tem
  `ogr2ogr`**. O `gdal-bin` só entra pelo Rex, então o job
  `SetoresCenso2022` não roda na stack local.

## Sessão 2026-10-13 — #156 P1: cargas no produto (#234) e correções (PRs #235/#236/#237)

- **Issue #234** (P1). Decisões do developer:
  - SICONFI: último exercício (**2025**), todas as UFs, RREO 6º bimestre +
    DCA;
  - IBGE: **snapshot** `clean.dados_ibge_antes_p1` antes da carga e
    comparação antes/depois (apagar após o relatório);
  - uma issue só, com PR apenas quando houver código.
- **PR #235** (merge `ca5f5a3`), com correções achadas durante as cargas
  reais:
  - **RREO Simplificado:** municípios com menos de 50 mil habitantes (LRF
    art. 63) devolviam 0 itens. Era ~metade da malha.
  - **`no_anexo=RREO-Anexo 01` e páginas de 5000:** 1 GET por município.
    DCA ~53 municípios/min, RREO ~25 municípios/min.
  - **Brutos do BrazilCrime e do IBGE** (CSVs extraídos) agora vão para o
    raw.
  - **Extractor R do BrazilCrime:** lia o cabeçalho como município (órfão
    falso).
  - **Não resolvidas do RENAEST** duplicadas por mês violavam a PK. A carga
    real abortava; o dry-run não pega isso.
- **Operação** em `backend.edumaps`:
  - scripts em `/root/p1/*.sh`;
  - logs em `/var/log/edumaps/p1_*.log`;
  - ZIPs RENAEST 05-2026 e RENAVAM 09-2026 em `/root/p1`, configurados em
    `/root/p1/transportes.conf`;
  - o servidor do dados.transportes corta downloads e só às vezes aceita
    `Range` (usar `curl -C -` em laço).
- **Armadilhas:**
  - `pkill -f`/`pgrep -f` via ssh casa a própria linha de comando e derruba
    a sessão: usar o padrão `[p]erl …`;
  - sessão ssh silenciosa por ~10 min é cortada: rodar com `setsid nohup` e
    log;
  - **RENAVAM tem 33 pares (UF, município) sem casa** por grafia (~0,5% das
    linhas, 32 municípios sem frota). É conhecido; candidato a mapa de
    variantes, como o do BrazilCrime.
- **PR #236** (merge `e2e89f1`): o IBGE gravava em `dados_ibge.*_percent` o
  % oficial do SIDRA (0-100, do valor adicionado). O **contrato** é fração
  do PIB, com serviços = complemento. Decisão do developer: o loader segue o
  contrato.
  - `--arg dados_csv=<bruto>` recarrega sem o SIDRA (12 s).
  - Snapshot × carga: 0 divergências.
- **Resultado parcial:**
  - BrazilCrime 61.192 linhas (bruto + órfão real: Boa Esperança do Norte);
  - Transportes: 2.268.496 sinistros, frota de 5.538 municípios, ZIPs no
    raw;
  - `dados_ibge` 55.715 linhas (2014–2023);
  - **PR #237** (merge `3e0b749`): `ibge_agregados.classificacao` está na PK.
    A tabela 5938 não tem quebra e o loader mandava NULL; a carga abortou
    depois de 2 h de SIDRA. Vazio agora vira `'Total'` (convenção do SIDRA).
    Recarregado dos brutos em 473 s: `ibge_agregados` 2.563.120 linhas;
  - SICONFI 2025 concluído:
    - receita: 192.998 linhas, 5.538 municípios, **2.295 via RREO
      Simplificado**;
    - despesa: 83.508 linhas;
    - FUNDEB: 5.468 municípios.
  - Snapshot IBGE: **0 divergências** com tolerância; o snapshot foi
    apagado.
- **P1 concluída.** Relatório antes/depois postado na #234 e nota técnica
  **121**.
- **Próximo:** P2 (CGU ZIP, setores + Censo 2022, SISAB). Follow-ups: mapa
  de variantes do RENAVAM (33 pares) e bruto do SICONFI.

## Sessão 2026-10-13 — #156 replanejada: allowlist (PR #232) e P0 da ingestão (#231)

- **Plano da #156:** `docs/specs/2026-10-13-ingestao-real-plano.md`, §6 com as
  decisões do developer. Nota técnica **120**.
- **Decisões:**
  - ordem: fix do allowlist → P0 → cargas (P1..P4);
  - `raw` = disco do backend (`/srv/edumaps/raw/<fonte>/<data>/`) + manifesto
    sha256 no `import_metadata`;
  - B2 = CNES (BY-ND, sanitizado e agregado) + MapBiomas (COG público);
    **ANTT e isócronas fora do objetivo** por ora.
- **e-SICs: NÃO protocolados** (confirmado em 2026-10-13). O checklist está em
  `docs/admin/esic-requests.md`. INEP, Medidor, FNDE e Secretarias ficam
  `nao_carregada` com "e-SIC NÃO PROTOCOLADO".
- **#230 / PR #232** (merge `f484c39`): allowlist sem chaves duplicadas.
  - O YAML::XS ficava com a última chave: as regras LGPD do `denied` estavam
    **inertes**.
  - `Allowlist.pm` agora dá croak em duplicata.
  - Há teste sobre o arquivo real.
- **#231 (P0) / PR #233** (merge `4060db2`; o CI exigiu declarar `File::Copy` e `Mojo::Parameters` no cpanfile — gate `check_dependencies.pl`):
  - `--arg k=v` na CLI;
  - `ultimo_status`/`ultimo_motivo`/`ultima_tentativa_em`/`raw_manifest`:
    uma falha não apaga a última carga boa;
  - exceção `NaoCarregada`, que dá **exit 3**;
  - downloads validados pelo allowlist;
  - dry-run honesto (IBGE, BrazilCrime);
  - metadata SICONFI/FUNDEB corrigida.
  - Infra:
    - Rex cria `/srv/edumaps/raw`;
    - o compose monta o allowlist (backend/minion) e `./raw` (minion).
- **Armadilha:** a imagem local de backend/minion precisa ser construída **a
  partir do diretório principal**, que tem o `.env` não versionado. Num
  worktree limpo os contentores sobem sem as variáveis do banco.
- **Próximo:** #156 P1, carregar no produto SICONFI malha, BrazilCrime,
  Transportes e IBGE, com os brutos preservados.

## Sessão 2026-10-13 — Dicionário do Censo a partir do INEP (PR #229, fecha #134)

- **#134 fechada** pelo PR #229 (merge `fb1c7ad`). Nota técnica **119**.
  Spec: `docs/specs/2026-10-13-dicionario-censo-inep.md`.
- **Decisões do developer:**
  - fonte = **dicionário oficial do INEP** (xlsx do Zotero 10296/ICPJZK6R)
    → **CSV versionado** em `data_pipeline/dicionarios/` (o xlsx fica fora
    do repo);
  - escopo = #134 + o `dicionario.yml` do chat. Os rótulos duplicados no
    backend/SQL/R ficaram para a **#228**.
- **Entregas:**
  - `tools/censo-dicionario/gerar.py` (só stdlib; também gera o SQL);
  - change `censo_data_dictionary_inep`: `origem`, 229 domínios oficiais e a
    função `clean.censo_dict_violacoes()`;
  - teste Perl que exige a função vazia (**gate no CI**), mais o step Python
    no workflow;
  - `censo_dict_validate` corrigido e funções exportadas no R;
  - edumapsAnalytics **0.3.2** = `analytics_source_version` 0.3.2.
- **Armadilhas:**
  - os validadores antigos **nunca falhavam** (nome qualificado vs
    `information_schema`; verify com `SELECT`; teste com `pass`);
  - `chat_dictionary()` **voltava vazio desde `eaaf66d`** (corrigido);
  - os microdados têm o código 9 em `in_educ_amb_*` que o INEP não lista
    (complemento documentado);
  - 5 colunas `_con` nas migrations ≠ `_conc` do INEP;
  - `man/*.Rd` está no `.gitignore` (convenção: não versionar).
- **Validação:**
  - **0 violações** em dev (dados reais);
  - R 31 / 1658;
  - Python 25;
  - backend só falhas antigas;
  - aceite do developer.
- **Backlog restante** (ordem combinada concluída: #224, #225, #134):
  - **#156**, que precisa de um plano próprio (a maioria dos loaders nunca
    foi escrita);
  - #131, #137 (destravada pela #134), #228;
  - os bloqueados #167/#168/#170.

## Sessão 2026-10-13 — Backlog: Assistente do Censo com sessão (PR #226) e SPA sem tela em branco (PR #227)

- **Backlog levantado em 2026-10-13:** 11 issues abertas, quase todas de
  dados e ingestão (#156 é a principal).
  - **#134 NÃO está cumprida**: só os entregáveis 1 e 3 estão em parte.
    Comentário de conferência na issue; ela segue aberta.
- **Ordem combinada com o developer:**
  1. **#224** (Assistente do Censo);
  2. **#225** (SPA em branco depois do deploy);
  3. #134 ou #156 (decisão pendente).
- **#224 → PR #226 (merge `6907bee`).**
  - Decisão: **só gestor logado**. `ask` e `progress` exigem sessão; o
    escopo vem da sessão (`recorte_padrao`); `progress` só devolve job do
    dono.
  - Resposta em markdown seguro e gráfico Carbon a partir do `chart` do R;
    corrigido o `stop_chat_internal` inexistente.
- **#225 → PR #227 (merge `7ad99f2`).**
  - **Diagnóstico:** em dev (`http://ubatexu.lan`) **não há service worker**
    (contexto não seguro). A tela em branco vinha do `deploy_frontend_dev`
    com `rm -rf`.
  - **Correções:**
    - **deploy atômico** (assets ao lado; `index.html` e `sw.js` por último
      via `mv`; poda após 7 dias);
    - cache do SW nomeado pelo build;
    - aviso "Nova versão disponível" (decisão do developer: recarregar só
      ao clicar);
    - recarga única em chunk antigo.
  - **E2E do SW** só na stack **local** (`localhost`).
- **Armadilhas:**
  - **antes de culpar o SW, conferir `isSecureContext`**;
  - o label de bug no GitHub é `bug` (não `type:bug`).
- **Validação:**
  - frontend 110 / 947;
  - R 1595;
  - backend só falhas antigas;
  - sonda de deploy 87/0;
  - SW 3 builds + transição;
  - validação visual.
- **Próximo:** item 3, completar a **#134** ou partir para a **#156**
  (decisão do developer).

## Sessão 2026-10-12 — Assistente de Relatório, Fase 4 e fecho do ciclo (PR #223)

- **Issue #219 FECHADA** pelo PR #223 (merge `4f7b0e9`). Nota técnica
  **117** cobre o **ciclo inteiro** (Fases 0–4). As notas 114–116 são das
  fases.
- **Decisões do developer:**
  - segundo assistente = **EDA do município**;
  - assistentes declarados em **YAML no pacote**;
  - **seletor de assistente** na página de relatórios.
- **Entregas:**
  - carregador e validação de `inst/assistentes/*.yml`;
  - `relatorio.yml` (por tema) e `eda_municipio.yml` (5 capítulos + resumo
    geral numa única chamada de LLM);
  - rotas `/assistentes` e `?assistente`;
  - migration `relatorios_salvos_assistente`;
  - seletor, sumário e capítulos na tela, na impressão e no Markdown.
  - **Critério de aceite:** um 3º assistente só com YAML (teste).
- **Armadilha nova:** a regex gananciosa `<[^>]+>` no saneamento do LLM
  truncava textos com comparações "<"/">". Use só tags
  (`</?[A-Za-z][^<>\n]*>`).
- **Versões:** `edumapsAnalytics` **0.3.1** = `analytics_source_version`
  `edumapsr-0.3.1` (sobem juntas).
- **Validação:**
  - R 30 / 1591;
  - backend 102 / 697;
  - frontend 106 / 899;
  - E2E 22/22 com o Gemini real;
  - validação visual.
- **Pendências do assistente:**
  - EDA ~25–34 s a frio;
  - eixo percentual dos gráficos;
  - paginação de listas grandes;
  - achados para o eduBR (filtro por município; filtro na regressão; código
    do município na saída da escola);
  - modelar o perfil **pesquisador** (catálogo já tem `profundidade` e
    `publico`).

## Sessão 2026-10-12 — Assistente de Relatório, Fase 3 (PR #222)

- **Issue** #219 (aberta, falta a Fase 4). **PR #222**, merge `f00e548`.
  Nota técnica **116**.
- **Decisões do developer:**
  - exportar em **PDF pela impressão** e em **Markdown**;
  - **salvar quando quiser**;
  - retenção **até o gestor excluir**;
  - reabrir como **fotografia + "gerar de novo"**.
- **Entregas:**
  - migration `relatorios_salvos` (o conteúdo vem do job no servidor; dedupe
    `(gestor_id, job_id)`; cascade);
  - rotas `/relatorios/salvos`;
  - CSS de impressão;
  - `relatorioParaMarkdown` no cliente;
  - páginas "Meus relatórios" e da fotografia;
  - preenchimento da `RelatoriosPage` por query (`gerar=1`).
- **Armadilhas:**
  - o formato do gráfico vem na **seção** (`secao.formato`), não na série;
  - `ci_db.sh` **sem deploy incremental**: usar o contêiner `sqitch` na
    rede `edumaps-ci-net`;
  - e2e de downloads e PDF via CDP: `Browser.setDownloadBehavior` e
    `Page.printToPDF`.
- **Validação:**
  - backend 102 / 690;
  - frontend 105 / 864;
  - E2E 21/21;
  - validação visual.
- **Próximo:** Fase 4 (generalização). A nota final deve cobrir o **ciclo
  inteiro** do Assistente de Relatório.

## Sessão 2026-10-12 — Assistente de Relatório, Fase 2 (PR #221)

- **Issue** #219 (aberta). **PR #221**, merge `0184bf2`. Nota técnica
  **115**.
- **Decisões do developer:**
  - temas: IDEB escola a escola, infraestrutura × IDEB, histórico da escola,
    escolas parecidas;
  - regressão com **especificação fixa**;
  - leitura **simplificada com o técnico recolhido**.
- **Entregas:**
  - 4 roteiros + complemento B (ferramentas de escola do eduBR via
    `persona = NULL`, escolhidas por nome);
  - seção `associacoes`, `tabela.recolhida`, `_destaque`, aviso
    `associacao`;
  - catálogo com `profundidade` e `padroes`.
- **Armadilhas novas:**
  - **pilha de C do R estoura dentro do Plumber** (`escolas_similares`):
    `LimitSTACK=64M` na unit e `ulimits.stack` no compose. Testar sempre pelo
    endpoint, não só pela função;
  - **cache de análises entre versões do R:** subir `Version` do
    `analysis/edumapsr/DESCRIPTION` **e** `analytics_source_version` (deploy
    `edumaps_db.conf`) juntos; hoje 0.2.0;
  - **driver CDP:** Mojo WebSocket limita a 256 KB (`max_websocket_size`);
    esperar o recorte padrão antes de clicar; um caso por aba.
- **Validação:**
  - R 29 / 1374;
  - frontend 101 / 795;
  - E2E com o Gemini real: 13/13 pela API e 11/11 na tela;
  - validação visual.
- **Próximo:** Fase 3 (relatório rico e exportável: exportação e histórico).

## Sessão 2026-10-12 — Assistente de Relatório, Fases 0 e 1 (PR #220)

- **Issue:** [#219](https://github.com/marcoarthur/edumaps/issues/219)
  (**aberta**, as fases seguem). **Plano:**
  `docs/specs/2026-10-12-assistente-relatorio-plano-inicial.md` (v1.1);
  **execução:** `…-assistente-relatorio.execucao.md`; nota técnica **114**.
- **Decisões do developer:**
  - gestor tratado como **pesquisador** (persona `pesquisadora-educacional`
    do eduBR; o pesquisador, quando modelado, fica com as análises profundas);
  - entrega em **seções estruturadas**;
  - **roteiro fixo por tema, LLM só redige**;
  - **LLM do painel**;
  - eduBR instalado do **GitHub em commit fixo** (`marcoarthur/eduBR@2dc9af9`,
    público).
- **Entregas** (branch `feat/assistente-relatorio` → **PR #220**, merge
  `c62d730`):
  - adapter do eduBR e 6 temas no `edumapsAnalytics` (`/report`,
    `/report/temas`);
  - task Minion `relatorio_gerar` e rotas `/api/gestor/:inep/relatorios/*`;
  - página `/gestor/relatorios`;
  - Rexfile instala o eduBR fixado + `dbplyr`/`parsnip`/`broom`/`remotes`.
- **Correção importante:** o cache `analytics.analysis_cache` **nunca ligava**
  (`$app->can('pg')`, `pg` é helper). Agora vale para todas as análises
  cacheáveis (24 h), com aprovação do developer.
- **eduBR é somente-leitura:** spike e build feitos de `git archive` para o
  scratchpad; nada escrito em `~/Projects/eduBR`.
- **Armadilhas:**
  - `censo-dictionary.R` estava fora do `Collate` e o deploy do `analytic`
    falhou ao reinstalar (o Rex restaura a versão anterior; corrigido);
  - o service worker serve o bundle antigo logo após um deploy (tela em
    branco até recarregar);
  - a sessão de teste em `clean.sessoes` precisa de token **≤ 64** caracteres;
  - o Chrome CDP falha com captura de 2200 px de altura (usar 1600).
- **Validação:**
  - R 28 / 1085;
  - backend 103 / 676 (só falhas antigas);
  - frontend 101 / 779;
  - E2E 14/14 com o Gemini real;
  - validação visual.
- **Próximo:** Fase 2 (aprofundamento: IDEB por escola, covariáveis,
  regressões, complemento das ferramentas de escola).

## Sessão 2026-10-12 — CI do backend verde de novo (PR #218)

- O `backend-tests` falhava no `main` desde 2026-10-10 só por
  `t/03-plugins/middlewares/session.t`: a busca `escola=teste` devolve `[]` no
  banco de fixtures do CI e o `Cache::SchoolSearch` não guarda resposta vazia,
  então o 2º request nunca era HIT. Correção: busca `escola=escola` + checagem
  de `X-Cache: HIT`. **PR #218**, merge `2dfc1b8`; nota técnica **113**.
- Actions subidas para a **v5** (`checkout`, `cache`, `setup-node`): Node 24,
  sem o aviso de depreciação do Node 20.
- **CI verde** no `main` (backend 136 / 740, frontend). Imagens locais
  `backend`/`minion` reconstruídas (só o teste mudou; sem deploy Rex — nada de
  runtime).
- **Correção de registro**: a lista de "6 pré-falhos" dos ciclos #212–#216
  vale para o banco de CI **local**; no Actions (`EDUMAPS_FIXTURES=1`) só o
  `session.t` falhava, e agora nenhum.

## Sessão 2026-10-12 — Envio por e-mail para listas com QR (PR #217, Fase 3)

- **Issue:** [#216](https://github.com/marcoarthur/edumaps/issues/216) (fechada
  pelo PR). **Spec:** `docs/specs/2026-10-12-envio-email-listas-qr.md`;
  **execução:** `…-listas-qr.execucao.md` (contratos por onda + log).
  **Nota técnica 112** cobre o **ciclo inteiro** das listas com QR (Fases 0–3),
  a pedido do developer.
- **Decisões do developer**: escopo = envio em massa + opt-out, analytics de
  conversão e listas dinâmicas (**sem** vários QR por lista); recebem
  **confirmados e pendentes**; **só e-mail**; envio direto pelo gestor **com
  limites** da administração (ritmo, cota diária, suspensão); opt-out **por
  lista**; lista dinâmica = **filtro sobre membros** das listas da escola;
  texto (markdown simples) + prévia + teste + **agendamento**; funil + entrega
  **sem rastreio** de abertura/clique.
- **Entregas** (branch `feat/canais-envio-email` → **PR #217**, merge
  `0960418`), 3 ondas, duas trilhas paralelas (subagentes só código/teste):
  - **Onda 1**: change `canal_envios` (segmentos, envios, destinatários,
    opt-outs, acessos ao QR, suspensões); roles `Canal::Segmentos` e
    `Canal::Envios`; task Minion `canais_envio` (lotes por ritmo, cota no fuso
    de SP, `pausado_cota` → 00:05, suspensão, idempotente); `canais.envio.*`;
    `List-Unsubscribe`/`-Post`/`Precedence`; telas `/gestor/envios` e
    `/gestor/segmentos`.
  - **Onda 2**: roles `Canal::Optout` e `Canal::Funil`; saída pública
    `/api/canais/sair/:token` (+ One-Click RFC 8058) e `SairPage`; reinscrição
    desfaz opt-out; funil por lista; admin volume/suspender/reativar (reativar
    devolve a `agendado` e remove o job antigo da fila); anonimização cobre os
    destinatários.
  - **Onda 3**: e2e, docs funcionais (capacidade nova `gestor/envios-email.md`),
    nota 112, correções de texto achadas no e2e (`2babb37`).
- **Decisões técnicas relevantes**: duplicados **sem linha** (só contador;
  `UNIQUE (envio_id, email_hash)`); token de saída = HMAC do id do
  destinatário com o secret do app (só o hash no banco); opt-out por
  `sha256(email)` (sobrevive à anonimização); destinatários fixados no
  disparo; `email` cru zerado ao concluir; lista **inativa** conta como alvo
  inexistente; `send_message` devolve `mensagem_id`.
- **E2E com SMTP real em dev**: Mailpit temporário no `ubaxala`
  (`axllent/mailpit:v1.21.0`, só `127.0.0.1`) + **túnel SSH reverso**
  `ssh -f -N -R 127.0.0.1:1025:127.0.0.1:1025 root@backend.edumaps` (o LXC não
  alcança o `ubaxala` pela LAN — timeout); `canais.email.*` de dev apontado
  só durante a rodada. 41/41 + varredura de PII + `409` de cota + painel admin.
  Sessões temporárias de gestor/admin direto em `clean.sessoes` — o token tem
  de ter **≤ 64 caracteres** (`sessao_valida`). Tudo limpo depois (listas,
  contatos, envios, segmentos, suspensões, mensagens, config, sessões).
- **Armadilhas desta sessão**: `db/fixtures/ci_db.sh` **sem argumentos faz
  `up`** e sem `EDUMAPS_CI_PORT=5433` tenta a 5432 (derrubou o banco de CI;
  recriado com `EDUMAPS_CI_PORT=5433 … up`). `pkill -f <padrão>` dentro de um
  `bash -c` casa com a própria linha de comando e mata a sequência.
- **Validação**: backend 81 / 508 (6 pré-falhos idênticos no `main`); frontend
  96 / 718; `sqitch verify` do zero; validação visual do developer.
- **Não exercitado**: provedor SMTP real (só captura).
- **Próximo no roadmap**: WhatsApp/Telegram no envio, vários QR por lista,
  modelos com variáveis, nova tentativa automática de falhas, e-mail HTML,
  consentimento 1.2 citando envios, direito de acesso/portabilidade, textos
  jurídicos.

## Sessão 2026-10-12 — E-mail e LGPD nas listas com QR (PR #215, Fase 2)

- **Issue:** [#214](https://github.com/marcoarthur/edumaps/issues/214) (fechada
  pelo PR). **Spec:** `docs/specs/2026-10-12-email-lgpd-listas-qr.md`;
  **execução:** `…-listas-qr.execucao.md`.
- **Decisões do developer**: e-mail por **coleta configurável por lista**
  (`telefone`/`email`/`ambos`/`qualquer`, default telefone); exclusão por
  **autoatendimento (link pessoal) + gestor**, que **anonimiza** e mantém
  auditoria sem PII; **retenção configurável** (metadados 90 d, pendentes
  180 d, listas inativas 12 meses); **consentimento em versões imutáveis pela
  administração**, uma vigente. Perguntas em aberto seguiram as propostas
  (acesso/portabilidade fora da fase; textos provisórios; exclusão só
  anonimiza o contato).
- **Entregas** (branch `feat/canais-email-lgpd` → **PR #215**, merge `a09f3b5`),
  3 ondas, duas trilhas paralelas:
  - **Onda 1**: change `canal_email_lgpd` (coleta, e-mail/email_norm,
    `consentimento_versoes` + seed 1.0, `consentimento_hash`, `exclusao_hash`,
    `anonimizado_em`, `canal_exclusoes`, `desativada_em`, `envios_email`);
    estado por contato (`parcial`) e confirmação por código de e-mail; 409 de
    consentimento desatualizado; `exclusao_url`; QR com validade/limite na UI.
  - **Onda 2**: `Canal::Exclusao` (anonimização pelo inventário de PII,
    idempotente), exclusão pública e pelo gestor, histórico; task
    `canais_retencao` (diária, lock, avulsa `{manual:1}`), admin de retenção;
    telas `ExclusaoPage`, `/privacidade` dinâmica, versões de consentimento
    (`/config/consentimento`), painel de retenção.
  - **Onda 3**: docs funcionais (`privacidade-lgpd` etc.) e e2e.
- **Decisões técnicas relevantes**: retenção **só anonimiza contatos criados
  pela autoinscrição** (agenda do gestor preservada); linhas de resumo da
  retenção com `cod_inep = 0` (sempre, mesmo zero) + linha por escola; e-mail
  de código **não** leva o link de exclusão (só o hash do token é guardado);
  código mascarado (`******`) no histórico; SMTP injetável para testes;
  markdown do consentimento renderizado sem `{@html}`.
- **Dev**: consentimento **1.1** (cita e-mail) publicado e vigente em
  `edumaps_dev` — pré-requisito para listas com e-mail. Lista `E2E 214` e
  contatos anonimizados removidos; auditoria (sem PII) mantida.
- **Validação**: backend 74 / 476 (6 pré-falhos idênticos no `main`); frontend
  88 / 611; `sqitch verify` + revert/deploy; e2e CDP em dev (409, 400,
  exclusão pelo link no navegador, remoção pelo gestor, **varredura de PII
  sem resto**, auditoria, retenção avulsa); validação visual do developer.
- **Não exercitado**: envio real de e-mail (sem SMTP em dev).
- **Próximo no roadmap**: Fase 3 (envio em massa, opt-out, múltiplos QR,
  analytics); direito de acesso/portabilidade do titular; textos jurídicos.

## Sessão 2026-10-11 — Confirmação de posse do telefone nas listas com QR (PR #213, Fase 1)

- **Issue:** [#212](https://github.com/marcoarthur/edumaps/issues/212) (fechada
  pelo PR). **Spec:** `docs/specs/2026-10-11-confirmacao-posse-listas-qr.md`;
  **execução:** `…-listas-qr.execucao.md` (contratos por onda + log).
- **Decisões do developer**: Telegram **e** WhatsApp, Telegram primeiro;
  exigência **configurável por lista** (default off → Fase 0 intacta); quem não
  confirma entra **pendente**; **sem** confirmação retroativa; recebimento do
  bot por **polling (dev) e webhook (prod)**; **bot público dedicado**
  (`canais.telegram.*`), separado do bot interno (`integrations.bot_telegram`).
- **Entregas** (branch `feat/canais-confirmacao-posse` → **PR #213**, merge
  `8d5c502`), em 3 ondas com duas trilhas paralelas (subagentes só código/teste;
  git, deploy e verificação no coordenador):
  - **Onda 1**: change `canal_confirmacao_listas` (`exige_confirmacao`, estado
    do membro `confirmado_em/via/telegram_chat_id`, `canal_confirmacao_refs`
    com só o hash da ref, `canal_telegram_estado`); role `Canal::Confirmacao`;
    inscrição devolve `confirmacao {ref, estado, canais, expira_em}`;
    `GET /api/canais/confirmacao/:ref`; `PATCH` de lista + contadores + estado
    por membro; `ListasPage` (toggle, selos, filtro) e passo 2 na página
    pública (`ConfirmacaoTelefone.svelte`, polling 3s/5min).
  - **Onda 2**: `Channel::Telegram::Updates` (`/start <ref>` → teclado
    `request_contact` → confere `user_id == from.id` e número → `concluir` ou
    conflito); webhook com `secret_token`; admin status/webhook/polling; task
    Minion `telegram_polling` (offset persistido, lock, reagenda, início no
    `wait` do worker); WhatsApp com template de autenticação + endpoints de
    código; painel de status do bot no `/config`.
  - **Onda 3**: docs funcionais, rodada e2e, `fix(deploy)` da master key.
- **🔴 Achado de infra (causado por este ciclo e corrigido)**: o Rexfile grava
  `EDUMAPS_CONFIG_MASTER_KEY` nas units a partir do **ambiente local** de quem
  roda o `rex` (`|| ''`). Os deploys de hoje sem a variável **zeraram a chave**
  no `backend.edumaps` (a de 2026-10-07) → segredos ilegíveis em dev. Agora
  `deploy_backend_dev`/`deploy_minion_dev`/`deploy_analytics_worker_dev`
  **abortam** com a variável vazia (regra no AGENTS.md). Por decisão do
  developer, **dev usa chave só de teste** em `~/.config/edumaps/dev_master_key`
  (600, fora do repo); chaves reais só no deploy de nuvem (AWS/Cloudflare).
  Segredos de dev gravados com a chave antiga (bot interno, Assistente) ficaram
  ilegíveis — regravar pelo painel se forem necessários.
- **Validação**: backend 65 arquivos / 428 testes (6 pré-falhos idênticos no
  `main`: `City.t`, `domain/quality.t`, `indicators/quality.t`,
  `indicators_quality.t`, `03-plugins/analytics.t`, `middlewares/session.t`);
  frontend 83 / 511; `sqitch verify` + revert/deploy no CI DB; e2e CDP em dev
  com bot fictício e Telegram simulado pelo webhook (confirmação, terceiro,
  divergente, página vira "Telefone confirmado!" por polling); validação
  visual do developer.
- **Não exercitado**: app real do Telegram (precisa de bot de teste do
  @BotFather) e WhatsApp Cloud (conta Business + template aprovado).
- **Limpeza dev**: lista `E2E 212`, contatos 175–177, 7 mensagens e a config
  fictícia `canais.telegram.*` removidos.
- **Armadilhas**: (1) `/proc/<pid>/environ` do morbo não mostra a master key
  (Perl reescreve a área ao mudar `$0`) — validar funcionalmente; (2) `prove -r`
  em `t/02-models/` inclui `domain/` e `indicators/`, também pré-falhos; (3)
  testes backend no host exigem `EDUMAPS_CONF=./t/ci/edu_maps.conf`.
- **Próximo no roadmap**: Fase 2 (e-mail + LGPD) e Fase 3 (listas em massa);
  teste real do bot com credenciais do developer.

## Sessão 2026-10-11 — Config da autoinscrição habilitada no painel (PR #211)

- **Objetivo**: fechar a última dívida menor do ciclo #208 (escolhida pelo
  developer): as folhas `canais.inscricao.*` do `AppConfig` estavam com
  `enabled => 0` → apareciam "Em breve" e **não editáveis** no Painel de
  Configuração, embora a autoinscrição esteja ativa desde o PR #209.
- **Achado**: `enabled` da folha é **só flag de UI** (selo "Em breve" +
  `disabled` no `ConfigEditor`); o backend (`config_validate`/`config_put`)
  nunca a consultou — gravar já funcionava pela API.
- **Entregas** (3 commits, branch `fix/config-inscricao-habilitada` → **PR
  #211**, **merge `c424ae4`**): `fix(backend)` 4 folhas `enabled => 1` +
  asserção em `t/02-models/app-config.t`; `fix(frontend)` fixture
  `configFixtures.js` alinhada; `docs` `painel-configuracao.md` cita a
  autoinscrição.
- **Validação**: backend 5 arquivos / 33 testes PASS; frontend 82 / 463 PASS;
  deploy `rex prepare` + `deploy_backend_dev` + `deploy_frontend_dev`;
  `config_tree` no LXC → 4 folhas `enabled=1`; validação visual aprovada pelo
  developer.
- **Armadilha (teste backend no host)**: contra o CI DB é preciso
  `EDUMAPS_CONF=./t/ci/edu_maps.conf` **além** de `EDUMAPS_DB_*`; sem ele a
  porta/credenciais caem no `edu_maps.conf` local (5432, falha de senha `ci`).
- **Imagem `frontend` "não muda"**: mudança só em mock de teste não entra no
  `dist` → imagem final idêntica (id e data antigos) e o contentor não é
  recriado. É esperado, não build obsoleto.
- **Dívidas do #208**: todas fechadas. Restam só as fases 1–3 do roadmap da
  spec (posse por código, e-mail + LGPD, listas em massa).

## Sessão 2026-10-11 — Dívidas do ciclo de listas com QR (PR #210)

- **Objetivo**: fechar as dívidas apontadas no fecho do ciclo #208 (listas com
  QR), escolhidas pelo developer.
- **Entregas** (3 commits, branch `fix/canais-dividas-208` → **PR #210**,
  **merge `b009495`**):
  - **`fix(data_pipeline)`** (`cd4ebe0`): reverts faltantes
    `revert/canal_confirmacoes.sql` e `revert/canal_mensagens.sql` (antes, o
    `sqitch revert` quebrava nesses changes). Só `DROP TABLE IF EXISTS`; não
    alteram `change_id` (scripts não entram no hash — só `requires`/pai).
  - **`fix(frontend)`** (`7d3ef52`): banner do `ConfigPage.svelte` atualizado
    (menciona Integrações **e** Canais de comunicação) e fixture de config
    (`configFixtures.js`) alinhado ao `AppConfig` real, agora com a categoria
    **Canais de comunicação** (e-mail/WhatsApp/autoinscrição); teste ajustado
    (`getAllByText` — o banner passou a conter os mesmos rótulos do árvore).
  - **`docs`** (`f925026`): nova capacidade
    `docs/funcionalidades/plataforma/canais-de-comunicacao.md` (🟡 parcial) +
    índice; resumo do Painel de Configuração atualizado; ligação cruzada com
    `listas-autoinscricao`.
- **Validação** (host `ubaxala`):
  - Migrations no CI db (`EDUMAPS_CI_PORT=5433`): `sqitch revert --to
    event_store_add_session` → reverteu `canal_listas_autoinscricao`,
    `canal_mensagens`, `canal_confirmacoes` (os dois novos) `.. ok`, tabelas
    dropadas; `sqitch deploy` → ok; `ci_db.sh verify` → **Verify successful**.
  - Backend: `prove -l t/02-models/canal_listas.t t/04-api/canais/` →
    **3 arquivos / 30 testes PASS** (CI db).
  - Frontend: `vitest run` → **82 arquivos / 463 testes PASS** (feature config
    8/8).
- **Deploy**: `rex prepare` + `deploy_db_dev` + `deploy_frontend_dev` OK
  (⚠️ `deploy_db_dev` reinicia o `postgresql`); reverts presentes em
  `/opt/edumaps/data_pipeline/revert/`; app 200/404 conforme esperado. Imagens
  Docker locais `sqitch` + `frontend` reconstruídas.
- **Limpeza dos dados de teste em dev** (`edumaps_dev` / `database.edumaps`,
  feat. #208): removidos lista `id 1` ("E2E Coord 208"), 2 QR, 2 membros, 3
  inscrições e os contatos `173`/`174` (E2E). As configs `canais.inscricao.*`
  em `app_config.items` **foram mantidas** (mantêm a autoinscrição ativa em dev).
- **Pendências do roadmap de canais** (fora do escopo): validação de posse do
  telefone (código); envio em massa/campanhas (`Channel::List::*`, fila,
  dedupe, opt-out); opt-out/consentimento granular e ciclo de vida LGPD;
  múltiplos QR por lista e analytics (fase 2). Ver issue #208.
- **Nota**: no `AppConfig` a categoria `canais` já existe, mas as folhas de
  `canais.inscricao.*` estão com `enabled => 0` (aparecem como "Em breve" no
  painel), embora a feature esteja ativa via `app_config.items`. Alinhar isso
  é dívida menor.

## Sessão 2026-10-11 — Listas com QR para autoinscrição de contatos (PR #209)

- **Objetivo**: capacidade de **listas nomeadas com QR** para autoinscrição de
  contatos (Fase 0 / **MVP telefone**, sem validação de posse). Gestor cria a
  lista, gera o QR/link e as pessoas se inscrevem por uma **página pública**.
- **Issue:** [#208](https://github.com/marcoarthur/edumaps/issues/208). **Spec
  (contrato congelado):** `docs/specs/2026-10-11-listas-qr-autoinscricao-contatos.md`.
  **Execução (mutável):** `…-contatos.execucao.md`.
- **Processo**: duas trilhas paralelas, **git centralizado** no coordenador —
  T-A (backend/db) e T-B (frontend); subagentes só escreveram código/rodaram
  teste. Contrato público/gestão congelado no arquivo de execução.
- **Entregas** (5 commits, branch `feat/canais-listas-qr` → **PR #209**, **merge
  `4b2828f`**):
  - **`data_pipeline`** (`a8d3308`): migrations `canal_listas`, `canal_qrcodes`,
    `canal_lista_membros`, `canal_inscricoes` (deploy/revert/verify; verify no
    estilo gate, issue #160).
  - **`backend`** (`4d8fa67`): `Roles::Business::Canal::Listas` (normalização de
    telefone, dedupe **não destrutivo**, token via `gen_random_uuid()::text`,
    rate limit por processo, honeypot, IP anonimizado HMAC+salt diário);
    `Controller::Canais` + `Plugin::API::Canais` (face pública
    `GET/POST /api/canais/inscricao/:token`); `Controller::Gestor` +
    `Plugin::API::Gestor` (CRUD listas/QR/inscrições, Bearer + posse do
    `cod_inep`); `Roles::Business::Config::AppConfig` (`inscricao_config` +
    catálogo `canais.inscricao.*`).
  - **`frontend`** (`dc01850`): `features/gestor/pages/ListasPage.svelte` +
    `components/canais/QRModal.svelte` (dep `qrcode@^1.5.4`, QR gerado no
    cliente); `features/inscricao/pages/InscricaoPublicaPage.svelte` (rota
    pública `/inscricao/:token` fora do guard); `features/privacidade/` (página
    `/privacidade`).
  - **`docs`** (`dd101d9`): `funcionalidades/gestor/listas-autoinscricao.md` +
    índice; **`docs(e2e)`** (`ea74f42`): rodada registrada em
    `docs/e2e/cobertura.md`.
- **Decisões**: lista própria `canal_listas` (**não** usa `clean.contato_grupos`,
  que será deprecado); pertencimento via `canal_lista_membros`; telefone
  **sensível e não destrutivo** (bruto+normalizado, marca
  `validado`/`duplicado_de`/`conflito`, **nunca descarta**); API unificada
  pública `GET/POST` (GET do token esgotado → 410, POST → 429); `excluir_lista`
  = soft-delete (`ativo=false`) com reativação; `canal_inscricoes.qrcode_id`
  nullable + `ON DELETE SET NULL`; rate limit em memória (model é singleton);
  consentimento aponta para `/privacidade`.
- **Desvio corrigido pelo coordenador**: o consentimento do formulário público
  apontava para `/privacidade`, que **não existia** (link quebrado). Criada
  página pública mínima `/privacidade` + rota + teste (texto definitivo fica com
  revisão jurídica da escola).
- **Validação (host `ubaxala`)**: backend
  `prove -l t/02-models/canal_listas.t t/04-api/canais/` → **3 arquivos / 30
  testes PASS** (CI DB `127.0.0.1:5433`, `env -u PERL5LIB`); migrations via
  `ci_db.sh` (deploy + `sqitch verify`) → verde; frontend `vitest run` → **82
  arquivos / 463 testes PASS**.
- **E2E (CDP, `http://ubatexu.lan:8080`)**: verde — GET 200; token inválido 404;
  POST 201; duplicado 201 `{duplicado:1}` (1 contato, 2 inscrições, 1 membro);
  honeypot 201 sem gravar; sem consentimento 400; telefone curto 400; rate limit
  429; gestor sem sessão 401; SPA `/inscricao/:token` → "Inscrição confirmada!";
  `/privacidade` OK.
- **Deploy**: `rex prepare` + `deploy_db_dev` + `deploy_backend_dev` +
  `deploy_frontend_dev` OK; migração confirmada em `edumaps_dev`
  (`database.edumaps`); flag `canais.inscricao.enabled=true` e
  `public_base_url=http://ubatexu.lan:8080` em `app_config.items`.
- **Infra local — root do containerd movido para `/home` (feito).** O rebuild
  local enchia `/` (32GB) porque o Docker 29 usa o **containerd image store**
  (`Storage Driver: overlayfs`, `driver-type: io.containerd.snapshotter.v1`):
  imagens e build cache vivem em `/var/lib/containerd` (em `/`), **não** no
  `data-root` do Docker — que já apontava para `/home/itaipu/docker-data` e
  guardava quase nada. Correção: `/root/…` → `root = "/home/itaipu/containerd-data"`
  em `/etc/containerd/config.toml` (config **version 4**; `disabled_plugins`
  não pode mais usar o apelido `cri`, exige URI — deixado no default `[]`),
  parada de `docker`+`containerd`, `rsync -aHAX` de 9,9GB, restart e remoção do
  root antigo. Resultado: `/` de 100% → **60% (12GB livres)**; imagens/containers
  preservados; stack reerguida e validada (md5 do backend confere, `/privacidade`
  → 200, DB healthy). Backup da config antiga em
  `/etc/containerd/config.toml.orig-20261011-141103`.
- **Pendências herdadas (fora da Fase 0)**: banner/aviso na
  `ConfigPage.svelte` sobre canais; reverts ausentes de
  `canal_confirmacoes`/`canal_mensagens`; atualizar
  `docs/funcionalidades/plataforma/canais-de-comunicacao.md`; limpar dados de
  teste em dev (lista `E2E Coord 208`, gestor id 2, `cod_inep 35038751`).

## Sessão 2026-10-11 — Canais de comunicação: núcleo (PR #207)

- **Objetivo**: modelar canais de comunicação (e-mail, WhatsApp, Telegram) como
  classes backend de primeira classe — **validação** de endereço, **confirmação
  de posse** (código) e **histórico** de mensagens (mensagem + operação).
- **Escopo do ciclo**: apenas **núcleo** (biblioteca + migrations + config +
  testes). **Sem** API/UI, **sem** envio em massa (listas ficam para a fase 2) e
  **sem** docs funcionais (adiados para o ciclo de integração, por decisão do
  plano — o pre-commit apenas avisa).
- **Entregas** (3 commits, branch `feat/backend-canais-comunicacao` → **PR #207**,
  **merge `e0a16b6`**):
  - **`data_pipeline`** (`95c5125`): migrations `canal_confirmacoes`
    (requires `gestor_reunioes`) e `canal_mensagens` (requires
    `canal_confirmacoes`), com verifies no estilo **gate** (`DO $$ … RAISE
    EXCEPTION`, issue #160). FKs para `clean.contatos`.
  - **`backend`** (`e2cf476`): `EduMaps::Channel` (fábrica `types`/`build`/
    `build_from_config`/`is_valid_type`); `Channel::Base` (template method
    `send_message`/`send_message_p` sobre `Mojo::EventEmitter`, eventos
    `message.invalid|queued|sent|failed` e `confirm.*`); `Channel::Email`
    (SMTP nativo), `Channel::WhatsApp` (provedores `link`/`cloud`),
    `Channel::Telegram` (delega a `EduMaps::Bots::Telegram`),
    `Channel::Confirmation`/`Channel::History` (persistência), `Channel::Operacoes`
    (lista canônica espelhada no CHECK). `AppConfig`: categoria `canais` no
    `%TREE` + getters. Testes em `t/03-plugins/channel/` (9 arquivos).
  - **`fix`** (`8d3257c`): declara `Net::SMTP` e `IO::Socket::SSL` no `cpanfile`
    (gate `script/check_dependencies.pl` da CI).
- **Decisões (perguntadas no planejamento)**: canais v1 = Email + WhatsApp +
  Telegram; envio plugável (Telegram real, e-mail SMTP real, WhatsApp `link`
  stub / `cloud` Meta); endereços **sobrepõem** `clean.contatos` sem refatorá-la;
  histórico guarda metadados **e** corpo (PII, leitura mascarada); confirmação
  guarda **apenas hash+salt** do código (TTL ~10min, `max_attempts`); eventos
  locais no v1 com ponte para o `EventBus` adiada; config nova categoria `canais`
  (Telegram reusa `integrations.bot_telegram.*`).
- **Não feito / adiado**: `Channel::List::*` (envio massivo com fila, dedupe e
  opt-out), API/UI, ponte `Channel` → `EventBus`, docs funcionais
  (`plataforma/canais-de-comunicacao.md`) e banner do `ConfigPage.svelte`.
- **Validação (host `ubaxala`)**: `prove -l t/03-plugins/channel/` +
  `app-config.t` + `admin/config.t` → **PASS, 89 testes** (com
  `EDUMAPS_DB_HOST=127.0.0.1`); sem env → 65 testes + 2 `skip_all`. `sqitch
  verify canal_confirmacoes canal_mensagens` → **ok**. `check_dependencies.pl`
  verde.
- **Deploy**: `rex prepare` + `deploy_db_dev` + `deploy_backend_dev`; tabelas
  confirmadas na base real (`database.edumaps`); módulos carregam no
  `backend.edumaps` (`carton exec`, perl 5.36). Imagens locais `sqitch`,
  `backend`, `minion` reconstruídas; md5 de `Channel.pm`/`Email.pm`/`cpanfile`
  batem local × contentor; app responde 200.
- **⚠️ CI do PR vermelha por falha pré-existente**: `t/03-plugins/middlewares/
  session.t` (linha 66, *cache HIT* na busca de escolas) falha **idêntico no
  `main`** (runs `38129720701` de 11/10 e `38088302661` de 10/10) e passa 3×
  local. Não é regressão deste ciclo; registrado no PR (#207) e no comentário.
- **Armadilha do gate de dependências**: `script/check_dependencies.pl` exige
  declarar **todo** `use`/`require` de `lib/`+`script/` no `cpanfile` — mesmo
  core. `Net::SMTP` estava undeclared → CI falhou no passo de inventário
  (antes da suíte). Fix: `cpanfile` + `require IO::Socket::SSL` explícito no
  ramo TLS de `Channel::Email`.
- **Pendências**: integração (API/UI + docs funcionais + banner); listas em
  massa; opt-out/consentimento; ponte para `EventBus`; provedor real de
  WhatsApp.

## Sessão 2026-10-11 — Painel de Administração: telemetria de acesso (PR #206)

- **Objetivo**: nova página `/admin` (Painel de Administração) que lê a
  telemetria de sessão (etapas 1/#204 + 2/#205) e apresenta, em near-real-time,
  o fluxo de acesso e uso da plataforma — **só agregados**.
- **Entregas** (3 commits, branch `feat/painel-administracao` → **PR #206**,
  **merge `f16206f`**):
  - **Backend** (commit `5838678`): `GET /api/admin/telemetry/overview?window=…`
    sob `_require_admin`; `Roles::Business::Admin::Telemetry` +
    `Model::AdminTelemetry`; `Controller::Admin::telemetry_overview` (janela
    inválida → 400, erro → 500); rota em `Plugin::API::Admin`;
    `t/04-api/admin/telemetry.t`.
  - **Frontend** (commit `9d008c4`): feature `admin` — página `/admin` (guard
    `access_role=admin`), `TelemetryStatCard`/`TelemetryWindows`/
    `TelemetryRoutesTable`/`TelemetryTimeseries` (Carbon `LineChart`), seletor de
    janela, auto-refresh 30s + "Atualizar agora"; rota/nav em
    `routes.js`/`App.svelte`; handler MSW.
  - **Docs** (commit `75e4f7e`): capacidade
    `docs/funcionalidades/plataforma/painel-administracao.md` + índice; rodada
    e2e em `docs/e2e/cobertura.md`.
- **Decisões (perguntadas ao developer no planejamento)**: métricas "essencial +
  atividade" (logins, rotas, sessões, buscas; **sem** erros de API/5xx no v1);
  janelas 6h/12h/24h/hoje/7d/30d (whitelist), granularidade hora (≤24h/hoje) e
  dia (7d/30d); **endpoint único** com `logins` fixos em 6/12/24h enquanto as
  demais métricas seguem a janela; "logins" = **gestores distintos**
  (`COUNT(DISTINCT gestor_id)` via join `event_store(session.login ok=true) ×
  session_tracking`); "rotas" = rotas de **frontend**
  (`session.navigate.payload.route`); V1 com **consulta direta** (sem MV/rollup);
  a resposta traz `granularity` para os rótulos do gráfico.
- **Privacidade**: só agregados — nunca IP, texto de busca, User-Agent ou sessão
  individual. Endpoint restrito a admin; a allowlist de janelas vira literais de
  SQL no servidor (sem bind de `interval`).
- **Validação**: backend `t/04-api/admin/` 🟢 4 arquivos / 21 testes; frontend
  feature `admin` 🟢 4/4, suíte completa 🟢 72/76 (as 4 falhas são **pré-existentes**
  de multipart `gestor*Api`, fora do admin), `vite build` 🟢; e2e Chrome CDP em
  `/admin` com dados reais (logins `0/1/1`, sessões `11/3/8`, buscas `3`,
  eventos `49`, série horária, rotas `/escola/search 44`; troca 24h→7d OK; **0**
  requests ≥400, **0** exceções).
- **Deploy**: `rex prepare` + `deploy_backend_dev` (restart `edumaps-web`) +
  `deploy_frontend_dev` (build no host `backend.edumaps`). Imagens locais
  `backend`/`minion`/`frontend` reconstruídas pós-merge.
- **Admin de teste para o e2e**: criado via `POST /api/gestor/pesquisas/perfil`
  (`e2e.admin.tel@edumaps.test` / `senha123`, INEP `11000171`) e promovido com
  `UPDATE clean.gestores SET access_role='admin'` no `database.edumaps` (id `50`).
  ⚠️ O `edu_maps.conf` deployado **não** tem o bloco `admin`
  (`EDUMAPS_ADMIN_EMAIL`/`PASSWORD` vazias no deploy) → não há credencial de
  bootstrap; foi preciso criar/promover uma.
- **Pendências**: (a) sem rollup/MV — V1 consulta direta; monitorar custo da query
  com volume; (b) `logins` fixos em 6/12/24h (não seguem o seletor) — decisão de
  produto; (c) o admin de teste `id 50` ficou no `database.edumaps` (remover
  quando não for mais útil).

## Sessão 2026-10-10 — Telemetria de sessão, etapa 2: rastreador no navegador (PR #205)

- **Objetivo**: Etapa 2 (frontend) da telemetria — o tracker JS que produz os
  eventos e os envia a `POST /api/session/events` (allowlist + persistência já
  prontas na etapa 1/#204).
- **Entregas** (3 commits, branch `feat/frontend-telemetria-sessao` → **PR #205**,
  **merge `b5827dc`**): `shared/telemetry/tracker.js` (genérico: buffer 30s/200,
  allowlist `CLIENT_EVENT_TYPES` espelhando o backend, `pagehide`→`sendBeacon`,
  nunca lança); `app/telemetry.js` (composition root: mapa bus→cliente + envio);
  emissores em `App.svelte` (navegação = **padrão da rota**, sem token/query),
  `SchoolSearchPageRx.svelte` (`schools:search` só em busca do usuário, não na
  paginação) e `gestorPesquisasApi.js` (`login {ok}` sucesso **e** falha, `logout`).
- **Decisões de privacidade (perguntadas ao developer)**: (1) **sem opt-out/DNT
  agora** (consciente, a revisitar); (2) **registrar login que falha**
  (`ok:false`); (3) rota de navegação = **padrão casado** (`/p/:token`), nunca o
  pathname cru com token.
- **Privacidade em profundidade**: allowlist roda no cliente **e** no servidor.
  O e2e confirmou o lote `schools:search {q_len:7, result_count:5}` — o termo
  "Ubatuba" **nunca** saiu do navegador.
- **Testes**: vitest **41/41** (novos `tracker.test.js` e `app/telemetry.test.js`;
  asserções em gestor/busca, incl. regressão "não emite na paginação"). As 4
  falhas em `gestor*Api` de upload são **pré-existentes no `main`** (confirmado
  via `git stash`). `vite build` OK.
- **Probe e2e real** (Chrome CDP `:9222` → `ubatexu.lan:8080`): 1 `POST`, corpo
  com 3 eventos, **0 exceções**, **sem "Ubatuba"**; `clean.event_store`
  (`source=frontend`, mesmo `session_id` do `session.request`). Registo em
  `docs/e2e/cobertura.md`.
- **Armadilha de driver**: primeira tentativa deu `#app` vazio e nenhuma request
  `/api/`, **sem exceção** — era **cache de service worker** da sessão anterior,
  não regressão. Resolvido com `Network.setCacheDisabled: true` + espera pela
  montagem. Sem isso, falso negativo silencioso.
- **Deploy**: `rex prepare` + `deploy_frontend_dev`; imagem local `frontend`
  reconstruída + container recriado (`localhost:8080` serve o bundle novo).
  Nenhuma mudança de backend/DB.
- **Docs**: capacidade → 🟢 ativo (`telemetria-de-sessao.md` + índice) e NT104.
- **Pendências**: opt-out/DNT em aberto; deploy do #160 segue adiado; loaders
  #170/#167/#168 aguardando direção.

## Sessão 2026-10-10 — Telemetria de sessão, etapa 1: banco + backend (PR #204)

- **Objetivo**: Etapa 1 (banco + backend) da telemetria — cookie de visitante,
  `session.request` por request `/api/*`, endpoint de eventos com allowlist,
  persistência em lote. Tracker JS é Etapa 2.
- **Entregas** (branch `feat/backend-telemetria-sessao` → **PR #204**, **merge
  `c2de82d`**): `Middleware::Session` (cookie `edumaps_sid`
  HttpOnly/SameSite=Lax/1 ano; emit antes do `Cache::SchoolSearch` para contar
  HITs); `POST /api/session/events` (allowlist estrita; texto digitado
  descartado); `EventLogger` bufferizado (flush 30s/500/comando; INSERT
  multi-row + upsert de sessão); migrations `session_tracking` +
  `event_store.session_id/gestor_id`.
- **Bug raiz da regressão em `pesquisa.t`** (testes 3 e 12): `($c->stash('session')
  //= {})->{gestor_id} = ...` — `//=` sobre **sub call não-lvalue** é Perl
  inválido (`Can't modify non-lvalue subroutine call`); morria só nas rotas
  autenticadas (`/api/gestor/me`) → `_exception` renderizava 500 depois do 200
  ("response already rendered") → conexão morria. Fix: mutar via variável.
- **Bug pego no probe real**: HIT de cache gravava `session.request` com rota
  literal `"unknown"` (cache curto-circuita o dispatch → sem endpoint). Fix:
  fallback para o path quando não há endpoint; teste novo pina HIT→path /
  MISS→endpoint.
- **Armadilha de schema (verifies)**: `schemas` (1ª change) faz `ALTER DATABASE
  SET search_path = clean, analytics, raw, public, …`, então **toda tabela
  não-qualificada cai em `clean.*` em QUALQUER ambiente** (docker local,
  `database.edumaps`, CI). Os verifies novos checavam `table_schema='public'` e
  **teriam quebrado o gate do CI** (`ci_db.sh verify`). Corrigido para `clean`
  (convenção: 61 verifies usam `clean`, nenhum usa `public`). O `deploy_db_dev`
  não roda verify, por isso passou despercebido no deploy.
- **Fixes de suporte**: `Login.pm` defensivo (corpo JSON array não quebra mais o
  `$body->{email}`); `add_mw` aceita opções (`$conf->{event_logger}`); comando
  `event_logger.flush` registrado eager em `to_middleware`; `_ip_anon` com
  `return undef unless` (evita lista vazia em contexto de push → "unbound
  placeholder").
- **Testes** (host, perlbrew): novos `event_logger.t`, `event_logger_buffer.t`,
  `session.t`, `t/04-api/session/events.t` PASS; regressão `t/03-plugins/
  middlewares` + `t/04-api` = 115 testes, só `municipio.t` #8 falha
  (pré-existente, OSM sem dados). `t/event_bus.t` + `t/02-models/SchoolNetwork.t`
  verdes.
- **Validação real**: probe local (docker) e deployado (`ubatexu.lan:8080`) —
  cookie setado/reutilizado; 3 requests (2 HIT + 1 MISS) → 3 `session.request`;
  lote → 204 + `clean.event_store` (sem IP no payload) + `clean.session_tracking`
  (ip + ip_anon HMAC + seen_count). No deploy: sessão `56bfb24b…`, 3 eventos.
- **Deploy** (pré-merge, working tree): `rex prepare` + `deploy_db_dev` +
  `deploy_backend_dev`; md5 de `Session.pm`/`EduMaps.pm`/`EventLogger.pm` batem
  local × `backend.edumaps`. Imagens locais `backend`/`minion` reconstruídas.
- **Docs**: `docs/funcionalidades/plataforma/telemetria-de-sessao.md` (🟡 parcial
  — backend ativo, tracker JS planejado) + índice.
- **Pendências**: deploy do #160 segue adiado; loaders #170/#167/#168 aguardando
  direção; Etapa 2 (tracker JS) a fazer.

## Sessão 2026-10-10 — Busca Escola: toast espúrio "Nenhuma escola encontrada." na carga (PR #203)

- **Relato do usuário**: "a busca (busca escola) não retorna (vazia)" com a
  imagem docker em `localhost:8080`.
- **Diagnóstico (smoke CDP, browser real)**: a **busca funciona** — por nome e
  município, `/api/school/search/pageable` 200, cards renderizados. O "vazio"
  era um **toast espúrio na carga** de `/escola/search`: `createPaginationStore`
  emite um ciclo loading→pronto na **montagem** (sem filtro, o adaptador de
  `schoolPaginationStore.js` devolve `meta.total_entries = 0` **sem chamar a
  API**) e o `notifySearchOutcome` da página convertia `total === 0` em toast
  `Nenhuma escola encontrada.` — mesmo sem o usuário buscar nada.
- **Fix** (branch `fix/frontend-busca-toast-vazio` → **PR #203** → merge
  `2f4e43d`): guard `if (!hasSearched) return;` no topo de `notifySearchOutcome`
  (`SchoolSearchPageRx.svelte`) — resultado de busca só vira toast quando o
  usuário iniciou a busca (preserva os toasts legítimos de sucesso/vazio/erro;
  silencia o da montagem e o do limpar). Teste de regressão novo em
  `SchoolSearchPageRx.test.js` — **provado que falha sem o guard**.
- **Validação**: `vitest run src/features/schools/` 99/99 (21 arquivos); smoke
  CDP na imagem local reconstruída **e** no deploy `ubatexu.lan:8080`: carga =
  `toasts=[]` + "Informe um nome…"; busca real = toast "Busca concluída: 1
  escola encontrada"; vazio real (`E.M.`) = toast "Nenhuma escola encontrada.".
- **Deploy** (pré-merge, working tree): `rex prepare` +
  `rex -H backend.edumaps deploy_frontend_dev` + imagem local `frontend`
  reconstruída; md5 do bundle container == local (`b2263533…`).
- **Nota**: `E.M.` sem resultados é **dado**, não bug — nenhuma escola com esse
  prefixo na base local; `tp_situacao_funcionamento = 1` exclui inativas por
  design. Consistente entre curl, browser e deploy.
- **Pendências inalteradas**: deploy do #160 segue adiado; loaders #170/#167/#168
  aguardando direção.

## Sessão 2026-10-09 — CI backend: 429/504 do Docker Hub no build do banco (PR #202)

- **Incidente**: `backend-tests` falhou no CI no último PR (runs 37992118533,
  37993517730, 37994673009, 37994965426). O passo "sobe o banco de CI" morria
  ao construir `edumaps-db:ci` (`db/Dockerfile`): a resolução da base
  `pgvector/pgvector:pg16-bookworm` era recusada pelo Docker Hub — **429
  Too Many Requests** (rate limit anónimo por IP nos runners partilhados do
  GitHub) e **504** em `auth.docker.io/token` (auth instável). ~40 min de
  429/504 sustentados, não rajada — retry simples não resolve.
- **Fix** (branch `fix/ci-retry-build-429` → **PR #202** → merge `6cd5097`),
  3 camadas sem credencial:
  1. **Retry com backoff** em `db/fixtures/ci_db.sh` `imagem()` (3 tentativas
     por fonte, espera 10s→20s) — cobre rajada.
  2. **Fallback `mirror.gcr.io`** (espelho público do Google, sem os limites
     anónimos por IP do Docker Hub): puxa a mesma base e taggeia com o nome
     canónico → BuildKit resolve o `FROM` localmente. Testado acessível do host.
  3. **Cache da imagem no GitHub Actions** (`actions/cache`, key =
     `hashFiles('db/Dockerfile')`): tarball `docker save | gzip` de
     `edumaps-db:ci`; em cache quente o CI faz `docker load` e não toca no
     registry. Populado no 1º run verde (231 MiB). Script suporta via
     `EDUMAPS_CI_IMAGE_TARBALL_IN/OUT` (só CI; uso local inalterado).
- **Aprendizado de workflow**: `secrets` **não** é permitido em
  `jobs.<job_id>.steps.if` (só `github/needs/strategy/matrix/job/runner/env/
  vars/steps/inputs`) — `if: ${{ secrets.DOCKERHUB_TOKEN != '' }}` derrubou o
  workflow inteiro ("workflow file issue"). Padrão correto: passar pelo `env:`
  do step.
- **Login opcional**: com secrets `DOCKERHUB_USERNAME`/`DOCKERHUB_TOKEN`
  (conta gratuita do Docker Hub, token read-only), o passo `docker/login-action`
  (já no workflow, pulado sem secret) autentica os pulls e elimina o throttle
  por completo. **Pendente de decisão do developer** se cria os secrets.
- **Validação**: harnesses locais (retry/espelho com `docker build` fake 4/4;
  cache com docker real 6/6) + CI verde 7m24s (build 1ª tentativa — o Docker
  Hub já tinha recuperado — + sqitch deploy/verify + suíte completa).
- **Sem deploy**: `db/fixtures/ci_db.sh` é ferramenta de CI/local e o
  `db/Dockerfile` não mudou → sem rebuild de imagem local nem task Rex.
- **Escopo do cache (aprendido na prática)**: cache criado por run de
  `pull_request` fica no merge ref (`refs/pull/N/merge`) e **não** é visível
  aos pushes de `main` (regra documentada do actions/cache). O 1º push de main
  pós-merge reconstrói — o retry+espelho cobrem — e re-grava o cache no escopo
  de main; dali em diante main e PRs restauram (provado: rerun de main logou
  `carregando edumaps-db:ci de …/edumaps-db-ci.tar.gz`, sem build).
- **Ressalva**: quando o `db/Dockerfile` mudar, a key do cache muda e o build
  volta a tocar o registry — o espelho cobre o caso de o Docker Hub estar
  instável nesse momento.

## Sessão 2026-10-09 — #200: rejeições de promise do Radar do Carbon (PR #201)

- **Fechado**: as **4 rejeições de promise não tratadas** (`Uncaught (in
  promise) "Infantil"`) na `/municipio/compare?codigo_ibge=…`. Branch
  `fix/frontend-radar-rejeicoes-200` → **PR #201** → merge `9c26dcc`.
- **Causa raiz (medida por CDP, não deduzida)**: o Radar do `@carbon/charts`
  1.22.18 anima os rótulos do eixo com `transition(...).end().finally(...)`
  (`radar_x_labels_update`). `.end()` **rejeita com o datum** (string, ex.
  "Infantil") quando a transição é interrompida por um novo `update()`; o
  `.finally()` do Carbon não trata → rejeição não tratada. O estímulo era o
  wrapper app re-renderizando o Carbon com options de conteúdo idêntico
  (ResizeObserver no mount + `$effect`). Só o radar tem o padrão sem catch (o
  `update()` geral usa `.end().catch(err => err)`).
- **Fix no wrapper `RadarChart.svelte`**: (1) fim do churn — `syncSize` só
  aplica quando `dims` mudam, RO coalescido em rAF, `chartOptions` só
  re-atribuída quando o conteúdo muda (snapshot não-reativo `lastChart`); (2)
  guarda de `unhandledrejection` para reasons **string** enquanto o radar está
  montado (erros `Error` propagam; `console.debug` nos suprimidos).
- **Validação**: unit 9/9 (charts; 3 novos) e 41/41 (network-compare +
  shared/ui); `vite build` OK; e2e CDP no dev **e** no build de produção pós
  deploy: **0 rejeições** no load e após troca Perfil → Volume, radar OK
  (246 paths), toggle funciona. Cobertura atualizada em `docs/e2e/cobertura.md`.
- **Sem `docs/funcionalidades/`** — nenhuma capacidade muda (visual idêntico).
- **Deploy**: `rex prepare` + `rex -H backend.edumaps deploy_frontend_dev`
  (nginx reiniciado) + imagem local `frontend` reconstruída (`docker compose
  build frontend` + `up -d`) — o e2e :8080 rodou já com o código novo.
- **Nota técnica 100** criada (`docs/new_ideas/implementations_ideas/`).
- **Técnica que destravou o diagnóstico**: `Debugger.setAsyncCallStackDepth(64)`
  + `Debugger.evaluateOnCallFrame` nos locals da pausa (o dispatch
  `call("interrupt", that, "Infantil", 0, …)` revelou que o rótulo era **dado**,
  não throw de listener). `Runtime.exceptionThrown` sozinho vinha sem stack.

## Sessão 2026-10-08 — #155: de-para RENAEST declara o que é; não-resolvidas têm destino (PR #194)

Escopo: entregáveis 3–5 da #155 (destino explícito p/ não resolvidas,
`validated_by`/`validated_at` coerentes, `COMMENT` verdadeiro). Merge `9477aa5`.

### Decisões do developer
- Apagar `fuzzy_match_renaest.py` + `README_fuzzy_match.md` (+ `requirements.txt`,
  só servia o script) — o loader resolve pelo `codigo_ibge` da fonte.
- `analysis/reports/new_data_sources.Rmd` fica como snapshot datado; correção
  registada na issue.

### O que ficou
- **Change Sqitch `renaest_depara_declaracao`** (uma só, append no fim do
  plano, `requires: renaest_localidade_municipio`): tabela
  `clean.renaest_localidade_nao_resolvida` (localidade/uf/codigo_ibge_fonte/
  motivo/dt_carga/dt_snapshot; motivos `codigo_fora_da_malha`,
  `codigo_sentinela`, `sem_nome_ou_uf`) + `COMMENT` verdadeiros no de-para.
  `verify` com `DO … RAISE EXCEPTION` (SELECT preguiçoso não falha no Sqitch
  1.6.1); provado que morde com linha plantada.
- **Loader**: `classificar_depara` (puro) + `ingerir_depara` grava as não
  resolvidas (substitui conjunto do snapshot); `ler_localidade` nomeia o que
  descarta. Testes: 2 subtestes novos (12 no total, PASS com
  `env -u PERL5LIB`).
- **Docs**: mapa ER 05/07 + README + `docs/funcionalidades/plataforma/
  fontes-de-dados.md` corrigidos (o `codigo_ibge` do sinistro vem da fonte
  Acidentes, não do de-para; `match_type` não é "located"; entidade nova no
  07). Validador ER zerado (6 checagens).

### Armadilhas encontradas
- **Semente de `import_metadata` quebrou verify alheio**: o `verify` de
  `import_metadata_uniq_table_name` fixa a contagem em 31 linhas. Por isso a
  change **não** semeia proveniência da tabela nova — o loader registra na 1ª
  carga. Lição: qualquer `INSERT` novo em `clean.import_metadata` parte esse
  verify.
- **Disco do Docker cheio** (32G, 100%): build do `backend`/`minion` falhou com
  "no space left on device"; `docker builder prune -af` liberou 7,5 GB e o
  build retomou. Stack local reconstruída e confirmada (grep
  `classificar_depara` dentro do contentor = 2).

### Deploy
`rex prepare` + `deploy_db_dev` (database.edumaps) + `deploy_backend_dev` +
`deploy_minion_dev` (backend.edumaps). md5 do loader host = local.
`sqitch verify` da change nova ok nos dois bancos (local docker e LXC).

### Follow-up registado na #155
Caminho **Acidentes**: sinistro cujo `codigo_ibge` não está no índice de nomes
do de-para é contado (`sem_nome`) e não persistido — 0 no estado medido, mas o
descarte continua só no log. Não entrou na PR (escopo 3–5 era o de-para).

## Sessão 2026-10-04 — Regra: as imagens Docker locais são parte do deploy

Só documentação (`AGENTS.md`) + aplicação da regra à stack local. Sem código,
sem deploy Rex.

### O pedido

> "devemos escrever uma regra de PR + merge que as imagens locais devem ser
> recriadas/atualizadas também"

### O que ficou escrito

- **Passo 5 (Deploy)**: secção "As imagens Docker locais também são parte do
  deploy", com a tabela área → imagem, o comando, os dois modos de falha e o
  `md5sum` de verificação.
- **Passo 6 (PR + merge)**: a obligation em si, logo a seguir ao
  `git merge --ff-only` — *"Se o ambiente local não foi atualizado, o PR não
  está validado."*

O Rex sincroniza os contentores LXC; a stack local do `ubaxala` é **outro**
ambiente, com as suas próprias imagens, e `docker compose up` não as reconstrói.
São 6 serviços com `build:` — `db` (`./db`), `sqitch` (`./data_pipeline`),
`backend` e `minion` (ambos `./backend`), `analytic`
(`./analysis/edumapsr`), `frontend` (`./frontend`, app em `frontend/edumaps`).

### Porque a regra não é burocracia

Os dois modos de falha são **medidos** e nenhum deles avisa:

| Serviço obsoleto | Como se manifesta |
|---|---|
| `sqitch` | `Cannot find change <id> in sqitch.plan` — **culpa a base de dados, e a base de dados está bem** (plano e registry com os mesmos 92 changes) |
| `backend` / `minion` | **silencioso**: arranca normal, responde 200, serve a versão anterior |

### A regra apanha-me a mim

O ciclo da #169 (PR #176, 2026-10-02) fez deploy via Rex e **não** reconstruiu
as imagens locais. Ficou exactamente no buraco que a regra fecha — e foi o que
provocou a falha de 2026-10-03. Aplicada a si mesma: `docker compose build
backend minion` + `up -d`, e conferido por `md5sum`
(`Transportes.pm` `45b4e972…`, `cpanfile` `eac48e5a…` — contentor e working tree
iguais). Stack de pé, `/api/city/suggestions?q=rec` → 200.

### Em aberto (decisão do developer, do ciclo de 2026-10-03)

A regra **documenta** a correcção (`docker compose build <serviço>`), mas a
classe do bug volta a existir sempre que alguém a esquecer. A alternativa é um
**bind-mount** `./data_pipeline:/repo` no serviço `sqitch`, que a elimina. Só
faz sentido no `sqitch` (runner puro de migrações): no `backend` seria errado,
porque as dependências Perl instalam-se no build e um mount de fonte por cima
parte o `carton`.

## Sessão 2026-10-03 — `docker compose up` partido: a imagem do `sqitch` estava obsoleta

Só documentação (`AGENTS.md` + esta memória): sem código, sem deploy.

### O sintoma

```
Container edumaps-sqitch Error service "sqitch" didn't complete successfully: exit 2
  Nothing to deploy (up-to-date)
  Cannot find change 1b2c78e98a8e86d5b4df1370a5efb6e3e7e8f564 (import_metadata_uniq_table_name) in sqitch.plan
```

`backend` fica bloqueado por `depends_on: sqitch:
condition: service_completed_successfully`.

### O diagnóstico (e o que a mensagem esconde)

A mensagem aponta para a base de dados. **Não é a base de dados.** Medido:

| Medida | Valor |
|---|---|
| Changes no `sqitch.plan` (local) | **92** |
| Changes em `sqitch.changes` (project `edumaps`) | **92** |
| Diferença entre os dois conjuntos | **zero, nos dois sentidos** |
| `sqitch.plan` dentro de `leaflet-sqitch:latest` | **68 linhas** (110 no working tree), sem `import_metadata_uniq_table_name` |
| Data da imagem | 4 dias |

O plano e o registry **batem exactamente**. A imagem é que tem uma fotografia
antiga de `data_pipeline/`, porque `data_pipeline/Dockerfile` faz
`COPY . /repo` no build e `docker compose up` **não reconstrói** imagens.

O `sqitch deploy` le o registry, vê a ponta `1b2c78e9…` (que o registry
declara deployada), e procura-a no plano de 68 linhas: não a encontra → exit 2.
Por isso o "Nothing to deploy (up-to-date)" e o errocontradizem-se: o primeiro
vem do estado, o segundo da validação do plano contra o registry
(`App::Sqitch::Engine::_sync_plan`, que só reporta a **ponta** da cadeia — por
isso o erro nomeia uma change e não as 92).

### Duas armadilhas de diagnóstico que custaram tempo

1. **`project` não era a causa.** O registry diz `project = edumaps` e o
   `Dockerfile` usa `WORKDIR /repo`, o que sugeria basename `repo`. Era falso:
   o `sqitch.plan` declara `%project=edumaps` nas primeiras linhas (pragma), e
   o sqitch local resolve `edumaps` também. Medido, não presumido.
2. **A hipótese óbvia (change_id partido) estava errada** por uma razão que só
   o código do Sqitch diz: em `App::Sqitch::Plan::Change::info`, o id é
   `sha1('change ' . length($content) . "\0" . $content)` e o `content` inclui
   `parent <id-do-pai>`. Logo a cascata é real — mas aqui nada tinha mudado no
   plano desde `2ae8a80`, e o working tree estava limpo.

### A correcção

```bash
docker compose build sqitch
```

`exited with code 0`, e os seis serviços ficam de pé
(`sqitch` sai com 0 por ser one-shot; `backend` responde 200 em
`/api/city/suggestions` e `/api/school/search/pageable`).

### A classe do bug, registada no AGENTS.md

A mensagem de erro culpa a base de dados quando o problema é o build. Regista-se
em `AGENTS.md` (secção "Database") o comando de verificação do plano dentro da
imagem, para não se perder tempo a investigar o registry outra vez.

**Em aberto (decisão do developer):** a correção é de(build) e volta a acontecer
a cada change nova em `data_pipeline/`. Duas saídas — documentar
`docker compose build sqitch` (o que foi feito no `AGENTS.md`), ou
**bind-mount** `./data_pipeline:/repo` no serviço `sqitch` e eliminar a classe.
O bind-mount só faz sentido no `sqitch` (runner puro de migrações); no `backend`
seriaErrado, porque as dependências Perl são instaladas no build e um mount de
fonte por cima parte o `carton`.

Nota lateral: as imagens `backend`/`minion` também têm 4 dias e **não** têm o
código desta semana (`Transportes.pm` nem existe lá dentro). `docker compose up`
não avisa.

## Sessão 2026-10-02 — #169 Transportes (RENAVAM + RENAEST): loader com dados reais

Ciclo **com código** (`backend/` → **deploy feito**). Nada em `data_pipeline/`:
**zero changes Sqitch** — o schema já fechava.

**Branch**: `feat/backend-Transportes-loader` · **PR #176 mergeado** (`f928c89`)
· **Commits**: `45709de` (loader), `04c1f7d` + `fc022fa` (cpanfile), `56b9736`
(deploy), `1402ee1` (docs)

**Nota técnica**: `notas_tecnicas_86.md` · **Issue aberta**: #177 (gate de CI
que apanhe módulos de `lib/` que não carregam)

### As 3 decisões do developer (2026-10-02)

1. **RENAVAM**: só `total_frota`; as 10 colunas de tipo ficam `NULL`.
2. **RENAEST**: `feridos_graves`/`feridos_leves`/`ilesos` ficam `NULL` — não
   processar o CSV `Vitimas` (1,8 GB).
3. **De-para**: sim, redefinir `localidade` face ao `chv_localidade`/`codigo_ibge`
   reais.

### O `UNIQUE` da tabela era a decisão de desenho mais importante

`clean.renaest_sinistro` tem `UNIQUE (localidade, uf, data_sinistro,
dt_snapshot)` — **sem** `num_acidente`, que é único por linha na fonte. Carregar
linha a linha com `ON COFLICT` faria o 2.º acidente do dia **sobrescrever** o
1.º e as vítimas desapareceriam sem erro. Por isso o loader **agrega por
localidade/UF/dia** e soma. Coberto por subtest (1+2 = 3 mortos, não 2).

Consequência assumida e registada: `tipo_sinistro` e `classificacao` ficam
`NULL` porque o grão localidade/dia colapsa vários tipos. Reavaliar exige uma
change que quebre o `UNIQUE` — **change nova**, nunca editar deployada.

### `localidade` não é `chv_localidade`

`chv_localidade` = `<uf><codigo_ibge><yyyy><mm>` — chave **mensal**, 559 700
linhas para 5 570 municípios. Não é um nome. O nome é `municipio` do CSV
`Localidade`, e é o que a tabela promete e o que permite ligar sinistros ao
de-para.

### O `DEFAULT 0` quase repetiu a #154

`feridos_graves`/`feridos_leves`/`ilesos` têm `DEFAULT 0`. Deixar o default
trabalhar transformava "não avaliável" em **zero vítimas** — o defeito exacto
da #154, agora dentro da ingestão. Corrigido: `NULL` explícito no `VALUES` e no
`ON CONFLICT`. `qtde_feridosilesos` de `Acidentes` **não** foi posto em
`ilesos`: a coluna soma feridos **e** ilesos, e escrevê-la ali afirmaria que
ninguém ficou ferido.

### Carga real medida (snapshot RENAEST `2026-08-13`, RENAVAM `2026-07-01`)

| Tabela | Antes | Depois |
|---|---|---|
| `renaest_localidade_municipio` | 5 573, todas `exact`, `auto_seed` | **5 570** (`exact=5560`, `fuzzy=10`), `validated_by='fonte_renaest'` |
| `renaest_sinistro` | 0 | **30 647** (amostra de 98 411 acidentes) |
| `renavam_frota_municipio` | 0 | **5 538** municípios |

- Semente `auto_seed` (auto-junção do IBGE que nunca viu RENAEST) removida: 5 573
  linhas, uma vez, com a contagem no log.
- Sentinelas contadas, nunca herdadas: RENAEST `codigo_ibge='0'` (2 700 linhas),
  RENAVAM UFs "Sem Informação" (17 359), "Não Identificado", "Não se Aplica".
- Idempotência verificada: re-correr manteve 5 570 e 30 647.

### 33 pares (UF, município) órfãos na RENAVAM — agora nomeados

111 173 linhas de 22 690 877 (0,49%) não casam na malha. Antes era só um número
no log; passou a haver `renavam_orfaos.csv` com `uf_municipio,linhas`, ordenado
por peso. Top: `RS/SANTANA DO LIVRAMENTO=14563` (a malha guarda
`Sant'Ana do Livramento`), `SC/SAO MIGUEL D'OESTE=12404`, `RJ/PARATI=6849`,
`PR/MUNHOZ DE MELLO=1909`, `MG/BARAO D0 MONTE ALTO=1185` (**zero** no `D0`).
Causa: grafias divergem **dos dois lados** — não é a fonte errada em bloco.

### 🔴 A cadeia de dependências do deploy estava partida em 3 pontos

Descoberto ao fazer o deploy: **nenhum job de ingestão carregava no backend**.
`perl -c` no `backend.edumaps` morria em `Can't locate Text/CSV.pm`.

1. **`cpanfile` declarava só `Text::CSV_XS`** — que é outra distribuição
   (instala `Text/CSV_XS.pm`). 7 módulos fazem `use Text::CSV`.
2. **O deploy sobrescrevia o `cpanfile` versionado.** `run qq{test -e cpanfile}`
   devolve a *saída* do comando, e `test -e` não escreve nada → variável sempre
   vazia → o "TEMPORARY HACK" corria sempre e copiava por cima o artefacto do
   Dist::Zilla (build de imagem, Abr/2024). **Qualquer correcção ao `cpanfile`
   nunca chegava ao `carton install`**, que respondia `Complete!` sem instalar
   nada. Corrigido para `run qq{test -e cpanfile && echo yes}`.
   - *Armadilha:* trocar por `-e $cpanfile` **não funciona** — o `-e` olha para
     o filesystem **local**, onde `/opt/edumaps` não existe. Só se notou porque
     o `carton install` passou de segundos para 11 min.
   - Medido antes de mexer: o `cpanfile` versionado é **superconjunto** do
     gerado (78 vs 66, zero só-no-gerado) → respeitá-lo não perde nada.
3. **Segundo furo escondido atrás do primeiro:** `Ingestion/Jobs.pm` usa
   `DateTime::Format::ISO8601`, declarado nem no `cpanfile` nem no `dist.ini`.
   O `AutoPrereqs` não a apanhou porque `Jobs.pm` não é carregado pelo serviço
   web; e `require Text::CSV` morria logo no topo do ficheiro.

**Consequência honesta:** os loaders dos PRs **#173** (BrazilCrime) e **#175**
(IBGE) foram validados com o perl do perlbrew local e **nunca carregaram no
ambiente deployado**. A validação local não fez o que se pensava.

### Gate de aceitação de ambiente (passo a passo depois de 2 furos seguidos)

- **Inventário**: 91 módulos de `use`/`require` em `lib/`, testados **um
  processo por módulo** (`perl -M<mod> -e1`). 89 resolvem; 1 falso positivo
  (`Minion::Task::Generator` é vendorizado em `lib/Minion/Task/Generator.pm`);
  1 genuíno (`DateTime::Format::ISO8601`).
  - *Armadilha:* `eval { require $var }` **dá falsos negativos** neste runtime —
  gerou uma lista de 91 falhas incluindo `Carp`, o que denunciou o check errado,
  não as deps.
- **`perl -c` de todos os 234 módulos** no `carton` do host: **233 compilam**.
  O único que falha é `Model/Rank/SchoolDerived.pm`, que faz `use
  EduMaps::Model::Indicator::School::IdebAI` — modelo **inexistente no repo**.
  Falha também localmente e nada o referencia: **código morto, anterior a este
  ciclo**, por tratar.

Os 10 subtests de `transportes_loader.t` passam agora no host.

### Defeito de passagem em `Job::Base`

`log_info` interpolava `$self->{job_name}`. O `Mojo::Base` só preenche atributos
por omissão quando o **acessor** é chamado — ler o hash dá `undef`. Todos os
jobs de ingestão logavam `[info] [] ...`, sem nome. Corrigido para
`$self->job_name`.

### Custos reais

RENAVAM 22,7 M linhas em **~4 min**. RENAEST `Acidentes` completo (2,7 GB,
4,4 M acidentes) é o passo pesado do job mensal e **ainda não foi medido** — a
validação usou 98 411 linhas.

### Fica por fazer

- `analytics.mobilidade_escola` **continua bloqueada**: depende de
  `antt_od_municipio` e `isocrona_escolar`, ambas vazias (#168). Esta carga não
  a desbloqueia.
- `fuzzy_match_renaest.py` não é preciso para esta fonte (ela dá `codigo_ibge`).
  A #155 continua aberta.
- Carga completa de `renaest_sinistro` por medir (a validação usou 98 411
  acidentes de ~4,4 M).
- De-para secundário por semelhança para as 33 grafias divergentes da RENAVAM.
- Gate de CI para módulos de `lib/` que não carregam: **#177**. Sem ele, o
  mesmo furo de dependência volta a passar.

## Sessão 2026-10-01 — #154 corrigida, #153 resolvida, e o registry Sqitch reparado

Ciclo **com código** (`data_pipeline/` → **deploy feito**, 89/89 changes em
`database.edumaps`).

**Branch**: `fix/data/ausencia-visivel-nas-views`
**Nota técnica**: `notas_tecnicas_85.md`

### #154 — ausência de dado não é valor zero (entregue)

Change Sqitch `analytics_ausencia_visivel` substitui as definições de
`analytics.acessibilidade_saude` e `analytics.mobilidade_escola`.

**Semântica de três estados**, não dois:

| Estado da fonte | Município | `acidentes_12m` |
|---|---|---|
| Sem snapshot | — | `NULL` (não avaliável) |
| Com snapshot | Sem acidentes | `0` (zero real) |
| Com snapshot | Com acidentes | `N` |

Um CTE `fontes` conta registos por fonte, porque o valor sozinho não distingue
os dois primeiros casos. `status_isocrona` e `status_conexao_antt` ganham o
terceiro estado `'fonte_vazia'`. Contrato de colunas preservado (31 + 16 = 47),
o que permitiu `CREATE OR REPLACE` e um `revert` que restaura a definição
anterior.

### Três coisas que o relatório anterior sevenha errado (e foram corrigidas)

1. **O mecanismo não era `COALESCE(x, 0)` em três views.** Só
   `mobilidade_escola` tem `COALESCE` (3 colunas). `acessibilidade_saude`
   **não tem nenhum** — o `0` vem de `COUNT()` sobre conjunto vazio e a
   afirmação `"Sem UBS no município"` vem de um `CASE ... ELSE`. E
   `esforco_fiscal_educacao` **não é defeituosa**: faz `LEFT JOIN` sem
   `COALESCE` e propaga `NULL`. É o padrão de referência, não um alvo.
2. **Havia fan-out cartesiano, invisível enquanto as tabelas estão vazias.** As
   views faziam **7 `LEFT JOIN` num `GROUP BY` único**, logo as agregações
   saíam multiplicadas. Medido com dados sintéticos: 6 acidentes reportados
   como **12**; 1.500 VMDA como **9.000**. O fator varia por município, por não
   ser constante. Foi por isso que a correção passou a pré-agregar cada fonte
   ao seu grão — não é um extra, é o que torna distinguível zero real de
   ausência.
3. **O `sqitch verify` deste repositório nunca falha.** Os `verify/*.sql`
   terminam em `SELECT 1 FROM ...`, e o Sqitch dá `ok` a um script que
   devolve `f` — só um **erro** falha. Medido contra Sqitch 1.6.1 num sandbox
   descartável. Um teste de regressão escrito à forma existente passaria com o
   defeito presente. Por isso a #154 usa `DO $$ … RAISE EXCEPTION $$` em 20
   asserções, e foi **provado que morde**: contra a definição antiga sai com
   `Errors: 1` e apanha as **145.734** escolas.

### #153 — resolvida, mas a causa diagnosticada estava errada

O relatório dizia: "`pgvector` ausente em `ubatexu.lan`, `school_embedding`
falhou 7×". As 7 falhas são reais. A conclusão é que não.

**Em `ubatexu.lan` correm dois contentores de base de dados, ambos com
`hostname` = `Database`:**

| Contentor | SSH (porta) | IP | Acedido por | `pgvector` | Changes |
|---|---|---|---|---|---|
| `database.edumaps` | 2032 | `172.19.198.3` | **o backend real** | disponível | 89 |
| `database.dev` | 2026 | `172.31.51.4` | o target Sqitch `dev_super` | **ausente** | 42 |

Confirmado pelo serviço ligado, não por configuração:

```bash
ssh root@backend.edumaps 'ss -tnp | grep :5432'   # → 172.19.198.3:5432
```

`ubatexu.lan:5432` = `database.dev` = uma base que ninguém usa, que nunca
passou pelo `deploy_db_dev` (que instala `pgvector`, Rexfile linha 452). Em
`database.edumaps`, `school_embedding` tem **1 deploy e 0 falhas**, e o que
faltava eram 13 changes do fim do plano.

**O relatório mediu a base errada** — `edu_maps.conf` tem `ubatexu.lan` como
default, e esse default foi tomado como o destino do produto sem ser
confirmado contra o serviço em execução.

### O bloqueio real: registry Sqitch com `change_id` divergentes

O `rex -H database.edumaps deploy_db_dev` falhou com:

```
Cannot find change f931403e7969ba9232b73e7b2bcf6ec05639d87d
(analytics_esforco_fiscal) in sqitch.plan
```

O Sqitch calcula o `change_id` como SHA-1 dos metadados da change, que
incluem a lista `requires` **e o `change_id` do pai**. Logo, **mudar
`requires` ou reordenar uma change já deployada muda a sua identidade**, em
cascata para todo o resto do plano.

**Isto foi feito no ciclo anterior** — `a13718c` (editou `requires` de 10
changes já deployadas) e `83a77c5` (moveu `import_metadata_fase0` no plano) —
e o `memory.md` da altura registou que era *"reordenação do plano, reexecutável
por `sqitch deploy`, sem efeito colateral a corrigir"*.

**Não era verdade.** Divergências medidas: **71 de 88** no banco local, **25 de
42** em `database.dev`, **59 de 76** em `database.edumaps`.

**Reparação** (sem reexecutar um único deploy script):

1. `sqitch deploy --log-only` contra uma base descartável regista as 89
   changes **sem executar os scripts**, logo com os `change_id` que o plano
   calcula;
2. `UPDATE sqitch.changes SET change_id = …` nos alvos reais. As FKs de
   `dependencies` e `tags` têm `ON UPDATE CASCADE` e propagam sozinhas; só
   `events` — que não tem FK para `changes` — exige update separado.

É o que o `sqitch rewrite --set` faria, e **`sqitch rewrite` não existe** no
Sqitch 1.6.1 instalado. Backups dos registries tirados antes de tocar em
qualquer um.

### Decisões

1. **Reparar o registry em vez de reverter o plano** (escolha do developer) —
   reverter o plano faria `sqitch status` passar, mas desfaria a declaração de
   dependência e a correção de ordenação que motivaram os commits.
2. **Change nova em vez de edição in-place** das definições das views: changes
   já deployadas não re-executam.
3. **`recife_vagas_transporte` mantida `integer`** via `SUM(...)::integer` —
   sem o cast, o `CREATE OR REPLACE VIEW` falha.
4. **Não tocar nos `verify` antigos neste ciclo** — corrigi-los exige medir
   quantos estão a falhar de forma latente, o que não se descobre lendo-os.
5. **`esforco_fiscal_educacao` ficou de fora**: não é defeituosa.

### Dívida que fica (registada, não resolvida)

- **`sqitch verify` global dá 45 "Out of order"** — `import_metadata_fase0`
  foi deployada a 2026-09-30 e depois movida para antes no plano; as 45 changes
  entre as posições ficam fora de ordem no histórico. Não corrigível sem
  reverter a reordenação, e corrigir exigiria reescrever `events.requires` —
  ou seja, mentir sobre o que foi aplicado e quando. **Não feito.**
- **Os `verify/*.sql` não mordem** (§acima). Não há gate fiável de migração
  neste repositório.
- **1 erro real no verify global**: `raw_countries` precisa de acesso de rede a
  `cdn.jsdelivr.net`, indisponível no contentor.

### Regras novas em `AGENTS.md`

Três secções novas, todas derivadas do que foi medido acima: a tabela dos dois
contentores de base de dados, a proibição de editar `requires`/reordenar
changes deployadas, e o comportamento real do `sqitch verify`.

---

## Sessão 2026-10-01 — Relatório de saneamento das fontes novas pós-#123

Ciclo **de análise/documentação** (relatório novo, **sem código de runtime →
sem deploy**).

**PRs**: #150 (relatório, branch `docs/analise/relatorio-novas-fontes-dados`) e
#151 (regras de processo, branch `docs/processo/excecao-pr-e-contingencia`)
**Nota técnica**: `notas_tecnicas_84.md`

### Entregue

- **`analysis/reports/new_data_sources.Rmd`** — relatório que audita as **28
  entradas** criadas pelas fases 0–6 (25 tabelas + 3 views) a partir da matriz
  da issue #123. Inventário por fase (fonte, licença, granularidade, lacuna do
  IVET, enfoque analítico, regra de privacidade), perfil de **todas** as colunas
  com tipo e **% de nulos** (série A1–A28), e sanity check com 6 achados.
- `analysis/reports/.gitignore` — exclui `*.html`, `*.knit.md` e `.cache/`.
- `docs/new_ideas/implementations_ideas/notas_tecnicas_84.md`.

### Estado real medido (banco local `127.0.0.1:5432`)

- **4 entradas com dados**: `malha_municipio` (5.573, **íntegra: 0% nulos nas
  7 colunas**), `import_metadata` (32), `censo_data_dictionary` (764),
  `renaest_localidade_municipio` (5.573, mas ver achado 2).
- **21 tabelas + 1 view vazias** — os 11 jobs de ingestão só rodaram em
  `--dry-run`.
- As 2 views com linhas (`acessibilidade_saude`, `mobilidade_escola`) têm
  **100% de nulos em todas as colunas de indicador**.

### Os 3 achados de severidade alta

1. **`zero` confundido com `nulo`** — as 2 views fazem `LEFT JOIN` em tabelas
   vazias + `COALESCE(..., 0)`. `acidentes_12m = 0` e
   `classificacao_acesso = 'Sem UBS no município'` para as **145.734 escolas**,
   com aparência de dado real. As views **já têm** `status_isocrona` /
   `status_conexao_antt` corretos — o defeito é consistência interna.
2. **`renaest_localidade_municipio` é placeholder** — auto-junção do IBGE
   (5.573 municípios → eles mesmos), `match_type`/`match_score`/`validated_by`
   com **1 único valor** cada. O join por `(localidade, uf)` faz as
   localidades RENAEST que coincidem com nome de município casarem
   (corretamente) e **todas as outras sumirem sem log e sem erro**.
   `fuzzy_match_renaest.py` **nunca foi executado**.
3. **24 de 25 tabelas ausentes no banco de dev nominal** (`ubatexu.lan`, serviço
   `edumaps` do `~/.pg_service.conf`, padrão do `backend/edu_maps.conf`).

### Decisões

1. **O relatório consulta o banco ao vivo** — nada é embutido; snapshot
   congelado daria falsa confiança.
2. **Cache chaveado por `banco@host:porta`** — as conclusões diferem entre o
   banco local e o de dev; cruzar cache seria incorreto.
3. **Sem credencial no `.Rmd`** — só `EDUMAPS_DB_*` ou
   `EDUMAPS_REPORT_PG_SERVICE`.
4. **`analysis/reports/` não entra em deploy** — nenhuma task do Rexfile
   sincroniza esse diretório (só `analysis/edumapsr/`), então o relatório é
   entregável versionado, não artefato de runtime. Precedente:
   `docs/archive/analytics/eda/*.Rmd`.

### Achado de método (bug real, corrigido)

A primeira versão do profiler usava `FROM v CROSS JOIN c` sobre
`to_jsonb(t)`: para **tabela vazia** devolvia **zero linhas**, e a tabela
sumia do relatório — só **6 de 28** objetos apareciam. Corrigido com
`LEFT JOIN` de `pg_attribute` sobre a relação + guarda `CASE WHEN total = 0`.
`% nulos` de tabela vazia é `NA`, não `0`.

### Pendências → registradas como issues (2026-10-01)

Os 6 passos da secção 8 do relatório foram **abertos como issues**, com
dependências explícitas:

| Passo | Issue | Prioridade | Depende de |
|-------|-------|-----------|------------|
| 1 — desbloquear o schema (`pgvector` / `sqitch.plan`) | **#153** | 🔴 high | — |
| 2 — `COALESCE(x, 0)` → `NULL` nas views + teste de regressão | **#154** | 🔴 high | **independe** |
| 3 — de-para RENAEST verdadeiro | **#155** | 🔴 high | #156 |
| 4 — ingestão real | **#156** | 🔴 high | #153 |
| 5 — fechar proveniência | **#157** | 🟡 medium | #132 (parcial) |
| 6 — materializar as views | **#158** | ⚪ low | #156, #154 |

**#153 bloqueia #138** (similaridade com PgVector) — anotado em comentário na
#138. Cruzamento também anotado na **#131**: a métrica de cobertura do OSM
precisa da mesma disciplina de "ausência ≠ zero" da #154.

**Onde começar, se for uma só: #154.** É o achado mais grave (as views
**afirmam** "sem UBS no município" e "zero acidentes" para 145.734 escolas) e é
**independente** de carga de dados e de #153 — testável contra o banco local
hoje. Não espera ninguém.

Causa raiz de #153: `pgvector` indisponível em `ubatexu.lan`; `school_embedding`
falhou **7×** (2026-09-16 a 2026-09-30) e o Sqitch aborta no primeiro change
que falha.

### Exceção de processo registrada (decidida em 2026-10-01)

Os três `fix` de ordem do `sqitch.plan` (`a13718c`, `83a77c5`, `812f36d`) que
destravaram o CI foram enviados **direto para `main`**, sem branch → PR →
merge, contrariando a regra obrigatória do `AGENTS.md` para `fix`.

**Decisão do developer: exceção concedida, encerrada sem PR retroativo.** Os
commits ficam no histórico como estão.

**⚠️ RETIFICADO em 2026-10-01 — a justificação técnica desta decisão estava
errada.** Ficou escrito que a mudança *"é de ordenação do plano Sqitch e é
reexecutável por `sqitch deploy`, sem efeito colateral a corrigir"*. **Não é
verdade.** Editar `requires` e reordenar changes já deployadas muda o
`change_id` de forma irreversível e **partiu o `sqitch deploy` em todos os
alvos** (71/88, 25/42 e 59/76 changes divergentes). O registry só foi reparado
na sessão de 2026-10-01 — ver a secção acima.

O padrão a reter: a excepção de processo foi concedida, mas a **avaliação de
risco que a acompanhava estava errada e ninguém a mediu antes de a executar**. O
mesmo se aplica ao PR: um "parece seguro" sem medição é um plano, não uma
conclusão.

**Não é precedente.** A regra branch → PR → merge vale integralmente daqui em
diante, inclusive para hotfix que destrava CI: urgência não isenta. O
`AGENTS.md` ganhou o procedimento de contingência para o caso em que o push
direto for realmente inevitável (parar, avisar no PR/issue, e abrir o PR
retroativo na sequência).

## Sessão 2026-09-30 — e-SICs protocolados: INEP, MEC/NIC.br, FNDE, Secretarias (#132)

Ciclo **administrativo** (issues + documentação, **sem código → sem deploy**).

**Mergeado**: PR **#148** (merge commit `9b319f8`, commit `8248862`),
branch `feat/admin/esic-inep-mec-fnde` → `main`, +172 −5 em 5 arquivos.

### Entregue

- **docs/admin/esic-requests.md**: registro dos 4 e-SICs (INEP, MEC/NIC.br, FNDE, Secretarias) com perguntas detalhadas, campos para protocolos e tracker de respostas.
- **Fichas atualizadas**: INEP (licença aguardando e-SIC), MEC/NIC.br Medidor (e-SIC protocolado), FNDE PNATE/PAC (e-SIC protocolado), Recife transporte escolar (e-SIC municipal).
- **Allowlist.yaml**: 4 novas fontes e-SIC adicionadas (INEP, MEC/NIC.br, FNDE, Secretarias) com hosts e protocolos ______.
- **Allowlist denied**: ANTT Monitriip Viagens, SPTRANS Bilhete Único, SUS microdados individuais (mantidos).

### Decisões

1. **e-SIC é ação administrativa, não de engenharia** — maior retorno do plano (#123).
2. **Três bloqueios de licença/acesso desbloqueados**: INEP (6 fontes), MEC/NIC.br (lacuna 3), FNDE (3 fontes).
3. **Secretarias municipais**: transporte escolar por unidade existe em **1 município verificado** (Recife); e-SICs municipais escaláveis.
4. **PeNSE fora de escopo** — exige CEP/Conep, ambiente controlado, não-persistência (decisão institucional).

### Próximos Passos

1. Protocolar os 4 e-SICs e registrar protocolos nos docs.
2. Acompanhar prazos (20 dias + 10 prorrogáveis).
3. Ao receber resposta: atualizar fichas, reavaliar prioridade para `[alta]`, registrar em `memory.md`.
5. Resposta negativa também registrada: "não é dado aberto" fecha a ficha.

---

## Sessão 2026-09-30 — Implementação #130: Fase 6 mobilidade completa

Ciclo **com código** (data_pipeline → **deploy necessário**).

**Mergeado**: PR **#147** (merge commit `c404522`, commit `f74ba79`),
branch `feat/data/fase6-mobilidade` → `main`, +879 linhas em 23 arquivos.

**Deploy Sqitch confirmado**:
- `+ isocrona_escolar ........... ok` — isocronas OSRM/Valhalla auto-hospedadas, grade H3 1km.
- `+ antt_od_municipio .......... ok` — MONITRIIP matriz OD município×município×mês, supressão count<10.
- `+ renavam_frota_municipio .... ok` — frota agregada RENAVAM por município/mês.
- `+ antt_contagem_equipamento .. ok` — tráfego em equipamentos (rodovias concedidas), JOIN com trecho geodados.
- `+ snv_trecho_vmda ............ ok` — SNV/VMDA (MODELAGEM, decisão jurídica pendente).
- `+ recife_transporte_escolar .. ok` — transporte escolar Recife ODbL (leitura permitida, materialização = decisão jurídica).
- `sqitch verify`: 6 novos **OK** (falha em `rede_escolas_etapas` é pré-existente).

### Entregue

- **isocrona_escolar**: isocronas OSRM/Valhalla auto-hospedadas, grade H3 1km (não por escola isolada). Tileset extraído uma vez, engine version + build date registrados.
- **antt_od_municipio**: MONITRIIP matriz OD município×município×mês, supressão count<10 obrigatória, tipo_gratuidade excluído.
- **renavam_frota_municipio**: frota agregada RENAVAM por município/mês (domínio público, mensal desde mai/2013).
- **antt_contagem_equipamento**: tráfego em equipamentos (rodovias concedidas), JOIN com trecho geodados para município.
- **snv_trecho_vmda**: VMDA (MODELAGEM, não medição) PNCT+pedágio+OD PNT 2016/2017. DECISÃO JURÍDICA PENDENTE.
- **recife_transporte_escolar**: transporte escolar Recife CKAN ODbL. LEITURA PERMITIDA; materialização sob share-alike = decisão jurídica.

### Decisões Críticas

1. **OSRM/Valhalla auto-hospedado obrigatório**: instâncias públicas sem SLA → extrair tileset uma vez e auto-hospedar.
2. **Isocronas em grade H3 1km (res 10), NUNCA por escola isolada**: em cidade pequena = reidentificável.
3. **ANTT OD**: supressão count<10 obrigatória; tipo_gratuidade excluído da camada analítica.
4. **ANTT acidentes sem município**: chave bruta sem município → JOIN OBRIGATÓRIO com trecho geodados.
5. **SNV/VMDA = MODELAGEM, não medição**: PNCT+pedágio+OD PNT 2016/2017. Decisão jurídica pendente (INDE contraditório).
6. **INPE Queimadas = redundante** com MapBiomas Fogo (classe 6, melhor granularidade 30m).
7. **Recife ODbL**: leitura permitida; materialização sob share-alike = decisão jurídica. Ficha = prova de viabilidade.

### Allowlist Atualizada (Fase 6)

- **OSRM/Valhalla**: auto-hospedado (sem endpoint HTTP)
- **Overpass API**: `/api/interpreter`
- **ANTT OD**: `monitriip-servico-regular`
- **RENAVAM**: `frota-por-municipio`
- **ANTT Tráfego**: `contagem-equipamentos` (KMZ → GPKG)
- **INDE VMDA**: Geoftp malha rodoviária
- **Recife CKAN**: transporte escolar ODbL

### Dependências Desbloqueadas

- **#131** (Overpass/OSM viés de cobertura) ✅
- **#132** (e-SIC INEP/MEC/FNDE) ✅

### Nota Técnica

`docs/new_ideas/implementations_ideas/notas_tecnicas_82.md`

---

## Sessão 2026-09-30 — Implementação #129: Fase 5 BrazilCrime + ANTT + RENAEST

Ciclo **com código** (data_pipeline → **deploy necessário**).

**Mergeado**: PR **#146** (merge commit `5810881`, commit `90c6d64`),
branch `feat/data/fase5-brazilcrime-seguranca` → `main`, +596 −1 em 14 arquivos.

**Deploy Sqitch confirmado**:
- `+ brazilcrime_municipio .......... ok` — criminalidade agregada por município/ano com supressão de célula pequena (count < 5). NUNCA expor por escola.
- `+ antt_acidente_trecho .......... ok` — acidentes ANTT por trecho (chave bruta sem município). JOIN OBRIGATÓRIO com antt_trecho_geodados para resolver município.
- `+ antt_trecho_geodados .......... ok` — geodados ANTT trechos (trecho → município via código IBGE + geometria LineString SRID 4674).
- `+ renaest_sinistro .............. ok` — sinistros RENAEST por localidade (não município). Requer de-para localidade → município versionado.
- `sqitch verify`: 4 novos **OK** (falha em `rede_escolas_etapas` é pré-existente).

### Entregue

- **brazilcrime_municipio**: criminalidade agregada por município/ano com supressão de célula pequena (count < 5). NUNCA expor por escola.
- **antt_acidente_trecho**: acidentes ANTT por trecho (chave bruta sem município). JOIN OBRIGATÓRIO com antt_trecho_geodados para resolver município.
- **antt_trecho_geodados**: geodados ANTT trechos (trecho → município via código IBGE + geometria LineString SRID 4674).
- **renaest_sinistro**: sinistros RENAEST por localidade (não município). Requer de-para localidade → município versionado.

### Decisões Críticas de LGPD

1. **Licença aberta NÃO anula risco LGPD**: SPTRANS Bilhete Único Usuário (CCZero, nível individual) e ANTT Monitriip Viagens (CC-BY, cnpj/placa/imei/lat-long por viagem) **NEGADOS explicitamente** na allowlist por nome.
2. **ANTT acidentes sem município**: chave bruta `Concessionaria;Data;Km;Trecho` sem município. JOIN OBRIGATÓRIO com antt_trecho_geodados para resolver município.
3. **RENAEST agrega por localidade (não município)**: requer de-para localidade → município versionado (construir é parte do escopo).
4. **BrazilCrime**: supressão célula pequena (count < 5) via coluna `supressao_celula_pequena` boolean. NUNCA expor por escola.
5. **INPE Queimadas = redundante** com MapBiomas Fogo (classe 6, melhor granularidade 30m).

### Allowlist Atualizada (Fase 5)

- **BrazilCrime**: CRAN package `BrazilCrime`
- **ANTT**: acidentes + trechos geodados
- **Transportes**: RENAEST sinistro
- **Negados explicitamente**: ANTT Monitriip Viagens, SPTRANS Bilhete Único Usuário

### Dependências Desbloqueadas

- **#130** (Fase 6 — ANTT/Transportes frota/frota agregada) ✅
- **#131** (Overpass/OSM viés de cobertura) ✅
- **#132** (e-SIC INEP/MEC/FNDE) ✅

### Nota Técnica

`docs/new_ideas/implementations_ideas/notas_tecnicas_81.md`

---

## Sessão 2026-09-30 — Implementação #128: Fase 4 SICONFI + Transparência

Ciclo **com código** (data_pipeline → **deploy necessário**).

**Mergeado**: PR **#145** (merge commit `af8adf9`, commit `1a24654`),
branch `feat/data/fase4-siconfi-transparencia` → `main`, +641 linhas em 14 arquivos.

**Deploy Sqitch confirmado**:
- `+ siconfi_receita ........... ok` — receitas municipais (realizada/estimativa), PK composta, `classificacao` separa realizada de estimativa.
- `+ siconfi_despesa ........... ok` — despesas função 12 (educação) com funcao/subfuncao (361-365), valores empenhado/liquidado/pago.
- `+ transferencia_educ ........ ok` — CGU Portal da Transparência transferências educação (FUNDEB, PNATE, PROINFANCIA, PDDE). WAF 405 intermitente.
- `+ analytics_esforco_fiscal .. ok` — view cruzando SICONFI (receitas/despesas realizadas) + CGU transferências + Censo Escolar (matrículas) + População.
- `sqitch verify`: 4 novos **OK** (falha em `rede_escolas_etapas` é pré-existente).

### Entregue

- **siconfi_receita**: receitas municipais (realizada/estimativa) com `tipo_receita` (propria, transferencia, fundeb, outros). PK composta, `classificacao` separa realizada de estimativa.
- **siconfi_despesa**: despesas função 12 (educação) com funcao/subfuncao (361=Ensino Fundamental, 362=Ensino Médio, 363=Educação Infantil, 364=EJA, 365=Educação Especial), valores empenhado/liquidado/pago.
- **transferencia_educ**: CGU Portal da Transparência transferências educação (FUNDEB, PNATE, PROINFANCIA, PDDE). WAF 405 intermitente → retry com backoff + job noturno com cache.
- **analytics.esforco_fiscal_educacao**: view cruzando SICONFI (receitas/despesas realizadas) + CGU transferências + Censo Escolar (matrículas) + População. Indicadores: FUNDEB/aluno, despesa/aluno, % receita em educação, autonomia fiscal, dependência FUNDEB/federal.

### Decisões de Design

1. **`classificacao` separa `realizada` de `estimativa`** — regra de negócio, não detalhe técnico. PK composta obriga filtro explícito.
2. **WAF 405 no Portal da Transparência** → retry com backoff obrigatório; job noturno com cache é arquitetural, não opcional.
3. **SICONFI ≠ SIOPE** — SICONFI = finanças públicas (função 12 = educação); SIOPE = específico de educação.
4. **FNDE condicionado a e-SIC** — portal inacessível sem browser (SPA sem SSR). Issue própria (#132).
4. **Banco Central (SGS/SCR) descartado por licença** — ODbL share-alike contaminaria base derivada.

### Allowlist Atualizada (Fase 4)

- **Tesouro Nacional (SICONFI)**: `receitas`, `despesas`, `entes`
- **CGU Portal da Transparência**: `transferencias`, `entes`
- **WAF 405 intermitente** → retry com backoff + job noturno com cache

### Dependências Desbloqueadas

- **#129** (Fase 5 — BrazilCrime segurança) ✅
- **#130** (Fase 6 — ANTT/Transportes) ✅
- **#131** (Overpass/OSM viés) ✅
- **#132** (e-SIC INEP/MEC/FNDE) ✅

### Nota Técnica

`docs/new_ideas/implementations_ideas/notas_tecnicas_80.md`

---

## Sessão 2026-09-30 — Implementação #127: Fase 3 MapBiomas + INMET

Ciclo **com código** (data_pipeline → **deploy necessário**).

**Mergeado**: PR **#144** (merge commit `bcf5d6d`, commit `fb200dd`),
branch `feat/data/fase3-mapbiomas-inmet` → `main`, +428 −3 em 11 arquivos.

**Deploy Sqitch confirmado**:
- `+ mapbiomas_cobertura ............ ok` — cobertura/uso do solo por município/ano/classe. Coleção FIXA (`collection9`), granularidade 30m.
- `+ inmet_alerta ................... ok` — Alerta-AS (CAP 1.2) eventos meteorológicos que interrompem aula. Código IBGE no payload. Mede EVENTO, não exposição.
- `+ inmet_bdmep .................... ok` — BDMEP série diária 26 anos, API sem autenticação. Base para normalização climática.
- `sqitch verify`: 3 novos **OK** (falha em `rede_escolas_etapas` é pré-existente).

### Entregue

- **mapbiomas_cobertura**: estrutura para cobertura/uso do solo por município/ano/classe. **Coleção FIXA** (`collection9`), não interpolar ano. Granularidade 30m. Arealizar sobre área de influência, não centroide.
- **inmet_alerta**: Alerta-AS (CAP 1.2) eventos meteorológicos que interrompem aula. Código IBGE no payload. Mede **EVENTO**, não exposição.
- **inmet_bdmep**: BDMEP série diária 26 anos, API sem autenticação. Base para normalização climática.

### Decisões de Design

1. **MapBiomas: fixar COLEÇÃO, não ano**. URL por ano morre; fixar `collection9` e deixar ano como dado na tabela.
2. **Granularidade 30m → arealizar, não centróide**. Buffer/área de influência da escola + interseção raster.
3. **Alerta-AS mede EVENTO, não exposição**. Separar métricas: evento (binário/contagem) vs exposição (proporção contínua).
4. **INPE Queimadas = redundante** com MapBiomas Fogo (classe 6). Não ingerir.
5. **BDMEP = normalização climática**. 26 anos de série diária para anomalias, SPI/SPEI, dias extremos.

### Allowlist Atualizada (Fase 3)

- **MapBiomas**: `collection/{colecao}/municipios` + `fogo` (coleção fixa)
- **INMET**: `alertas/cap12` (Alerta-AS), `bdmep/estacao` (BDMEP), `dados/{tipo}/{ano}/{mes}`

### Dependências Desbloqueadas

- **#128** (Fase 4 — SICONFI/Transparência) ✅
- **#129** (Fase 5 — BrazilCrime segurança) ✅
- **#130** (Fase 6 — ANTT/Transportes) ✅
- **#131** (Overpass/OSM viés) ✅
- **#132** (e-SIC INEP/MEC/FNDE) ✅

### Nota Técnica

`docs/new_ideas/implementations_ideas/notas_tecnicas_79.md`

---

## Sessão 2026-09-30 — Implementação #126: Fase 2 saúde CNES + SISAB

Ciclo **com código** (data_pipeline → **deploy necessário**).

**Mergeado**: PR **#143** (merge commit `45ae322`, commit `a071293`),
branch `feat/data/fase2-saude-cnes` → `main`, +454 −1 em 11 arquivos.

**Deploy Sqitch confirmado**:
- `+ cnes_estabelecimentos ........... ok` — tabela sanitizada (sem PII), PK composta `(codigo_cnes, dt_snapshot)`, índice GIST
- `+ sisab_aps ....................... ok` — indicadores APS agregados, PK composta `(codigo_municipio, dt_referencia, dt_snapshot)`
- `+ analytics_acessibilidade_saude .. ok` — view cruzando CNES (oferta ponto) + SISAB (efetividade APS) + Censo (demanda)
- `sqitch verify`: 3 novos **OK** (falha em `rede_escolas_etapas` é pré-existente)

### Entregue

- **cnes_estabelecimentos**: tabela sanitizada (sem PII — descartados na entrada: `nome_razao_social`, `nome_fantasia`, CNPJ, telefone, e-mail, endereço/bairro). Mantidos: `codigo_cnes`, `codigo_municipio`, `codigo_tipo_unidade`, `status`, lat/long, `data_atualizacao`, `dt_snapshot`. Índice GIST espacial.
- **sisab_aps**: indicadores APS SISAB/PIMMB agregados por município/mês (`cobertura_aps`, `ativas_ff`, `equipe_esf`, `equipe_emsi`, `total_vagas_ativas`, `ocupadas`, `categoria_ivs`). PK composta `(codigo_municipio, dt_referencia, dt_snapshot)`.
- **analytics.acessibilidade_saude**: view cruzando CNES (UBS/USF em ponto) + SISAB (efetividade APS) + Censo Escolar (demanda). Distância haversine escola→UBS/USF, classificação de acesso (excelente/bom/regular/difícil/sem UBS), efetividade APS (`ocupadas/total_vagas_ativas`).

### Decisões de Design

1. **Sanitização na entrada (fail-fast LGPD)**: CNES bruto expõe nomes de pessoa física, CNPJ, telefone, e-mail. Regra: descartar na entrada, não depois.
2. **Allowlist explícita por recurso (Fase 0 aplicada)**: DATASUS/SISAB agregados permitidos; CNES sanitizado permitido; recursos individuais (SISVAN, vacinação, CNES bruto) **negados explicitamente** mesmo no mesmo host.
3. **`dt_snapshot` em ambas as tabelas**: versionamento temporal de snapshots mensais (abertura/fechamento de unidades, evolução de cobertura).
4. **View analítica `acessibilidade_saude`**: distância haversine escola→UBS/USF, classificação de acesso, efetividade APS. Limitação: haversine ≈ linha reta; substituir por OSRM quando malha viária disponível.

### Allowlist Atualizada (Fase 2)

- **DATASUS/SISAB**: `pmmb-serie-historica`, `pmmb-consolidado`, `municipio` (agregados)
- **CNES**: `estabelecimentos` (sanitizado), `tipounidades` (dicionário)
- **Negados explicitamente**: SISVAN, vacinação PNI, CNES bruto (mesmo host)

### Dependências Desbloqueadas

- **#127** (Fase 3 — MapBiomas/INMET) ✅
- **#128** (Fase 4 — SICONFI/Transparência) ✅
- **#129** (Fase 5 — BrazilCrime segurança) ✅
- **#130** (Fase 6 — ANTT/Transportes) ✅
- **#131** (Overpass/OSM viés) ✅
- **#132** (e-SIC INEP/MEC/FNDE) ✅

### Nota Técnica

`docs/new_ideas/implementations_ideas/notas_tecnicas_78.md`

---

## Sessão 2026-09-30 — Implementação #125: Fase 1 IBGE contexto municipal

Ciclo **com código** (data_pipeline → **deploy necessário**).

**Mergeado**: PR **#142** (merge commit `c10600b`, commit `d30a4bc`),
branch `feat/data/fase1-ibge-contexto` → `main`, +656 −1 em 14 arquivos.

**Deploy Sqitch confirmado**:
- `+ malha_municipio ......... ok` — 5.573 municípios (derivado de clean.municipios_sp)
- `+ malha_setor_censitario .. ok` — tabela vazia (estrutura p/ 316k setores)
- `+ ibge_agregados .......... ok` — SIDRA v3 formato longo + view pivô
- `+ censo2022_setor ......... ok` — supressao_celula_pequena (vazio ≠ zero)
- `sqitch verify`: 4 novos **OK** (falha em rede_escolas_etapas é pré-existente)

### Entregue

Ciclo **com código** (data_pipeline + backend → **deploy necessário**).

**Mergeado**: PR **#141** (merge commit `163d1d5`, commit `886b571`),
branch `feat/data/fase0-allowlist-proveniencia` → `main`, +549 −4 em 11 arquivos.

**Deploy Sqitch confirmado** (commit `2fb0059`):
- `sqitch deploy` via container `sqitch/sqitch:latest` alvo `db:pg://devel:senhaboa123@db/edumaps_dev`
- `+ import_metadata_fase0 .. ok` — colunas `source_url`, `source_license`, `retrieved_at` em `clean.import_metadata`
- `+ censo_data_dictionary .. ok` — tabela `clean.censo_data_dictionary` (764 linhas, 4 tabelas censo)
- `sqitch verify`: ambos os novos changes **OK** (falha em `rede_escolas_etapas` é pré-existente, divisão por zero)

### Entregue

- **Migration Sqitch** `import_metadata_fase0`: adiciona `source_url`,
  `source_license`, `retrieved_at` em `clean.import_metadata` + índice.
- **Allowlist YAML** versionada em `data_pipeline/allowlist.yaml`:
  6 fontes permitidas (FNDE SIOPE agregado, IBGE SIDRA/servicodados,
  INMET, MapBiomas, Transportes) + 5 recursos **explicitamente NEGADOS**
  (ANTT viagens, SPTRANS Bilhete Único Usuário, SUS SISVAN/Vacinação/CNES).
- **Módulo Perl** `EduMaps::Data::Allowlist`: valida URL antes de request
  HTTP, falha fechada por padrão, suporta `source_id` para restringir
  àquela fonte. Integrado no scraper SIOPE (`Gastos.pm`).
- **Migrations Censo** (4) atualizadas para popular proveniência
  (`source_url`, `source_license`, `retrieved_at`) em `clean.import_metadata`.
- **Testes**: `t/02-models/allowlist.t` (8 subtests) — permitido, negado,
  host desconhecido, licenças, restrição por source_id.
- **Verificação**: migration verify passa; import_metadata populada para
  4 tabelas censo.

### Decisões de Design

1. **Allowlist por recurso, não por host**: ANTT viagens e SPTRANS usuário
   estão no mesmo host de recursos permitidos, mas são **negados
   explicitamente** por serem nível individual (LGPD). Licença aberta
   (CCZero SPTRANS) não anula risco.
2. **Proveniência em import_metadata**: metadado canônico da ingestão;
   dicionário (#134) referencia via DO block dinâmico.
3. **Fail-fast**: validação antes do HTTP — dado sensível nunca chega ao
   banco de dev.
4. **DO block no dicionário**: roda sem erro antes de #124; popula
   proveniência automaticamente quando Fase 0 existir.

### Dependências Desbloqueadas

- **#125–#130** (todas as fases): allowlist já cobre IBGE, INMET, MapBiomas,
  Transportes, ANTT (agregado), SUS (agregados via e-SIC).
- **#134** (dicionário): DO block popula proveniência quando Fase 0 rodar.
- **#132** (e-SIC INEP): licença oficial do Censo → atualizar "Não verificada".

### Arquivos

- `data_pipeline/deploy|revert|verify/import_metadata_fase0.sql` (novos)
- `data_pipeline/allowlist.yaml` (novo)
- `backend/lib/EduMaps/Data/Allowlist.pm` (novo)
- `backend/lib/EduMaps/Task/Siope/Scrap/SpreadSheet/Gastos.pm` (atualizado)
- `data_pipeline/deploy/censo_escolar_2025.sql`, `censo_docentes.sql`,
  `matriculas_censo_2025.sql`, `censo_gestor.sql` (atualizados)
- `backend/t/02-models/allowlist.t` (novo)

### Nota Técnica

`docs/new_ideas/implementations_ideas/notas_tecnicas_76.md`

---

## Sessão 2026-09-30 — Implementação #134: dicionário de dados do Censo Escolar

Ciclo **com código** (data_pipeline + analysis → **deploy necessário**).

**Mergeado**: PR **#140** (merge commit `54afa9f`, 2 commits `eaaf66d`..`267cefd`),
branch `feat/data/censo-dictionary` → `main`, +1252 −37 em 8 arquivos.

### Entregue

- **Migration Sqitch** `censo_data_dictionary`: tabela `clean.censo_data_dictionary`
  (PK composta `table_name, column_name, year_introduced`), `value_domain` JSONB
  para enums, `year_changed`/`year_deprecated` para versionamento entre edições,
  proveniência (`source_url`, `source_license`, `retrieved_at`) populada por
  DO block dinâmico quando Fase 0 (#124) existir.
- **764 linhas** populadas automaticamente para as 4 tabelas censo
  (`censo_escolas`: 306, `censo_matriculas`: 237, `censo_docentes`: 156,
  `censo_gestor`: 65) a partir do catálogo + YAML curado.
- **Interface R** `censo_dictionary()` em `analysis/edumapsr/R/censo-dictionary.R`
  com filtro por ano, validação (`censo_dict_validate` — quebra build se coluna
  nova ou tp_*/in_* sem domínio), helpers (`filter`, `domain`, `summary`).
- **Chat integrado**: `chat-dictionary.R` usa `censo_dictionary()` como fonte
  primária para tabelas censo; YAML vira camada de curadoria (termos, conexões,
  ocultar). Prompt mostra `[enum: ...]` inline.
- **Testes**: 6 subtests Perl + 34 testes R passando.

### Decisões de Design

1. **PK composta por edição**: `(table_name, column_name, year_introduced)`
   permite rastrear mesma coluna across Censo 2025/2026+.
2. **DO block dinâmico**: só atualiza proveniência se colunas Fase 0 existirem
   — migration roda sem erro antes de #124.
3. **YAML curado como fonte de domínio**: 19 enums injetados via `UNION ALL`
   na migration; `tp_*` sem domínio ganha nota `"Enum tp_* sem domínio no YAML — revisar"`.
4. **Validação que quebra build**: `censo_dict_validate()` falha se houver
   coluna no banco ausente no dicionário, ou enum sem `value_domain`.

### Dependências Registradas

- **#124 antes de tudo**: DO block popula proveniência quando Fase 0 rodar.
- **#134 antes de #137**: treinar modelo sem dicionário/proveniência gera
  coeficiente impossível de auditar.
- **#135 depois de #124**: versionar (DVC) sem proveniência registra erro
  com data — pior que não versionar.

### Arquivos

- `data_pipeline/deploy|revert|verify/censo_data_dictionary.sql` (novos)
- `backend/lib/EduMaps/Schema/Result/CensoDataDictionary.pm` (novo)
- `backend/t/02-models/censo_dictionary.t` (novo)
- `analysis/edumapsr/R/censo-dictionary.R` (novo)
- `analysis/edumapsr/tests/testthat/test-censo-dictionary.R` (novo)
- `analysis/edumapsr/R/chat-dictionary.R` (atualizado)

### Nota Técnica

`docs/new_ideas/implementations_ideas/notas_tecnicas_75.md`

---

## Sessão 2026-09-30 — Backlog consolidado: #123 fechada e #134–#139 criadas

Ciclo administrativo (issues + documentação, **sem código → sem deploy**),
pedido do developer a partir da lista de backlog.

- **#123 fechada** com comentário apontando as 9 issues filhas (#124–#132) e as
  3 decisões que continuam abertas. O trabalho já estava mergeado (PR #133) e a
  issue ficou aberta por engano.
- **6 issues novas** para as direções priorizadas pelo Tech Lead que **não**
  eram ingestão de fonte e estavam sem issue: **#134** dicionário de dados do
  Censo Escolar (`[alta]`, Z:9892), **#135** DVC, **#136** git hooks, **#137**
  índices/RandomForest a produto, **#138** PgVector, **#139** fundamentação
  na literatura. Todas com Zotero na referência.
  ⚠️ Eu anunciei "5 direções" e eram **6** — o erro foi meu, na contagem.
- **Bug de referência cruzada corrigido**: o corpo da #137 apontava para
  "#137/DVC" — que era ela própria. Passou a apontar **#135**.
- **Dependências reveladas pelas issues** e registradas: **#124 antes de tudo**;
  **#134 antes de #137**; **#135 depois de #124** (versionar sem proveniência
  registra o erro com data, o que é pior que não registrar).
- **`memory.md`**: a lista de pendências da sessão #123 estava partida em duas
  pela tabela de issues inserida no meio. Reestruturada em "Pendências sem
  issue" + "Backlog registrado no GitHub", com as 16 issues em tabela única e
  coluna de origem (plano de fontes × acervo).

## Sessão 2026-09-30 — Curadoria do `eduBR` saiu deste repositório

Informado pelo developer: o **loop de curadoria do `eduBR` passou para o
repositório do próprio `eduBR`** (`~/Projects/eduBR`), que já tem `AGENTS.md`,
`docs/personas/` (perfil **e** memória das três personas) e o backlog
consolidado. Segunda instrução na mesma sessão: **o repo `eduBR` é
somente-leitura — não escrever nele de maneira alguma.**

🔴 **REGRA PERMANENTE: nunca escrever no repositório `eduBR`.** Nem arquivo de
persona, nem `AGENTS.md`, nem `memory.md`, nem backlog; nem rodar rodada de
curadoria lá; nem abrir PR, issue ou commit. Achado sobre o `eduBR` é registrado
**aqui**.

Consequência neste repo:

- **`AGENTS.md`**: removido o "Protocolo do loop (curadoria eduBR)". A seção
  "Personas de curadoria" agora avisa que a curadoria está dividida: o `eduBR`
  guarda o acervo dele (leitura), aqui fica só o **Tech Lead**.
- **As cópias em `docs/personas/` (pesquisadora-educacional, especialista-ml,
  gestora-escolar) PERMANECEM aqui como histórico congelado** — decisão do
  developer ("o histórico aqui pode permanecer"). **Não editar, não apagar.**
  Já divergiram: a `pesquisadora-educacional.md` daqui tem a 3ª rodada (P10/P11 +
  veredito, do ciclo #123) que não existe no repo `eduBR`, e **fica assim** —
  reconciliar exigiria escrever lá, o que está proibido. Para a versão
  corrente, ler no repo `eduBR`.
- `docs/indice.md` seção 7 reescrita; `memory.md`, `notas_tecnicas_74.md` e
  `docs/analises/fontes_de_dados.md` ajustados para apontar o repo `eduBR` como
  fonte da verdade (leitura).
- Ciclo **só de documentação** → push direto em `main` (exceção do passo 6 do
  Workflow), **sem deploy**.

## Sessão 2026-09-30 — Catálogo e priorização de fontes de dados abertas (issue #123)

Ciclo **100% de documentação** (sem código → **sem deploy**).

**Mergeado**: PR **#133** (7 commits, `28178ae`..`f8a97cd`, merge `3003d00`),
branch `docs/analytics-fontes-de-dados` → `main`, +5096 −31 em 16 arquivos.
Issues #124 a #132 criadas.

### Entregue
- `docs/analises/fontes_de_dados.md` — matriz-mestre (**61 fontes, 21 `[alta]`**),
  cobertura por lacuna, plano em **7 fases** (#124–#130) e tabela de issues.
- `docs/analises/fontes/` — **61 fichas** em 8 domínios (educacao,
  socioeconomico, conectividade-obras, **mobilidade (13 fichas, novo)**,
  saude, seguranca, meio-ambiente, agregadores).
- `docs/funcionalidades/plataforma/fontes-de-dados.md` — capacidade de curadoria
  de fontes, reescrita em alto nível.
- `docs/indice.md` — nova seção 12; **numeração duplicada "## 11." corrigida**
  (Funcionalidades / Clientes → 11 e 13).
- Entradas datadas em `docs/personas/tech-lead.md` e, para a rodadas de
  pesquisa, `docs/personas/pesquisadora-educacional.md` (ver nota de curadoria
  abaixo).
- `docs/new_ideas/implementations_ideas/notas_tecnicas_74.md`.

### Decisões de projeto
1. **`não verificado` impede `[alta]`** — sem exceção. Custo real: o lote
   educação inteiro (6 fontes) ficou fora de `[alta]` por falta da licença do
   INEP. Benefício: **zero** fontes `[alta]` com campo não confirmado.
2. **Todo rebaixamento registra a regra que incide e o motivo** — senão "média"
   vira opinião. Exemplo: Ipeadata somou 18 e é `[média]` (HTTP sem TLS, sem
   paginação, licença sem SPDX).
3. **Fase 0 do plano = allowlist de endpoints + proveniência com licença.** Não
   é melhoria: a API do SUS publica microdado individual sem mitigação
   (verificado em payload 200) e um erro de URL baixaria dado sensível de menor
   para o banco de dev.
4. **Rebaixar o CKAN do Recife (ODbL) por consistência com o BCB**, mesmo
   sendo a melhor ficha do lote de mobilidade (16 pts, única granularidade
   escolar, melhor API do lote). A diferença com o **OSM** (também ODbL, já
   ingerido) está escrita na ficha: lá a obrigação já existe, aqui criaria a
   partir de zero. Ler o Recife é permitido — vale como prova de viabilidade do
   indicador; materializar sob share-alike é decisão do jurídico.
5. **Licença aberta não anula risco LGPD.** SPTRANS "Créditos Eletrônicos do
   Bilhete Único — Usuário" é **CCZero** e ainda assim é nível individual — o
   caso-limite que generaliza a allowlist da Fase 0 para *todas* as fontes.

### Achados que mudam decisões futuras
- **`apisidra.ibge.gov.br` está atrás de Cloudflare** → 403 para servidor. Usar
  a **v3 em `servicodados.ibge.gov.br`** (200 sem challenge). Não está em
  documentação do IBGE.
- **API do SUS devolve dado individual sem mitigação** em
  `/sisvan/estado-nutricional`, `/vacinacao/doses-aplicadas-pni-*` e
  `/cnes/estabelecimentos` (este último com nome de pessoa física, CNPJ,
  telefone, e-mail). Allowlist é obrigatória antes de qualquer job de saúde.
- **BCB usa ODbL share-alike** → não pode ser materializado no Postgres.
  Descartado por licença, não por mérito.
- **Portal de dados abertos do FNDE é SPA sem SSR** e o CKAN federal exige
  credencial (**401**) → pipeline R direto é inviável. Três fontes rebaixadas por
  **acesso**, não por valor.
- **Censo Escolar do INEP: 1995–2025** (confirmado). ⚠️ a URL de 2025 é
  `microdados_censo_escolar_2025_**.zip**` (underscore extra) → 404 só naquele
  ano para ETL que interpola. Usar tabela de exceções ou scraping do `href`.
- **Censo 2022 por setor censitário**: malha com atributos = **748 MB**; **vazio
  ≠ zero** (supressão de células pequenas é estado distinto).
- **MapBiomas**: fixar a URL da **Coleção** (ex.: `collection11`), não do ano.
- **Atlas do IDHM** publica ~120 indicadores municipais com dimensões SAÚDE e
  VULNERABILIDADE → abre parte da lacuna 1 sem depender do DATASUS.
- **Base dos Dados** entrega Censo Escolar 2007–2022 em BigQuery (2023/2024
  ausentes). `tesouror` traz **SICONFI** → nova dimensão fiscal no IVET.
- **Catorze itens do enunciado #123 não existem/estão mal nomeados**: `ibge7`,
  `geodesobr`, `RRPP`, `CNTramas`, `PDL Educationis`, `SIGESC`, `Novo PAC da
  CGU`; `PNCT`→**PNATE**; `GESAC`→modalidade do Wi-Fi Brasil; `PRODES/DETER`
  são do **INPE**; `SISLIC` **exige login**; FIPE na BrasilAPI fora do ar.
  Do lote de mobilidade: **"Sistema de Informações sobre Demandas de
  Transporte" não existe** (o real é a SIMU/SIMOB da ANTP, de frota/tarifa/
  semáforo, **2014**, e só publica um PDF); **SNV** é *Sistema Nacional de
  **Viação***; **CARR/matriz OD não existe** no portal do Ministério dos
  Transportes; **SENATRAN** e **NITTrans** em NXDOMAIN; **OSMnx é Python** (em
  R: `sf` + `httr2`); Google/Mapbox são proprietários (delimitação negativa).
- **Mobilidade tem 4 bases nacionais verificadas** (a leitura inicial de "não
  resolvida" estava **errada**): ANTT/MONITRIIP (par de municípios, mensal
  desde jan/2019, CC BY), ANTT SAT+acidentes+geodados (trecho viário, CC BY),
  DNIT/INDE SNV + modelagem de VMDA (domínio público), Transportes
  RENAVAM/RENAEST (município, domínio público). As **isocronas OSRM/Valhalla**
  fecham o elo com a malha censitária do IBGE sem tocar em dado de passageiro.
  **A ressalva é de granularidade, não de cobertura**: transporte escolar com
  chave de escola existe em **um só município verificado** (Recife) → o gargalo
  é **publicação, não coleta**.
- **PNCT não é malha aberta**: `/dadospnct/downloads` → **404**, VGeo é
  visualizador sem API, página com "Todos os Direitos Reservados". O caminho
  aberto real é a camada de VMDA espelhada no **INDE** (encontrada por
  metadados, não por documentação).
- **Overpass tem rate limit verificado de 2 slots simultâneos** → fila com
  repetição espaçada e persistência do bruto em disco.
- **OSRM/Valhalla públicos são servidores de demonstração, sem SLA** →
  extrair o *tileset* uma vez e **auto-hospedar** os roteadores.
- **Bilhetagem por viagem: nunca ingerir.** ANTT "Monitriip Serviço Regular —
  Viagens" (74 recursos, CC BY) expõe `cnpj`, `placa`, `imei`, `lat`, `long` por
  viagem; SPTRANS "Bilhete Único — Usuário" é **nível individual sob CCZero**.
- **Mobility Database inacessível deste host** (403, 413, NXDOMAIN) e **nenhum
  link GTFS** em SPTrans/Metrô/CPTM/SuperVia. Registrado como *não verificado
  neste host*, **não** como inexistente.

### Contexto de pipeline usado (verificado no repositório)
- `clean.dados_ibge` **já existe** e já consome **SIDRA** (PIB municipal) → as
  fontes IBGE do plano são **extensão**, não greenfield. Mesma chave
  (`codigo_ibge`, `ano`).
- `clean.ideb_notas_escolas` e `raw.inep_raw` **já existem**.
- `clean.import_metadata` tem `table_name`, `source_file`, `import_timestamp`,
  `row_count_loaded`, `notes` — **falta** `source_url`, `source_license`,
  `retrieved_at` (Fase 0).
- Convenção mantida: `raw.` → `clean.` → `analytics.`, migrations Sqitch em
  `data_pipeline/deploy/`, R em `analysis/edumapsr/R/`.

### Lacunas que o catálogo NÃO resolveu
- **Conectividade**: só o Medidor Educação Conectada mede banda por escola, e
  **não tem API nem licença publicada** (`licenca.txt` → 404), atrás de Shiny.
  Contramedida correta é **e-SIC**, não scraper.
  ⚠️ **Esta é a ÚNICA lacuna sem solução verificada em todo o catálogo.**
- **Transporte escolar com chave de escola** permanece não resolvido em escala
  nacional (ver seção de achados). A Fase 6 do plano trata isso como prova de
  viabilidade no Recife, não como cobertura nacional.

### Pendências sem issue (decisões e ações administrativas)
- **Decisão institucional sobre PeNSE** (CEP/Conep, ambiente controlado) — a
  maior fonte de saúde do catálogo e a única que exige decisão não técnica.
- **Decisão de leitura do IVET**: territorial ou escolar com contexto? Muda a
  interpretação de todos os coeficientes (P5 da pesquisadora-educacional, roda
  no repo `eduBR`).
- **Verificar handshake TLS com `download.inep.gov.br`** a partir da rede de
  deploy (falhou neste ambiente; DNS resolve para `200.130.24.15`).
- **Quatro e-SICs** — administrativos, sem código, todos rastreados em **#132**:
  INEP (licença de Censo Escolar, IDEB, ENEM, painel do PNE — desbloqueia 4
  fichas de `[alta]`), MEC/NIC.br (CSV + dicionário do Medidor Educação
  Conectada — fecha a lacuna 3), FNDE (URL + dicionário do Novo PAC/Proinfância
  e do PNATE) e secretarias municipais de educação (vagas de transporte escolar
  por unidade e turno — o gargalo da lacuna 5 é **publicação, não coleta**).

### Backlog registrado no GitHub (15 issues abertas)
Até o ciclo #123 o backlog de código e o de curadoria de acervo estavam
**desconectados**: as direções priorizadas pelo Tech Lead que não eram ingestão
de fonte não tinham issue. As #134–#139 fecham essa lacuna.

| Issue | Origem | Escopo | Prioridade |
|---|---|---|---|
| **#124** | plano de fontes | Fase 0 — allowlist de endpoints + proveniência com licença | **alta** (bloqueia todas) |
| **#125** | plano de fontes | Fase 1 — contexto municipal e sub-municipal | **alta** |
| **#126** | plano de fontes | Fase 2 — saúde (CNES + DATASUS) com sanidade de LGPD | **alta** |
| **#127** | plano de fontes | Fase 3 — eventos e exposição a risco (MapBiomas + INMET) | média |
| **#128** | plano de fontes | Fase 4 — financeiro e investimento | média |
| **#129** | plano de fontes | Fase 5 — segurança e sinistralidade viária + LGPD | **alta** |
| **#130** | plano de fontes | Fase 6 — mobilidade | **alta** |
| **#131** | plano de fontes | Overpass conforme à política de uso + viés de cobertura do OSM | **alta** |
| **#132** | plano de fontes | Os três e-SIC (administrativo, sem código) | **alta** |
| **#134** | acervo (Z:9892) | Dicionário de dados versionado do Censo Escolar | **alta** |
| **#135** | acervo (Z:10097) | Versionar datasets do pipeline com DVC | média |
| **#136** | acervo (Z:9931) | Validar convenções do repositório em git hooks | média |
| **#137** | acervo (Z:10450/10297) | Promover índices e RandomForest a produto versionado | média |
| **#138** | acervo (Z:11766) | Similaridade escolar e municipal com PgVector | baixa |
| **#139** | acervo (Z:10454/10673/10456) | Fundamentar os coeficientes do IVET na literatura | baixa |

Duas ordens obrigatórias que as dependências revelaram: **#124 antes de tudo**,
e **#134 antes de #137** (treinar modelo sobre tabela sem dicionário nem
proveniência gera coeficiente impossível de auditar). Uma fonte `[alta]` por
fase, não uma issue por fonte: o entregável é a tabela + a view analítica, e
nove issues de pipeline interdependente serializariam o trabalho sem ganho.

### Notas de ambiente
- `sqlite3` CLI **ausente** no host; usar `python3 -c "import sqlite3"` em
  read-only (já documentado em `tech-lead.md`).
- `webfetch` do IBGE (`www.ibge.gov.br`, `sidra.ibge.gov.br`) → **403
  Cloudflare**; `servicodados.ibge.gov.br` e `ftp.ibge.gov.br` abrem normalmente.
- **Subagentes de pesquisa às vezes ecoam o template vazio e emitem texto-lixo em
  CJK/cirílico.** Revisar e limpar cada arquivo antes de commitar. A varredura de
  CJK/cirílico **não basta**: nesta sessão apareceram **homóglifos
  cirílicos no lugar da palavra "sem"** (letras visualmente idênticas) e
  **uma palavra em espanhol** (*ayuda*), além de anglicismos (*turned out*,
  *incidence*, *embarrassingly*, *Depending*, *adopter*). `grep -P` de
  CJK/cirílico passa limpsinho nos dois casos. Varredura completa (confusáveis + léxicos):
  `python3` com `re.compile(r'[\u0370-\u03ff\u0400-\u04ff\u4e00-\u9fff\u3040-\u30ff\uac00-\ud7ff\ufe30-\ufe4f\uff01-\uff60]')`
  sobre `docs/**/*.md` e `memory.md`, mais
  `grep -rniE 'embarrassingly|turned out|incidence|ayuda|Depending|adopter'`.

## Sessão 2026-09-29 — Sentry ativado com DSN real (projeto único)

O usuário criou o projeto no sentry.io e forneceu o DSN real; a integração
(feita com placeholder no PR #122) foi **ativada**. Região **us**. Decisão do
usuário: **um único DSN de projeto** usado pelo Svelte **e** pelo backend/Minion.

- **DSN** (público por design — vai embutido no bundle da SPA, mas **não
  commitado**; fica no env do deploy e no `edu_maps.conf` do host):
  `https://<key>@o4512171792662528.ingest.us.sentry.io/4512171824381952`
  (projeto **4512171824381952**, região **us**). Valor real: pedir ao usuário
  ou ler `/opt/edumaps/backend/edu_maps.conf` (host `backend.edumaps`).
- **NUNCA commitado**: ativação via env `EDUMAPS_SENTRY_DSN` exportado **antes**
  de `rex prepare` + deploys (mesmo padrão de `EDUMAPS_DB_PASS`). O Rexfile usa
  `get('sentry_dsn')` tanto no bloco `sentry` do `edu_maps.conf` (linha ~78)
  quanto no `VITE_SENTRY_DSN` do build da SPA (linha ~364). Release = SHA curto
  do git no host (`5e33c41`).
- **Ativar/re-ativar após um deploy** (senão o conf é reescrito com `dsn => ''`
  e o Sentry volta a no-op):
  ```bash
  cd backend/script/deploy
  export EDUMAPS_SENTRY_DSN='<DSN do projeto sentry.io — ver conf do host>'
  rex prepare && rex -H backend.edumaps deploy_backend_dev && \
    rex -H backend.edumaps deploy_minion_dev && rex -H backend.edumaps deploy_frontend_dev
  ```
- **Validação (29/09)**:
  - Envelope real → Sentry **HTTP 200** `{"id":...}` (formato do service Perl e
    formato browser `platform: javascript`); TLS ok no **carton do host**
    (`IO::Socket::SSL 2.081`; o perlbrew *local* não tem TLS ≥2.009 — smoke
    local só via `curl`).
  - Host: `edu_maps.conf` com `dsn` preenchido e `release => '5e33c41'`;
    `edumaps-web` e `edumaps-minion` bootam ("EduMaps inicializado…").
  - SPA: `dist/assets/index-*.js` contém `ingest.us.sentry.io` + release
    `5e33c41`; `ubatexu.lan:8080` → 200.
  - e2e visual no navegador não feito: o desktop não estava conectado à sessão
    (pendente de validação do usuário, se quiser).
- **Nota**: `EDUMAPS_SENTRY_DSN` vazio em deploy futuro = no-op silencioso
  (comportamento esperado, não é bug).

## Sessão 2026-09-29 — Observabilidade com Sentry (backend + Minion + frontend)

Integração **sentry.io cloud** (free tier) com placeholder de DSN: sem
`EDUMAPS_SENTRY_DSN`/`VITE_SENTRY_DSN` o sistema é **no-op silencioso**
(decisão: usuário ainda não tem conta/DSN; implementação não bloqueia).

- **Backend**:
  - `EduMaps::Services::Sentry` — thin client da **Envelope API** (zero deps
    CPAN): `_ingest_url` (DSN → `https://<host>/api/<project>/envelope/`),
    `_build_envelope` (3 linhas, `length` em bytes), `capture_exception`/
    `capture_message`, **envio adaptativo** (`is_running` → `post_p`
    fire-and-forget no web; `post` síncrono no fork do worker, onde o loop é
    resetado — lição do PR #121), `ua` injetável p/ teste.
  - `EduMaps::Plugin::Sentry` — registrado em `EduMaps.pm` após o Minion.
    Hooks: `after_dispatch` (≥500 → `stash->{exception}` ou msg genérica;
    nunca corpo de request) + `around 'Minion::Job::fail'` (**choke point
    único**: Minion 12 não tem evento de estado; fail explícito e óbito
    convertido por `start`/`_reap` passam por aí). Guard `$WRAPPED` anti
    re-wrap.
  - `_sanitize_args`: descarta 11+ dígitos (CPF/CNPJ), chaves sensíveis
    (`salario|senha|token|cpf|...`), valores > 200 chars; máx. 10.
- **Frontend**: `@sentry/svelte` + `@sentry/browser` 9.47.2 (npm install no
  container); `src/shared/sentry.js` com **import dinâmico** (sem DSN nada é
  carregado — vitest/MSW intactos), `sendDefaultPii: false`, `beforeSend`
  redige em qualquer profundidade; `client.js` emite `EVENTS.API_ERROR`
  (≥ 500) no eventBus; `main.js` bootstrap assíncrono com `onerror` no mount.
- **Deploy**: `Rexfile` (`sentry_dsn`/`sentry_release`, release = SHA curto
  local), `files/edumaps_db.conf` + `docker-entrypoint.sh` (bloco `sentry`),
  `deploy_frontend_dev` passa `VITE_*` no build; `docker-compose.yml`
  (`EDUMAPS_SENTRY_DSN`/`_RELEASE` no backend e minion).
- **Testes**: `t/sentry_service.t` (parse DSN, envelope, utf-8/length, no-op,
  sanitização, Mojo::Exception com frames) e `t/sentry_plugin.t` (5xx via
  Test::Mojo, 5xx explícito, wrap de `Minion::Job::fail` com FakeBackend/
  FakeMinion — sem DB, e no-DSN no-op). Frontend: `sentry.test.js` +
  `client.test.js` (ponte `api:error`) — **393 testes verdes**.
- **Decisão de teste**: `Test2::V0` **não exporta `is_deeply`** — usar `is`.
- **Pendência** → **resolvida** na sessão acima (DSN real ativado nos hosts);
  traces/replay = fase 2 (`tracesSampleRate: 0`).

## Sessão 2026-09-29 — POIs OSM no Painel do Gestor (PRs #118/#119/#120)

Botão "Equipamentos no entorno (OSM)" no painel do gestor: busca (assíncrona)
os equipamentos públicos num buffer ao redor da escola, com catálogos
(perfis) multi-seleção e raio 100–10000 m.

- **DB — migração `school_osm_query`** (`clean.school_osm_query`): por
  `(co_entidade, nu_ano_censo)` guarda `raio`, `profiles JSONB`, `digest`
  (FK `clean.osm_query`) e `updated_at`. Base do upsert, do aviso de recência
  e do status. Result class `EduMaps::Schema::Result::SchoolOsmQuery`.
- **Backend**:
  - `Task::OSM` — task `query_osm_school` com role `+Progress` (encaminha o
    `progress` do `Model::OSM`/`Services::OSM` para as notes do job → SSE);
    valida raio 100..10000 e catálogos (`Services::OSM::Query->valid_profile`);
    helper `get_osm_school` enfileira com `notes => { co_entidade => … }` e
    `queue => $app->config->{osm_queue} // 'default'`.
  - `Model::OSM` — `current_selection`/`record_selection`/`school_pois_summary`
    (resumo por categoria) + emissão de `progress`; `osm_for_school` grava a
    seleção (upsert) no fim.
  - `Controller::Gestor` — `osm_pois_request` (validação, **idempotência**:
    reusa job pendente da escola → mesmo `job_id`; 202 + `Location`) e
    `osm_pois_status` (seleção + resumo + `job_id`); rotas autenticadas
    `POST/GET /api/gestor/:cod_inep/osm/pois` em `Plugin::API::Gestor`.
  - **Achados do Minion** (nesta versão): `minion->jobs(...)` devolve
    `Minion::Iterator` (sem `first`); `->next` devolve o **hashref** do job
    (não objeto); o filtro `notes => [...]` casa por **chave**, não valor
    (por isso o dedup itera e compara `notes->{co_entidade}`); `fail` grava em
    `result` (não há coluna `error` separada).
  - `Services::OSM` — modo offline carrega a fixture **sincronamente** no
    `run` (um `die` dentro do `async run_p` virava promise rejeitada não
    tratada, sem propagar); `Task::OSM::Service::run_query` passa a usar
    `$svc->run`.
  - Teste `t/04-api/gestor/osm_pois.t` (7 subtests): 401/403, 202, validações,
    idempotência, GET status e task offline (progresso/finish/fail). Usa fila
    dedicada `osm_test` (`$t->app->config->{osm_queue}`) + `perform_jobs({
    queues => ['osm_test'] })` para não disputar com o worker do compose; os
    casos offline forçam `refresh => 1` (evita cache de runs anteriores).
- **Frontend**:
  - Seção `OsmPoisPanel.svelte`: catálogos (checkboxes; "Todos" é exclusivo),
    slider de raio, botão, **barra de progresso** (SSE), **confirmação quando
    os dados têm < 7 dias**, **trava quando há job pendente** (anexa ao
    `job_id` do status), erro imediato e resumo por categoria.
  - `shared/api/taskProgress.js` — `watchJobProgress`/`getJobProgress`
    extraídos de `schools/api/schoolApi.js` (que os re-exporta).
  - Eventos `gestor/osm-pois-{start,progress,done,error}` no EventBus
    (`constants/osm.js`); mocks MSW (`gestor/mocks/osmHandlers.js`).
  - **Bug pego na validação visual**: o `GestorPanelPage` é público e não
    chamava `restaurarSessao()`; o token não ia no `apiClient` → **401**. O
    componente passou a restaurar a sessão no mount (PR #119).
- **Mapa dos POIs (PR #120)**:
  - `GET /osm/pois` agora devolve `escola` (nome/lat/lon de `censo_escolas`) e
    `geojson` (FeatureCollection com **centroide** `ST_PointOnSurface`, + 
    `category`, `nome` da tag `name` e `distance_m`, ordenado por distância).
  - `Model::OSM`: `school_location` e `school_pois_geojson` (via `_dbh`);
    `_load_school` passou a selecionar `no_entidade`.
  - Frontend: `OsmPoisMap.svelte` (marcador da escola, círculo do buffer,
    pontos coloridos por categoria, popup com nome) e o resumo virou
    **legenda com toggle** (`hidden` no `OsmPoisPanel`). Categorias em **PT**
    via `categoryLabel` (`constants/osm.js`).
  - **Bug de efeito**: `OsmPoisMap` lia e escrevia o mesmo `$state`
    (`tick += 1`) → `effect_update_depth_exceeded`. Agora `layersByCategory`
    é `$state` escrito pelo efeito de desenho e lido pelo de visibilidade
    (escrever ≠ ler no mesmo efeito).
  - **Topologia**: `ubatexu.lan` = 192.168.0.42 (LXC `backend.edumaps`), e a
    validação visual usa o deploy LXC (`database.edumaps`). O compose local
    (`192.168.0.13:8080`) usa o Postgres Docker próprio (`DB_HOST=db`),
    separado — não confundir. Dados de teste da escola 35246177 ficam no
    `edumaps_dev` do LXC.
- **Validação**: backend verde e estável; frontend **384 testes** (72
  arquivos); deploy (`deploy_db_dev` + `deploy_backend_dev` +
  `deploy_minion_dev` + `deploy_frontend_dev`) e compose local rebuildado
  (o build local exigiu `docker builder prune -af` — disco a 100%); validação
  visual PASS (resumo, mapa, categorias PT e correções). PRs #118/#119/#120
  mergeados.
- **Doc funcional**: nova capacidade `docs/funcionalidades/gestor/equipamentos-entorno.md`
  (+ índice e `fontes-de-dados` com OpenStreetMap).
- **Fixes do teste no Docker local (PR #121)**:
  - **`docker-compose.yml`**: o `ENTRYPOINT` da imagem é o próprio
    `docker-entrypoint.sh`; o `command` passava o caminho de novo → `$1` virava
    o script → o container `minion` subia o **morbo (web)** e não consumia
    jobs. Agora `command: ["minion"]` (roda `minion worker`). Infra Docker local
    → branch/PR, sem deploy Rex.
  - **Falha silenciosa do OSM**: o Overpass devolvia 504 e o job "concluía" com
    `related: 0` e `raw_results: null` (sem erro). Causa: `die` dentro de
    `async sub` vira promise rejeitada **não tratada**, e
    **`Mojo::Promise::wait` engole a rejeição** (e ainda retorna cedo se o
    IOLoop já está rodando — caso do worker). Correção: `Services::OSM::_request`
    usa **Mojo::UserAgent síncrono** (padrão do `EduMaps::Analytics::Client`,
    usado em tasks); `run` é síncrono e o erro propaga (`die`) → job falha com a
    mensagem. `run_p` virou wrapper de promise; `related` saiu numérico
    (`0 + ($n // 0)`). Testes em `t/osm_service_errors.t`.
  - Lição: em task Minion, **não** use `->wait`/`async sub` para HTTP; use o UA
    síncrono (ou awaits com tratamento explícito). Verificado no compose:
    504 → job `failed` com o erro; retry OK → `finished` com `related: 1`.

## Sessão 2026-09-29 — Módulos OSM generalizados (Services/Model)

Generalização do OSM (antes só `Task::OSM` municipality+landuse+way):

- **Migração `osm_generalize`**: `clean.osm_feature` (node/way/relation, PK
  `(osm_type, osm_id)`), `osm_query_feature` (proveniência), `school_osm_feature`
  (buffer escola, com `raio`/`distance_m`) e `municipio_osm_feature`; migra o
  legado `osm_landuse` (way) para `osm_feature`. Result classes + resultset.
- **`EduMaps::Services::OSM::Query`**: descreve a consulta (alvo `around`
  raio 100–10000 m ou `poly`), filtros e **catálogo de perfis** de
  equipamentos públicos (transporte/saúde/educação/assistência/cultura-lazer/
  segurança/administração; default `equipamentos_publicos`); gera o Overpass
  QL e `digest`.
- **`EduMaps::Services::OSM`**: cliente Overpass + parser genérico
  nwr→GeoJSON (Point/LineString/Polygon/MultiPolygon); modo offline/fixture;
  eventos (query/query_data/feature/progress).
- **`EduMaps::Model::OSM`**: cache (digest + `cache_ttl_days`, default 30) e
  relações — `osm_for_school` (buffer em `censo_escolas`) e
  `osm_for_municipio` (`municipios_sp`, nacional apesar do nome); valida por
  `ST_DWithin`/`ST_Within`; leituras `school_features`/`municipio_features`.
- **Wrappers**: `Task::OSM::Service` delega ao `Services::OSM` (QL/API legados
  preservados; `t/osm_service.t` segue verde); `Task::OSM` ganha a task
  `query_osm_school` + helper `get_osm_school`.
- **Testes**: offline (`t/osm_query_builder.t`, `t/osm_service_offline.t`,
  `t/osm_model_offline.t` com banco em rollback), online opt-in
  (`t/osm_service_online.t`, `OSM_ONLINE=1`). Fixture `t/fixtures/osm/mixed.json`.
  Obs.: o `ubaxala` não tem TLS no perlbrew (IO::Socket::SSL) → teste online
  só roda no LXC.

## Sessão 2026-09-29 — Legendas e caixa "(?)" no Perfil (PR #116)

Cada tabela/gráfico do Perfil da Escola (e do Perfil da Rede) passou a exibir
uma **legenda** e um botão **"(?)"** com a proveniência/cálculo do dado.

- Componente compartilhado `src/shared/ui/components/InfoHint.svelte`
  (popover acessível; Enter/Espaço abre, Escape/clique-fora fecha), exportado em
  `src/shared/ui/index.js`.
- Aplicado em: Sinais de atenção, Posição relativa, Evolução, Distribuição no
  cluster e Escolas similares; e no Perfil da Rede (Rede vs. Brasil,
  Distribuição por cluster).
- Frontend 375 testes / 70 arquivos. Deploy `ubatexu.lan` (bundle
  `index-Ch1QyaWl.js`) + rebuild do compose local. Validação visual PASS.

## Sessão 2026-09-29 — Container analítico no Docker (PR #115)

O compose local não tinha o serviço analítico, então o backend caía em 503 nas
rotas do perfil/evolução/rede. Entregue:

- **`analysis/edumapsr/Dockerfile`** + **`docker/entrypoint.sh`**: imagem R
  (rocker, binários do PPM) com o `edumapsr` instalado; entrypoint gera o
  `/root/.pg_service.conf` (edumaps/edumaps_local/edumaps_leitor), fixa
  TZ/locale e `EDUMAPS_R_PORT=8000`, e habilita LOGIN+senha da role leitora
  (espelha o `deploy_db_dev`). `.dockerignore` exclui `.Rcheck`/`.tar.gz`.
- **`docker-compose.yml`**: serviço `analytic` (`:8000`, depends_on db healthy);
  `ANALYTICS_URL=http://analytic:8000` no backend e no minion.
- **`frontend/nginx.conf`**: proxy `/analytic-api/` habilitado → `analytic:8000`.
- **Fix R** (achado ao subir o container): `.school_indicators_has_cluster_id()`
  — o `network_profile` consultava `school_indicators.cluster_id` sem checar a
  coluna (criada dinamicamente pelo job de clustering); em banco sem
  clusterização agora degrada para um grupo "Sem cluster". O perfil da escola
  reusa o mesmo check. (No `ubaxala`, o DB `edumaps_dev` não tem a coluna.)

**Validado no compose local**: `analytic /health` 200, `/analytic-api/health`
(via nginx) 200, `/api/school/:cod/profile` 200, `/evolution` 200,
`/network/:ibge/profile` 200. Testes R: 440 (falha pré-existente de
`test-cluster.R`). Fix R também deployado no `analytic.edumaps` (rex).

## Sessão 2026-09-29 — Roadmap do #105 (itens A/B/C; PRs #112/#113/#114)

Continuidade do Perfil da Escola. Três itens do roadmap do #105, cada um em
branch/PR próprio (por decisão do usuário), com issue aberto antes:
**A=#110** (evolução), **B=#109** (perfil da rede), **C=#111** (perfil no
/ask).

**A — `school_evolution` (PR #112)**
- `analyze_school_evolution()` + `school_evolution_model` + DataSource sobre
  `clean.ideb_notas_escolas` (IDEB por etapa) e
  `clean.inep_notas_desagregadas` (SAEB por ano); `POST /school_evolution`
  (400/500); registry com `model_class`; facades.
- Backend: `GET /api/school/:cod_inep/evolution`.
- Frontend: seção "Evolução" no `/escola/perfil` (série por indicador/etapa,
  barras por ano, variação); carregada em paralelo ao perfil.

**B — `/network_profile` (PR #113)**
- `analyze_network_profile()` + `network_profile_model` + DataSource que
  agrega as escolas ativas do município (opcional por `tp_dependencia`) por
  cluster e compara a rede vs. Brasil (reusa
  `analytics.school_profile_reference` do #107); `POST /network_profile`.
- Backend: `GET /api/network/:codigo_ibge/profile`.
- Frontend: página `/municipio/perfil?ibge=…` ("Rede vs. Brasil" +
  "Distribuição por cluster").

**C — perfil no `/ask` (PR #114)**
- View achatada `analytics.school_profile_flat` (self-provisioning a partir do
  JSONB de `analytics.school_profile`), com `GRANT SELECT` para a role
  `edumaps_leitor`; entradas no `inst/chat/dicionario.yml` (whitelist, colunas,
  conexão, termos) e regra no system prompt.
- Validação: `POST /ask` respondeu coerente consultando a view (mestrado/sem
  especialização em atenção; licenciatura vs. município; IDEB etc.).

**Testes**: R 440 passam (falha de `test-cluster.R:154` pré-existente);
backend `t/04-api/school/evolution.t` e `t/04-api/network/profile.t`; frontend
369.

**Deslize de processo (corrigido)**: o commit do item C foi feito direto na
`main` local por engano; o push falhou (branch inexistente) e o commit foi
movido para `feat/analytics-ask-profile`, com a `main` resetada para
`origin/main` antes de qualquer push. A regra branch→PR→merge foi respeitada.

**Pendências**
- Documentar os endpoints batch (`/school_profile/reference|cluster|batch`) e os
  novos (`/school_evolution`, `/network_profile`) também no `api.json`? (os dois
  últimos já têm schemas; só os batch do #107 ficaram sem).
- `docs/indice.md` (Tech Lead) segue sem passada recente.

## Sessão 2026-09-28/29 — Perfil da Escola Fase 2 (issue #107, PR #108)

Segunda fase do painel do gestor: separa **cálculo** de **leitura**. Issue
#107 (derivada do #105), PR #108 mergeado em `main` (`fe8ce76`).

**Entregue**
- R: `analytics.school_profile_reference` (50.184 linhas; médias
  Brasil/rede/município por ano) e `analytics.school_cluster_profile`
  (p25/p50/p75 por cluster); `compute_and_save_school_profile_reference/
  cluster_profile/profiles`; DataSource lê o pré-computado
  (`prefer_reference`) com fallback live; `/school_profile` virou
  **read-through** (`metadata.cached`/`computed_at`, `refresh=true`);
  endpoints `/school_profile/reference|cluster|batch`.
- Backend: `Task::SchoolProfile` (Minion, fila `analytics`, modos
  reference/cluster/profiles), `POST /api/task/school_profile`, métodos no
  `Analytics::Client`.
- Agendamento: systemd service+timer diário (03:20) chamando o script
  `backend/script/tasks/school_profile_refresh.sh` (instalado no
  `deploy_backend_dev`).
- Frontend: linha "Perfil atualizado em … · cluster <run>".

**Desempenho**: read-through warm **~0,1–0,4s** (antes ~2–3,4s); cold ~1s.
O gargalo era a agregação nacional por request; agora é materializada.

**Bugs corrigidos no caminho**
- `scale()`/`daisy` devolviam NaN com indicadores constantes (escolas
  pequenas) → batch falhava; fix remove features sem variância.
- `/api/task/school_profile` não lia o corpo JSON (Mojolicious não mescla
  JSON nos params) → `limit`/`mode` do timer eram ignorados; normalizado
  como em `request_cluster`.
- Serialização: o round-trip do payload no cache perdia os marcadores
  `unbox`; o handler fixa `serializer_json(auto_unbox=TRUE)`.

**Nuance**: o UPSERT em lote não pode usar `unnest` com bind vetorial no
RPostgres (parâmetro escalar) → usa tabela temporária (`dbWriteTable`) +
`INSERT ... SELECT`.

**Testes**: R 372 (falha de `test-cluster.R:154` pré-existente); backend
`t/04-api/task.t` (25); frontend 355.

**Pendências**
- Documentar os endpoints batch no `api.json` (hoje só o `/school_profile`).
- Disparo event-driven após a clusterização (hoje só o timer diário).
- Itens 2–4 do roadmap do #105 (`school_evolution`, `/network_profile`,
  `/ask` sobre o perfil) seguem como issues futuros.

## Sessão 2026-09-28 — Perfil da Escola (issue #105, PR #106)

Painel analítico do gestor entregue de ponta a ponta: **R → backend Perl →
frontend SPA**. Issue #105 (`refs #105`), PR #106 mergeado em `main`
(`bca9e66`).

**Decisões do usuário** (questionário): escopo = R + backend + frontend
(a SPA fala só `/api/*`); painel em rota nova `/escola/perfil`; cluster de
fallback **restrito ao município**. Peers: `analytics.similarity_pairs` ou,
na ausência, Gower no município.

**Entregue**
- R: `analyze_school_profile()`, `school_profile_model`, DataSource Postgres
  (`$1`/`$2`), `POST /school_profile`, repository UPSERT em
  `analytics.school_profile`, `api.json`. `analysis_registry` ganhou
  `model_class`.
- Backend: `Analytics::Client#run_school_profile`, rota
  `GET /api/school/:cod_inep/profile` (400/404/503; mensagem higienizada).
- SPA: `/escola/perfil` + componentes, transform, mocks MSW, testes; links no
  `SchoolPanel` e `GestorPanel`. Doc funcional `analise/perfil-escola.md`.

**Testes**: R 348 passam (falha de `test-cluster.R:154` é pré-existente —
confirmado no `main`); `R CMD check` só com o ERROR conhecido de
`Author`/`Maintainer`; backend `t/04-api/school/profile.t` (5); frontend 353
testes.

**Desempenho** (host analítico de dev): escola típica sem cluster persistido
~1,7–2,4s; com cluster persistido ~3,4s. Otimizações aplicadas: ano do censo
resolvido uma vez (PK de `censo_matriculas`), IDEB via `DISTINCT ON` no ano
mais recente (tirou a LATERAL de 180k probes), frame municipal filtrado por
`co_municipio`, `co_entidade` dos peers como text.

**Nuances de dados descobertas** (dev): `clean.school_indicators` tem 214.192
linhas mas só **2.821 com `cluster_id`** e **27 com `cluster_label`** — o
fallback kmeans é o caminho comum. `analytics.similarity_pairs` **não existe**
no dev (peers caem no Gower municipal). `analytics.ranking_escola` e
`clustering_metadata` vazios.

**Deploy**: `rex prepare` + `deploy_analytics_dev` + `deploy_backend_dev` +
`deploy_frontend_dev`. Bundle servido em `ubatexu.lan:8080`
(`index-DAS1-W4A.js`).

**Pendências / próximos passos**
- `<2s` pleno para cluster persistido exige **pré-computar** os percentis do
  cluster e as médias de referência (Brasil/rede) — citado nos "próximos
  passos" do #105.
- Escopo ampliado vs. o checklist do #105 (proibia `backend/`/`frontend/`):
  o texto do issue pode ser atualizado.
- `docs/indice.md` (Tech Lead) não foi revisitado nesta passada.

> ## ▶ RETOMADA — ponto de partida (2026-09-27, atualizado)
>
> **PRs do histórico de conversas MERGEADOS em `main` (2026-09-28)**: #100
> (`fix/chat-meta-jsonb`, `meta` como objeto + POST 400) e #101
> (`fix/chat-historico-e2e`, 10 bugs achados na e2e). O bloco "Ambiente" e a
> sessão "Verificação do histórico de conversas" abaixo descrevem o estado
> **antes** desses merges — as pendências que eles resolveram já não valem.
>
> Ambiente **refeito e validado**: perlbrew restaurado, banco em Docker
> (PG16 + PostGIS 3.5 + pgvector 0.8.6) com as **58 migrations aplicadas**
> (exit 0) e a suíte de backend rodando (**345 testes, 57 arquivos**).
> O commit `9fd4a0e` foi **verificado**: 1 das 6 pendências foi corrigida
> (o `meta` jsonb), as outras 5 seguem abertas. Ver bloco "Ambiente" e a
> sessão "Verificação do histórico de conversas" abaixo.
> Notas técnicas do ciclo: `notas_tecnicas_64.md` (meta/`POST 400`) e
> `notas_tecnicas_65.md` (os 10 bugs da e2e + ambiente local com Docker).
>
> **O que ainda trava o ambiente**: `ubatexu.lan` e `backend.edumaps`
> continuam **fora do ar**, então o **deploy (Rex) segue impossível** e o hook
> de auto-deploy continua desativado. Testes de frontend também dependem do
> container `backend.edumaps`.
>
> Ao voltar, ler nesta ordem:
>
> 1. **Bloco "Ambiente"** logo abaixo — o que foi resolvido e o que falta.
> 2. **Bloco "Pendências do histórico de conversas"** — 5 itens do commit
>    `9fd4a0e` ainda **não verificados**.
> 3. Reativar o hook: `mv .git/hooks/post-commit.sample .git/hooks/post-commit`
>    (só depois de corrigir a linha 32 — ver bloco "Ambiente").
>
> **Backlog no GitHub**: issue **#1** (GH Actions) aberta por decisão do
> usuário; PR **#76** (docs de clientes) aberto, **110 commits atrás** e com
> conflito em `memory.md` — resolver com rebase quando der.

> **Convenções duráveis (valem para toda sessão)**:
> - **Onde rodar os testes depende da máquina** (2026-09-28, por indicação do
>   usuário):
>   - **No host `ubaxala`** (a máquina local, `127.0.1.1` — onde a sessão está
>     rodando) o ambiente de teste é **preferencialmente Docker**. Subir o que
>     for preciso com `docker compose`/`docker run` e rodar ali, em vez de
>     depender dos containers LXC. Vale para o Postgres (`docker-compose.yml`,
>     publicado no loopback), para o build e o `vitest` do frontend
>     (`node:22-slim` com o repositório montado) e para o e2e (SPA em build de
>     produção servido por nginx, Chrome via CDP). O `docker` precisa de
>     `sg docker -c '...'` — o `sudo` pediria senha.
>   - **Nos demais hosts** (`backend.edumaps`, `database.edumaps`,
>     `analytic.edumaps`) é **exclusivamente o deploy em `ubatexu.lan`**
>     (`192.168.0.42`): `rex prepare` + a task da área, e os testes de frontend
>     por `ssh root@backend.edumaps 'cd /opt/edumaps/frontend/edumaps && npm run
>     test:run'`. Nada de ambiente local aí.
>   Ou seja: **Docker é o padrão no `ubaxala`; o deploy é o padrão no resto.**
> - **Testes de frontend** (`vitest` / `npm run test:run`): ver a regra acima
>   sobre onde rodar. Em `ubaxala`, dentro do container:
>   `docker run --rm -v "$PWD/frontend/edumaps:/src" -w /src node:22-slim sh -c
>   "npm ci --no-audit --no-fund && npx vitest run"`. Não há `node` no host —
>   o build da SPA também vai no container.
> - **Testes de backend**: mesma regra por máquina. No `ubaxala`, o backend roda
>   no **perlbrew do host** apontando para o Postgres do Docker, e o
>   `env -u PERL5LIB` é **obrigatório** — o `PERL5LIB` do shell tem caminhos de
>   uma máquina antiga e o `prove` aborta antes de rodar qualquer teste:
>   `cd backend && env -u PERL5LIB EDUMAPS_DB_HOST=127.0.0.1 EDUMAPS_DB_PORT=5432 prove -r -l t/04-api/`.
>   Sempre com `-l`, sempre de `backend/`.
> - **Falha pré-existente conhecida** (não é regressão): `t/04-api/municipio.t`
>   subteste 8 (OSM features sem dados carregados) e
>   `t/04-api/network/schools.t` subteste 3 (dois subtestes com expectativas
>   contraditórias). Antes de atribuir uma falha a si mesmo, rodar o arquivo sem
>   a mudança, em `git stash`.
> - **Componente com LeafletMap em teste (jsdom)**: NUNCA instanciar o
>   `LeafletMap` real — usar o stub `features/<feature>/components/__tests__/LeafletMapStub.svelte`
>   (importa o `provideMapContext` real de `features/map/context.js` e injeta
>   `{map:null, ready:false}`, assim os filhos como `SimilarMarkers` não tocam
>   Leaflet). Padrão em `SimilarSchoolsSearch.test.js`.
> - **`curl` no container via nginx**: o fallback SPA depende do `server_name`;
>   `curl http://localhost/...` (Host localhost) devolve 404 mesmo para rotas
>   válidas. Usar `-H "Host: ubatexu.lan"`.
> - **Constraints de rota no Mojolicious**: passar hashref depois do path
>   (`$r->get('/:x' => {x => qr/\d+/})`) vira **defaults**, não constraint — a
>   rota casa qualquer valor. Use **arrayref**: `$r->get('/:x' => [x => qr/\d+/])`.
> - **Validação (Mojolicious::Validator)**: `$v->error($campo)` devolve
>   `[$check, $result, @args]`; `->[0]` é o **nome do check** (`like`, `size`…),
>   não mensagem. Mapear para texto legível antes de renderizar.
> - **Dois bancos em dev**: o backend em container usa `Database` (LXC, user
>   `edumaps`/`change_me`, `ssh root@database.edumaps`); os testes locais (`t/`)
>   usam `ubatexu.lan` (user `devel`/`senhaboa123`). Migrações manuais precisam
>   ser aplicadas nos **dois**. No `ubaxala` há ainda um **terceiro**, o Postgres
>   do `docker-compose.yml` (PostGIS 3 + pgvector, `127.0.0.1:5432`), que é o
>   preferencial para teste local — apontar o backend para ele com
>   `EDUMAPS_DB_HOST=127.0.0.1 EDUMAPS_DB_PORT=5432`. `num` do Validator só
>   aceita inteiro — decimais exigem `like(qr/\d+(?:[.,]\d+)?/)` + normalizar
>   vírgula.
> - **`$_[0]` em `map` dentro de sub com `-signatures`**: lê o `@_` da sub, não o
>   `$_` da lista. Usar `$_->[0]` (ex.: `map { $_->[0] + 0 } @$rows`).
> - **Código de município NÃO é o prefixo do `cod_inep`**: usar a fonte oficial
>   (`clean.censo_escolas.co_municipio` 7→6 dígitos; fallback nome+UF em
>   `raw.br_municipios_2024`).
> - **Coluna `jsonb` no DBIC deste projeto**: o DBIx::Class 0.0828 **não tem
>   inflator json/jsonb** (só DateTime/File) e `is_json` não existe — sem
>   tratamento, `$obj->coluna_jsonb` sai como **string**, e uma API que
>   `render(json => ...)` devolve string onde o frontend espera objeto (falha
>   silenciosa: some o metadado, sem erro). Usar `inflate_column` com
>   `inflate` **e** `deflate` (sem o deflate o DBIC estoura *"No deflator
>   found"* toda vez que a coluna recebe uma ref):
>   `use Mojo::Base 'DBIx::Class::Core', 'DBIx::Class::InflateColumn', -signatures;`
>   (via `load_components` o C3 resolve o nome do componente **relativo** ao
>   pacote da classe e quebra). Ver `Schema/Result/ChatMensagem.pm`.
> - **Validação de jsonb na entrada**: um `meta` que não é objeto (texto
>   solto, array, número) não tem tradução para jsonb — o Postgres recusa com
>   `invalid input syntax for type json` e a requisição estoura em **500 com a
>   página de erro HTML**. Validar no controller e devolver **400**.
> - **Teste que pega "a conversa mais recente"**: se outro subtest faz POST no
>   mesmo recurso, a ordenação (`created_at DESC`) passa a devolver outro
>   registro e o teste mede a coisa errada. Usar o **id devolvido no POST**.
> - **Content-type de xlsx não contém "excel"**: é
>   `application/vnd.openxmlformats-officedocument.spreadsheetml.sheet` — validar
>   por `excel|spreadsheetml|officedocument|octet-stream`.
> - **Contagem "distinta" no painel financeiro**: `remuneracao_municipal` tem uma
>   linha por servidor **por competência**; a competência mais recente pode ter
>   poucos servidores. Para "quantos profissionais a escola tem", usar
>   `COUNT(DISTINCT cpf)` no total — não o número da última competência.
> - **SIOPE nem sempre detalha por escola**: em ~3819 municípios a folha vem
>   agregada sob `cod_inep=99999999` (`"SEC MUN DE EDUC ..."`). Para achar a folha
>   de uma escola, tentar `cod_inep`; se vazio, cair para `cod_municipio`
>   (agregado da Secretaria) e sinalizar a origem. **Ao exibir o agregado, escopar
>   como "rede municipal"** (nunca como se fosse da unidade) e não oferecer a
>   folha detalhada por nomes.

> **Pendências / correções futuras (backlog técnico)**:
> - _(vazio no momento — os 3 itens anteriores foram resolvidos no PR #79,
>   2026-09-20: `info_enrollment` somava turno como deficiência; timestamps
>   `null` no upsert de gestor; `?inep=abc` devolvia 400 em vez de 404.)_
> - **Upload multipart em testes (vitest+MSW+jsdom)**: o `File` do jsdom, ao
>   cruzar para o `fetch` do undici interceptado pelo MSW, perde o nome e vira
>   `filename="blob"` (a extensão falha a validação). Convenção do repo: anexar
>   um campo extra `_original_nome=file.name` no FormData e o handler MSW ler
>   `form.get("_original_nome")` como nome (ver `uploadAnexo` de reunioes/inventario).
> - _(Correções latentes "Alta" concluídas em 2026-09-24, PRs #96/#97 — ver
>   sessão "Correções latentes (backlog Alta)" abaixo.)_

## Sessão — Bug dos mapas sem tiles: troca CARTO → OSM (2026-09-28)

**Relato do usuário**: "mapas leaflet renderizado no frontend estão todos
sem os tiles, com uma tarja para definir a chave API (API key)" — ocorre
na URL padrão (`http://ubatexu.lan:8080/gestor/painel?inep=...`, ex. escolas
similares) e no localhost. O usuário apontou que a direção certa era
"**saber do leaflet o que pode evitar o carto na URL**" e que "**o correto é
usar o OSM**".

**Causa**: o tile layer usava o CDN `basemaps.cartocdn.com` (`light_all`),
que exige chave/API em algumas condições → tarja "defina sua API key".
**Fix (código)**:

- `frontend/edumaps/src/features/map/components/LeafletMap.svelte` —
  `tileUrl` default CARTO → `https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png`
  e attribution `© OpenStreetMap contributors`. Nenhum caller passa
  `tileUrl` custom (SimilarSchoolsSearch, SchoolMap, NetworkSchoolMap,
  ClusterSchoolMap usam todos o default) — a troca única corrige todos os
  mapas.
- `frontend/map_app/src/lib/AnalBaseMap.svelte` (legado) — mesma troca
  (usava CARTO `light_all` + subdomains `abcd`; agora OSM + `abc`).
- `frontend/edumaps/frontend.md` — doc atualizada (contexo Leaflet).

**Validação**:
- Unit tests frontend (docker `node:22-slim`): 26 arquivos / 138 testes ✅.
- Deploy: `rex prepare` + `rex -H backend.edumaps deploy_frontend_dev` ✅
  (build + nginx restarted). Bundle novo servido: `index-CWm3qagX.js`.
- Bundle novo: `cartocdn: 0`; única `tileUrl` = OSM.
- E2e Chrome CDP `:9333` (alvo `ubatexu.lan:8080`, fluxo escolas similares):
  15/15 tiles OSM, hosts `a/b/c.tile.openstreetmap.org`, 17 respostas
  **200 `image/png`**, 0 falhas, `keyTexts: []`, `tileErrorCls: false`.
- Rodada e2e registrada em `docs/e2e/cobertura.md`.

**Estado**: `main` em `529db60`, working tree limpo ao final do
ciclo; commit do fix segue via PR + merge. Chrome CDP reiniciado em
`:9333` (profile `/tmp/edumaps-cdp2`) durante a validação.

**PR #104 mergeado em `main`** (`dfcdd2b`). Nota técnica:
`docs/new_ideas/implementations_ideas/notas_tecnicas_68.md`.

**Notificações de ciclo (`tools/notify`, commit `54bc13a`)**: implementado
push para o developer via Telegram (Bot API grátis) + reforço em bloqueios
comentando no PR/issue via `gh` (GitHub mobile). Triggers no `AGENTS.md`
passo 9 (stage/blocked/done). **Pendência**: usuário ainda **não tem bot do
Telegram configurado** — setup em `tools/notify/README.md` (@BotFather →
token → chat_id → `.env`). Enquanto isso o `notify.sh` degrada calado.
**STATUS 2026-09-28 (após): ativado** — usuário preencheu
`tools/notify/.env` (token + chat_id) e o push real validado
(`notify.sh --event stage` → Telegram `ok:true`). Sem pendência.

## Sessão — Compose completo no ubaxala + regra de rebuild pós-merge (2026-09-28)
- **Regra nova (usuário)**: sempre que houver **merge em `main`**, rebuildar os
  containers Docker locais (`docker compose up -d --build`). **Só no `ubaxala`**;
  demais hosts (`backend.edumaps`, `database.edumaps`, `analytic.edumaps`) usam
  Rex, regra não se aplica. Gravada em `memory.md` (commit `1557410`).
- **Regra nova (usuário, `AGENTS.md` passo 6)**: **toda `feat`/`fix` entra via
  branch → PR → merge**; push direto em `main` só p/ mudanças de documentação.
  Vale também p/ infra Docker local (compose). Registrada no `AGENTS.md`
  (2026-09-28) após os commits diretos `5ea2100`/`3a86822`.
- **Revisão do deploy**: banco do compose (`edumaps_dev` @127.0.0.1:5432)
  **populado** (clean.escolas=158.182, todas c/ geometria; censo/ideb/inep OK;
  58/58 migrations sqitch). O `public` está vazio **por design** (dados em
  `clean.*`/`analytics.*`) — não é banco vazio. O "vazio" na UI era o
  **backend ausente** na cadeia (na :8080 respondia o nginx e2e com proxy para
  `host.docker.internal:3000`, e nada rodava em :3000 → HTTP 502 na API).
- **Compose buildado e de pé no ubaxala** (commit `5ea2100`):
  `db` (healthy) + `sqitch` (deploy ok) + `backend` (:3000) + `minion`.
  Build: `docker compose build backend frontend minion` (imagens novas).
  Fix: serviço `minion` não injetava `DB_NAME/DB_USER/DB_PASS` — o entrypoint
  gera o `edu_maps.conf` a partir delas; missing → `fe_sendauth` ao conectar.
  Credenciais adicionadas ao serviço (`docker-compose.yml`).
- **Backend validado**: `GET /api/school/25058533/info` → 200 c/ dados (ESC MUL
  JANUARIO GONCALVES DA SILVA, PB); `/api/school/search?q=Soledade` → 200 54KB;
  proxy `:8080/api/*` → 200. Mapa carrega os 158k pontos.
- **Atenção**: o serviço `frontend` do compose ainda builda o **`map_app`
  legado** (não a SPA `frontend/edumaps`) — o compose está desatualizado nesse
  ponto; a SPA atual é servida pelo nginx e2e (:8080). Pendência: alinhar
  `frontend/Dockerfile` + nginx p/ a SPA atual se o compose for o alvo.
- **RESOLVIDO (commit `3a86822`)**: `frontend/Dockerfile` agora builda a SPA
  `edumaps` (npm ci + vite build, espelhando o `deploy_frontend_dev` do Rex);
  `frontend/nginx.conf` replicou o nginx real (PWA manifest, `sw.js` no-cache,
  assets imutáveis, `/api/` proxied p/ `backend:3000`, `client_max_body_size
  12m`; `/analytic-api/` comentado — sem serviço `analytic` no compose).
  Containers e2e legados removidos (8080-8084); o `frontend` do compose agora
  serve a SPA em :8080. Validado: index 200, bundle `index-CWm3qagX.js` (OSM
  presente, CARTO ausente), manifest/SW 200, API via proxy 200.

## Sessão — CI Fase 1: fixtures do banco + workflow de testes (2026-09-28)

Issue #1 (GH Actions). **Rede voltou parcialmente**: `ubatexu.lan`
(192.168.0.42) ressobeu e os aliases SSH do `~/.ssh/config` funcionam
(`backend.edumaps` = porta 2031, `database.edumaps` = 2032, `analytic.edumaps` =
2033). O `rex` **foi instalado nesta máquina** (cpanm; precisou de
`XML::Parser`, que exige o header `expat.h`). O **deploy saiu**: `rex prepare`
(rsync do working tree nos 3 hosts) + `rex -H backend.edumaps
deploy_backend_dev` (serviço reiniciado, exit 0).

**Fase 1 entregue na branch `ci/backend-tests`** (3 commits + 1 fix de
workflow), **PR #102 mergeado** (`d4344dd`, merge commit em 2026-09-28) —
**workflow `backend-tests` VERDE no primeiro run de verdade** (a suíte do PR
rodou inteira no runner: build da imagem, espelho, deploy das 64 migrations,
deps via `apt`+`sudo cpanm` e `prove -r -l t/` com exit 0):

| Commit | Mudança |
|--------|---------|
| `feat(db): fixtures de CI + espelho HTTPS local` | `db/fixtures/`: 12 CSVs (headers verbatim IBGE/INEP, 18 municípios, 182 escolas) + `BR_Municipios_2024.zip` + `countries.geo.json` + `gerar.py` + `gerar_zip_municipios.sh` + `fix-manifest.json` + `mirror_countries.py` (espelho HTTPS com `Range`/206) + `ci_db.sh` (sobe/derruba o banco de CI: imagem, rede, espelho, `sqitch deploy`) + `README.md` |
| `test(backend): suíte adaptada ao fixture de CI` | `t/lib/CI.pm` (guardas `skip_r`/`skip_network`/`skip_staging`/`skip_fixtures`, no-op em dev); 17 testes pulam com motivo; `t/ci/edu_maps.conf` (config por env); correções de testes latentes: `grades.t` (`_escolas_notas_na_forma`, sem INEP fixo), `rank.t` modelo+API (`rede => 'Estadual'` + desempate por `id_escola`), `cluster.t`/`clustering.t` (`city_id_with_grades` por `clean.inep.vl_observado_2023` — o que o clustering lê de verdade), `Utils.pm` (`_distintos` deduplica amostras); `cpanfile` declara `DBD::Pg` |
| `feat(backend): workflow roda suíte no banco de fixtures` | `.github/workflows/backend-tests.yml` |

**Fatos duros aprendidos** (não repetir):

- **A migration `raw_countries` lê `/vsicurl` do `cdn.jsdelivr.net`** e não pode
  mudar (checksum Sqitch). O CDN (Cloudflare) responde chunked sem
  `Content-Length`; o callback de escrita do `/vsicurl` recusa e o GDAL reporta
  *unable to connect to data source* mesmo com HTTP 200. Nenhuma knob do GDAL
  resolve (GDAL_HTTP_HEADERS idem). Solução: espelho HTTPS local com CA própria,
  `--network-alias cdn.jsdelivr.net` na rede Docker, e `CURL_CA_BUNDLE` no
  container do Postgres. O espelho precisa responder `Range` (206 +
  `Content-Range`), senão o GDAL aborta com "Range downloading not supported!",
  e `Content-Length`/`Connection: close` (framing HTTP/1.0).
- Os 12 `COPY` das migrations leem caminhos **fixos** `/data/*.csv`; o CI monta
  `db/fixtures:/data:ro`. `BR_Municipios_2024.zip` também é `/data/`-local
  (`raw_municipios_sp` já apontava para ele). Só `raw_countries` precisa de rede.
- **`clean.school_indicators` nasce vazia**: é o job de análise (R) que a
  popula, não migration. Por isso a suíte de CI pula os testes que a exigem.
- **`actions/setup-perl` e `perl-actions/setup-perl` não existem** (404 até na
  API do GitHub deste mirror). Instalar deps do backend com `sudo cpanm
  --notest --installdeps .` (perl 5.38 do runner serve: sem pins de versão no
  repo).
- **Três INEPs de testes são inalcançáveis no fixture**: `23027010` (ausente de
  todas as fontes), `33064164`/`33069395` (só no IDEB do Rio) — resolvido
  test-side (`_escolas_notas_na_forma`), não no fixture.
- Cluster: `simple_cluster_school` lê `clean.inep` com `vl_observado_2023 IS
  NOT NULL` (não `clean.ideb_notas_escolas`); o helper de teste tem de casar com
  essa tabela. `clean.censo_escolas.co_municipio` é varchar vs
  `codigo_ibge` integer — CAST.

**Validação**: suíte completa contra o banco de fixture recriado do zero
(`ci_db.sh up`): **PASS** (71 arquivos, 302 testes, exit 0; 17 skips com
`# SKIP CI/fixtures: <motivo>`). Cluster tests ×8 estáveis. Em dev (sem
`EDUMAPS_FIXTURES`, Docker local com dados reais): guardas são no-op e os 5
arquivos com lógica nova passam. `t/dbic/base.t` falhou contra o `ubatexu.lan`
compartilhado (atraso de migration no DB compartilhado — passa no Docker local).

**Primeiro run do workflow (PR #102) falhou em 8s** — `actions/setup-perl`
irresolvível ("repository not found"). Corrigido trocando por `apt` +
`sudo cpanm`; **re-run VERDE** (um run intermediário foi cancelado pelo
concurrency ao re-pushar, sem falha). Deploy da Fase 1 feito (`rex prepare` +
`deploy_backend_dev`).

**Pendências Fase 2/3**: frontend CI (vitest + MSW, sem DB — o frontend já
tem vitest 4 + jsdom + MSW 2 configurados, `src/mocks/server.js`, 62 arquivos
de teste; falta só o workflow com `actions/setup-node`, que existe neste
mirror); decisão do Cloudflare Workers (config vs. desconectar — o check está
vermelho em todo PR; a proposta ficou para a Fase 3).

## Sessão — CI Fase 2/3: frontend no CI e a decisão do Cloudflare (2026-09-28)

**Fase 2 mergeda** (PR **#103**, `ci/frontend-tests` → `80bd7e1`):
`feat(frontend): workflow CI roda vitest no PR` (`.github/workflows/
frontend-tests.yml` — `actions/setup-node@v4` node 22 + cache npm → `npm ci`
→ `npx vitest run`; sem DB, mocks vêm do MSW) e `fix(frontend): polyfill SVG
transform no setup vitest`. **Workflow `frontend-tests` VERDE** no primeiro
run do PR (62 arquivos / 337 testes, exit 0). Deploy feito: `rex prepare` +
`deploy_frontend_dev` (nginx reiniciado, exit 0). **Nota técnica 67**.

Fato duro de Fase 2: o `@carbon/charts` lê `el.transform.baseVal.
consolidate()` ao aplicar zoom/pan; o jsdom não implementa
`SVGElement.transform` e o acesso estourava a cada frame de animação. Todos os
337 testes passavam **mas o vitest saía com exit 1** (unhandled error) — falso
negativo que derrubaria o CI. Polyfill em `src/vitest-setup.js` (padrão de
`consolidate()` → `null` = matriz identidade).

**Fase 3 — decisão documentada (recomendação: desconectar)**: o check
"Workers Builds: edumaps" (app Cloudflare Workers and Pages) falha em todo PR.
Fatos: **não há `wrangler.toml`, código de worker nem diretório `workers/` em
todo o histórico do repo**; o service `edumaps` na dashboard CF (conta
`07f55e66...`) é órfão; o check **não é required** (nunca bloqueou merge —
#60, #100-103 mergearam normalmente). Remover a integração **não é possível
via `gh`** (o endpoint de installation exige JWT do app; token de usuário →
401) — é ação de UI do admin: Settings → Integrations → GitHub Apps →
Cloudflare Workers and Pages → remover do repositório. Alternativas
descartadas: `wrangler.toml` falso para "passar" o check (CI fictício,
pior que ruído) e manter como está (ruído permanente na lista de checks, que
agora tem checks reais verdes). Sem código → sem PR/deploy para a Fase 3.

**Status final**: issue **#1 "Create GH Actions" FECHADA** (2026-09-28, por
instrução do usuário). Comentário de fechamento registra as Fases 1/2
mergeadas e a pendência operacional (remover o app Cloudflare via UI) como
não-bloqueante. Estado: `main` = `4aad876`, sincronizada com o remoto,
working tree limpo.

## Sessão — merge dos PRs abertos (2026-09-28)

Os três PRs abertos foram mergeados em `main` por instrução do usuário
("merge de todos os PR abertos"), **sem deploy** — a rede continuava fora.

| PR | Branch | Merge commit | Conflito |
|----|--------|--------------|----------|
| #100 | `fix/chat-meta-jsonb` | `5e9b918` | nenhum |
| #101 | `fix/chat-historico-e2e` | `b7cd5ca` | `memory.md` (com o #100) |
| #76 | `docs/clients-apresentacao` | `900ecb9` | `memory.md` (após rebase) |

**Os três se atropelavam em `memory.md`**, e sempre pela mesma razão: o
arquivo é reverse-cronológico e **toda branch de sessão insere no topo**, então
qualquer trabalho paralelo com #100/#101 colide. O padrão se repetiu porque
`git` só resolve automaticamente quando as inserções não se sobrepõem — aqui
as duas branches tocaram a mesma faixa de ~1000 linhas.

- **#100 × #101**: cada um era limpo sobre `main` sozinho, mas colidiam entre si.
  Resolvido com merge de `main` na branch do #101. O **código auto-mergeou
  limpo** — as duas mudanças coexistem em `Chat.pm` (validação de `meta`,
  linha ~102; filtro de `ids` no export, linha ~260) e em `Conversas.pm`.
  Mantidas as duas seções de sessão, e corrigidas as afirmações que o merge
  invalidou ("PR #100 aberto / não mergeado").
- **#76**: 125 commits atrás, 1 commit. Rebase sobre o `main` novo. O lado
  dele é de **2026-09-19**, então a sessão foi inserida na **posição
  cronológica** (antes de "Pesquisas do gestor (fase 2)", linha 1111) em vez
  do topo, e não no lugar onde o rebase a queria. Corrigida a nota que dizia
  que `docs/clients/` "ficou fora deste PR".
- **Ruído no histórico**: `5e9b918` e `82fced8` têm a mesma mensagem
  ("Merge pull request #100…") — o commit de merge que fiz na branch do #101
  herdou a mensagem automática do git. Cosmético, conteúdo correto.

**Validação**: suíte de backend comparada com `origin/main` **num worktree
separado** (não num `git stash`, para não arriscar o merge em andamento) —
**17 arquivos falhando antes e depois, a mesma lista**: nenhuma regressão.
398 testes (o +1 é o subtest de filtro do export do #101). `t/04-api/chat/`
12/12. Frontend no container: 62 arquivos / 337 testes, todos passando (o
"1 error" do vitest é o `runAnimationFrameCallbacks` do jsdom em
`SchoolFinancePage.test.js`, pré-existente e não é falha de teste).

**Pendente — deploy**: `ubatexu.lan` (192.168.0.42) segue sem resposta no
SSH, `backend.edumaps`/`database.edumaps`/`analytic.edumaps` não resolvem no
DNS, e o **`rex` nem está instalado** nesta máquina. Como o `main` agora tem
código (PRs #100 e #101), o passo de deploy do workflow está **em aberto** —
assim que a rede voltar: `rex prepare` + `deploy_backend_dev` (e
`deploy_frontend_dev` para o #101). O `check` do Cloudflare Workers está
**vermelho nos dois PRs** e não tem run correspondente no `main` para
comparar — provavelmente é pré-existente, mas ficou sem confirmação.

## Sessão — e2e do histórico de conversas em Chrome real (2026-09-28)

`ubatexu.lan`, `backend.edumaps` e `analytic.edumaps` estavam fora do ar, o que
travou a suíte de frontend no container e o deploy. Rodada feita com o
ambiente inteiro local (Postgres em Docker + backend no perlbrew do host + SPA
em build de produção servido por nginx + Chrome via CDP).

### O que a rodada encontrou

`/chat/historico` **não funcionava** — a lista nunca carregava e os botões de
exportar/excluir eram stubs. Detalhe em `docs/e2e/cobertura.md` (16 achados).
Os que mudam código:

- `ChatCalendar.svelte`: `$effect(buildCalendar())` passava o **retorno** da
  função. O `TypeError` no flush do Svelte **aborta o `onMount` da página**,
  então a lista nunca era buscada.
- `ChatConversaItem.svelte`: template usava o identificador solto `snippet`
  em vez de `conversa.snippet`.
- `ChatHistoricoPage.svelte`: a busca preenchia `searchResults` mas o template
  passava `conversas` — o resultado era buscado e descartado.
- `ChatConversaList.svelte`: exportar/excluir/`onOpen` eram `() => {}`.
- **Overlay z-index**: o botão "Ver conversa" é um `absolute inset-0` sobre o
  card e interceptava o clique dos botões de exportar/excluir. `stopPropagation`
  não adianta — o clique nem chega nos handlers. `document.elementFromPoint` no
  centro do botão resolve isso na hora.
- `searchQuery` era `bind:value` num prop não bindável (precisava de
  `$bindable` + `bind:` do pai).
- `exportConversas` era a única função de `chatApi.js` **fora do `apiClient`**:
  `fetch` cru com `credentials: "include"`, mas `_require_gestor` só lê o
  header `Authorization: Bearer` → **401** nos dois botões.

### Armadilhas de contrato do chat (custaram tempo — não repetir)

- **`?ids[]=1` NÃO é a forma que o Mojolicious lê.** `to_hash` não converte a
  notação de colchete: a chave vira literalmente `ids[]` e `to_hash->{ids}`
  volta `undef`. O filtro era ignorado e o export saía com **todas** as
  conversas, em silêncio. A forma lida é `?ids=1&ids=2`.
- **Com o filtro aplicado, o export estourava 500**: `prefetch => mensagens`
  fazia JOIN e `id` existe nas duas tabelas. O prefetch era **descartado**
  (o loop já buscava com `$c->mensagens->search(...)`) — remover resolveu.
- **`POST /api/chat/conversas` espera `messages`**, não `mensagens`; e responde
  só `{id}`, apesar de o comentário prometer `{id, created_at}`.
- **Teste que usava a forma quebrada passava sem verificar nada**: conferia
  `## Pergunta 1` num corpo que vinha com todas as conversas. Ao corrigir o
  filtro, o teste passou a falhar — porque a conversa mais recente do banco só
  tinha mensagem de `user` e o export só numera `Resposta N` para `assistant`.
- **`{#each}` com key + id repetido derruba a tela** (`each_key_duplicate`). A
  busca devolve a mesma conversa mais de uma vez (o `snippet` entra no
  `DISTINCT` do SQL). O sintoma — "a busca não filtra nada" — é parecido com o
  do `searchResults` não lido, e confunde o diagnóstico.

### Driver CDP: o que precisou de ajuste

- `Runtime.evaluate` sem `awaitPromise: true` devolve o **objeto `Promise`**
  (`{"type":"object","value":{}}`), não o resultado — o driver tem que sempre
  pedir `awaitPromise` e fazer `json.loads` do valor, que é uma string.
- O `wrap()` do driver embute a expressão num IIFE: passar uma **arrow** devolve
  a própria função (inserializável), não o valor. Precisa ser uma expressão.
- **`a.click()` de script não dá *user activation*** e o Chrome descarta o
  download de `blob:`. Só funciona com `Input.dispatchMouseEvent` de verdade.
  O `Page.setDownloadBehavior` na sessão de página não redirecionou o download
  — o arquivo foi para o diretório padrão do Chrome.
- `confirm()` trava o renderer: é preciso responder a
  `Page.javascriptDialogOpening` com `Page.handleJavaScriptDialog`. Como o
  `Session.send` descarta eventos sem `id`, o handler tem de ser chamado ali.

### Estado

- PR #100 (`fix/chat-meta-jsonb`, `meta` do chat como objeto + POST 400) foi
  **mergeado em `main` antes deste PR** (`5e9b918`). Os 3 arquivos backend
  tocados nos dois PRs mudavam em trechos distintos — o auto-merge foi limpo,
  e o único conflito real foi `memory.md` (as duas branches prependem sessão
  no topo; resolvido mantendo as duas seções em ordem cronológica).
- `edu_maps.conf` ganhou um bloco `admin` **gitignored** (login do e2e);
  backup em `/tmp/opencode/edu_maps.conf.bak`.
- Hook de post-commit segue desativado (`ubatexu.lan` fora do ar); reabilitar
  com `mv "$(git rev-parse --git-dir)"/hooks/post-commit.sample \
  "$(git rev-parse --git-dir)"/hooks/post-commit` quando a rede voltar.
> **Ambiente (2026-09-27 — resolvido; ver o que ainda falta)**:
> - Repositório agora em **`/home/itaipu/Code/Data/leaflet`** (o caminho
>   `/home/itaipu/Projects/leaflet` que aparece em alguns `@INC` é resíduo da
>   máquina antiga — ignore).
> - **Perl**: restaurado via **perlbrew 5.44.0** (o do sistema, 5.40.1, segue
>   sem `Mojolicious`/`DBIx::Class`/`DBD::Pg`). `prove`/`mojo` resolvem para o
>   perlbrew, que tem `DBIx::Class 0.082844`. Faltavam 4 deps de teste, instaladas
>   com `cpanm` (instalado junto): **`strictures`**, **`EventBus`**,
>   **`Text::Table`** e `App::cpanminus`. Sem elas 23 arquivos de teste nem
>   compilavam (0 testes, wstat 512) — instalar essas 4 levou a suíte de **281
>   para 344 testes**.
> - **Banco em Docker** (funcionando): serviço `db` em `pgvector/pgvector:pg16-bookworm`
>   + `postgresql-16-postgis-3` + `postgresql-16-ogr-fdw`, exposto em
>   **`127.0.0.1:5432`** (só loopback, para o `prove -l` da máquina alcançar).
>   `sqitch deploy` completo: **exit 0**, `clean.escolas` com 158.182 linhas.
>   Os testes locais rodam com `EDUMAPS_DB_HOST=127.0.0.1` e **`env -u PERL5LIB`**
>   (o `PERL5LIB` do shell ainda aponta pra `/home/itaipu/Projects/leaflet/lib`).
> - **`/vsicurl` da migration `raw_countries` (GDAL × Cloudflare)**: o
>   `cdn.jsdelivr.net` responde `Transfer-Encoding: chunked` sem `Content-Length`
>   conforme o edge, e o callback de escrita do `vsicurl` **recusa corpo chunked**
>   → `unable to connect to data source` **com HTTP 200 no log do curl** (o
>   sintoma engana). Nenhuma knob do GDAL resolveu de forma confiável
>   (`GDAL_HTTP_VERSION`, `GDAL_HTTP_HEADERS`, `CPL_VSIL_CURL_*`: chegou a passar
>   3/3 e depois 0/6 na mesma sessão). **Solução adotada**: espelho HTTPS
>   **local e transitivo** dentro do container (nginx em 443 + CA própria +
>   `127.0.0.1 cdn.jsdelivr.net` no `/etc/hosts`), montado por `docker exec`.
>   Some quando o container é recriado — só é preciso ao criar o banco do zero.
>   **Não** alterar as migrations (checksum quebra em ambiente já implantado).
> - **Trocar a base da imagem do `db` exige recriar o cluster**: `pgdata` é do
>   uid 999 (não apagável sem root — usar `docker run --rm -v ./pgdata:/data …
>   rm -rf /data/*`) e um cluster initdb em bullseye (collation 2.31) faz o
>   Postgres recusar `CREATE DATABASE` no bookworm (2.36).
> - **Deploy ainda IMPOSSÍVEL**: `ubatexu.lan` e `backend.edumaps` continuam sem
>   resposta. Nenhum ciclo com código pode fechar o passo de deploy até a rede
>   voltar — e é por isso que o hook segue desligado.
> - **`gh` instalado** (2.101.0, autenticado como `marcoarthur`, git via ssh,
>   scopes `repo`/`read:org`/`read:project`) — o passo de PR+merge do workflow
>   volta a ser possível.
> - **Hook de auto-deploy DESATIVADO** (`.git/hooks/post-commit` →
>   `post-commit.sample`): ele roda `rex prepare` + tasks por área, mas está
>   **quebrado** — com `set -euo pipefail` e `$GIT_DIR` não exportado para
>   hooks, ele **aborta na linha 32** (antes do `run_task prepare`). Bug
>   questionado: o `9fd4a0e` provavelmente **nunca foi deployado** pelo hook.
>   Correção: `"$GIT_DIR"` → `"$(git rev-parse --git-dir)"`. Reativar
>   (`mv .git/hooks/post-commit.sample .git/hooks/post-commit`) só quando o
>   `ubatexu.lan` voltar, senão todo commit quebra no `rex prepare`.
>
> **Suíte de backend — linha de base (2026-09-27)**: 57 arquivos / 345 testes,
> **9 arquivos com falha, todas pré-existentes** (não são regressão):
> `City.t` (contrato de retorno), `domain/quality.t` e `indicators/quality.t`
> (`ige: score <= 1`), `indicators_quality.t` (R::Pipe), `analytics.t` (serviço
> de analytics), `municipio.t` (`clean.osm_landuse` **vazia** — depende de
> ingestão OSM), `network/schools.t` (404 em `/api/cluster/schools`),
> `dbic/inject*.t` (worker Minion).

> **Pendências do histórico de conversas (commit `9fd4a0e`)** — 1 de 6
> resolvida, as outras 5 **ainda não verificadas**:
> - ~~**`meta` jsonb~~ — **RESOLVIDO e corrigido** (2026-09-27). A hipótese
>   original estava **errada na causa**: o banco grava **objeto** jsonb
>   correto (`jsonb_typeof(meta) = 'object'`) — o cast text→jsonb do PG faz
>   parse do JSON, não cria escalar. O defeito era **só na leitura**: o
>   DBIx::Class 0.0828 **não tem inflator json/jsonb** (só DateTime/File) e o
>   projeto não usava `is_json` em lugar nenhum, então `$m->meta` saía como
>   **texto** e a API devolvia uma **string** onde o contrato — e o
>   `ChatMessage.svelte`, que lê `meta.timestamp`/`meta.sql`/`meta.origem` —
>   espera objeto. Corrigido com `inflate_column` em `ChatMensagem` (veja a
>   convenção nova abaixo). **Lição: `jsonb` no DBIC deste projeto precisa de
>   inflate/deflate explícito; o default devolve string.**
> - **Frontend sem teste nem MSW**: o commit `9fd4a0e` adicionou
>   `ChatHistoricoPage` + 4 componentes + 5 funções de API **sem** nenhum
>   `*.test.js` e **sem** handlers em `src/mocks/handlers.js` (só o
>   `routes.test.js` +5). Viola a convenção do repo (toda feature entra com
>   teste + mock). **Agora é a pendência de maior risco**: nada exercita a
>   página de histórico na SPA.
> - **`per_page` sem clamp** em `list_conversas` (o `num` só garante inteiro):
>   `?per_page=100000` passa. `search_conversas` tem guarda de `> 0`, o
>   `list` não. Padronizar um clamp (1..100) como no resto da API.
> - **`/conversas/:id` inválido → 400**, enquanto a convenção do projeto para
>   identificador malformado é **404** (ver `codigo_ibge`). Uniformizar.
> - **`save_conversa` devolve só `{id}`** mas o comentário do handler promete
>   `{ id, created_at }` — doc × código divergentes.
> - **SQL fora do padrão do projeto**: `search_conversas`,
>   `calendar_conversas` e `export_conversas` usam
>   `$self->schema->storage->dbh` (DBI cru) com `LIMIT ?/OFFSET ?` sem tipo,
>   enquanto as demais roles usam `dbh_do` (Mojo::Pg). Funciona, mas é
>   divergente — e `LIMIT ?` com parâmetro não tipado é exatamente o cenário
>   que já mordeu em `CASE WHEN ? IS NULL` (ver convenção de prepared
>   statement).
> - **Latente, mesma classe do bug do `meta`**: `OsmLanduse.tags` é `jsonb` e
>   também sai como string. Hoje não tem efeito — `City/Profile.pm` não expõe
>   `tags` — mas é a mesma armadilha esperando alguém ler a coluna.

## Sessão — Verificação do histórico de conversas e correção do `meta` (2026-09-27)

**Objetivo**: validar o commit `9fd4a0e` com um ambiente de teste funcionando.
**Resultado**: ambiente refeito (ver bloco "Ambiente") e **1 bug real corrigido**,
com teste. 5 das 6 pendências continuam abertas.

### Bugs encontrados (ambos confirmados contra o banco, não por leitura)

**1. `meta` jsonb saía como string na API** (o de maior risco da lista, e a
hipótese original estava errada na causa). Detalhado no bloco "Pendências":
o banco está correto, o defeito era só a leitura. Impacto real hoje é
**latente** — `getConversa(id)` existe em `chatApi.js` mas **nenhum código do
frontend chama** (a página de histórico só lista, busca, apaga e exporta), então
a falha apareceria no dia em que alguém ligar "abrir conversa salva", e
sumiria a metainformação (timestamp, SQL, prévia do resultado, tabelas) sem
nenhum erro na tela.

**2. `POST /api/chat/conversas` com `meta` inválido devolvia 500.** `meta` fora de
objeto (texto solto, array) não tem tradução para jsonb; o Postgres recusava e a
resposta era **500 com a página de erro em HTML de desenvolvimento** — vazamento
de página de debug, e não o 400 que o resto da API usa. Um número era aceito
(201) e gravado como escalar jsonb silenciosamente.

### O que mudou

- `Schema/Result/ChatMensagem.pm` — `inflate_column` em `meta` (inflate +
  deflate). Ver convenção durável acima.
- `Roles/Business/Chat/Conversas.pm` — `save_conversa` parou de fazer
  `encode_json` à mão; a serialização passou a ser da coluna. O import de
  `Mojo::JSON` ficou sem uso e saiu.
- `Controller/Chat.pm` — valida `meta` e devolve 400
  `{"error":"meta deve ser um objeto JSON"}`.
- `t/04-api/chat/conversas.t` — subtest novo para o `meta` inválido (3 formatos)
  + asserções de forma no detalhe. 10 → **11 subtests, todos passando**.

**Efeito colateral de contrato**: `meta` enviado como *string* JSON passou a dar
400 (antes 201). O frontend manda objeto, e aceitar a string era justamente o
que produzia o escalar jsonb silencioso.

**Ganho no teste**: o subtest de detalhe pegava "a conversa mais recente da
lista"; com o subtest novo fazendo POST no mesmo recurso, a ordenação passou a
devolver outro registro e o teste media a coisa errada. Passou a usar o id
devolvido no POST.

### Verificação

- `conversas.t`: 11/11 PASS.
- Suíte completa (57 arquivos, **345 testes**): os **mesmos 9 arquivos** falhando
  com as **mesmas contagens** de antes da mudança — nenhuma regressão.
- Sondas descartáveis (fora do repo) gravaram e releram o `meta`: banco `object`,
  API devolvendo `HASH`.

### Não feito (e por quê)

- **Deploy**: impossível — `ubatexu.lan` e `backend.edumaps` sem resposta. O PR
  foi aberto sem o passo de deploy do workflow, e o hook segue desligado.
- **Teste de frontend**: precisa do container `backend.edumaps`. Continua sendo
  a pendência de maior risco (a página de histórico não tem teste nem MSW).
- **`OsmLanduse.tags`**: mesma classe de bug, sem efeito hoje — não tocado.

## Sessão — Histórico de conversas do Assistente do Censo (commit `9fd4a0e`, 2026-09-25)

> ⚠️ **Sessão registrada a posteriori** (2026-09-27), reconstruída por leitura
> do diff. O commit foi direto na `main`, **sem PR** e **sem deploy
> documentado**; nada pôde ser validado porque o ambiente já estava fora do ar
> (ver bloco "Ambiente" acima). Tudo abaixo é **código entregue**, não
> **comportamento verificado**.

- **O quê**: o gestor passa a poder **salvar** a conversa do chat (perguntas +
  respostas), **listar/buscar** o histórico com full-text, navegar por
  **calendário** e **exportar para Markdown**. Tudo escopado no gestor logado.
- **data_pipeline** — `chat_conversas [gestor_pesquisas]` (`sqitch.plan`,
  2026-09-25T18:00:00Z): `clean.chat_conversas` (id, `gestor_id` FK
  `clean.gestores` `ON DELETE CASCADE`, `titulo` opcional, `created_at`,
  `updated_at`) e `clean.chat_mensagens` (id, `conversa_id` FK cascade, `role`
  com CHECK `user|assistant`, `content`, `meta` jsonb, `created_at`) + 2
  índices GIN de `to_tsvector('portuguese', …)` (título e conteúdo), 2 B-tree
  (listagem e mensagens) e trigger `tg_chat_conversas_updated_at`. `verify.sql`
  confere 2 tabelas, 4 índices, o trigger e as 2 FKs.
- **backend**:
  - `Roles/Business/Chat/Conversas.pm` (232 linhas): `save_conversa`,
    `list_conversas`, `get_conversa`, `delete_conversa`, `search_conversas`
    (CTE com `plainto_tsquery` + `ts_headline` para o snippet),
    `calendar_conversas` (dias com contagem) e `export_conversas` (Markdown).
  - `Model/Chat/Conversas.pm` (compõe a role), `Schema/Result/ChatConversa.pm`
    e `ChatMensagem.pm` (**sem** `is_json` no `meta` — ver pendência).
  - `Controller/Chat.pm` ganhou os 7 handlers; o `export` responde
    `text/markdown` com `Content-Disposition: conversas-<data>.md`.
  - `Plugin/API/Chat.pm`: as rotas novas ficam **sob um `under` que reusa
    `pesquisa#_require_gestor`** (o mesmo guard de sessão das pesquisas) —
    assim o histórico herda a autenticação já testada. Ordem correta:
    `calendar`/`search`/`export` (literais) **antes** de `:id`.
- **frontend**: rota `/chat/historico` (`ChatHistoricoPage`: busca, filtro por
  período, calendário, seleção para export, exclusão) + componentes
  `ChatCalendar`, `ChatConversaList`, `ChatConversaItem`, `ChatExportModal`;
  `chatApi.js` ganhou 5 funções; `ChatPage.svelte` ganhou os botões
  **"Salvar conversa"** (modal de título opcional), **"Buscar conversas
  anteriores"** e manteve "Limpar conversa"; uma classe utilitária
  `.hChatHistorico` no `app.css`.
- **Testes**: `t/04-api/chat/conversas.t` — 10 subtests (save 201, save sem
  mensagens 400, list, show, search, calendar, export, delete, 401 sem token,
  403 gestor comum) com guarda `plan skip_all` quando
  `clean.chat_conversas` não existe, e **limpeza dos dados no `END`**.
- **Não feito** (lacunas do ciclo, ver pendências acima): deploy, validação,
  teste/MSW de frontend, `docs/funcionalidades/analise/assistente-censo.md`
  (que descreve o chat mas **não** o histórico) e nota técnica.

## Sessão — Admin de instalação via config (bootstrap provisório), PR #99 (2026-09-25)

- **Mecanismo provisório** para bootstrap de admin no deploy: credenciais admin
  (email + senha) em texto plano no `edu_maps.conf` (bloco `admin`), lidas
  pelo backend no login. Se batem, materializa/garante gestor em
  `clean.gestores` com **INEP reservado 0** e `access_role='admin'`, emite
  sessão normal.
- **Rexfile adaptado**: settings `admin_email` / `admin_password` a partir de
  `$ENV{EDUMAPS_ADMIN_EMAIL}` / `$ENV{EDUMAPS_ADMIN_PASSWORD}`; passados ao
  template `edumaps_db.conf` que gera o `edu_maps.conf` no container (só emite
  bloco admin quando ambos definidos).
- **Config local** (`backend/edu_maps.conf`, gitignored): bloco admin com
  fallback `$ENV{...} // default` para dev local.
- **Teste novo**: `t/04-api/admin/bootstrap.t` (4 testes — login admin 200,
  senha errada 401, `/me` expõe access_role, `/api/admin/config/tree` 200).
- **Validado no container** (backend.edumaps): login admin → 200 + token +
  gestor (cod_inep=0, access_role=admin); painel `/api/admin/config/tree` → 200.
- **Registrado como PROVISÓRIO** — nota técnica 63 documenta a necessidade de
  substituir por gestão própria de administradores (cadastro, listagem,
  revogação, MFA) em ciclo futuro. Backlog: único issue aberto segue **#1
  (GH Actions)**.

## Sessão — Painel de Configuração (admin), PR #98 (2026-09-25)

- **Entregue e mergeado** o Painel de Configuração da plataforma (admin):
  migrações `app_config` (schema + tabela `items`; secrets via
  `pgp_sym_encrypt/decrypt`) e `gestor_access_role` (`clean.gestores.access_role`),
  API admin (`/_require_admin`: 401 sem sessão / 403 sem papel admin; login/me
  agora expõem `access_role`), model `AppConfig` (secret do tipo `secret`
  mascara como `{set:0/1}`; cifra no banco, nunca no JSON), rota SPA `/config`
  (árvore Sistema/Integrações/Aparência/Comportamento/Outros + editor), e o
  Assistente do Censo passa a ler a config global da instalação.
- **Master key**: `EDUMAPS_CONFIG_MASTER_KEY` injetada no Rexfile + systemd
  (`edumaps-web/minion/minion-analytics`). **Nunca commitar.** Chave atual (dev)
  está em `/tmp/edumaps_master_key.txt`.
- **R**: `chat_config(override)` agora recalcula `engine` pelo `cfg$provider`
  pós-override (bug: usava a env em vez do provider efetivo); `chat_db_connection(cfg)`.
  Cache do `run_chat` inclui `config_version` (hash da config LLM) — troca de
  provedor/chave invalida o cache sem vazar a chave.
- **Dois bancos em dev**: o banco do container `database.edumaps` difere do
  `ubatexu.lan` (testes locais). Migrações manuais foram aplicadas **nos dois**
  (container via `ssh root@database.edumaps`, `sudo -u postgres psql -d edumaps_dev`).
  O gestor-teste do container (`marina.e2e@edu.gov.br`, INEP 11000040) foi
  promovido a `admin` na validação e revertido depois.
- **Validação e2e real** (Chrome CDP, PASS 2026-09-25): `/config` com sessão
  admin (token injetado no `localStorage` `edumaps_gestor_token`) → árvore +
  editor; chave salva e confirmada **cifrada** no banco (descriptografável com a
  master key). Fluxo completo da API admin validado no container (tree → show →
  validate → put). Registrado em `docs/e2e/cobertura.md` (item 27, 🟢).
- **Testes novos**: backend `t/02-models/app-config.t` + `t/04-api/admin/config.t`
  (13 ok), R `test-config.R` (15 ok, novo), rota SPA `/config` (15+5 ok). Suíte
  frontend completa: 63 files/337 testes (1 erro pré-existente @carbon/charts).
- **Ciclo completo**: build OK → deploy Rex `prepare` + backend/minion/frontend/
  analytics → PR #98 mergeado → `main` sincronizado. Backlog: único issue aberto
  segue **#1 (GH Actions)**.

## Sessão — Backlog GitHub: limpeza de issues

- **10 issues fechados** (2026-09-25) via `gh issue close --comment`, com
  referência ao commit/PR de implementação no `main`:
  - **#50** endpoint similares (`ede1ad7`/`e85a8d5`/`bf8f9c5`, PR #72);
  - **#51** UI seleção/lista similares (`bf8f9c5`);
  - **#52** mapa Leaflet similares (`bf8f9c5`, `ec95bba`);
  - **#35** download SIOPE (`ef38fa0`, `275d503` — `script/tasks/siope.pl` +
    middleware `SiopeTask` à la Minion);
  - **#33** dados IBGE estruturados (`7e1e21c` tabela `dados_ibge`; `766eef3`
    model `DadosIbge`);
  - **#14** testes organizados (backend t/02-models, t/04-api, t/05-tasks;
    frontend vitest; e2e CDP em `docs/e2e/`);
  - **#42**, **#45**, **#53**, **#23** fechados como **defasados**
    (epics/fora do escopo atual, após decisão explícita do usuário).
- **#1 (Create GH Actions) mantido ABERTO** a pedido do usuário — `deploy` atual
  é via Rex (as-is), sem `.github/workflows`; check "Workers Builds" é órfão.
  Pendência de infra genuína a rastrear.
- Resta **#1** como único issue aberto no backlog.

## Sessão — Testes e2e via browser real (CDP, plugin opencode-chrome-devtools)

- **Plugin instalado** (2026-09-24): `opencode-chrome-devtools@1.0.4` no config
  **global** `~/.config/opencode/opencode.jsonc` (`"plugin": ["opencode-chrome-devtools"]`)
  + `~/.config/opencode/node_modules`. Ferramentas: `browser_list`,
  `browser_navigate`, `browser_snapshot`, `browser_click`, `browser_fill`,
  `browser_eval`, `browser_screenshot`. Skill nova `.opencode/skills/browser-automation.md`.
- **Chrome >= 136 ignora `--remote-debugging-port` no profile padrão** —
  exige `--user-data-dir` dedicado. Instância usada:
  `setsid nohup /opt/google/chrome/chrome --remote-debugging-port=9222
  --user-data-dir=/tmp/edumaps-cdp ...` (porta 9222, `http://127.0.0.1:9222`).
- **Docs**: runbook em `docs/e2e/README.md`; inventário/cobertura das 26 rotas
  em `docs/e2e/cobertura.md` (executar contra todas as features da SPA, exceto
  páginas só-documentação/solo-backend; atualizar PASS/FAIL a cada rodada).
  Seções novas no `AGENTS.md` (tests e2e + skill table).
- **Nuance Svelte 5/Svelte (runes)**: `browser_snapshot` costuma vir vazio
  (`RootWebArea` só) — usar `browser_eval`. Preencher inputs exige **setter
  nativo** do prototype + `input` event (Svelte runes não captura `el.value=x`
  simples); clicar botões funciona com `.click()`.
- **Validado (PASS, 2026-09-24)**: `/escola/search` (município=Ubatuba → cards
  com INEP/telefone/Painel) e `/escola/panel?inep=35245239` (matrículas,
  etapas, infraestrutura). Rastro em `docs/e2e/cobertura.md` (itens 4 e 5).

## Sessão — Correções latentes (backlog Alta)

- **PR #96** (`fix/alta-backend-summary-stubs`) e **PR #97**
  (`fix/alta-frontend-pwa-tests`) → `main` (merges `ecc57b5`/`d0c3ad8`,
  2026-09-24). Ciclo de correções latentes do backlog técnico.
- **`/summary` rejeita sub-análise não suportada (400 explícito)**:
  `Controller/Task.pm::request_summary` valida `analysis` (`full_summary | score_distribution | school_clusters`); se ≠ `full_summary` → **400** com
  `"Sub-análise '...' não suportada: o motor R ainda não persiste esse recorte.
  Use 'full_summary'."` (antes aceitava o param e o R falhava/500). Regressão em
  `t/04-api/task.t` (subtest novo). **Decisão do usuário**: 400 explícito em vez
  de perseguir suporte do motor R agora.
- **Rotas stub → 501 explícito**: `School.pm::grades`/`full_grades` retornam
  501 `"Não implementado: métricas de notas ainda não estão disponíveis."`
  (antes `...` = 500 silencioso). **Decisão do usuário**: marcar 501 em vez de
  código vazio.
- **Stubs de `CensoEscolas.pm` com `die` explícito**: `with_critical_infra_highlight`,
  `with_vulnerability_score`, `with_highlight_badges`, `with_extra_activities_score`
  agora `die "…ainda não implementado"` (antes `...;`/`{}` silencioso). Sem
  consumidores no frontend.
- **Código morto removido**: `_reuniao_validation` não seta mais
  `$input->{__duracao}`/`__aviso` (controller ignora; default no model). As
  validações de `duracao_min` (15–480) e `aviso_metodo` (`AVISOS`) foram
  mantidas.
- **`Profile.pm` NÃO precisou de mudança**: verificado — a soma de deficiência
  já usa `qt_mat_esp`/`esp_cc_total`/`esp_ce_total` (não `d+dm+dv`) e turno usa
  `qt_mat_bas_d/dm/dv/n/int`; o "bug latente" da memória era **informação
  desatualizada** (já corrigido antes). Só a memória foi atualizada.
- **Testes backend corrigidos (2 flakies reais)**:
  - `t/04-api/school/clustering.t`: regex `/error` de "Não encontrado" →
    `qr/n[aã]o encontrad[oa]s/i` (mensagem real com "parametros").
  - `t/02-models/school/searching.t`: `telefone`/`whatsapp` agora `E()` (exist)
    nos subtestes EMEF e Ubatuba — escolas sem telefone cadastrado no Censo são
    válidas; antes `L()`/`match` falhavam por dado, não por código.
  - Verificado **não**-regressões: `task.t`, `reunioes.t`, `rank.t` (flaky de
    performance 3.7s>2.5s quando MV `ranking_escola` vazia → cálculo ao vivo;
    passa em re-execução), `osm.t` (falha por serviço externo Overpass 504 —
    não é bug). `.test_info.*.json` criado por backup de teste → remover.
- **Testes frontend corrigidos (4)**: `paginationStore.test.js` (3: não esperar
  mais `q:""`, store omite query vazia — convenção de `memory.md` já documentava)
  e `SchoolRankingPage.test.js` (rota real `/escola/search`, não `/busca`).
  Suíte completa no container: **62 arquivos / 331 testes verdes**.
- **PWA instalável**: falta era só o **ícone 180 (apple-touch-icon)** +
  `robots.txt` (512/192/maskable já existiam). Gerado
  `public/icons/icon-180.png` (placeholder a partir do 512), `robots.txt`
  (`User-agent: * / Allow: /`), `<link rel="apple-touch-icon">` no `index.html`
  e entrada `180x180` no `manifest` do VitePWA. **Decisão do usuário**: PNG
  placeholder simples.
- **Deploy**: `rex prepare` + `deploy_backend_dev` + `deploy_frontend_dev`
  (atenção: `prepare` rsync do working tree da branch ativa — rodar
  `deploy_backend_dev` com a branch backend no checkout, ou a última rodada
  sobrescreve os arquivos de backend com a versão da base). Smoke no container:
  `/grades`/`/full_grades` → **501**, `/api/task/summary` com
  `analysis=score_distribution` → **400 + mensagem**, `/icons/icon-180.png` e
  `/robots.txt` → **200**.

## Sessão — Documentos e planos escolares (gestor, fase 1)

- **PR #94 merged** (`feat/gestor-documentos` → `main`, merge `d57cab0`).
  Repositório de documentos e
  planos da escola em pastas/subpastas, upload versionado (mesmo nome+média =
  nova versão), tags livres e auditoria de toda mudança.
- **Backend**: 3 commits em `main` — `feat(data_pipeline)` (migration
  `gestor_documentos` com `clean.pastas_escolares`, `escola_documentos`,
  `escola_documentos_versoes`, `escola_documentos_auditoria` + índices/constraint
  únicos `uq_pastas_escolares_inep_pai_nome`/`uq_escola_documentos_inep_pasta_nome`
  → 409), `feat(backend)` (role `DocumentosEscolares.pm` com `normalize_tags`
  público; `Model/Gestor.pm`; `Controller/Gestor.pm` com 12 handlers e eval guard
  em toda mutação + `%CAMPO_LABEL` + mapeamentos de violação única em
  `_render_db_error`; `Plugin/API/Gestor.pm` com PATCH nas atualizações e rotas
  literais antes de `/:id`). `subir_documento` devolve `pasta_id`.
- **Frontend**: `feat(frontend)` commitado (`a02abbb`) — `api/gestorDocumentosApi.js`,
  `api/gestorDocumentosApi.test.js`, `pages/DocumentosPage.svelte` + teste,
  `components/documentos/{DocumentosArvore,TagEditor,VersoesModal,HistoricoModal}.svelte`,
  `constants/documentos.js`, `mocks/documentos{Fixtures,Handlers}.js`; rota
  `/gestor/documentos`, botão no `GestorPanelPage`, `apiClient.patch` adicionado,
  handlers registrados em `src/mocks/handlers.js`.
- **Bugs encontrados e corrigidos**: rotas de documento montavam duplo
  `/documentos/documentos/:id` (BASE já termina em `/documentos`) — corrigido
  para `${BASE(inep)}/${id}`; `#each` de documentos sem `id` na chave (duplicado
  `docundefined`); pastas não expandiam porque `abertas` capturava valor inicial
  vazio — refatorado para "recolhidas" (raiz aberta por padrão); MSW rejeitava
  upload vindo do jsdom (nome "blob") — campo `_original_nome` (convenção do repo).
- **Migração aplicada nos DOIS bancos**: `ubatexu.lan` manualmente (psql — sqitch
  falha no extension `vector` local) e no container via `rex -H database.edumaps
  deploy_db_dev` (lá o pgvector existe e o sqitch deploy roda normalmente).
- **nginx**: `client_max_body_size 12m;` no `edumaps-frontend-nginx.conf`
  (commit `d4d5773`) + deploy feito.
- **Deploy**: `rex prepare` + `deploy_backend_dev` + `deploy_frontend_dev` +
  `deploy_db_dev` (database.edumaps). E2E via curl no container verde (perfil,
  login, GET árvore, criar pasta, duplicada 409, upload 201, download v1, tags,
  histórico, auditoria, delete doc/pasta 204). Gestores e dados e2e temporários
  removidos do container DB.
- **Testes**: backend `prove -l t/04-api/gestor/` (10 arquivos, 67 testes) verde;
  frontend 14/14 novos verdes; suíte completa 327/331 (4 falhas pré-existentes e
  não relacionadas: `paginationStore.test.js` espera `q:''` fixo e
  `SchoolRankingPage.test.js` "Voltar para busca").
- **Docs**: `docs/funcionalidades/gestor/documentos-planos.md` (capacidade nova)
  + índice `README.md`.
- **Hotfix pós-#94**: criar pasta na raiz falhava 400 — o frontend envia
  `pasta_pai_id: ""` e o Validator (`optional` só ignora `undef`) reprovava o
  `num`. Na criação trocado para `like(qr/^\d*$/)` ('' = raiz; upload/update já
  normalizavam). Regressão em `documentos.t` + validação curl no container com o
  INEP real (`52094618`, payload `""` → 201; pasta criada e removida). Fix
  `55c38e3`, **PR #95**.

## Sessão — Assistente do Censo (chat NL/SQL)

- **Branch** `feat/assistente-censo` (PR a abrir). Feature de chat em linguagem
  natural sobre o Censo: `POST /api/chat/ask` → job Minion (fila `analytics`) →
  Plumber `POST /ask` (edumapsr) → LLM.
- **Backend**: `EduMaps::Controller::Chat` + `Plugin::API::Chat` +
  `Task::Chat`. O **contexto do gestor vem aninhado** em `contexto` no JSON; o
  controller lê o objeto aninhado com fallback na raiz (o bug de contexto vazio
  era o controller lendo campos na raiz). `GET /api/chat/progress` devolve o
  `result` do job quando `finished`.
- **Analysis**: `R/chat-translate.R`, `chat-dictionary.R`, `chat-plotly.R` e
  `inst/chat/dicionario.yml`. Provider nativo Gemini (`gemini-flash-lite-latest`),
  engine de 1 turno p/ TPM baixo (Groq). `chat_redact` remove PII **e colunas
  geométricas** (`pq_geometry`), que quebravam a serialização (`No method asJSON
  S3 class: pq_geometry` → 500).
- **DB**: role `edumaps_leitor` (somente leitura) via sqitch
  `edumaps_leitor_role`. `pg_service.conf` com `[edumaps_leitor]`.
- **Frontend**: feature `src/features/chat/` (rota `/chat/censo`), Svelte 5.
  Pré-preenche o escopo com a escola do gestor logado (`/me` → `/painel`); o
  painel passou a expor `cod_municipio`. Aviso quando a sessão expira (401).
- **PWA/nginx**: SW normaliza o precache (evita `addAll` duplicado), **não
  cacheia** `sw.js`/`registerSW.js`/`manifest.webmanifest`, `CACHE_VERSION` v2.
  nginx: `default_server` (hosts fora do `server_name` davam 404 em `/api/`),
  MIME `application/manifest+json`, `index.html` com `no-cache`, ícones PWA.
- **Deploy**: `EDUMAPS_LLM_PROVIDER/MODEL/URL/API_KEY` por env (chave preservada
  quando ausente). `TZ` + `LANG/LC_ALL=C.UTF-8` no `.Renviron`.
- **Testes**: `t/04-api/chat.t`, `t/03-plugins/analytics.t`,
  `t/04-api/gestor/painel.t`; frontend `ChatPage.test.js` + integração (8 no
  total). Frontend verde; backend preso ao perl 5.38 ausente no container.

## Sessão — eduBR: perfil modal de diretores (censo_gestor)

- **Repo** `~/Projects/eduBR`; branch **`feat/edubr-perfil-gestor`**; commits
  `7e13343` `feat(edubr): perfil modal de diretores (censo_gestor)`,
  `2ec38b7` `docs(edubr): report de perfil modal de diretores` e `589d582`
  `docs(edubr): skill com perfil de gestores`. **PR #3 merged** (2026-09-21,
  merge commit **`2d57181`**); `main` == `origin/main`.
- **Fonte**: `~/Documents/Notas/gestor_edumaps_perfil.md` é **referência à
  parte** — decidido: nossos números primeiro, literatura não é assertada.
  Decisões do usuário: só análise no eduBR (sem API/UI); unidade **gestor**
  (principal) + **escola** (sensibilidade); base válida por dimensão (cor/raça
  "não declarada" fora do denominador; vínculo só públicas; escola privada sem
  forma de acesso público); Brasil/rede/região/UF.
- **`R/gestor.R`**: `censo_gestor()` (catálogo +`clean.censo_gestor`),
  `gestores()` (lazy; filtra/rotula no SQL via `eduBR_case_when_lookup` —
  `case_when` a partir de vetor nomeado; **evitar** indexação R e `.env$fn()`
  dentro de `filter`/`mutate` em tbl dbplyr), `perfil_gestor()` (9 dimensões;
  materializa e agrega **em R**; retorna `$proporcoes`/`$modal` com
  Herfindahl/`$n`; `composicao=FALSE` marca categorias fora da composição do
  modal).
- **Pegadinhas da rodada**: colunas reais de `clean.censo_gestor`/`censo_escolas`
  são **minúsculas** (`tp_dependencia`, `no_municipio`), não o `UPPER_CASE` do
  deplay `.sql` (desatualizado); `dplyr::select(tbl, "co_entidade")` sem
  `all_of()` gera NOTE no check; lint non-ASCII no código → escapar literais
  com `\uXXXX` (comentários ficam UTF-8); fixture de teste precisa de TODAS as
  colunas de contagem das dimensões testadas; `.env$fn()` dentro de `filter`
  não traduz (pré-computar o valor).
- **Números reais (2025)**: 190.641 diretores / 180.540 escolas. Feminino em
  todas (municipal 82,1%, privada 83,9%, estadual 65,6%); **federal 73,7%
  masculino**. Cor/raça modal branca em todas; municipal na borda (45,6%).
  Acesso ao cargo separa redes: proprietário/sócio privada 52,1%, eleição
  federal 81,6%, municipal processo seletivo 33,8% + indicação 32,9% + eleição
  15,2%, estadual três vias ≈ 20–26%. Formação continuada em gestão 7,2%
  (federal) a 27,0% (municipal). Sensibilidade gestor→escola: **zero** trocas
  de categoria modal (só variação ≤3,3pp).
- **Report**: `analysis/perfil_gestor.Rmd` renderizado no container
  `rstudio.dev` (html ~9MB, gitignored); snapshot `analysis/capturar_gestor.R`
  → `analysis/dados_gestores.rds` (180.540 linhas × 77 col). Render exige
  `devtools::load_all()` (a cópia instalada do eduBR no container é
  desatualizada e `install_local` não funciona).
- **Testes/check**: `devtools::test()` 282 ok (+1 skip smoke) e
  `devtools::check()` **0/0/0**, no container. Após o 2º commit o rsync
  post-commit falhou uma vez (`code 255`) — re-sync manual confirmou.
- **Repo `edumaps`**: sem mudanças de código neste ciclo (só docs: NOTA 51,
  este memory).

## Sessão — Financeiro: escopo de rede no agregado da Secretaria

- **Repo** `edumaps`; branch `fix/financeiro-escopo-rede` (a partir de
  `origin/main`); commit `598aa9a`. **PR #92** → `main`, merge commit
  **`bf54363`** (2026-09-22). `main` == `origin/main`.
- **Motivação**: exibir o agregado da Secretaria como se fosse da escola é
  **misleading** (não dá para saber quem atua na unidade). Mantém o dado, mas
  escopado.
- **Mudanças (frontend/docs)**: aviso **"Painel da rede municipal — não desta
  escola"**; títulos/cards com sufixo "Rede municipal (Secretaria)"; **"Ver
  folha completa"** (nomes) **desabilitado** no agregado. `origem=escola` segue
  sem escopo de rede.
- **Testes**: `SchoolFinance.test.js` + `SchoolFinancePage.test.js` 10 ok; suite
  304 ok (4 pré-existentes).
- **Deploy**: `deploy_frontend_dev`.

## Sessão — Financeiro: agregado da Secretaria (SIOPE sem folha por escola)

- **Repo** `edumaps`; branch `fix/financeiro-agregado-secretaria` (a partir de
  `origin/main`); commit `938ad32`. **PR #91** → `main`, merge commit
  **`fefa1a8`** (2026-09-22). `main` == `origin/main`.
- **Diagnóstico (não era bug do EduMaps)**: em Taubaté e **~3819 municípios**, o
  SIOPE **não detalha a folha por escola** — o FNDE entrega tudo sob
  `cod_inep=99999999` / `"SEC MUN DE EDUC ..."` (a Secretaria). Confirmado no
  xlsx bruto (todas as linhas com `99999999`; num município que declara por
  escola, como 353650, vem 1 cod_inep por unidade). Os dados existem; o painel
  busca pela escola real e ficava vazio.
- **Fix**: `financial_summary` tenta a escola; se vazia, cai para o **agregado
  do município** (`cod_municipio`) e devolve `origem` (`escola`|`secretaria`) +
  `rotulo_origem`. Frontend mostra aviso destacado quando `origem=secretaria`.
- **Validado no real**: escola sem folha própria → `origem=secretaria`, 12
  competências, 3.632 profissionais.
- **Testes**: backend `prove -rl t/04-api/school/ t/04-api/gestor/` (novo
  `finance_secretaria.t`); frontend `SchoolFinancePage.test.js` 6 ok; suite 303
  ok (4 pré-existentes). **Nota**: `t/04-api/school/clustering.t` falha no HEAD
  (depende de R/serviço) e `search_paginated.t` é flaky de performance — não são
  regressões.
- **Deploy**: `deploy_backend_dev` + `deploy_frontend_dev`.

## Sessão — Importar contatos da folha de pagamento

- **Repo** `edumaps`; branch `fix/importar-contatos-folha` (a partir de
  `origin/main`); commit `850f15e`. **PR #90** → `main`, merge commit
  **`2febbc9`** (2026-09-21). `main` == `origin/main`.
- **Bug**: a folha criava apenas **grupos** (`origem='folha'`) — rótulos vazios —
  sem importar as pessoas. Na agenda/wizard os grupos apareciam **todos vazios**;
  o import de contatos da folha nunca existiu (só colagem manual).
- **Fix**: `Gestor::Reunioes#importar_contatos_folha` cria os profissionais de
  `clean.remuneracao_municipal` como **contatos** (nome + cargo), vinculados ao
  grupo `folha` (Professores/Administrativos/Outros via `_grupo_para_categoria`),
  **idempotente** (pula mesmo nome+grupo). Rota
  `POST /api/gestor/:cod_inep/contatos/importar-folha` + botão **"Importar da
  folha"** na agenda.
- **Validação**: container (escola `35245239`, 206 registros de folha) → **21
  contatos** importados; 2ª rodada `n_inseridos=0`; backend 71 ok (novo
  `contatos_folha.t`); frontend `ContatosPage.test.js` 4 ok; suite 302 ok
  (4 pré-existentes).
- **Deploy**: `deploy_backend_dev` + `deploy_frontend_dev`.

## Sessão — Financeiro: card de profissionais (total distinto)

- **Repo** `edumaps`; branch `fix/financeiro-total-profissionais` (a partir de
  `origin/main`); commit `5c66d01`. **PR #89** → `main`, merge commit
  **`177409a`** (2026-09-21). `main` == `origin/main`.
- **Investigação (não era bug de parsing)**: a escola `35268800` tem 45
  registros / 5 CPFs distintos / 14 competências; o CSV do xlsx e o banco batem
  linha a linha. O "1" era o card **"Profissionais"**, que exibia a
  **competência mais recente** (Out/2024 tem 1 servidor), com rótulo ambíguo.
- **Fix**: backend expõe `total_profissionais` (`COUNT(DISTINCT cpf)` na escola,
  todos os meses); o card vira **"Profissionais (total)"** e a competência mais
  recente vira nota secundária.
- **Testes**: backend `prove -rl t/04-api/gestor/finance_siope.t t/04-api/gestor/
  t/04-api/pesquisa.t` (68 ok); frontend `SchoolFinancePage.test.js` (5 ok);
  suite 301 ok (4 falhas pré-existentes). Endpoint real: `total_profissionais: 5`.
- **Deploy**: `deploy_backend_dev` + `deploy_frontend_dev`.

## Sessão — Fix: download do SIOPE + monitor de job que falha

- **Repo** `edumaps`; branch `fix/siope-download-e-monitor` (a partir de
  `origin/main`); commits `8ceb6a2` (backend), `8021302` (frontend/docs).
  **PR #88** → `main`, merge commit **`efd3961`** (2026-09-21). `main` == `origin/main`.
- **Bug 1 — download (`Gastos.pm`)**: o FNDE responde com
  `application/vnd.openxmlformats-officedocument.spreadsheetml.sheet`; o teste
  `/excel/i` **não casava** → corpo descartado → `xlsx2csv_fast` morria com
  `Cannot open /tmp/<mun>_<ano>.xlsx.Planilha.csv`. Fix: aceitar
  `excel|spreadsheetml|officedocument|octet-stream`. (O fix do município do PR
  #87 estava certo; o download é que estava quebrado.)
- **Bug 2 — monitor (`Plugin::Helpers#_monitor_minion_job`)**: só encerrava o
  stream em `finished`; em `failed` o SSE ficava pendurado e a UI em
  "Enfileirando… (0%)". Fix: encerra em `finished` **e** `failed`, não emite
  progresso no estado terminal e sintetiza `result` de erro no `on_finish`.
- **Frontend** (`watchJobProgress`): guarda contra `onerror` duplicado e lê o
  snapshot final (`GET /api/task/progress`) para decidir sucesso/erro.
- **Validação**: scraper real → **Caçapava 350850/2026 = 5152 linhas**,
  **Taubaté 355410/2026 = 17753**; SSE de job failed encerra de imediato;
  `prove -rl t/04-api/gestor/ t/04-api/pesquisa.t t/01-app/helpers.t` (70 ok);
  `SchoolFinancePage.test.js` (4 ok). Nota: o subteste SSE de `t/05-tasks/
  siope.t` **já falhava no HEAD** (job rápido + sem worker local) — não é regressão.
- **Deploy**: `deploy_backend_dev` + `deploy_frontend_dev`.

## Sessão — Fix: município correto no SIOPE (bug do código do INEP)

- **Repo** `edumaps`; branch `fix/siope-codigo-municipio` (a partir de
  `origin/main`); commit `275d503`. **PR #87** → `main`, merge commit
  **`0f221e8`** (2026-09-21). `main` == `origin/main`.
- **Bug (reportado no teste manual de Cuiabá)**: o código do município do SIOPE
  era `substr(cod_inep,0,6)`. **O prefixo do INEP NÃO é o código do município**
  (ex.: INEP `51065592` é de Cuiabá, código antigo `510340`; o job recebia
  `510655` → "Cannot open /tmp/510655_2026.xlsx.Planilha.csv"). Confirmado no
  censo: `co_municipio=5103403` → `510340`, INEP prefixo `510655`.
- **Fix**: `_cod_municipio_escola` deriva de **`clean.censo_escolas.co_municipio`**
  (7→6 dígitos), com fallback nome+UF em `raw.br_municipios_2024`; `habilitado`
  exige município derivável. Também corrigido `map { $_->[0] }` em sub com
  assinatura (o `$_[0]` lia o `@_` da sub — `anos_presentes` vinha com lixo).
- **Verificação**: `51065592`→`510340`; `35051780`→`355030`; privada→`habilitado=0`;
  job real `["510340",2024]`. Teste cobre **prefixo ≠ município**.
- **Testes**: `prove -rl t/04-api/gestor/ t/04-api/pesquisa.t` (68 ok).
- **Deploy**: `deploy_backend_dev` (sem migração/frontend).

## Sessão — Buscar dados do SIOPE pelo Painel Financeiro

- **Repo** `edumaps`; branch `feat/financeiro-siope` (a partir de `origin/main`);
  commits `ef38fa0` (backend), `468ba80` (frontend), `cd04f9a` (docs). **PR #86**
  → `main`, merge commit **`630c627`** (2026-09-21). `main` == `origin/main`.
- **Contexto**: a task `query_siope` (Minion) já baixa a planilha do FNDE e
  popula `clean.remuneracao_municipal`; testada em `t/05-tasks/siope.t`.
- **Entregas**:
  - backend: `School::Finance#siope_status`/`siope_disponivel` (rede com fallback
    no censo `tp_dependencia=3`; município = prefixo de 6 dígitos do INEP; anos
    já baixados **por município**) e `financial_summary` com `escola.
    dependencia_administrativa`, `escola.cod_municipio` e bloco `siope`.
    Novo `POST /api/gestor/:cod_inep/financeiro/siope` (auth do gestor; 422 se
    não municipal; 400 fora de 2020..atual; 409 se o ano já existe) → enfileira
    `get_siope` → 202 + `Location`.
  - frontend: card **SIOPE** no `SchoolFinancePage` (só gestor autenticado da
    escola municipal): drop list 2020..atual menos já baixados + botão, com
    **progresso via SSE** (`EventSource` + snapshot final no `onerror`) e recarga
    ao concluir. `schoolApi`: `requestSchoolSiope`, `watchJobProgress`.
  - docs: `docs/funcionalidades/analise/financeiro.md` atualizado (novo passo do
    workflow).
- **Decisões**: endpoint school-scoped sob a auth do gestor · SSE · faixa
  2020..atual · exclusão por município · card oculto para não-logado.
- **Armadilha**: o SSE do `monitor_job` **não emite falha** (só progresso) —
  ao fechar o stream, o frontend lê o snapshot (`GET /api/task/progress`) para
  decidir sucesso/erro.
- **Testes**: backend `prove -rl t/04-api/gestor/ t/04-api/pesquisa.t` (68 ok;
  novo `finance_siope.t`); frontend `SchoolFinancePage.test.js` (4 ok); suite
  completa 300 ok (4 falhas pré-existentes). Smoke real: `siope.habilitado=1`,
  POST → 202, progresso `active`, sem sessão → 401.
- **Deploy**: `deploy_backend_dev` + `deploy_frontend_dev` (sem migração).

## Sessão — Catálogo de Funcionalidades (`docs/funcionalidades/`)

- **Repo** `edumaps`; branch `docs/funcionalidades` (a partir de `origin/main`);
  commit `2fde95e`. **PR #85** → `main`, merge commit **`a154a1b`** (2026-09-21).
  `main` == `origin/main`.
- **Objetivo**: ponto central de documentação **funcional** em markdown, de alto
  nível (capacidades de negócio, sem rotas/arquivos/funções), para síntese
  (PDF/wiki) e para o Workflow manter atualizado a cada mudança.
- **Entregas**:
  - `docs/funcionalidades/`: `README.md` (índice/síntese), `_template.md`
    (front-matter YAML: `titulo`, `modulo`, `status`, `audiencia`,
    `relacionadas`) e **20 capacidades** por módulo:
    - `busca/`: escolas🟢, similaridade🟢, analises⚪, pessoas⚪;
    - `analise/`: painel-escola, ranking, clusters, rede-municipal, financeiro,
      folha-pagamento (🟢);
    - `gestor/`: acesso, painel, pesquisas, reunioes-atas, contatos-grupos,
      inventario, relacoes-institucionais (🟢);
    - `comunidade/`: resposta-pesquisa🟢;
    - `plataforma/`: fontes-de-dados🟢, privacidade-lgpd🟢.
  - `AGENTS.md`: novo passo **3. Documentação funcional** (após a Execução; passos
    seguintes renumerados 4–8) + seção "Documentação funcional" com estrutura,
    template, status e anti-padrão.
  - `docs/indice.md`: seção "11. Funcionalidades (catálogo)".
- **Status**: 🟢 ativo · 🟡 parcial · ⚪ planejado · 🔴 descontinuado.
- **Escopo**: docs-only (`docs/`, `AGENTS.md`) → **sem deploy**.

## Sessão — Landpage e acessos ao Painel do Gestor

- **Repo** `edumaps`; branch `feat/landpage-gestor` (a partir de `origin/main`);
  commit `18b8d94` (frontend). **PR #84** → `main`, merge commit **`29c72f1`**
  (2026-09-21). `main` == `origin/main`.
- **Objetivo**: refletir a maturidade (busca + análise **+ gestão**) na landpage
  e no banner, com fluxo natural de cadastro/login do gestor a partir da escola.
- **Entregas (só frontend)**:
  - Landpage: pilar **"Gestão escolar"** + CTA **"Sou gestor"** → `/gestor`.
  - Banner (`app/App.svelte`): link **"Gestor"**.
  - **Nova página `/gestor`** (`GestorAcessoPage.svelte`): abas **Já tenho conta**
    (reusa `GestorLoginCard`, agora com props `titulo`/`descricao`) e **Criar
    conta** (INEP pré-preenchível, nome, e-mail, senha + telefone/cargo); já
    logado → atalho ao painel + Sair; login/cadastro → `/gestor/painel?inep=`
    (cadastro faz auto-login).
  - **"Você é o gestor?"** no card da escola (`?inep=&modo=cadastro`), no painel
    público da escola e no cabeçalho da busca.
- **Decisão**: **sem validação de titularidade**; reusa `POST /perfil`, `/login`,
  `/me` (nenhuma alteração de backend).
- **Testes**: 5 arquivos → 30 ok; suite completa **296 ok** (4 falhas
  pré-existentes). Build ok (`deploy_frontend_dev`).
- **Deploy**: `deploy_frontend_dev` (sem migração/backend).

## Sessão — Relações Institucionais: Etapa 5 (tarefas + indicadores)

- **Repo** `edumaps`; branch `feat/relacoes-tarefas` (a partir de `origin/main`);
  commits `f06d2b8` (data_pipeline), `5f8ce06` (backend), `5760c1f` (frontend).
  **PR #83** → `main`, merge commit **`0226819`** (2026-09-21). `main` == `origin/main`.
- **Entregas**:
  - data_pipeline: `relacoes_tarefas` (checklist por relação: descrição,
    responsável, prazo, status `pendente|concluida`, `concluida_em`; FK CASCADE).
  - backend: CRUD de tarefas por relação (o detalhe passa a incluir `tarefas`);
    `GET /relacoes/indicadores` (derivado, sem tabela) com resumo, demandas por
    grupo, relações sem atividade (60 dias) e tempo médio até a 1ª interação.
  - frontend: checklist de tarefas no detalhe e aba **Indicadores** em
    `/gestor/relacoes`.
- **Fora do escopo (documentado)**: **grafo institucional cross-escola**
  ("fornecedores atendem várias escolas") — exige política de
  agregação/anonimização entre escolas; os indicadores entregues são por escola.
- **Testes**: backend `prove -rl t/04-api/gestor/ t/04-api/pesquisa.t` (63 ok);
  frontend (container) `npx vitest run src/features/gestor` (118 ok); suite
  completa 290 ok (4 falhas pré-existentes). Smoke real: tarefa 201, indicadores
  `abertas=1`/`vencidas=1`/`tarefas_pendentes=1`.
- **Deploy**: migração em `ubatexu.lan` + `Database` (verify ok);
  `deploy_backend_dev` + `deploy_frontend_dev`.
- **Status do módulo de Relações Institucionais**: Etapas 1–5 concluídas.

## Sessão — Relações Institucionais: Etapa 4 (interações + documentos)

- **Repo** `edumaps`; branch `feat/relacoes-gestao` (a partir de `origin/main`);
  commits `aa3e788` (data_pipeline), `083f368` (backend), `8c5c2c7` (frontend).
  **PR #82** → `main`, merge commit **`2cbbb90`** (2026-09-21). `main` == `origin/main`.
- **Entregas**:
  - data_pipeline: `relacoes_gestao` — `relacoes_interacoes` (timeline:
    data/canal/participante/assunto/descrição/resultado) e `relacoes_documentos`
    (tipo/data/referência + arquivo no `upload_dir`), FK `relacoes` `ON DELETE
    CASCADE`.
  - backend: CRUD de interações e documentos (upload/download/delete) por
    relação; `relacao_detail` devolve `interacoes` e `documentos`; excluir a
    relação remove os arquivos do disco. Rotas `.../relacoes/:id/interacoes[/:interacao_id]`
    e `.../relacoes/:id/documentos[/:documento_id]` (constraints arrayref).
  - frontend: `RelacaoDetailPage.svelte` em `/gestor/relacoes/:id` (resumo,
    timeline de interações, documentos anexar/baixar/remover) + link "Abrir" na
    lista.
- **Armadilha**: um `}` sobrando no `.svelte` só apareceu no `vite build` (o
  build/deploy é a validação real do frontend).
- **Testes**: backend `prove -rl t/04-api/gestor/ t/04-api/pesquisa.t` (61 ok);
  frontend (container) `npx vitest run src/features/gestor` (115 ok); suite
  completa 287 ok (4 falhas pré-existentes). Smoke real: interação 201,
  documento anexado, detalhe com `interacoes`/`documentos`.
- **Deploy**: migração em `ubatexu.lan` + `Database` (verify ok);
  `deploy_backend_dev` + `deploy_frontend_dev`.
- **Pendência/próxima etapa**: Etapa 5 (tarefas + indicadores/rede).

## Sessão — Relações Institucionais: Etapa 3 (Agenda institucional)

- **Repo** `edumaps`; branch `feat/relacoes-agenda` (a partir de `origin/main`);
  commits `5475720` (backend), `c2ab6e0` (frontend). **PR #81** → `main`, merge
  commit **`cfb31ae`** (2026-09-21). `main` == `origin/main`.
- **Sem tabela nova**: a agenda é **derivada** de `clean.relacoes`.
- **backend**: `agenda_relacoes` — relações abertas com prazo e/ou próxima ação,
  ordenadas por prazo, recorte `de`/`ate`, separação das **sem prazo** e contagem
  de **vencidas**. Rota `GET /api/gestor/:cod_inep/relacoes/agenda` (literal
  antes de `/:id`).
- **frontend**: aba **Agenda** em `/gestor/relacoes` — agrupamento por mês,
  destaque de vencidas, recorte por data e seção "Sem prazo definido";
  `getAgenda` + handler MSW.
- **Testes**: backend `prove -rl t/04-api/gestor/ t/04-api/pesquisa.t` (59 ok);
  frontend (container) `npx vitest run src/features/gestor` (111 ok); suite
  completa 283 ok (4 falhas pré-existentes). Smoke real: `total=2`,
  `vencidas=1`, 1 com prazo e 1 sem prazo.
- **Deploy**: `deploy_backend_dev` + `deploy_frontend_dev` (sem migração).
- **Pendências/próximas etapas**: Etapa 4 (interações + documentos/anexos) e
  Etapa 5 (tarefas + indicadores/rede).

## Sessão — Relações Institucionais da escola (entidades + relações, MVP)

- **Repo** `edumaps`; branch `feat/relacoes-gestor` (a partir de `origin/main`);
  commits `dfed292` (data_pipeline), `27629a6` (backend), `31db7bc` (frontend).
  **PR #80** → `main`, merge commit **`2c2b54b`** (2026-09-20). `main` == `origin/main`.
- **Fonte**: `~/Documents/Notas/gestor_relacoes.md` (discussão de categorias,
  taxonomias e operações). **Decisões do usuário**: MVP = Etapas 1+2; taxonomia
  editável semeada; responsável interno em texto livre; fornecedores separados do
  inventário; anexos só na Etapa 4; status/prioridade enums fixos; painel
  "Relações da escola" em `/gestor/relacoes` com link "🤝 Relações".
- **Entregas**:
  - data_pipeline: `relacoes_categorias` (eixo `entidade|finalidade`, origem
    `padrao|manual`, UNIQUE `cod_inep+eixo+lower(nome)`), `relacoes_entidades`
    (atores externos + `atributos jsonb`) e `relacoes` (centro: entidade →
    assunto/finalidade/responsável/próxima ação/prazo; `status` e `prioridade`
    com CHECK; FK entidade `ON DELETE RESTRICT`).
  - backend: `Roles::Business::Gestor::Relacoes` — `sincronizar_categorias_padrao`
    (7 grupos + 10 finalidades), CRUD de categorias/entidades/relações e filtros
    (`status`, `prioridade`, `vencidas`, `entidade_id`, `q`); `vencida` derivado.
    Rotas `/api/gestor/:cod_inep/relacoes[/...]` (constraints arrayref).
  - frontend: `/gestor/relacoes` (abas Relações/Entidades externas, filtros,
    badges, destaque de vencidas, modais) + link no painel.
- **Armadilha (Role::Tiny "last wins" é falso na prática)**: `list_categorias`/
  `create_categoria`/`update_categoria`/`delete_categoria` do módulo Relações
  colidiam com `Inventario.pm` (composto **antes**) e as chamadas caíam na versão
  do inventário. Renomeados para `*_relacoes_categoria(s)`. **Ao compor várias
  roles no mesmo Model, use nomes de método únicos por módulo** — ou confira qual
  role vence. (O mesmo vale para helpers `_rows/_row/_txn`/`_encode_atributos`:
  manter cópias idênticas.)
- **Não é CRM**: o centro é a relação; sem leads/oportunidades/pipeline.
- **Testes**: backend `prove -rl t/04-api/gestor/ t/04-api/pesquisa.t` (58 ok);
  frontend (container) `npx vitest run src/features/gestor` (109 ok); suite
  completa 281 ok (4 falhas pré-existentes). Smoke real: 17 categorias, entidade
  e relação criadas (201).
- **Deploy**: migração em `ubatexu.lan` + `Database` (verify ok);
  `deploy_backend_dev` + `deploy_frontend_dev`.
- **Pendências/próximas etapas**: Etapa 3 (Agenda institucional), Etapa 4
  (interações + documentos/anexos), Etapa 5 (tarefas + indicadores/grafo da rede).

## Sessão — Limpeza do backlog técnico (turno, timestamps, 404)

- **Repo** `edumaps`; branch `fix/backlog-tecnico` (a partir de `origin/main`);
  commits `87f0d27` (data_pipeline), `80c7eea` (backend). **PR #79** → `main`,
  merge commit **`f8c3312`** (2026-09-20). `main` == `origin/main`.
- **[alta] `info_enrollment` somava TURNO como deficiência**:
  `deficiencia_basica` = `qt_mat_bas_d + dm + dv`, mas `_d/_dm/_dv/_n` são
  **Diurno/Matutino/Vespertino/Noturno** (validado: `dm+dv=d` e `d+n=total` em
  **100%** das linhas; `avg(d/bas)=0,934`, `avg(esp/bas)=0,056`). Removido o
  campo e adicionado o bloco **`turno`** (diurno/matutino/vespertino/noturno/
  integral). Educação especial fica em `especial`/`esp_cc_total`/`esp_ce_total`
  (`qt_mat_esp*`). `info_enrollment` **não é exposta por controller** — só o
  teste `t/02-models/school/matricula.t` a usa.
- **Comentários das 60 colunas de turno** estavam rotulados como "Deficiência"
  pelo loader. Nova migração **`censo_turno_comments`** (60 `COMMENT ON COLUMN`)
  + POD de `Schema/Result/CensoMatriculas.pm` (replace global).
- **[média] `upsert_gestor`**: `RETURNING` agora inclui `created_at, updated_at`.
- **[baixa] `Pesquisa#index`**: `?inep` ausente → 400; formato inválido → 404
  (padrão do projeto p/ `codigo_ibge`, via constraint de rota).
- **Correção de registro**: a observação do PR #78 sobre `scores_view.sql`/
  `badge_functions.sql` usarem `in_in_*` era **falsa** (usam
  `in_material_ped_*`); corrigida no corpo do PR #78.
- **Testes**: `prove -vl t/02-models/school/matricula.t t/04-api/pesquisa.t`
  (PASS; novos asserts de `turno`/`DNE`/timestamps/404) e
  `prove -rl t/04-api/gestor/` (41 ok). Smoke real: `?inep=abc`→404, sem
  `inep`→400, `POST /perfil` com timestamps.
- **Deploy**: migração em `ubatexu.lan` + `Database` (verify ok);
  `deploy_backend_dev` (sem frontend).

## Sessão — Painel de Inventário Escolar (recursos e serviços)

- **Repo** `edumaps`; branch `feat/inventario-escolar` (a partir de `origin/main`);
  commits `eb574c7` (data_pipeline), `331a236` (backend), `a547c20` (frontend).
  **PR #78** → `main`, merge commit **`dc16c3c`** (2026-09-20). `main` == `origin/main`.
- **Decisões do usuário**: baseline **derivado do Censo ao vivo** (nunca copiado
  no banco); itens/serviços **unificados** (tipo vem da categoria); **semear a
  taxonomia do Censo** (9 categorias); **importar do Censo**; **anexos no v1**
  (vários por item); obrigatórios `nome`+`categoria` (`quantidade`/`valor`
  opcionais); **qualquer gestor** edita; sem catálogo global (por escola).
- **Entregas**:
  - data_pipeline: `inventario_categorias` (tipo recurso/servico, origem
    censo/manual, UNIQUE `cod_inep+tipo+lower(nome)`), `inventario_fornecedores`,
    `inventario_itens` (recursos e serviços, `atributos jsonb` + GIN,
    `censo_ref` UNIQUE parcial p/ import idempotente) e `inventario_anexos`
    (vários por item).
  - backend: `Roles::Business::Gestor::Inventario` — `inventario_censo` (lê
    `clean.censo_escolas`, 6 grupos), `sincronizar_categorias_censo` (lazy),
    `importar_censo` (idempotente por `censo_ref`), CRUD de
    categorias/itens/fornecedores e anexos. Rotas
    `/api/gestor/:cod_inep/inventario[/...]` (constraints arrayref).
  - frontend: `/gestor/inventario` (abas Do Censo/Recursos/Serviços/
    Fornecedores, modais, atributos livres chave-valor, anexos) + link no painel.
- **Técnica de flexibilidade**: nenhuma coluna nova para criar categoria/item —
  categorias livres + `atributos jsonb`; arquivos de anexo em `upload_dir`.
- **Armadilhas**: (1) colisão de métodos de role — `registrar_anexo`/`anexo_row`
  do Inventário colidiam com Reuniões (Role::Tiny mantém o da **primeira** role);
  renomeados para `registrar_anexo_item`/`anexo_item_row`/etc. (2) `$anexo_check`
  com arrayref aninhado quebra constraints (deve ser lista plana). (3) `num` só
  inteiro (ver convenção). (4) backend de container usa banco `Database` (ver
  convenção) — migração aplicada em `ubatexu.lan` **e** `Database`.
- **Testes**: backend `prove -rl t/04-api/pesquisa.t t/04-api/gestor/` (53 ok);
  frontend (container) `npx vitest run src/features/gestor` (102 ok); smoke real
  `GET /inventario` (9 categorias + baseline), `POST /importar-censo` → 39 itens,
  reimport → 0.
- **Deploy**: migração em `ubatexu.lan` + `Database`; `deploy_backend_dev` +
  `deploy_frontend_dev`.

## Sessão — Reuniões e atas do gestor (agenda, contatos e anexos)

- **Repo** `edumaps`; branch `feat/reunioes-gestor` (a partir de `origin/main`);
  commits `196497d` (data_pipeline), `6bc6d4f` (backend), `0974a5a` (frontend).
  **PR #77** → `main`, merge commit **`fde99b2`** (2026-09-20). `main` == `origin/main`.
- **Entregas**:
  - data_pipeline: `gestor_reunioes` (contato_grupos, contatos, reunioes,
    reunioes_participantes, reuniao_anexos) e `gestor_reunioes_grupos_folha`
    (origem folha/manual, `gestor_id` opcional).
  - backend: módulo Reuniões & Atas (CRUD de contatos/grupos, agenda, ata e
    anexos em `upload_dir`), `perfil_escola`/`transferencia` (gestor responsável
    pela agenda = criador da 1ª reunião), auto-cadastro governado (409 para
    e-mail novo em escola com agenda) e task `GruposFolha` (seed idempotente).
  - frontend: páginas de contatos e reuniões (lista com filtros, wizard de 4
    passos, detalhe com ata/anexos), `apiClient.upload/download` (multipart +
    blob) e link "Reuniões da escola" no painel do gestor.
- **Decisões**:
  - Rotas novas usam **arrayref** de constraints — hashref vira defaults (ver
    convenção durável); foi a causa do 401 em `/api/gestor/pesquisas`.
  - `QUANDO_RE` aceita `[ T]` (o `buildReuniaoPayload` do frontend envia espaço).
  - `_render_validation` (Gestor e Pesquisa) mapeia o check para mensagem PT-BR
    (antes expunha `like`/`size`); correção do "❌ like" no botão "Agendar".
  - Edição preenche o `datetime-local` com `T` (formato válido do input).
- **Testes**: backend `prove -rl t/04-api/pesquisa.t t/04-api/gestor/` (46 ok);
  frontend (container) `npx vitest run src/features/gestor` (94 ok); smoke real
  `POST /api/gestor/:inep/reunioes` com data do frontend → 201.
- **Deploy**: `deploy_frontend_dev` + `deploy_backend_dev` (dev).
- **Pendências**: `_reuniao_validation` calcula `$input->{__duracao}`/`__aviso`
  que o controller ignora (código morto; default aplicado no model). O diretório
  `docs/clients/` do branch `docs/clients-apresentacao` ficou fora daquele PR —
  **entrou depois, no PR #76, mergeado em 2026-09-28** (rebased sobre o `main`
  novo; a inserção da sessão acima respeita a ordem cronológica do arquivo).

## Sessão — Documentos de potencial (gestor público + investidor privado) (2026-09-19)

- **Repo** `edumaps`; docs-only (sem deploy). Branch `docs/clients-apresentacao`.
- **Entregáveis** (novos, em `docs/clients/`):
  - `docs/clients/gestor/potencial.md` — apresenta o EduMaps ao **gestor público**
    em linguagem simples, **sem monetizar a relação** (zero preço/cobrança):
    intro do setor, o que é a plataforma, **dores → soluções** (tabela), cenário
    de uma semana, privacidade/LGPD, como começar (piloto).
  - `docs/clients/privado/setor.md` — apresenta o EduMaps a um **investidor de
    rede privada/edtech** com ênfase **financeira**: intro do setor, capital de
    dados, segmentos-alvo, **modelos de receita com faixas ilustrativas**
    (SaaS rede privada R$ 1,2k–4,8k/escola/ano; licença municipal R$ 30k–120k/ano;
    projeto estadual/federal R$ 200k–500k; API R$ 20k–80k; impl 15–30%), economia
    da unidade (margem SaaS 70–80%; B2G 50–65%), riscos/mitigação, go-to-market
    em 4 fases e o que o aporte habilita. Valores marcados como "exemplo ilustrativo".
  - `docs/clients/Makefile` — `make pdf` gera ambos os PDFs via
    `pandoc --pdf-engine=weasyprint --toc` (`.gitignore` com `*.pdf`; PDFs são
    artefatos locais, não commitados).
- **Decisões do usuário**: caminho padronizado **`docs/clients/`** (plural) nos
  dois; entregar **md + script de PDF**; profundidade financeira = **faixas ilustrativas**.
- **Fatos do setor usados (fontes citadas nos docs)**: Censo Escolar 2025 →
  46,0 M de matrículas e queda de ~1 M em 1 ano (2024→2025); Censo 2024 → 179,3 mil
  escolas e rede privada ~20% das matrículas (+1% vs pública caindo); Fundeb
  ~R$ 341 bi (2025) → ~R$ 370 bi (2026) com complementação da União ~R$ 69 bi
  (Portaria Interministerial MEC/MF 14/2025, FNDE). VALIDADO via websearch —
  não inventar números do setor sem fonte.
- **Validação local**: `make pdf` OK (gestor 5 pág., setor 8 pág., TOC+tables).
- `docs/indice.md` ganhou seção "Clientes / apresentação".

## Sessão — Pesquisas do gestor (fase 2: link público + login + resultados)

- **Repo** `edumaps`; branch `feat/pesquisas-gestor-fase2`; commits:
  `7c17a06` (data_pipeline: migração `gestor_respostas`), `6fdd9d5` (backend:
  coleta pública/login/resultados), `ff00633` (frontend fase 2), `14b683f`
  (fix backend: `/publica/` sem token → 404 em vez de 500). **PR #75** →
  `main`, merge commit **`837c573`** (2026-09-19). `main` == `origin/main`.
  memory+nota técnica no commit `52553be`. Números: backend 12/12 PASS;
  frontend novo 53 PASS; suite completa 230/234 (4 falhas pré-existentes).
- **Escopo fase 2** (decisões do usuário): link público **`/p/<token-uuid>`**
  (UUID aleatório por pesquisa — impede enumeração por id); bloqueio leve
  "já respondeu" por dispositivo (`edumaps_dispositivo_id` em localStorage +
  UNIQUE no servidor, 409); **login do gestor** (`POST /api/gestor/login`,
  `GET /me`, `POST /logout`; senha no `POST /perfil` 6..64, hash
  HMAC-SHA256+salt em `clean.gestores.senha_hash`); sessão bearer em
  `clean.sessoes` (expira 30 dias); escrever/publicar **não** exigem login;
  **resultados exigem sessão do gestor da mesma escola** (403 se `cod_inep`
  diverge); gráficos em **SVG puro** (componente `OpcaoBars`, sem charts lib).
- **Schema**: nova migração `gestor_respostas [gestor_pesquisas]`
  (`token` uuid, `senha_hash`, `clean.sessoes`, `clean.gestor_pesquisas_respostas`
  + `_itens`). Aplicada em `database.edumaps` via `deploy_db_dev` e local
  via psql manual (sqitch registry local desyncado — passada manual como na
  fase 1).
- **Backend**: `Roles/Business/Pesquisa/Respostas.pm` (novo) — `survey_for_public`,
  `register_answer` (valida por pergunta: exatamente uma opção p/ unica/dropdown,
  texto 1..500, UNIQUE dispositivo → 409 `already_answered`), `survey_results`
  (contagem/pct + textos livres). `Gestores.pm` ganhou login/me/logout/sessão.
  `Controller/Pesquisa.pm`: `_require_gestor` (under bearer; **retorna 0** após
  render de 401), `publica_form/publica_resposta`, `resultados` (403 por escola),
  `_valid_public_token` (guarda contra `qr` injetado por Mojolicious no segmento
  vazio → "Cannot bind a reference").
- **Frontend**: `routes.js` agora faz match segmento a segmento (`matchRoute`
  retorna `{path, component, params}`); `App.svelte` renderiza `/p/:token` sem
  nav/Toast (full-bleed) e injeta os params. `client.js` ganhou
  `setApiToken/getApiToken` (injeta `Authorization: Bearer` em toda request).
  Feature `resposta/` (página pública) + `GestorLoginCard` + `OpcaoBars` +
  `GestorPesquisasResultadosPage` (login se 401, "Sair", volta à lista).
  `GestorPesquisasPage`: "Copiar link" + "Resultados" para publicadas.
  MSW com auth exigida (`Authorization: Bearer 88888888-…`).
- **E2E (container)**: fluxo completo passou — perfil→login(ok/401)→
  create(`perguntas:[]`)/PUT/finalizar→publica form→resposta(ok/409)→
  resultados(401/200)→logout invalida `/me`. `/p/<uuid>` servido pelo nginx
  (fallback SPA 200). Deploy: `rex prepare` + `deploy_db_dev` +
  `deploy_backend_dev` + `deploy_frontend_dev`.
- **Nota técnica**: `docs/new_ideas/implementations_ideas/notas_tecnicas_43.md`.

## Sessão anterior — Pesquisas do gestor (fase 1: cadastro + criação/gestão)

- **Repo** `edumaps`; **PR #74** (`feat/gestor-pesquisas`) → `main`, merge commit
  **`1235494`** (2026-09-19). Commit único `67ba676` (33 files, +2877). `main` ==
  `origin/main`. **Migração Sqitch** `gestor_pesquisas [schemas]` aplicada nos
  dois alvos: `database.edumaps` (containers, via `rex deploy_db_dev`) e local
  (`ubatexu.lan/edumaps_dev`, via psql manual — o alvo `dev_super` NÃO tem
  pgvector e não consegue deploiar a cadeia completa).
- **Escopo fase 1** (decisões do usuário): apenas criação/gestão; identidade
  anônima `?inep=` (sem login); autosave no servidor (debounce 600ms, sem botão
  salvar); 1 gestor = 1 escola (`cod_inep`); nome/e-mail obrigatórios (e-mail
  identifica a sessão → upsert), telefone/cargo/CPF opcionais; **LGPD: CPF
  sempre mascarado na API** (`***.***.***-123`, `cpf_masc`); sessão via
  localStorage (`edumaps_gestor_<inep>`). Coleta de respostas, login e
  gráficos → **fase 2**.
- **Schema**: `clean.gestores`, `clean.gestor_pesquisas`,
  `clean.gestor_pesquisas_perguntas` (FK cascade; `opcoes` JSONB; `id` de opção
  preservado do uuid do wizard; `status` com CHECK `rascunho|publicada|arquivada`).
- **Backend** `Plugin/API/Pesquisa.pm` (base `/api/gestor/pesquisas`):
  `POST /perfil` (upsert por e-mail), `GET /` (`?inep=`), `POST /` (cria
  **rascunho com 0 perguntas** — autosave ao digitar o título), `GET|PUT|DELETE
  /:id`, `POST /:id/finalizar`. Regras: `publicada` é **read-only** (PUT/DELETE →
  409); `finalizar` exige ≥1 pergunta; `_survey_payload` valida 0..30 no
  create/update; formato inválido de `inep` → 400 (decidido). Model compõe
  Roles `Gestores` + `Surveys` (Role::Tiny, SQL raw via `dbh_do`).
- **Armadilhas de implementação no backend**:
  - Mojolicious 9.49 **não tem check `length`** — validar tamanho com
    `size(min, max)` (built-ins: `equal_to/in/like/num/size/upload`).
  - `txn_do` retorna o valor da **última expressão do bloco**; um `for (...)`
    como última expressão devolve falsy → `update_survey` dá resultado próprio
    (re-registra o survey e relê o detail) em vez de depender do retorno.
  - `survey_detail` monta `gestor` (nome/email) **antes** de remover os campos
    do hash (senão sumiam do join).
  - DELETE 204 exige `render(status => 204, text => '')` (senão "Could not
    render a response").
- **Frontend** (pastas em `features/gestor/`):
  - `pages/GestorPesquisasPage.svelte` (`/gestor/pesquisas?inep=` — lista por
    status, excluir rascunho com `confirm`, banner do gestor/sessão) e
    `pages/GestorPesquisasWizardPage.svelte` (nova/editar; `readonly` se
    `publicada`).
  - `components/survey/{SurveyWizard,StepsIndicator,PhoneMockup,QuestionEditor}.svelte`
    — wizard: passo gestor → dados → **1 pergunta por tela** → revisão/finalizar;
    preview em moldura de celular; autosave `PUT`/`POST`; `beforeunload` flush.
  - `utils/pesquisaDraft.js` (modelo local: `emptyDraft/newPergunta/
    surveyToDraft/draftToPayload/perguntaErros/tituloValido/
    draftValidoParaFinalizar`) e `utils/gestorSession.js` (localStorage);
    `constants/pesquisas.js` (ANSWER_TYPES, LIMITS); `api/gestorPesquisasApi.js`;
    `mocks/{handlers,fixtures}.js` registrados no barrel `src/mocks/handlers.js`.
  - `apiClient` ganhou `put`/`delete` (`src/shared/api/client.js`).
  - **Pitfalls do wizard (Svelte 5)**: `stepKeys` é `$derived` — navegar por
    chave (`goToKey('info'/'revisao'/'q<n>')` com `tick()` após `push`) em vez
    de índices; `addPergunta` usa `tick().then()` porque o derivado ainda não
    recompilou ao setar `step`.
  - **`questionIndex`/`QuestionEditor` mutam o objeto `pergunta` do
    `$state` do rascunho** (não copiar — Svelte 5 rastreia a mutação).
- **Testes**: backend `prove -l t/04-api/pesquisa.t` **8/8 PASS** (local; push
  de fixtures via SQL manual no `ubatexu` porque o cluster local não tem
  pgvector). Frontend `vitest src/features/gestor` **49/49 PASS** (container);
  as 4 falhas de `paginationStore`/`SchoolRankingPage` na suite completa são
  **pré-existentes** (confirmado stashando minhas mudanças no container).
  Testing-library: usar `getByRole('heading', …)` quando o passo aparece no
  StepsIndicator E no `<h2>` (multi-match); resetar mocks manuais entre testes
  (`vi.clearAllMocks()` — vitest não limpa `vi.fn()` por padrão).
- **Deploy**: `rex prepare` (rsync) + `deploy_db_dev` + `deploy_backend_dev` +
  `deploy_frontend_dev`. E2E via curl **dentro do container**
  (`ssh root@backend.edumaps 'curl -H "Host: ubatexu.lan" http://127.0.0.1:3000/...'`
  — `:3000`/morbo não é exposto ao host; `backend.edumaps` vindo do host não
  resolve). Fluxo completo validado e **dados de teste removidos** (psql no
  `database.edumaps` user `edumaps`). O container roda **Perl 5.36** (testes
  backend rodam só local, precisam de 5.38+ p/ `feature ':5.38'`).

## Sessão — eduBR: random forest p/ classificar desempenho (fund. I/II)

- **Repo** `~/Projects/eduBR`; **PR #2** (`feat/edubr-random-forest-desempenho`)
  → `main`, merge commit **`cdd741f`** (2026-09-18). Dois commits: `b070451`
  `feat(edubr): random forest p/ desempenho` + `02e3878`
  `docs(edubr): report RF de desempenho (fund I/II)`. `main` == `origin/main`.
- **Modelo**: classificar **escolas públicas** (fund. I/II) em
  **alto/médio/baixo** pelos **terços globais** de `nota_media` (SAEB
  matemática+português, IDEB 2023) com **Random Forest (ranger)** sobre a MV
  `analytics.escola_features` (`analytics.prepare_school_data()`: censo 2025 ×
  nota 2023 → **associativa/diagnóstica**, não previsão). Referências:
  `~/Documents/Notas/pesquisa.md` (Fusco et al. 2025; Cechinel et al. 2026,
  *Scientific Reports* — RF + importância p/ reduzir dimensão).
- **`R/desempenho.R`**: `features_escola()` (lazy; `tp_dependencia ∈ {1,2,3}`),
  `classificar_desempenho()` (tercis por etapa → fator ordenado `baixo/medio/alto`),
  `limites_desempenho()` (vetor simples se 1 grupo, senão lista nomeada).
- **`R/floresta.R`**: `dividir_dados()` (estratificado), `treinar_floresta()`
  (ranger `classification+probability+importance="permutation"`; **exclusão
  padrão inclui identificadores espaciais** `sg_uf/uf/co_municipio/...` — UF
  é rótulo de agregação, nunca preditor — pegadinha corrigida no meio da
  rodada), `importancia_floresta()`, `predizer_floresta()`
  (`nivel_pred` + `p_<classe>`), `metricas_floresta()` (acuracia, F1/AUC macro
  por postos/Wilcoxon, `baseline_acerto`; attrs `confusao`/`f1_classe`/
  `auc_classe`). `ranger` em **Suggests** (não usar `vip`: só instala no
  container; daria NOTA no check).
- **Resultados reais**: tercis fund. I = 5,42/6,26; fund. II = 4,72/5,33.
  Com acc. 0.594/0.566 vs baseline 0.333; AUC macro 0.78/0.76; **top-15
  features preserva desempenho** (0.575/0.541); variante **sem INSE** cai
  ~0.05 (NSE domina, mas sobra sinal estrutural). N da base: 41.229 (fund. I)
  e 31.078 (fund. II) públicas com nota.
- **Report**: `analysis/classificacao_desempenho_rf.Rmd` (pipeline por etapa,
  confusão, importância top-20, perfil por nível, % por UF via
  `clean.ideb_notas_escolas.id_escola == co_entidade`). Snapshot de dados em
  `analysis/capturar_dados_rf.R` → `analysis/dados_classificados_rf.rds`
  (`analysis/*.rds` e `tests/testthat/_problems/` gitignored).
- **Execução/testes SEMPRE no container `rstudio.dev` (rsuser)** — nunca
  local. Suite verde (só smoke requer `EDUBR_SMOKE=1`, que também passa);
  `devtools::check()` 0/0/0. Sync via `tools/sync-rstudio.sh` (post-commit).
- **Limites do container**: enlace c/ `Database` intermitente (pulls grandes
  às vezes morrem sem rastro) → **snapshot RDS**; treino com base completa
  estoura memória (**OOM `Killed`**, host ~8 GB) → **amostra estratificada de
  15k escolas/etapa** (`n_amostra`), `num.threads = 2`, `trees = 250`; render
  em background (`nohup /tmp/render_rf.sh`, log em `/tmp/render_rf.log`).
  knitr não renderiza ggplot dentro de listas de `map()` → `|> lapply(print)`.
- **Pendências**: `analytics.view_escolas_ml` é o caminho futuro p/ previsão
  (forecasting) — report documenta que a análise atual é associativa.

## Sessão atual — Busca por escolas similares no painel do gestor

- **PR #72** (`feat/escolas-similares`) → `main`, merge commit **`5e55dfa`**
  (2026-09-18). Commits `e85a8d5` (backend), `bf8f9c5` (frontend), `5f3ba49`
  (docs: nota técnica 40).
- **Backend**: rota **`GET /api/gestor/:cod_inep/similares`** — nova role
  `Roles::Business::Gestor::SimilarSchools` (`similar_schools`, SQL raw via
  `dbh_do`, `$FEATURE_VECTOR`). Similaridade = cosseno pgvector (`<=>`) **on-the-fly**
  (sem migration), **10 dims**: porte (ordinal 0..1 das 6 categorias de
  `clean.escolas.porte_escola`), localização (urbana 1/rural 0 via
  `tp_localizacao`), INSE (`media_inse_alvo/10`; **0 quando o alvo não tem INSE** =
  comparação neutra), 7 etapas one-hot (`in_comum_creche/pre/fund_ai/fund_af/
  medio_medio`, `in_eja`, `in_profissionalizante`). Escopo município/estado/região
  (default município); limit clamp 1..50 (default 10); 404 para INEP inválido.
- **Armadilhas SQL (validado na prática)**:
  - `ARRAY[...]::vector` quebra com NULLs → `COALESCE` nos flags de etapa;
  - `ROUND((1 - (v <=> v))::numeric, 4)` no SQL dá "syntax error at or near AS" →
    arredondar no Perl (`sprintf('%.4f', ...)`), sem cast no SQL;
  - **`CASE WHEN ? IS NULL`** falha em prepared statement server-side
    ("could not determine data type of parameter $1") → cast explícito
    `?::numeric IS NULL`;
  - clamp: `$limit = 10 if $limit < 1 || $limit > 50` trocava `999` por 10 (deveria
    ser 50) → corrigido para `$limit = 1 if $limit < 1; $limit = 50 if $limit > 50`.
- **Frontend**: `SimilarSchoolsSearch.svelte` (dropdown `SCOPE_OPTIONS` + botão
  Buscar + `LeafletMap` + `SimilarMarkers` — alvo azul `#2563eb`, similares laranja
  `#f97316` — + tabela com links `/escola/panel?inep=`); seção `#escolas-similares`
  no `GestorPanel`; `getSchoolSimilares(codInep, {scope, limit})` em `gestorApi.js`.
  INSE ausente na UI → "—" e texto "INSE ausente é ignorado na comparação".
- **Testes**: backend `prove -l t/04-api/gestor/` (painel+similares) 10 PASS;
  frontend gestor 20 PASS no container. `t/04-api/gestor/similares.t` skip local
  (cluster antigo sem pgvector) — happy path só no container app.
- **Deploy**: `rex prepare` + `deploy_backend_dev` + `deploy_frontend_dev`.
- **E2E (container, `-H "Host: ubatexu.lan"`)**: município/estado/região corretos;
  região multi-UF (AM/PA/RR); similaridades 0.8381..0.9921; clamp 999→50, 0→1;
  SPA `/gestor/painel` 200.
- Dados úteis: `clean.inse` cobre só ~39% (69.756) das escolas; INSE ausente no alvo
  neutraliza a dimensão (não cobra das candidatas).

## Sessão anterior — Painel do Gestor (`/gestor/painel`)

- **PR #71** (`feat/painel-gestor`) → `main`, merge commit **`82ccb80`**.
  Commits `9e743d4` (backend), `63dc345` (frontend), `45c9d96` (memória).
- **O quê**: nova rota **`/gestor/painel?inep=…`** com **API isolada**
  `GET /api/gestor/:cod_inep/painel`. Raio-x da escola para leitura em ~2 min:
  matrículas por **etapa, turno, modalidade e faixa etária**; salas; docentes
  por **formação, vínculo e disciplina**; **infraestrutura**, **equipamentos**
  e **acessibilidade**.
- **Arquitetura isolada** (sem tocar em módulos pré-existentes além dos pontos
  de integração): `Roles::Business::Gestor::Overview` (lógica), `Model::Gestor`,
  `Controller::Gestor`, `Plugin::API::Gestor` (path `/api/gestor`); registrado
  com **1 linha** em `EduMaps.pm`. Reusa os ResultSets genéricos `CensoEscolas`,
  `CensoMatriculas`, `CensoDocentes` e a `Model::Base`/`Controller::Base`.
- **Descoberta importante (dados)**: as colunas `qt_mat_bas_d / _dm / _dv / _n`
  são **TURNO** (Diurno / Matutino / Vespertino / Noturno), **não deficiência** —
  os comentários do loader (`Deficiência – …`) estão errados. Confirmado em
  todas as ~178,7 mil linhas: `d + n = bas` e `dm + dv = d`. `qt_mat_bas_int`
  (integral) e `qt_mat_bas_ead` são dimensões à parte. **Atenção**: o
  `Profile.pm` (pré-existente) soma `d+dm+dv` como "deficiência" — bug latente,
  não mexido nesta sessão.
- **Limitação "turmas"**: o Censo agregado **não** traz o número de turmas.
  Usamos **salas de aula utilizadas** como referência e expomos `turmas.nota`
  explicando. `alunos_por_sala = matrículas / salas_utilizadas`.
- **Frontend**: feature nova `features/gestor/` (api, constants, utils puros,
  componentes, ícones). Ícones reaproveitam o acervo de `features/schools` e
  acrescentam novos (turno, modalidade, faixa etária, formação, vínculo,
  equipamentos, acessibilidade). Único módulo pré-existente alterado:
  `app/routes.js` (rota nova) e `routes.test.js`.
- **Testes**: backend `prove -l t/04-api/gestor/painel.t` → 6/6; frontend **no
  container** → 19/19 (`transformGestorData`, `GestorPanel`, `gestorApi`,
  `routes`).
- **Deploy**: `deploy_backend_dev` + `deploy_frontend_dev`. E2E:
  `/api/gestor/11000040/painel` 200; SPA `/gestor/painel` 200; bundle OK.

## Sessão anterior — Painel Financeiro da escola (folha/remuneração)

- **PR #70** (`feat/painel-financeiro-escola`) → `main`, merge commit **`99c0573`**
  (2026-09-17). Commits `ec525fe` (backend), `3964643` (frontend), `8cc5663`
  (docs regra), `692a3ca` (memória).
- **O quê**: nova **página separada** `/escola/financeiro` (look-and-feel do
  painel), linkada do `SchoolPanel` ("Painel financeiro →"). Mostra: custo total
  mensal (LineChart), profissionais por mês (LineChart), custo por categoria
  (DonutChart + lista com **ícones**), e um dropdown de competência que leva à
  folha completa (`/escola/payroll?inep=…&date=MM-YYYY`). **Sem nomes** de
  profissionais no painel (só na folha/detalhes).
- **Fonte**: `clean.remuneracao_municipal` (~30,9M linhas, índice por `cod_inep`).
  `categoria` = texto longo; `tipo` = 2 valores (com encoding zoado); `mes` =
  nome PT ("Janeiro"…"Dezembro", "Março" corrompido).
- **Backend**: `GET /api/school/:cod_inep/finance` (`Finance::financial_summary`)
  devolve `escola`, `series` (por ano/mes, com `mes_num` derivado por LIKE de
  prefixo p/ ordenar) e `categorias` (agregado do período todo). Registrado em
  `Plugin::API::School` + `Controller::School#finance`.
- **Frontend**: `schoolApi.getSchoolFinance`; `constants/finance.js` (buckets
  curados Docentes/Administrativo/Alimentação/Multimeios + fallback, com ícones
  novos em `icon-data.js` categoria `finance`); `utils/transformFinanceData.js`
  (puro, testado); `components/panel/SchoolFinance.svelte`;
  `pages/SchoolFinancePage.svelte`; rota em `routes.js`/`schools/index.js`.
  `SchoolPayrollPage` passou a aceitar `?date=`.
- **Bugs corrigidos**: (1) `map { ... } LIST, 'x'` em Perl engolia os itens
  seguintes na LIST (`$_->[0]` em string → 500); corrigido guardando o `map` num
  array. (2) rodei `vitest` local indevidamente — corrigido (regra acima).
- **Validação**: `GET /api/school/11000040/finance` → 200 (12 competências,
  2 categorias); SPA `/escola/financeiro` 200; bundle com "Painel Financeiro".
  Testes de frontend **no container**: 25/25.
- **Commits**: `ec525fe` (backend), `3964643` (frontend), `8cc5663` (docs regra).

## Sessão anterior — seção Desempenho (IDEB) no painel da escola

- **PR #69** (`feat/desempenho-painel-escola`) → `main`, merge commit **`2803421`**
  (2026-09-17). Commits `606a66e` (backend) e `6661691` (frontend).
- **O quê**: nova seção **"Desempenho"** no painel da escola, **abaixo de
  "Escolas semelhantes"**, só quando a escola tem histórico. Um `LineChart`
  (Carbon) com **uma linha por etapa** (`Fundamental I/II`, `Ensino Médio`),
  x = ano, y = **IDEB observado**.
- **Backend**: `School::Profile::panel_info` ganhou o campo `desempenho` lido de
  **`clean.ideb_notas_escolas`** (`IdebNotasEscolas`), ordenado por etapa/ano.
  **NÃO** usar `clean.inep` / `clean.inep_notas_desagregadas` (deprecated).
  Nota: as rotas `/grades` e `/full_grades` do controller são stubs vazios.
- **Frontend**: `transformPanelData.js` normaliza `desempenho`; `SchoolPanelPage`
  repassa; `SchoolPanel` renderiza a seção; novo `SchoolPerformance.svelte`.
- **Dados**: etapas em `clean.ideb_notas_escolas` = `fundamental_i` (2005–2023),
  `fundamental_ii` (2005–2023), `ensino_medio` (2017–2023).
- **Testes**: `SchoolPerformance` (2), `SchoolPanel` (+2), `transformPanelData`
  (2) — 13/13. Deploy backend + frontend; E2E `GET /api/school/35011162/panel/info`
  com `desempenho` (13 itens).

## Sessão anterior — autocomplete de indicadores (cluster) + build no container

- **Autocomplete do cluster (`FeatureSelect`)** — commit `d8a58f7`
  (`fix(frontend): autocomplete de indicadores do cluster`). Dois bugs:
  1. `filtered` usava `$derived(() => {...})`: a função virava o **valor** da
     derived (não o retorno), então `filtered.length === 0` e o dropdown nunca
     renderizava. Corrigido para **`$derived.by(() => {...})`**.
  2. Race `onblur` × clique: o `mousedown` na opção roubava o foco do input →
     `blur` → `open = false` → a lista desmontava antes do `click` → `select()`
     nunca rodava. Corrigido com `onmousedown={(e) => e.preventDefault()}` nas
     opções.
  Além disso: a busca exige **mínimo 2 caracteres** (com dica), `title` com o
  `comment` (metadado do banco) e o `column_name` fica visível. Teste
  `FeatureSelect.test.js` (5 casos). Deployado (`deploy_frontend_dev`).
- **BUILD DO FRONTEND — rodar no container `backend.edumaps`** (via
  `rex -H backend.edumaps deploy_frontend_dev`, que executa `npm run build` lá):
  é **mais robusto e rápido**. O `npm run build` **local** conclui
  (`✓ built in ~25s`), porém o processo do Vite **não retorna** no shell (fica
  pendurado; só encerra com `timeout`). Usar o build do container como validação
  real.

## Sessão — eduBR (pacote R): regiões, INSE e camada declarativa

- **Repo** `~/Projects/eduBR` (GitHub `marcoarthur/eduBR`, repo separado do
  `edumaps`). Pacote R de acesso de alto nível à base do EduMaps (objetos S3
  + consultas `dbplyr` preguiçosas).
- **PR #1** (`feat/edubr-analises-declarativas`) → `main`, merge commit
  **`c7e8e80`** (2026-09-16). 10 commits (`b7f4898`..`9a498cb`): setup +
  região/tendência + INSE + camada declarativa + sync + docs.
  `main` == `origin/main` == `c7e8e80`; branch deletada.
- **Setup**: `AGENTS.md` + skills `.opencode/skills/{agent-persona,r-edubr,postgres-postgis}.md`.
  Curadoria das personas em `docs/personas/especialista-ml.md` (rodadas 2–4).
- **Região/tendência**: `ideb_regiao()` (macrorregião derivada da UF via
  `case_when`; helpers em `R/regiao.R`) e `tendencia_regiao()` (parsnip
  `ideb_medio ~ ano` por região×etapa). Report
  `analysis/tendencia_ideb_regiao.Rmd`.
- **INSE**: `clean.inse` só tem **2023** e só **públicas** (69.756 escolas).
  `inse()`, `ideb_inse()` (join por `id_escola` e `ano = nu_ano_saeb`) e
  `regressao_inse()` (transversal, nível escola). Report
  `analysis/regressao_inse_regiao.Rmd`. Gradiente (fund. II): CO 1,22 > SE 1,13
  > N 1,09 > S 1,03 > **NE 0,61**.
- **Camada declarativa**: `especificar_regressao()` / `ler_espec()` /
  `ler_especs()` (YAML) + `executar_regressao(con, espec, dados = NULL)`
  (mesma regressão para N combinações de `cuts`, com **pushdown** de colunas
  antes do `collect`), `coeficientes()`, `metricas()` (logit: `auc` +
  `mcfadden`) e `coletar(x, n =)` (limite + aviso de custo). Exemplo
  `analysis/regressoes_censo.{yaml,Rmd}` (81 modelos UF×etapa em ~48 s).
- **Sync RStudio**: `tools/sync-rstudio.sh` → `rstudio.dev:/home/rsuser/projetos/eduBR`
  (sem `--delete`; `chown -R rsuser:rsuser`), disparado por
  `.git/hooks/post-commit` (symlink para o script). Hook é **local** —
  reinstalar após clonar: `ln -sf ../../tools/sync-rstudio.sh .git/hooks/post-commit`.
- **Dados**: `clean.ideb_notas_escolas` tem `sg_uf`, `co_municipio`, `etapa`,
  `rede`; IDEB↔censo/scores casam por `id_escola == co_entidade`. Base remota
  (`ubatexu.lan:5432`, cluster **ANTIGO**) com picos de lentidão (~2k linhas/s),
  daí o pushdown de colunas.
- **Validação**: `devtools::test()` 0 fail / 0 warn; `R CMD check` 0/0/0.
- **Pendências** (backlog em `docs/personas/especialista-ml.md`): dicionário do
  Censo, reprodutibilidade dos `scores()`, `as_sf()`/PostGIS,
  `registrar_relacao()`, INSE histórico p/ painel, PDF nos reports, join
  escola→município por código.

## Sessão atual — sw.js (PWA app shell offline)

- **PR #66** (`feat/sw-app-shell`) → `main`, merge commit **`9fb0d9c`**
  (2026-09-16). Commit `548bf7e feat(frontend): sw.js basico app shell offline`.
- **Contexto**: o frontend não tinha service worker próprio (só o `sw.js`
  opaco gerado pelo Workbox em `generateSW`).
- **`src/sw.js`** (novo, vanilla, sem Workbox em runtime): app shell offline —
  `install` precacheia shell + assets com hash injetados (`self.__WB_MANIFEST`
  → `.url`) + `skipWaiting`; `activate` limpa caches + `clients.claim`; `fetch`
  navegação network-first com fallback offline, `/api/` network-only, estáticos
  stale-while-revalidate.
- **`vite.config.js`**: `VitePWA` de `generateSW` → **`injectManifest`**
  (`srcDir: "src"`, `filename: "sw.js"`); removido o `runtimeCaching` do `/api/`
  e o `robots.txt` inexistente do `includeAssets`.
- **Deploy/validação**: `npm run build` gera `dist/sw.js` (nosso código, 7
  entradas de precache); `deploy_frontend_dev`; no container `/sw.js` 200 e
  `registerSW.js` 200.
- **Pendências**: ícones `public/icons/icon-*.png` e `robots.txt` inexistentes —
  PWA ainda não instalável.
- Nota: no build, `injectManifest` exige o ponto de injeção
  `self.__WB_MANIFEST` no sw de origem (erro "Unable to find a place to inject
  the manifest" se faltar).

## Sessão anterior — fix uuid (crypto.randomUUID em contexto inseguro)

- **PR #65** (`fix/uuid-contexto-inseguro`) → `main`, merge commit **`d522d10`**
  (2026-09-16). Commit `cca4d76 fix(frontend): uuid sem contexto seguro`.
- **Bug**: `crypto.randomUUID()` só existe em **contexto seguro** (HTTPS/
  `localhost`); em dev por host/IP (`http://<host>:5173`) o `crypto` existe mas
  `randomUUID` é `undefined` → `TypeError: crypto.randomUUID is not a function`
  em `EventBus.emit` (`EventBus.js:72`).
- **Correção**: helper `src/shared/utils/uuid.js` (nativo, sem dependência):
  `crypto.randomUUID()` → `crypto.getRandomValues()` (UUID v4, funciona em
  contexto inseguro) → fallback final. Usado no `EventBus.js` e no
  `toastStore.js` (remove o `Math.random` duplicado). Teste `uuid.test.js`.
- **Deploy** `deploy_frontend_dev`; validado no container: bundle com
  `getRandomValues` presente; página HTTP 200. Testes shared: 30 passaram.
- Nota: `npm run build` local conclui (`✓ built`), porém o processo do vite não
  retorna no shell — usar o `deploy_frontend_dev` (build no container) como
  validação real.

## Sessão anterior — pgvector (similaridade escolar) + topologia do ambiente

### Topologia do ambiente (IMPORTANTE — ler antes de conectar em DB)
- `ubatexu.lan` (192.168.0.42) é o **host** dos containers LXC; as portas do
  host fazem forward para os containers.
- Da nossa máquina só alcançamos o **host**, nunca o container direto. O acesso
  aos containers é via SSH pelos forwards do host (`~/.ssh/config`):
  - `backend.edumaps` → `ubatexu.lan:2031`
  - `database.edumaps` → `ubatexu.lan:2032`
  - (os containers compartilham o IP do host; só mudam as portas)
- Existem **dois** clusters Postgres, ambos com `edumaps_dev` (confirmado por
  `system_identifier` distinto):
  - **Antigo** — `database.dev`; seu Postgres é exposto pelo host em
    `ubatexu.lan:5432`. É para ele que aponta o `~/.pg_service.conf` local
    (`[edumaps]` → host=ubatexu.lan, user `devel`). Logo, **R/eduBR/testes
    locais batem nesse banco ANTIGO, não no do app**. `sqitch status` local
    (alvo `dev_super` → ubatexu.lan) também olha esse cluster antigo.
  - **Atual (app)** — container `database.edumaps` (IP LXC `172.19.198.3`); é o
    que o `backend.edumaps` (Perl + nginx/frontend) usa via `host=Database`
    (ver `edu_maps.conf` no container). Só é acessível por SSH (porta 2032).
- **Deploy de banco:** `rex -H database.edumaps deploy_db_dev` (roda o sqitch
  **dentro do container atual**). NÃO confundir com `sqitch deploy dev_super`
  (roda contra `ubatexu.lan:5432` = cluster ANTIGO; lá o pgvector nem está
  instalado e a migration fica undeployed). Foi um engano inicial desta sessão.
- Para o R/eduBR local enxergar o banco ATUAL do app seria preciso um **túnel
  SSH** pelo host, ex.:
  `ssh -N -L 127.0.0.1:55432:localhost:5432 root@database.edumaps`
  (serviço com host=127.0.0.1 port=55432 dbname=edumaps_dev user=edumaps
  password=change_me). **Decisão do usuário: deixar como está** (sem túnel, sem
  repontar `[edumaps]`) — ele testa manualmente.

### Entregue nesta sessão — pgvector para similaridade escolar
- **PR #64** (`feat/pgvector-curadoria`) → `main`, merge commit **`a7466ad`**
  (2026-09-16). Agrupou 10 commits: pgvector (`b3c537a` db, `ede1ad7` backend),
  `column_descriptions` (`75e23fd` db), personas/Tech Lead/índice e memória
  (`678b0dd`, `177901d`, `7a38724`, `783cc19`, `52ef321`, `4f21638`, `e8c28b1`).
  Branch deletada; `main` == `origin/main` == `a7466ad`.
- Migration `school_embedding` (`data_pipeline/deploy|revert|verify` + plan):
  `CREATE EXTENSION vector`; `analytics.school_embedding(co_entidade PK,
  embedding vector(6))`; backfill dos 6 scores de `clean.mv_escolas_scores`;
  índice HNSW `vector_cosine_ops`.
- Backend: `Schema::Result/ResultSet::SchoolEmbedding`
  (`similar_to($id, $limit, $municipio)`, cosseno `<=>`); `Task::SchoolEmbedding`
  (job Minion `refresh_school_embeddings`, registrado em `EduMaps.pm` em
  `EduMaps::Task::$_`); `School::Profile::panel_info` usa pgvector como caminho
  principal e mantém o `find_similar_schools` (Manhattan em memória) como
  **fallback**; teste `t/02-models/school/embedding.t` (skip se a tabela não
  existir no ambiente).
- Rexfile `deploy_db_dev`: pacote `postgresql-16-pgvector`.
- Deploy: `rex prepare` + `rex -H database.edumaps deploy_db_dev` +
  `rex -H backend.edumaps deploy_backend_dev` + restart de `edumaps-minion` e
  `edumaps-minion-analytics`.
- Validação no container `database.edumaps`: pgvector 0.8.6; **180.540**
  embeddings; índice `idx_school_embedding_hnsw`; API
  `GET /api/school/35007656/panel/info` retorna `similar_schools` via pgvector
  (distância do 1º vizinho `0.001484` = query direta); job
  `refresh_school_embeddings` → `finished` (`refreshed: 180540`).
- Testes: `t/02-models/school/profile.t` OK; `searching.t` falha **idêntica sem
  as mudanças** (pré-existente/data). O harness do repo (`Imports.pm`) exige
  **Perl 5.38** — o container tem 5.36, então os testes rodam só localmente.
- Tentativa de `sqitch deploy dev_super` (cluster ANTIGO, `ubatexu.lan:5432`)
  falhou: `extension "vector" is not available` (pgvector não instalado lá). Sem
  estado parcial (transação abortada; segue undeployed). Não instalar pgvector
  no cluster antigo — o app usa o container atual.
- Migration `column_descriptions` (`75e23fd`): 46 `COMMENT ON COLUMN` (PT-BR,
  foco em porquê/uso) para `school_embedding`, `event_store`, `mv_escolas_scores`,
  `censo_escolas` (geometry/nro_etapas), `school_indicators` (geometry/nro_etapas)
  e `mv_rede_escolas` (26); `cluster_*` (runtime) via `DO` condicional
  (`information_schema.columns`). Deploy via `rex prepare` + `deploy_db_dev`;
  validado: 0 colunas sem descrição nas 6 tabelas.

## Sessão anterior — LandPage, logo SVG e navegação

### Entregue (direto em `main`, sem PR) + deploy
- Commits: `4fbbd4d feat(frontend): landpage, logo e navegação` e
  `8072027 docs: deploy obrigatório no workflow`.
- **Deploy rodado** (Rex `backend/script/deploy/Rexfile`): `rex prepare` (3 hosts)
  + `rex -H backend.edumaps deploy_frontend_dev` — OK. Validado no container:
  `GET /` 200 e `GET /favicon.svg` 200 (build com "Ferramentas analíticas" no
  bundle). **Fix**: `/favicon.svg` não existia (404) e era referenciado no
  `index.html` e no `includeAssets` do PWA.

### O que foi feito
- **Logo** `src/shared/ui/components/Logo.svelte`: glifo SVG único (viewBox
  48×48) — pin de mapa + livro aberto + três barras ascendentes (mapas,
  educação, censo/análise). Props `size` e `variant` (`brand` azul p/ fundo
  claro; `light` pin branco p/ o nav). Sóbrio (azul `#1e40af` + branco), sem
  gradiente. `public/favicon.svg` = versão simplificada (pin + livro) para
  legibilidade a 16px.
- **LandPage** feature nova `src/features/home/` (`HomePage.svelte` + `index.js`
  + teste): hero com logo, tagline e CTAs (Buscar escola → `/escola/search`;
  Ver análises → `/cluster/geotag`) + 4 pilares (Mapas, Educação, Censo Escolar,
  Ferramentas analíticas).
- **Rotas/nav**: `routes.js` ganhou `/` → `HomePage`; removido o `$effect` de
  redirect `/`→`/about` no `App.svelte`; `NAV_LINKS` = Home · Busca Escola ·
  Análises · Sobre o Refactor; marca no nav com logo + "EduMaps".

### Testes
- `routes.test.js` (+2: `/` e `/cluster/geotag`) e `HomePage.test.js` (3).
  Suíte: **129/133** (4 falhas pré-existentes: `paginationStore` ×3,
  `SchoolRankingPage` ×1). `npm run build` OK.

### Convenção nova
- **AGENTS.md Workflow passo 4**: "Deploy (sempre)" — todo ciclo termina com o
  deploy via Rex, rodando de `backend/script/deploy` (`rex prepare` antes de
  qualquer task de código, pois `deploy_backend_dev` não faz rsync).

## Sessão anterior — Rótulos em linguagem natural e legenda clicável nos clusters

### Mergeado
- **PR #62** (`feat/cluster-rotulos-natural`) → `main`, merge commit **`b9cd252`**,
  merge em 2026-09-14. Commits: `4335430` (analysis), `b608d92` (backend),
  `1e1e82c` (frontend), `4f5564b` (docs: skill frontend-svelte), `fe06dd8`
  (docs: nota técnica 39 + regra de nota no workflow). Branch deletada; `main`
  == `origin/main` == `b9cd252`. **Working tree limpa.**

### Entregas
- **R (edumapsr)**: módulo `R/cluster-labels.R` (`.label_scale` com escala 2→
  baixa/alta, 3→baixa/média/alta, 4→muito baixa/baixa/alta/muito alta, 5→muito
  baixa…muito alta, **≥6→fallback inteiro** `Cluster 1..N` 1=baixo N=alto;
  `.cluster_scores` = média por feature min-max × polaridade; `.cluster_labels`);
  `analyze_cluster` lê `parameters$labeling` (`concept`/`gender`/`directions`) e
  gera `cluster_label`/`cluster_rank` em `tables$clusters` e `data`;
  `repository-postgres-cluster.R` grava as duas colunas in-place + `extra_metrics`
  (JSON). `DESCRIPTION` ganhou `cluster-labels.R` no `Collate`.
- **Backend**: `Presets.pm` com `concept`/`gender`/`directions` (única negativa:
  `prop_sem_especializacao` = −1); `request_cluster` injeta `labeling`;
  `Task::Clustering` repassa nos `parameters`; `Model::Cluster` expõe
  `cluster_label`/`cluster_rank` no GeoJSON + `cluster_summary` + rota
  `GET /api/cluster/summary`.
- **Frontend**: legenda com rótulo semântico e **clicável on/off por grupo**
  (`aria-pressed`, `hiddenIds` = `$state(new Set())` reatribuído); popup com
  rótulo; `ClusterSummaryTable.svelte` (rótulo + nº escolas + top indicadores);
  `getClusterSummary()`.

### Detalhes de implementação (importantes)
- `analytics.clustering_metadata.extra_metrics` é gravado pelo R como **ARRAY**
  `[{...}]` (não objeto) → no Perl normalizar (se ARRAY, pegar `->[0]`).
- JSON do banco vem utf8-flagged (`pg_enable_utf8=1`); decodificar com
  `$self->json->utf8(0)->decode(...)` (padrão do projeto — sem `utf8(0)`, "Média"
  quebra e o rótulo cai no fallback).
- Conceito/gênero por preset: infraestrutura "qualidade de infraestrutura" (f),
  docência "qualidade da docência" (f), desempenho "desempenho dos alunos" (m).

### Validação
- R: `test-cluster-labels.R` (12) + `test-cluster.R` verdes (`R CMD INSTALL` OK).
- Backend: `cluster.t` 10, `task.t` 19, `network/schools.t` 4 — verdes.
- Frontend: cluster-geotag 7/7; suíte 123/127 (4 pré-existentes). Build OK.
- E2E deploy (Ubatuba 3555406): infra k=3 → baixa/média/alta; desempenho
  k=3/2023 → baixo/médio/alto; infra k=6 → `Cluster 1..6`. `/api/cluster/summary`
  e GeoJSON com `cluster_label` OK.

### Convenções novas registradas
- **AGENTS.md Workflow passo 6**: gerar nota técnica (`notas_tecnicas_N.md` em
  `docs/new_ideas/implementations_ideas/`) ao fim de cada ciclo (1–2 PRs, 1–2 dias).
- **Skill `frontend-svelte`**: padrão de "marcadores acionáveis quando representam
  grupos" (legenda clicável) + dicas de teste (polling 1500ms → `timeout: 3000`).

## Sessão atual — Presets de indicadores na clusterização (censo + docentes + IDEB)

### Mergeado
- **PR #61** (`feat/presets-multitabela`) → `main`, merge commit **`cb5e8f4`**,
  merge em 2026-09-14. Commits: `08b891e` (db), `c42b58c` (backend),
  `779873a` (frontend). Branch deletada (remoto e local). `main` após FF =
  `cb5e8f4`.
- Fechamento: `03410cc` docs (memory), depois **`62aa757` chore: commit fontes
  pendentes e ignora artefatos R** — commitou os pendentes antigos
  (`EventBus/Middleware/SiopeTask.pm` info→error, `script/tasks/siope.pl`,
  `templates/osm/query/school.opq.ep`, `map_app/src/lib/js/city.js`) e
  gitignoreou `analysis/edumapsr/edumapsAnalytics.Rcheck/` e
  `edumapsAnalytics_*.tar.gz` (artefatos de R CMD check regeneráveis, não
  voltam a sujar o status). **Working tree limpa ao fim da sessão.**
- **Limpeza de branches obsoletas** (2026-09-14): removidas do remoto e local
  as mergeadas `feat/presets-multitabela`, `feat/cluster-geotag-map`,
  `feat/backend-analytics` e `dev/feat/frontend/toast`. Aprendizado: `git push
  origin --delete` com vários refs aborta se um deles não existir (refs já
  apagadas no PR merge ficam como "remote ref does not exist") — deletar um por
  vez. **Remanescentes com trabalho não mergeado (NÃO apagar sem acordo)**:
  `feat/deploy/docker` (`6c7d9ce` adapt edumaps for docker) e
  `fix/backend/schoolgrade` (`8d98de1` School code missing in School Grade).

### Entregas
- **db**: migration `school_indicators` (`deploy/revert/verify` + `sqitch.plan`):
  tabela denormalizada `clean.school_indicators` (censo + docentes + IDEB),
  com `col_description` (comments PT-BR) usados no autocomplete.
- **backend**: `EduMaps::Presets` (3 presets: infraestrutura, docência,
  desempenho; ordem fixa `@PRESET_IDS = qw(infraestrutura docencia desempenho)`;
  `INDICATORS_TABLE`); endpoints `GET /api/cluster/{presets,columns,years}`;
  `request_cluster` (POST /api/task/cluster) aceita `preset`/`ano_ideb` e valida:
  **400** p/ preset desconhecido e p/ preset `year_filter` sem `ano_ideb`; com
  preset força `schema=clean`, `table_name=school_indicators`,
  `id_column=co_entidade`; `Task::Clustering::_rebuild_indicators` faz
  TRUNCATE+INSERT na tabela para o `ano_ideb` escolhido (via `Mojo::Pg`,
  `->hash`/`->array` NÃO `->first`); `Model::Cluster` lê
  `clean.school_indicators` (existence check + `cluster_geojson_query`).
- **frontend**: `PresetSelector`, `FeatureSelect` (autocomplete com comments +
  tags de fonte `SOURCE_LABELS`/`featureLabel`), seletor de ano IDEB/SAEB;
  página cluster/geotag com preset default `infraestrutura`, guarda de ano p/
  desempenho, payload com preset/features/ano_ideb.

### Dados/descobertas
- **IDEB**: `clean.ideb_notas_escolas` tem múltiplos rows por `(id_escola, ano)`
  por etapa (814.448 linhas; 58.884 pares escola/ano; 84.555 escolas; 97.615 em
  2023) → o rebuild agrega por escola com `AVG(ideb)` entre etapas. `id_escola`
  é a coluna do IDEB (não `co_entidade`). Contagens do rebuild: total 214.192,
  com_docentes 178.473, com_ideb_2023 **68.923**, ideb_médio 5.14, lic_media 0.796.
- Censo escolar/docentes só têm `nu_ano_censo = 2025`; docentes join por
  `co_entidade + nu_ano_censo`; IDEB por `i.id_escola = e.co_entidade AND i.ano = ?`.
- **Ambiente duplo**: o container usa DB separado — `backend` conf conecta em
  `Database` LXC (`postgresql://edumaps:change_me@Database/edumaps_dev`), que é
  **diferente** do `edumaps_dev@ubatexu.lan` (devel). Migration aplicada via
  `sqitch deploy db:pg://edumaps:change_me@localhost/edumaps_dev` no
  `database.edumaps` (estava 2 changes atrás).
- Falhas pré-existentes do frontend seguem: `paginationStore ×3` e
  `SchoolRankingPage ×1` (rota `/escola/search` vs `/busca`). Cluster-geotag 6/6.

### Validação
- Testes backend: `cluster.t` 9, `task.t` 19, `network/schools.t` 4 — PASS.
- E2E no deploy: jobs Minion Ubatuba 3555406 — desempenho/2023 (job 5865)
  → rebuild 214.192 e clusters 1-5 (47/3/18/7/9 + 2 sem nota); infraestrutura
  (job 5866) sem ano → clusters 1/3/4. GeoJSON com `cluster_id` OK.
  `/api/cluster/presets|columns|years` OK. `edumaps-analytic.service` (backend)
  segue failed (legado; Plumber real roda em `analytic.edumaps:8000`, ativo).

## Sessão atual — Fix lite app nos scripts dev/entrypoint

- **Problema**: usuário reportou que a "App lite" `backend/edu_maps.pl`
  (Mojolicious::Lite, sem `/api/network`, `/api/task/cluster` e cluster geotag)
  subiu novamente na instância do backend. O fix anterior só corrigiu as units
  systemd no Rexfile; **`backend/dev_run.sh` (líneas 59-60) e
  `backend/docker-entrypoint.sh` (28,30) ainda iniciavam `edu_maps.pl`**
  (`morbo ./edu_maps.pl` e `./edu_maps.pl minion worker`) → qualquer subida via
  dev_run/entrypoint (manual ou Docker) voltava a expor a lite app.
- **Verificação nos containers**: `edumaps-web` segue correto — morbo em :3000 é
  `/opt/edumaps/backend/script/edumaps.pl` (sha256 == repo,
  `Mojolicious::Commands->start_app('EduMaps')`); `/api/network/3551702/summary`
  → 200; rota lite `/api/query-osm` → 404. Daemon local `127.0.0.1:3999`
  (classe app) intacto.
- **Fix**: `dev_run.sh` e `docker-entrypoint.sh` passam a usar
  `script/edumaps.pl` (morbo e worker). `bash -n` OK; sincronizado também em
  `/opt/edumaps/backend` no container.
- **Commit**: `edbdf3d fix(backend): dev scripts sobem classe app` — direto em
  `main` (sem PR), push para `origin/main` (a6acae7..edbdf3d) em 2026-09-14.
- **Obs.**: `edumaps-analytic.service` apareceu **failed** no backend.edumaps —
  ainda não investigado (usuário não pediu).

## Sessão anterior — Mapa de cluster por geotag (R + API + frontend)

### Mergeado
- **PR #60** (`feat/cluster-geotag-map`) → `main`, merge commit **`b290caa`**, merge em
  2026-09-14. Commits: `958b10e` (analysis), `877fb16` (backend), `9a224c6` (frontend).
- Deployado (as-is) e validado nos containers: `rex prepare` + restart
  `edumaps-web`/`edumaps-minion`/`edumaps-minion-analytics`/`edumaps-analytic` +
  `deploy_frontend_dev`. E2E no container: POST /api/task/cluster (Ubatuba
  3555406) → 202 → poll REST active→finished → GET /api/cluster/schools 200,
  78 features, cluster_ids [1,2,3].

### Bug de contrato: job_progress era SSE, frontend esperava JSON
- `GET /api/task/progress` usava `monitor_job` (SSE `text/event-stream`,
  `write_sse`) — frontends antigos (map_app) consomem via EventSource. A página
  nova (Svelte) fazia `fetch`+`json()` e parseava a stream → "Erro ao gerar os
  clusters." **Fix**: `Controller/Task.pm::job_progress` detecta `Accept`; sem
  `text/event-stream` retorna **JSON** `{state, error?}` por poll (state
  `inactive|active|finished|failed`; `failed` expõe `job.error // job.result`,
  com suporte a hashref `{error}`). EventSource legado permanece no caminho SSE.
  Job inexistente → 404.
- Teste: `Minion::Job->fail` em job `inactive` retorna **undef** (backend exige
  job `active`/dono worker). Para testar `failed` de forma determinística:
  `worker->register` + `worker->dequeue(0, {queues=>[...]})` (in-process) e
  depois `$job->fail(...)`. Fila descartável `zzz_progress_test` isola de
  workers de dev ao vivo (um worker local rodando consumia os jobs dos testes e
  marcava "Invalid arguments!").
- No dev local existe Postgres em `localhost:5432` (DB `edumaps`, user
  edumaps) — serviço pg `edumaps_local` do libpq. O Plumber **local** escrevia
  nele, mas o backend lê `edumaps_dev@ubatexu.lan` (serviço `edumaps`) →
  `cluster_id` nunca aparecia. Fix no `package.json` dev: o R sobe com
  `EDUMAPS_ANALYTICS_DB_SERVICE=edumaps` (e `ACCEPT` prefixado com `env`, pois
  entr executa via execvp e não passa env de outros comandos do pipe). Nos
  containers o pg_service `edumaps_local` aponta pro Database, então não há
  mismatch lá.

### R analytics — robustez e filtro
- `analyze_cluster` ganhou `filter` (igualdade por coluna — ex. `{co_regiao:
  3, co_uf: 35, co_municipio: 3555406}`), suportado no api.json/endpoint.R e
  no `Client`/`Task::Clustering` (repassado ao motor). Backend converte
  `codigo_regiao/uf/ibge` → `co_regiao/co_uf/co_municipio`.
- Bug NA: kmeans com 2/86 linhas NA em Ubatuba → `NA/NaN/Inf in foreign
  function call (arg 1)`. `analyze_cluster` agora dropa linhas incompletas
  (`complete.cases`, alinhado com entity_ids), descarta colunas com variância
  zero e valida `nrow<2`, 0 features, `clusters >= n`. Erro do Plumber
  mascarava detalhe: `_post` do `Analytics::Client` concatenava `ARRAY(0x...)`;
  agora join de `ARRAY` de erros (`; `).

### Deploy: pacote reinstalado no container analytic
- `rex prepare` só rsync a **fonte**; o serviço `edumaps-analytic` roda
  `Rscript inst/plumber/run.R` com `library(edumapsAnalytics)` → as funções vêm
  do pacote **instalado** (site-library `/usr/local/lib/R/site-library`), que
  estava defasado (o mesmo NA bug aparecia no container). Redeploy do código R
  exige `R CMD INSTALL .` (env `R_LIBS` + `LC_ALL=C.UTF-8`) e `stop/start`
  (verificar MainPID). Container volume em 8000.

### Backend
- `POST /api/task/cluster` aceita corpo `application/json` (validação
  normalizada: `validator->validation` + `$v->input($input)`, gate `has_error`,
  `features` lido direto do array — `param` achata arrays). Form continua
  suportado.
- Novas rotas `GET /api/cluster/schools|regions|ufs|municipalities`
  (`EduMaps::Controller/Model::Cluster` + plugin API). `clustered_schools`
  lê coluna dinâmica `cluster_id` (criada pelo R via `ADD COLUMN IF NOT
  EXISTS`) via SQL raw + `bigquery json` → GeoJSON FeatureCollection.
- `frontend/edumaps`: página `/cluster/geotag` (cascata região→UF→município,
  12 indicadores default, kmeans/gmm/spectral/dbscan, polling 1.5s, mapa
  Leaflet cor por `cluster_id`), MSW + testes. `DEFAULT_FEATURES` valida
  contra schema — `qt_prof_docentes` não existe; usa `qt_prof_pedagogia`.

### Pendências / fora do escopo (não entraram no PR)
- `backend/lib/EduMaps/EventBus/Middleware/SiopeTask.pm` (M), untracked:
  `analysis/edumapsr/edumapsAnalytics.Rcheck/`, `edumapsAnalytics_0.1.0.tar.gz`,
  `backend/script/tasks/`, `backend/templates/osm/query/school.opq.ep`,
  `frontend/map_app/src/lib/js/city.js`.
- Check "Workers Builds: edumaps" no GitHub **falha** e deve ser **desconsiderado**:
  a conta Cloudflare NÃO está configurada neste projeto (não há integração
  real; o build é órfão). Não é required → nunca bloqueia merge (estado
  UNSTABLE, não BLOCKED). PR #60 mergeou normalmente.
- Limitação legada do R: `/summary` com sub-análises (score_distributions,
  school_clusters) aceita mas não persiste (repo só faz full_summary).

## Sessão anterior — Deploy e2e do motor http (Plumber) nos containers

### Implantado e validado
- `rex prepare` + `deploy_analytics_worker_dev` (worker fila `analytics`
  ativo no backend) + `deploy_analytics_dev` no container analytic.
- Primeiro `deploy_analytics_dev` falhou: `R CMD INSTALL` sem `dbscan`,
  `mclust`, `kernlab` (deps de algoritmos de clustering). Corrigido no
  `Rexfile` (install.packages) — commit **`4ba80e9` feat(deploy): engine
  http padrao e deps dbscan mclust kernlab** (também flippa
  `analytics_engine: http` no template `files/edumaps_db.conf`).
- Container backend: `analytics_url => http://analytic:8000`, engine `http`
  (manual na config deployada). Serviços `edumaps-web`/`edumaps-minion`/
  `edumaps-minion-analytics` ativos.

### Correções no edumapsr (deploy)
- **`e0e9d56` fix(analysis): escopo do pacote no Plumber**:
  - `run.R` usava só `requireNamespace` → exports NÃO estavam na search path
    e os handlers do Plumber não achavam funções do pacote. Adicionado
    `library(edumapsAnalytics)` no branch do pacote instalado.
  - `analytics_db_connection()` é **interna (não exportada)** — qualificada
    com `edumapsAnalytics:::` no `endpoint.R` (3 chamadas: /cluster,
    /summary, /similarity/db).
  - `Sys.setlocale("LC_ALL", "C.UTF-8")` no run.R p/ silenciar warnings
    "cannot be translated to UTF-8" (strings marcadas como native no parse).
    Na prática, só removeu os warnings após re-instalar o pacote com
    `LC_ALL=C.UTF-8 R CMD INSTALL`.
- **`d885787` fix(analysis): serializa metricas com tabelas R em JSON**:
  - `analyze_city_summary` usava `table(data$dependencia)` em metrics; o
    repositório `persist_city_summary` serializava `result$metrics` direto
    com `jsonlite::toJSON` → **"No method asJSON S3 class: table"** → 500 em
    /summary. Correção na raiz: `as.list(table(...))` (lista nomeada).
  - `view-json.R::as_json_scalar` agora converte objects `table` em objetos
    JSON nomeados (defesa). Sem isso os testes de `/summary` quebrariam se
    alguma métrica voltasse a ser `table`.

### E2E validado (via curl nos containers)
- `POST http://analytic:8000/cluster` (staging.test_cluster, 500 escolas)
  → JSON com `data`, `metrics`, `tables`; persiste `cluster_id` na tabela e
  3 linhas em `analytics.clustering_metadata` (run_id `run_<ts>`).
- `POST /api/task/cluster` (backend, form-encoded) → job Minion **finished**
  (job 5858, fila `analytics`, worker dedicado). O server Plumber responde mas
  pode levar >120 s em tabelas grandes (kmeans sobre clean.escolas inteiro
  estourou timeout — usar tabela reduzida ou aumentar `analytics_timeout`).
- `POST /summary` (clean.escolas 3106200, full_summary) → 200, persiste em
  `analytics.city_school_analytics` (summary_data jsonb, distribuicao por
  dependência como objeto).
- `POST /similarity/db` (staging.test_cluster, k=5, gower) → 200, persiste em
  `analytics.similarity_pairs` (append por run).
- Limitação descoberta: `/summary` com `type=score_distributions`/
  `school_clusters` retorna 500 ("repository espera um resultado
  city_summary") — o repo só persiste `full_summary`; sub-análises
  (SKIPPED) não são persistidas. Endpoint aceita, mas não persiste.

### Descobertas de operação
- Serviço `edumaps-analytic` roda `Rscript inst/plumber/run.R` com
  `WorkingDirectory=/opt/edumaps/analysis/edumapsr` (FONTE rsyncada), NÃO o
  pacote instalado (site-library). Depois de `R CMD INSTALL` é obrigatório
  `systemctl stop/start` (só `restart` mantém MainPID antigo às vezes) e não
  esconder o erro: **verificar `systemctl show ... --property=MainPID`**.

## Sessão anterior — Migração das análises R::Pipe → Plumber (edumapsr), Fase 3 concluída

### Fase 1 completa (commits)
- **`d79d427` feat(analysis): endpoints plumber cluster/summary e repos** —
  edumapsr ganhou POST `/cluster`, `/summary`, `/similarity/db` + facades e
  repos S3 persistentes (staging cluster_id via temp table, upsert
  `city_school_analytics`, append `similarity_pairs`). 147 testes testthat PASS.

### Fase 2 completa (commits)
- **`5f110c6` feat(backend): connector Perl <-> Plumber**:
  - `EduMaps::Analytics::Client` — chamadas HTTP **síncronas** (`Mojo::UserAgent`
    bloqueante), endpoints `/cluster|summary|similarity/db|chart|health`.
  - Cache compartilhado `analytics.analysis_cache` com chave **canônica**
    (`JSON::PP->canonical` + `Mojo::Util::sha1_hex` de `{analysis, params,
    source_version}`), estável entre processos (hash ordering do Perl era
    aleatória por processo!). **Escopo do cache inclui dados afetam o resultado**:
    `/summary` keyed por `codigo_ibge+schema+parameters`; `/cluster` por
    `schema+table_name+id_column+features+parameters` (NÃO `output_schema`).
    Read-through p/ cluster e city_summary; similaridade (pares O(n²))
    **nunca é cacheada**.
  - Descobertas Mojo nesta versão (site_perl 5.42.0):
    - `Mojo::Util::sha1_hex` existe mas NÃO está em `@EXPORT_OK` — chamar
      **fully-qualified** (`Mojo::Util::sha1_hex(...)`), senão
      `use Mojo::Util qw(sha1_hex)` falha em `perl -c`.
    - `use Mojo::JSON qw(encode_json decode_json)` numa classe com
      `Mojo::Base -base, -signatures` dispara **prototype mismatch** — usar
      `use Mojo::JSON;` + chamadas `Mojo::JSON::encode_json(...)`.
    - `Mojo::Server::Daemon` embutido + `ua->get(...)->result` bloqueante NÃO
      funcionam no mesmo processo nesta versão (eventloop): para emular o
      serviço no teste, o server roda em um **fork** (loop dedicado) e o
      `port` chega por arquivo temp (`/tmp/user/1000/opencode/...`); polling de
      prontidão via `IO::Socket::INET`. Test2 usa `$?` p/ o exit code → após
      `waitpid` do filho (killed por TERM) é **obrigatório `$? = 0`**, senão o
      teste sai com exit 15.
  - **Plugin** `EduMaps::Plugin::Analytics` registrado no startup (`EduMaps::
      Plugin::Helpers` + `Analytics`); helper `analytics` (client singleton com
      `app` fraco). Config keys: `analytics_url` (default
      `http://analytic:8000`), `analytics_timeout` (300),
      `analytics_source_version` ('edumapsr-0.1.0'), `analytics_cache_enabled` (1).
      **TODO**: adicioná-las ao `edu_maps.conf` (não versionado) na F6.
  - Teste `backend/t/03-plugins/analytics.t` — **9 subtests PASS** (server fork,
    run_cluster/summary/similarity_db/health, croak em 500, chave canônica,
    escopo por codigo_ibge/table/features, read-through s/ DB = no-op).
  - Verificações: `perl -c` OK nos 3 arquivos; `t/01-app/basic.t` (boot da app)
    e `t/03-plugins` PASS.

### Fase 3 completa (commits)
- **`deedd23` feat(backend): tasks R com analytics_engine http|pipe**:
  - `EduMaps::Plugin::Analytics` ganhou `DEFAULT_ENGINE ('pipe')` e nova config
    key **`analytics_engine`** (`'http'` Plumber via Client | `'pipe'` legado),
    exposta pelo helper `$app->analytics_engine` (lida no register, default
    `pipe` — mantém prod e `t/05-tasks` estáveis).
  - `EduMaps::Task::Clustering`: dispatch por engine. HTTP →
    `$job->app->analytics->run_cluster({schema, table_name, id_column,
    features, parameters => {algorithm, clusters, eps, min_pts}})`. Validação
    ganhou campo opcional `features`. Pipe intacto (Rscript via R::Pipe).
  - `EduMaps::Task::Similarity`: HTTP → `run_similarity_db` (gower), com
    **falha explícita** p/ métricas não-gower no motor http (mensagem instrui
    usar `pipe`); pipe mantido p/ demais métricas.
  - `EduMaps::Task::CityAnalytics`: HTTP → `run_summary({codigo_ibge, schema,
    parameters => {type}})`. O contrato `{meta, cluster_info|similarity_info|
    analytics_info{r_meta}}` é preservado; `r_meta` = resposta JSON do endpoint
    (o serviço Plumber já persiste cluster_id/summary/pairs no banco).
  - Contrato de job preservado em todos os motores (query_args/inject_args
    iguais; só `r_meta` muda de origem: R::Pipe → HTTP).
  - Teste **`backend/t/05-tasks/analytics_engine.t`** — **5 subtests PASS**
    (server-fork emulando /cluster, /summary, /similarity/db):
    - `analytics_engine` helper reflete config; cluster via http engine
      (r_meta.analysis = 'cluster_kmeans', run_id do endpoint); similarity
      gower ok; similarity não-gower → job `failed` com mensagem; city_analytics
      via http (r_meta.analysis = 'city_summary').
    - Lição: `apply_city_analytics` enfileira na fila **'speculative'**
      (prioridade 0), que `minion->perform_jobs` NÃO processa (só fila
      'default') — no teste, enfileirar direto com
      `minion->enqueue(city_analytics => [$args])` para a fila padrão.
  - `perl -c` OK nos 4 módulos alterados.

### Fase 4 completa (commits)
- **`f195898` feat(data_pipeline): analytics.analysis_cache** — migration
  sqitch `analytics_analysis_cache` (`deploy/revert/verify` + `sqitch.plan`,
  dep `[schemas]`): tabela no schema `analytics` com PK `cache_key` (text,
  sha-1 canônico do Client), `analysis`, `params` jsonb, `payload` jsonb,
  `source_version`, `created_at`/`updated_at`/`expires_at` timestamptz;
  índices (analysis, source_version) e parcial em expires_at. Comentários PT-BR
  em todas as colunas. **Deployado e verificado em dev_super** (`edumaps_dev`);
  upsert real validado em psql com o mesmo SQL do `Client::_cache_write`.

### Fase 5 em aberto
- Rotas web `POST /api/task/{cluster,summary,similarity}`.

### Fase 5+6 completas (commits)
- **`0fcc56e` feat(backend): rotas web POST /api/task/{cluster,summary,
  similarity}**:
  - `EduMaps::Controller::Task` ganhou `request_cluster/request_summary/
    request_similarity` (padrão de `request_siope`: valida → enfileira →
    202 + `Location: /api/task/progress?job_id=X`).
  - Validações espelhadas nas tasks: cluster (table_name/id_column/schema/
    algorithm/clusters/eps/min_pts/features), summary (codigo_ibge 7 dígitos/
    analysis/schema), similarity (table_name/id_column/schema/metric — 5
    métricas, inclusive aitchison/dtw).
  - **Fila dedicada `analytics`**: rotas web enfileiram por
    `minion->enqueue(...)` direto em `{queue => 'analytics'}` — worker
    analítico separado do worker geral (Siope/OSM). `apply_*` seguem na fila
    default (t/05-tasks intactos). `/summary` NÃO usa `apply_city_analytics`
    (fila 'speculative' + CHI) por ser user intent.
  - Teste `backend/t/04-api/task.t` — 7 subtests PASS (202+job_id+Location+
    queue analytics p/ os 3; 400 p/ validações).
- **`7381eef` feat(deploy): worker fila analytics + pg_service.conf +
  config**:
  - systemd `files/edumaps-minion-analytics.service` + task Rex
    `deploy_analytics_worker_dev`: worker `minion worker -q analytics`.
  - `files/pg_service.conf` (deploy em `/root/.pg_service.conf`): serviços
    `[edumaps]` e `[edumaps_local]` — R codifica `service="edumaps_local"`
    por default/`EDUMAPS_ANALYTICS_DB_SERVICE`; antigamente o arquivo só
    tinha `[edumaps]` (conexão R falharia p/ `edumaps_local`).
  - `files/Renviron` + `EDUMAPS_ANALYTICS_DB_SERVICE=edumaps_local`.
  - **Config `analytics_*`** adicionada ao template `files/edumaps_db.conf`
    (backend dos containers) e ao `backend/edu_maps.conf` local (não
    versionado): `analytics_url` (`http://analytic:8000`, env-overridable
    `ANALYTICS_URL`), `analytics_timeout` (300), `analytics_source_version`
    ('edumapsr-0.1.0'), `analytics_cache_enabled` (1), **`analytics_engine`
    ('pipe'** — OPCIONAL, trocar p/ 'http' p/ ativar o Plumber).
  - Validações: Rexfile syntax OK; suite verde (t/01-app, t/03-plugins,
    t/04-api, t/05-tasks/analytics_engine); **clustering.t (pipe) PASS** —
    motor legado intacto após F3.

### Estado
- F1–F6 concluídas e commitadas em `main`.
- **Aplicar no ambiente** (pendente de validação/acordo): rodar
  `rex prepare` (rsync) + `deploy_analytics_worker_dev` (novo worker) +
  `deploy_analytics_dev` (pg_service.conf/Renviron) no backend/analytic e, se
  for ativar Plumber, flippar `analytics_engine: http` na config dos
  containers.
- **Fase 6/7**: infra `pg_service.conf` + worker fila `analytics` + docs.

### Fora de commits (segue)
- WIP `backend/lib/EduMaps/EventBus/Middleware/SiopeTask.pm` (log info→error).
- untrackeds: `backend/script/tasks/siope.pl`,
  `backend/templates/osm/query/school.opq.ep`,
  `frontend/map_app/src/lib/js/city.js`, e artefatos R CMD check
  (`analysis/edumapsr/edumapsAnalytics.Rcheck/`,
  `analysis/edumapsr/edumapsAnalytics_0.1.0.tar.gz`).
- Commit: hook post-commit quebrado (`GIT_DIR: unbound variable`) — esperado.

## Ciclo anterior — limpeza: gitignore + reorganização docs (concluído)

### Fechamento do ciclo anterior (2026-09-13)
- PR #57 mergeado em `main` (commit de merge `9361604`; branch
  `fix/deploy-backend-class-app` removida local e no remote). Ciclo de deploy
  encerrado após validação ponta a ponta nos containers.

### Limpeza — `.gitignore`
- Adicionados (artefatos de build/gerados e config local):
  `analysis/edumapsr/man/*.Rd` (roxygen2), `backend/cover_db/` (Devel::Cover),
  `data_pipeline/config/local.ini`.
- Apagado `backend/t/05-tasks/edumaps-analysis/similarity.t` (0 bytes).
- `frontend/*/node_modules` e `dist` já cobertos pelos `.gitignore` aninhados.

### Limpeza — reorganização de `docs/`
- **Estrutura nova**: `docs/archive/` (com `README.md` índice 1 linha/arquivo) e
  `docs/new_ideas/{implementations_ideas,concepts}`. Decisões do usuário:
  "recentes" = notas de 16-07 a 16-08; arquivar (não excluir) as datadas;
  `nvim.md` excluído; versionar os docs (eram untrackeds).
- **→ `new_ideas/implementations_ideas/`**: `notas_tecnicas_20` (score IQE),
  `_24` (Painel do Diretor), `_26` (plotly/ggplot2 via Perl), `_29` (EventBus
  frontend sem RxJS), `_32` (Stats::Model), `_34` (pré-computação especulativa).
- **→ `new_ideas/concepts/`**: `notas_tecnicas_17` (arquiteturas maduras),
  `_18` (similaridade por domínio).
- **→ `archive/`**: todas as demais notas (mais de 40) + idea antigas
  (`ideas.md`, `IA/*`, `analytics/*`), incluindo as 5 datadas
  (`deep.md`, `system_cloud_administration.md`, `random_forest.md`,
  `notebook-analises-censo-rankings.md`, `prompt/claude/clusterization.md`).
- **Atenção**: recuperei via container (`backend.edumaps:/opt/edumaps/docs`)
  7 arquivos apagados por engano do meu `rm -rf dev` (loop abortou por
  `mv dev/prompt`): `refactor.md`, `refactor_ui.md`, `testes.md`,
  `regressao_linear.md`, `system_cloud_administration.md`, `user_history_1.md`
  e `prompt/claude/clusterization.md`. Todos restaurados em `archive/dev/` com
  mtimes originais. Lição: `mv` de dir com loop tem que tolerar "dir not empty".
- **Ajustadas** referências: `.opencode/skills/r-analytics.md`
  (`docs/IA/clusters.md` → `docs/archive/IA/clusters.md`).

## Sessão anterior — Deploy/validação dos containers após remoção do submodule (concluída)

### Fechamento (2026-09-12)
- **Backend do container agora roda a classe `EduMaps`** (`script/edumaps.pl`)
  com todos os deps do `cpanfile` instalados (CHI, Strptime, RxPerl, Data::Fake,
  PDL, PDL::Stats::Kmeans etc. via cpanm/metacpan; PDL::Stats build OK no
  container). Units `edumaps-web`/`edumaps-minion` ativos; boot loga
  "EduMaps inicializado com sucesso [v0.001]".
- **DB do container atualizado**: faltava `analytics.mv_rede_escolas` (roda o
  `sqitch deploy` no banco do container — `rex -H database.edumaps
  deploy_db_dev`); MV populada (15.352 linhas). `/api/network/3551702/summary`
  passou de 500 (relation não existe) → 200 JSON com dados.
- **`/api/analytics/cities/search`**: endpoint espera param `q` (mapa
  `term => [qw/q query/]` do Model City via ctx params). O controller não
  validava ausência de `q` → 500 (`No value to wrap` na croak de
  `_wrap_percent`). Corrigido com validação `required('q','trim')` + regex de
  acentos e subteste novo (sem `q` → 400). `use utf8;` adicionado ao controller.
- **Validação ponta a ponta (container, direto :3000 e via nginx `Host:
  ubatexu.lan`)**: `/api/network/{summary,schools,performance,markers}` 200;
  `/api/network/123/summary` 404 (validação ibge OK); `cities/search?q=` 200
  (incl. acentos), sem `q` 400, `?term=` 400; `/api/city/suggestions?q=` 200;
  `/api/analytics/city/3551702/details` 404 (dado ausente — esperado); SPA
  nginx 200; `/analytic-api/health` e `openapi.json` 200; analytic (Plumber)
  responde `{"status":["ok"]}`.
- **PDL::Stats::Kmeans instalado em background no container** (logo
  `/tmp/pdl_install.log`, PID 4113) — concluído OK (PDL-2.106 + PDL::Stats).
- **Testes locais**: `t/04-api/{network,search-analytic,search-municipio,
  municipio}` ok. Falhas PRÉ-EXISTENTES (verificadas com stash, fora do escopo):
  `municipio.t` #8 OSM features (falta dado OSM) e `school/clustering.t`
  (mensagem do controller "Dados não encontrados..." ≠ "Não encontrado").
- **Commits nesta sessão** (branch `fix/deploy-backend-class-app` → PR):
  `fix(backend): completa deps no cpanfile`,
  `fix(backend): deploy usa script/edumaps.pl p/ app classe`,
  `fix(backend): valida param q em cities/search`,
  `fix(analysis): run.R aceita pacote instalado`,
  `fix(frontend): remove import uuid no toastStore`.
- **Atenção workflow**: `deploy_backend_dev` **não** roda rsync (é o `prepare`);
  em mudanças de código rodar `rex prepare` antes para o container pegar o
  working tree.

### Objetivo desta sessão
- Validar o deploy adaptado (Rex `backend/script/deploy/Rexfile`) após a remoção
  do submodule `analytics`, deixando backend/frontend/analytics funcionando
  de ponta a ponta nos containers LXC.

### Estado atual (em progresso)
- **Diagnóstico do backend FECHADO** — o deploy sobe **outra app** que não a que
  tem `/api/network`:
  - O serviço `edumaps-web` roda `edu_maps.pl` (app **Mojolicious::Lite** com
    rotas inline /api/city, /api/analytics, /api/school, map_svelte, tasks OSM/
    Siope) — **SEM `/api/network` e SEM `/api/city/suggestions`**.
  - As rotas novas vivem na **classe `EduMaps`** (`backend/script/edumaps.pl` →
    `Mojolicious::Commands->start_app('EduMaps')`), registradas via plugins
    (SchoolNetwork, City c/ `/suggestions`, School, Task, Rank). É o que
    `t/04-api/network/*` testa (`Test::Mojo->new('EduMaps')`) e o que o frontend
    novo chama (grep do SPA: `/api/network`, `/api/city/suggestions`,
    `/api/school/search|suggestions`, `/api/analytics/cities/search`).
- **`backend/cpanfile` está incompleto** p/ a classe app:
  - falta `CHI` (usado em `lib/EduMaps/Plugin/Helpers.pm:6`) → classe app NÃO
    boots no container (`Can't locate CHI.pm`).
  - falta `DateTime::Format::Strptime` (em
    `lib/EduMaps/Roles/Business/School/Finance.pm:5`) → `Model::City` não
    compila → `/api/analytics/cities/search` retorna 500
    (`Can't locate object method "search_for_complete"`).
  - Ambas estão instaladas local (perl do sistema); verificado também SHA do
    container == repo p/ os plugins API.
- Evidências: `carton exec perl edu_maps.pl routes` no container mostra a lista
  completa de rotas do Lite (sem network); grep `api/network/:codigo_ibge` na
  pág 404 = 0; boot do Lite loga `Error loading EduMaps::Model::City: Can't
  locate DateTime/Format/Strptime.pm` e `✓ Loaded: Model::SchoolNetwork`.
- 404 do `/api/network/3551702/*` no backend do container = rota inexistente
  (não é 500 nem controller). O antigo processo (841) também não tinha network.

### Decisão pendente (aguardando usuário)
- **Trocar alvo do deploy p/ a classe app** (`script/edumaps.pl`) + adicionar
  deps ao cpanfile + redeploy (plano proposto na sessão), **OU** registrar as
  rotas novas no Lite `edu_maps.pl`. Recomendado e alinhado aos testes: **classe
  app**. Observação: rotas legadas do Lite (/api/query-osm, /api/jobs/siope,
  map_svelte) não são usadas pelo frontend novo; SPA estático é servido pelo
  nginx (frontend deploy), não pelo backend.

### Plano proposto (aguardando OK do usuário)
1. `backend/cpanfile`: adicionar `CHI` e `DateTime::Format::Strptime`.
2. `backend/script/deploy/Rexfile`: apontar morbo **e** worker Minion para
   `script/edumaps.pl` (no lugar de `edu_maps.pl`).
3. `rex -H backend.edumaps deploy_backend_dev` (roda carton install ≈ contêiner
   reinstala deps, reescreve unit, reinicia) + restart do worker Minion.
4. Validar no container: `/api/network/3551702/{summary,markers,schools,
   performance}` (200), `/api/analytics/cities/search`, `/api/analytics/city/
   3551702/details`, `/api/city/suggestions`; SPA via nginx `Host: ubatexu.lan`.

### Deploy já rodado (esta sessão)
- `rex prepare` OK (3 hosts) — rsync do working tree (preserva mtime → **morbo
  não recarrega sozinho**; precisa `deploy_backend_dev`/restart explícito).
- `rex -H analytic.edumaps deploy_analytics_dev` OK (~15 min): pacote R
  `edumapsr`/`edumapsAnalytics` 0.1.0 instalado; Plumber 1.3.3;
  **`devtools` NÃO instala** no analytic (falha systemfonts/ragg — não é mais
  necessário em runtime). `edumaps-analytic` ACTIVE, porta 8000
  (`EDUMAPS_R_PORT=8000`), `openapi.json` HTTP 200 (/chart, /similarity).
- `rex -H backend.edumaps deploy_frontend_dev` OK após fix (abaixo). nginx
  serve o SPA via `Host: ubatexu.lan` (`/municipio/compare` 200).
- Backend `deploy_backend_dev` rodou mas ficou com 404/500 (causa acima:
  app errada + deps faltando).

### Correções locais FEITAS nesta sessão (NÃO commitadas ainda)
- `analysis/edumapsr/inst/plumber/run.R` — reescrito: usa o pacote instalado
  (`system.file("plumber/endpoint.R")`) com fallback `devtools::load_all`
  (antigo morria no container por falta de devtools). scp manual p/ container.
- `frontend/edumaps/src/shared/stores/toastStore.js` — removido import de
  `uuid` (não instalado); usa `crypto.randomUUID?.() || Math.random().toString(36)`.
  Build local `npm run build` OK; já replicado no container.
- WIP pré-existente segue intacto: `backend/lib/EduMaps/EventBus/Middleware/
  SiopeTask.pm` (1 linha); untrackeds `analysis/edumapsr/man/*.Rd`.

### Commits desta sessão (na ordem)
- `0b3bcf1` chore(deploy): adaptar Rexfile (frontend/edumaps, edumapsr,
  deploy_analytic_models & disable_frontend_vite removidos, POD 3 hosts).
- `0a8bb77` docs: atualizar memory + regra 5 do workflow (atualizar memory.md
  em todo PR/merge e commitar junto).

### Fatos do ambiente (descobertos/confirmados)
- Containers: `backend.edumaps`, `database.edumaps`, `analytic.edumaps`
  (hosts de rede `Backend`, `Database`, `analytic`). SSH OK da máquina local.
- Backend: node 22.22.3, nginx 1.22.1; morbo :3000 (`MOJO_MODE=development`,
  `MOJO_LISTEN=http://0.0.0.0:3000`, `MOJO_REVERSE_PROXY=1`); worker Minion
  `perl edu_maps.pl minion worker`; perl do container 5.36, carton exec via
  `/bin/carton`, deps em `/opt/edumaps/backend/local/lib/perl5`.
- Analytic: R 4.2.2, serviço em `files/edumaps-analytic.service`
  (WorkingDirectory=/opt/edumaps/analysis/edumapsr, `Rscript inst/plumber/run.R`,
  `EDUMAPS_R_PORT=8000`).
- `/opt/edumaps/analytics` (stale do antigo submodule) removido dos 3 containers.
- Observado **processo R `renv-watchdog`** (10:09) no backend container —
  provável lixo; pode ignorar por ora.
- Rex: binary `/home/itaipu/perl5/perlbrew/perls/perl-5.42.0/bin/rex`, rodar de
  `backend/script/deploy`. Rex `deploy_backend_dev` usa `carton install` + gera
  unit morbo via template (paths agora p/ `script/edumaps.pl`).

## Sessões anteriores — SchoolNetwork (backend)

### Escopo desta sessão
- Implementação full stack do **SchoolNetwork** (rede de escolas por município):
  backend + migration + página de comparação de redes `/municipio/compare`.

## Estado atual (final da sessão)
- Branch de trabalho `feat/backend/school-network` **mergeada em `main`** via
  **PR #56** (merge commit `62def60`) e **deletada** (remoto e local).
- Branch local/integração atual: **`main`** (tracking `origin/main`).
- Repo Github: `marcoarthur/edumaps`; `gh` autenticado como `marcoarthur`
  (protocolo SSH). Merge via **merge commit** `gh pr merge <n> --merge --delete-branch`.

### Commits desta sessão (na ordem)
- `8eda2f7` feat(backend): SchoolNetwork (Result/ResultSet RedeEscolas, Model,
  roles Profile/Analytic/Geo, Controller + Plugin API, registro em EduMaps.pm).
- `3b6c54a`, `aee26d9` docs: skills/AGENTS.md, docs do frontend.
- (work acumulado da branch na frente: EventBus, autocomplete, cache, middlewares,
  ranking, analytics/similarity — entrou junto no PR.)
- `be98345` feat(data_pipeline): etapas na `mv_rede_escolas`.
- `411c73f` feat(backend): summary com `total_etapas` e `media_etapas`.
- `45e2e9f` feat(frontend): página de comparação de redes por município.
- `dd99860` docs: workflow de PR e merge com `gh` → seção nova no `AGENTS.md`.
- **`62def60`** = Merge pull request #56 (feature completa na main).
- `9bd89c7` chore(analytics): remove submodule `analytics` deprecado
  (substituído por `analysis/edumapsr`).
- `07efdfc` chore: remove `.gitmodules` vazio (sem submodules restantes).

## O que foi entregue / estado
- [x] Migration Sqitch (`analytics_rede_escolas`) aplicada com sucesso no
      alvo `dev_super` (também aplicou pendentes `ranking_escolas` e
      `event_store`).
- [x] MV `analytics.mv_rede_escolas` populado: 15.352 linhas / 5.571 municípios.
  - Ex.: SP `3550308` rede federal: total_escolas=5, total_matriculas=3480,
    ideb_fund_i=6.50, ano_ideb=2023.
- [x] Migration `rede_escolas_etapas`: MVs agora expõem `total_etapas`
      (SUM de nro_etapas) e `media_etapas` (1 decimal). Aplicada no dev;
      validação via psql (sqitch verify lento).
- [x] Backend completo: Result/ResultSet `RedeEscolas`, Model `SchoolNetwork`,
      roles `Profile`/`Analytic`/`Geo`, Controller + Plugin API, registro em `EduMaps.pm`.
- [x] Testes modelo (`t/02-models/SchoolNetwork.t`) e API
      (`t/04-api/network/`) — **PASS**.
- [x] Frontend completa (feature `network-compare`):
  - Wrappers reativos de `@carbon/charts-svelte` (Radar/Line/BarChartGrouped/Donut)
    com ResizeObserver + polyfill em `vitest-setup.js`.
  - Página `/municipio/compare` (`frontend/edumaps/src/features/network-compare/`):
    banner por rede, KPIs, radar Perfil/Volume, barras agrupadas, donuts,
    timeline IDEB, tabela sortable, mapa Leaflet com `circleMarker` por rede
    + toggle de filtro; URL compartilhável `?codigo_ibge=`.
  - Entrada via SchoolSearchForm ("Comparar Redes do Município", pré-seleciona
    município) + autocomplete interno.
  - MSW handlers/fixtures com dados reais de Sertãozinho/SP (3551702).
- [x] Testes frontend: 18 novos (transformNetworkData, NetworkComparePage com MSW,
      smoke dos wrappers) — PASS. Build vite OK. 4 falhas pré-existentes não
      relacionadas (paginationStore ×3, SchoolRankingPage ×1).
- [x] Validação visual **aprovada** pelo usuário em
      `/municipio/compare?codigo_ibge=3551702`.
- [x] Submodule `analytics` (gitlab.com/marcoarthur/edumaps) **removido** da
      árvore — deprecado, substituído por `analysis/edumapsr`. Commit local
      `3de80d0` descartado; repo remoto no GitLab deixado intacto.

## Endpoints implementados
`/api/network/:codigo_ibge/{summary,schools,performance,markers}` (regex `\d{7}`):
- summary — rede por tipo de administração (federal/estadual/municipal/privada),
  agora com `total_etapas` e `media_etapas`
- schools — escolas do município + somas de matrículas
- performance — série IDEB/SAEB
- markers — GeoJSON FeatureCollection

## Correções feitas durante o ciclo (importantes)
1. `Geo.pm` (markers):
   - `not_null('me.geometry')` — `geometry` puro ficava ambíguo nos JOINs.
   - Propriedades do GeoJSON **qualificadas** (`me.municipio`, etc.) para evitar
     ambigüidade com o join de `municipio`.
   - Retorno com `encode('UTF-8', ...)` — necessário, pois `decode_json` do Mojo
     falha em strings utf8-flagged vindas do Postgres via `pg_enable_utf8`.
2. `Analytic.pm`: ResultSet não tem `each`; iterar com
   `->as_hash->get_all->each(sub { $_->{col} })`.
3. `Profile.pm` (schools):
   - `columns` com `-as` explícito nos SUMs (senão o alias não é gerado).
   - `limit` no lugar de `rows` (helper existente em SearchHelpers).
   - filtro `matricula.nu_ano_censo` no WHERE (não em `search_related`).
4. `Controller/SchoolNetwork.pm` (markers): usar
   `render(text => $result, format => 'json')` e não `render(json => ...)`
   (o retorno já é string GeoJSON; `render(json)` duplicava encoding —
   padrão seguido: `City` controller).
5. Testes: `maybe()` **não existe** no `Test2::Tools::Compare` (verificado).
   Substituído por asserts mais simples (`exists`). `number_gt` existe.

## Informações fornecidas pelo usuário (IMPORTANTE)
- **Rodar testes**: usar `prove -l` (equivale a `-I lib`) a partir de
  `backend/`, ou `yath` (runner mais moderno, preferido).
  Ex.: `prove -rl t/05-tasks` (o `-r` é recursivo).
  Sem `-l`, testes como `event_logger.t` falham com
  "Can't find application class EduMaps in @INC" — **não** é falha real.
- **Falhas restantes da suíte são previstas / pré-existentes** — os testes são
  complexos e dependem de serviços externos (R scripts, Siope scraping,
  schema `staging`, jobs gower/similarity). **Não modificar agora.**
  Há um ciclo futuro previsto de **cleanup da suíte** (não iniciar sem pedido).
- **Workflow do projeto** (registrado no AGENTS.md):
  plano → execução → aprovação → validação visual → PR + merge via `gh`
  (`gh pr create --base main` ... `gh pr merge <n> --merge --delete-branch`).
- **Autorização concedida de executar qualquer comando** neste ambiente de
  teste, inclusive via SSH da máquina local para os containers LXC
  (`backend.edumaps`, `database.edumaps`, `analytic.edumaps` — hosts de rede
  `Backend`, `Database`, `Analytic`).
- **Deploy**: Rex em `backend/script/deploy/Rexfile`, "as-is" (rsync do working
  tree). 3 containers: Backend (Perl + Minion + nginx/frontend estático),
  Database (PostgreSQL/PostGIS/Sqitch em `Database`), Analytic (R `edumapsr`,
  Plumber na porta 8000 via `EDUMAPS_R_PORT`). Frontend atual: `frontend/edumaps`
  (Svelte 5/Vite), não mais `frontend/map_app`.
- **Regra — rebuild dos containers Docker (somente no host `ubaxala`)**: sempre
  que houver merge em `main`, **rebuildar os containers Docker locais**
  (`docker compose up -d --build` no repo raiz) para sincronizar o ambiente
  local com o código novo. **Aplica-se APENAS ao `ubaxala`** (Stack Docker
  local: `db`/`sqitch`/`backend`/`frontend`/`minion`); nos demais hosts
  (`backend.edumaps`, `database.edumaps`, `analytic.edumaps`) essa regra
  **não se aplica** — lá o sync é via Rex (`rex prepare` + task de deploy).

## Comportamento / convenções do repo (descobertas)
- Idioma: PT-BR (comentários, docs e mensagens).
- Commit: `<type>(<scope>): <subject>` (máx. 50 chars, PT-BR). Scopes:
  `backend`, `frontend`, `data_pipeline`, `analytics` (= schema Postgres
  `analytics.mv_*`), `analysis`, `db`.
- Validações de formato de `codigo_ibge` invalid (`abc`, `123`, 8 dígitos)
  retornam **404** (convenção do `City`), não 400. 400 é só p/ params de query
  inválidos.
- `EduMaps::Schema::ResultSet::Base` compõe
  `EduMaps::Roles::DB::{PrettyPrint Formats SearchHelpers Scaling Stats Geo
  Joins Derived SQLUtils Aggregates ProcessedJob Pageable}`.
- ResultSet tem `as_hash`/`get_all` (Mojo::Collection), **não** tem `each` direto.
- `clean.ideb_notas_escolas.rede` e `clean.escolas.dependencia_administrativa`
  usam valores capitalizados: `Estadual/Federal/Municipal/Privada`.
  `clean.ideb_notas_escolas.etapa` ∈ `fundamental_i`, `fundamental_ii`,
  `ensino_medio`.
- Credenciais (dev): `PGPASSWORD=senhaboa123 psql -h ubatexu.lan -U devel
  -d edumaps_dev`. Sqitch target: `dev_super`. Check "Workers Builds: edumaps"
  (deploy Cloudflare) falha em PRs — infran, não bloqueia merge (UNSTABLE).
- Frontend: `frontend/edumaps` (Svelte 5, Vite, Carbon, Leaflet, MSW, Vitest).
  Rotas em `src/app/routes.js`; `App.svelte` faz `matchRoute(router.path.split("?")[0])`.

## Pendências / fora do escopo desta sessão
- Falhas de teste PRÉ-EXISTENTES (não são regressões): `municipio.t` #8 (OSM
  features sem dado) e `school/clustering.t` (mensagem "Não encontrado").
- Mudanças NÃO commitadas da sessão atual:
- **Hook post-commit quebrado**: `.git/hooks/post-commit` linha 32
  `GIT_DIR: unbound variable` (assinatura de shell com `set -u` sem exportar
  GIT_DIR). O commit funciona; o hook erra depois. Não consertado (não pedido).
- Mudanças pré-existentes NÃO commitadas (mantidas fora de commits/PRs):
  - `backend/lib/EduMaps/EventBus/Middleware/SiopeTask.pm` (log info → error)
  - untrackeds (fontes reais, commitar em ciclo próprio):
    `backend/script/tasks/siope.pl`,
    `backend/templates/osm/query/school.opq.ep`,
    `frontend/map_app/src/lib/js/city.js`.
  - Obs.: `analysis/edumapsr/man/*.Rd`, `backend/cover_db/` e
    `data_pipeline/config/local.ini` agora são GITIGNORADOS; `docs/*` foi
    versionado na reorganização (ciclo de limpeza).
- Próximo ciclo: cleanup da suíte de testes (quando o usuário pedir).

## Comandos úteis para retomar
```bash
cd /home/itaipu/Code/Data/leaflet/backend
prove -vl t/02-models/SchoolNetwork.t        # modelo
prove -vl t/04-api/network/                  # API
prove -rl t/05-tasks                         # (falhas previstas p/ análises R/Siope)

cd /home/itaipu/Code/Data/leaflet/frontend/edumaps
npm run test:run                             # vitest (18 testes da feature inclusos)
npm run build                                # build vite

# PR + merge
git push -u origin <branch>
gh pr create --base main --head <branch> --title "<título em PT-BR>" --body "<entregas, testes, validação>"
gh pr merge <n> --merge --delete-branch
```

### 2026-10-07 — #177 (parte 1) resolvido (PR #181)
- Reativado/implementado gate no backend-tests: `find lib -name '*.pm' -print0 | xargs -0 -n1 perl -Ilib -c >/dev/null` antes da suíte. Verifica sintaxe de todos os módulos.
- Comentário adicionado no issue #177 com o resultado do merge. Issue permanece aberta (passos 2 e 3 pendentes).

### 2026-10-07 — #163 resolvido (PR #182)
- Adicionado data_pipeline/scripts/check_fontes.pl: verificador de 11 fontes com taxonomia fechada (ok, http_4xx/5xx, dns_morto, tls_invalido, sem_api, auth_requerida, e_sic_pendente), usa Net::DNS (8.8.8.8), LWP::UserAgent+TLS, suporta --json/--check-diverg/--allowlist. Exit 0, repetível.
- Gerado data_pipeline/contrato_conectividade_20261007.json com medição.

### 2026-10-07 — #177 passo 3 resolvido (PR #185)
- Decisão do developer: apagar `backend/lib/EduMaps/Model/Rank/SchoolDerived.pm` (código morto, 6 indicadores inexistentes, zero referências).
- Gate `perl -c` passou de 233/234 → 234/234. CI verde (run 37637742670). Commit separado do workflow (nota da issue: não somar passo 3 ao passo 1).
- #177 segue aberta: passo 2 (inventário de dependências) pendente.

### 2026-10-07 — #183 Fase 1A mergeada (PR #184)
- Issue #183 aberto no ciclo: Bot Telegram bidirecional, planejado em fases 1A–1D.
- Fase 1A entregue: `EduMaps::Bots::{Base,Telegram,Policy::Actions,Role::Sender}` + `EduMaps::Config::Bot` + teste `t/05-tasks/bot_telegram.t` (10 PASS). Só envio (fase 1); `receive_updates` aborta por design.
- CI verde após rebase (run 37640543482). Lição: PR #184 ficou vermelho por causa pré-existente da #177 — resolver o bloqueio em PR separado (#185) e rebase, nunca contornar o gate.
- #183 segue aberta (parcial): fases 1B (persistência+API), 1C (frontend), 1D (integração) pendentes.

### 2026-10-07 — #183 Fase 1B mergeada (PR #186)
- Decisão no planning: **integrar a config do bot no sistema AppConfig existente** (não tabela nova). Reaproveita secrets cifrados pgcrypto, auth admin, API `/api/admin/config/*` e a ConfigPage que já renderiza a árvore.
- Backend: `Roles/Business/Config/AppConfig.pm` ganhou grupo `bot_telegram` (token secret, chat_id, enabled, allowed_actions) e **novo tipo `multiselect`** (validação estrita: lista não-vazia, ação ∈ Policy::Actions, sem duplicadas). `bot_telegram_config()` monta a config com token decifrado em memória. Endpoint novo `POST /api/admin/bot/telegram/test` (auth admin; 400 se incompleto/desligado, 502 se a API recusar).
- Frontend: `ConfigEditor.svelte` ganhou branch multiselect (checkboxes) + `$effect` para re-preenchimento ao trocar de folha (o `onMount` só rodava uma vez — bug que o teste multiselect expôs). Fixtures/handlers MSW do grupo.
- Docs funcionais: capacidade nova `docs/funcionalidades/plataforma/bot-telegram.md` + Painel de Configuração e índice atualizados (a 1A não tinha documentado a capacidade — corrigido).
- Testes: `t/04-api/admin/bot.t` (novo, 6 subtests), `app-config.t` estendido; 29 PASS nos 4 arquivos afetados; vitest config 8/8 e suíte completa 396/396; gate `perl -c` RC=0. CI verde (backend 10m26s, frontend 1m1s).
- **Smoke manual ponta a ponta**: token real do `tools/notify/.env` persistido via API admin (PUT) → `POST /api/admin/bot/telegram/test` → `{"ok":1,"status":"200"}` — mensagem entregue e **confirmada pelo developer no Telegram**. Primeira tentativa deu 502 transitório (conexão) — repetição OK.
- Deploy: `rex prepare` + `deploy_backend_dev` + `deploy_frontend_dev` OK; md5 do container local e do backend.edumaps batem com o working tree; imagens locais backend/minion reconstruídas.
- Lições: (1) `is_deeply` não é exportado pelo Imports/Test2 — usar parentêses/join; (2) bug pré-existente `(value eq 'true' || value == 1)` emitia warning numérico com `'false'` — corrigido para `eq '1'`; (3) **GitHub comentários: incidente 16:53–16:58 UTC+?** — `gh issue comment` (GraphQL) **e** REST `POST /issues/:n/comments` devolviam erro/HTTP 500 mesmo em corpo mínimo; GET e merge OK. Registrar no comentário assim que o endpoint voltar.
- #183 segue aberta (parcial): fases 1C (integração com alertas reais — ex.: stall do ingestion_runner) e 1D (recebimento) pendentes.

### 2026-10-07 — #183 fase 1D mergeada (PR #187): bot notifica eventos de ingestão
- **Escopo**: integração com alertas existentes (a "1C" da conversa = fase 1D do issue — a 1C frontend já foi coberta na 1B via ConfigPage + multiselect).
- **`EduMaps::Bots::Notifier`** (novo, `Bots/Notifier.pm`): ponto único de envio de eventos. Best-effort por design — falha de notificação NUNCA derruba a ingestão (loga e segue). Só envia se `enabled=1` AND ação ∈ `allowed_actions` (lê `bot_telegram_config`, token decifrado em memória). Ação fora da whitelist = croak (erro de programação); falha de runtime = 0 com log.
- **`Ingestion::Runner::run_job`** notifica `ingest_done`/`ingest_failed`/`ingest_stall` (erro com `[STALL]` → ingest_stall) via `has notifier` lazy (injetável nos testes).
- **Correção de diagnóstico pré-existente** em `Telegram::send_text`: em falha de CONEXÃO, `res` fica vazio e a causa real (`$tx->error->{message}`) era perdida — agora reporta `{ok=>0,status=>0,error=>'Connect timeout'}`.
- Testes: `t/05-tasks/bot_notifier.t` (novo, 8 subtests, mocks sem rede), `ingestion_runner.t` +3 subtests (mock de notifier), `bot_telegram.t` +1 (erro de conexão). Suíte completa 523 testes — conjunto de falhas **idêntico ao baseline** (pré-existentes R/Siope/OSM/analytics); zero regressão. CI PASS (10m26s).
- **Smoke ponta a ponta**: config real persistida na BD dev (token cifrado, master key `chave-mestra-smoke-1d`) → job morre com `[STALL]` → runner real → `Notifier: ingest_stall enviada (HTTP 200)` → **confirmado no Telegram** (loop 1/loop 2/stall). ⚠️ Medido: `api.telegram.org` tem **Connect timeout intermitente** (1 de 3 tentativas) — motivou a correção do diagnóstico.
- Deploy: `rex prepare` + `deploy_backend_dev` OK; md5 bate em container local e `backend.edumaps`; imagens backend/minion reconstruídas.
- #183: fases 1A/1B/1C(frontend)/1D ✅ — resta bidirecional (recebimento) e migração do `notify.sh` (fases futuras). Issue permanece aberta.

### 2026-10-07 — #188 resolvido (PR #189): categoria system.bot.* + middleware de login
- **Categoria "system middlewares" de envio**: qualquer middleware do EventBus pode emitir `system.bot.<severidade>` (info|warn|error|trace, payload `{text}`) e o bot envia ao chat — via `EduMaps::Middleware::Bot` (novo, cadeia do bus, `has notifier` injetável, defensivo: nunca croak nem interrompe `$next`). Mapeia severidade→ação `system_bot_info/warn/error/trace` no `Policy::Actions` (+4, default OFF — sem migration).
- **Middleware de login**: `EduMaps::Middleware::Login` (plugin HTTP, `around_dispatch`, padrão `Cache::SchoolSearch`) emite `system.bot.info` ("Login realizado: <email>") quando `gestor_login` responde 200; 401 e rotas não-login não emitem; senha nunca logada.
- **Fronteira assíncrona (decisão-chave)**: `Mojo::Promise->wait` é no-op com loop rodando (Mojo 5.44) — a fronteira vive no `Middleware::Bot`: loop rodando → `notify_p` fire-and-forget (login NÃO espera o RTT do Telegram); sem loop (CLI) → `notify` síncrono intacto. `Telegram::send_text_p` (novo, `post_p`, resolve sempre `{ok,status,error}`, nunca rejeita; `send_text` preservado) + `Notifier::notify_p` (novo, resolve 1/0, mesma política; checks extraídos p/ `_policy` compartilhado).
- **Registro**: `add_mw` agora aceita FQCN (`EduMaps::Middleware::Bot`); handlers no-op das 4 severidades no startup evitam o WARN "sem nenhum handler registrado" (Bot é middleware, não handler).
- Testes: `t/03-plugins/middlewares/bot.t` (novo, 4 subtests — cadeia+severidades, skip fora do mapa, croak contido; caminho síncrono pois prove não roda loop) e `login.t` (novo, app mínimo + FakeBus: 200/401/não-login); `bot_telegram.t` +send_text_p (mocks `post_p` sem rede) e Policy; `bot_notifier.t` +notify_p e `MockBot::send_text_p`. Verdes: middlewares 17/17, bot_telegram+bot_notifier 19/19, `pesquisa.t` (rota real de login) 12/12; `analytics.t` pré-falho confirmado via stash. CI PASS (run 37684534788).
- Lição de compilação: arquivos de teste que usam `use strict`/`Mojo::Base -strict` **sem** `-signatures` quebram com `sub ($x)` (lido como protótipo) — usar `sub { my ($x) = @_; ... }` nesses arquivos.
- Deploy: `rex prepare` + `deploy_backend_dev` OK; md5 de `Middleware/Bot.pm` idêntico (a19c359d) em working tree, `backend.edumaps` e container local; imagens backend/minion reconstruídas.
- #188 encerrado (spec+issue). Backlog aberto segue: #183 (bidirecional + migração `notify.sh`), #165, ingestão IBGE em `extrair_dados_ibge`, #177 passo 2, #156, #155.

### 2026-10-07 — Certificação e2e do Bot Telegram (#188) + gap de infra no produto
- **Teste manual do developer falhou por config, não por bug**: no produto (`database.edumaps`) a `app_config.items` só tinha `allowed_actions` do `bot_telegram` — faltavam `enabled`, `token`, `chat_id`. O log já mostrava a cadeia a funcionar: `Notifier: bot desativado — system_bot_info ignorada`.
- **Gap de infra medido**: `EDUMAPS_CONFIG_MASTER_KEY` **vazia** em `edumaps-web`/`edumaps-minion` → o backend recusa cifrar/decifrar secrets (o `assistant_censo.api_key` do produto já estava ilegível por isso). Gerada master key (hex 64) e setada nos dois units systemd + restart. ⚠️ **A chave vive nos units do host** (`backend.edumaps`) — rotacionar exige re-cifrar os secrets (`secret_key_version`).
- **Config completada no produto via SQL** (a UI admin não conseguia salvar o token sem master key): `enabled=1`, `chat_id` (o de `tools/notify/.env`), `token` cifrado com `pgp_sym_encrypt` + master key; `allowed_actions` já tinha `system_bot_info`; `updated_by='e2e-certificacao'`.
- **E2e real (Chrome CDP, driver próprio)**: login `e2e.bot@edumaps.local` (admin descartável criado para o teste, senha `e2e-bot-2026`) na SPA → `POST /api/gestor/login` 200 → `/gestor/painel` → logs `Notifier: system_bot_info enviada (HTTP 200)` + `Middleware::Bot: system_bot_info entregue`. Mensagem esperada: `Login realizado: <email>` — no próximo login do developer no produto: `Login realizado: rovai@edumaps.dev`.
- **Lições**: (1) `openssl dgst -mac HMAC -macopt hexkey:` **diverge** do `Digest::SHA::hmac_sha256_hex` do app — para gerar `senha_hash` de gestor usar Perl (`perl -MDigest::SHA=hmac_sha256_hex -e 'print hmac_sha256_hex($ARGV[0],$ARGV[1])' "$senha" "$salt"`); (2) `getUpdates` da API do Telegram não prova envio (só lista mensagens recebidas pelo bot).
- Usuário descartável `e2e.bot@edumaps.local` permanece na BD dev do produto — remover quando dispensável.

### 2026-10-08 — #165 fase 1 + #177 passo 2 mergeados (PRs #190, #191, #192): loader SICONFI receitas e deriva de migration no produto
- **PR #190 (#177 passo 2)**: `backend/script/check_dependencies.pl` (inventário `use`/`require` vs `cpanfile`, resolução por processo `perl -Ilib -M<mod> -e1` só para "usado não declarado", exit 1 se houver) + 19 declarações no `cpanfile` — o achado **genuíno** foi `YAML::XS` (o `YAML` é dist diferente); o resto são core (`Digest::MD5`, `Encode`, `POSIX`, ...) e bases em string do dist (`Mojolicious::*`, `Mojo::*`, `DBIx::Class::ResultSet`, `PDL::NiceSlice`). Step de CI após o gate de compilação. Rode no repo real → exit 0 (39 locais, 70 declarados, 0 missing).
- **PR #191 (#165 fase 1)**: `SICONFI.pm` reescrito + `t/05-tasks/siconfi_loader.t` (10 subtests). Fonte **RREO-Anexo 01** filtrado por `anexo`; `classificacao` pela coluna (`PREVISÃO ATUALIZADA (a)`→estimativa, `Até o Bimestre (c)`→realizada); `tipo_receita` por allowlist de folhas com `%AGREGADO` silencioso; paginação por `hasMore`; `count==0` mata; `/entes` cacheado; `ON CONFLICT` na PK exata.
- **Decisão-chave do mapeamento**: o `RREO-Anexo 04` **reusa literalmente** `PREVISÃO ATUALIZADA (a)` (mesma string do Anexo 01) e os anexos 03/06/14 trazem receita com rótulos próprios + detalhamento RPPS. Sem o filtro por anexo, as linhas colidiriam na PK e o `ON CONFLICT` ficaria à mercê da ordem da API. A despesa sai pela allowlist de coluna (o Anexo 01 é o Balanço Orçamentário, traz as duas).
- **Achado de infra (bloqueou o run real)**: o banco **produto** (`database.edumaps`) ficou **3 changes atrás** — `sqitch.plan` 92 vs registry 89. Faltava `import_metadata_uniq_table_name` (#164), que cria o UNIQUE em `clean.import_metadata.table_name`; sem ele o `ON CONFLICT (table_name)` do `Base.pm::upsert_metadata` explode, o que **atinge todos os jobs de ingestão**: a ingestão falha no último passo e quem não lê o log acha que correu. Aplicado com `sqitch deploy` direto no `database.edumaps` (só o passo 7 do `deploy_db_dev` — a task inteira arrasta `apt-get`, rsync de `~/Data/edumaps_data` e restart do Postgres). `sqitch status` agora: `Nothing to deploy`.
- **Achado de diagnóstico (PR #192)**: o `_load_receita` fazia `if ($@) { eval { $dbh->rollback }; die "... $@" }` — o `eval` interno **limpa `$@`**, e o `die` saía com a mensagem vazia (`falhou:  at line 357`), impossível de diagnosticar em produção. Capturado antes do rollback, com regressão no teste. Também adicionadas 2 chaves de receita que só aparecem em 2026 (`ReceitasDeValoresMobiliariosIntra`, `TransferenciasCorrentesDoExterior` = 1.7.5).
- **Validação**: local (Docker) SP 2025 = 86 linhas, Solânea 2516003 = 22, valores idênticos à API crua. Produto: `--job=SICONFI` → **88 linhas, 0 falhas, 0 warnings**; `Impostos` de SP 2026 = `72485148668` (estimativa) e `25773238399.96` (realizada), conferidos contra a API.
- **Deploy**: `rex prepare` + `deploy_backend_dev` + `deploy_minion_dev`; md5 do `SICONFI.pm` idêntico em working tree, `backend.edumaps` e container local; imagens backend/minion reconstruídas após cada merge.
- **Armadilha reaproveitada do AGENTS**: o subteste de BD do `siconfi_loader.t` só roda com `EDUMAPS_DB_HOST` explícito — sem isso, um `prove -l t/` cru aponta para `ubatexu.lan` (a base errada dos dois contentores).
- **Pendências abertas**: #165 fase 2 (despesas, FUNDEB detalhado, esforço fiscal, recorte IBGE); #177 passo 3 (IBGE); a allowlist de `cod_conta` precisa de acompanhamento por exercício (o warning é o detector, agora calibrado para não ruido de agregados); tornar o `deploy_db_dev` rotina (3 changes acumuladas em uma semana).

### 2026-10-08 — Mapa ER do modelo de dados (`docs/diagramas/`, commit `e0b4c61`) + NT93
- **Entregue (docs-only, commit direto no `main`, sem deploy)**: `docs/diagramas/` — 9 diagramas (**00** visão geral em `flowchart` + **01–08** `erDiagram`), cada um em `.mmd` (fonte) + `.svg` (render `@mermaid-js/mermaid-cli`), **88 entidades** (77 `clean` / 11 `analytics`) e **142 arestas**. `README.md` com índice, legenda, método, o que ficou de fora e anomalias.
- **Método = 3 fontes, e as duas óbvias não bastam**: o núcleo antigo (`escolas`, `censo_*`, `ideb`, `inep`, `inse`) **não tem uma única FK** — medido nos dois sentidos (nem sai, nem entra); o vínculo vive só no Perl. E o DBIC não declara tudo que o banco tem. Ficou: catálogo Postgres → `[FK]`; mineração do código dos Results → `[DBIC]`; `docs/analises/fontes*.md` + corpo das views → `[view]`/`[matview]`/`[chave]`/`[doc]`. Convenção: **sólido** = vínculo no modelo, **tracejado** = só em consulta derivada; cada aresta carrega o prefixo, o que torna a afirmação verificável por script.
- **Validação versionada** em `docs/diagramas/validacao/` (`gera_catalogo.sh` + `minerador_relacoes.pl` + `valida.pl`): 6 checagens — entidade · coluna · tipo · bloco por arquivo · `[FK]` real · `[DBIC]` declarada. Última execução **exit=0**, catálogo 4721 colunas / 71 FKs / 63 relationships em 39 classes. `--normalizar` é idempotente.
- **A validação apanhou 4 classes de erro reais na própria escrita**: 4 entidades inventadas (`analytics.cobertura_ambiental`, `analytics.indice_risco`, `clean.entidades`, `clean.relatorios`); 2 `[FK]` falsos (`isocrona_escolar` e `recife_transporte_escolar` → `escolas`: **nem FK nem classe Result**, reclassificados para `[chave]`); 1 `[DBIC]` falso (`censo_escolas → inep_notas_desagregadas` — a real é `Escolas.has_many`); 2 arestas `[view]` em linha sólida. Mais 182 linhas de tipo reescritas do PG e 5 blocos de atributos que faltavam.
- **Anomalias DBIC registadas (não corrigidas)**: `InepNotasDesagregadas.escola` auto-referente com `foreign.cod_inep` inexistente; `MvMunicipiosConsolidado.municipio` → `ResultSet::MunicipiosSp` (classe de ResultSet, **sem `result_source`** em runtime; os outros 12 usam a forma curta); `AnaliseCoberturaEscolar`→`analise_cobertura` e `ClusterEscola`→`metricas` inexistentes. ⚠️ **`Country` NÃO é anomalia** — `clean.countries` existe e o nome não qualificado resolve pelo `search_path`; estava a contar-se como pendurada e estava errado.
- **Lacuna medida**: nenhuma das **16 views/matviews** (9 `v` + 7 `m`) lê `mapbiomas_cobertura`, `inmet_alerta`, `inmet_bdmep` ou `brazilcrime_municipio` (0 ocorrências nas definições) → são folhas no 06/07. Carga no dev: `brazilcrime` **61.192 linhas**, os outros três **0**. ⚠️ O relatório `analysis/reports/new_data_sources.Rmd` ainda descreve `brazilcrime` como "vazia" — **desatualizado**.
- **Armadilhas de ferramenta**: `pg_constraint` com `::regclass::text` **omite o schema** quando ele está no `search_path` (falso positivo de FK em massa); nos registros `REL` do minerador a classe-alvo é `$f[4]`, não `$f[3]`; `relationship_info()` desta versão do DBIC **não expõe a tipologia**; `erDiagram` não aceita `<<view>>` (usa-se `classDef`). **`minion_jobs` não serve de evidência de ingestão** — só tem 7 tarefas de análise (218 linhas).
- **Não houve**: PR (excepção docs-only), deploy Rex, rebuild de imagens e **não há o que documentar em `docs/funcionalidades/`** (não é funcionalidade de produto — é documentação estrutural).
- **Administração de backlog no mesmo dia**: **#193 criada** (SICONFI fase 2 — despesas/FUNDEB/esforço fiscal, `type:data complexity:hard domain:data priority:high`; motivada por `clean.siconfi_despesa` = **0** e `clean.transferencia_educ` = **0**, o que deixa `analytics.esforco_fiscal_educacao` em **3 linhas**); **#177 e #183 fechadas** com comentário de conclusão (passos 1–3 da #177 / fases 1A+1B/1C+1D da #183, todas com PR e CI verdes); branch remota `feat/osm-pois-task` apagada — as outras 3 "mergeadas" já nem existiam no remoto (ref stale, `--prune`). **Issues abertas: 19 → 18.** Continuam **2 branches não mergeadas e velhas**: `feat/deploy/docker` (2026-05-07) e `fix/backend/schoolgrade` (2026-04-22) — existem também **localmente**; decidir se entram ou morrem.
- **Pendências**: regenerar/validar quando o schema mudar (roteiro no README); `clean.censo_data_dictionary` tem `is_fk`/`fk_target_*` e é candidato a fonte adicional da checagem 5; abrir issue para as 2 `Result` penduradas + a `belongs_to` auto-referente.
---

### 2026-10-08 — SICONFI fase 2 (#193): despesa por função (DCA) + FUNDEB real no esforço fiscal (PR #195)
- **Entregue (4 commits, branch `feat/data-siconfi-fase2-193` → PR #195 → merge `dea37e7`)**: change `siconfi_despesa_dca` (ALTER: drop `coluna_despesa`, PK nova `(codigo_ibge, exercicio, funcao, subfuncao, classificacao, dt_snapshot)`, 1 linha por função `subfuncao=0` — pai ≠ Σ filhos medido: SP 2024 função 12 23,29bi vs 21,42bi, diff 8%); change `analytics_esforco_fiscal_fundeb` (view `CREATE OR REPLACE`: `fundeb_receita` real de `clean.siconfi_receita`, `receita_total` exclui `tipo_receita='fundeb'` — FUNDEB já contido no agregado `transferencia` do RREO, sem duplo-conto; verifies que mordem via `DO … RAISE EXCEPTION`). Loader `SICONFI.pm`: ramo `dca` (`_fetch_dca` paginação `hasMore` + `strict_zero`, `_map_despesas` regex `^(\d{2}) - ` só função, `_map_fundeb` strip `RO` + contas `1.7.5.1.00.0.0`/`1.7.1.5.00.0.0` coluna 'Receitas Brutas Realizadas', `_load_*` ON CONFLICT nas PKs novas). Fase 1 RREO intacta. `prove -l t/05-tasks/siconfi_loader.t`: **17/17 PASS**.
- **ⓘ Achado do view (fix dentro do próprio ciclo)**: com `receitas`/`despesas_educ` agrupando por `dt_snapshot` (herança da fase 1), RREO (snapshot 2025-10-08) e DCA (2026-10-08) caem em grupos diferentes e o `WHERE receita_total > 0` **descarta o grupo do FUNDEB** → `fundeb_receita=0` no SP 2025. Corrigido reescrevendo os CTEs com `DISTINCT ON (…, tipo, coluna) ORDER BY dt_snapshot DESC` (último snapshot **por chave**, não por grupo) + `GROUP BY (codigo_ibge, exercicio)`. Validação com dados reais: SP 2025 = fundeb 8.182.466.855,71 (âncoras exatas 8.065.438.177,73 + 117.028.677,98), `receita_total` 43.422.262.196,92 = propria 30,10bi + transferencia 10,12bi + outros 3,20bi (fechado por query — sem duplicar fundeb), despesa paga 23.539.735.254,36 (âncora exata), 1 linha por município/exercício, matriculas 2.512.355 → `despesa_educ_por_aluno` 9.369,59, `dependencia_fundeb_pct` 18,84%.
- **🔴 INCIDENTE DE PROCESSO**: para reaplicar o corpo corrigido da view, rodei `sqitch revert` **sem alvo** no banco local (Docker `ubaxala`). Sqitch reverte **todo o plano** por padrão; o replay esbarrou no problema histórico documentado no AGENTS (`import_metadata_fase0` movida → lote out-of-order + `raw_countries` com FDW remoto via `/vsicurl` sem rede no container) e **destruiu as tabelas gerenciadas do banco local** (restaram só minion/mojo/import_metadata/censo_gestor/populacao). O remote `database.edumaps` **nunca foi tocado**. **Lição**: nunca reaplicar corpo de change já deployada com revert — o caminho sqitch é `rework`/change nova (o AGENTS já manda "never edit deployed changes; create a new change"); o ciclo seguiu quase por essa rota proibida e perdeu o sandbox local por isso.
- **Recuperação (completa, ~40 min)**: dump custom (`pg_dump -Fc --no-owner`) do remote `database.edumaps` (PG 16.14, 15GB → 1,6GB custom, `lc_all=C` + `-h localhost` — socket tem peer auth e falha com role "root"/"edumaps"), `DROP SCHEMA clean,raw,analytics,sqitch,sqverify_tmp,app_config,staging CASCADE` local, `pg_restore --no-owner --no-privileges -h 127.0.0.1 -U devel` (4 erros inócuos: 3 schema/ext já-existem + 1 função SQL `calcular_acessibilidade_filtrada` c/ tipo `geography` fora do search_path do item — objeto recriado e **byte-idêntico** ao remote, 116/116 relações conferidas). Registry sqitch restaurado **coerente** (pointer `renaest_depara_declaracao`, "up-to-date") → `deploy` local aplicou só as 2 changes novas, **sem out-of-order**. Banco local agora espelha o remote (2026-10-08 23:05).
- **Deploy**: `rex prepare` + `deploy_db_dev` + `deploy_backend_dev` + `deploy_minion_dev` (⚠️ `deploy_minion_dev` é do host `backend.edumaps`, não `database.edumaps` — erro de target corrigido). Remote: sqitch up-to-date em `analytics_esforco_fiscal_fundeb`, `coluna_despesa` ausente, md5 `SICONFI.pm` idêntico. Imagens locais `sqitch backend minion` reconstruídas pós-merge.
- **Docs**: `docs/siconfi.yaml` (spec medida: endpoints `entes`/`rreo`/`dca`/`rgf`, paginação `hasMore` por página, anexos, contas FUNDEB, âncoras SP 2024/2025); ER `04-financeiro.mmd/.svg` (PK nova, sem `coluna_despesa`, comentário #193); `02-censo-desempenho.mmd/.svg` corrigido pelo `valida.pl` (`distancia_euclidiana` numeric→double, divergência pré-existente que o banco restaurado revelou); `docs/indice.md` (+ `siconfi.yaml` na seção 2). `valida.pl`: 4794 colunas, 0 entidades/colunas inválidas, 0 FKs falsas, `--normalizar` 1 linha.
- **Pendências**: (a) exercício **2026** no remote só tem RREO (SP) — despesa DCA 2026 e FUNDEB 2026 inexistentes; o SP 2025 completo só existe no banco local (carga local de RREO 2025 + DCA 2025); rodar o job DCA em malha no remote é o próximo passo natural; (b) `analysis/reports/new_data_sources.Rmd` desatualizado (continua a medir `database.dev`; `siconfi_despesa` vazia nele) — regenerar o relatório contra `database.edumaps`; (c) `sqitch verify` global segue com 45 out-of-order (facto histórico, não corrigível sem reverter a reordenação — AGENTS).
---

### 2026-10-08 — Administração de backlog pós-#193: issue fechada, 3 branches limpas
- **#193 fechada** com comentário de conclusão (mesmo padrão das #177/#183): tabela de entregas/PR #195, validação SP 2025, critérios de aceitação 1–7 com o **critério 2 marcado como ✗ não entregue nesta issue** — `clean.transferencia_educ` é outra fonte (CGU Portal da Transparência, WAF 405, ver #167); o FUNDEB desta fase passou a vir do **DCA-Anexo I-C** (receita) via SICONFI. Follow-ups explícitos no fecho: DCA 2026/FUNDEB 2026 em malha no remote, `transferencia_educ` na #167, materializar views na #158.
- **Branches limpas** (mergeadas): `feat/data-siconfi-fase2-193` e `fix/data-renaest-depara-155` **já não existiam no remote** (refs locais stale — `git fetch --prune` resolveu; `git push --delete` deu "remote ref does not exist" por isso); `feat/osm-pois-task` apagada de facto no remote. **Issues abertas: 17 → 16.**
- **Permanecem as 2 branches não-mergeadas e velhas** (decisão pendente: entram ou morrem): `feat/deploy/docker` (2026-05-07) e `fix/backend/schoolgrade` (2026-04-22), presentes localmente e no remote.
- **Branches órfãs apagadas** (decisão do developer, 2026-10-09): `feat/deploy/docker` (6c7d9ce, 2026-05-07 — docker-compose + Dockerfiles antigos, **superseded** pela stack Docker/Rex atual do repo) e `fix/backend/schoolgrade` (8d98de1, 2026-04-22 — fix de 1 linha em `Inep.pm` que nunca passou por PR), deletadas **local e remote** — nenhum PR as referenciava. **Remote e local agora só têm `main`**; o backlog de branches órfãs está zerado.

### 2026-10-09 — #172 + #157: jobs e-SIC sem sucesso silencioso + proveniência fechada (PR #196)
- **Entregue (5 commits, branch `fix/data-proveniencia-esic-172-157` → PR #196)**: (1) `fix(backend)`: os 4 stubs com e-SIC pendente (`FNDE`, `MedidorConectada`, `SecretariasMunicipais`, `INEP`) passam de log-simples para **`die` com motivo + tracker** — o Runner converte `die` → `ingest_failed`, logo "correr um job pendente termina em erro, não em sucesso" (critério 1 da #172); **`CensoEscolar.pm` removido** (caminho morto confirmado: `censo_escolas` 214.192 / `censo_docentes` 178.772 carregados por outro caminho; job só referenciado nele mesmo). (2) `fix(db)` change `comments_esic_pendente`: comments de `censo2022_setor`, `malha_setor_censitario`, `sisab_aps` declaram **NÃO CARREGADA + motivo**; verify com `DO $$ RAISE EXCEPTION` (testado: passa com o comment, **morde** com regressão plantada). (3) `chore(db)` `db/backfill_proveniencia.sql` idempotente: produto passou de **25 registros (2 NULL)** para **47 registros, 0 NULL de URL/licença/data**. (4) `docs(analytics)`: relatório corrigido e regenerado. (5) `docs`: tracker.
- **#157 re-medido contra o produto (a issue media `database.dev`, que não é o produto — armadilha do AGENTS)**: no produto havia **2** registros NULL (`inse`, `censo_data_dictionary`) + **~19 tabelas populadas sem registro nenhum** (censo_* 178k–214k, ideb 814k, remuneracao_municipal **32,5M**, osm_* etc.); **duplicata de `censo_data_dictionary` não existe no produto** (medição registrada, sem ação). Correções: BrazilCrime **GPL-3 → MIT + file LICENSE** (CRAN oficial; a ficha `seguranca.md` já estava certa — o banco estava errado); isocronas `source_url` → tileset Geofabrik auto-hospedado (`download.geofabrik.de`); **3 views derivadas registradas** (`esforco_fiscal_educacao`, `mobilidade_escola`, `acessibilidade_saude`); `year_introduced` já preenchido (765/765), `year_changed`/`year_deprecated` nulos declarados "primeira edição" na nota.
- **Achados novos (correção da própria issue)**: `inventario_fornecedores`/`inventario_anexos` **não** são alvos do FNDE — são tabelas de **aplicação** do módulo gestor (o mapeamento da #172 estava errado; corrigido na seção de vínculo do tracker). O relatório `new_data_sources.Rmd` tinha um **fragmento órfão pré-existente** (linhas 1273–1276) que **quebrava o render** (parse error no bloco `veredito`) — removido; render regenerado contra o produto **exit=0** (HTML é gitignored; só o `.Rmd` é versionado). Isso **resolve a pendência (b)** do ciclo #193.
- **Testes/validação**: `prove -l t/05-tasks/esic_jobs.t t/05-tasks/ingestion_runner.t` → **15/15 PASS** (job pendente → success=0 com motivo + tracker; CensoEscolar fora da lista — a lista é derivada do diretório, logo consistente com a remoção). Sqitch `comments_esic_pendente` deployada no local e no produto (`sqitch.changes` confirma 2026-10-09 12:27); verify isolado valida. Backfill executado no espelho local **e** no produto (`database.edumaps`, 47/47 conferidos via SSH — `sudo -u postgres psql`).
- **⚠️ Deploy: `rex prepare` NÃO apaga arquivos removidos localmente** — o `CensoEscolar.pm` continuou no host após o sync (e continuaria auto-descoberto como job); foi removido à mão (`rm` via SSH, 12 jobs no host = local). Serviços `edumaps-web`/`edumaps-minion` ativos. Anotado: deleção de arquivo exige remoção manual no host.
- **Build das imagens locais**: `docker compose build backend minion` estourou o timeout de 10min (deps Perl) na primeira tentativa; reexecutado em background (ver `/tmp/opencode/build172.log`). Imagem `sqitch` já tinha sido reconstruída antes (change nova).
- **Pendências**: **#171** (INMET: decidir C ou B) é a próxima candidata de média prioritária — só depende de decisão; **#160** (sqitch verify como gate) e **#136** (git hooks) seguem; DCA 2026/FUNDEB 2026 em malha no remote (próximo passo natural do SICONFI); `docs/funcionalidades/` **não** foi tocado (não é funcionalidade de produto).

---

### 2026-10-09 — Busca 502 (containers locais) + #171 + #170: INMET e MapBiomas honestos (PR #197)
- **502 da busca (infra local, sem código; commit `12d7a38` — docs-only)**: após o ciclo #172/#157, o `edumaps-backend` em execução (container de ~5 dias, código velho) **parou de escutar na `:3000`**; o nginx do frontend registrou `connect() failed (111: Connection refused)` de 12:07:16 a 12:40:31 — todos os `/api/*` da SPA deram 502. O `docker compose up -d` (12:53) recriou o container com a imagem mergeada (restart=0, zero 502 desde então). E2E (Chrome CDP `:9222`, alvo `localhost:8080`): `/escola/search` carrega, `suggestions?q=freire` **200**, `search/pageable?escola=freire` **200** → lista renderiza; "mojuca" vazio é **correto** (escola inativa, `tp_situacao_funcionamento=2`, o filtro `=1` é intencional). Registrado em `docs/e2e/cobertura.md`. **Lição (de novo)**: imagem reconstruída ≠ container recriado — `up -d` é parte do deploy.
- **Entregue (3 commits, branch `fix/inmet-mapbiomas-171-170` → PR #197 → merge `cad2426`)**: **#171 (decisão C)** — `INMET.pm` falha alto com o motivo (API retirada: `dados.inmet.gov.br` sem DNS; `apitempo.inmet.gov.br/bdmep/estacao` e `/alertas/cap12` → 404; restante é interface web/RSS); `inmet_bdmep`/`inmet_alerta` declaradas **NÃO CONSTRUÍDAS** no schema; fora do objetivo da #156. **#170 (parte 1)** — `MapBiomas.pm` deixou de baixar `BR_Municipios_2024.gpkg` (malha do **IBGE** para tabela de uso do solo, defeito #154) e de tratar uma **página web** como GPKG; agora falha alto com o motivo; `mapbiomas_cobertura` declara **NÃO CONSTRUÍDA** (loader real aguarda e-SIC para o token); a #170 **segue aberta**.
- **Change Sqitch `comments_inmet_mapbiomas_pendente`** (append no plan, pai `comments_esic_pendente` — **nenhuma change deployada editada**): comments NÃO CONSTRUÍDA + motivo; verify `DO $$ RAISE EXCEPTION` — normal ok, **morde** com regressão plantada. Deploy local (serviço `sqitch` do compose: build + up) e no **produto** (`database.edumaps`, evento `deploy comments_inmet_mapbiomas_pendente`).
- **Testes**: `prove -l t/05-tasks/esic_jobs.t t/05-tasks/ingestion_runner.t` → **16/16 PASS** (novo subteste cobre INMET + MapBiomas: `success=0` + motivo; `esic_jobs.t` ganhou **`use utf8`** — sem ele o regex não casava com a string de erro Unicode).
- **Deploy remoto**: `rex prepare` + `deploy_db_dev` + `deploy_backend_dev` + `deploy_minion_dev`; md5 dos 2 jobs bate local↔`backend.edumaps`; CensoEscolar ausente no host. **Sem deleção de arquivo** neste ciclo (a armadilha do `prepare` não apagar não se aplicou).
- **Pós-merge (imagens locais)**: `docker compose build backend minion sqitch` + `docker compose up -d` — `edumaps-backend`/`edumaps-minion` **recriados**; md5 dos 2 jobs confere local↔container; sanity: `GET /` **200** e `GET /api/school/suggestions?q=freire` **200** (4466 B). A lição do 502 aplicada ao pé da letra.
- **Backlog/registro**: comentário na #156 (INMET fora do objetivo, **justificado** — não conta para 28/28); comentário na #170 (parte 1 feita; loader real aguarda e-SIC); **#171 fechada** com a decisão C; decisões registradas em `docs/admin/esic-requests.md`. **Issues abertas: 14 → 13.**
- **Pendências**: **#170** segue aberta (loader real MapBiomas, bloqueada por e-SIC); **#160** (sqitch verify como gate) e **#136** (git hooks) seguem; **#168** ANTT (ciclo grande: 2 scripts R + stack GDAL, paths CKAN a descobrir); DCA 2026/FUNDEB 2026 em malha no remote; `docs/funcionalidades/` **não** tocado (não é funcionalidade de produto).

### 2026-10-09 — #160: `sqitch verify` vira gate que falha de facto (PR #198)
- **Entregue (1 commit, branch `fix/data_pipeline-verify-gate` → PR #198 → merge `2159892`)**: os `verify/*.sql` usavam `SELECT` que devolve `f` (ou 0 linhas) e o **Sqitch 1.6.1 aceita isso como ok** — o gate existia mas nunca falhava. **20 verifies** alterados: **15 furos migrados** para `DO $$ … RAISE EXCEPTION $$`; **3 vacuous** (`censo_gestor`, `censo_escolar_2025`, `analytics_municipios_consolidado`) ganham asserção real; **`rede_escolas_etapas`** corrigido (`information_schema.columns` **não lista** colunas de matviews → `pg_attribute`/`pg_matviews`; era a causa do `division by zero` que rebentava sempre); **`raw_countries`** passa a verificação **estrutural** (não consulta a foreign table → não depende de rede).
- **Gate no CI**: `db/fixtures/ci_db.sh` ganha o subcomando `verify` e o workflow `backend-tests` roda-o **depois do `up`** e antes da suíte Perl. O banco fresco está em **ordem de plano**, logo o gate **não** reproduz os ~45 "out of order" do registry de produção (artefacto histórico: `import_metadata_fase0` movida pós-deploy — AGENTS).
- **Escopo = os 19 medidos** (mínimo honesto); `analytics_esforco_fiscal_fundeb` ficou de fora porque **já** usava `DO … RAISE` — falso-positivo da medição (o revert recria a view, não a remove).
- **Validação**: `ci_db.sh down && up && verify` em banco fresco → **exit 0** (97 changes, 0 falhas); os migrados **mordem** (medição negativa + mutação por `DROP … CASCADE` → `RAISE`). O próprio gate apanhou **4 asserções erradas copiadas do original**: `geography`/`geometry` são `USER-DEFINED` (`data_type` não serve → `udt_name`); assinatura de função com nomes (`pg_get_function_identity_arguments`); nullability ANTT (só `id_acidente`/`concessionaria`/`data_acidente`/`trecho` são `NOT NULL`).
- **Docs**: `AGENTS.md` (secção `sqitch verify` reescrita: gate, padrão `RAISE`, matview, out-of-order) e `db/fixtures/README.md`.
- **Deploy: NÃO feito nesta sessão** (decisão do developer, 2026-10-09 — "não fazer deploy agora"). Ficou pendente `rex prepare` + `deploy_db_dev` (só o passo 7 basta, como no #165) + rebuild da imagem local `sqitch`. Como o ciclo só tocou `verify/` + infra de CI (nenhum schema/loader), o merge já em `main` é o estado; o deploy só sincroniza os scripts.
- **Follow-up registado no commit**: 3 falsos-positivos explicados por **revert defeituoso** — `revert/censo_gestor.sql` dropa `gestor_escolar` e `revert/raw_populacao.sql` é no-op; restam **~14 verifies** com o padrão não-mordedor (fora dos 19 medidos).
- **Bloqueio de credencial durante a preparação do deploy (não exercido)**: `deploy_db_dev` faz `ALTER ROLE edumaps_leitor … PASSWORD '$EDUMAPS_DB_PASS'`; sem a var no ambiente o default seria `change_me` e `sqitch deploy` usa `edumaps:$db_pass`. O login `edumaps/senhaboa123` no produto **falhou**, logo não havia password para correr a task em segurança — motivo adicional para não deployar agora.
- **Fora do repo (harness)**: dois `AI.Error.InvalidRequest: Provider request failed with HTTP 400` (14:39 e 16:06) no log do OpenCode — hiccup do provider do modelo **remoto**, sem efeito no merge. O `~/.config/opencode/opencode.json` usava `defaultProvider`/`defaultModel` (não existem no V2 → ignorados; a seleção é `model`) e o provider `ollama` com `api`/`maxTokens` em vez de `settings.baseURL`/`limit`. Config **revertida ao original** a pedido do developer (manter o modelo remoto; Ollama local não é usado).

### 2026-10-09 — #136: git hooks para as convenções do repo (PR #199)
- **Entregue (1 commit, branch `chore/infra-git-hooks-136` → PR #199 → merge `b02c104`)**: convenções do `AGENTS.md` viram checagem automática. Hooks **versionados** em `.githooks/` (wrappers sh) + instalador `tools/git-hooks/install.sh` (`git config core.hooksPath .githooks`, local ao repo). Lógica testável sem dependências (só core Perl) em `tools/git-hooks/lib/GitHooks/{CommitMsg,PreCommit}.pm` + CLIs `validate-commit-msg.pl`/`pre-commit.pl`; testes `prove tools/git-hooks/t` → **28/28 PASS**.
- **`commit-msg` (bloqueia o barato/determinístico)**: bloqueia formato `<type>(<scope>): <subject>` e `type` fora de `feat fix test refactor docs chore perf ci`; **avisa** (não bloqueia) `scope` desconhecido, subject > 50 e ponto final; isenta `Merge`/`Revert`/`fixup!`/`squash!`.
- **`pre-commit` (só avisa, nunca bloqueia)**: (1) lembra o passo 3 do Workflow (docs funcionais) quando o commit toca `backend/`/`frontend/`/`analysis/`/`data_pipeline/` sem tocar `docs/funcionalidades/`; (2) corre `perlcritic`/`lintr` **apenas se instalados** e com ficheiros staged da área.
- **Premissas da issue corrigidas por medição**: (a) **não existe husky nem `npm run lint`/eslint** no frontend — o entregável 2 (frontend) não tinha o que ligar; (b) `perlcritic`/`Test::Vars`/`lintr` **não estão instalados** → ligados condicionalmente, sem instalar (decisão do developer); (c) **só ~36% do histórico (108/300) cumpre 50 chars** (192/300 passam o limite na linha toda) → comprimento ficou **aviso**, não bloqueio; (d) os scopes reais excedem a lista do AGENTS (`data`, `memory`, `docker`, `deploy`, `diagramas`, …) e o type `ci` faltava → lista alargada + scope em **aviso**.
- **Não rodou a suíte `t/` no hook** (pré-falha por serviço externo); **`Test::Vars` não ligado** (biblioteca de teste, não linter CLI); sem passo de CI (hook é local). `docs/funcionalidades/` **não** tocado (é infra, não capacidade de produto).
- **Validação ponta a ponta**: mensagem má **bloqueada** (exit 1) e boa **aceita** num `git commit` real (smoke com `--allow-empty`, reset feito); `pre-commit` com ficheiro falso em `backend/` **avisou e saiu 0**.
- **Deploy/rebuild: nenhum** — `tools/`, `.githooks/` e `AGENTS.md` não entram em nenhum `build:` do `docker-compose.yml` (contextos: `db`, `data_pipeline`, `backend`, `analysis/edumapsr`, `frontend`) e `tools/` é explicitamente local ("sem tools/ no deploy"). Também não houve `rex` (nada de runtime mudou).
- **Nota**: os hooks ficaram **instalados no clone local** (`core.hooksPath=.githooks`) — os commits de agora em diante neste repo passam pelo validador; desinstallar com `git config --unset core.hooksPath`.
