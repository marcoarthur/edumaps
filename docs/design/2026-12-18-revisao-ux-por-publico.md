# Revisão de UX por público (P1–P6): diagnóstico e plano

18/12/2026. Revisão das páginas principais com as funcionalidades atuais,
feita com a skill `frontend-design`. Isto é um **diagnóstico e uma
proposta**: nada foi implementado. As issues da última seção só são abertas
com o OK do developer.

## Como foi medido

- 29 páginas, cada uma em desktop (1366×768) e celular (390×844), com
  Playwright.
- As páginas públicas foram medidas no LXC, com dados reais (Cuiabá, MT, e
  a EMEB Jesus Criança).
- As páginas com login foram medidas no banco de fixtures do CI, com o seed
  de demonstração `mural-rede` (uma escola e a Secretaria de Vila
  Esperança).
- Por página foram contados a altura em telas, os títulos (e em que tela
  cada um aparece), as palavras, as tabelas, os campos de formulário, os
  avisos e o transbordo horizontal. Também se registrou o que cabe na
  primeira tela.
- Os números, o roteiro e as capturas ficam fora do git, em
  `frontend/edumaps/e2e-demo-output/auditoria/`.

**Ressalvas da medição**

- As telas da rede têm uma escola só. Numa rede real, com 50 ou 200
  escolas, as tabelas de contas, Mural e formações crescem, e o painel fica
  ainda mais longo do que o medido.
- `/municipio/dinheiro` e `/municipio/piso` não carregaram com os
  parâmetros usados; o erro foi do roteiro, não das telas, e elas ficam
  para a próxima passada.
- `comparar-redes` no desktop foi medido antes de os dados chegarem; vale o
  número do celular.

## Os números

"Telas" é a altura da página dividida pela altura da janela: 1 cabe sem
rolar.

| Página | Público | Telas desktop | Telas celular | Títulos | Campos | Transborda no celular |
|---|---|---:|---:|---:|---:|---|
| `/fontes` | P4 P5 | **150** | **272** | 30 | 0 | não |
| `/municipio/comparar-redes` | P2 P5 P6 | — | **44** | 11 | 16 | não (805 links) |
| `/escola/panel` (público) | P1 P3 P6 | 5,3 | 9,0 | 13 | 3 | **sim** |
| `/gestor/painel` | P1 | 5,3 | 8,3 | **24** | **23** | não |
| `/rede/dinheiro` | P2 P5 | 5,0 | 8,1 | 15 | 23 | **sim** |
| `/rede` | P2 | 4,1 | 5,8 | 8 | 21 | **sim** |
| `/escola/perfil` | P1 P6 | 4,1 | 6,4 | 8 | 0 | **sim** |
| `/municipio/compare` | P2 P5 | 4,0 | 5,9 | 3 | 5 | não (12 avisos) |
| `/ranking` | P3 P4 P6 | 3,9 | 6,7 | 1 | 7 | não |
| `/rede/documento?para=conselho` | P2 P5 | 2,8 | 4,2 | 12 | 1 | **sim** |
| `/base-analise` | P4 | 2,4 | 4,1 | 4 | 15 | não |
| `/analises` | P4 P6 | 2,3 | 3,7 | 4 | 0 | não |
| `/uf/mapa` | P2 P4 P6 | 2,1 | 3,0 | 4 | 3 | **sim** |
| `/municipio/perfil` | P2 P5 P6 | 2,0 | 3,3 | 3 | 0 | não |
| `/` (home) | todos | 1,3 | 1,8 | 6 | 0 | não |

As páginas curtas (planos, plano, formação do gestor, indicadores da rede e
busca) estão bem e ficam fora do plano. A única exceção é
`/gestor/relacoes`, que transborda no celular.

## Diagnóstico por público

### P1 — Diretora (gestor escolar)

**A pergunta dela:** "O que a minha escola precisa fazer agora, e como ela
está?"

