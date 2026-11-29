// #429 (AN-10 da P3): os textos do mercado em volta da escola.

const n = (v) => Math.round(Number(v) || 0).toLocaleString("pt-BR");
export const brl = (v) => `R$ ${Math.round(Number(v)).toLocaleString("pt-BR")}`;
export const raioTxt = (r) => (Number(r) >= 1000 ? `${Number(r) / 1000} km` : `${r} m`);

// As faixas de idade do Censo 2022 e a etapa mais próxima (as idades não batem
// exatamente: a creche vai de 0 a 3 anos e a pré-escola de 4 a 5).
export const FAIXAS = [
  { faixa: "idade_0_4", rotulo: "0 a 4 anos", etapa: "creche e pré-escola", etapas: ["creche", "pre_escola"] },
  { faixa: "idade_5_9", rotulo: "5 a 9 anos", etapa: "anos iniciais", etapas: ["anos_iniciais"] },
  { faixa: "idade_10_14", rotulo: "10 a 14 anos", etapa: "anos finais", etapas: ["anos_finais"] },
  { faixa: "idade_15_19", rotulo: "15 a 19 anos", etapa: "ensino médio", etapas: ["medio"] },
];

export const REDE_ROTULO = {
  municipal: "Municipal", estadual: "Estadual", federal: "Federal",
  privada: "Privada", privada_conveniada: "Privada conveniada", outra: "Outra",
};

/** As linhas da tabela demanda × oferta: crianças da faixa, matrículas da etapa no raio (todas e as privadas). */
export function linhasDemandaOferta(m) {
  if (!m?.demanda) return [];
  const soma = (redes, etapas) => (m.oferta ?? []).filter((o) => !redes || redes.includes(o.rede))
    .reduce((s, o) => s + etapas.reduce((t, e) => t + (Number(o[e]) || 0), 0), 0);
  return FAIXAS.map((f) => ({
    ...f,
    criancas: m.demanda[f.faixa],
    matriculas: soma(null, f.etapas),
    privadas: soma(["privada", "privada_conveniada"], f.etapas),
  }));
}

/**
 * "Num raio de 1 km da escola moram cerca de 13.416 pessoas, 779 delas com 0 a
 * 4 anos; a renda média do responsável pelo domicílio é de R$ 3.676 (mediana
 * R$ 2.846)."
 */
export function textoDemanda(m) {
  const d = m?.demanda;
  if (!d || !d.setores) return "Nenhum setor do Censo 2022 no raio: sem a leitura da demanda.";
  const renda = d.renda_media != null
    ? `; a renda média do responsável pelo domicílio é de ${brl(d.renda_media)}${d.renda_mediana != null ? ` (mediana ${brl(d.renda_mediana)})` : ""}` : "";
  return `Num raio de ${raioTxt(m.raio_m)} da escola moram cerca de ${n(d.pop_total)} pessoas, ${n(d.idade_0_4)} delas com 0 a 4 anos e ${n(d.idade_5_9)} com 5 a 9 anos${renda}.`;
}

/** "Os 38 setores do Censo 2022 que tocam o raio, cada um pela parte da área dentro dele; 3 sem a idade (célula suprimida pelo IBGE)." */
export function textoSetores(d) {
  if (!d?.setores) return "";
  const sem = Number(d.setores_sem_idade) > 0
    ? `; ${n(d.setores_sem_idade)} sem a idade (célula suprimida pelo IBGE), contados como ausentes, não como zero` : "";
  return `Os ${n(d.setores)} setores do Censo 2022 que tocam o raio, cada um pela parte da área dentro dele${sem}.`;
}

/** "Concorrentes privados no raio: 12 (2.756 matrículas); 1 conveniada com o poder público." */
export function textoConcorrentes(m) {
  const c = m?.concorrentes ?? [];
  const conv = c.filter((x) => x.conveniada).length;
  const sem = Number(m?.privadas_sem_coordenada) > 0
    ? ` ${n(m.privadas_sem_coordenada)} ${Number(m.privadas_sem_coordenada) === 1 ? "escola privada" : "escolas privadas"} do município não ${Number(m.privadas_sem_coordenada) === 1 ? "tem" : "têm"} coordenada no Censo e não entra${Number(m.privadas_sem_coordenada) === 1 ? "" : "m"} na conta.` : "";
  // #636 (QM-02 da P3): as unidades da mesma mantenedora ficam à parte
  const k = (m?.mesma_mantenedora ?? []).length;
  const irmas = k ? ` ${k === 1 ? "1 escola da mesma mantenedora fica" : `${k} escolas da mesma mantenedora ficam`} à parte (pelo CNPJ declarado ao Censo).` : "";
  if (!c.length) return `Nenhuma escola privada concorrente num raio de ${raioTxt(m?.raio_m)}.${irmas}${sem}`;
  const mat = c.reduce((s, x) => s + (Number(x.total) || 0), 0);
  return `${c.length} ${c.length === 1 ? "escola privada concorrente" : "escolas privadas concorrentes"} num raio de ${raioTxt(m.raio_m)} (${n(mat)} matrículas)`
    + `${conv ? `; ${conv} ${conv === 1 ? "conveniada" : "conveniadas"} com o poder público` : ""}.${irmas}${sem}`;
}
