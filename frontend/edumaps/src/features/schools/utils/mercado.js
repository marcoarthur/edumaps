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
  return `Num raio de ${raioTxt(m.raio_m)} ${m.escola ? "da escola" : "do ponto"} moram cerca de ${n(d.pop_total)} pessoas, ${n(d.idade_0_4)} delas com 0 a 4 anos e ${n(d.idade_5_9)} com 5 a 9 anos${renda}.`;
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

// #781 (DS-04 da P3): a frase do total do mercado privado do raio por edição.
// Duas linhas: os concorrentes e o mercado inteiro (com a mesma mantenedora);
// diz o que é entrada e saída de escola. Base pequena: só em alunos.
function variacaoTxt(v, comSinal = true) {
  const sg = (x) => (!comSinal ? "" : x > 0 ? "+" : x < 0 ? "−" : "");
  const alunos = `${sg(v.n)}${n(Math.abs(v.n))} aluno${Math.abs(v.n) === 1 ? "" : "s"}`;
  if (v.pct == null) return alunos;
  const pct = `${sg(v.pct)}${Math.abs(v.pct).toLocaleString("pt-BR", { maximumFractionDigits: 1 })}%`;
  return `${pct} (${alunos})`;
}

// #791 (DT-04 da P3): as públicas do raio no mesmo período, ao lado do
// mercado privado: "perderam 331 alunos (−7,4%)". Base pequena: só alunos.
function balanco(v, sing) {
  const k = Math.abs(v.n);
  const verbo = v.n > 0 ? (sing ? "ganhou" : "ganharam") : v.n < 0 ? (sing ? "perdeu" : "perderam") : (sing ? "manteve" : "mantiveram");
  if (!v.n) return `${verbo} as matrículas`;
  const pct = v.pct == null ? "" : ` (${v.pct > 0 ? "+" : "−"}${Math.abs(v.pct).toLocaleString("pt-BR", { maximumFractionDigits: 1 })}%)`;
  return `${verbo} ${n(k)} aluno${k === 1 ? "" : "s"}${pct}`;
}
export const ROTULO_REDE_PUBLICA = { municipal: "Rede municipal", estadual: "Rede estadual", federal: "Rede federal", outra: "Outra" };

export function textoPublicasSerie(m) {
  const p = m?.totais_serie?.publicas;
  if (!p) return "";
  if (!(p.redes ?? []).length) return "Nenhuma escola pública em funcionamento no raio.";
  const mk = m.totais_serie.mercado?.variacao;
  let frase = p.variacao
    ? `No mesmo período, as públicas do raio ${balanco(p.variacao, false)}${mk ? ` e o mercado privado ${balanco(mk, true)}` : ""}.`
    : "As públicas do raio não têm matrículas na primeira edição da série: sem variação.";
  const porRede = p.redes.filter((r) => r.variacao).map((r) => `${ROTULO_REDE_PUBLICA[r.rede].toLowerCase()}, ${balanco(r.variacao, true)}`);
  if (p.variacao && porRede.length > 1) frase += ` Por rede: ${porRede.join("; ")}.`;
  const fe = Number(p.fecharam?.escolas) || 0;
  if (fe) frase += ` ${fe} ${fe === 1 ? "pública parou ou fechou" : "públicas pararam ou fecharam"} (${n(p.fecharam.matriculas)} alunos em ${(m.edicoes_serie ?? [])[0]}, fora da soma).`;
  return frase;
}
const verbo = (v, sing) => (v.n > 0 ? (sing ? "cresceu" : "cresceram") : v.n < 0 ? (sing ? "encolheu" : "encolheram") : (sing ? "ficou estável" : "ficaram estáveis"));

