// #1056 (AR-03): os anos do dinheiro da educação, numa frase, para o
// cabeçalho do documento do conselho. Cada bloco do dinheiro mostra o último
// ano com dado, que pode não ser o ano de referência das outras seções.

const lista = (xs) => (xs.length <= 1 ? xs.join("") : `${xs.slice(0, -1).join(", ")} e ${xs[xs.length - 1]}`);

/**
 * Os anos que o bloco do dinheiro mostra.
 * @param {object|null} dinheiro  resposta de /api/rede/dinheiro
 * @param {object|null} execucao  resposta de /api/rede/dinheiro/execucao
 * @param {object|null} fnde      resposta da adimplência do PDDE
 */
export function anosDinheiro(dinheiro, execucao, fnde) {
  const repasses = [...new Set((dinheiro?.totais ?? [])
    .map((t) => Math.max(...(t.linhas ?? []).map((l) => l.ano).filter(Number.isFinite)))
    .filter(Number.isFinite))].sort((a, b) => b - a);
  const exec = [];
  for (const e of execucao?.execucao ?? []) {
    const x = e.execucao;
    if (!x?.exercicio) continue;
    const t = x.fechado ? `${x.exercicio} (fechada)` : `${x.exercicio} (até o ${x.bimestre}º bimestre)`;
    if (!exec.includes(t)) exec.push(t);
  }
  return { repasses, execucao: exec, pdde: fnde?.ano ?? null };
}

/** A frase do cabeçalho; null sem nenhum ano. */
export function textoAnosDinheiro(a) {
  if (!a) return null;
  const partes = [];
  if (a.repasses?.length) partes.push(`os repasses de ${lista(a.repasses.map(String))}`);
  if (a.execucao?.length) partes.push(`a execução de ${lista(a.execucao)}`);
  if (a.pdde) partes.push(`o PDDE de ${a.pdde}`);
  return partes.length ? `O dinheiro, no último ano com dado: ${partes.join("; ")}.` : null;
}
