// src/features/mapa-uf/utils/mapaUf.js
// #825 (GE-01): o mapa da UF. As cores das classes, os valores em texto, a
// frase da concentração regional, a lista da classe crítica e as exportações
// (CSV e GeoJSON). A classe 1 é sempre a crítica (vermelho).

// Divergente (variações) e quintis (níveis): do vermelho (1, crítica) ao azul (5).
const DIVERGENTE = ["#ca0020", "#f4a582", "#f7f7f7", "#92c5de", "#0571b0"];
// PDDE: do vermelho (a maior parte retida) ao claro; 5 é "sem pendência".
const PDDE = ["#a50f15", "#de2d26", "#fb6a4a", "#fcbba1", "#92c5de"];
// #1133: o magistério efetivo, do vermelho (menos de 30%) ao azul (90% ou mais,
// a referência do PNE); sequencial, sem o branco do meio da divergente.
const PNE = ["#b2182b", "#ef8a62", "#fddbc7", "#92c5de", "#2166ac"];
export const COR_SEM_DADO = "#9ca3af";

/** A cor da classe (1 a 5) na escala; sem classe, o cinza do "sem dado". */
export function corClasse(classe, escala = "divergente") {
  if (classe == null) return COR_SEM_DADO;
  return (escala === "pdde" ? PDDE : escala === "pne" ? PNE : DIVERGENTE)[classe - 1] ?? COR_SEM_DADO;
}

const num = (v, casas = 1) => Math.abs(v).toLocaleString("pt-BR", { minimumFractionDigits: casas, maximumFractionDigits: casas });
const sinal = (v) => (v > 0 ? "+" : v < 0 ? "−" : "");

/** O valor do município em texto, pela unidade do indicador. */
export function formatarValor(v, unidade) {
  if (v == null) return "sem dado";
  if (unidade === "ideb") return num(v, 1);
  if (unidade === "pp") return `${sinal(v)}${num(v, 1)} pp`;
  if (unidade === "pdde") return `${num(v, 0)}%`;
  if (unidade === "pne") return `${num(v, 1)}% efetivo`;
  return `${sinal(v)}${num(v, 1)}%`;
}

/** O valor do município no mapa (o PDDE é a parte retida, sem sinal). */
export function textoValor(dados, m) {
  if (dados?.escala === "pdde" && m?.classe === 5) return "sem pendência da prefeitura";
  if (dados?.escala === "pne" && m?.vinculo_incerto) return "vínculo incerto (a maior parte da folha veio sem vínculo)";
  if (dados?.escala === "pne") return formatarValor(m?.valor, "pne");
  // #825: o resíduo do IDEB contra o INSE, com sinal e em pontos
  if (dados?.indicador === "ideb_inse") return m?.valor == null ? "sem dado" : `${sinal(m.valor)}${num(m.valor, 2)} ponto do IDEB`;
  return formatarValor(m?.valor, dados?.escala === "pdde" ? "pdde" : dados?.unidade);
}

/** O período do indicador ("2023 a 2025", "IDEB 2023", "exercício 2025"). */
export function textoPeriodo(dados) {
  const p = dados?.periodo ?? {};
  if (p.edicao) return `IDEB ${p.edicao}`;
  if (p.exercicio) return `exercício ${p.exercicio}`;
  if (p.mes && p.ano) return `folha de ${p.mes} de ${p.ano}`;   // #1133
  if (p.de && p.ate) return `${p.de} a ${p.ate}`;
  return "";
}

/** O título do mapa: o indicador, a etapa e o período. */
export function tituloMapa(dados) {
  if (!dados) return "";
  const partes = [dados.rotulo];
  if (dados.rotulo_etapa && dados.indicador !== "geracao_futura") partes.push(dados.rotulo_etapa.toLowerCase());
  const per = textoPeriodo(dados);
  return partes.join(", ") + (per ? ` (${per})` : "");
}

const pctBR = (v) => `${num(v, v % 1 ? 1 : 0)}%`;

