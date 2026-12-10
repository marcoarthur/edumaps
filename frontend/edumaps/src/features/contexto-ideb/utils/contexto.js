// src/features/contexto-ideb/utils/contexto.js
// #692 (épico #689): funções puras da página "O contexto do IDEB".

export const ETAPAS = [
  { id: "anos_iniciais", label: "Anos iniciais" },
  { id: "anos_finais", label: "Anos finais" },
  { id: "medio", label: "Ensino médio" },
];

// #826: as redes e as etapas de cada uma (o ensino médio é da estadual).
export const REDES = [
  { id: "municipal", label: "Rede municipal", escolas: ["escola municipal", "escolas municipais"] },
  { id: "estadual", label: "Rede estadual", escolas: ["escola estadual", "escolas estaduais"] },
];
const ETAPAS_REDE = { municipal: ["anos_iniciais", "anos_finais"], estadual: ["anos_iniciais", "anos_finais", "medio"] };

/** As etapas da rede, na ordem do seletor. */
export function etapasDaRede(rede = "municipal") {
  const ids = ETAPAS_REDE[rede] ?? ETAPAS_REDE.municipal;
  return ETAPAS.filter((e) => ids.includes(e.id));
}

/** "16 escolas estaduais" / "1 escola municipal". */
export function textoEscolasRede(n, rede = "municipal") {
  const r = REDES.find((x) => x.id === rede) ?? REDES[0];
  return `${n} ${n === 1 ? r.escolas[0] : r.escolas[1]}`;
}

const dec2 = (v) => Number(v).toLocaleString("pt-BR", { minimumFractionDigits: 2, maximumFractionDigits: 2 });

/** ρ com sinal ("+0,63", "−0,50", "0,00"); "—" sem valor. */
export function textoRho(v) {
  if (v == null) return "—";
  const t = dec2(Math.abs(v));
  return v > 0 ? `+${t}` : v < 0 ? `−${t}` : t;
}

/** O intervalo de 95% ("−0,72 a −0,15"). */
export function textoIc(ic) {
  if (!ic || ic[0] == null || ic[1] == null) return "—";
  return `${textoRho(ic[0])} a ${textoRho(ic[1])}`;
}

const TIPOS = {
  positiva: "Positiva",
  negativa: "Negativa",
  nula: "Nula",
  sem_dado: "Sem dado suficiente",
  sem_variacao: "Sem variação entre as escolas",
  a_carregar: "Dado a carregar",
};

/** O tipo da relação em texto, com a força quando houver ("Positiva, forte"). */
export function rotuloTipo(f) {
  const base = TIPOS[f?.tipo] ?? f?.tipo ?? "";
  return f?.forca ? `${base}, ${f.forca}` : base;
}

/** Se a direção confirma a literatura. */
export function textoConfirma(f) {
  if (f?.confirma == null) return "";
  return f.confirma ? "confirma a literatura" : "contraintuitiva";
}

/** A direção que a literatura espera, em texto. */
export function textoEsperado(f) {
  if (f?.esperado == null) return "";
  return f.esperado > 0 ? "sobe com o IDEB" : "desce com o IDEB";
}

/** O fator tem gráfico (coeficiente e intervalo). */
export function temIntervalo(f) {
  return f?.rho != null && f?.ic95?.[0] != null && f?.ic95?.[1] != null;
}

/** A escala de −1 a 1 do gráfico em pixels. */
export function escalaIntervalo(x0, x1) {
  return (v) => x0 + ((Math.max(-1, Math.min(1, v)) + 1) / 2) * (x1 - x0);
}

/** Os grupos da resposta, cada um com os seus fatores, na ordem da API. */
export function gruposComFatores(dados) {
  const fatores = dados?.fatores ?? [];
  return (dados?.grupos ?? []).map((g) => ({ ...g, fatores: fatores.filter((f) => f.grupo === g.id) }))
    .filter((g) => g.fatores.length);
}

