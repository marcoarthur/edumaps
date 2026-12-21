// src/features/censo/utils/conferencia.js
//
// #1030 (rodada OP, OP-04): a conferência do Censo. Funções puras sobre a
// resposta de /api/gestor/:inep/censo e /api/rede/censo.

const MESES = ["janeiro", "fevereiro", "março", "abril", "maio", "junho", "julho", "agosto", "setembro", "outubro", "novembro", "dezembro"];
const DIAS = ["domingo", "segunda", "terça", "quarta", "quinta", "sexta", "sábado"];

/** "quarta, 26 de maio de 2027" (a data vem em AAAA-MM-DD, sem fuso). */
export function dataReferencia(d) {
  const [a, m, dia] = d.split("-").map(Number);
  const dow = new Date(Date.UTC(a, m - 1, dia)).getUTCDay();
  return `${DIAS[dow]}, ${dia} de ${MESES[m - 1]} de ${a}`;
}

const fmt = new Intl.NumberFormat("pt-BR");

/** Um número em pt-BR; nulo vira "—". */
export function numero(v) {
  return v === null || v === undefined ? "—" : fmt.format(v);
}

/** A diferença com sinal: "+3", "−50", "0"; nulo vira "—". */
export function diferenca(d) {
  if (d === null || d === undefined) return "—";
  if (d > 0) return `+${fmt.format(d)}`;
  if (d < 0) return `−${fmt.format(-d)}`;
  return "0";
}

/** A variação em porcentagem, arredondada: "(−25%)"; vazio sem base. */
export function variacao(p) {
  if (p === null || p === undefined) return "";
  const r = Math.round(p);
  return r > 0 ? `(+${r}%)` : r < 0 ? `(−${-r}%)` : "(0%)";
}

/** "Tem" / "Não tem" / "—". */
export function temOuNao(v) {
  return v === 1 ? "Tem" : v === 0 ? "Não tem" : "—";
}

function plural(n, um, varios) {
  return n === 1 ? um : varios;
}

/** A frase-resposta da escola. */
export function respostaEscola(dados) {
  const ref = dados.proximo_censo;
  const itemRef = ref
    ? [{ texto: `Data de referência do Censo ${ref.ano}: ${dataReferencia(ref.data_referencia)}.`, nivel: "info" }]
    : [];
  if (dados.sem_dados) {
    return { frase: `A escola não aparece no Censo ${dados.atual ?? ""} publicado pelo INEP.`.replace("  ", " "), itens: itemRef };
  }
  if (!dados.anterior || !dados.tem_anterior) {
    return { frase: `Não há o Censo ${dados.anterior ?? "anterior"} da escola para comparar.`, itens: itemRef };
  }
  const n = dados.avisos.length;
  if (!n) {
    return {
      frase: `Nenhuma mudança forte de ${dados.anterior} para ${dados.atual}.`,
      itens: [{ texto: "Confira mesmo assim as matrículas por etapa abaixo.", nivel: "emdia" }, ...itemRef],
    };
  }
  return {
    frase: `${n} ${plural(n, "mudança forte", "mudanças fortes")} de ${dados.anterior} para ${dados.atual} para conferir antes do Educacenso:`,
    itens: [...dados.avisos.map((a) => ({ texto: a.texto, nivel: "acao" })), ...itemRef],
  };
}

/** A frase-resposta da rede. */
export function respostaRede(dados) {
  if (!dados.atual) return { frase: "O Censo das escolas da rede ainda não está na base.", itens: [] };
  const n = dados.escolas.length;
  const ref = dados.proximo_censo
    ? [{ texto: `Data de referência do Censo ${dados.proximo_censo.ano}: ${dataReferencia(dados.proximo_censo.data_referencia)}.`, nivel: "info" }]
    : [];
  if (!n) {
    return { frase: `Nenhuma escola da rede teve mudança forte de ${dados.anterior} para ${dados.atual}.`, itens: ref };
  }
  return {
    frase: `${n} de ${dados.escolas_com_dados} ${plural(dados.escolas_com_dados, "escola", "escolas")} da rede ${plural(n, "teve", "tiveram")} mudança forte de ${dados.anterior} para ${dados.atual}.`,
    itens: ref,
  };
}