export function textoTotaisSerie(m) {
  const t = m?.totais_serie;
  if (!t) return "";
  const { mercado: mk, concorrentes: co } = t;
  const temMesma = (m?.mesma_mantenedora ?? []).length > 0;
  let frase;
  if (!mk?.variacao) frase = "As privadas do raio não têm matrículas na primeira edição da série: sem variação do total.";
  else {
    const v = mk.variacao;
    frase = `O mercado privado do raio ${verbo(v, true)}${v.n ? ` ${variacaoTxt(v, false)}` : ""} de ${v.de} a ${v.ate}`;
    if (temMesma) frase += co?.variacao ? `; os concorrentes, ${variacaoTxt(co.variacao)}` : "; os concorrentes, sem variação (sem matrículas na primeira edição)";
    frase += ".";
  }
  const e = Number(t.entraram) || 0;
  const f = t.fecharam ?? {};
  const fe = Number(f.escolas) || 0;
  const de = (m?.edicoes_serie ?? [])[0];
  const partes = [];
  if (e) partes.push(`${e} ${e === 1 ? "escola entrou" : "escolas entraram"} no período (sem matrículas em ${de})`);
  if (fe) partes.push(`${fe} ${fe === 1 ? "escola parou ou fechou" : "escolas pararam ou fecharam"} (${n(f.matriculas)} alunos em ${de}, fora da soma)`);
  return partes.length ? `${frase} ${partes.join("; ")}.` : `${frase} Nenhuma escola entrou nem fechou no período.`;
}

// ---------------------------------------------------------------------------
// #800 (DU-04 da P3): a série do raio por etapa. As etapas seguem a vista
// "Matrículas por etapa"; a faixa de 0 a 4 anos do Censo 2022 fica ao lado da
// creche e da pré-escola (as idades não batem exatamente).
export const ETAPAS_SERIE = [
  { etapa: "creche", rotulo: "Creche", artigo: "a creche", plural: false, faixa: "idade_0_4" },
  { etapa: "pre_escola", rotulo: "Pré-escola", artigo: "a pré-escola", plural: false, faixa: "idade_0_4" },
  { etapa: "anos_iniciais", rotulo: "Anos iniciais", artigo: "os anos iniciais", plural: true, faixa: "idade_5_9" },
  { etapa: "anos_finais", rotulo: "Anos finais", artigo: "os anos finais", plural: true, faixa: "idade_10_14" },
  { etapa: "medio", rotulo: "Ensino médio", artigo: "o ensino médio", plural: false, faixa: "idade_15_19" },
];
const FAIXA_ROTULO = Object.fromEntries(FAIXAS.map((f) => [f.faixa, f.rotulo]));
export const PREFIXO_ETAPA = { creche: "Na creche", pre_escola: "Na pré-escola", anos_iniciais: "Nos anos iniciais", anos_finais: "Nos anos finais", medio: "No ensino médio" };

// A variação de uma etapa sem a regra da #773 (nula): por que não há.
function motivoEtapa(serie, etapa) {
  const ini = serie?.[0]?.[etapa], fim = serie?.[serie.length - 1]?.[etapa];
  if (ini == null) return "sem_edicao_anterior";
  if (fim == null) return "sem_edicao_atual";
  return Number(ini) > 0 ? null : Number(fim) > 0 ? "abriu_etapa" : "sem_etapa";
}

// as que pararam ou fecharam, só as que tinham a etapa na edição inicial
const fecharNaEtapa = (f, etapa) => ({ ...f, escolas: f.escolas_etapas?.[etapa] ?? 0, matriculas: f.etapas?.[etapa] ?? 0 });

/** Uma linha (de escola ou de total) lida numa etapa: o total vira o da etapa. */
export function linhaNaEtapa(linha, etapa) {
  if (!linha || !etapa || etapa === "total") return linha;
  const serieEscola = linha.matriculas_serie;
  const mapa = (l) => (l ?? []).map((e) => ({ ...e, total: e[etapa] ?? null }));
  const variacao = linha.variacao_etapas?.[etapa] ?? null;
  const fora = serieEscola ?? linha.serie;
  return {
    ...linha,
    ...(serieEscola ? { matriculas_serie: mapa(serieEscola) } : {}),
    ...(linha.serie ? { serie: mapa(linha.serie) } : {}),
    ...(linha.redes ? { redes: linha.redes.map((r) => linhaNaEtapa(r, etapa)) } : {}),
    ...(linha.fecharam ? { fecharam: fecharNaEtapa(linha.fecharam, etapa) } : {}),
    variacao,
    variacao_motivo: variacao ? undefined : motivoEtapa(fora, etapa),
  };
}

/** A leitura inteira (concorrentes e totais) numa etapa. */
export function vistaEtapa(m, etapa) {
  if (!m || !etapa || etapa === "total" || !m.totais_serie) return m;
  const t = m.totais_serie;
  return {
    ...m,
    concorrentes: (m.concorrentes ?? []).map((c) => linhaNaEtapa(c, etapa)),
    totais_serie: {
      ...t,
      concorrentes: linhaNaEtapa(t.concorrentes, etapa),
      mercado: linhaNaEtapa(t.mercado, etapa),
      fecharam: t.fecharam ? fecharNaEtapa(t.fecharam, etapa) : t.fecharam,
      ...(t.publicas ? { publicas: linhaNaEtapa(t.publicas, etapa) } : {}),
    },
  };
}

