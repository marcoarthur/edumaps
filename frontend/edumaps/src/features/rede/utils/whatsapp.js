// src/features/rede/utils/whatsapp.js
//
// #1032 (fase 2): os textos da tela do WhatsApp da rede. O gasto é sempre
// "estimado" (a fatura é a da Meta); sem preço registrado, só a contagem.

const MESES = ["janeiro", "fevereiro", "março", "abril", "maio", "junho", "julho",
  "agosto", "setembro", "outubro", "novembro", "dezembro"];

/** "2026-12" → "dezembro de 2026" */
export function mesExtenso(mes) {
  const [a, m] = String(mes ?? "").split("-");
  const nome = MESES[Number(m) - 1];
  return nome ? `${nome} de ${a}` : String(mes ?? "");
}

const brl = new Intl.NumberFormat("pt-BR", { style: "currency", currency: "BRL" });
/** 0.15 → "R$ 0,15" */
export const reais = (v) => brl.format(Number(v ?? 0)).replace(/\u00a0/g, " ");

const n = (v, um, varios) => `${v} ${v === 1 ? um : varios}`;

/** O gasto de um mês (ou de uma escola): "R$ 0,15 estimados em 3 mensagens" ou só a contagem. */
export function gastoTexto(g) {
  const msgs = n(g.cobradas, "mensagem cobrada", "mensagens cobradas");
  return g.estimativa == null ? msgs : `${reais(g.estimativa)} estimados em ${msgs}`;
}

/** O que falta para ligar, na ordem. */
export function pendencias(c) {
  const p = [];
  if (!c.configurada) return ["Cadastre a conta da Meta: a conta WhatsApp Business, o número e o token."];
  if (c.suspenso) p.push(`A administração suspendeu o WhatsApp da rede${c.suspenso_motivo ? `: ${c.suspenso_motivo}` : "."}`);
  if (!c.verificado_em) p.push("Teste a conexão com a Meta.");
  else if (!c.modelos.some((m) => m.usavel)) p.push("Nenhum modelo aprovado na Meta com os campos esperados.");
  return p;
}

/** A frase-resposta do alto da página. `hoje` = "AAAA-MM". */
export function respostaWhatsapp(c, hoje) {
  if (!c.configurada) {
    return { frase: "O WhatsApp da rede não está cadastrado.", itens: pendencias(c).map((texto) => ({ texto, nivel: "acao" })) };
  }
  const mes = (c.gasto?.meses ?? []).find((m) => m.mes === hoje);
  const gasto = mes
    ? `em ${mesExtenso(hoje).split(" de ")[0]}, ${gastoTexto(mes)} de ${n(mes.escolas.length, "escola", "escolas")}`
    : `em ${mesExtenso(hoje).split(" de ")[0]}, nenhuma mensagem cobrada`;
  if (c.ligado) return { frase: `O WhatsApp da rede está ligado; ${gasto}.`, itens: [] };
  const falta = pendencias(c);
  return {
    frase: falta.length ? "O WhatsApp da rede está desligado. O que falta para ligar:" : "O WhatsApp da rede está desligado.",
    itens: falta.map((texto) => ({ texto, nivel: "acao" })),
  };
}

export const SITUACAO_MODELO = {
  APPROVED: "Aprovado",
  PENDING: "Em análise na Meta",
  REJECTED: "Recusado pela Meta",
  PAUSED: "Pausado pela Meta",
  DISABLED: "Desativado pela Meta",
  NAO_ENCONTRADO: "Não encontrado na conta",
};

export const CATEGORIA = { UTILITY: "utilidade", MARKETING: "marketing", AUTHENTICATION: "autenticação" };