const FONTES_ANO = {
  ideb: "IDEB",
  inse: "INSE",
  distorcao: "distorção idade-série",
  censo_escolar: "Censo Escolar",
  censo_demografico: "Censo Demográfico (setores)",
};

/** Os anos de cada fonte ("IDEB 2023 · INSE 2023 · …"). */
export function textoAnos(anos) {
  return Object.entries(FONTES_ANO)
    .filter(([k]) => anos?.[k] != null)
    .map(([k, r]) => `${r} ${anos[k]}`)
    .join(" · ");
}

/** O endereço da página, para compartilhar (a rede municipal fica de fora). */
export function endereco({ codigoIbge, etapa, rede = "municipal" }) {
  const q = new URLSearchParams();
  if (codigoIbge) q.set("codigo_ibge", String(codigoIbge));
  if (rede && rede !== "municipal") q.set("rede", rede);
  if (etapa && etapa !== "anos_iniciais") q.set("etapa", etapa);
  const s = q.toString();
  return `/municipio/contexto-ideb${s ? `?${s}` : ""}`;
}

/** Os municípios cujo nome contém o termo (sem acento, sem caixa), até `max`. */
export function filtrarMunicipios(lista, termo, max = 12) {
  const norm = (s) => String(s ?? "").normalize("NFD").replace(/[̀-ͯ]/g, "").toLowerCase();
  const t = norm(termo).trim();
  if (!t) return [];
  return (lista ?? []).filter((m) => norm(m.no_municipio).includes(t)).slice(0, max);
}

// --- #693: o mapa da rede no território -------------------------------------

export const INDICADORES = [
  { id: "renda_media", label: "Renda média do responsável", formato: "brl" },
  { id: "pct_preta", label: "% de pessoas pretas", formato: "pct" },
  { id: "pct_analfabeto_15mais", label: "% de analfabetos (15 anos ou mais)", formato: "pct" },
  { id: "pct_esgoto_inadequado", label: "% de domicílios com esgoto inadequado", formato: "pct" },
  { id: "pct_agua_sem_rede", label: "% de domicílios sem água da rede", formato: "pct" },
];

/** Um valor do indicador em texto ("R$ 2.155", "12,3%"); "sem dado" quando ausente. */
export function formatarIndicador(id, v) {
  if (v == null) return "sem dado";
  const f = INDICADORES.find((i) => i.id === id)?.formato;
  if (f === "brl") return `R$ ${Math.round(v).toLocaleString("pt-BR")}`;
  return `${(v * 100).toLocaleString("pt-BR", { maximumFractionDigits: 1 })}%`;
}

// Escala sequencial de um tom (claro → escuro), 5 classes.
export const CORES_CLASSE = ["#dbeafe", "#93c5fd", "#60a5fa", "#2563eb", "#1e3a8a"];
export const COR_SEM_DADO = "#e5e7eb";

/** A cor do setor pela classe (1 a 5); cinza sem dado. */
export function corClasse(classe) {
  return classe >= 1 && classe <= 5 ? CORES_CLASSE[classe - 1] : COR_SEM_DADO;
}

/** As 5 faixas da legenda pelos quintis do município ("até R$ 2.134", …, "acima de R$ 5.910"). */
export function legendaQuintis(cortes, id) {
  if (!cortes?.length || cortes.some((c) => c == null)) return [];
  const t = (v) => formatarIndicador(id, v);
  return [
    { classe: 1, texto: `até ${t(cortes[0])}` },
    { classe: 2, texto: `${t(cortes[0])} a ${t(cortes[1])}` },
    { classe: 3, texto: `${t(cortes[1])} a ${t(cortes[2])}` },
    { classe: 4, texto: `${t(cortes[2])} a ${t(cortes[3])}` },
    { classe: 5, texto: `acima de ${t(cortes[3])}` },
  ];
}

