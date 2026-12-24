// #1056 (AR-03): os anos do dinheiro da educação, numa frase, para o
// cabeçalho do documento do conselho. Cada bloco do dinheiro mostra o ano de
// referência quando há dado dele (#1060); senão, o último ano com dado.

/**
 * #1060 (SV-02): o ano dos repasses de uma rede: o de referência, quando há
 * linha dele; senão, o último com repasse.
 */
export function anoRepasse(t, ano = null) {
  const anos = (t?.linhas ?? []).map((l) => l.ano).filter(Number.isFinite);
  if (!anos.length) return undefined;
  return ano && anos.includes(ano) ? ano : Math.max(...anos);
}

const MESES = ["janeiro", "fevereiro", "março", "abril", "maio", "junho", "julho", "agosto", "setembro", "outubro", "novembro", "dezembro"];

/**
 * #1067 (TR-01): até que mês vai o ano dos repasses de uma rede, quando ele
 * não está completo na base ("até novembro", "até dezembro, parcial"); null
 * no ano completo ou sem a cobertura.
 */
export function coberturaRepasse(t, ano) {
  const c = (t?.cobertura ?? []).find((x) => x.ano === ano);
  if (!c || c.completo || !c.ate_mes) return null;
  const mes = MESES[c.ate_mes - 1];
  return c.mes_parcial ? `até ${mes}, parcial` : `até ${mes}`;
}

const lista = (xs) => (xs.length <= 1 ? xs.join("") : `${xs.slice(0, -1).join(", ")} e ${xs[xs.length - 1]}`);

/**
 * Os anos que o bloco do dinheiro mostra.
 * @param {object|null} dinheiro  resposta de /api/rede/dinheiro
 * @param {object|null} execucao  resposta de /api/rede/dinheiro/execucao
 * @param {object|null} fnde      resposta da adimplência do PDDE
 * @param {number|null} ano        o ano de referência (#1060)
 */
export function anosDinheiro(dinheiro, execucao, fnde, ano = null) {
  const repasses = [...new Set((dinheiro?.totais ?? [])
    .map((t) => anoRepasse(t, ano))
    .filter(Number.isFinite))].sort((a, b) => b - a);
  // #1067: o ano aberto diz até que mês vai (o da primeira rede que o tem)
  const ate = {};
  for (const t of dinheiro?.totais ?? []) {
    const a = anoRepasse(t, ano);
    const c = Number.isFinite(a) ? coberturaRepasse(t, a) : null;
    if (c && !ate[a]) ate[a] = c;
  }
  const exec = [];
  for (const e of execucao?.execucao ?? []) {
    const x = e.execucao;
    if (!x?.exercicio) continue;
    const t = x.fechado ? `${x.exercicio} (fechada)` : `${x.exercicio} (até o ${x.bimestre}º bimestre)`;
    if (!exec.includes(t)) exec.push(t);
  }
  return { repasses, ate, execucao: exec, pdde: fnde?.ano ?? null, ano: ano ?? null };
}

/** A frase do cabeçalho; null sem nenhum ano. */
export function textoAnosDinheiro(a) {
  if (!a) return null;
  const partes = [];
  if (a.repasses?.length) partes.push(`os repasses de ${lista(a.repasses.map((r) => (a.ate?.[r] ? `${r} (${a.ate[r]})` : String(r))))}`);
  if (a.execucao?.length) partes.push(`a execução de ${lista(a.execucao)}`);
  if (a.pdde) partes.push(`o PDDE de ${a.pdde}`);
  if (!partes.length) return null;
  // #1060: com o ano de referência, a frase diz se o dinheiro é dele
  const anos = [...(a.repasses ?? []), ...(a.execucao ?? []).map((x) => parseInt(x, 10)), ...(a.pdde ? [a.pdde] : [])];
  const abre = !a.ano ? "O dinheiro, no último ano com dado"
    : anos.every((x) => x === a.ano) ? `O dinheiro também é de ${a.ano}`
    : `O dinheiro, de ${a.ano} quando já há dado; senão, do último ano com dado`;
  return `${abre}: ${partes.join("; ")}.`;
}