/**
 * A frase da concentração regional. A região de destaque tem a parte dos
 * municípios na classe crítica 1,5 vez a da UF ou mais.
 */
export function textoConcentracao(dados) {
  const c = dados?.concentracao;
  if (!c) return "";
  const critica = dados.classes?.[0]?.texto ?? "a classe crítica";
  if (!c.n_critica) return `Nenhum município na classe crítica (${critica}).`;
  const d = c.destaque;
  if (d) {
    return `A classe crítica (${critica}) se concentra na região de ${d.regiao}: ${d.n_critica} dos ${d.n} municípios da região (${pctBR(d.pct)}), `
      + `contra ${pctBR(c.pct_uf)} na UF (${num(d.razao, 1)} vezes).`;
  }
  return `A classe crítica (${critica}, ${c.n_critica} ${c.n_critica === 1 ? "município" : "municípios"}) está espalhada pela UF: `
    + `nenhuma região intermediária chega a ${num(c.razao_minima, 1)} vez a parte da UF (${pctBR(c.pct_uf)}).`;
}

/** A regra da concentração, para a nota. */
export function textoRegraConcentracao(dados) {
  const c = dados?.concentracao;
  if (!c) return "";
  return `A concentração compara a parte dos municípios de cada região geográfica intermediária do IBGE (2017) na classe crítica com a `
    + `parte da UF. A região é destacada quando chega a ${num(c.razao_minima, 1)} vez a parte da UF, com ao menos ${c.min_municipios} municípios na classe.`;
}

/** Os municípios da classe crítica, do pior ao menos pior. */
export function criticos(dados) {
  const ms = (dados?.municipios ?? []).filter((m) => m.classe === 1);
  const desc = dados?.escala === "pdde";
  return ms.sort((a, b) => (desc ? (b.valor ?? 0) - (a.valor ?? 0) : (a.valor ?? 0) - (b.valor ?? 0)) || a.municipio.localeCompare(b.municipio, "pt-BR"));
}

/** O texto da classe do município (o da legenda). */
export function textoClasse(dados, classe) {
  if (classe == null) return "sem dado";
  return dados?.classes?.find((c) => c.classe === classe)?.texto ?? "";
}

/** A tabela do CSV: um município por linha, com a região, o valor e a classe. */
export function tabelaMapa(dados) {
  const cabecalho = ["codigo_ibge", "municipio", "regiao_intermediaria", "rede", "indicador", "etapa", "periodo", "valor", "classe", "classe_texto", "versao"];
  // #825: o IDEB contra o INSE leva os termos da conta e a versão do método
  const comReta = dados?.indicador === "ideb_inse";
  if (comReta) cabecalho.push("ideb", "ideb_origem", "inse", "ideb_esperado", "escolas", "versao_metodo");   // #921: ideb_origem
  // #1133: o magistério efetivo leva as contagens, o mês e o vínculo incerto
  const comFolha = dados?.escala === "pne";
  if (comFolha) cabecalho.push("magisterio", "magisterio_efetivos", "mes", "vinculo_incerto", "versao_metodo");
  const linhas = (dados?.municipios ?? []).map((m) => [
    m.codigo_ibge, m.municipio, m.nm_rgint ?? "", dados.rede ?? "municipal", dados.indicador, dados.etapa ?? "", textoPeriodo(dados),
    m.valor ?? null, m.classe ?? "", textoClasse(dados, m.classe), dados.versao,
    ...(comReta ? [m.ideb ?? null, m.origem ?? null, m.inse ?? null, m.esperado ?? null, m.escolas ?? null, dados.reta?.versao ?? ""] : []),
    ...(comFolha ? [m.magisterio ?? null, m.magisterio_efetivos ?? null, m.mes ?? null, m.vinculo_incerto == null ? "" : (m.vinculo_incerto ? "sim" : "não"),
      dados.periodo?.metodo ?? ""] : []),
  ]);
  return { cabecalho, linhas };
}