const CLASSES_ESCOLA = {
  media_ou_acima: "IDEB na média da rede ou acima",
  abaixo: "IDEB abaixo da média da rede",
  sem_ideb: "Sem IDEB nesta etapa",
};

/** A classe da escola em texto. */
export function textoClasseEscola(classe) {
  return CLASSES_ESCOLA[classe] ?? "";
}

// --- #827: os quintis do IDEB nos pontos e as divisões do município --------

// Os quintis do IDEB da rede: do quinto mais baixo (claro) ao mais alto (escuro).
export const CORES_QUINTIL = ["#fed7aa", "#fdba74", "#fb923c", "#ea580c", "#9a3412"];
/** A cor da escola pelo quintil do IDEB (1 a 5); cinza sem IDEB. */
export function corQuintil(q) {
  return q >= 1 && q <= 5 ? CORES_QUINTIL[q - 1] : "#d1d5db";
}

/** As 5 faixas do IDEB da rede ("até 5,3", …, "acima de 6,0"). */
export function legendaQuintisIdeb(cortes) {
  if (!cortes?.length || cortes.some((c) => c == null)) return [];
  const t = (v) => v.toLocaleString("pt-BR", { minimumFractionDigits: 1, maximumFractionDigits: 2 });
  return [
    { quintil: 1, texto: `até ${t(cortes[0])} (o quinto mais baixo)` },
    { quintil: 2, texto: `${t(cortes[0])} a ${t(cortes[1])}` },
    { quintil: 3, texto: `${t(cortes[1])} a ${t(cortes[2])}` },
    { quintil: 4, texto: `${t(cortes[2])} a ${t(cortes[3])}` },
    { quintil: 5, texto: `acima de ${t(cortes[3])} (o quinto mais alto)` },
  ];
}

// A parte das escolas abaixo da média: de pouca (claro) a quase todas (escuro).
export const CORES_AREA = ["#f5f3ff", "#ddd6fe", "#a78bfa", "#7c3aed", "#4c1d95"];
/** A cor da área pela classe (1 a 5); cinza abaixo do mínimo. */
export function corArea(classe) {
  return classe >= 1 && classe <= 5 ? CORES_AREA[classe - 1] : COR_SEM_DADO;
}
export const LEGENDA_AREAS = [
  { classe: 1, texto: "até 20% abaixo da média" },
  { classe: 2, texto: "20% a 40%" },
  { classe: 3, texto: "40% a 60%" },
  { classe: 4, texto: "60% a 80%" },
  { classe: 5, texto: "80% ou mais abaixo da média" },
];

const pct = (p) => `${Math.round(p * 100)}%`;
/** O texto da área (tooltip e tabela). */
export function textoArea(a, minimo) {
  if (!a) return "";
  if (!a.colorida) {
    const n = a.n_ideb === 1 ? "1 escola" : `${a.n_ideb} escolas`;
    return `${a.nome}: ${n} com IDEB, menos que o mínimo de ${minimo} para a cor`;
  }
  return `${a.nome}: ${a.abaixo} de ${a.n_ideb} escolas com IDEB abaixo da média da rede (${pct(a.prop_abaixo)})`;
}

/** As áreas com cor, da maior parte abaixo da média para a menor. */
export function areasOrdenadas(divisoes) {
  return (divisoes?.areas?.features ?? []).map((f) => f.properties).filter((a) => a.colorida)
    .sort((x, y) => y.prop_abaixo - x.prop_abaixo || y.n_ideb - x.n_ideb || x.nome.localeCompare(y.nome, "pt-BR"));
}

/** O nível em texto, no singular ("distrito"). */
export function nivelSingular(nivel) {
  return { distrito: "distrito", subdistrito: "subdistrito", bairro: "bairro" }[nivel] ?? "área";
}

