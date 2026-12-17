#!/usr/bin/env bash
# e2e/demo/run.sh — roda os vídeos de demonstração (#974) no host.
#
#   frontend/edumaps/e2e/demo/run.sh [<demo>]   # todos, ou um (ex.: mural-publicar-acao)
#   frontend/edumaps/e2e/demo/run.sh clean      # apaga os artefatos gerados
#
# O que faz, nesta ordem:
#   1. confere o banco de fixtures do CI (db/fixtures/ci_db.sh up, se preciso);
#   2. sobe o backend contra ele, numa porta própria (DEMO_BACKEND_PORT);
#   3. cria os dados fictícios (backend/script/e2e_demo.pl seed);
#   4. roda `npm run e2e:demo` no contêiner oficial do Playwright, com a rede
#      do host (o preview do vite faz o proxy para o backend do passo 2);
#   5. converte o vídeo para MP4 (se houver ffmpeg no host), apaga os dados e
#      derruba o backend.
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
DOCKER=(docker)
docker info >/dev/null 2>&1 || DOCKER=(sg docker -c)

dk() { if [ "${DOCKER[0]}" = sg ]; then sg docker -c "docker $(printf '%q ' "$@")"; else docker "$@"; fi; }

if [ "${1:-}" = clean ]; then
  find "$SAIDA" -mindepth 1 -maxdepth 1 ! -name README.md -exec rm -rf {} +
  echo "[demo] artefatos apagados em $SAIDA"
  exit 0
fi
FILTRO=${1:-}

backend_env=(env -u PERL5LIB EDUMAPS_CONF=./t/ci/edu_maps.conf EDUMAPS_DB_HOST=127.0.0.1
  EDUMAPS_DB_PORT="$PORTA_DB" EDUMAPS_DB_NAME=edumaps_ci EDUMAPS_DB_USER=ci EDUMAPS_DB_PASS=ci
  EDUMAPS_FIXTURES=1)

# 1. o banco de fixtures
if ! (exec 3<>/dev/tcp/127.0.0.1/"$PORTA_DB") 2>/dev/null; then
  echo "[demo] subindo o banco de fixtures na porta $PORTA_DB"
  (cd "$RAIZ" && EDUMAPS_CI_PORT=$PORTA_DB db/fixtures/ci_db.sh up)
fi

mkdir -p "$SAIDA"
cd "$RAIZ/backend"
BACK_PID=
limpar() {
  "${backend_env[@]}" "$PERL" -Ilib script/e2e_demo.pl limpar >/dev/null 2>&1 || echo "[demo] aviso: o limpar do seed falhou"
  rm -f "$SAIDA/.seed.json"
  [ -n "$BACK_PID" ] && kill "$BACK_PID" 2>/dev/null || true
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
    ffmpeg -loglevel error -y -i "$v" -c:v libx264 -preset slow -crf 18 -pix_fmt yuv420p -r 25 "${v%.webm}.mp4" < /dev/null
  done
fi
ls -1 "$SAIDA"/*/ 2>/dev/null | sed 's/^/[demo] /'
exit $RC
