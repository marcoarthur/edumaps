// src/features/gestor/constants/influencia.js
//
// Parâmetros da camada de influência (metodologia `influencia-v1`,
// docs/analises/influencia.md §4) — espelham os raios materializados em
// clean.escola_influencia. A legenda precisa nomear cada raio com o grupo de
// indicadores a que serve, por isso a tabela de propósito vive aqui.
export const INFLUENCIA_RADII = [500, 1000, 2000];

// Cor estável por raio (menor → maior: azul escuro → violeta).
export const INFLUENCIA_COLORS = {
  500: "#1d4ed8",
  1000: "#0891b2",
  2000: "#7c3aed",
};

/** Rótulo curto do raio: 500 → "500 m", 1000 → "1 km", 2000 → "2 km". */
export function radiusLabel(m) {
  if (m === null || m === undefined || m === "") return "—";
  const n = Number(m);
  if (!Number.isFinite(n)) return "—";
  return n >= 1000 ? `${n / 1000} km` : `${n} m`;
}

/** Cor do raio (fallback cinza para raios fora da metodologia). */
export function radiusColor(m) {
  return INFLUENCIA_COLORS[Number(m)] ?? "#64748b";
}

/**
 * Conteúdo da cartela de um anel, desenhada sobre a própria geometria no mapa.
 *
 * Identifica o entorno — raio, leitura do entorno (Censo 2022) e área em km².
 * Pura e testável; o `InfluenciaMap` a converte em HTML do `divIcon`.
 */
export function ringCartela(props = {}) {
  return {
    label: radiusLabel(props.raio_m),
    entorno: entornoLabel(props.entorno),
    area: formatAreaKm2(props.area_km2),
    color: radiusColor(props.raio_m),
  };
}

// Para que serve cada raio nas leituras de território (§4 da metodologia),
// em palavras de quem usa (#1179, AI-03: sem o nome das bases).
export const INFLUENCIA_PURPOSE = {
  500: "O que fica a poucos passos: equipamentos e vias",
  1000: "O bairro: quem mora perto e o uso do solo",
  2000: "A região: queimadas e chuva",
};

/** Para que serve o raio (default genérico se não for um raio conhecido). */
export function radiusPurpose(m) {
  return INFLUENCIA_PURPOSE[Number(m)] ?? "Área de influência";
}

/** Formata um inteiro pt-BR; ausente vira "—" (ausência ≠ 0, #154). */
export function formatCount(value) {
  const n = Number(value);
  if (value === null || value === undefined || value === "" || !Number.isFinite(n)) {
    return "—";
  }
  return n.toLocaleString("pt-BR", { maximumFractionDigits: 0 });
}

/**
 * Densidade (hab/km²) no padrão pt-BR. Abaixo de 10 guarda 1 decimal (um "0"
 * cru seria lido como ausência); acima, arredonda (o banco já grava 2 casas).
 */
export function formatDensity(value) {
  const n = Number(value);
  if (value === null || value === undefined || value === "" || !Number.isFinite(n)) {
    return "—";
  }
  return n.toLocaleString("pt-BR", {
    minimumFractionDigits: 0,
    maximumFractionDigits: Math.abs(n) < 10 ? 1 : 0,
  });
}

/**
 * Leitura do entorno socioeconômico (Censo 2022) de um anel:
 * "5.362 hab · 6.867 hab/km²". Sem leitura (null), devolve "—" (#154).
 */
export function entornoLabel(entorno) {
  if (!entorno) return "—";
  const partes = [];
  const pop = formatCount(entorno.pop_total);
  const dens = formatDensity(entorno.densidade_pop_km2);
  if (pop !== "—") partes.push(`${pop} hab`);
  if (dens !== "—") partes.push(`${dens} hab/km²`);
  return partes.length ? partes.join(" · ") : "—";
}

/** Formata uma área em km² no padrão pt-BR. */
export function formatAreaKm2(value) {
  const n = Number(value);
  if (!Number.isFinite(n)) return "—";
  return `${n.toLocaleString("pt-BR", {
    minimumFractionDigits: 2,
    maximumFractionDigits: 4,
  })} km²`;
}

