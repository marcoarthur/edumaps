// src/shared/api/salvarDownload.js
//
// `apiClient.download` devolve { blob, filename } e não salva nada: quem
// chama precisa entregar o arquivo ao navegador. Os botões "Baixar CSV" das
// #717, #719 e #720 esqueciam este passo (o clique baixava e descartava).

/** Entrega { blob, filename } ao navegador como download. */
export function salvarDownload({ blob, filename }) {
  const url = URL.createObjectURL(blob);
  const a = document.createElement("a");
  a.href = url;
  a.download = filename;
  document.body.appendChild(a);
  a.click();
  a.remove();
  setTimeout(() => URL.revokeObjectURL(url), 0);
  return filename;
}
