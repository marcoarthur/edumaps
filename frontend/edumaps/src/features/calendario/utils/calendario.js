// src/features/calendario/utils/calendario.js
//
// #1029: o calendário da escola e da rede. Funções puras (datas em texto
// AAAA-MM-DD, sem fuso: o servidor já devolve o dia de America/Sao_Paulo).

const MESES = ["janeiro", "fevereiro", "março", "abril", "maio", "junho", "julho", "agosto", "setembro", "outubro", "novembro", "dezembro"];
const DIAS = ["domingo", "segunda", "terça", "quarta", "quinta", "sexta", "sábado"];

/** O que cada situação quer dizer, em palavras (a cor nunca é a única pista). */
export const ROTULO_SITUACAO = {
  atrasado: "Atrasado",
  vence_em_breve: "Vence em breve",
  no_prazo: "No prazo",
  feito: "Feito",
  evento: "Agendado",
  janela: "Período",
};

/** O tipo de cada item, para o filtro. */
export const TIPOS = [
  { id: "planos", rotulo: "Plano de gestão", tipos: ["acao", "meta", "plano_fim"] },
  { id: "dinheiro", rotulo: "PDDE e adesões", tipos: ["pdde_execucao", "pdde_prestacao", "adesao"] },
  { id: "reunioes", rotulo: "Reuniões", tipos: ["reuniao"] },
  { id: "autoavaliacao", rotulo: "Autoavaliação", tipos: ["autoavaliacao"] },   // #1044
  { id: "relacoes", rotulo: "Relações", tipos: ["relacao", "relacao_tarefa"] },
  { id: "assessor", rotulo: "Assessor", tipos: ["aponte"] },
  { id: "mural", rotulo: "Mural", tipos: ["eleitoral"] },
  { id: "censo", rotulo: "Censo", tipos: ["censo"] },
  { id: "pedidos", rotulo: "Pedidos da rede", tipos: ["pedido"] },
];

/** O grupo do filtro de um tipo de item. */
export function grupoDoTipo(tipo) {
  return TIPOS.find((g) => g.tipos.includes(tipo))?.id ?? "outros";
}

function partes(d) {
  const [a, m, dia] = d.split("-").map(Number);
  return { a, m, dia };
}

function utc(d) {
  const { a, m, dia } = partes(d);
  return new Date(Date.UTC(a, m - 1, dia));
}

function texto(dt) {
  return dt.toISOString().slice(0, 10);
}

/** "AAAA-MM-DD" de hoje, no relógio local. */
export function hojeLocal(agora = new Date()) {
  const p = (n) => String(n).padStart(2, "0");
  return `${agora.getFullYear()}-${p(agora.getMonth() + 1)}-${p(agora.getDate())}`;
}

/**
 * O período mostrado: dois meses a partir do mês de hoje deslocado por `desloc`.
 * desloc 0 → este mês e o próximo.
 */
export function periodoMeses(desloc = 0, hoje = hojeLocal()) {
  const { a, m } = partes(hoje);
  const ini = new Date(Date.UTC(a, m - 1 + desloc, 1));
  const fim = new Date(Date.UTC(a, m - 1 + desloc + 2, 0));
  return { de: texto(ini), ate: texto(fim) };
}

/** "março de 2094" ou "março e abril de 2094" (ou "dezembro de 2094 a janeiro de 2095"). */
export function rotuloPeriodo(de, ate) {
  const a = partes(de);
  const b = partes(ate);
  if (a.a === b.a && a.m === b.m) return `${MESES[a.m - 1]} de ${a.a}`;
  if (a.a === b.a) return `${MESES[a.m - 1]} e ${MESES[b.m - 1]} de ${a.a}`;
  return `${MESES[a.m - 1]} de ${a.a} a ${MESES[b.m - 1]} de ${b.a}`;
}

/** "12/03" */
export function dataCurta(d) {
  const { m, dia } = partes(d);
  return `${String(dia).padStart(2, "0")}/${String(m).padStart(2, "0")}`;
}

/** "quinta, 12 de março" */
export function dataLonga(d) {
  const dt = utc(d);
  const { m, dia } = partes(d);
  return `${DIAS[dt.getUTCDay()]}, ${dia} de ${MESES[m - 1]}`;
}

/** A segunda-feira da semana do dia. */
export function segundaDaSemana(d) {
  const dt = utc(d);
  const dow = (dt.getUTCDay() + 6) % 7; // segunda = 0
  dt.setUTCDate(dt.getUTCDate() - dow);
  return texto(dt);
}

