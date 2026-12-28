#!/usr/bin/env bash
# e2e/demo/run.sh — roda os vídeos de demonstração (#974) no host.
#
#   frontend/edumaps/e2e/demo/run.sh [<demo>]   # todos, ou um (ex.: mural-publicar-acao)
#   frontend/edumaps/e2e/demo/run.sh clean      # apaga os artefatos gerados
#
# O que faz, nesta ordem:
#   1. confere o banco de fixtures do CI (db/fixtures/ci_db.sh up, se preciso);
#   2. sobe o backend contra ele, numa porta própria (DEMO_BACKEND_PORT), e o
#      Kokoro, a voz da narração (#978; DEMO_NARRACAO=0 desliga);
#   3. para cada demo, cria os dados fictícios (backend/script/e2e_demo.pl seed <demo>)
#   4. e roda `npm run e2e:demo` no contêiner oficial do Playwright, com a rede
#      do host (o preview do vite faz o proxy para o backend do passo 2);
#   5. converte o vídeo para MP4 e mixa a narração (mixar.py), com o ffmpeg do
#      host; no fim, apaga os dados e derruba o backend e o Kokoro.
# Nunca aponta para o banco do produto: o seed recusa rodar sem
# EDUMAPS_FIXTURES=1.
set -euo pipefail

AQUI=$(cd "$(dirname "$0")" && pwd)
FRONT=$(cd "$AQUI/../.." && pwd)
RAIZ=$(cd "$FRONT/../.." && pwd)
SAIDA="$FRONT/e2e-demo-output"
IMAGEM=${DEMO_IMAGEM:-mcr.microsoft.com/playwright:v1.66.0-noble}
PORTA_DB=${EDUMAPS_CI_PORT:-55432}
PORTA_BACK=${DEMO_BACKEND_PORT:-3974}
PERL=${EDUMAPS_PERL:-perl}
# Narração (#978): o Kokoro em contêiner, só na máquina (DEMO_NARRACAO=0 desliga).
NARRACAO=${DEMO_NARRACAO:-1}
KOKORO=${DEMO_KOKORO_IMAGEM:-ghcr.io/remsky/kokoro-fastapi-cpu:latest}
PORTA_TTS=${DEMO_TTS_PORTA:-8880}
DOCKER=(docker)
docker info >/dev/null 2>&1 || DOCKER=(sg docker -c)

dk() { if [ "${DOCKER[0]}" = sg ]; then sg docker -c "docker $(printf '%q ' "$@")"; else docker "$@"; fi; }

if [ "${1:-}" = clean ]; then
  find "$SAIDA" -mindepth 1 -maxdepth 1 ! -name README.md -exec rm -rf {} +
  echo "[demo] artefatos apagados em $SAIDA"
  exit 0
