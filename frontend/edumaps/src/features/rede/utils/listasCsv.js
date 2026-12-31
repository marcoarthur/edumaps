// src/features/rede/utils/listasCsv.js
//
// #1151 (rodada RB, RB-01 da P2): as listas da conta da rede em CSV, para o
// RH conferir antes do envio ao SIOPE. Só o que a tela já mostra (D-RB-1): a
// lista do acúmulo (com os nomes, que a tela mostra inteira) e a equipe das
// escolas em contagens. Sem CPF nem contato (D-BP-2). Puro (testável).
import { marcasPessoa, ondePessoa } from "@/features/comparar-redes/utils/acumulo.js";
import { nDe } from "./equipe.js";

const MESES = ["janeiro", "fevereiro", "março", "abril", "maio", "junho", "julho", "agosto", "setembro", "outubro", "novembro", "dezembro"];
const slug = (s) => String(s ?? "rede").normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-|-$/g, "");
const mesNome = (r) => r?.mes_nome?.toLowerCase() ?? (r?.mes ? MESES[r.mes - 1] : "");

/** A lista do acúmulo de uma rede: { nome, cabecalho, linhas }. */
export function csvAcumuloRede(rede, { ano, limite = 60, metodo = "", aviso = "" } = {}) {
  const mes = mesNome(rede);
  const obs = [metodo, aviso].filter(Boolean).join(": ");
  return {
    nome: `acumulo-${slug(rede.municipio)}-${ano}-${String(rede.mes ?? "").padStart(2, "0")}.csv`,
    cabecalho: ["Profissional", "Carga na rede (h)", "Carga somada (h)", "Onde", "Por quê", "Mês", "Ano", "Método e aviso"],
    linhas: (rede.pessoas ?? []).map((p) => [p.nome, p.carga_rede, p.carga_total, ondePessoa(p), marcasPessoa(p, limite), mes, ano, obs]),
  };
}

/** A equipe das escolas de uma rede, em contagens: { nome, cabecalho, linhas }. */
export function csvEquipeEscolas(rede, metodo = "") {
  return {
    nome: `equipe-escolas-${slug(rede.municipio)}-${rede.ano}-${String(rede.mes ?? "").padStart(2, "0")}.csv`,
    cabecalho: ["Escola", "INEP", "Pessoas", "Magistério", "Auxiliar", "Apoio e administração", "Temporários (%)", "Em outra escola da rede", "Mês", "Ano", "Método"],
    linhas: (rede.escolas ?? []).map((e) => [e.nome, e.cod_inep, e.pessoas, nDe(e, "magisterio"), nDe(e, "auxiliar"), nDe(e, "apoio"),
      e.pct_temporarios, e.multi_escola, mesNome(rede), rede.ano, metodo]),
  };
}