/** As linhas do quadro "em que etapa o raio cresce": privadas, públicas e as crianças da faixa. */
export function quadroEtapas(m) {
  const t = m?.totais_serie;
  if (!t) return [];
  const ponta = (linha, etapa) => {
    const s = linha?.serie ?? [];
    if (!s.length) return null;
    return { de: s[0][etapa] ?? null, ate: s[s.length - 1][etapa] ?? null, variacao: linha.variacao_etapas?.[etapa] ?? null };
  };
  return ETAPAS_SERIE.map((e) => ({
    ...e,
    privadas: ponta(t.mercado, e.etapa),
    publicas: t.publicas?.redes?.length ? ponta(t.publicas, e.etapa) : null,
    faixa_rotulo: FAIXA_ROTULO[e.faixa],
    criancas: m.demanda?.[e.faixa] ?? null,
  }));
}

/**
 * A frase do quadro: destaca a etapa que vai contra o total. "O mercado
 * privado do raio cresceu 5,0% (+820 alunos) de 2023 a 2025, mas a
 * pré-escola privada encolheu 13,8% (−156 alunos); cresceram a creche
 * (+0,4%), os anos iniciais (+1,7%), os anos finais (+14,0%) e o ensino
 * médio (+8,3%)."
 */
export function textoEtapasSerie(m) {
  const mk = m?.totais_serie?.mercado;
  if (!mk) return "";
  const v = mk.variacao;
  const com = ETAPAS_SERIE.map((e) => ({ ...e, v: mk.variacao_etapas?.[e.etapa] })).filter((e) => e.v);
  if (!v || !com.length) return "Sem a edição inicial em todas as etapas: o quadro não tem variação por etapa.";
  const lista = (xs) => (xs.length > 1 ? `${xs.slice(0, -1).join(", ")} e ${xs[xs.length - 1]}` : xs[0]);
  const curto = (e) => `${e.artigo} (${variacaoTxt(e.v).replace(/ \(.*\)$/, "")})`;
  const base = `O mercado privado do raio ${verbo(v, true)}${v.n ? ` ${variacaoTxt(v, false)}` : ""} de ${v.de} a ${v.ate}`;
  const sinal = Math.sign(v.n);
  const contra = sinal ? com.filter((e) => Math.sign(e.v.n) === -sinal) : [];
  if (!contra.length) return `${base}. Por etapa: ${lista(com.map(curto))}.`;
  const favor = com.filter((e) => Math.sign(e.v.n) === sinal);
  const partes = contra.map((e) => `${e.artigo} privad${e.artigo.startsWith("os") ? "os" : e.artigo.startsWith("a ") ? "a" : "o"} ${verbo(e.v, !e.plural)} ${variacaoTxt(e.v, false)}`);
  const resto = favor.length ? `; ${sinal > 0 ? "cresceram" : "encolheram"} ${lista(favor.map(curto))}` : "";
  // "cresceram a creche" com um só item: concordância no singular
  const restoOk = favor.length === 1 && !favor[0].plural ? resto.replace(/cresceram|encolheram/, (w) => (w === "cresceram" ? "cresceu" : "encolheu")) : resto;
  return `${base}, mas ${lista(partes)}${restoOk}.`;
}

// ---------------------------------------------------------------------------
// #634 (fase 2): a camada guia do mapa da cidade
// ---------------------------------------------------------------------------
export const CAMADAS = [
  { id: "idade_0_4", rotulo: "Crianças de 0 a 4 anos por km²" },
  { id: "idade_5_9", rotulo: "Crianças de 5 a 9 anos por km²" },
  { id: "idade_10_14", rotulo: "Jovens de 10 a 14 anos por km²" },
  { id: "idade_15_19", rotulo: "Jovens de 15 a 19 anos por km²" },
  { id: "renda", rotulo: "Renda média do responsável (R$)" },
];

// Rampa ordinal azul (do claro ao escuro), de 5 classes, validada com o
// validate_palette --ordinal (o passo mais claro passa de 2:1 no fundo); o
// setor sem dado em cinza claro (ausência não é zero, #154).
export const RAMPA = ["#86b6ef", "#5598e7", "#2a78d6", "#1c5cab", "#0d366b"];
export const SEM_DADO = "#e5e4e0";

