# Vídeos de demonstração (testes E2E que gravam)

Alguns testes E2E do EduMaps também **gravam um vídeo** do fluxo, para virar tutorial depois de editado (#974, rodada VD em `docs/personas/publicos/avaliacoes/2026-12-17-demos-em-video.md`). Cada demo:

1. **valida o fluxo** como qualquer e2e: se a tela mudar e o fluxo quebrar, o demo falha;
2. **grava o vídeo bruto**: 1280×720, 25 fps, viewport fixo, com pausas para o corte;
3. **gera o roteiro**: um `metadata.json` e um `script.md` com os capítulos marcados pelo relógio do teste;
4. **narra** (#978): voz sintética em português, sincronizada passo a passo, com as legendas.

Os demos não substituem a cobertura e2e de `docs/e2e/`. O canal no YouTube e a publicação de cada vídeo são decisão do developer.

## Por que o Playwright

Antes dos demos, o projeto não tinha framework E2E roteirizado: o e2e era conduzido por um agente num Chrome real (`docs/e2e/README.md`). O Playwright entrou pela decisão do developer de 17/12 (VD-01), por quatro razões:

- grava o vídeo sem ferramenta extra;
- espera o elemento ficar pronto antes de agir (nada de `sleep`);
- usa os `data-testid` que as telas já têm;
- tem imagem oficial em contêiner, o que importa porque não há `node` no host.

A versão do `@playwright/test` no `package.json` é fixa e igual à tag da imagem (`v1.66.0-noble`): as duas sobem juntas.

## Como rodar

No host, da raiz do repositório:

```bash
frontend/edumaps/e2e/demo/run.sh                       # todos os demos
frontend/edumaps/e2e/demo/run.sh mural-publicar-acao   # um demo
frontend/edumaps/e2e/demo/run.sh clean                 # apaga os artefatos
```

No `ubaxala`, o Perl é o do perlbrew:
`export EDUMAPS_PERL=$HOME/perl5/perlbrew/perls/perl-5.44.0/bin/perl`.

O `run.sh` faz, nesta ordem:

1. confere o **banco de fixtures do CI** na porta 55432 (`EDUMAPS_CI_PORT`) e o sobe com `db/fixtures/ci_db.sh up` se precisar;
2. sobe o backend contra ele, na porta 3974 (`DEMO_BACKEND_PORT`);
3. para cada demo, cria os dados fictícios da história dele com `backend/script/e2e_demo.pl seed <demo>`, que recusa rodar fora do banco de fixtures;
4. e roda `npm run e2e:demo -- <demo>` no contêiner do Playwright, com a rede do host e o idioma `pt_BR` (sem ele, o campo de data mostra mm/dd/aaaa). O `vite preview` faz o proxy de `/api` e `/mural` para o backend do passo 2;
5. converte o vídeo para MP4 (H.264) e mixa a narração com o `ffmpeg` do host; no fim, apaga os dados e derruba o backend e o Kokoro.

Os comandos do `package.json` (`e2e:demo`, `e2e:demo -- <nome>` e `e2e:demo:clean`) rodam dentro do contêiner; quem prepara o banco, o backend e o seed é o `run.sh`.

Variáveis:

| Variável | Padrão | O que muda |
|---|---|---|
| `DEMO_RES` | `1280x720` | a resolução do viewport e do vídeo (ex.: `1920x1080`) |
| `DEMO_PAUSA` | `1000` | a pausa base entre os passos, em ms |
| `DEMO_IMAGEM` | `mcr.microsoft.com/playwright:v1.66.0-noble` | a imagem do Playwright |
| `DEMO_ANALYTICS_URL` | `http://127.0.0.1:8000` | o serviço R dos demos `@analytics` |
| `DEMO_OLLAMA_MODEL` / `DEMO_OLLAMA_URL` | `qwen3.5:9b` / `http://host.docker.internal:11434` | o modelo local que redige os relatórios dos demos `@analytics` |

**Demos `@analytics`** (#1092): o título do teste com `@analytics` faz o
`run.sh` exigir o serviço R (o `analytic` do Docker local, que lê a base
dele), passar `ANALYTICS_URL` e um timeout de 300 s ao backend e subir um
worker da fila `analytics`. O R lê a base do Docker local, não o banco de
fixtures. Por isso o seed desses demos usa **municípios reais** (dados públicos)
que também estejam no banco de fixtures. A redação vai ao Ollama local, nunca a
um LLM externo. O cache dos relatórios fica no banco de fixtures, então a
segunda gravação já não espera o R.

Cada demo leva de 30 s a 1 min, mais cerca de 10 s de contêiner; o build da SPA é feito uma vez, no primeiro (em `e2e-demo-output/.dist`).

## Os artefatos

Em `frontend/edumaps/e2e-demo-output/<demo>/`, fora do git:

| Arquivo | O que é |
|---|---|
| `video.webm` | o vídeo bruto, do gravador do Playwright (VP9) |
| `video.mp4` | o mesmo vídeo em H.264, para o editor |
| `metadata.json` | nome, título (até 80 caracteres), descrição (até 300), públicos, duração, data, versão (SHA do git; `-sujo` se havia mudança não commitada), resolução, as cenas e os passos com o tempo |
| `script.md` | o roteiro: título e descrição sugeridos, os capítulos para a descrição do YouTube, as ações de cada cena em linguagem natural e as notas de edição |

**Na edição:**

- os capítulos do `script.md` dizem onde cada cena começa, sem assistir ao vídeo todo;
- as pausas existem para o corte: dá para acelerar sem perder o clique;
- o anel laranja marca o alvo de cada clique, e o rótulo no canto inferior esquerdo, a cena;
- o vídeo diz, na abertura ou na descrição, que é uma demonstração com dados fictícios.

## A narração (#978)

Os demos saem também **narrados**, com voz sintética em português do Brasil: o Kokoro-82M (licença Apache-2.0), voz `pf_dora`, servido pelo `kokoro-fastapi` num contêiner local (`ghcr.io/remsky/kokoro-fastapi-cpu`). O `run.sh` sobe o contêiner na porta 8880 e o derruba no fim; a narração não usa rede externa.

**Narrar primeiro, gravar depois.** A fala não cabia no ritmo de pausas fixas: em cerca de 70% dos passos, o texto levava mais tempo para ser falado do que o passo durava. Por isso a fala comanda o ritmo:

1. no início de cada passo (`ir`, `clicar`, `digitar`, `destacar`), a fixture pede a fala do texto ao Kokoro, em paralelo com a rolagem e o anel;
2. a fala começa quando o passo é marcado (o anel aparece, ou a página carrega), e o passo só termina quando ela acaba, com uma folga de 250 ms e um respiro proporcional à pausa do passo;
3. no fim, o `mixar.py` põe cada fala no tempo do seu passo (`adelay`), junta sem dividir o volume (`amix normalize=0`), normaliza o volume (`loudnorm`, cerca de -17 LUFS) e grava o `video_narrado.mp4` copiando o vídeo do `video.mp4`.

A sincronia sai certa por construção: nenhuma fala invade a seguinte. O `metadata.json` registra as sobreposições, e o `mixar.py` recusa mixar se houver alguma.

| Arquivo | O que é |
|---|---|
| `video_narrado.mp4` | o vídeo com a narração (H.264 e AAC) |
| `legendas.srt` | as legendas, com os mesmos tempos e textos: para o YouTube e para a acessibilidade |
| `falas/NN.wav` | cada fala solta, na ordem, para a edição |

O texto da fala é o texto do passo, sem aspas nem símbolos. A fala de um texto vai para um cache (`e2e-demo-output/.falas/`, pelo hash da voz, da velocidade e do texto): mudar um texto só sintetiza aquele.

| Variável | Padrão | O que muda |
|---|---|---|
| `DEMO_NARRACAO` | `1` | `0` grava sem narração, no ritmo de pausas fixas |
| `DEMO_VOZ` | `pf_dora` | a voz (`pm_alex` e `pm_santa` são as outras do português do Brasil) |
| `DEMO_VELOCIDADE` | `1` | a velocidade da fala |
| `DEMO_TTS_PORTA` | `8880` | a porta do Kokoro (se já houver um nela, o `run.sh` o usa) |

**Na edição:** corte ou acelere entre as falas, nunca no meio de uma. Diga na descrição do vídeo que a narração é sintética.

## Os dados

São sempre fictícios: a escola, o município e a gestora são inventados. O INEP usa o prefixo `60`, porque não há UF 60. O seed fica em `backend/script/e2e_demo.pl`, é recriado a cada execução e é apagado no fim.

O demo bloqueia toda requisição fora de `127.0.0.1`/`localhost`. Se a página tentar a rede externa, o host aparece em `rede_externa_bloqueada` no `metadata.json`.

**O mapa de fundo (#1064).** Os pedidos de tile ao OpenStreetMap não saem: a fixture responde a cada um com um SVG desenhado na hora (`lib/tiles.js`), um bairro fictício com quadras, avenidas, praças e um córrego, nas cores do mapa padrão. Nenhum tile é baixado (a política de uso dos tiles do OSM proíbe baixar em massa) e nenhum lugar real aparece. O `metadata.json` diz `mapa_de_fundo` com quantos tiles foram desenhados; o vídeo diz, numa nota, que o fundo é ilustrativo. A atribuição do OpenStreetMap no canto do mapa é a da tela e fica. Teste: `node --test e2e/demo/lib/tiles.test.mjs`.

**Determinismo.** Duas execuções seguidas dão as mesmas cenas, na mesma ordem, e a duração dentro de ±10%. Na primeira medição, as duas deram 53,6 s. O vídeo não é idêntico pixel a pixel: a fonte e as datas de "publicado em" variam.

## Como escrever um demo

Um arquivo por fluxo, `e2e/demo/<funcionalidade>-<fluxo>.spec.js`, em kebab-case. O nome do arquivo é o nome da pasta de saída. O teste usa a fixture `demo` de `lib/demo.js`:

```js
import { test, expect } from "./lib/demo.js";

test("mural-publicar-meta @demo", async ({ demo, page }) => {
  demo.meta({ titulo: "…", descricao: "…", funcionalidade: "…", publicos: ["gestor"] });

  // Cena 1 — Contexto
  await demo.cena("O painel da escola", "legenda curta");
  await demo.ir("/gestor/painel?inep=" + demo.seed.inep, "A diretora abre o painel.");
  await demo.destacar(page.getByTestId("mural-contador"), "O que o espectador deve ler.");
  demo.nota("Observação para quem edita.");

  // Cena 2 — A ação principal
  await demo.cena("…");
  await demo.clicar(page.getByRole("button", { name: "…" }), "O que a pessoa fez, em português.");
  await expect(page.getByText("…")).toBeVisible();   // o demo também valida
});
```

- **`cena(título, legenda)`:** abre uma cena, marca o tempo dela e mostra o rótulo na tela.
- **`ir`, `clicar`, `digitar` e `destacar`:** esperam o alvo, rolam com suavidade, pintam o anel e pausam. O texto vira uma linha do roteiro.
- **`nota(texto)`:** uma observação de edição.
- **`pausa(fator)`:** uma pausa a mais, em múltiplos de `DEMO_PAUSA`.

Ritmo: a pausa mais longa vai na cena que o público precisa ler. A narrativa segue a pessoa (a diretora, a secretaria), não a tela. Escreva as ações como quem conta: "Ela abre o plano de gestão", nunca "clica no seletor X".

Se o demo precisa de dados que o seed não cria, eles entram no `e2e_demo.pl`, sempre fictícios, e a saída JSON do seed os devolve ao teste.

## A cobertura (#1135)

O canal do YouTube só abre com demos de **95% das funcionalidades** (decisão
de 2026-12-17). A régua é a ficha, não o número de vídeos:

- o `funcionalidade` do `demo.meta` é o **título de uma ficha** de
  `docs/funcionalidades/`, ou "Título: o recorte" quando o demo mostra uma parte
  dela (ex.: "Visão da rede (secretaria): as contas das escolas");
- `backend/t/06-tools/demo_funcionalidade.t` **falha** quando o nome não bate
  com nenhuma ficha e diz a cobertura (fichas ativas e parciais com ao menos um
  demo). Para a lista das que faltam:
  `DEMO_COBERTURA_LISTA=1 prove -lv t/06-tools/demo_funcionalidade.t` (de `backend/`);
- o demo **não inventa dado sobre lugar real** (D-DM-2): a comparação das redes
  e o mapa da UF esperam a folha e a malha reais de uma UF no banco de fixtures.
  Com escola real do banco de fixtures, o que depende do total do município
  (as posições) é do recorte, e o vídeo diz isso numa nota.

Em 2026-12-30: 21 de 58 (36%); com a rotina da escola (#1153), 24 de 58 (41%); com o plano e o inventário (#1155), 26 de 58 (45%); com os contatos (#1158), 27 de 58 (47%); com os documentos (#1161), 28 de 58 (48%); com a resposta de pesquisa (#1163), 29 de 58 (50%); com o assessor (#1169), 30 de 58 (52%). Em 2027-01-01, com as pesquisas da escola (#1171), 31 de 58 (53%); com as listas e o cartaz do QR (#1175), 32 de 58 (55%); com o cadastro da diretora (#1177), 33 de 58 (57%); com a área de influência (#1179), 34 de 58 (59%); com os envios às listas (#1181), 35 de 58 (60%); com a página inicial e o nome do demo da trilha de formação corrigido (#1183), 37 de 58 (64%).

## O que está pronto

| Demo | Fluxo | Para quem |
|---|---|---|
| `mural-publicar-acao` | a diretora publica uma ação do plano e a vê na página pública (#974) | gestor |
| `mural-publicar-meta` | uma meta do plano, com a medição | gestor |
| `mural-publicar-parceria` | a parceria com CNPJ válido e a base legal; o contato do responsável nunca vai | gestor, terceiro setor |
| `formacao-gestao` | a diretora acha onde fazer a formação em gestão; a secretaria cadastra a formação da rede e indica um curso nacional (#993, #1003) | gestor, secretaria |
| `gestao-censo` | a diretora lê o que o Censo registrou sobre a gestão da escola, ao lado da rede e da UF (#992) | gestor, secretaria |
| `relacoes-associacoes` | a diretora procura as associações perto da escola, registra uma nas relações e publica a parceria no Mural (#989) | gestor, terceiro setor |
| `mural-publicar-consulta` | com 9 respostas não publica; uma família responde pelo link; com 10, publica o agregado | gestor, conselho |
| `mural-publicar-pdde` | o demonstrativo: o recebido oficial do FNDE, o gasto declarado e o saldo | gestor, conselho, controle |
| `escola-pdde-ano-aberto` | o PDDE da escola no ano que não acabou: "até <mês>", os meses não carregados com ponto, a comparação e o por aluno só com anos completos (#1077) | gestor |
| `escola-fora-de-funcionamento` | a escola paralisada: a sugestão do nome diz a situação no Censo, e o perfil mostra a situação, o último Censo em atividade e o último IDEB, em vez de "Escola não encontrada" (#1081) | controle, academia, terceiro setor |
| `mural-pagina-publica` | a página sem login: o aviso, o "N de M", o filtro, o PDDE, a pesquisa e o selo | família, conselho |
| `mural-rede` | a frase do alto do painel da rede aponta a fila (#1011); a secretaria decide a fila das fotos (mantém a revisada e abre as fotos da escola, #985), suspende e retoma o Mural de uma escola, liga o período eleitoral e mostra as retiradas ao conselho (#1004) | secretaria |
| `mural-contestar-parceria` | alguém contesta a parceria, a diretora responde pelo painel e a resposta aparece | terceiro setor, gestor |
| `mural-identidade` | a diretora põe a foto da escola (um desenho fictício, sem pessoas) e os links das redes; alguém pede a retirada da foto, que sai do ar; a diretora lê o motivo e repõe (#980); um pedido novo sobre a foto revisada vai à fila, a frase do alto do painel avisa (#1010) e ela mantém (#984) | gestor, família, secretaria |
| `mural-galeria` | a diretora põe duas imagens (desenhos fictícios, sem pessoas): uma ligada à ação do plano, que aparece nela com a data, e outra na galeria da página; muda a ordem (#981); o texto que cita o prefeito é recusado, e a galeria tem o selo e a data informada pela escola (#986) | gestor, família, conselho |
| `rede-documento-conselho` | a secretaria monta o documento para o conselho: o ano de referência; sem dado do ano, o dinheiro mostra o último ano e o cabeçalho avisa; em 2024, os repasses, a execução e o PDDE seguem o ano (#1050, #1056, #1060) O ano corrente diz até que mês vão os repasses (#1067). | secretaria, conselho |
| `rede-convite-escolas` | o painel da rede avisa do convite vencido; a secretaria reenvia o link e convida várias escolas colando a planilha, com a prévia por linha (#1042, #1048, #1054). O e-mail da plataforma é fictício e nada sai | secretaria |
| `rede-pedidos` | a secretaria pede uma confirmação às escolas, com o motivo e o prazo; a diretora vê no calendário e responde; a secretaria vê a resposta e os prazos no calendário da rede (#1029, #1031) | secretaria, gestor |
| `escola-busca` | a busca de escolas pelo nome, sem login, com uma escola real do banco de fixtures (#1135) | comunidade, gestor, pesquisa, imprensa |
| `escola-painel` | o painel público da escola, sem login; as posições no município são do recorte do banco de fixtures, e o vídeo diz isso (#1135) | comunidade, gestor, pesquisa, imprensa |
| `base-roteiro` | a ajuda guiada da base de análise, sem login (#1145) | pesquisa |
| `historico-busca-dia` | o histórico do Assistente: quantas casam, "Mostrar mais" e a busca dentro do dia (#1147) | gestor, pesquisa |
| `rede-roteiro` | a ajuda guiada do painel da rede, aberta pelo "?" do menu (#1131) | secretaria |
| `historico-continuar` | a busca do histórico sem acento e pelo título, e a conversa salva aberta no Assistente para continuar (#1128, #1129) | gestor |
| `analises-busca` | na página Análises, a busca pela pergunta acha a seção certa dentro de uma análise, e o link abre a seção recolhida (#1126) | pesquisa, secretaria, controle, imprensa |
| `rede-equipe` | a secretaria acha pelo nome onde a pessoa está na folha da rede e vê a equipe de cada escola; a diretora vê a equipe da escola por função e vínculo e quem está também em outra escola (#1116) | secretaria, gestor |
| `rede-acumulo` | a secretaria confere quem da folha da rede tem a carga somada acima de 60 h ou está na folha de outro município; a mesma pessoa em duas linhas conta uma vez; em público, só as contagens (#1117) | secretaria |
| `rede-conferencia-censo` | a secretaria vê as escolas com mudança forte no Censo de 2024 para 2025 (matrícula, etapa que zerou, internet); a diretora confere a folha da escola antes do Educacenso (#1030) | secretaria, gestor |
| `autoavaliacao-indique` | a diretora registra a autoavaliação do ano pelo Indique (as cores, o problema encaminhado à secretaria e a prioridade) e conclui; o painel mostra as cores ano a ano; a secretaria vê o retrato da rede, sem nome de escola, e os problemas encaminhados (#1033, #1046) | gestor, secretaria, conselho |
| `rede-canais` | o WhatsApp da rede: a conta da Meta (o token não volta à tela), os modelos aprovados, o gasto por mês e por escola; a escola escreve o envio pelo modelo e vê a prévia (#1032). Só telas: a conta é fictícia, o vídeo não testa a conexão e nada é enviado. O envio pelo Telegram (#1037) fica fora: depende do bot da plataforma | secretaria, gestor |
| `escola-entorno` | a diretora vê os equipamentos em volta da escola, no mapa e por categoria, e o aviso da confiabilidade do mapa (pouca via mapeada) (#1028, #1040). O entorno do seed já foi buscado: o vídeo não consulta o serviço de mapas, e o mapa de fundo é ilustrativo (#1064) | gestor |
| `gestor-pesquisas` | a diretora vê na lista quantos responderam, lê no resultado o período das respostas e encerra a pesquisa; o link diz que ela foi encerrada e o resultado fica (#1171) | gestor, comunidade |
| `gestor-listas` | a diretora cria a lista da reunião de pais, gera o QR com prazo e limite, abre o cartaz para imprimir; uma mãe (fictícia) se inscreve pelo link e aparece na lista, com o prazo e as vagas na linha (#1175). O vídeo não imprime | gestor, comunidade, terceiro setor |
| `gestor-acesso` | a diretora procura a escola pelo nome no cadastro (com o município, a UF e a rede), confere qual é, cria a conta e entra no painel; a tela avisa que a secretaria confirma a conta quando a rede usa o EduMaps (#1177) | gestor, secretaria |
| `gestor-influencia` | a diretora vê quem mora em volta da escola (Censo 2022): a população, a renda do responsável, o analfabetismo e o saneamento a até 500 m, 1 km e 2 km, com o aviso do sigilo, e os três círculos no mapa (#1179) | gestor, secretaria |
| `gestor-envios` | a diretora lê numa frase a quantas famílias o aviso chegou e quantas falharam, vê quem falhou, e compõe um aviso novo até a prévia, sem disparar (#1181) | gestor |
| `pagina-inicial` | a página inicial por público: a família procura a escola pelo nome ali mesmo e abre o painel público; criar a conta da escola, a conta da rede e onde as redes mais precisam (#1183) | comunidade, gestor, secretaria, controle, pesquisa |

Sem narração, os oito rodam em cerca de 6 minutos (#975). Com a narração (#978), os vídeos ficam cerca de 1,5 vez mais longos (523 s no total, de 42 s a 89 s cada) e a execução completa leva cerca de 11 minutos: 9,5 de gravação, mais a conversão e a mixagem. A primeira execução também sintetiza as falas (cerca de 2,5 vezes mais rápido que a fala), e as seguintes as leem do cache. O seed de cada um fica em `backend/script/e2e_demo.pl seed <demo>`. O "Seguir Murais" está fora: não existe e fica fora da v1 da spec (VD-02).
