#!/usr/bin/env python3
"""#723: converte a lista oficial do IBGE dos municípios da Amazônia Legal
(.ods) no CSV versionado em data_pipeline/data/amazonia_legal_<edição>.csv.

Uso (do diretório do repositório; o .ods fica em raw/, fora do git):
  python3 -I tools/amazonia-legal/converter.py \
      raw/ibge_amazonia_legal_2024/Municipios_da_Amazonia_Legal_2024.ods \
      data_pipeline/data/amazonia_legal_2024.csv

Fonte: https://geoftp.ibge.gov.br/organizacao_do_territorio/estrutura_territorial/amazonia_legal/2024/
Só a biblioteca padrão: o .ods é um zip com content.xml. Pega a primeira
planilha e as colunas cujo cabeçalho começa com CD_MUN, NM_MUN e SIGLA_UF
(ou equivalentes); falha se não achar 7 dígitos no código.
"""
import csv
import hashlib
import re
import sys
import zipfile
import xml.etree.ElementTree as ET

NS = {
    "table": "urn:oasis:names:tc:opendocument:xmlns:table:1.0",
    "text": "urn:oasis:names:tc:opendocument:xmlns:text:1.0",
}
T = "{%s}" % NS["table"]


def linhas(ods):
    with zipfile.ZipFile(ods) as z:
        raiz = ET.fromstring(z.read("content.xml"))
    tabela = raiz.find(".//table:table", NS)
    for row in tabela.iter(T + "table-row"):
        vals = []
        for cell in row.iter(T + "table-cell"):
            rep = int(cell.get(T + "number-columns-repeated", "1"))
            txt = "".join(cell.itertext()).strip()
            vals.extend([txt] * min(rep, 50))
        if any(vals):
            yield vals


def main(ods, saida):
    it = linhas(ods)
    cab = None
    for vals in it:
        up = [v.upper() for v in vals]
        if any(v.startswith("CD_MUN") for v in up):
            cab = up
            break
    if not cab:
        sys.exit("cabeçalho com CD_MUN não encontrado")

    def col(*nomes):
        for i, v in enumerate(cab):
            if any(v.startswith(n) for n in nomes):
                return i
        sys.exit(f"coluna {nomes} não encontrada em {cab}")

    i_cod, i_nome, i_uf = col("CD_MUN"), col("NM_MUN"), col("SIGLA_UF", "SIGLA")
    out = []
    for vals in it:
        cod = (vals[i_cod] if i_cod < len(vals) else "").split(".")[0]
        if not re.fullmatch(r"\d{7}", cod):
            continue
        out.append((cod, vals[i_nome], vals[i_uf]))
    if len(out) < 700:
        sys.exit(f"só {len(out)} municípios: conferir o arquivo")
    sha = hashlib.sha256(open(ods, "rb").read()).hexdigest()
    with open(saida, "w", newline="", encoding="utf-8") as f:
        f.write(f"# IBGE, Municípios da Amazônia Legal (edição 2024); sha256 do .ods: {sha}\n")
        w = csv.writer(f, delimiter=";")
        w.writerow(["codigo_ibge", "nome_municipio", "sigla_uf"])
        w.writerows(sorted(out))
    print(f"{len(out)} municípios -> {saida}")


if __name__ == "__main__":
    main(*sys.argv[1:3])
