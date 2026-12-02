#!/usr/bin/env bash
# tools/siope/vigia_odata.sh — #739: vigia o OData de dados abertos do SIOPE
# (FNDE, olinda-ide/servico/DADOS_ABERTOS_SIOPE), que em 2026-12-02 respondia
# 500 (NullPointerException) em tudo. Uma checagem leve por execução
# ($metadata + uma consulta com $top=1); avisa pelo notify.sh quando voltar a
# responder 200 com dado. Para sozinho depois de DIAS dias (padrão 14) ou
# depois de avisar que voltou. Feito para rodar uma vez por dia (crontab):
#
#   17 9 * * * /home/itaipu/Code/Data/leaflet/tools/siope/vigia_odata.sh
#
# Estado e log em ${XDG_STATE_HOME:-~/.local/state}/edumaps/vigia_siope/.
# Local (tools/ não vai ao deploy). Detalhe: docs/analises/minimos-fontes.md.
set -u
DIAS=${DIAS:-14}
RAIZ=$(cd "$(dirname "$0")/../.." && pwd)
EST=${XDG_STATE_HOME:-$HOME/.local/state}/edumaps/vigia_siope
mkdir -p "$EST"
LOG=$EST/vigia.log
B='https://www.fnde.gov.br/olinda-ide/servico/DADOS_ABERTOS_SIOPE/versao/v1/odata'
agora=$(date +%s)

[ -f "$EST/inicio" ] || echo "$agora" > "$EST/inicio"
[ -f "$EST/voltou" ] && exit 0                       # já avisou: nada a fazer
inicio=$(cat "$EST/inicio")
if [ $(( (agora - inicio) / 86400 )) -ge "$DIAS" ]; then
  if [ ! -f "$EST/encerrado" ]; then
    touch "$EST/encerrado"
    echo "$(date -Is) encerrado: $DIAS dias sem o OData" >> "$LOG"
    "$RAIZ/tools/notify/notify.sh" --event stage --title "SIOPE OData: vigia encerrado" \
      --msg "#739: o OData do SIOPE não voltou em $DIAS dias. Registrar 'não serve, por enquanto'." --no-github >/dev/null 2>&1
  fi
  exit 0
fi

tmp=$(mktemp)
meta=$(curl -s -m 60 -o /dev/null -w '%{http_code}' "$B/\$metadata")
q="$B/Dados_Gerais_Siope(Ano_Consulta=@Ano_Consulta,Num_Peri=@Num_Peri,Sig_UF=@Sig_UF)?@Ano_Consulta=2024&@Num_Peri=6&@Sig_UF='SP'&\$top=1&\$format=json"
cons=$(curl -s -g -m 90 -o "$tmp" -w '%{http_code}' "$q")
dado=0
grep -q '"value"[[:space:]]*:[[:space:]]*\[[[:space:]]*{' "$tmp" 2>/dev/null && dado=1
echo "$(date -Is) metadata=$meta consulta=$cons com_dado=$dado" >> "$LOG"
rm -f "$tmp"

if [ "$cons" = 200 ] && [ "$dado" = 1 ]; then
  touch "$EST/voltou"
  "$RAIZ/tools/notify/notify.sh" --event stage --title "SIOPE OData voltou" \
    --msg "#739: DADOS_ABERTOS_SIOPE respondeu 200 com dado (metadata=$meta). Medir a cobertura na amostra de 30." >/dev/null 2>&1
fi
exit 0