/** Os limites das 5 classes pelos quantis dos valores visíveis (sem os nulos). */
export function classes(valores) {
  const v = valores.filter((x) => x != null && Number.isFinite(Number(x))).map(Number).sort((a, b) => a - b);
  if (!v.length) return [];
  const q = (p) => v[Math.min(v.length - 1, Math.floor(p * v.length))];
  return [q(0.2), q(0.4), q(0.6), q(0.8)];
}

export function corDaClasse(valor, limites) {
  if (valor == null || !limites.length) return SEM_DADO;
  const i = limites.findIndex((l) => Number(valor) <= l);
  return RAMPA[i === -1 ? 4 : i];
}

/** "até 120", "120 a 340", …, "mais de 900" (renda em R$) */
export function rotulosClasses(limites, camada) {
  const f = (x) => (camada === "renda" ? brl(x) : Math.round(x).toLocaleString("pt-BR"));
  if (!limites.length) return [];
  return [`até ${f(limites[0])}`, `${f(limites[0])} a ${f(limites[1])}`, `${f(limites[1])} a ${f(limites[2])}`,
    `${f(limites[2])} a ${f(limites[3])}`, `mais de ${f(limites[3])}`];
}

// #641 (QM-03 da P3): a etapa que os pontos do mapa guia mostram, por camada
export const OFERTA_CAMADA = {
  idade_0_4: "creche e pré-escola", idade_5_9: "anos iniciais", idade_10_14: "anos finais",
  idade_15_19: "ensino médio", renda: "escolas privadas (todas as etapas)",
};
/** O raio do ponto pelas matrículas da etapa (área proporcional), de 3 a 10 px. */
export function raioPonto(mat, max) {
  if (!(Number(max) > 0)) return 4;
  return 3 + 7 * Math.sqrt(Math.max(0, Number(mat)) / Number(max));
}

// #645 (QV-03 da P6): "quantas crianças moram longe de uma escola com a etapa?"
const FAIXA_TXT = { idade_0_4: "crianças de 0 a 4 anos", idade_5_9: "crianças de 5 a 9 anos",
  idade_10_14: "jovens de 10 a 14 anos", idade_15_19: "jovens de 15 a 19 anos" };
const pct1 = (v) => `${Number(v).toLocaleString("pt-BR", { minimumFractionDigits: 1, maximumFractionDigits: 1 })}%`;
/**
 * "Em Pindamonhangaba, cerca de 3.239 das 10.207 crianças de 0 a 4 anos
 * (31,7%) moram a mais de 1 km de uma escola com creche; 589 (5,8%) a mais
 * de 2 km."
 */
export function textoLonge(l) {
  if (!l || !(Number(l.total) > 0)) return "";
  const nn = (v) => Math.round(Number(v)).toLocaleString("pt-BR");
  // #1087 (MV-01): com escola da etapa sem coordenada no Censo, a conta não
  // a vê e o número é um teto: "no máximo", não "cerca de"
  const quanto = l.teto ? "no máximo" : "cerca de";
  return `Em ${l.municipio}, ${quanto} ${nn(l.longe_1km)} das ${nn(l.total)} ${FAIXA_TXT[l.camada]} (${pct1(l.pct_1km)}) moram a mais de 1 km `
    + `de uma escola com ${l.etapa}; ${nn(l.longe_2km)} (${pct1(l.pct_2km)}) a mais de 2 km.`;
}

/**
 * #1087 (MV-01): "137 das 310 escolas com creche do município não têm
 * coordenada no Censo e ficam fora da conta: ..." (vazio sem escola fora).
 */
export function textoLongeSemCoordenada(l) {
  const n = Number(l?.escolas_sem_coordenada) || 0;
  if (!n) return "";
  const tot = n + (Number(l.escolas_etapa) || 0);
  const nn = (v) => Number(v).toLocaleString("pt-BR");
  return `${nn(n)} das ${nn(tot)} escolas com ${l.etapa} do município não ${n === 1 ? "tem" : "têm"} coordenada no Censo Escolar `
    + `e ${n === 1 ? "fica" : "ficam"} fora da conta: a criança que mora perto de uma delas conta como longe. `
    + "Por isso o número é um teto, não uma estimativa.";
}
