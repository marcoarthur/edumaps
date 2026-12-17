# Avaliação: testes E2E que gravam vídeos de demonstração (rodada VD, 2026-12-17)

**O que se avalia:** a proposta "Testes E2E com gravação de screencast para demonstração de funcionalidades", trazida pelo developer em 17/12, logo depois do fechamento do Mural (épico #962). É uma proposta, não uma funcionalidade entregue. Alguns testes E2E, marcados como "demo", validariam um fluxo e gravariam um vídeo de 1280×720 ou mais, com pausas para edição. Cada um geraria também um `metadata.json` e um roteiro (`script.md`) com os capítulos e os tempos. O destino é o canal do EduMaps no YouTube. A proposta lista nove fluxos: cinco do Mural e quatro de "Seguir Murais".

**Quem avalia:**
- **Tech Lead:** a viabilidade, contra a pilha de testes que existe;
- **Estrategista de negócios:** o canal e o lugar no plano;
- **as seis personas de público:** o vídeo como forma de aprender a usar ou de ler o Mural.

A especialista geoespacial não se aplica: nenhum fluxo é de análise espacial.

**Material:**
- a proposta, colada pelo developer;
- a spec do Mural (`analises/mural-publico-spec.md`, v1.1, com as decisões de 17/12);
- a ficha `funcionalidades/gestor/mural-publico.md` e as ajudas `ajuda/gestor/mural-publico.md`, `ajuda/comunidade/mural-da-escola.md` e `ajuda/rede/mural-das-escolas.md`;
- o runbook e a cobertura do e2e (`docs/e2e/README.md`, `cobertura.md`);
- o `package.json` do frontend e o banco de fixtures do CI (`db/fixtures/ci_db.sh`).

## A proposta contra o que existe

| A proposta supõe | O que existe | Diferença |
|---|---|---|
| "a suíte de testes E2E existente", com o vídeo nativo do framework (`video` do Playwright ou do Cypress) e comandos `npm run e2e:demo` | o e2e é **conduzido por um agente**, num Chrome visível via CDP (`docs/e2e/README.md`), com o registro à mão em `cobertura.md`; o `package.json` só tem o `vitest`; não há Playwright nem Cypress | não há framework para "reaproveitar": a gravação exige **adotar um** (a exceção que a própria proposta prevê em 3.1, com justificativa) |
| nove fluxos "nas especificações em vigor" | o Mural tem cinco deles entregues (#953 a #961) | **Seguir Murais** (seguir, o feed dos seguidos, descobrir por município, silenciar e deixar de seguir) é **fora da v1** pela spec (§8: "perfil público de gestor, seguir, feed social e notificações"). Não há spec, nem tela, nem tabela |
| "publicar uma parceria com OSC" | a parceria do Mural vem da relação institucional com CNPJ válido; o acoplamento com as associações do entorno é do assessor (rodadas OS e OF), não do Mural | o roteiro tem de mostrar a relação institucional; "OSC" no título engana |
| sem rede externa | o mapa usa os tiles de `tile.openstreetmap.org` (`LeafletMap.svelte`) | a tela com mapa precisa de tile local ou de uma cena sem mapa |
| `npm run` no host | não há `node` no host; os testes do frontend rodam no contêiner `node:22-slim` | o Playwright roda na imagem oficial dele (download de cerca de 2 GB, que exige a permissão do developer) ou com os navegadores instalados no contêiner |
| vídeo de qualidade para o YouTube | o vídeo do Playwright sai em WebM a cerca de 25 fps, sem cursor | o host tem `ffmpeg`, que pode converter para MP4; o clique precisa ser **visível** (ver VD-05) |
| dados de seed fixos | o banco de fixtures do CI sobe do zero (`ci_db.sh up`) com escolas e municípios fictícios ou reduzidos; os testes usam INEP de prefixo `60` (não há UF 60) | dá para gravar contra ele: escola e gestora fictícias, sem dado real de nenhuma escola |

## Avaliações

**Tech Lead.** *Viável com escopo cortado.*
- **O ganho:**
  - a gravação vira um e2e de regressão de verdade, scriptado e repetível, que hoje não existe;
  - os cinco fluxos do Mural se gravam contra o banco de fixtures, com a SPA servida pelo build.
- **O custo:**
  - adotar o Playwright (dependência de desenvolvimento, imagem ou navegadores no contêiner, um job novo no CI se for rodar lá);
  - manter os demos quando a tela muda (um seletor quebrado vira vídeo quebrado).
- **O que pede:**
  - **(a)** começar por **um** demo ponta a ponta (publicar uma ação e ver no Mural) e medir a qualidade do vídeo antes de escrever os outros;
  - **(b)** usar o `data-testid` que as telas já têm;
  - **(c)** definir "determinístico" como as mesmas cenas, a mesma ordem e a duração dentro de uma margem (vídeo idêntico pixel a pixel não existe: fontes, antialiasing, relógio);
  - **(d)** não tornar obrigatório "todo fluxo ganha demo" antes de ver o custo de manutenção de três ou quatro.

**Estrategista de negócios.** *Adotaria com ressalvas.*
- **O que vale:** o vídeo curto que mostra o uso real é material comercial barato para o piloto da P2: a secretaria mostra às escolas como publicar, sem treinamento presencial.
- **O que é decisão do developer:**
  - **o canal** no YouTube (criar, quem publica, a marca);
  - **a publicação** de cada vídeo (é conteúdo público em nome do EduMaps).
  - O plano de negócios trata o marketing como histórico até o developer pedir.
- **O que pede:**
  - os demos não podem mostrar dado de uma escola real nem de uma pessoa: escola, município e gestora fictícios;
  - o vídeo diz o que é demonstração.

**P1 — Gestor escolar.** *Adotaria com ressalvas.*
- **O que quer:** aprender a publicar no Mural em menos de 3 minutos, sem ler a ajuda.
- **O que funciona:** a narrativa por cenas (o plano, a prévia, a página pública, o contador) é a mesma ordem da ajuda.
- **Barreiras:**
  - **atrapalha:** sem áudio, ela precisa ver **onde** clicou e ler **o que** a tela diz. O vídeo do Playwright não mostra o cursor, e um clique sem destaque some (VD-05);
  - **atrapalha:** a cena da prévia é a que tira o medo ("o que vai a público"); merece a pausa mais longa e um destaque no que **não** vai, como a ata e o contato (VD-06).

**P2 — Secretaria municipal.** *Adotaria em piloto, com condição.*
- **O que quer:** mandar às diretoras da rede o vídeo de como publicar, e ver, para si, como suspender e ligar o período eleitoral.
- **Barreira, atrapalha (VD-03):** os nove fluxos não têm o lado da rede, que é o dela e foi a condição dela na rodada MP. Pede um demo do quadro "Mural Público das escolas": ver, suspender e retomar, ligar o período eleitoral com as datas sugeridas.
- **Barreira, bloqueia (VD-02):** "descobrir Murais por município" e "seguir" não existem. Um vídeo de algo que o produto não faz no piloto vira promessa, e a promessa a secretaria cobra.

**P3 — Rede privada.** *Não se aplica.* Os fluxos são da escola pública e da rede pública; a P3 usaria o Mural como vitrine, sem tutorial próprio.

**P4 — Academia.** *Não se aplica.* O Mural é autodeclarado, sem exportação; vídeo de uso não muda a pesquisa.

**P5 — Órgãos de controle e conselhos.** *Adotaria com ressalva.*
- **O que quer:** o fluxo "ver o Mural público (sem login)" serve ao conselheiro, para ler o "N de M", o selo de autodeclarado e o demonstrativo do PDDE com o recebido oficial ao lado do gasto declarado.
- **Barreira, atrapalha (VD-07):** a lista não tem o demonstrativo do PDDE, que é o que mais interessa ao controle; e "publicar uma consulta" sem o mínimo de 10 respostas na tela não mostra a regra que protege quem respondeu.

**P6 — Terceiro setor e jornalismo de dados.** *Adotaria com ressalva (a OSC).*
- **O que quer:** a OSC quer ver como contestar uma parceria declarada que não existe.
- **Barreira, detalhe:** a contestação não está entre os nove fluxos. Para o jornalista, não se aplica: o feed do município é fechado e não há exportação.

## Achados

| Código | Gravidade | Achado | Encaminhamento proposto |
|---|---|---|---|
| VD-01 | bloqueia | O projeto não tem framework E2E scriptado; o e2e é conduzido por agente via CDP. "Reaproveitar o vídeo nativo do framework" não tem onde se apoiar | adotar o **Playwright** (o vídeo nativo, o `data-testid`, a imagem oficial), justificado como a exceção de 3.1; o download da imagem ou dos navegadores pede a permissão do developer |
| VD-02 | bloqueia | Quatro dos nove fluxos (seguir, o feed dos seguidos, descobrir por município, silenciar e deixar de seguir) são do "Seguir Murais", que a spec põe fora da v1 e que não existe | tirar do escopo; se o developer quiser o Seguir Murais, ele passa antes por spec, rodada e épico próprios |
| VD-03 | atrapalha | Falta o lado da rede: ver, suspender e retomar, ligar o período eleitoral (#961), a condição da P2 | um demo da rede |
| VD-04 | atrapalha | A tela com mapa busca tiles no OpenStreetMap; o requisito é sem rede externa | demos sem mapa, ou um tile local servido no teste |
| VD-05 | atrapalha | O vídeo nativo não mostra o cursor; sem áudio, o espectador não vê onde se clicou | um destaque visual do alvo antes de cada clique (um anel injetado por CSS no teste), e o texto da cena num rótulo na tela |
| VD-06 | atrapalha | A prévia é a cena que tira o medo da P1 (o que vai e o que nunca vai) | a pausa mais longa e o destaque no "nunca vai" (ata, contato, resposta livre) |
| VD-07 | atrapalha | Faltam o demonstrativo do PDDE e a regra das 10 respostas na consulta, o que interessa ao controle | incluir o demo do PDDE e mostrar a consulta bloqueada com 9 respostas e liberada com 10 |
| VD-08 | detalhe | "Parceria com OSC" no título: o Mural publica a relação institucional com CNPJ válido | título "parceria com CNPJ"; a OSC aparece só se a entidade for uma |
| VD-09 | detalhe | "Determinístico, vídeos equivalentes": idêntico pixel a pixel não existe | definir como as mesmas cenas, a mesma ordem e a duração dentro de uma margem (±10%) |
| VD-10 | detalhe | A contestação da parceria (MP-07) não está entre os fluxos | um demo curto, pela OSC (P6) |
| — | decisão do developer | O canal no YouTube e a publicação de cada vídeo | fica com o developer; o EduMaps só gera o vídeo bruto e o roteiro |

## Leitura da curadoria

- **A proposta tem dois produtos misturados:**
  - um **e2e scriptado** de verdade (o que hoje falta: a cobertura é feita à mão pelo agente);
  - **o material de demonstração.**
  - O primeiro justifica o Playwright mesmo sem o canal; o segundo depende das decisões do developer sobre o canal.
- **O escopo que cabe hoje:**
  - os cinco fluxos do Mural da proposta, com a ação e a meta juntas num demo;
  - o lado da rede (VD-03), o PDDE (VD-07) e a contestação (VD-10).
  - São seis ou sete demos, todos sobre o que existe.
- **O "Seguir Murais" não entra** sem spec: seria vídeo de funcionalidade inexistente.
- **A regra "todo fluxo novo ganha demo"** pede uma medida antes: o custo de manter três ou quatro demos ao longo de dois ou três ciclos.

## Encaminhamento proposto (as issues só com o OK do developer)

1. **Issue A, a base:**
   - o Playwright no contêiner, a configuração de vídeo (1280×720 ou 1920×1080, viewport fixo), o destaque do clique e o rótulo da cena;
   - o gerador do `metadata.json` e do `script.md` (os capítulos pelo relógio do teste);
   - `e2e:demo` e `e2e:demo:clean`, o `.gitignore` e o `e2e/demo/README.md`;
   - **um** demo ponta a ponta: publicar uma ação e vê-la no Mural.
   - Aceite: o vídeo assistido pelo developer.
2. **Issue B, os demos do Mural**, depois do aceite da A: a meta, a parceria com CNPJ, a consulta (9 e 10 respostas), o PDDE, a página pública sem login, a rede e a contestação.
3. **Fora:** o Seguir Murais (sem spec), o canal e a publicação (decisão do developer).

## Decisões do developer (17/12)

"Pode adotar o Playwright, tirar o Seguir Murais e abrir as issues":
- o Playwright é adotado (VD-01), com o download da imagem ou dos navegadores;
- o "Seguir Murais" sai do escopo (VD-02);
- issues abertas: **#974** (a base e o primeiro demo, `mural-publicar-acao`) e **#975** (os sete demos do Mural, com a rede, o PDDE e a contestação), na ordem: a #975 só depois do aceite da #974;
- a regra "todo fluxo novo ganha demo" não foi decidida: fica, como proposto, para depois de medir o custo de três ou quatro demos.

**O canal (17/12, depois do ciclo dos vídeos):** "o canal ainda fica pro futuro". Ele exige planejamento cuidadoso e uma boa quantidade de material: **vídeos cobrindo 95% das funcionalidades** antes de abrir. Hoje são 8 vídeos, todos do Mural, e o catálogo tem 51 funcionalidades.

## Decisões pedidas ao developer (respondidas acima)

1. Adotar o Playwright como framework E2E scriptado (VD-01), com o download da imagem ou dos navegadores (cerca de 2 GB)?
2. Tirar o "Seguir Murais" do escopo dos demos (VD-02)? Ou abrir antes uma spec para ele?
3. O escopo de seis ou sete demos do Mural, com a rede, o PDDE e a contestação (VD-03, VD-07, VD-10)?
4. A regra "todo fluxo novo ganha demo": agora, ou depois de medir o custo de três ou quatro demos?
