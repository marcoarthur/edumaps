// src/shared/utils/lacunaPrograma.js
//
// #749 (DM-07) / #772 (DR-03): a lacuna de um programa na tabela ano ×
// programa dos repasses: o ano sem registro de um programa de repasse
// contínuo (PNAE, PNATE, PDDE, complementação do Fundeb) que aparece num ano
// anterior E num posterior. A regra vive no servidor
// (EduMaps::Model::ProgramasEducacao->lacunas); a tela recebe a lista pronta
// em `lacunas` e só pergunta "este ano deste programa é lacuna?". A tela não
// diz a causa com certeza (o arquivo da CGU não traz o motivo), só que falta.

/**
 * @param {Array<{ano:number, programa:string}>|undefined} lista  a lista `lacunas` do servidor
 * @returns {(ano:number, programa:string) => boolean}
 */
export function lacunas(lista) {
  const s = new Set((lista ?? []).map((l) => `${l.ano}|${l.programa}`));
  return (ano, programa) => s.has(`${ano}|${programa}`);
}

// #749: conferido no arquivo da CGU (abr/2024): os municípios sem PNAE em
// 2024 têm outras transferências e nenhuma linha do PNAE; a carga está certa.
export const TEXTO_LACUNA = "Sem repasse registrado no Portal da Transparência neste ano, embora o programa apareça no ano anterior e no seguinte. A causa mais comum é a suspensão do repasse pelo FNDE (pendência na prestação de contas ou no conselho do programa); o arquivo não diz o motivo.";
