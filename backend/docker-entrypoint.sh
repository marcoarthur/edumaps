#!/bin/bash
set -e

# Proxies confiáveis para o X-Real-IP (EduMaps::Util::ClientIP), separados por
# espaço. Sem a variável, vale o padrão do código.
PROXIES_CONF=""
if [ -n "${EDUMAPS_PROXIES_CONFIAVEIS:-}" ]; then
  lista=""
  for p in $EDUMAPS_PROXIES_CONFIAVEIS; do
    [[ "$p" =~ ^[0-9A-Fa-f:./]+$ ]] || { echo "EDUMAPS_PROXIES_CONFIAVEIS: valor inválido: $p" >&2; exit 1; }
    lista+="'$p', "
  done
  PROXIES_CONF="auth_limite => { proxies_confiaveis => [ $lista] },"
fi

cat > /opt/edumaps/backend/edu_maps.conf <<EOF
{
  db_params => [
      'dbi:Pg:dbname=${DB_NAME};host=db;port=${DB_PORT:-5432}',
      '${DB_USER}',
      '${DB_PASS}',
 ],
  db_opts => {
    RaiseError          => 1,
    PrintError          => 0,
    AutoCommit          => 1,
    pg_server_prepare   => 1,
    pg_enable_utf8      => 1,
    pg_bytea            => 'escape',
    ShowErrorStatement  => 1,
    TraceLevel          => 0,
    pg_connect_timeout  => 10,
    pg_keepalive        => 1,
    pg_appname          => 'edumaps_dev',
  },
  db_url => 'postgresql://${DB_USER}:${DB_PASS}@db/${DB_NAME}',
  sentry => {
    dsn     => '${EDUMAPS_SENTRY_DSN:-}',
    release => '${EDUMAPS_SENTRY_RELEASE:-}',
  },
  # Motor das análises (clustering, similaridade, cidade): o serviço R do
  # compose. Sem isto vale o padrão 'pipe', que chama o Rscript dentro deste
  # contêiner, onde não há R — os jobs falhavam com "Rscript not found".
  analytics_engine => '${ANALYTICS_ENGINE:-http}',
  analytics_url    => '${ANALYTICS_URL:-http://analytic:8000}',
  ${PROXIES_CONF}
}
EOF

if [ "$1" = 'minion' ]; then
    # Argumentos depois de 'minion' vão para o worker (#423): o serviço
    # minion-analytics do compose passa '-q analytics'. Sem argumentos, o
    # worker atende só a fila 'default', como antes.
    shift
    exec carton exec ./script/edumaps.pl minion worker "$@"
else
    # #899 (PL-03): prefork, não morbo. O morbo atende um pedido por vez: numa
    # rede grande, as seções rápidas da visão da rede esperavam na fila atrás
    # das lentas (Salvador: 4,9 s para a página). -H: pedidos longos (relatórios,
    # cargas síncronas) não derrubam o worker antes de 5 minutos.
    exec carton exec ./script/edumaps.pl prefork -m "${MOJO_MODE:-development}" \
      -w "${EDUMAPS_WEB_WORKERS:-4}" -H 300 -l "http://*:3000"
fi