/** O CSV das áreas do nível (todas, com e sem cor). */
export function tabelaAreas(mapa) {
  const d = mapa?.divisoes;
  const cabecalho = ["codigo_ibge", "rede", "etapa", "edicao_ideb", "nivel", "codigo_area", "area", "escolas", "escolas_com_ideb",
    "abaixo_da_media", "parte_abaixo", "com_cor", "minimo"];
  const linhas = (d?.areas?.features ?? []).map(({ properties: a }) => [mapa.codigo_ibge, mapa.rede ?? "municipal", mapa.etapa, mapa.edicao_ideb,
    d.nivel, a.codigo, a.nome, a.n_escolas, a.n_ideb, a.abaixo, a.prop_abaixo, a.colorida ? "sim" : "não", d.minimo]);
  return { cabecalho, linhas };
}
export function nomeCsvAreas(mapa) {
  return `areas-ideb-${mapa?.codigo_ibge ?? "rede"}${sufixoRede(mapa)}-${mapa?.etapa ?? ""}-${mapa?.divisoes?.nivel ?? ""}.csv`;
}

/** O aviso do recorte das capitais grandes. */
export function textoRecorte(m) {
  if (m?.recorte !== "setores_das_escolas") return "";
  return `O município tem ${Number(m.n_setores_municipio).toLocaleString("pt-BR")} setores censitários, mais do que o mapa`
    + ` desenha (${Number(m.limite_setores).toLocaleString("pt-BR")}). Aparecem só os setores onde há escola da rede; os quintis são desses setores.`;
}

// --- #694: os extremos da rede ----------------------------------------------

const num = (v, casas = 1) => Number(v).toLocaleString("pt-BR", { minimumFractionDigits: casas, maximumFractionDigits: casas });

/** A comparação dos grupos num fator ("2,5 vezes", "−8,4 p.p.", "+0,8 pontos"). */
export function textoComparacao(c) {
  if (c?.valor == null) return "—";
  if (c.medida === "razao") return `${num(c.valor, 1)} ${c.valor === 1 ? "vez" : "vezes"}`;
  const s = c.valor > 0 ? "+" : c.valor < 0 ? "−" : "";
  return `${s}${num(Math.abs(c.valor), 1)} ${c.unidade}`;
}

/** O valor de um fator numa escola ("R$ 4.106", "3,5%", "5,90"). */
export function valorFator(id, v) {
  if (v == null) return "—";
  if (id === "renda_media") return `R$ ${Math.round(v).toLocaleString("pt-BR")}`;
  if (id === "inse") return num(v, 2);
  if (id === "distorcao") return `${num(v, 1)}%`;
  return `${num(v * 100, 1)}%`;
}

/** A frase-resumo: as duas maiores diferenças entre as maiores e as menores notas. */
export function fraseExtremos(x) {
  const comp = (x?.comparacao ?? []).filter((c) => c.valor != null);
  if (!x?.n_por_lado || !comp.length) return "";
  const peso = (c) => (c.medida === "razao" ? Math.abs(Math.log(c.valor)) * 40 : Math.abs(c.valor) / (c.unidade === "pontos" ? 0.05 : 1));
  const top = [...comp].sort((a, b) => peso(b) - peso(a)).slice(0, 2);
  const parte = (c) => {
    const r = c.rotulo.charAt(0).toLowerCase() + c.rotulo.slice(1);
    if (c.medida === "razao") return `${r} das escolas de maior IDEB é ${num(c.valor, 1)} ${c.valor === 1 ? "vez" : "vezes"} a das de menor`;
    const dir = c.valor > 0 ? "maior" : "menor";
    return `${r} é ${num(Math.abs(c.valor), 1)} ${c.unidade} ${dir} nas de maior IDEB`;
  };
  return `Entre as ${x.n_por_lado} escolas de maior e as ${x.n_por_lado} de menor IDEB da rede: ${top.map(parte).join("; ")}.`;
}

