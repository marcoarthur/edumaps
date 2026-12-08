// #797 (DU-01 da P5/P6/P2): os textos e o CSV do bloco "PDDE retido pela
// pendência da prefeitura" na comparação de redes. A regra é a pdde-retido-v1
// (#788): o devido e o pago no exercício da pendência de cada escola.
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
  if (!s.prefeituras) return `${onde}, nenhuma prefeitura tem escola municipal com pendência da prefeitura (EEx/EM) no PDDE Info e PDDE devido.`;
  const pago = s.pago > 0 ? `${brl(s.pago)} pagos (${brl(s.sem_pagar)} sem pagar)` : "nada pago";
  const ex = r.exercicios?.length ? `, no exercício da pendência (${listaAnos(r.exercicios)})` : "";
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
  const cabecalho = ["Código IBGE", "Município", "Porte", "Escolas com pendência da prefeitura", "Escolas municipais",
    "Escolas sem pagamento", "Devido (R$)", "Pago (R$)", "Sem pagar (R$)", "Escolas com pendência só da UEx", "Sem pagar com pendência só da UEx (R$)"];
  const linhas = (r?.redes || []).map((x) => [x.codigo_ibge, x.municipio, rotuloPorte(x.porte), x.escolas, x.escolas_rede,
    x.escolas_sem_pagamento, x.devido, x.pago, x.sem_pagar, x.uex_escolas, x.uex_sem_pagar]);
  linhas.push([], [`Fonte: FNDE (PDDE Info e pagamentos do PDDE). Método ${r?.metodo}: o devido e o pago no exercício da pendência de cada escola (${listaAnos(r?.exercicios || [])}).`],
    [r?.aviso || ""]);
  return { cabecalho, linhas };
}

export const nomeCsvRetido = (r) => `pdde-retido-${r?.uf ?? "uf"}${r?.porte ? `-${r.porte}` : ""}.csv`;
