// #762 (DE-05): de quem é a pendência no FNDE e de que exercício. A da UEx é
// da associação da escola; a da EEx/EM, da prefeitura ou secretaria (a rede).
export function donosPendencia(e) {
  const d = [];
  if (e?.pendencia_uex) d.push("da escola (UEx)");
  if (e?.pendencia_eex) d.push("da rede (EEx/EM)");
  return d;
}

// "há pendência da escola (UEx), exercício 2024" · "—" sem pendência.
export function textoPendencia(e) {
  if (!e?.pendencia_atual) return "—";
  const d = donosPendencia(e);
  const ex = e.pendencia_exercicio ? `, exercício ${e.pendencia_exercicio}` : "";
  return d.length ? `há pendência ${d.join(" e ")}${ex}` : `há pendência${ex}`;
}

// #788 (DT-01): o PDDE devido e o pago no exercício da pendência, pelo dono.
function brl(v) {
  return Number(v ?? 0).toLocaleString("pt-BR", { style: "currency", currency: "BRL" });
}

// A linha da prefeitura (EEx/EM) numa frase: "47 escola(s) com pendência da
// prefeitura: R$ 247.072,00 devidos em 2025, nada pago." · null sem escola.
export function textoRetido(retido) {
  const l = (retido?.linhas ?? []).find((x) => x.dono === "eex");
  if (!l?.escolas) return null;
  const ex = retido.exercicios?.length ? ` em ${retido.exercicios.join(", ")}` : "";
  const pago = l.pago > 0 ? `${brl(l.pago)} pagos (${brl(l.sem_pagar)} sem pagar)` : "nada pago";
  return `${l.escolas} escola(s) com pendência da prefeitura: ${brl(l.devido)} devidos${ex}, ${pago}.`;
}

// O valor da escola na lista: "devido R$ 3.500,00, pago R$ 0,00" · "" sem registro.
export function textoValorEscola(e) {
  if (e?.devido === null || e?.devido === undefined) return "";
  return `devido ${brl(e.devido)}, pago ${brl(e.pago)}`;
}
