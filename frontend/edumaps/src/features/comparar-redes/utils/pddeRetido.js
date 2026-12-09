// #797 (DU-01 da P5/P6/P2): os textos e o CSV do bloco "PDDE retido pela
// pendência da prefeitura" na comparação de redes. A regra é a pdde-retido-v2
// (#810): a pendência e o devido e o pago do exercício escolhido.
import { brl, int } from "./comparar.js";
import { rotuloPorte } from "@/features/ranking-recorte/constants.js";

/** "2025", "2025 e 2024", "2025, 2024 e 2023" */
export function listaAnos(a = []) {
  if (a.length < 2) return a.join("");
  return `${a.slice(0, -1).join(", ")} e ${a[a.length - 1]}`;
}

const plural = (n, um, varios) => `${int(n)} ${n === 1 ? um : varios}`;

/** A frase da UF. */
export function textoResumoRetido(r) {
  if (!r) return "";
  const s = r.resumo || {};
  const onde = `Em ${r.uf}${r.porte ? ` (${rotuloPorte(r.porte).toLowerCase()})` : ""}`;
  if (!s.prefeituras) return `${onde}, nenhuma prefeitura tem escola municipal com pendência da prefeitura (EEx/EM) no PDDE Info e PDDE devido${r.exercicio ? ` no exercício de ${r.exercicio}` : ""}.`;
  const pago = s.pago > 0 ? `${brl(s.pago)} pagos (${brl(s.sem_pagar)} sem pagar)` : "nada pago";
  const ex = r.exercicio ? `, no exercício de ${r.exercicio}` : r.exercicios?.length ? `, no exercício da pendência (${listaAnos(r.exercicios)})` : "";
  return `${onde}, ${plural(s.prefeituras, "prefeitura tem", "prefeituras têm")} ${plural(s.escolas, "escola municipal", "escolas municipais")} `
    + `com pendência da prefeitura (EEx/EM) no PDDE Info: ${brl(s.devido)} devidos e ${pago}${ex}.`;
}

/** A pendência só da escola (UEx), de contexto: quase sempre em outras redes. */
export function textoUex(r) {
  const u = r?.resumo?.uex;
  if (!u?.escolas) return "";
  return `À parte, ${plural(u.escolas, "escola", "escolas")} com pendência só da escola (UEx), em ${plural(u.redes, "rede", "redes")}, `
    + `${u.escolas === 1 ? "tem" : "têm"} ${brl(u.sem_pagar)} sem pagar: essa pendência é da associação da escola, não da prefeitura.`;
}

/** A linha do país (sem o filtro de porte). */
export function textoPais(r) {
  const p = r?.pais;
  if (!p) return "";
  return `No país: ${plural(p.prefeituras, "prefeitura", "prefeituras")}, ${plural(p.escolas, "escola", "escolas")} e ${brl(p.sem_pagar)} sem pagar.`;
}

/** A coluna da UEx só aparece se alguma rede da lista tiver valor. */
export const temUexNaLista = (r) => (r?.redes || []).some((x) => x.uex_escolas > 0);

/** O CSV: as mesmas colunas da tela, com o método e o aviso no fim. */
export function tabelaRetido(r) {
  const cabecalho = ["Exercício", "Código IBGE", "Município", "Porte", "Escolas com pendência da prefeitura", "Escolas municipais",
    "Escolas sem pagamento", "Devido (R$)", "Pago (R$)", "Sem pagar (R$)", "Escolas com pendência só da UEx", "Sem pagar com pendência só da UEx (R$)"];
  const linhas = (r?.redes || []).map((x) => [r?.exercicio ?? "", x.codigo_ibge, x.municipio, rotuloPorte(x.porte), x.escolas, x.escolas_rede,
    x.escolas_sem_pagamento, x.devido, x.pago, x.sem_pagar, x.uex_escolas, x.uex_sem_pagar]);
  linhas.push([], [`Fonte: FNDE (PDDE Info e pagamentos do PDDE). Método ${r?.metodo}: a pendência e o devido e o pago do exercício ${r?.exercicio ?? listaAnos(r?.exercicios || [])}.`],
    [r?.aviso || ""]);
  if (textoSaiu(r)) linhas.push([textoSaiu(r)], [r?.aviso_saiu || ""]);
  return { cabecalho, linhas };
}

export const nomeCsvRetido = (r) => `pdde-retido-${r?.uf ?? "uf"}${r?.porte ? `-${r.porte}` : ""}${r?.exercicio ? `-${r.exercicio}` : ""}.csv`;

// #810 (DV-04 da P5/P6): as prefeituras do exercício anterior que saíram da
// lista sem o atrasado pago. "1 prefeitura com pendência da prefeitura em
// 2024 em AM não tem pendência em 2025; nas escolas dela, R$ 2.694.249,00 de
// 2024 seguem sem pagamento no dado do FNDE. No país, 59 prefeituras, com
// R$ 7.595.029,00 de 2024 sem pagamento."
export function textoSaiu(r) {
  const s = r?.resumo?.saiu, p = r?.pais?.saiu;
  if (!s && !p) return "";
  const partes = [];
  if (s?.prefeituras) {
    const um = s.prefeituras === 1;
    partes.push(`${plural(s.prefeituras, "prefeitura", "prefeituras")} com pendência da prefeitura em ${s.exercicio_anterior} em ${r.uf}`
      + ` ${um ? "não tem" : "não têm"} pendência em ${s.exercicio}; nas escolas ${um ? "dela" : "delas"}, ${brl(s.sem_pagar)} de ${s.exercicio_anterior} seguem sem pagamento no dado do FNDE.`);
  } else if (s) {
    partes.push(`Nenhuma prefeitura de ${r.uf} com pendência em ${s.exercicio_anterior} saiu da lista em ${s.exercicio}.`);
  }
  if (p?.prefeituras) partes.push(`No país, ${plural(p.prefeituras, "prefeitura", "prefeituras")}, com ${brl(p.sem_pagar)} de ${p.exercicio_anterior} sem pagamento.`);
  return partes.join(" ");
}