/** "Semana de 9 a 15 de março" (ou "de 30 de março a 5 de abril"). */
export function rotuloSemana(segunda) {
  const ini = utc(segunda);
  const fim = new Date(ini);
  fim.setUTCDate(fim.getUTCDate() + 6);
  const mi = ini.getUTCMonth();
  const mf = fim.getUTCMonth();
  return mi === mf
    ? `Semana de ${ini.getUTCDate()} a ${fim.getUTCDate()} de ${MESES[mf]}`
    : `Semana de ${ini.getUTCDate()} de ${MESES[mi]} a ${fim.getUTCDate()} de ${MESES[mf]}`;
}

/** Os itens agrupados por semana, na ordem: [{ segunda, rotulo, itens }]. */
export function agruparPorSemana(itens) {
  const grupos = new Map();
  for (const i of itens) {
    const s = segundaDaSemana(i.data);
    if (!grupos.has(s)) grupos.set(s, []);
    grupos.get(s).push(i);
  }
  return [...grupos.keys()].sort().map((s) => ({ segunda: s, rotulo: rotuloSemana(s), itens: grupos.get(s) }));
}

/** O texto da data de um item: "12/03", "12/03, 19:00" ou "15/03 a 25/03". */
export function quando(i) {
  if (i.hora) return `${dataCurta(i.data)}, ${i.hora}`;
  if (i.fim && i.fim !== i.data) return `${dataCurta(i.data)} a ${dataCurta(i.fim)}`;
  return dataCurta(i.data);
}

const plural = (n, um, varios) => `${n} ${n === 1 ? um : varios}`;

/** A frase-resposta da escola: "o que vence este mês?". */
export function respostaEscola(dados) {
  const r = dados?.resumo ?? {};
  const atrasados = dados?.atrasados ?? [];
  const itens = atrasados.slice(0, 3).map((i) => ({
    texto: `${i.titulo} (venceu em ${dataCurta(i.data)})`,
    nivel: "acao",
    acao: { rotulo: "Abrir", href: i.link },
  }));
  if (atrasados.length > 3) itens.push({ texto: `e mais ${plural(atrasados.length - 3, "atrasado", "atrasados")}, na lista abaixo`, nivel: "acao" });
  if (r.proximo) {
    itens.push({ texto: `Próximo prazo: ${r.proximo.titulo}, ${dataLonga(r.proximo.data)}`, nivel: "info", acao: { rotulo: "Abrir", href: r.proximo.link } });
  }
  const noMes = r.prazos_no_mes ?? 0;
  let frase;
  if (atrasados.length) {
    frase = `${plural(atrasados.length, "prazo está atrasado", "prazos estão atrasados")}. Este mês ${noMes === 1 ? "vence 1 prazo" : `vencem ${noMes} prazos`}.`;
  } else if (noMes) {
    frase = `Este mês ${noMes === 1 ? "vence 1 prazo" : `vencem ${noMes} prazos`}; nada está atrasado.`;
  } else {
    frase = "Nada vence este mês e nada está atrasado.";
  }
  return { frase, itens };
}

/** A frase-resposta da rede: "o que vence na rede este mês?". */
export function respostaRede(dados) {
  const r = dados?.resumo ?? {};
  const escolas = dados?.escolas_com_atrasos ?? [];
  const prazos = [...(dados?.atrasados ?? []), ...(dados?.itens ?? []).filter((i) => i.situacao === "vence_em_breve")];
  const itens = [
    ...prazos.slice(0, 2).map((i) => ({
      texto: `${i.titulo}: ${i.situacao === "atrasado" ? "venceu" : "vence"} em ${dataCurta(i.data)}`,
      nivel: "acao",
      acao: { rotulo: "Abrir", href: i.link },
    })),
    ...escolas.slice(0, 3).map((e) => ({
      texto: `${e.nome}: ${plural(e.acoes, "ação atrasada", "ações atrasadas")} desde ${dataCurta(e.desde)}`,
      nivel: "acao",
      acao: { rotulo: "Ver as escolas", href: "/rede/escolas" },
    })),
  ];
  if (escolas.length > 3) itens.push({ texto: `e mais ${plural(escolas.length - 3, "escola", "escolas")} com ações atrasadas, na lista abaixo`, nivel: "acao" });
  const n = r.acoes_no_periodo ?? 0;
  const partesFrase = [
    n ? `${plural(n, "ação das escolas vence", "ações das escolas vencem")} no período` : "Nenhuma ação das escolas vence no período",
    escolas.length ? `${plural(escolas.length, "escola tem", "escolas têm")} ações atrasadas` : "nenhuma escola tem ação atrasada",
  ];
  return { frase: `${partesFrase.join("; ")}.`, itens };
}
