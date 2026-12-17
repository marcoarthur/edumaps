# Vídeos de demonstração (testes E2E que gravam)

Alguns testes E2E do EduMaps também **gravam um vídeo** do fluxo, para virar tutorial depois de editado (#974, rodada VD em `docs/personas/publicos/avaliacoes/2026-12-17-demos-em-video.md`). Cada demo:

1. **valida o fluxo** como qualquer e2e: se a tela mudar e o fluxo quebrar, o demo falha;
2. **grava o vídeo bruto**: 1280×720, 25 fps, viewport fixo, com pausas para o corte;
3. **gera o roteiro**: um `metadata.json` e um `script.md` com os capítulos marcados pelo relógio do teste.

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
5. converte o vídeo para MP4 (H.264) com o `ffmpeg` do host, apaga os dados e derruba o backend.

Os comandos do `package.json` (`e2e:demo`, `e2e:demo -- <nome>` e `e2e:demo:clean`) rodam dentro do contêiner; quem prepara o banco, o backend e o seed é o `run.sh`.

Variáveis:

| Variável | Padrão | O que muda |
|---|---|---|
| `DEMO_RES` | `1280x720` | a resolução do viewport e do vídeo (ex.: `1920x1080`) |
| `DEMO_PAUSA` | `1000` | a pausa base entre os passos, em ms |
| `DEMO_IMAGEM` | `mcr.microsoft.com/playwright:v1.66.0-noble` | a imagem do Playwright |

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

## Os dados

São sempre fictícios: a escola, o município e a gestora são inventados. O INEP usa o prefixo `60`, porque não há UF 60. O seed fica em `backend/script/e2e_demo.pl`, é recriado a cada execução e é apagado no fim.

O demo bloqueia toda requisição fora de `127.0.0.1`/`localhost`. Se a página tentar a rede externa, o host aparece em `rede_externa_bloqueada` no `metadata.json`.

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

## O que está pronto

| Demo | Fluxo | Para quem |
|---|---|---|
| `mural-publicar-acao` | a diretora publica uma ação do plano e a vê na página pública (#974) | gestor |
| `mural-publicar-meta` | uma meta do plano, com a medição | gestor |
| `mural-publicar-parceria` | a parceria com CNPJ válido e a base legal; o contato do responsável nunca vai | gestor, terceiro setor |
| `mural-publicar-consulta` | com 9 respostas não publica; uma família responde pelo link; com 10, publica o agregado | gestor, conselho |
| `mural-publicar-pdde` | o demonstrativo: o recebido oficial do FNDE, o gasto declarado e o saldo | gestor, conselho, controle |
| `mural-pagina-publica` | a página sem login: o aviso, o "N de M", o filtro, o PDDE, a pesquisa e o selo | família, conselho |
| `mural-rede` | a secretaria suspende e retoma o Mural de uma escola e liga o período eleitoral | secretaria |
| `mural-contestar-parceria` | alguém contesta a parceria, a diretora responde pelo painel e a resposta aparece | terceiro setor, gestor |

Os oito rodam em cerca de 6 minutos (#975). O seed de cada um fica em `backend/script/e2e_demo.pl seed <demo>`. O "Seguir Murais" está fora: não existe e fica fora da v1 da spec (VD-02).
