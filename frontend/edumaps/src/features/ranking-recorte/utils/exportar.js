// src/features/ranking-recorte/utils/exportar.js
//
// Tabelas dos CSVs do ranking. #448 (RG-02): a posição, o quinto de INSE e a
// média do mesmo quinto só valem dentro do recorte, então o recorte vai em
// toda linha (e não só no nome do arquivo), como a versão dos dados na base
// de análise. O recorte vem da resposta da API, não do estado da tela.
import { rotuloPorte } from "../constants.js";
import { dataBR, rotuloFonte } from "@/features/fontes/utils.js";

/** "UF:ES", "regiao:NE" ou "BR", a partir de `recorte` da resposta. */
export function rotuloRecorte(recorte) {
  if (recorte?.uf) return `UF:${recorte.uf}`;
  if (recorte?.regiao) return `regiao:${recorte.regiao.id ?? recorte.regiao}`;
  return "BR";
}

/**
 * Ranking de redes: cabeçalho e linhas, com o recorte no fim de cada linha.
 * #453 (VJ-02): as duas posições, pelo valor e pela variação, com nomes que
 * dizem de qual ordem são; a ordem das linhas é a da tela.
 * #499: `escolas_variacao`, as escolas com dado nas duas edições, sobre as
 * quais a variação é calculada.
 * #508: `escolas_fora`, as escolas da rede com o indicador na edição que não
 * estão mais em funcionamento (fora da conta), e `ano_censo`, o Censo da
 * regra: com a base de análise do mesmo Censo, a conta se refaz.
 */
export function tabelaRedes(r, redes) {
  const recorte = rotuloRecorte(r.recorte);
  const porte = r.recorte?.porte ?? "";
  return {
    cabecalho: [
      "posicao_valor", "posicao_variacao", "codigo_ibge", "municipio", "uf", "escolas", "escolas_fora", `media_${r.ano}`, `variacao_${r.ano_anterior ?? ""}_${r.ano}`,
      "escolas_variacao", "salto_atipico", "inse_medio", "quinto_inse", "media_dos_municipios_do_mesmo_quinto",
      `populacao_${r.populacao_fonte?.ano ?? ""}`, "porte", "ano_censo", "recorte", "porte_filtro", "minimo_escolas", "rede",
    ],
    linhas: redes.map((x) => [
      x.posicao, x.posicao_variacao, x.codigo_ibge, x.municipio, x.uf, x.escolas, x.escolas_fora ?? null, x.media, x.variacao, x.escolas_variacao, x.atipico ? "sim" : "",
      x.inse, x.quinto_inse, x.media_quinto_inse, x.populacao, x.porte ? rotuloPorte(x.porte) : null,
      r.ano_censo ?? null, recorte, porte, r.minimo_escolas, r.rede?.id ?? "municipal",
    ]),
  };
}

/**
 * Escolas de um município: o município e a rede filtrada em cada linha.
 * #457: na infraestrutura básica, a coluna `faltam` lista os itens ausentes.
 */
/** Nome do CSV das escolas; com a versão da fórmula quando o índice é do EduMaps (#465, RY-02). */
export function nomeCsvEscolas(e) {
  const v = e.indicador?.versao;
  return `ranking-escolas-${e.municipio.codigo_ibge}-${e.indicador.id}-${e.ano}${v ? `-${v}` : ""}.csv`;
}

export function tabelaEscolas(e, escolas) {
  const comFaltas = escolas.some((x) => Array.isArray(x.faltam));
  // #462: índice do EduMaps leva a versão da fórmula em toda linha, para um
  // CSV de antes de uma mudança de fórmula não se confundir com um de depois.
  const versao = e.indicador?.versao;
  return {
    cabecalho: [
      "posicao", "inep", "escola", "rede", `${e.indicador.id}_${e.ano}`, ...(comFaltas ? ["faltam"] : []),
      "inse", "codigo_ibge", "municipio", "uf", "rede_filtro", ...(versao ? ["versao_indice"] : []),
    ],
    linhas: escolas.map((x) => [
      x.posicao, x.co_entidade, x.no_entidade, x.rede, x.valor, ...(comFaltas ? [(x.faltam ?? []).join(", ")] : []),
      x.inse, e.municipio?.codigo_ibge, e.municipio?.nome, e.municipio?.uf, e.rede ?? "", ...(versao ? [versao] : []),
    ]),
  };
}

