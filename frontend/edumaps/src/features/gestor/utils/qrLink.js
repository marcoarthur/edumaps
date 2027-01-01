// src/features/gestor/utils/qrLink.js
//
// #1175: sem o endereço público no Painel (canais.inscricao.public_base_url),
// o backend devolve o link do QR só com o caminho ("/inscricao/<token>"). Um
// QR com caminho relativo não abre na câmera do celular: completa com o
// endereço do próprio site.

/**
 * @param {string|null|undefined} url
 * @param {string} [origem]
 * @returns {string}
 */
export function linkAbsoluto(url, origem = window.location.origin) {
  if (!url) return "";
  try {
    return new URL(url, origem).href;
  } catch {
    return url;
  }
}
