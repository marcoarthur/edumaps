// src/features/comparar-redes/utils/comparar.js
// #648 (QG-04 da P5): funções puras da página de comparar redes.

export const ETAPAS = [
  { id: "anos_iniciais", label: "Anos iniciais" },
  { id: "anos_finais", label: "Anos finais" },
];

const MESES = ["jan", "fev", "mar", "abr", "mai", "jun", "jul", "ago", "set", "out", "nov", "dez"];

export const brl = (v) => (v == null ? "—" : `R$ ${Math.round(v).toLocaleString("pt-BR")}`);
export const pct = (v) => (v == null ? "—" : `${Number(v).toLocaleString("pt-BR", { maximumFractionDigits: 1 })}%`);
export const dec = (v) => (v == null ? "—" : Number(v).toLocaleString("pt-BR", { minimumFractionDigits: 1, maximumFractionDigits: 1 }));
export const int = (v) => (v == null ? "—" : Number(v).toLocaleString("pt-BR"));

/** O IDEB da rede na etapa, ou null. */
export function idebDa(rede, etapa) {
  return rede?.ideb?.[etapa]?.ideb ?? null;
}

/** O ano da rede tem os 12 meses por escola e nenhum pela metade. */
export function anoCompleto(rede) {
  return (rede.meses ?? 0) >= 12 && !(rede.meses_incompletos ?? []).length;
}

/**
 * Os avisos de comparação de uma rede, em frases curtas: meses que faltam
 * ou vieram pela metade (a folha por aluno fica abaixo da real), ano não
 * comparável ao anterior, sem DCA do Fundeb.
 */
export function avisos(rede) {
  const a = [];
  if ((rede.meses ?? 0) < 12) a.push(`${rede.meses ?? 0} de 12 meses por escola`);
  const inc = rede.meses_incompletos ?? [];
  if (inc.length) a.push(`pela metade: ${inc.map((m) => MESES[m - 1]).join(", ")}`);
  if (rede.comparavel_ano_anterior === false) a.push("declaração mudou no ano");
  if (rede.fundeb_parte_70 == null) a.push("sem DCA do Fundeb no ano");
  return a;
}

const VALOR = {
  municipio: (r) => r.municipio ?? "",
  matriculas: (r) => r.matriculas,
  folha_por_aluno: (r) => r.folha_por_aluno,
  fundeb_parte_70: (r) => r.fundeb_parte_70,
  abaixo_piso: (r) => r.abaixo_piso,
  anos_iniciais: (r) => idebDa(r, "anos_iniciais"),
  anos_finais: (r) => idebDa(r, "anos_finais"),
  meses: (r) => r.meses,
};

/**
 * Ordena as redes pela coluna; vazios sempre no fim, nos dois sentidos.
 * @param {Array<object>} redes
 * @param {string} coluna
 * @param {"asc"|"desc"} sentido
 */
export function ordenar(redes, coluna, sentido = "desc") {
  const v = VALOR[coluna] ?? VALOR.folha_por_aluno;
  const s = sentido === "asc" ? 1 : -1;
  return [...(redes ?? [])].sort((a, b) => {
    const x = v(a), y = v(b);
    if (x == null && y == null) return 0;
    if (x == null) return 1;
    if (y == null) return -1;
    if (typeof x === "string") return s * x.localeCompare(y, "pt-BR");
    return s * (x - y);
  });
}

/**
 * A leitura da tabela numa frase: a faixa da folha por aluno entre as redes
 * com folha e quantas têm mês faltando ou pela metade (folha abaixo da real).
 */
export function resumo(dados) {
  const base = (dados?.redes ?? []).filter((r) => r.folha_por_aluno != null);
  if (base.length < 2) return "";
  const ord = ordenar(base, "folha_por_aluno", "desc");
  const [maior, menor] = [ord[0], ord[ord.length - 1]];
  const vezes = menor.folha_por_aluno > 0 ? maior.folha_por_aluno / menor.folha_por_aluno : null;
  const inc = base.filter((r) => !anoCompleto(r)).length;
  return `Entre as ${base.length} redes com folha, a folha por aluno vai de ${brl(menor.folha_por_aluno)} (${menor.municipio})`
    + ` a ${brl(maior.folha_por_aluno)} (${maior.municipio})${vezes ? `, ${dec(vezes)} vez${vezes >= 2 ? "es" : ""} a menor` : ""}.`
    + (inc ? ` ${inc === base.length ? "Todas têm" : `${inc} ${inc > 1 ? "têm" : "tem"}`} mês faltando ou pela metade no ano: nelas, a folha por aluno fica abaixo da real.` : "");
}

/** Raio do ponto pela matrícula (área proporcional), de 4 a 14 px. */
export function raio(matriculas, max) {
  if (!matriculas || !max) return 4;
  return 4 + 10 * Math.sqrt(matriculas / max);
}

/** O endereço da página com os filtros. */
export function endereco({ uf, ano, porte, etapa }) {
  const q = new URLSearchParams();
  if (uf) q.set("uf", uf);
  if (ano) q.set("ano", String(ano));
  if (porte) q.set("porte", porte);
  if (etapa && etapa !== "anos_iniciais") q.set("etapa", etapa);
  return `/municipio/comparar-redes?${q}`;
}