/** O quadro dos extremos para o CSV: uma linha por escola, com o grupo, e as linhas da comparação. */
export function tabelaExtremos(dados) {
  const x = dados?.extremos;
  const ids = (x?.comparacao ?? []).map((c) => c.id);
  const cabecalho = ["codigo_ibge", "etapa", "grupo", "co_entidade", "escola", "ideb", ...ids, "versao"];
  const esc = (g, lista) => (lista ?? []).map((e) => [dados.codigo_ibge, dados.etapa, g, e.co_entidade, e.escola, e.ideb, ...ids.map((i) => e[i]), dados.versao]);
  const comp = ["media_maiores", "media_menores", "comparacao"].map((k) => [dados.codigo_ibge, dados.etapa, k, "", "", "",
    ...(x?.comparacao ?? []).map((c) => (k === "comparacao" ? textoComparacao(c) : c[k])), dados.versao]);
  // #706: a nota sobre a cor, quando há
  const nota = dados?.aviso_cor ? [[dados.codigo_ibge, dados.etapa, "nota", "", dados.aviso_cor, "", ...ids.map(() => ""), dados.versao]] : [];
  return { cabecalho, linhas: [...esc("maiores", x?.maiores), ...esc("menores", x?.menores), ...comp, ...nota] };
}

/** O nome do arquivo do CSV dos extremos. */
export function nomeCsvExtremos(dados) {
  return `extremos-ideb-${dados?.codigo_ibge ?? "rede"}${sufixoRede(dados)}-${dados?.etapa ?? ""}.csv`;
}

const sufixoRede = (dados) => (dados?.rede && dados.rede !== "municipal" ? `-${dados.rede}` : "");

// --- #695: a rede entre as redes --------------------------------------------

const pct0 = (p) => `${Math.round(p * 100)}%`;

/** A frase de um fator entre as redes ("Em 90% das 77 redes, a renda … acompanha o IDEB na direção esperada; …"). */
export function fraseFatorRedes(f, uf) {
  if (!f?.n_redes) return "Nenhuma rede do grupo tem este fator calculado.";
  const r = f.rotulo.charAt(0).toLowerCase() + f.rotulo.slice(1);
  const dir = f.esperado > 0 ? "sobe com o IDEB" : "desce com o IDEB";
  const alem = f.parte_resiste_inse != null && f.n_com_parcial
    ? ` Das ${f.n_com_parcial} redes com relação clara, em ${pct0(f.parte_resiste_inse)} ela resiste ao INSE.` : "";
  return `Em ${pct0(f.parte_sinal_esperado)} das ${f.n_redes} redes${uf ? ` de ${uf}` : ""}, ${r} ${dir}, como esperado;`
    + ` em ${pct0(f.parte_confirma)} a relação é clara (o intervalo não cruza o zero).${alem}`;
}

/** A posição da rede no grupo ("acima de 62% das redes"). */
export function textoPosicao(f) {
  if (!f?.rede) return "a rede não entra neste fator (menos de 15 escolas com o dado)";
  return `ρ ${textoRho(f.rede.rho)}: maior que o de ${pct0(f.rede.percentil)} das redes`;
}

// --- #696: o CSV da síntese da rede -----------------------------------------