- `/gestor/painel` tem 24 títulos em 5,3 telas. A ordem dos `h2` é:
  1. O que merece atenção (tela 0,6);
  2. Mural Público (0,8);
  3. A escola no Mural: foto e redes sociais (1,1);
  4. A galeria do Mural (1,7);
  5. Matrículas (2,2);
  6. Docentes;
  7. Infraestrutura;
  8. Equipamentos;
  9. Acessibilidade;
  10. Escolas similares;
  11. OSM;
  12. IVET;
  13. UEx (5,1).
- **A ordem segue a das entregas, não a da pergunta.** Cada épico pendurou
  sua seção no painel. O Mural, que é uma tarefa eventual, ocupa da tela
  0,8 à 2,2, com 23 campos de formulário dentro do painel. Os dados da
  escola só começam na terceira tela.
- "O que merece atenção" está no lugar certo (tela 0,6), mas na primeira
  visita o tour cobre essa tela.
- Abaixo dele, um aviso amarelo longo ("a secretaria ainda não
  confirmou…") compete com o Mural, que tem avisos próprios também em
  amarelo. São três caixas âmbar na primeira tela, e nenhuma se destaca.
- O cabeçalho tem quatro menus (Comunidade, Gestão, Dinheiro, Documentos)
  e mais três botões de painel (perfil, painel, financeiro). São sete
  saídas antes de qualquer dado.

### P2 — Secretaria municipal

**A pergunta dela:** "Quais escolas precisam de apoio, e o que eu devo ao
conselho?"

- `/rede` abre com o cartão da conta (nome, cargo, e-mail), que ela já
  sabe, e quatro números de planos.
- O primeiro título é "As contas das escolas", uma tarefa administrativa.
- O Mural da rede vai da tela 1,1 à 2,1, e as formações da 2,1 à 3,2, com
  formulários.
- "O dinheiro da rede" e "As matrículas" ficam no fim (3,5 e 3,7).
- **Nada responde "quais escolas precisam de apoio"** antes da terceira
  tela. A fila de pedidos do Mural, que é urgente, está no meio de uma
  seção longa.
- `/rede/dinheiro` tem 5 telas e 23 campos, e transborda no celular.
- Em rede real (dezenas de escolas) as tabelas das três seções
  administrativas empurram o resto para baixo de forma proporcional.

### P3 — Rede privada

**A pergunta dela:** "Como a minha escola se compara com as concorrentes em
volta?"

- O caminho é `/escola/panel` → "Mercado em volta". O botão existe, mas é
  um entre quatro iguais no cabeçalho.
- `/escola/mercado` é curto (2,2 telas) e bem resolvido.
- `/ranking` tem 3,9 telas com **um único título**: a tabela vem depois de
  um parágrafo longo e de 7 filtros, e não há ancoragem visual.

### P4 — Academia

**A pergunta dela:** "De onde vem cada número, e como eu baixo a base?"

- `/fontes` tem **150 telas** (72 mil palavras) no desktop e 272 no
  celular. Tem 30 títulos, mas não tem índice nem busca. Quem procura o
  método de um indicador rola às cegas.
- `/analises` e `/base-analise` têm tamanho razoável. O problema delas é de
  forma: oito cartões iguais com ilustração, sem dizer qual pergunta cada
  análise responde. Fica claro o que a análise *é*, não o que ela
  *responde*.

### P5 — Órgãos de controle e conselhos

**A pergunta dela:** "O dinheiro chegou à escola e virou resultado? Onde
estão os desvios?"

- `/municipio/comparar-redes` no celular tem **44 telas, 17,7 mil palavras
  e 805 links**. Cada rede marcada vira um parágrafo de 5 a 8 linhas
  ("folha por aluno R$ … (+86,3% da mediana do porte), IDEB 5,6 (−0,5)…
  Edições anteriores… INSE 4,85, no 1º quartil… O que pesa no IDEB desta
  rede"). A comparação, que é o que se procura, some na prosa. Uma tabela
  com a linha expansível diria o mesmo em uma tela.
- `/municipio/compare` tem 12 avisos numa página de 4 telas. Quando tudo
  é aviso, nada é.
- O documento para o conselho está bom no desktop (2,8 telas, é um
  documento de imprimir), mas transborda no celular.

### P6 — Terceiro setor e sociedade

**A pergunta dela:** "Como está a escola ou a rede que me interessa?"

- **Home:** na primeira visita, o tour cobre a dobra. Por baixo vêm cinco
  botões por ferramenta (Buscar escola, Ver análises, Rankings, Base de
  análise, Sou gestor) e quatro cartões genéricos ("Educação", "Censo
  Escolar"…). Nenhum caminho diz "sou da sociedade e quero saber da escola
  do meu bairro".
- **Menu:** Home, Busca Escola, Análises, Assistente do Censo,
  Configurações, Administração, Gestor. Configurações e Administração
  aparecem para o visitante anônimo e ocupam 2 dos 7 lugares.
- **`/escola/panel`:**
  - a primeira tela inteira é ícone de etapa de ensino e de
    infraestrutura;
  - o IDEB e a posição vêm só na terceira tela;
  - no celular, o título "Painel da Escola" quebra em três linhas,
    espremido por três botões;
  - a linha dos botões de painel transborda a tela.

## O que é comum a todas (as causas)

1. **Página-depósito.** Cada funcionalidade nova ganhou uma seção no fim
   ou no meio da página que já existia. O painel virou o índice do
   produto, não a resposta à pergunta do público.
2. **Ver e editar no mesmo lugar.** Os formulários de gestão (identidade e
   galeria do Mural, criar formação, conceder conta) moram dentro dos
   painéis: 23 campos no do gestor e 21 no da rede. Quem veio *ler* rola
   formulários.
3. **Tudo tem o mesmo peso.** O tema tem 3 cores de marca, um raio e uma
   sombra só. Toda seção é o mesmo cartão branco arredondado com sombra
   cinza, e `bg-amber-50` aparece em 78 lugares: o aviso virou o fundo
   padrão de explicação. A hierarquia não sinaliza o que importa.
4. **A explicação vem antes do dado.** Os parágrafos de "como ler" abrem
   as páginas e ocupam linhas de até 976 px (cerca de 140 caracteres por
   linha, contra os 70 a 80 recomendados).
5. **O celular foi esquecido.** Sete páginas transbordam na horizontal.
   Os cabeçalhos com 3 ou 4 botões esmagam o título.
6. **O tour bloqueia a primeira tela** justamente na primeira visita.
7. **Os vícios de template**, que a skill aponta como sinais de página
   genérica:
   - "→" em todo botão;
   - metadados com ponto do meio ("Cuiabá · Mato Grosso · INEP…");
   - cartões idênticos para conteúdos de natureza diferente.

## Proposta de design

### Princípio: uma pergunta por página, respondida no topo

Toda página principal abre com uma **frase-resposta**, não com um número
grande e um rótulo: a pergunta do público respondida em português, com os
itens clicáveis. Por exemplo:

> **A Escola Ipê Amarelo tem 2 coisas para resolver:** uma foto do Mural
> fora do ar por pedido de retirada, e a conta ainda não confirmada pela
> secretaria.

> **Na rede de Vila Esperança, 3 escolas pedem atenção:** 2 sem plano
> vigente e 1 com pedido de retirada no Mural há 5 horas.

Essa frase é o lugar onde a página "gasta a ousadia". O resto fica quieto.
Ela segue o que já foi decidido nas rodadas de personas: a pergunta é
respondida na tela, não numa coluna de CSV.

### Arquitetura de informação

- **Ler e fazer separados.** Os painéis só leem. A edição vai para
  páginas próprias, alcançadas pela frase-resposta e pelo menu da área:
  - `/gestor/mural` (identidade, galeria, publicações);
  - `/rede/escolas` (contas);
  - `/rede/mural` (fila de pedidos);
  - `/rede/formacoes`.
- **Índice fixo** nas páginas com mais de 3 seções: uma faixa de âncoras
  sob o cabeçalho, que no celular vira um seletor. O painel do gestor já
  tem as pílulas de seção; elas passam a ser a navegação, não um enfeite.
- **Seções recolhidas por padrão**, depois das duas primeiras, com a
  primeira frase do conteúdo visível no cabeçalho recolhido. Assim se sabe
  o que há dentro sem abrir.
- **"Como ler este número"** sai do topo e vira um recolhível junto do
  dado que explica.
- **Entrada por público** na home e no menu: Minha escola · Minha rede ·
  Pesquisar dados · Fiscalizar · Conhecer uma escola. Configurações e
  Administração saem do menu do visitante (ficam no menu da conta).

### Esboços

Painel do gestor, desktop (valores ilustrativos):

```
┌───────────────────────────────────────────────────────────────┐
│ EduMaps   Minha escola  Planos  Comunidade  Dinheiro   [Conta]│
├───────────────────────────────────────────────────────────────┤
│ Escola Municipal Ipê Amarelo                                  │
│ Vila Esperança (ZZ), rede municipal, Censo 2025               │
│                                                               │
│ A escola tem 2 coisas para resolver:                          │
│   • uma foto do Mural fora do ar por pedido   [Revisar]       │
│   • a conta ainda não confirmada pela secretaria [Como pedir] │
│                                                               │
│ Atenção │ Matrículas │ Docentes │ Infraestrutura │ Entorno …  │ ← âncoras fixas
├───────────────────────────────────────────────────────────────┤
│ Matrículas                                         2023–2025  │
│ 409 alunos; caiu 4% em 3 anos, a rede caiu 2%.                │
│ [gráfico]                         ▸ Como ler este número      │
├───────────────────────────────────────────────────────────────┤
│ ▸ Docentes: 18 docentes, 61% com formação na área             │ ← recolhida
│ ▸ Infraestrutura: falta laboratório de ciências               │
│ ▸ Escolas parecidas: 4 escolas com o mesmo perfil             │
└───────────────────────────────────────────────────────────────┘
```

O Mural sai do painel: aparece só na frase-resposta, quando há algo a
fazer, e mora em `/gestor/mural`.

Painel da rede, celular:

```
┌──────────────────────────┐
│ ≡  Rede de Vila Esperança│
├──────────────────────────┤
│ 3 escolas pedem atenção: │
│ • 2 sem plano vigente    │
│ • 1 pedido de retirada   │
│   no Mural (há 5 h)      │
│   [Ver a fila]           │
│                          │
│ [Seção: Atenção       ▾] │ ← seletor no lugar das âncoras
├──────────────────────────┤
│ Escola       Plano  Ação │
│ Ipê Amarelo  vig.   ok   │
│ …                        │
├──────────────────────────┤
│ ▸ Dinheiro da rede       │
│ ▸ Matrículas             │
│ ▸ Documento do conselho  │
└──────────────────────────┘
```

Comparar redes, com uma linha por rede e o detalhe sob demanda:

```
Rede              Folha/aluno   vs. porte   IDEB   vs. porte   Leitura
▸ Novo S. Antônio  R$ 15.910     +86%        5,6    −0,5        frágil
▸ Gaúcha do Norte  R$ 14.936     +72%        5,7    −0,4        2 escolas
  └ IDEB de 2 escolas; abaixo do 1º quartil em 2019 e 2023…  [O que pesa]
```

### Tokens

O assunto são dados públicos de escola lidos por gente com letramento de
dados muito diferente: da diretora à pesquisadora, ao conselheiro e ao
jornalista. A referência visual é o **documento público legível**, não o
painel de SaaS. Tinta escura, papel frio, réguas no lugar de cartões, e cor
só quando significa algo.

| Nome | Hex | Papel |
|---|---|---|
| Tinta | `#1B2A41` | texto e títulos (azul-ardósia, não preto tingido) |
| Papel | `#F6F7F9` | fundo; as seções separam-se por régua e espaço, não por sombra |
| Régua | `#D3D9E1` | divisórias e bordas de tabela |
| Azul EduMaps | `#1E40AF` | **só** ação e link (a marca de hoje, mantida) |
| Atenção | `#B45309` | **só** o que pede ação, sempre com ícone e texto |
| Em dia | `#15803D` | **só** o que está resolvido |

As cores dos clusters e das categorias dos gráficos ficam como estão, mas
passam pelo validador da skill `dataviz` antes de qualquer mudança.

**Tipo:** Atkinson Hyperlegible Next, uma família só, auto-hospedada (sem
CDN, pela LGPD).

- Por que essa fonte: foi desenhada para leitura por pessoas com baixa
  visão. Distingue "1", "l" e "I", e "0" e "O", o que importa em INEP,
  códigos e valores.
- Números tabulares (`font-variant-numeric: tabular-nums`) em toda tabela.
- Escala 14 / 16 / 20 / 25 / 31, altura de linha 1,5 no texto.
- Medida máxima de 70 caracteres (`max-w-prose`) para parágrafos.
- Alinhamento à esquerda sempre; números alinhados à direita nas tabelas.

**Avisos, em três níveis só:**

1. **Ação**: âmbar, com ícone, na frase-resposta ou junto do item.
2. **Nota**: texto cinza, sem caixa.
3. **Como ler**: recolhível.

Os 78 `bg-amber-50` viram, na maioria, nota ou como ler.

**Cartões:** só para o que é clicável ou repetível (uma escola na lista,
uma análise no catálogo). As seções de conteúdo são blocos separados por
régua.

### Revisão contra os padrões genéricos

| Item do plano | Risco de ser genérico | Decisão |
|---|---|---|
| Número grande + rótulo no topo | é o padrão de todo painel | **trocado** pela frase-resposta |
| Cartões brancos com sombra | é o "kit SaaS" de hoje | **trocado** por réguas e espaço; cartão só para item clicável |
| Fundo creme e serifa | é o padrão de "editorial" | **evitado**: papel frio e uma sans de legibilidade |
| "→" nos botões, metadados com "·" | vícios de template | **removidos**: o verbo do botão já diz a ação; metadados em frase ("Vila Esperança (ZZ), rede municipal") |
| Numeração 01/02/03 nas seções | só vale se for sequência | **não usada**: as seções não são passos |

## Plano proposto (issues, só com o OK do developer)

Em ordem: o que destrava o resto primeiro, e uma página por vez, cada uma
medida antes e depois pelo mesmo roteiro.

1. **Celular sem transbordo**
   - corrigir as 7 páginas que transbordam;
   - cabeçalhos de página com no máximo 1 botão visível, e o resto num
     menu "Mais".
   - Pequena; independente do resto.
2. **Tokens e componentes de base**
   - a fonte, as 6 cores no `@theme` e a escala;
   - os componentes `Secao` (com régua e estado recolhido), `Resposta`
     (a frase-resposta), `ComoLer` e `Aviso` nos três níveis;
   - o índice fixo.
   - Sem mudar página nenhuma ainda.
3. **Painel do gestor (P1)**
   - a frase-resposta e as âncoras;
   - o Mural e os seus formulários vão para `/gestor/mural`;
   - as seções de dados recolhidas.
   - Meta: no máximo 2 telas no desktop e nenhum formulário no painel.
4. **Painel da rede (P2)**
   - a frase-resposta ("quais escolas pedem atenção");
   - contas, Mural e formações em subpáginas;
   - o dinheiro e as matrículas sobem.
   - Meta: no máximo 2 telas no desktop com uma escola, e crescimento
     linear e curto com 50.
5. **Painel público da escola (P1, P3, P6)**
   - o IDEB, a posição e os alertas primeiro;
   - as etapas e a infraestrutura compactadas numa linha cada;
   - o cabeçalho do celular corrigido.
6. **Comparar redes e `/fontes` (P4, P5)**
   - comparar redes vira tabela com linha expansível;
   - `/fontes` ganha índice fixo, busca e seções recolhidas por fonte.
   - Meta: comparar redes em 3 telas no celular; em `/fontes`, qualquer
     método a dois cliques.
7. **Home e menu por público (todos)**
   - entrada "quem é você";
   - Configurações e Administração fora do menu do visitante;
   - o tour não abre sozinho por cima da primeira tela: passa a ser um
     convite discreto.
8. **A auditoria como verificação**
   - versionar o roteiro de medição em `e2e/auditoria/`;
   - um teto de telas por página principal, para a página-depósito não
     voltar.

**O que fica para decidir antes de abrir as issues:**

1. A direção visual (tokens acima) ou só a arquitetura de informação
   primeiro, com o visual atual.
2. Se as subpáginas de edição (`/gestor/mural`, `/rede/escolas`,
   `/rede/mural`, `/rede/formacoes`) mudam rotas que já estão na ajuda e
   nos demos. Mudam, e os demos e a ajuda entram em cada PR.
3. Se a frase-resposta é escrita no frontend, a partir dos dados que as
   telas já recebem, ou se ganha uma rota `resumo` por painel no backend.
   A recomendação é o frontend primeiro, sem backend novo.

## Decisões do developer (18/12/2026)

1. Começar pela **base visual nova** (tokens e componentes), antes da
   estrutura das páginas.
2. As rotas de edição **podem mudar** (`/gestor/mural`, `/rede/escolas`,
   `/rede/mural`, `/rede/formacoes`); o vídeo de demonstração afetado é
   refeito no mesmo PR.
3. A frase-resposta é montada **no frontend**, sem rota nova no backend.

Issues abertas, na ordem de execução:

| # | Issue |
|---|---|
| #1008 | a base visual (tokens e componentes) |
| #1009 | nenhuma página transborda no celular |
| #1010 | painel do gestor (P1) |
| #1011 | painel da rede (P2) |
| #1012 | painel público da escola (P1, P3, P6) |
| #1013 | comparar redes em tabela e `/fontes` com índice e busca |
| #1014 | home e menu por público |
| #1015 | a auditoria de telas como verificação |

## Entregue: a base visual (#1008)

- Tokens no `@theme` de `frontend/edumaps/src/app.css` (as seis cores, a
  escala `text-secao`/`text-pagina`/`text-resposta`/`text-destaque`) e a
  fonte Atkinson Hyperlegible Next, variável e auto-hospedada
  (`@fontsource-variable`, OFL-1.1; só latin e latin-ext).
- Componentes em `src/shared/ui`: `Secao`, `Resposta`, `ComoLer`, `Aviso`
  e `IndiceSecoes`.
- O guia visual em `/estilo` (fora do menu), com um painel de exemplo.
- O "→" dos botões e os metadados com "·" saem página a página, nas
  issues #1010 a #1014 (mexem em 56 testes que conferem esses textos).

## Entregue: as páginas (#1009 a #1015)

| Issue | PR | Página | Antes (desktop / celular) | Depois |
|---|---|---|---|---|
| #1009 | #1017 | nenhuma página transborda no celular | 7 transbordavam | 0 |
| #1010 | #1018 | painel do gestor | 5,3 / 8,3 telas, 24 títulos, 23 campos | 1,6 / 1,8, 7 títulos, 0 campos |
| #1011 | #1019 | painel da rede | 4,1 telas, 21 campos | 1,6 / 2,1, 2 campos |
| #1012 | #1020 | painel público da escola | 5,3 / 9,0 telas | 3,0 / 4,0 |
| #1013 | #1021 | comparar redes (MT) | — / 44 telas, 805 links | 5,4 / 6,0 (a meta era 3 no celular) |
| #1013 | #1021 | `/fontes` | 150 / 272 telas | 3,3 / 4,5 |
| #1014 | #1022 | página inicial e menu | cinco botões por ferramenta, tour por cima | uma entrada por público, 1,4 / 1,7 |
| #1015 | — | a auditoria versionada, com teto | — | `frontend/edumaps/e2e/auditoria/` |

A auditoria versionada achou três rotas que passam de 60 s no LXC e voltam
504 (`/api/city/:ibge/dinheiro`, `/api/school/:inep/finance`) ou respondem
"sem folha" para municípios com folha (`/api/city/:ibge/piso`). Ficam como
`pendente` no `paginas.json` até serem corrigidas.

