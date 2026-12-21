#!/usr/bin/env bash
# db/corrige_rotulos_folha.sh — #1026: conserta o tipo e o mês da folha do
# SIOPE por partes (um município de cada vez), numa base grande, ANTES do deploy da
# change remuneracao_rotulos. Rodar no host do banco, como postgres:
#
#   su - postgres -c 'bash corrige_rotulos_folha.sh edumaps_dev'
#   su - postgres -c 'bash corrige_rotulos_folha.sh edumaps_dev --recriar'   # se parou no meio
#
# Por partes porque numa transação só as 31 mi de linhas reescritas não cabem
# no disco do LXC (8 GB livres; a tabela tem 10 GB). Um município por vez; a
# cada ~3 mi de linhas, VACUUM devolve o espaço das versões antigas à
# tabela. No fim recalcula a folha agregada, uma MV por vez, com
# temp_file_limit.
set -euo pipefail
DB=${1:?uso: corrige_rotulos_folha.sh <banco>}
PSQL=(psql -d "$DB" -X -v ON_ERROR_STOP=1 -At)

livre() { df -h --output=avail "$(${PSQL[@]} -c 'SHOW data_directory')" | tail -1 | tr -d ' '; }
echo "[rotulos] livre no início: $(livre)"

"${PSQL[@]}" -c "SELECT to_regprocedure('clean.corrige_rotulos_remuneracao(text)') IS NOT NULL" | grep -q t || "${PSQL[@]}" <<'SQL'
CREATE OR REPLACE FUNCTION clean.corrige_rotulos_remuneracao(p_cod text DEFAULT NULL) RETURNS bigint
LANGUAGE plpgsql AS $f$
DECLARE n bigint;
BEGIN
  UPDATE clean.remuneracao_municipal
     SET tipo = CASE WHEN tipo ~ '^Profissionais do magist(ï¿½|�)rio$' THEN 'Profissionais do magistério'
                     WHEN tipo ~ '^Outros profissionais da educa(ï¿½|�){2}o$' THEN 'Outros profissionais da educação'
                     ELSE tipo END,
         mes  = CASE WHEN mes ~ '^Mar(ï¿½|�)o$' THEN 'Março' ELSE mes END
   WHERE (p_cod IS NULL OR cod_municipio = p_cod)
     AND (tipo ~ '(ï¿½|�)' OR mes ~ '^Mar(ï¿½|�)o$');
  GET DIAGNOSTICS n = ROW_COUNT;
  RETURN n;
END;
$f$;
SQL

# Os índices da tabela (8) tornam cada linha reescrita em 8 escritas
# aleatórias no disco: no LXC, mais de 6 h. Durante o conserto fica só o de
# cod_municipio (o que o conserto usa); os outros são guardados em
# $ESTADO/indices.sql e recriados no fim (também por `--recriar`, se o
# script parar no meio).
ESTADO=${ESTADO:-/var/lib/postgresql/corrige_rotulos}
mkdir -p "$ESTADO"
recriar() {
  [ -s "$ESTADO/indices.sql" ] || return 0
  echo "[rotulos] recriando os índices; livre: $(livre)"
  while IFS= read -r ddl; do
    "${PSQL[@]}" -c "SET maintenance_work_mem = '512MB'; ${ddl/CREATE INDEX/CREATE INDEX IF NOT EXISTS}" > /dev/null
    echo "[rotulos]   ${ddl%% ON *}"
  done < "$ESTADO/indices.sql"
  rm -f "$ESTADO/indices.sql"
}
if [ "${2:-}" = "--recriar" ]; then recriar; exit 0; fi
if [ ! -s "$ESTADO/indices.sql" ]; then
  "${PSQL[@]}" -c "SELECT indexdef FROM pg_indexes WHERE schemaname = 'clean' AND tablename = 'remuneracao_municipal' AND indexname <> 'ix_remuneracao_cod_municipio' AND indexdef NOT LIKE '%UNIQUE%'" > "$ESTADO/indices.sql"
fi
while IFS= read -r ddl; do
  nome=${ddl#CREATE INDEX }; nome=${nome%% *}
  "${PSQL[@]}" -c "DROP INDEX IF EXISTS clean.$nome" > /dev/null
done < "$ESTADO/indices.sql"
echo "[rotulos] $(wc -l < "$ESTADO/indices.sql") índices fora durante o conserto (guardados em $ESTADO/indices.sql)"

# A lista dos municípios com rótulo quebrado sai de uma varredura só (o LIKE
# por UF não usa o índice com o collation pt_BR: 27 varreduras de 10 GB).
mapfile -t CODS < <("${PSQL[@]}" -c "SELECT DISTINCT cod_municipio FROM clean.remuneracao_municipal WHERE tipo ~ '(ï¿½|�)' OR mes ~ '^Mar(ï¿½|�)o$' ORDER BY 1")
echo "[rotulos] ${#CODS[@]} municípios a consertar"
pendente=0; feito=0; i=0
for cod in "${CODS[@]}"; do
  k=$("${PSQL[@]}" -c "SELECT clean.corrige_rotulos_remuneracao('$cod')")
  pendente=$((pendente + k)); feito=$((feito + k)); i=$((i + 1))
  # VACUUM a cada ~3 mi de linhas: a tabela reaproveita o espaço das versões antigas
  if [ "$pendente" -gt 3000000 ]; then
    "${PSQL[@]}" -c "VACUUM clean.remuneracao_municipal" > /dev/null
    pendente=0
    echo "[rotulos] $i/${#CODS[@]} municípios, $feito linhas; VACUUM; livre: $(livre)"
  fi
done
echo "[rotulos] $i/${#CODS[@]} municípios, $feito linhas"
recriar
# o que sobrou fora de 2025 (a chamada sem argumento varre a tabela)
echo "[rotulos] resto: $("${PSQL[@]}" -c "SELECT clean.corrige_rotulos_remuneracao()") linhas"
"${PSQL[@]}" -c "VACUUM ANALYZE clean.remuneracao_municipal" > /dev/null
echo "[rotulos] VACUUM ANALYZE; livre: $(livre)"

# Uma MV por vez, sem CONCURRENTLY (o resultado é pequeno; o modo
# concorrente guarda as duas versões para comparar), e com temp_file_limit:
# se a ordenação não couber, a consulta falha em vez de encher o disco. A
# folha_escola_ano vai em pedaços de 3 dígitos do INEP (change
# folha_escola_ano_pedaco_menor: em pedaços de UF, SP passava de 2,5 GB).
echo "[rotulos] recalculando a folha agregada"
for mv in analytics.mv_salario_rede analytics.mv_salario_rede_md analytics.mv_folha_mes analytics.mv_folha_mes_municipio; do
  "${PSQL[@]}" -c "SET temp_file_limit = '2500MB'; REFRESH MATERIALIZED VIEW $mv" > /dev/null
  echo "[rotulos]   $mv; livre: $(livre)"
done
"${PSQL[@]}" -c "SET temp_file_limit = '2500MB'; SELECT analytics.refresh_folha_escola_ano()" > /dev/null
echo "[rotulos] pronto; livre: $(livre)"
