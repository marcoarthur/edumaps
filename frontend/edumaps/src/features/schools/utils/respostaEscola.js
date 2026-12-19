// src/features/schools/utils/respostaEscola.js
//
// #1012: o painel público da escola abre pelo que o visitante procura: o
// IDEB mais recente, a posição no município e o que falta de básico no
// Censo. Função pura, montada com o que o painel já recebe (sem rota nova).
import { ICONS, ETAPAS_ORDER, INFRA_ORDER } from "../components/icons/icon-data.js";

const ETAPA_IDEB = {
  fundamental_i: "nos anos iniciais",
  fundamental_ii: "nos anos finais",
  ensino_medio: "no ensino médio",
};
const BASICOS = ["agua_potavel", "energia", "esgoto", "alimentacao"];
const num = (v, casas = 1) =>
  Number(v).toLocaleString("pt-BR", { minimumFractionDigits: casas, maximumFractionDigits: casas });

export const rotulo = (k) => (ICONS[k]?.label ?? k).replace(" — ", ", ");
const minusc = (s) => s.charAt(0).toLowerCase() + s.slice(1);

/** "a, b e c" */
export function lista(itens) {
  if (itens.length <= 1) return itens.join("");
  return `${itens.slice(0, -1).join(", ")} e ${itens[itens.length - 1]}`;
}

/** O IDEB mais recente de cada etapa, no ano mais recente com algum IDEB. */
export function idebRecente(desempenho = []) {
  const validos = desempenho.filter((d) => d.ideb_observado != null);
  if (!validos.length) return null;
  const ano = Math.max(...validos.map((d) => d.ano));
  const etapas = ["fundamental_i", "fundamental_ii", "ensino_medio"]
    .map((etapa) => validos.find((d) => d.ano === ano && d.etapa === etapa))
    .filter(Boolean)
    .map((d) => `${num(d.ideb_observado)} ${ETAPA_IDEB[d.etapa]}`);
  return { ano, texto: `IDEB ${lista(etapas)} em ${ano}` };
}

const ETAPA_CURTA = {
  creche: "creche",
  pre_escola: "pré-escola",
  fundamental_i: "anos iniciais",
  fundamental_ii: "anos finais",
  ensino_medio: "ensino médio",
  eja: "EJA",
  profissionalizante: "educação profissional",
};

/** "Oferece creche, pré-escola e anos iniciais." */
export function resumoEtapas(etapas = {}) {
  const tem = ETAPAS_ORDER.filter((k) => etapas[k] === true).map((k) => ETAPA_CURTA[k] ?? minusc(rotulo(k)));
  return tem.length ? `Oferece ${lista(tem)}.` : "O Censo não registra etapa oferecida.";
}

/** "Tem 8 de 11 itens; falta internet, biblioteca e mais 1." */
export function resumoInfra(infra = {}) {
  const comDado = INFRA_ORDER.filter((k) => infra[k] !== null && infra[k] !== undefined);
  const tem = comDado.filter((k) => infra[k]).length;
  const falta = comDado.filter((k) => !infra[k]).map((k) => minusc(rotulo(k)));
  if (!comDado.length) return "Sem dado de infraestrutura no Censo.";
  if (!falta.length) return `Tem todos os ${tem} itens com dado no Censo.`;
  const mostra = falta.slice(0, 3);
  const resto = falta.length - mostra.length;
  return `Tem ${tem} de ${comDado.length} itens; falta ${lista(resto ? [...mostra, `mais ${resto}`] : mostra)}.`;
}

/**
 * @param {object} school - transformPanelData().school
 * @param {Array} desempenho
 * @param {Array} indicators
 */
export function respostaEscola(school, desempenho = [], indicators = []) {
  const ideb = idebRecente(desempenho);
  const itens = [];
  for (const item of indicators) {
    const r = item.ranking?.municipio;
    if (!r || !/^ideb/.test(item.indicador?.id ?? "")) continue;
    itens.push({
      texto: `${item.indicador.label.replace(" – ", ", ")}: ${r.posicao}ª de ${r.total} escolas no município (${item.ano})`,
      nivel: "info",
      acao: { rotulo: "Ver a posição", href: `/escola/ranking?inep=${school.id_escola}` },
    });
  }
  const sem = BASICOS.filter((k) => school.infraestrutura?.[k] === false).map((k) => minusc(rotulo(k)));
  if (sem.length) {
    itens.push({
      texto: `O Censo${school.anoCenso ? ` ${school.anoCenso}` : ""} registra a escola sem ${lista(sem)}`,
      nivel: "acao",
    });
  }
  const frase = ideb ? `${ideb.texto}.` : "A escola não tem IDEB publicado.";
  return { frase, itens };
}
