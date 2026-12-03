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
