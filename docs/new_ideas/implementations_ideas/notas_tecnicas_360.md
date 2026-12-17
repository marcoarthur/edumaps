# Nota técnica 360: os vídeos de demonstração do Mural (rodada VD, #974, #975, #978)

Ciclo de 2026-12-17, depois da nota 359. Nasceu da proposta do developer de testes E2E que gravam screencasts para o canal do EduMaps no YouTube, avaliada na rodada VD ([`avaliacoes/2026-12-17-demos-em-video.md`](../../personas/publicos/avaliacoes/2026-12-17-demos-em-video.md)).

**Decisões do developer (17/12):**
- adotar o Playwright;
- tirar o "Seguir Murais", que não existe e está fora da v1 da spec;
- narrar com o Kokoro, voz `pf_dora`.

Cada PR foi mergeada com o OK dele, depois de ele assistir aos vídeos.

| PR | Issue | O quê |
|---|---|---|
| #976 | #974 | A base no Playwright e o primeiro demo (`mural-publicar-acao`) |
| #977 | #975 | Mais sete demos do Mural: meta, parceria, consulta, PDDE, página pública, rede e contestação |
| #979 | #978 | A narração sincronizada, com as legendas |

## O que foi construído

- **O primeiro e2e roteirizado do projeto.** Até aqui, o e2e era conduzido por um agente num Chrome real, com o registro à mão (`docs/e2e/`). O Playwright 1.66 roda no contêiner oficial (`mcr.microsoft.com/playwright:v1.66.0-noble`), porque não há `node` no host; o `@playwright/test` no `package.json` é fixo na mesma versão.
- **O ponto de entrada é o host:** `frontend/edumaps/e2e/demo/run.sh [demo]`. Ele:
  1. sobe o backend contra o banco de fixtures do CI (porta 3974);
  2. sobe o Kokoro (porta 8880);
  3. para cada demo, faz o seed da história dele (`backend/script/e2e_demo.pl seed <demo>`) e roda o Playwright no contêiner, com a rede do host;
  4. converte o vídeo para MP4 e mixa a narração (`mixar.py`);
  5. no fim, apaga os dados e derruba o backend e o Kokoro.
  - O build da SPA é feito uma vez por execução, fora do `dist/` do repositório; o `vite preview` faz o proxy para o backend do demo (`EDUMAPS_BACKEND_URL`).
- **A fixture `demo` (`lib/demo.js`).**
  - **Os passos:** `cena`, `ir`, `clicar`, `digitar` e `destacar` esperam o alvo, rolam com suavidade, pintam um anel no alvo (o gravador não mostra o cursor) e mostram o nome da cena num rótulo.
  - **O roteiro:** cada passo vira uma linha do `script.md`, com o tempo pelo relógio do teste: título, descrição, capítulos para o YouTube e notas de edição.
  - **A rede:** a fixture bloqueia toda requisição fora de localhost.
- **Os dados são sempre fictícios:**
  - a escola é a INEP 60974001, prefixo 60, que não é UF nenhuma;
  - o município é Vila Esperança/ZZ, com a gestora, a secretaria, a associação de CNPJ válido, a pesquisa e os repasses;
  - o seed recusa rodar sem `EDUMAPS_FIXTURES=1` e apaga tudo no fim, inclusive a auditoria das contas.
- **A narração (#978): narrar primeiro, gravar depois.**
  - No início de cada passo, a fixture pede a fala do texto ao Kokoro (`lib/fala.js`), e o passo só termina quando a fala acaba.
  - O `mixar.py` põe cada fala no tempo do passo (`adelay`), junta sem dividir o volume (`amix normalize=0`), normaliza (`loudnorm`) e copia o vídeo sem recodificar.
  - Cada demo ganha o `video_narrado.mp4`, o `legendas.srt` e as `falas/`.
  - As falas ficam em cache pelo hash da voz, da velocidade e do texto.

## Decisões de design

- **A fala comanda o ritmo, e não o contrário.** A proposta posicionava o áudio de cada cena no tempo dela. Medido contra os oito demos sem narração, porém, a fala passava do tempo até a próxima ação em cerca de 70% dos passos (70 de 101). Gravar no ritmo da fala garante a sincronia por construção, e o mixador recusa qualquer sobreposição.
- **O Kokoro em contêiner, não pelo Ollama.** O Ollama local (0.34.3) não tem `/v1/audio/speech`: responde 404. O `kokoro-fastapi` tem a mesma API. A imagem é a de CPU porque o Docker do host não tem o runtime da NVIDIA; ela sintetiza cerca de 2,5 vezes mais rápido que a fala.
- **Um seed por demo, com a história dele.** Uma base comum (escola, gestora, plano vigente) e, por demo, só o que a história pede: a parceria, a pesquisa com 9 ou 12 respostas, os repasses, a conta da rede, as publicações prévias. Um demo não depende do anterior.
- **Determinismo medido, não pixel a pixel.** O critério é ter as mesmas cenas, os mesmos passos e as mesmas falas, com a duração dentro de uma margem. Foi atendido: menos de 2% sem narração e menos de 1% com ela.

## Armadilhas encontradas

- **O limite de cadastro por IP.** O cadastro de gestor tem limite por IP (429 depois de muitas execuções). O seed liga `EDUMAPS_AUTH_LIMITE_OFF` só no app do próprio processo; o backend do demo segue com o limite.
- **O idioma do contêiner.** O campo de data do Chromium só sai em dd/mm/aaaa com `LANG=pt_BR` no contêiner. O `locale` do Playwright não basta.
- **O ano do Censo.** O painel do gestor lê o Censo de 2025. O seed usa 2025, o mesmo ano máximo das fixtures, para não mudar o "Censo atual" global.
- **O `node_modules` é do root.** Criado pelos testes em contêiner, ele faz o Playwright rodar como root; no fim, o contêiner devolve a saída ao usuário (`chown`).
- **O seed que falhava calado.** Com o `pipefail`, uma falha no seed saía sem mensagem. Agora o `run.sh` mostra o erro.

## Números

| | Sem narração | Com narração |
|---|---|---|
| Vídeos (oito) | 356 s | 523 s (de 42 s a 89 s cada) |
| Execução completa | 6 min 8 s | 9,5 min de gravação, 11 min no total |
| Variação entre duas execuções | < 2% | < 1%, com as mesmas falas |
| Falas | — | 101, nenhuma sobreposição; de -17,1 a -17,4 LUFS |

O vitest seguiu com 228 arquivos e 1.947 testes, porque o `e2e/` fica fora dele.

Fora dos demos, uma correção apareceu nos vídeos: na prévia do PDDE, "1 ação" passou a sair no singular.

## Em aberto

- **O canal no YouTube e a publicação de cada vídeo:** decisão do developer.
- **A regra "todo fluxo novo ganha demo":** depois de medir o custo de manter os oito por dois ou três ciclos.
- **A pronúncia** de siglas e ordinais ("2º", "PDDE", "FNDE", "CNPJ") precisa de ouvido humano. O caminho é um texto de fala próprio por passo, se preciso.
- **Os demos não rodam no CI:** precisam do Docker do Playwright, do Kokoro e do backend com o banco de fixtures.