// #549 (QJ-01 da P5): o método em toda linha (B1: os nomes das colunas ficam).
export const METODO_ATENDIMENTO = "taxa bruta de matrícula (matrículas na etapa ÷ crianças da idade), não é o indicador oficial do PNE";

/**
 * #535 (QO-01 da P5): taxa de atendimento da educação infantil por
 * município. Taxas como fração (0,449 = 44,9%), com as crianças (Censo
 * Demográfico), as matrículas das três contas e o recorte em toda linha.
 */
export function tabelaAtendimento(r, redes) {
  const recorte = rotuloRecorte(r.recorte);
  const porte = r.recorte?.porte ?? "";
  return {
    cabecalho: [
      "posicao", "codigo_ibge", "municipio", "uf", `criancas_${r.indicador.idade?.replace(/ /g, "_") ?? ""}_${r.ano}`,
      "matriculas_todas_as_redes", "taxa_todas_as_redes", "rede_local", "matriculas_rede_local", "taxa_rede_local",
      "matriculas_conveniadas", "taxa_rede_local_mais_conveniadas_teto", "meta_pne", "abaixo_da_meta", "vagas_faltam_meta",
      `populacao_${r.populacao_fonte?.ano ?? ""}`, "porte", "ano_populacao_idade", "ano_censo", "recorte", "porte_filtro", "metodo",
    ],
    linhas: redes.map((x) => [
      x.posicao, x.codigo_ibge, x.municipio, x.uf, x.criancas,
      x.matriculas, x.taxa, x.rede_local ?? "municipal", x.matriculas_municipal, x.taxa_municipal,
      x.matriculas_conveniadas, x.teto, r.meta?.valor ?? null, x.abaixo_meta ? "sim" : "nao", x.vagas_faltam_meta ?? null,
      x.populacao, x.porte ? rotuloPorte(x.porte) : null, r.ano, r.ano_censo ?? null, recorte, porte, METODO_ATENDIMENTO,
    ]),
  };
}

/** Nome do CSV da taxa de atendimento: etapa, recorte, porte e o ano da população. */
export function nomeCsvAtendimento(r) {
  const rec = r.recorte?.uf ?? r.recorte?.regiao?.id ?? "BR";
  return `ranking-atendimento-${r.indicador.etapa}-${rec}${r.recorte?.porte ? `-${r.recorte.porte}` : ""}-${r.ano}.csv`;
}

// #550 (QJ-02 da P5): as fontes dentro do CSV, como no rodapé "Fonte:" da
// tela (A1: duas colunas repetidas em toda linha, como o recorte e o método;
// o arquivo segue uma tabela limpa para o Excel e o read.csv2). Sem o
// catálogo (a busca falhou), o arquivo sai assim mesmo, com "ver /fontes".
export const SEM_FONTES = "ver /fontes no EduMaps";

/** "Censo Escolar 2025 (INEP, carga em 14/10/2026) | …" e os links, na mesma ordem. */
export function colunasFontes(fontes) {
  if (!Array.isArray(fontes) || !fontes.length) return [SEM_FONTES, ""];
  const nomes = fontes.map((f) =>
    `${rotuloFonte(f)} (${f.orgao}, ${f.carga?.data ? `carga em ${dataBR(f.carga.data)}` : "carga não registrada"})`);
  return [nomes.join(" | "), fontes.map((f) => f.url ?? "").join(" | ")];
}

/** A tabela com `fontes` e `fontes_links` no fim de cada linha. */
export function comFontes(t, fontes) {
  const extra = colunasFontes(fontes);
  return { cabecalho: [...t.cabecalho, "fontes", "fontes_links"], linhas: t.linhas.map((l) => [...l, ...extra]) };
}
