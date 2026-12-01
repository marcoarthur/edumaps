// src/features/contexto-ideb/utils/contexto.js
// #692 (épico #689): funções puras da página "O contexto do IDEB".

export const ETAPAS = [
  { id: "anos_iniciais", label: "Anos iniciais" },
  { id: "anos_finais", label: "Anos finais" },
];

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

/** O endereço da página, para compartilhar. */
export function endereco({ codigoIbge, etapa }) {
  const q = new URLSearchParams();
  if (codigoIbge) q.set("codigo_ibge", String(codigoIbge));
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

/** O aviso do recorte das capitais grandes. */
export function textoRecorte(m) {
  if (m?.recorte !== "setores_das_escolas") return "";
  return `O município tem ${Number(m.n_setores_municipio).toLocaleString("pt-BR")} setores censitários, mais do que o mapa`
    + ` desenha (${Number(m.limite_setores).toLocaleString("pt-BR")}). Aparecem só os setores onde há escola da rede; os quintis são desses setores.`;
}