/** Formata um timestamp (ISO/Postgres) em data/hora pt-BR (ou null). */
export function formatComputedAt(value) {
  if (!value) return null;
  const d = new Date(value);
  if (Number.isNaN(d.getTime())) return String(value);
  return d.toLocaleString("pt-BR", { dateStyle: "short", timeStyle: "short" });
}

// #1179 (AI-01, D-AI-2): a leitura do entorno que a diretora usa para planejar.
// As proporções vêm em [0, 1]; a renda, em R$ por mês. A renda per capita não
// entra: o IBGE não a publica por setor.
export const LEITURAS_ENTORNO = [
  { id: "renda_resp_media", rotulo: "Renda média do responsável pelo domicílio", formato: "reais" },
  { id: "pct_analfabeto", rotulo: "Pessoas de 15 anos ou mais que não sabem ler e escrever", formato: "pct" },
  { id: "pct_agua_sem_rede", rotulo: "Domicílios sem água da rede geral", formato: "pct" },
  { id: "pct_esgoto_inadequado", rotulo: "Domicílios com esgoto inadequado (fossa rudimentar, vala, rio ou nenhum)", formato: "pct" },
  { id: "pct_lixo_inadequado", rotulo: "Domicílios sem coleta de lixo", formato: "pct" },
  { id: "pct_sem_banheiro", rotulo: "Domicílios sem banheiro de uso exclusivo", formato: "pct" },
];

function numero(v) {
  if (v === null || v === undefined || v === "") return null;
  const n = Number(v);
  return Number.isFinite(n) ? n : null;
}

/** Proporção em [0,1] → "12%"; abaixo de 1%, "menos de 1%"; ausente → "—". */
export function formatPct(value) {
  const n = numero(value);
  if (n === null) return "—";
  const p = n * 100;
  if (p > 0 && p < 0.5) return "menos de 1%";
  return `${Math.round(p).toLocaleString("pt-BR")}%`;
}

/** Reais por mês, sem centavos: "R$ 1.850"; ausente → "—". */
export function formatReais(value) {
  const n = numero(value);
  if (n === null) return "—";
  return `R$ ${Math.round(n).toLocaleString("pt-BR")}`;
}

/** As seis leituras do entorno de um raio, já formatadas ("—" sem dado). */
export function leiturasEntorno(entorno) {
  return LEITURAS_ENTORNO.map((l) => ({
    ...l,
    valor: l.formato === "reais" ? formatReais(entorno?.[l.id]) : formatPct(entorno?.[l.id]),
  }));
}

/**
 * A frase-resposta do raio escolhido (AI-02). Só diz o que tem dado; sem
 * leitura nenhuma, devolve null (a tela diz que não há leitura).
 */
export function fraseEntorno(raio, entorno) {
  if (!entorno) return null;
  const onde = `A até ${radiusLabel(raio)} da escola`;
  const partes = [];
  const pop = numero(entorno.pop_total);
  if (pop !== null) partes.push(`moram cerca de ${formatCount(pop)} pessoas`);
  const renda = numero(entorno.renda_resp_media);
  if (renda !== null) partes.push(`a renda média do responsável pelo domicílio é ${formatReais(renda)} por mês`);
  const agua = numero(entorno.pct_agua_sem_rede);
  if (agua !== null) partes.push(`${formatPct(agua)} dos domicílios não têm água da rede`);
  if (!partes.length) return null;
  const ultima = partes.pop();
  return `${onde}, ${partes.length ? `${partes.join("; ")}; e ${ultima}` : ultima} (Censo 2022 do IBGE).`;
}

/**
 * D-AI-3: parte do entorno sem dado (setor suprimido por sigilo do IBGE, ou
 * cobertura abaixo de 95%). Devolve o aviso ou null.
 */
export function avisoSigilo(entorno) {
  if (!entorno) return null;
  const cob = numero(entorno.cobertura_pct);
  const sup = numero(entorno.n_setores_suprimidos) ?? 0;
  if (sup <= 0 && (cob === null || cob >= 0.95)) return null;
  const quanto = cob !== null && cob < 0.95 ? ` (${formatPct(1 - cob)} da área)` : "";
  return `Parte do entorno${quanto} está sem dado: o IBGE não publica setores com poucos domicílios, por sigilo. Os números valem para o resto da área.`;
}