/** A síntese da rede para o CSV: uma linha por fator, mais uma por item de infraestrutura. */
export function tabelaSintese(dados) {
  const cabecalho = ["codigo_ibge", "etapa", "grupo", "fator", "rotulo", "n_escolas", "rho_spearman", "pearson", "ic95_inferior", "ic95_superior",
    "tipo", "forca", "direcao_esperada", "confirma_literatura", "rho_parcial_inse", "ic95_parcial_inferior", "ic95_parcial_superior",
    "n_escolas_parcial", "tipo_parcial", "no_limite", "no_limite_parcial", "ano_dado", "versao_contexto"];
  const linhas = (dados?.fatores ?? []).map((f) => [dados.codigo_ibge, dados.etapa, f.grupo, f.id, f.rotulo, f.n ?? null, f.rho ?? null,
    f.pearson ?? null, f.ic95?.[0] ?? null, f.ic95?.[1] ?? null, f.tipo, f.forca ?? "", f.esperado ?? null,
    f.confirma == null ? "" : f.confirma ? "sim" : "não",
    f.parcial?.rho ?? null, f.parcial?.ic95?.[0] ?? null, f.parcial?.ic95?.[1] ?? null, f.parcial?.n ?? null, f.parcial?.tipo ?? "",
    f.no_limite == null ? "" : f.no_limite ? "sim" : "não", f.parcial?.no_limite == null ? "" : f.parcial.no_limite ? "sim" : "não",
    f.ano ?? null, dados.versao]);
  for (const i of dados?.itens_infraestrutura ?? []) {
    linhas.push([dados.codigo_ibge, dados.etapa, "gestao", `item:${i.id}`, `Item de infraestrutura: ${i.id}`, i.n ?? null, i.rho ?? null,
      null, null, null, i.rho == null ? "sem_dado" : "", "", 1, "", null, null, null, null, "", "", "", dados.anos?.censo_escolar ?? null, dados.versao]);
  }
  // #706: a nota sobre a cor, quando há
  if (dados?.aviso_cor) {
    linhas.push([dados.codigo_ibge, dados.etapa, "", "nota", dados.aviso_cor, ...Array(cabecalho.length - 6).fill(""), dados.versao]);
  }
  // #826: a rede, na última coluna (as de antes não mudam de lugar)
  const rede = dados?.rede ?? "municipal";
  return { cabecalho: [...cabecalho, "rede"], linhas: linhas.map((l) => [...l, rede]) };
}

/** O nome do arquivo do CSV da síntese. */
export function nomeCsvSintese(dados) {
  return `contexto-ideb-${dados?.codigo_ibge ?? "rede"}${sufixoRede(dados)}-${dados?.etapa ?? ""}.csv`;
}

/** As fontes da tela do contexto do IDEB. */
export function fontesContexto(fontes) {
  return (fontes ?? []).filter((f) => (f.telas ?? []).includes("contexto_ideb") || (f.telas ?? []).includes("base_analise"));
}

// --- #707: além do INSE (a correlação parcial) ------------------------------

const TIPOS_PARCIAL = {
  resiste: "resiste ao INSE",
  some: "some com o INSE",
  inverte: "inverte com o INSE",
  nula_antes: "já era nula",
  sem_dado: "sem dado de INSE suficiente",
};

/** O fator tem a parcial com coeficiente e intervalo. */
export function temParcial(f) {
  return f?.parcial?.rho != null && f?.parcial?.ic95?.[0] != null && f?.parcial?.ic95?.[1] != null;
}

/** A parcial em texto ("além do INSE: ρ −0,01 (−0,21 a +0,23), some com o INSE"). */
export function textoParcial(f) {
  const p = f?.parcial;
  if (!p) return "";
  if (p.rho == null) return `além do INSE: ${TIPOS_PARCIAL[p.tipo] ?? "—"}`;
  return `além do INSE: ρ ${textoRho(p.rho)} (${textoIc(p.ic95)}), ${TIPOS_PARCIAL[p.tipo] ?? p.tipo}${p.no_limite ? " · no limite" : ""}`;
}

/** O tipo da parcial em texto curto, para a tabela. */
export function rotuloTipoParcial(f) {
  return f?.parcial ? `${TIPOS_PARCIAL[f.parcial.tipo] ?? f.parcial.tipo ?? ""}${f.parcial.no_limite ? " · no limite" : ""}` : "";
}

// --- #708: no limite --------------------------------------------------------

export const TEXTO_NO_LIMITE = "o intervalo encosta no zero: o tipo pode mudar com outra reamostragem";
