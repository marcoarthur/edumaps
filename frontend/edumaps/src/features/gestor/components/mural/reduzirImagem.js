// src/features/gestor/components/mural/reduzirImagem.js
//
// #980 (rodada PZ, PZ-04): a foto do celular (de 3 a 12 MB, com o GPS no
// EXIF) vira, no navegador, um JPEG de no máximo 1600 px no lado maior e
// 600 KB. Redesenhar no canvas já descarta todos os metadados; a orientação
// do EXIF é aplicada antes (createImageBitmap, imageOrientation). O servidor
// confere de novo (o formato, o tamanho, as dimensões e os metadados).

export const MAX_LADO = 1600;
export const MAX_BYTES = 600 * 1024;
const TENTATIVAS = [
  { lado: 1600, q: 0.85 }, { lado: 1600, q: 0.75 }, { lado: 1600, q: 0.65 },
  { lado: 1280, q: 0.7 }, { lado: 1024, q: 0.7 },
];

/** As dimensões que cabem em `lado` mantendo a proporção. */
export function caber(largura, altura, lado = MAX_LADO) {
  const f = Math.min(1, lado / Math.max(largura, altura));
  return { largura: Math.round(largura * f), altura: Math.round(altura * f) };
}

function paraBlob(canvas, q) {
  return new Promise((ok, falha) =>
    canvas.toBlob((b) => (b ? ok(b) : falha(new Error("Não foi possível converter a imagem."))), "image/jpeg", q));
}

/**
 * @param {File|Blob} arquivo a foto escolhida
 * @returns {Promise<{ blob: Blob, largura: number, altura: number }>}
 */
export async function reduzirImagem(arquivo) {
  if (!arquivo?.type?.startsWith("image/")) throw new Error("Escolha uma foto (JPEG, PNG, WebP ou HEIC convertido).");
  let bmp;
  try {
    bmp = await createImageBitmap(arquivo, { imageOrientation: "from-image" });
  } catch {
    throw new Error("O navegador não conseguiu abrir esta foto. Tente outra, em JPEG ou PNG.");
  }
  try {
    for (const t of TENTATIVAS) {
      const { largura, altura } = caber(bmp.width, bmp.height, t.lado);
      const canvas = document.createElement("canvas");
      canvas.width = largura;
      canvas.height = altura;
      canvas.getContext("2d").drawImage(bmp, 0, 0, largura, altura);
      const blob = await paraBlob(canvas, t.q);
      if (blob.size <= MAX_BYTES) return { blob, largura, altura };
    }
  } finally {
    bmp.close?.();
  }
  throw new Error("Não foi possível reduzir a foto a 600 KB. Tente outra foto.");
}