/** #825: a reta do IDEB contra o INSE, em texto (o n, o R² e o que ele quer dizer). */
export function textoReta(dados) {
  const r = dados?.reta;
  if (!r || r.r2 == null) return "";
  const r2 = r.r2.toLocaleString("pt-BR", { minimumFractionDigits: 2, maximumFractionDigits: 2 });
  return `A reta das ${r.n} redes da UF com ${r.min_escolas} escolas ou mais com IDEB e INSE: R² ${r2}. O INSE explica `
    + `${Math.round(r.r2 * 100)}% das diferenças de IDEB entre as redes; o resto, o resíduo, mistura a gestão com tudo o que o INSE não mede. `
    + `Rede com poucas escolas tem resíduo instável. Método ${r.versao}.`;
}

/** #825: o IDEB, o esperado e o INSE do município, para o cartão. */
export function textoEsperado(m) {
  if (m?.esperado == null) return "";
  const f = (v) => v.toLocaleString("pt-BR", { minimumFractionDigits: 2, maximumFractionDigits: 2 });
  // #921: de onde vem o IDEB da rede (o oficial do INEP ou a média das escolas)
  const origem = m.origem === "inep" ? " (oficial do INEP)" : m.origem === "media_escolas" ? " (média das escolas)" : "";
  return `IDEB ${f(m.ideb)}${origem}; o esperado pelo INSE ${f(m.inse)} seria ${f(m.esperado)} (${m.escolas} ${m.escolas === 1 ? "escola" : "escolas"})`;
}

/** O nome do arquivo exportado (sem extensão). */
export function nomeArquivo(dados) {
  if (!dados) return "mapa-uf";
  const rede = dados.rede && dados.rede !== "municipal" ? dados.rede : null;
  return ["mapa-uf", dados.uf, rede, dados.indicador, dados.etapa].filter(Boolean).join("-").toLowerCase();
}

/** O GeoJSON da malha com o valor e a classe nas propriedades. */
export function geojsonComValores(malha, dados) {
  const por = new Map((dados?.municipios ?? []).map((m) => [m.codigo_ibge, m]));
  return {
    type: "FeatureCollection",
    features: (malha?.features ?? []).map((f) => {
      const m = por.get(f.properties?.codigo_ibge ?? f.id) ?? {};
      return { ...f, properties: { ...f.properties, rede: dados?.rede ?? "municipal", indicador: dados?.indicador, etapa: dados?.etapa ?? null,
        valor: m.valor ?? null, classe: m.classe ?? null, classe_texto: textoClasse(dados, m.classe), versao: dados?.versao } };
    }),
  };
}

/** O endereço da tela com os filtros (a rede municipal, a padrão, fica de fora). */
export function endereco({ uf, rede = null, indicador, etapa }) {
  const q = new URLSearchParams();
  if (uf) q.set("uf", uf);
  if (rede && rede !== "municipal") q.set("rede", rede);
  if (indicador) q.set("indicador", indicador);
  if (etapa) q.set("etapa", etapa);
  const s = q.toString();
  return `/uf/mapa${s ? `?${s}` : ""}`;
}

// #826: as etapas do contexto do IDEB (o médio é da rede estadual).
const ETAPAS_CONTEXTO = { municipal: ["anos_iniciais", "anos_finais"], estadual: ["anos_iniciais", "anos_finais", "medio"] };

/**
 * O endereço do contexto do IDEB do município, na rede do mapa e, se o
 * indicador tem uma etapa do contexto, nela.
 */
export function enderecoContexto(dados, codigoIbge) {
  const rede = dados?.rede === "estadual" ? "estadual" : "municipal";
  const q = new URLSearchParams({ codigo_ibge: String(codigoIbge) });
  if (rede === "estadual") q.set("rede", rede);
  const e = dados?.etapa;
  if (e && e !== "anos_iniciais" && ETAPAS_CONTEXTO[rede].includes(e)) q.set("etapa", e);
  return `/municipio/contexto-ideb?${q}`;
}
