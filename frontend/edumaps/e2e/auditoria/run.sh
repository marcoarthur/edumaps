#!/usr/bin/env bash
# e2e/auditoria/run.sh — a auditoria de telas como verificação (#1015).
#
#   frontend/edumaps/e2e/auditoria/run.sh            # páginas públicas, dados do LXC
#   frontend/edumaps/e2e/auditoria/run.sh --conta    # painéis do gestor e da rede, banco de fixtures
#   AUD_SO=home,fontes frontend/edumaps/e2e/auditoria/run.sh   # só algumas
#
# Públicas: o build local (vite preview) com o /api no LXC (AUD_BACKEND), que
# tem o volume do produto. De conta: sobe o backend contra o banco de
# fixtures do CI (como o e2e/demo/run.sh), cria o seed `mural-rede` (dados
# fictícios), mede paginas-conta.json e apaga o seed. Nunca usa conta real.
#
# Sai com erro se alguma página passar do teto de telas, transbordar no
# celular ou não terminar de carregar. Resultado em
# e2e-demo-output/auditoria-versionada/ (medidas.jsonl e os PNGs).
set -euo pipefail

AQUI=$(cd "$(dirname "$0")" && pwd)
FRONT=$(cd "$AQUI/../.." && pwd)
RAIZ=$(cd "$FRONT/../.." && pwd)
SAIDA_REL=e2e-demo-output/auditoria-versionada
IMAGEM=${AUD_IMAGEM:-mcr.microsoft.com/playwright:v1.66.0-noble}
PERL=${EDUMAPS_PERL:-perl}
PORTA_BACK=${AUD_BACKEND_PORT:-3979}

rm -rf "$FRONT/$SAIDA_REL"
mkdir -p "$FRONT/$SAIDA_REL"

ENVS=(-e AUD_SAIDA="/src/$SAIDA_REL" -e AUD_SO="${AUD_SO:-}")
BACK_PID=""
limpar() {
  if [ -n "$BACK_PID" ]; then
    (cd "$RAIZ/backend" && "${E[@]}" "$PERL" -Ilib script/e2e_demo.pl limpar > /dev/null 2>&1 < /dev/null || true)
    kill "$BACK_PID" 2> /dev/null || true
  fi
}
trap limpar EXIT

if [ "${1:-}" = "--conta" ]; then
  PORTA_DB=${EDUMAPS_CI_PORT:-55432}
  # como o e2e/demo/run.sh: só sobe o banco se a porta estiver fechada, e
  # sempre na porta dele (o `up` recria o contêiner do zero)
  if ! (exec 3<> "/dev/tcp/127.0.0.1/$PORTA_DB") 2> /dev/null; then
    (cd "$RAIZ" && EDUMAPS_CI_PORT=$PORTA_DB db/fixtures/ci_db.sh up)
  fi
  E=(env -u PERL5LIB EDUMAPS_CONF=./t/ci/edu_maps.conf EDUMAPS_DB_HOST=127.0.0.1 EDUMAPS_DB_PORT="$PORTA_DB"
     EDUMAPS_DB_NAME=edumaps_ci EDUMAPS_DB_USER=ci EDUMAPS_DB_PASS=ci EDUMAPS_FIXTURES=1)
  cd "$RAIZ/backend"
  "${E[@]}" "$PERL" script/edumaps.pl daemon -l "http://127.0.0.1:$PORTA_BACK" > /dev/null 2>&1 < /dev/null &
  BACK_PID=$!
  for _ in $(seq 60); do (exec 3<> "/dev/tcp/127.0.0.1/$PORTA_BACK") 2> /dev/null && break; sleep 1; done
  "${E[@]}" "$PERL" -Ilib script/e2e_demo.pl seed mural-rede 2> /dev/null < /dev/null | tail -1 > "$FRONT/$SAIDA_REL/seed.json"
  ENVS+=(-e AUD_BACKEND="http://127.0.0.1:$PORTA_BACK" -e AUD_SEED="/src/$SAIDA_REL/seed.json"
         -e AUD_PAGINAS=/src/e2e/auditoria/paginas-conta.json -e AUD_WORKERS=1)
else
  ENVS+=(-e AUD_BACKEND="${AUD_BACKEND:-http://ubatexu.lan:8080}")
fi

cd "$FRONT"
rc=0
docker run --rm --network host --ipc host -v "$FRONT:/src" -w /src "${ENVS[@]}" "$IMAGEM" \
  sh -c "npx playwright test -c e2e/auditoria/playwright.config.js; r=\$?; chown -R $(id -u):$(id -g) e2e-demo-output; exit \$r" < /dev/null || rc=$?

python3 - "$FRONT/$SAIDA_REL/medidas.jsonl" <<'PY'
import json, sys
linhas = [json.loads(l) for l in open(sys.argv[1])] if __import__("os").path.exists(sys.argv[1]) else []
for r in sorted(linhas, key=lambda r: (r["id"], r["tela"])):
    teto = r["teto"] if r["teto"] is not None else "—"
    marca = "" if (r["teto"] is None or r["telas"] <= r["teto"]) and not r["transborda"] else "  <-- passou"
    if r.get("erro"): marca += f'  <-- erro: {r["erro"]}'

    print(f'{r["id"]:20} {r["tela"]:8} {r["telas"]:>5} telas (teto {teto}) {r["n_titulos"]:>3} títulos {r["campos"]:>3} campos{marca}')
PY
exit $rc
