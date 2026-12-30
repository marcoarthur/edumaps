// src/features/rede/utils/equipe.js
//
// #1116 (rodada BP, BP-01): os textos da equipe da escola e da rede pela folha
// do SIOPE. Puro (testável sem tela). Usado pela conta da escola
// (/gestor/equipe) e pela da rede (/rede/equipe).

import { itemEfetivosRede } from "@/features/comparar-redes/utils/efetivos.js";   // #1141

const fmt = new Intl.NumberFormat("pt-BR");
const pct = (v) => (v == null ? "—" : `${String(v).replace(".", ",")}%`);
const plural = (n, um, varios) => `${fmt.format(n)} ${n === 1 ? um : varios}`;

/** "dezembro de 2025" */
export function quando(d) {
  return d?.mes_nome && d?.ano ? `${d.mes_nome.toLowerCase()} de ${d.ano}` : "";
}

export function porcento(v) {
  return pct(v);
}

/** n de uma função ou vínculo na composição */
export function nDe(comp, chave) {
  const f = (comp?.funcoes ?? []).find((x) => x.funcao === chave) ?? (comp?.vinculos ?? []).find((x) => x.vinculo === chave);
  return f ? f.n : 0;
}

/** A frase-resposta da escola: { frase, itens } */
export function respostaEscolaEquipe(d) {
  if (!d?.escola) {
    return { frase: "A folha do SIOPE não traz esta escola: a rede pode declarar a equipe só no total da Secretaria.", itens: [] };
  }
  const e = d.escola;
  const frase = `Em ${quando(d)}, a folha põe ${plural(e.pessoas, "pessoa", "pessoas")} na escola: `
    + `${fmt.format(nDe(e, "magisterio"))} no magistério, ${fmt.format(nDe(e, "auxiliar"))} como auxiliar `
    + `e ${fmt.format(nDe(e, "apoio"))} no apoio e na administração.`;
  const itens = [
    { texto: `${pct(e.pct_temporarios)} da equipe é temporária; na rede, ${pct(d.rede?.pct_temporarios)}.`, nivel: "info" },
  ];
  const n = (d.tambem_em_outra ?? []).length;
  itens.push({ texto: n
    ? `${plural(n, "pessoa da equipe está", "pessoas da equipe estão")} também em outra escola da rede.`
    : "Ninguém da equipe está em outra escola da rede.", nivel: "info" });
  return { frase, itens };
}

/** A frase-resposta de uma rede: { frase, itens } */
export function respostaRedeEquipe(r) {
  if (!r?.ano) return { frase: `A folha de ${r?.municipio ?? "a rede"} (SIOPE) não está na base do EduMaps.`, itens: [] };
  const esc = r.escolas ?? [];
  const frase = `Em ${quando(r)}, a folha de ${r.municipio} põe a equipe em ${plural(esc.length, "escola", "escolas")}; `
    + `${plural(r.pessoas_multi_escola ?? 0, "pessoa está", "pessoas estão")} em duas escolas ou mais e `
    + `${plural(r.so_secretaria ?? 0, "está", "estão")} só no total da Secretaria, sem escola.`;
  const itens = [{ texto: `${pct(r.pct_temporarios)} dos vínculos nas escolas são temporários.`, nivel: "info" }];
  const top = esc.find((x) => (x.pct_temporarios ?? 0) > 0);
  if (top) itens.push({ texto: `A escola com a maior parte de temporários: ${top.nome} (${pct(top.pct_temporarios)}).`, nivel: "info" });
  return { frase, itens };
}

/** "Escola A, Escola B e o total da Secretaria" */
export function ondeEquipe(p) {
  const partes = (p?.escolas ?? []).map((e) => e.nome);
  if (p?.secretaria) partes.push(partes.length ? "o total da Secretaria" : "só o total da Secretaria");
  if (!partes.length) return "—";
  if (partes.length === 1) return partes[0];
  return `${partes.slice(0, -1).join(", ")} e ${partes[partes.length - 1]}`;
}

/** A busca tem o mínimo de letras? */
export function buscaValida(termo, min = 3) {
  return (termo ?? "").trim().length >= min;
}

/** #1122 (EQ-02): o resumo público da equipe da escola, só contagens. */
export function resumoEquipePublica(d) {
  if (!d?.escola) return null;
  const e = d.escola;
  const base = respostaEscolaEquipe({ ...d, tambem_em_outra: [] });
  const outra = e.multi_escola
    ? `${plural(e.multi_escola, "pessoa está", "pessoas estão")} também em outra escola da rede.`
    : "Ninguém da equipe está em outra escola da rede.";
  return { frase: base.frase, linhas: [base.itens[0].texto, outra] };
}

/**
 * #1137 (rodada PE, PE-01): a linha da equipe no painel público da escola.
 * Só contagens (D-PE-2). { texto, href } ou null (sem resposta da API).
 */
export function linhaEquipePainel(d, inep) {
  if (!d) return null;
  if (!d.tem_folha) return { texto: "A folha da rede (SIOPE) não está na base do EduMaps: a equipe da escola não aparece.", href: null };
  if (!d.escola) return { texto: "A folha do SIOPE não traz esta escola: a rede pode declarar a equipe só no total da Secretaria.", href: null };
  const e = d.escola;
  const mes = d.mes ? String(d.mes).padStart(2, "0") : null;
  return {
    texto: `Em ${quando(d)}, a folha põe ${plural(e.pessoas, "pessoa", "pessoas")} na escola; `
      + `${pct(e.pct_temporarios)} da equipe é temporária (na rede, ${pct(d.rede?.pct_temporarios)}).`,
    href: mes && d.ano ? `/escola/payroll?inep=${inep}&date=${mes}-${d.ano}` : null,
  };
}


/**
 * #1141 (rodada DC, DC-01): os textos da equipe no documento para o conselho.
 * Só contagens (D-DC-1). { titulo, aviso, linhas }.
 */
export function textosDocumentoEquipe(r, anoConselho = null) {
  if (!r?.ano) {
    return { titulo: "A equipe na folha", aviso: "A folha da rede (SIOPE) não está na base do EduMaps: o documento não traz a equipe.", linhas: [] };
  }
  const base = respostaRedeEquipe(r);
  const ef = r.efetivos;
  const linhas = [base.frase, ...base.itens.map((i) => i.texto)];
  const item = itemEfetivosRede(ef);   // o mesmo texto da página "A equipe" (#1121)
  if (item) linhas.push(item.texto);
  const aviso = anoConselho && Number(anoConselho) !== Number(r.ano)
    ? `A folha de ${anoConselho} não está na base do EduMaps; vale a mais recente, de ${r.ano}.`
    : null;
  return { titulo: `A equipe na folha (${quando(r)})`, aviso, linhas };
}
