// src/features/autoavaliacao/utils/autoavaliacao.js
//
// #1033 (rodada OP, OP-07): a autoavaliação pelo Indique. Funções puras das
// páginas da escola e da rede. O EduMaps não calcula cor (o caderno diz que a
// cor não é uma média): estas funções só contam e escrevem as frases.

/** As três cores do caderno. Cada uma tem também uma forma, para quem é daltônico. */
export const CORES = ["verde", "amarelo", "vermelho"];
export const COR = {
  verde: { rotulo: "Verde", forma: "●", nomeForma: "círculo", sentido: "consolidado" },
  amarelo: { rotulo: "Amarelo", forma: "▲", nomeForma: "triângulo", sentido: "pouco consolidado" },
  vermelho: { rotulo: "Vermelho", forma: "■", nomeForma: "quadrado", sentido: "inexistente" },
};

const plural = (n, um, varios) => `${n} ${n === 1 ? um : varios}`;

/** A chave de uma cor no mapa do ano: "dimensão.indicador" (0 = a dimensão). */
export const chave = (d, i) => `${d}.${i}`;

/** O ano atual da escola (ou null). */
export function anoDe(dados, ano) {
  return dados?.anos?.find((a) => a.ano === ano) ?? null;
}

/** A frase do alto da página da escola. */
export function respostaEscola(dados) {
  const atual = anoDe(dados, dados.ano_atual);
  const total = dados.catalogo?.dimensoes?.length ?? 7;
  if (!atual) {
    const ultimo = dados.anos?.[0];
    return {
      frase: `Ainda não há autoavaliação de ${dados.ano_atual}.`,
      itens: ultimo ? [{ texto: `A última é de ${ultimo.ano} (${ultimo.situacao === "concluida" ? "concluída" : "em registro"}).` }] : [],
    };
  }
  const itens = [];
  if (atual.prioridades) {
    itens.push({ texto: `${plural(atual.prioridades, "prioridade", "prioridades")}; ${atual.no_plano} no plano de gestão.`,
      tipo: atual.no_plano < atual.prioridades ? "acao" : "emdia" });
  } else {
    itens.push({ texto: "Nenhuma prioridade registrada ainda.", tipo: "acao" });
  }
  const vermelhos = Object.entries(atual.cores ?? {}).filter(([k, c]) => !k.endsWith(".0") && c === "vermelho").length;
  if (vermelhos) itens.push({ texto: `${plural(vermelhos, "indicador ficou", "indicadores ficaram")} em vermelho.` });
  const estado = atual.situacao === "concluida" ? "concluída" : "em registro";
  return { frase: `Autoavaliação de ${atual.ano} ${estado}: ${atual.dimensoes_registradas} de ${total} dimensões registradas.`, itens };
}

/** Conta as cores de um mapa (só os indicadores, ou só as dimensões). */
export function contarCores(cores, { dimensoes = false } = {}) {
  const n = { verde: 0, amarelo: 0, vermelho: 0 };
  for (const [k, c] of Object.entries(cores ?? {})) {
    if (k.endsWith(".0") === dimensoes && n[c] !== undefined) n[c] += 1;
  }
  return n;
}

/** O texto de uma contagem por cor: "4 vermelho, 1 amarelo". */
export function textoContagem(n) {
  const partes = CORES.filter((c) => n[c]).map((c) => `${n[c]} ${COR[c].rotulo.toLowerCase()}`);
  return partes.length ? partes.join(", ") : "sem cor";
}

/** A frase do alto da página da rede. Sem ordem de escolas, sem média. */
export function respostaRede(dados) {
  const { ano, concluidas, escolas_confirmadas: conf, em_registro, piso, agregado, encaminhados } = dados;
  const frase = `${concluidas} de ${plural(conf, "escola", "escolas")} com a conta confirmada ${concluidas >= 2 || (concluidas === 0 && conf >= 2) ? "concluíram" : "concluiu"} a autoavaliação de ${ano}.`;
  const itens = [];
  if (em_registro) itens.push({ texto: `${plural(em_registro, "escola está", "escolas estão")} registrando.` });
  if (!agregado) {
    itens.push({ texto: `O retrato da rede aparece com ${piso} escolas concluídas, para a cor não apontar uma escola.` });
  } else {
    const pior = dimensaoMaisVermelha(agregado);
    if (pior) itens.push({ texto: `${nomeDimensao(dados.catalogo, pior.dimensao)} tem mais vermelho (${plural(pior.vermelho, "escola", "escolas")}).`, tipo: "acao" });
  }
  if (encaminhados?.length) itens.push({ texto: `${plural(encaminhados.length, "problema encaminhado", "problemas encaminhados")} à secretaria.`, tipo: "acao" });
  return { frase, itens };
}

/** A dimensão com mais escolas em vermelho (pela cor da dimensão). Sem empate: a primeira. */
export function dimensaoMaisVermelha(agregado) {
  let pior = null;
  for (const d of agregado ?? []) {
    if (d.cores.vermelho && (!pior || d.cores.vermelho > pior.vermelho)) pior = { dimensao: d.dimensao, vermelho: d.cores.vermelho };
  }
  return pior;
}

export function nomeDimensao(catalogo, d) {
  return catalogo?.dimensoes?.find((x) => x.numero === d)?.nome ?? `Dimensão ${d}`;
}

export function nomeIndicador(catalogo, d, i) {
  if (!i) return null;
  return catalogo?.dimensoes?.find((x) => x.numero === d)?.indicadores?.find((x) => x.numero === i)?.nome ?? `Indicador ${i}`;
}

/** O registro vazio de um indicador (para o formulário). */
export const linhaVazia = (dimensao, indicador) =>
  ({ dimensao, indicador, cor: null, divergencia: 0, justificativa: "", encaminhar: 0, problema: "" });

/** As linhas do formulário a partir do catálogo e do que já foi gravado. */
export function linhasDoRegistro(catalogo, cores) {
  const gravadas = new Map((cores ?? []).map((c) => [chave(c.dimensao, c.indicador), c]));
  const linhas = {};
  for (const d of catalogo.dimensoes) {
    for (const i of [0, ...d.indicadores.map((x) => x.numero)]) {
      const g = gravadas.get(chave(d.numero, i));
      linhas[chave(d.numero, i)] = g ? { ...linhaVazia(d.numero, i), ...g, justificativa: g.justificativa ?? "", problema: g.problema ?? "" }
        : linhaVazia(d.numero, i);
    }
  }
  return linhas;
}

/** Quantos indicadores de uma dimensão já têm cor. */
export function coloridosNaDimensao(linhas, dim) {
  return dim.indicadores.filter((i) => linhas[chave(dim.numero, i.numero)]?.cor).length;
}
