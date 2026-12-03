// src/shared/utils/lacunaPrograma.js
//
// #749 (DM-07): a lacuna de um programa na tabela ano × programa dos
// repasses: o ano sem registro quando o programa aparece num ano anterior E
// num posterior (ex.: o PNAE de 2024 em 44 municípios). A tela não diz a
// causa (suspensão do repasse ou falta na fonte), só que falta.

/** @param {Array<{ano:number, programa:string}>} linhas */
export function lacunas(linhas) {
  const anosPorProg = new Map();
  for (const l of linhas) {
    if (!anosPorProg.has(l.programa)) anosPorProg.set(l.programa, new Set());
    anosPorProg.get(l.programa).add(l.ano);
  }
  return (ano, programa) => {
    const anos = anosPorProg.get(programa);
    if (!anos || anos.has(ano)) return false;
    const lista = [...anos];
    return lista.some((a) => a < ano) && lista.some((a) => a > ano);
  };
}

export const TEXTO_LACUNA = "Sem repasse registrado na CGU neste ano, embora o programa apareça no ano anterior e no seguinte: pode ser suspensão do repasse ou falta na fonte.";
