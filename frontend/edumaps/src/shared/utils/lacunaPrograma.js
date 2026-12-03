// src/shared/utils/lacunaPrograma.js
//
// #749 (DM-07): a lacuna de um programa na tabela ano × programa dos
// repasses: o ano sem registro quando o programa aparece num ano anterior E
// num posterior (ex.: o PNAE de 2024 em 44 municípios). A tela não diz a
// causa com certeza (o arquivo da CGU não traz o motivo), só que falta.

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

// #749: conferido no arquivo da CGU (abr/2024): os 44 municípios sem PNAE em
// 2024 têm outras transferências e nenhuma linha do PNAE; a carga está certa.
export const TEXTO_LACUNA = "Sem repasse registrado no Portal da Transparência neste ano, embora o programa apareça no ano anterior e no seguinte. A causa mais comum é a suspensão do repasse pelo FNDE (pendência na prestação de contas ou no conselho do programa); o arquivo não diz o motivo.";