fi
FILTRO=${1:-}
# #1092: demos com @analytics (relatórios) precisam do serviço R e de um
# worker da fila analytics. O R é o do Docker local (DEMO_ANALYTICS_URL), que
# lê a base dele: o seed desses demos usa municípios reais (dados públicos).
if [ -n "$FILTRO" ]; then SPECS=("$AQUI/$FILTRO.spec.js"); else SPECS=("$AQUI"/*.spec.js); fi
PRECISA_R=
grep -lq "@analytics" "${SPECS[@]}" 2>/dev/null && PRECISA_R=1

backend_env=(env -u PERL5LIB EDUMAPS_CONF=./t/ci/edu_maps.conf EDUMAPS_DB_HOST=127.0.0.1
  EDUMAPS_DB_PORT="$PORTA_DB" EDUMAPS_DB_NAME=edumaps_ci EDUMAPS_DB_USER=ci EDUMAPS_DB_PASS=ci
  EDUMAPS_FIXTURES=1)
if [ -n "$PRECISA_R" ]; then
  ANALYTICS=${DEMO_ANALYTICS_URL:-http://127.0.0.1:8000}
  curl -sf -m 5 "$ANALYTICS/health" >/dev/null || { echo "[demo] o serviço analítico não responde em $ANALYTICS"; exit 1; }
  backend_env+=(ANALYTICS_URL="$ANALYTICS" ANALYTICS_TIMEOUT=300)   # a EDA com o Ollama leva ~1 min
fi

# 1. o banco de fixtures
if ! (exec 3<>/dev/tcp/127.0.0.1/"$PORTA_DB") 2>/dev/null; then
  echo "[demo] subindo o banco de fixtures na porta $PORTA_DB"
  (cd "$RAIZ" && EDUMAPS_CI_PORT=$PORTA_DB db/fixtures/ci_db.sh up)
fi

mkdir -p "$SAIDA"
cd "$RAIZ/backend"
BACK_PID=
WORKER_PID=
TTS_NOSSO=
limpar() {
  [ -n "$TTS_NOSSO" ] && dk stop edumaps-demo-kokoro >/dev/null 2>&1 || true
  "${backend_env[@]}" "$PERL" -Ilib script/e2e_demo.pl limpar >/dev/null 2>&1 || echo "[demo] aviso: o limpar do seed falhou"
  rm -f "$SAIDA/.seed.json"
  [ -n "$BACK_PID" ] && kill "$BACK_PID" 2>/dev/null || true
  [ -n "$WORKER_PID" ] && kill "$WORKER_PID" 2>/dev/null || true
}
trap limpar EXIT

# 2. o backend
echo "[demo] backend em 127.0.0.1:$PORTA_BACK"
"${backend_env[@]}" "$PERL" script/edumaps.pl daemon -l "http://127.0.0.1:$PORTA_BACK" \
  > "$SAIDA/.backend.log" 2>&1 < /dev/null &
BACK_PID=$!
for _ in $(seq 1 60); do
  (exec 3<>/dev/tcp/127.0.0.1/"$PORTA_BACK") 2>/dev/null && break
  kill -0 "$BACK_PID" 2>/dev/null || { echo "[demo] o backend não subiu:"; tail -20 "$SAIDA/.backend.log"; exit 1; }
  sleep 1
done

# 2a. o worker da fila analytics (só para os demos @analytics)
if [ -n "$PRECISA_R" ]; then
  echo "[demo] worker da fila analytics (R em $ANALYTICS)"
  "${backend_env[@]}" "$PERL" script/edumaps.pl minion worker -q analytics \
    > "$SAIDA/.worker.log" 2>&1 < /dev/null &
  WORKER_PID=$!
fi

# 2b. o Kokoro (a voz da narração)
if [ "$NARRACAO" != 0 ]; then
  if ! (exec 3<>/dev/tcp/127.0.0.1/"$PORTA_TTS") 2>/dev/null; then
    echo "[demo] Kokoro ($KOKORO) em 127.0.0.1:$PORTA_TTS"
    dk run -d --rm --name edumaps-demo-kokoro -p "127.0.0.1:$PORTA_TTS:8880" "$KOKORO" >/dev/null
    TTS_NOSSO=1
  fi
  for _ in $(seq 1 90); do
    curl -sf -m 2 "http://127.0.0.1:$PORTA_TTS/v1/audio/voices" >/dev/null && break
    sleep 2
  done
  curl -sf -m 2 "http://127.0.0.1:$PORTA_TTS/v1/audio/voices" >/dev/null || { echo "[demo] o Kokoro não respondeu"; exit 1; }
fi

# 3 e 4. um demo por vez: o seed da história dele e o Playwright no contêiner
# (como root, igual ao vitest: o node_modules é do root). O build da SPA é
# feito uma vez, no primeiro, em e2e-demo-output/.dist.
if [ -n "$FILTRO" ]; then DEMOS=("$FILTRO"); else
  mapfile -t DEMOS < <(cd "$AQUI" && ls -1 *.spec.js | sed 's/\.spec\.js$//'); fi
SHA=$(git -C "$RAIZ" rev-parse --short HEAD)$(git -C "$RAIZ" diff --quiet HEAD -- frontend backend || echo "-sujo")
echo "[demo] Playwright ($IMAGEM), versão $SHA, demos: ${DEMOS[*]}"
RC=0; BUILD=1; INICIO=$SECONDS
for d in "${DEMOS[@]}"; do
  [ -f "$AQUI/$d.spec.js" ] || { echo "[demo] não existe: e2e/demo/$d.spec.js"; RC=1; continue; }
  ("${backend_env[@]}" "$PERL" -Ilib script/e2e_demo.pl seed "$d" 2>"$SAIDA/.seed.err" < /dev/null | tail -1 > "$SAIDA/.seed.json") || true
  grep -q '"token"' "$SAIDA/.seed.json" || {
    echo "[demo] o seed de $d falhou:"; grep -v '^\[20' "$SAIDA/.seed.err" | tail -3; RC=1; continue; }
  set +e
  dk run --rm --network host --ipc host -v "$FRONT:/src" -w /src \
    -e DEMO_GIT_SHA="$SHA" -e EDUMAPS_BACKEND_URL="http://127.0.0.1:$PORTA_BACK" \
    -e DEMO_RES="${DEMO_RES:-1280x720}" -e DEMO_PAUSA="${DEMO_PAUSA:-1000}" -e DEMO_BUILD="$BUILD" -e CI=1 -e LANG=pt_BR.UTF-8 -e LANGUAGE=pt_BR:pt \
    -e DEMO_NARRACAO="$NARRACAO" -e DEMO_VOZ="${DEMO_VOZ:-pf_dora}" -e DEMO_VELOCIDADE="${DEMO_VELOCIDADE:-1}" -e DEMO_TTS_URL="http://127.0.0.1:$PORTA_TTS" \
    "$IMAGEM" sh -c "npm run e2e:demo -- e2e/demo/$d.spec.js; rc=\$?; chown -R $(id -u):$(id -g) e2e-demo-output; exit \$rc"
  r=$?
  set -e
  [ $r -eq 0 ] || RC=$r
  BUILD=0
done
echo "[demo] ${#DEMOS[@]} demo(s) em $((SECONDS - INICIO)) s"

# 5. MP4 para a edição (só dos demos desta execução)
if command -v ffmpeg >/dev/null; then
  for d in "${DEMOS[@]}"; do
    v="$SAIDA/$d/video.webm"
    [ -f "$v" ] || continue
    ffmpeg -loglevel error -y -i "$v" -c:v libx264 -preset medium -crf 18 -pix_fmt yuv420p -r 25 "${v%.webm}.mp4" < /dev/null
    # 6. a narração, mixada no MP4 (só se o demo gravou as falas)
    [ "$NARRACAO" != 0 ] && { python3 "$AQUI/mixar.py" "$SAIDA/$d" || RC=1; }
  done
fi
ls -1 "$SAIDA"/*/ 2>/dev/null | sed 's/^/[demo] /'
exit $RC
