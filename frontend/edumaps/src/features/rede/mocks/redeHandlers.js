// src/features/rede/mocks/redeHandlers.js
// MSW da conta de rede (#394): convite (anônimo), /api/rede (sessão REDE_TOKEN;
// a sessão de admin recebe 403) e /api/admin/rede/contas (sessão de admin).
import { http, HttpResponse } from "msw";
import { CONVITES, REDE_TOKEN, REDE_CONTA, REDE_ESCOLAS, ADMIN_REDE_CONTAS, MUNICIPIOS, REDE_PAINEL, REDE_INDICADORES, REDE_CUSTOS, REDE_CUSTOS_2026, REDE_IDEB_ESPERADO } from "./redeFixtures.js";
import { relatorioMock, planoMockPorId } from "@/features/gestor/mocks/planosHandlers.js";
import { SESSION_TOKEN } from "@/features/gestor/mocks/fixtures.js";

const clone = (x) => JSON.parse(JSON.stringify(x));
let convites;
let contas;
let auditoria;
let proximo;
// #897, #898: as contas das escolas (estado mutável, como as contas de rede)
let contasEscolas;
const ROTULO_CONTA = { confirmada: "confirmada pela rede", a_confirmar: "a confirmar", convite_pendente: "convidada (link ainda não usado)",
                       recusada: "recusada pela rede", sem_conta: "sem conta" };
// #1042: a prévia do lote (o essencial do servidor: fora da rede, e-mail inválido, escola com conta)
function previaLote(texto) {
  const linhas = [];
  let cabecalho = false;
  (texto ?? "").split(/\r?\n/).forEach((l, i) => {
    if (!l.trim()) return;
    const [inep, nome, email, cargo] = l.split(l.includes("\t") ? "\t" : l.includes(";") ? ";" : ",").map((x) => x.trim());
    if (!linhas.length && !cabecalho && !/^\d{8}$/.test(inep)) { cabecalho = true; return; }
    const e = contasEscolas.find((x) => x.cod_inep === Number(inep));
    const motivo = !/^\d{8}$/.test(inep) ? ["inep_invalido", "O INEP tem de ter 8 dígitos."]
      : !e ? ["fora_da_rede", "A escola não é das redes da sua conta (ou não está em atividade)."]
      : !/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email ?? "") ? ["email_invalido", "O e-mail não é válido."]
      : e.contas.length ? ["escola_confirmada", "A escola já tem uma conta confirmada pela rede."] : null;
    linhas.push({ linha: i + 1, cod_inep: inep, nome, email, cargo: cargo || null, escola: e?.nome ?? null,
      situacao: motivo ? "fora" : "convidar", ...(motivo ? { motivo: motivo[0], rotulo: motivo[1] } : {}) });
  });
  const convidar = linhas.filter((l) => l.situacao === "convidar").length;
  return { linhas, cabecalho_ignorado: cabecalho, email_pronto: true, totais: { linhas: linhas.length, convidar, fora: linhas.length - convidar } };
}

function contasEscolasResumo() {
  const ordem = { confirmada: 1, a_confirmar: 2, convite_pendente: 3 };
  const tot = { escolas: contasEscolas.length, confirmada: 0, a_confirmar: 0, convite_pendente: 0, sem_conta: 0, entraram_7d: 1 };
  const escolas = contasEscolas.map((e) => {
    const contas = e.contas.map((c) => {
      const x = { ...c, rotulo: ROTULO_CONTA[c.situacao] };
      if (c.situacao !== "a_confirmar") delete x.email;
      return x;
    });
    const melhor = contas.map((c) => c.situacao).filter((s) => ordem[s]).sort((a, b) => ordem[a] - ordem[b])[0] ?? "sem_conta";
    tot[melhor] += 1;
    return { ...e, contas, situacao: melhor, rotulo: ROTULO_CONTA[melhor],
             ultimo_acesso_em: contas.find((c) => c.situacao === "confirmada")?.ultimo_acesso_em ?? null };
  });
  // #1048: os convites vencidos
  tot.convites_vencidos = contasEscolas.flatMap((e) => e.contas).filter((c) => c.situacao === "convite_pendente" && c.convite_vencido).length;
  return { totais: tot, escolas, email_pronto: true };
}
// #961: o Mural das escolas da rede (estado em memória).
let mural;
// #980: as redes sociais e as fotos
const REDES_SOCIAIS = [
  { rede: "instagram", rotulo: "Instagram" }, { rede: "facebook", rotulo: "Facebook" }, { rede: "youtube", rotulo: "YouTube" },
  { rede: "tiktok", rotulo: "TikTok" }, { rede: "site", rotulo: "Site oficial" },
];
function muralPainel() {
  const r = mural.rede;
  // #985 (PE-03): a fila (fora do ar ou com pedido) e a contagem por escola
  const naFila = (i) => i.retirada || i.pedidos.length;
  const escolas = mural.escolas.map((e) => ({ ...e,
    imagens: { imagens: (e.imagens ?? []).length, na_fila: (e.imagens ?? []).filter(naFila).length },
    fora_do_ar: e.suspensa ? "suspensa" : r.suspensa ? "rede_suspensa" : r.periodos.some((p) => p.vigente) ? "eleitoral" : null }));
  const fila = mural.escolas.flatMap((e) => (e.imagens ?? []).filter(naFila).map((i) => ({ ...i, cod_inep: e.cod_inep, escola: e.nome })));
  return { redes: [r], escolas, fila, redes_sociais_def: REDES_SOCIAIS,
    totais: { escolas: escolas.length, com_mural: escolas.filter((e) => e.publicados).length,
              publicados: escolas.reduce((s, e) => s + e.publicados, 0), fora_do_ar: escolas.filter((e) => e.fora_do_ar).length,
              pedidos_retirada: fila.reduce((t, i) => t + i.pedidos.length, 0) } };
}
export function resetRedeMock({ revisadaNaFila = false } = {}) {
  mural = {
    rede: { tp_dependencia: 3, co_municipio: 1100205, dependencia: "Municipal", municipio: "Porto Velho", uf: "RO",
            suspensa: null, periodos: [], redes_sociais: ["instagram", "facebook", "youtube", "tiktok", "site"], galeria_permitida: true,
            proxima_eleicao: { ano: 2028, esfera: "municipal", primeiro_turno: "2028-10-01", inicio: "2028-07-01", fim: "2028-10-29" },
            lembrete: "A eleição municipal de 2028 é em 01/10/2028 (1º turno). O período eleitoral sugerido começa em 01/07/2028." },
    escolas: [
      { cod_inep: 11000023, nome: "EMEF Rede Um", municipio: "Porto Velho", tp_dependencia: 3, co_municipio: 1100205, publicados: 3, suspensa: null,
        imagens: [{ id: 41, papel: "capa", texto_alt: "Fachada da escola com o portão azul.", largura: 1600, altura: 900, enviada_em: "2026-12-15",
                    // #984: revisada, a imagem fica no ar e o pedido novo vai à fila
                    retirada: revisadaNaFila ? null : { em: "2026-12-16", por: "pedido", motivo: null }, url: "/api/rede/mural/imagens/41",
                    revisada: revisadaNaFila ? { em: "2026-12-16", pela: "escola" } : null,
                    pedidos: [{ id: 7, motivo: "Aparece uma criança na janela.", em: "2026-12-16", aberto: true, decisao: null }] },
                  { id: 42, papel: "galeria", texto_alt: "A horta da escola com os canteiros novos.", largura: 1200, altura: 800, enviada_em: "2026-12-15",
                    retirada: null, revisada: null, url: "/api/rede/mural/imagens/42", pedidos: [] }] },
      { cod_inep: 11000031, nome: "EMEF Rede Dois", municipio: "Porto Velho", tp_dependencia: 3, co_municipio: 1100205, publicados: 0, suspensa: null },
    ],
  };
  contasEscolas = [
    { cod_inep: 11000023, nome: "EMEF Rede Um", municipio: "Porto Velho", uf: "RO",
      contas: [{ id: 901, nome: "Diretora Um", cargo: "Diretora", situacao: "confirmada", ultimo_acesso_em: "2026-12-14T10:00:00-03:00" }] },
    { cod_inep: 11000031, nome: "EMEF Rede Dois", municipio: "Porto Velho", uf: "RO",
      contas: [{ id: 902, nome: "Fulana Dois", cargo: null, email: "fulana@exemplo.test", situacao: "a_confirmar" }] },
    { cod_inep: 11000040, nome: "EMEF Rede Três", municipio: "Porto Velho", uf: "RO", contas: [] },
  ];
  convites = clone(CONVITES);
  contas = clone(ADMIN_REDE_CONTAS);
  auditoria = {};
  proximo = 700;
}
resetRedeMock();

const auth = (request) => request.headers.get("Authorization") ?? "";
const audita = (id, acao) => (auditoria[id] ??= []).unshift({ id: proximo++, acao, ator: "Admin", detalhes: {}, criado_em: "2026-11-12T12:00:00" });
const tokenNovo = () => `N${String(proximo++).padStart(42, "0")}`;

function exigeAdmin(request) {
  if (auth(request) !== `Bearer ${SESSION_TOKEN}`) {
    return HttpResponse.json({ error: "Acesso restrito a administradores da instalação." }, { status: 403 });
  }
  return null;
}

// #894: o quadro das políticas de uma rede de demonstração
export const POLITICAS_REDE = {
  versao: "elegibilidade-v3",
  aviso: "A adesão é a que a rede informa; não há fonte oficial estruturada. Atender aos critérios não garante o recurso: a prioridade de quem recebe primeiro não é avaliada.",
  redes: [{
    tp_dependencia: 3, co_municipio: 1100205, municipio: "Porto Velho", uf: "RO", dependencia: "Municipal", n_escolas: 120, sem_dado: 0,
    politicas: [
      { id: "pneei", nome: "Política Nacional de Educação Especial Inclusiva (PNEEI)", norma: "Decreto nº 12.686/2025", escolas: 98,
        programas: [{ id: "diversidades-educacao-especial", nome: "PDDE Equidade, Diversidades, Educação Especial", escolas: 98 },
                    { id: "equidade-srm", nome: "PDDE Equidade, Sala de Recursos Multifuncionais (SRM)", escolas: 70 }], adesao: null },
      { id: "pnea_escolar", nome: "Política Nacional de Educação Ambiental Escolar", norma: "citada na Res. CD/FNDE nº 8/2026, Anexo I", escolas: 95,
        programas: [{ id: "diversidades-escolas-sustentaveis", nome: "PDDE Equidade, Diversidades, Escolas Sustentáveis", escolas: 95 }],
        adesao: { aderiu: true, data_adesao: "2026-03-10", informado_em: "2026-12-14" } },
      { id: "pronacampo", nome: "Novo Pronacampo", norma: "Portaria MEC nº 538/2025", escolas: 0, programas: [], adesao: null },
    ],
    programas: [
      { id: "diversidades-educacao-especial", nome: "PDDE Equidade, Diversidades, Educação Especial", recebe: 4, atende: 0, depende_rede: 98, depende: 0, nao_atende: 18 },
      { id: "diversidades-escolas-sustentaveis", nome: "PDDE Equidade, Diversidades, Escolas Sustentáveis", recebe: 0, atende: 95, depende_rede: 0, depende: 0, nao_atende: 25 },
    ],
  }],
};

export const redeHandlers = [
  // #1141: a equipe na folha (documento do conselho); por padrão, sem rede municipal
  http.get("/api/rede/equipe", () => HttpResponse.json({ redes: [] })),
  http.get("/api/rede/mural", () => HttpResponse.json(muralPainel())),
  http.put("/api/rede/mural/galeria", async ({ request }) => {
    mural.rede.galeria_permitida = (await request.json()).permitida;
    return HttpResponse.json(muralPainel());
  }),
  http.put("/api/rede/mural/redes-sociais", async ({ request }) => {
    mural.rede.redes_sociais = (await request.json()).redes;
    return HttpResponse.json(muralPainel());
  }),
  http.post("/api/rede/mural/imagens/:id/retirar", async ({ request, params }) => {
    const b = await request.json();
    if ((b.motivo ?? "").trim().length < 10) return HttpResponse.json({ error: "Escreva o motivo da retirada (10 a 500 caracteres)." }, { status: 400 });
    const img = mural.escolas.flatMap((e) => e.imagens ?? []).find((i) => i.id === Number(params.id));
    img.retirada = { em: "2026-12-17", por: "rede", motivo: b.motivo };
    return HttpResponse.json(muralPainel());
  }),
  http.post("/api/rede/mural/imagens/:id/repor", ({ params }) => {
    const img = mural.escolas.flatMap((e) => e.imagens ?? []).find((i) => i.id === Number(params.id));
    img.retirada = null;
    img.pedidos = [];
    return HttpResponse.json(muralPainel());
  }),
  http.get("/api/rede/mural/escolas/:inep/imagens", ({ params }) => {
    const e = mural.escolas.find((x) => x.cod_inep === Number(params.inep));
    if (!e) return HttpResponse.json({ error: "Esta escola não é de uma rede da sua conta." }, { status: 403 });
    return HttpResponse.json({ cod_inep: e.cod_inep, imagens: e.imagens ?? [] });
  }),
  // #1004: os pedidos de retirada do ano, só os totais (dados fictícios)
  http.get("/api/rede/mural/retiradas", () => HttpResponse.json({ ano: 2026, pedidos: 5, fotos: 3, em_aberto: 1, mantidos_pela_rede: 2,
    mantidos_pela_escola: 1, apagados_pela_escola: 1, fora_do_ar_pela_rede: 1,
    regra: "A foto do Mural não pode mostrar pessoa identificável nem nomes, símbolos ou slogans de gestão: é promoção pessoal (Constituição, art. 37, § 1º). Qualquer pessoa pode pedir a retirada, sem login; a foto sai do ar no primeiro pedido, a escola revisa, e a secretaria decide por último. Só os totais da rede: nunca a escola, o texto do pedido ou a foto." })),
  http.get("/api/rede/mural/feed", () => HttpResponse.json({ pagina: 1, por_pagina: 20, total: 1,
    entradas: [{ cod_inep: 11000023, escola: "EMEF Rede Um", tipo: "reuniao", rotulo: "Reunião", titulo: "Conselho de março", publicado_em: "2026-12-10 10:00:00-03" }] })),
  http.post("/api/rede/mural/suspender", async ({ request }) => {
    const b = await request.json();
    if (!b.motivo || b.motivo.trim().length < 10) return HttpResponse.json({ error: "Escreva o motivo da suspensão (10 a 500 caracteres)." }, { status: 400 });
    const s = { motivo: b.motivo, em: "2026-12-17 20:00:00-03", por: "Rede Demo" };
    if (b.cod_inep) mural.escolas.find((e) => e.cod_inep === b.cod_inep).suspensa = s;
    else mural.rede.suspensa = s;
    return HttpResponse.json(muralPainel());
  }),
  http.post("/api/rede/mural/retomar", async ({ request }) => {
    const b = await request.json();
    if (b.cod_inep) mural.escolas.find((e) => e.cod_inep === b.cod_inep).suspensa = null;
    else mural.rede.suspensa = null;
    return HttpResponse.json(muralPainel());
  }),
  http.put("/api/rede/mural/periodo", async ({ request }) => {
    const b = await request.json();
    if (b.fim < b.inicio) return HttpResponse.json({ error: "O fim não pode ser antes do início." }, { status: 400 });
    mural.rede.periodos = [{ id: 1, inicio: b.inicio, fim: b.fim, vigente: false, definido_por: "Rede Demo" }];
    return HttpResponse.json(muralPainel());
  }),
  http.delete("/api/rede/mural/periodo", () => { mural.rede.periodos = []; return HttpResponse.json(muralPainel()); }),
  // --- convite (anônimo) ---
  http.get("/api/rede/convite/:token", ({ params }) => {
    const c = convites[params.token];
    return c ? HttpResponse.json(c) : HttpResponse.json({ error: "Convite não encontrado." }, { status: 404 });
  }),
  http.post("/api/rede/convite/:token", async ({ params, request }) => {
    const { senha } = await request.json();
    const c = convites[params.token];
    if (!c || c.situacao !== "valido") {
      return HttpResponse.json({ error: "Este convite não vale mais (vencido, já usado ou substituído). Peça um novo ao administrador." }, { status: 400 });
    }
    if (!senha || senha.length < 6) return HttpResponse.json({ error: "Dados inválidos" }, { status: 400 });
    c.situacao = "usado";
    return HttpResponse.json({ ok: 1, email: c.email });
  }),

  // --- conta de rede ---
  http.get("/api/rede/me", ({ request }) => {
    if (auth(request) === `Bearer ${REDE_TOKEN}`) return HttpResponse.json(clone(REDE_CONTA));
    if (auth(request) === `Bearer ${SESSION_TOKEN}`) {
      return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    }
    return HttpResponse.json({ error: "Faça login com a conta da rede." }, { status: 401 });
  }),
  http.get("/api/rede/escolas", ({ request }) => {
    if (auth(request) !== `Bearer ${REDE_TOKEN}`) return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    return HttpResponse.json({ escolas: clone(REDE_ESCOLAS) });
  }),

  http.get("/api/rede/painel", ({ request }) => {
    if (auth(request) !== `Bearer ${REDE_TOKEN}`) return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    return HttpResponse.json(clone(REDE_PAINEL));
  }),
  // #993: a trilha de formação (dados fictícios); a rede edita só as suas
  http.get("/api/rede/formacoes", ({ request }) => {
    if (auth(request) !== `Bearer ${REDE_TOKEN}`) return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    return HttpResponse.json({ aviso: "Não é ranking nem recomendação.", redes: [{ tp_dependencia: 3, co_municipio: 9999999, municipio: "Vila Esperança", dependencia: "Municipal" }],
      formacoes: [
        { id: 1, nome: "Curso nacional de gestão escolar", ofertante: "Ofertante nacional fictício", url: "https://exemplo.test/nacional", carga_horaria: 80,
          modalidade: "online", modalidade_rotulo: "a distância (on-line)", gratuito: true, escopo: "nacional", fonte: "Página do curso",
          conferido_em: "2026-12-01", antiga: false, oitenta_ou_mais: true, indicacoes: [] },
      ] });
  }),
  http.put("/api/rede/formacoes/:id/indicacao", async ({ request }) => {
    const b = await request.json();
    return HttpResponse.json({ aviso: "Não é ranking nem recomendação.", formacoes: [
      { id: 1, nome: "Curso nacional de gestão escolar", ofertante: "Ofertante nacional fictício", url: "https://exemplo.test/nacional", carga_horaria: 80,
        modalidade: "online", modalidade_rotulo: "a distância (on-line)", gratuito: true, escopo: "nacional", fonte: "Página do curso",
        conferido_em: "2026-12-01", antiga: false, oitenta_ou_mais: true,
        indicacoes: b.indica ? [{ tp_dependencia: b.tp_dependencia, co_municipio: b.co_municipio, indicada_em: "2026-12-18" }] : [] },
    ] });
  }),
  http.post("/api/rede/formacoes", async ({ request }) => {
    const b = await request.json();
    return HttpResponse.json({ id: 9, aviso: "", formacoes: [{ ...b, id: 9, escopo: "rede", modalidade_rotulo: b.modalidade, antiga: false,
      oitenta_ou_mais: b.carga_horaria >= 80 }] }, { status: 201 });
  }),
  // #992: a gestão no Censo, só o agregado (dados fictícios)
  http.get("/api/rede/gestao-censo", ({ request }) => {
    if (auth(request) !== `Bearer ${REDE_TOKEN}`) return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    return HttpResponse.json({
      ano: 2025,
      aviso: "O Censo Escolar 2025, na data de referência (maio). A proporção é dos gestores da rede, nunca de uma escola; com menos de 5 gestores, o número não aparece, para não expor uma pessoa. Não é nota nem avaliação.",
      redes: [
        { tp_dependencia: 3, co_municipio: 9999999, ano: 2025, nome: "rede municipal de Vila Esperança",
          rede: { gestores: 48, escolas: 46 }, uf: { gestores: 5200, escolas: 5100, nome: "rede municipal de ZZ" },
          itens: [{ chave: "formacao_gestao", rotulo: "Com formação continuada em gestão escolar (80 h ou mais)", rede: 31.3, uf: 27.0 }],
          acesso: [{ chave: "indicacao", rotulo: "Indicação ou escolha da gestão", rede: 41.7, uf: 28.3 }, { chave: "outro", rotulo: "Outro critério", rede: 0, uf: 0 }] },
        { tp_dependencia: 2, co_municipio: 9999999, ano: 2025, nome: "rede estadual de Vila Esperança",
          rede: { suprimido: 1, escolas: 2 }, uf: { gestores: 900, escolas: 880, nome: "rede estadual de ZZ" },
          itens: [{ chave: "formacao_gestao", rotulo: "Com formação continuada em gestão escolar (80 h ou mais)", uf: 22.4 }] },
      ],
    });
  }),
  // #697: o IDEB contra o esperado pelo contexto
  http.get("/api/rede/ideb-esperado", ({ request }) => {
    if (auth(request) !== `Bearer ${REDE_TOKEN}`) return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    return HttpResponse.json(clone(REDE_IDEB_ESPERADO));
  }),
  http.get("/api/rede/indicadores", ({ request }) => {
    if (auth(request) !== `Bearer ${REDE_TOKEN}`) return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    return HttpResponse.json(clone(REDE_INDICADORES));
  }),
  // #780: a evolução das matrículas da rede
  http.get("/api/rede/matriculas", () => HttpResponse.json({ edicoes: [2023, 2024, 2025], n_escolas: 3, fonte: "Censo Escolar (INEP)", base_min: 30,
    etapas: [{ etapa: "total", rotulo: "Educação básica (total)", anos: [{ ano: 2023, total: 500 }, { ano: 2024, total: 480 }, { ano: 2025, total: 470 }],
      variacao: { de: 2023, ate: 2025, n: -30, pct: -6 } }], ganharam: [], perderam: [] })),
  // #719: o dinheiro da rede
  http.get("/api/rede/dinheiro", ({ request }) => {
    if (auth(request) !== `Bearer ${REDE_TOKEN}`) return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    const u = new URL(request.url);
    const escolas = [
      { cod_inep: 11000023, nome: "EMEF Rede Um", dependencia: "Municipal", co_municipio: 1100015, ligacao_rotulo: "FNDE", recebido: 300, por_aluno: 3,
        primeira_parcela: 11, saldo_estimado: 300, saldo_parado_dias: null, situacao_fnde: "PDDE: Inadimplente", pendencia_atual: true, pendencia_uex: true, pendencia_eex: false, pendencia_exercicio: 2025,
        essenciais_abertas: 1, acompanha_execucao: true, alertas: ["depois_do_calendario", "inadimplente", "pendencia"] },
      { cod_inep: 11000031, nome: "EMEF Rede Dois", dependencia: "Municipal", co_municipio: 1100015, ligacao_rotulo: "pelo nome", recebido: 500, por_aluno: 10,
        primeira_parcela: 4, saldo_estimado: null, saldo_parado_dias: null, situacao_fnde: null, pendencia_atual: false, essenciais_abertas: 0, acompanha_execucao: false, alertas: [] },
    ];
    const q = (u.searchParams.get("q") ?? "").toLowerCase();
    const lista = escolas.filter((e) => (!u.searchParams.get("alerta") || e.alertas.length) && (!q || e.nome.toLowerCase().includes(q)));
    return HttpResponse.json({ ano: 2025, saldo_parado_dias: 120, n_escolas: 2, n_com_alerta: 1, n_acompanham: 1, n_sem_acompanhamento: 1, saldo_estimado_acompanhadas: 300, n_alertas_execucao: 2, n_alertas_minimos: 1,
      vinculos: [{ id: 1, tp_dependencia: 3, co_municipio: 1100015, municipio: "ALTA FLORESTA D'OESTE", dependencia: "Municipal" }],
      escolas: lista,
      totais: [{ tp_dependencia: 3, co_municipio: 1100015, municipio: "ALTA FLORESTA D'OESTE", dependencia: "Municipal", fonte: "cgu_municipio",
        nota: "Repasses federais ao município (CGU).", linhas: [{ ano: 2025, programa: "FUNDEB", valor: 1100, rotulo: "Complementação da União ao Fundeb", acao: "00SB" }, { ano: 2025, programa: "ACAO_00VI", valor: 400, rotulo: "Outra ação de educação (código 00VI)", acao: "00VI" }] }],
      nao_ligadas: [{ codigo_ibge: "1100015", ligadas: 2, nao_ligadas: 1, valor_nao_ligado: 70, uex: [{ cnpj_uex: "60719000000199", nome_uex: "APM SEM ESCOLA", total: 70 }] }] });
  }),
  // #720: a execução orçamentária da educação
  http.get("/api/rede/dinheiro/execucao", ({ request }) => {
    if (auth(request) !== `Bearer ${REDE_TOKEN}`) return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    const ano = Number(new URL(request.url).searchParams.get("ano_execucao")) || 2025;
    const linha = (subfuncao, nome, dot, emp, liq, pago, alerta = null) => ({
      subfuncao, nome, dotacao_inicial: dot, dotacao_atualizada: dot, empenhado: emp, liquidado: liq, pago, rp_nao_processados: null,
      pct_empenhado: Math.round((1000 * emp) / dot) / 10, pct_liquidado: Math.round((1000 * liq) / dot) / 10,
      pct_pago: pago == null ? null : Math.round((1000 * pago) / dot) / 10, alerta,
      peso: subfuncao ? Math.round(1000 * dot / 1000) / 10 : null, nao_pago: pago == null ? null : dot - pago, pago_acima_dotacao: pago != null && pago > dot });
    const fechado = ano !== 2026;
    const execucao = fechado
      ? { exercicio: ano, bimestre: 6, fechado: true, simplificado: false, dt_snapshot: "2026-12-02", tem_pago: true,
          total: linha(0, "Educação", 1000, 900, 850, 800),
          subfuncoes: [linha(361, "Ensino Fundamental", 600, 600, 590, 650), linha(365, "Educação Infantil", 300, 300, 260, 200, "baixa"),
                       linha(366, "Educação de Jovens e Adultos", 100, 0, 0, 0, "nula")],
          alertas: [{ subfuncao: 365, nome: "Educação Infantil", tipo: "baixa", texto: "pagou 66,7% da dotação atualizada (abaixo de 70%)" },
                    { subfuncao: 366, nome: "Educação de Jovens e Adultos", tipo: "nula", texto: "dotação sem nenhum empenho no exercício" }],
          metodo: "execucao-v1", limite_pago: 70, aviso: "É a execução declarada pelo ente ao Tesouro Nacional (SICONFI), não a auditoria; vale o julgamento do tribunal de contas." }
      : { exercicio: 2026, bimestre: 4, fechado: false, simplificado: false, dt_snapshot: "2026-12-02", tem_pago: false,
          total: linha(0, "Educação", 1100, 500, 300, null), subfuncoes: [linha(366, "Educação de Jovens e Adultos", 100, 0, 0, null)],
          alertas: [], metodo: "execucao-v1", limite_pago: 70, aviso: "É a execução declarada pelo ente ao Tesouro Nacional (SICONFI), não a auditoria; vale o julgamento do tribunal de contas." };
    const minimos = { exercicio: ano, bimestre: fechado ? 6 : 4, fechado, simplificado: false, dt_snapshot: "2026-12-02", algum_declarado: true,
        indicadores: [
          { indicador: "mde", nome: "Manutenção e desenvolvimento do ensino (MDE)", minimo_legal: 25, base: "das receitas de impostos", pct_aplicado: 24.1, declarado: true, alerta: fechado ? "abaixo" : null },
          { indicador: "fundeb_70", nome: "Fundeb na remuneração dos profissionais da educação", minimo_legal: 70, base: "do Fundeb", pct_aplicado: 80.73, declarado: true, alerta: null },
          { indicador: "vaat_infantil", nome: "Complementação VAAT na educação infantil", minimo_legal: 50, base: "da complementação VAAT", pct_aplicado: null, declarado: false, alerta: null },
          { indicador: "vaat_capital", nome: "Complementação VAAT em despesas de capital", minimo_legal: 15, base: "da complementação VAAT", pct_aplicado: null, declarado: false, alerta: null },
        ],
        alertas: fechado ? [{ indicador: "mde", nome: "Manutenção e desenvolvimento do ensino (MDE)", texto: "declarou 24,1% das receitas de impostos, abaixo do mínimo legal de 25%" }] : [],
        metodo: "minimos-v2", aviso: "É o que o ente declarou ao Tesouro (SICONFI, RREO Anexo 14). Não é a verificação legal; vale o julgamento do tribunal de contas.",
        fonte: { nome: "SICONFI (Tesouro Nacional): RREO Anexo 14, demonstrativo simplificado" },
        margem: 1, na_margem: fechado ? [{ indicador: "fundeb_70", nome: "Fundeb na remuneração dos profissionais da educação" }] : [],
        serie: [
          { indicador: "mde", nome: "Manutenção e desenvolvimento do ensino (MDE)", minimo_legal: 25, anos: [
            { exercicio: 2024, bimestre: 6, fechado: true, pct_aplicado: 27.4, margem: 2.4, na_margem: false, abaixo: false },
            { exercicio: 2025, bimestre: 6, fechado: true, pct_aplicado: 24.1, margem: -0.9, na_margem: false, abaixo: true }] },
          { indicador: "fundeb_70", nome: "Fundeb na remuneração dos profissionais da educação", minimo_legal: 70, anos: [
            { exercicio: 2024, bimestre: 6, fechado: true, pct_aplicado: 75, margem: 5, na_margem: false, abaixo: false },
            { exercicio: 2025, bimestre: 6, fechado: true, pct_aplicado: 70.5, margem: 0.5, na_margem: true, abaixo: false }] },
        ] };
    return HttpResponse.json({ n_alertas: execucao.alertas.length, n_alertas_minimos: minimos.alertas.length, execucao: [
      { ente: "1100015", esfera: "M", nome: "ALTA FLORESTA D'OESTE", anos: [{ exercicio: 2026, bimestre: 4 }, { exercicio: 2025, bimestre: 6 }], execucao, minimos },
      { ente: "11", esfera: "E", nome: "Estado (RO)", anos: [], execucao: null, minimos: null },
    ] });
  }),
  // #842: as normas do PDDE nas ações das escolas
  http.get("/api/rede/diretrizes", ({ request }) => {
    if (auth(request) !== `Bearer ${REDE_TOKEN}`) return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    const ano = Number(new URL(request.url).searchParams.get("ano"));
    const linha = (o) => ({ acoes: 0, vedacao_seguida: 0, vedacao_sem_decisao: 0, sem_base: 0, nao_consultada: 0, alerta: true, ...o });
    return HttpResponse.json({
      ano, prazo_prestacao: `${ano}-03-31`, n_escolas: 2,
      aviso: "Trechos indicados por um método automático (diretrizes-v2). Não é parecer: a decisão e o motivo são da escola.",
      totais: { acoes: 5, vedacao_seguida: 1, vedacao_sem_decisao: 1, sem_base: 1, nao_consultada: 1 },
      linhas: [
        linha({ cod_inep: 11000023, escola: "EMEF Rede Um", programa: "PDDE Básico", acoes: 2, vedacao_seguida: 1, sem_base: 1 }),
        linha({ cod_inep: 11000023, escola: "EMEF Rede Um", programa: "PDDE Qualidade", acoes: 1, vedacao_sem_decisao: 1 }),
        linha({ cod_inep: 11000031, escola: "EMEF Rede Dois", programa: "Sem programa", acoes: 1, nao_consultada: 1, alerta: false }),
        linha({ cod_inep: 11000031, escola: "EMEF Rede Dois", programa: "PDDE Básico", acoes: 1, alerta: false }),
      ],
      acoes: [
        { cod_inep: 11000023, escola: "EMEF Rede Um", programa: "PDDE Básico", categoria: "vedacao_seguida", acao_id: 1, acao: "Pagar o vigia",
          plano_id: 5, plano: "Plano 2026", estado: "ha_vedacao", sem_norma: false, decisao: "seguir_apesar", motivo: "Verba própria",
          versao: "diretrizes-v2", consultada_em: `${ano}-02-01`, trecho: { norma: "Resolução CD/FNDE nº 15/2021", dispositivo: "Art. 4º, § 2º, II" } },
        { cod_inep: 11000023, escola: "EMEF Rede Um", programa: "PDDE Básico", categoria: "sem_base", acao_id: 2, acao: "Reforma da quadra",
          plano_id: 5, plano: "Plano 2026", estado: "nao_encontrei", sem_norma: true, versao: "diretrizes-v2", consultada_em: `${ano}-02-02` },
        { cod_inep: 11000023, escola: "EMEF Rede Um", programa: "PDDE Qualidade", categoria: "vedacao_sem_decisao", acao_id: 3, acao: "Pagar a oficineira",
          plano_id: 5, plano: "Plano 2026", estado: "ha_vedacao", sem_norma: false, versao: "diretrizes-v2", consultada_em: `${ano}-02-03` },
      ],
    });
  }),
  // #859: os apontes do assessor nas escolas da rede
  http.get("/api/rede/assessor", ({ request }) => {
    if (auth(request) !== `Bearer ${REDE_TOKEN}`) return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    const est = { virou_acao: 0, virou_necessidade: 0, dispensado: 0, sem_resposta: 0, nao_vista: 0, sem_conta: 0, resolvido: 0 };
    return HttpResponse.json({
      ano: 2026, versao: "assessor-v1", n_escolas: 2, n_escolas_sem_conta: 1,
      // #899: a leitura gravada
      leitura: { escolas_sem_leitura: 0, escolas_desatualizadas: 0, mais_antiga: "2026-12-15T08:00", mais_recente: "2026-12-15T09:30",
                 pede_atualizacao: false, atualizando: false },
      aviso: "Apontes das regras assessor-v1 sobre os dados de cada escola. A rede só lê: o desfecho e o motivo são da escola.",
      sem_prazo: [{ tp_dependencia: 3, co_municipio: 1100205, municipio: "Porto Velho", dependencia: "Municipal" }],
      totais: { apontes: 3, ...est, dispensado: 1, sem_resposta: 1, nao_vista: 1 },
      // #895: o resumo por sinal e de quem é a pendência
      por_sinal: [
        { sinal: "pdde_sem_registro", rotulo: "PDDE sem gasto registrado no plano", escolas: 2, apontes: 2, escolas_pendentes: 1, ...est, dispensado: 1, nao_vista: 1 },
        { sinal: "pendencia_fnde", rotulo: "Pendência no FNDE", escolas: 1, apontes: 1, escolas_pendentes: 1, ...est, sem_resposta: 1,
          responsavel: { escola: 1, rede: 0, ambas: 0 }, frase: "1 escola com pendência no FNDE em aberto: 1 da escola (UEx)." },
      ],
      linhas: [
        { cod_inep: 11000023, escola: "EMEF Rede Um", sinal: "pdde_sem_registro", rotulo: "PDDE sem gasto registrado no plano", apontes: 1, ...est, dispensado: 1, pendente: false },
        { cod_inep: 11000023, escola: "EMEF Rede Um", sinal: "pendencia_fnde", rotulo: "Pendência no FNDE", apontes: 1, ...est, sem_resposta: 1, pendente: true },
        { cod_inep: 11000031, escola: "EMEF Rede Dois", sinal: "pdde_sem_registro", rotulo: "PDDE sem gasto registrado no plano", apontes: 1, ...est, nao_vista: 1, pendente: true },
      ],
      apontes: [
        { id: 1, cod_inep: 11000023, escola: "EMEF Rede Um", sinal: "pdde_sem_registro", rotulo: "PDDE sem gasto registrado no plano",
          frase: "A escola recebeu R$ 1.000,00 do PDDE em 2025 e o plano não registra gasto: registre as ações pagas com o PDDE para acompanhar o saldo.",
          prazo: null, estado: "dispensado", motivo: "Os gastos estão no caderno da APM", desde: "2026-12-10", desfecho_em: "2026-12-10", versao: "assessor-v1" },
        { id: 2, cod_inep: 11000023, escola: "EMEF Rede Um", sinal: "pendencia_fnde", rotulo: "Pendência no FNDE",
          frase: "Há pendência da escola (UEx) na prestação de contas do PDDE no FNDE, exercício 2025. Confira no PDDE Info o que falta.",
          prazo: null, estado: "sem_resposta", motivo: null, desde: "2026-12-10", desfecho_em: null, versao: "assessor-v1" },
        { id: 3, cod_inep: 11000031, escola: "EMEF Rede Dois", sinal: "pdde_sem_registro", rotulo: "PDDE sem gasto registrado no plano",
          frase: "A escola recebeu R$ 500,00 do PDDE em 2025 e o plano não registra gasto: registre as ações pagas com o PDDE para acompanhar o saldo.",
          prazo: null, estado: "nao_vista", motivo: null, desde: "2026-12-10", desfecho_em: null, versao: "assessor-v1" },
      ],
    });
  }),
  // #718: a manutenção das escolas da rede
  http.get("/api/rede/manutencao", ({ request }) => {
    if (auth(request) !== `Bearer ${REDE_TOKEN}`) return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    return HttpResponse.json({ ano: 2026, versao: "manutencao-v1", escolas: [
      { cod_inep: 11000023, nome: "EMEF Rede Um", essenciais: 3, desejaveis: 1, custo_informado: 8000, sem_custo: 2, repasse_por_aluno: 10, saldo_estimado: 500, acompanha_pdde: true },
      { cod_inep: 11000031, nome: "EMEF Rede Dois", essenciais: 0, desejaveis: 2, custo_informado: null, sem_custo: 2, repasse_por_aluno: 25, saldo_estimado: null, acompanha_pdde: false },
    ] });
  }),
  // #869: as janelas de adesão aos programas do PDDE
  http.post("/api/rede/assessor/atualizar", ({ request }) => {
    if (auth(request) !== `Bearer ${REDE_TOKEN}`) return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    return HttpResponse.json({ ok: 1, job_id: 7, ja_pendente: 0 }, { status: 202 });
  }),
  // #897, #898: as contas das escolas da rede
  http.get("/api/rede/contas-escolas", ({ request }) => {
    if (auth(request) !== `Bearer ${REDE_TOKEN}`) return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    return HttpResponse.json(contasEscolasResumo());
  }),
  http.put("/api/rede/contas-escolas/:id", async ({ request, params }) => {
    if (auth(request) !== `Bearer ${REDE_TOKEN}`) return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    const { situacao } = await request.json();
    const c = contasEscolas.flatMap((e) => e.contas).find((x) => x.id === Number(params.id));
    if (!c) return HttpResponse.json({ error: "Conta não encontrada nas escolas da sua rede." }, { status: 404 });
    c.situacao = situacao;
    return HttpResponse.json({ id: c.id, situacao });
  }),
  http.post("/api/rede/escolas/:inep/convite", async ({ request, params }) => {
    if (auth(request) !== `Bearer ${REDE_TOKEN}`) return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    const b = await request.json();
    const e = contasEscolas.find((x) => x.cod_inep === Number(params.inep));
    if (!e) return HttpResponse.json({ error: "Escola fora das redes da sua conta." }, { status: 404 });
    const conta = { id: proximo++, nome: b.nome, cargo: b.cargo, situacao: "convite_pendente" };
    e.contas.push(conta);
    return HttpResponse.json({ conta, convite: { token: tokenNovo(), expira_em: "2026-12-22T12:00:00" } }, { status: 201 });
  }),
  // #1042: o convite em lote, por e-mail
  http.post("/api/rede/escolas/convites/previa", async ({ request }) => {
    if (auth(request) !== `Bearer ${REDE_TOKEN}`) return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    return HttpResponse.json(previaLote((await request.json()).texto));
  }),
  http.post("/api/rede/escolas/convites", async ({ request }) => {
    if (auth(request) !== `Bearer ${REDE_TOKEN}`) return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    const p = previaLote((await request.json()).texto);
    let convidadas = 0;
    for (const l of p.linhas) {
      if (l.situacao !== "convidar") continue;
      const e = contasEscolas.find((x) => x.cod_inep === Number(l.cod_inep));
      const id = proximo++;
      e.contas.push({ id, nome: l.nome, cargo: l.cargo, situacao: "convite_pendente", convite_email_em: null, convite_email_falhou: false });
      Object.assign(l, { situacao: "convidada", conta_id: id });
      convidadas++;
    }
    return HttpResponse.json({ ...p, totais: { linhas: p.totais.linhas, convidadas, fora: p.totais.linhas - convidadas } }, { status: 201 });
  }),
  http.post("/api/rede/contas-escolas/convites-vencidos/reenviar", ({ request }) => {
    if (auth(request) !== `Bearer ${REDE_TOKEN}`) return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    const vencidas = contasEscolas.flatMap((e) => e.contas).filter((c) => c.situacao === "convite_pendente" && c.convite_vencido);
    vencidas.forEach((c) => { c.convite_vencido = false; c.convite_expira_em = "2026-12-29T12:00:00-03:00"; });
    return HttpResponse.json({ enfileirados: vencidas.length }, { status: 202 });
  }),
  http.post("/api/rede/contas-escolas/:id/convite-email", ({ request }) => {
    if (auth(request) !== `Bearer ${REDE_TOKEN}`) return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    return HttpResponse.json({ enfileirado: true }, { status: 202 });
  }),
  http.post("/api/rede/contas-escolas/:id/convite", ({ request }) => {
    if (auth(request) !== `Bearer ${REDE_TOKEN}`) return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    return HttpResponse.json({ token: tokenNovo(), expira_em: "2026-12-22T12:00:00" }, { status: 201 });
  }),
  // #894: a que políticas aderir e quantas escolas isso abre
  http.get("/api/rede/politicas", ({ request }) => {
    if (auth(request) !== `Bearer ${REDE_TOKEN}`) return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    return HttpResponse.json(POLITICAS_REDE);
  }),
  http.put("/api/rede/politicas", async ({ request }) => {
    if (auth(request) !== `Bearer ${REDE_TOKEN}`) return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    const b = await request.json();
    const adesao = b.aderiu === null ? null : { aderiu: b.aderiu, data_adesao: b.data_adesao ?? null, informado_em: "2026-12-15" };
    return HttpResponse.json({ politica: b.politica, adesao });
  }),
  http.get("/api/rede/adesoes", ({ request }) => {
    if (auth(request) !== `Bearer ${REDE_TOKEN}`) return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    return HttpResponse.json({ programas: [{ id: "equidade-srm", nome: "PDDE Equidade, Sala de Recursos Multifuncionais (SRM)" }],
      redes: [{ tp_dependencia: 3, co_municipio: 1100015, municipio: "ALTA FLORESTA D'OESTE", dependencia: "Municipal" }], janelas: [] });
  }),
  // #717: a prestação de contas do PDDE na rede
  http.get("/api/rede/pdde/prazos", ({ request }) => {
    if (auth(request) !== `Bearer ${REDE_TOKEN}`) return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    const ano = Number(new URL(request.url).searchParams.get("ano"));
    return HttpResponse.json({ ano, redes: [{ tp_dependencia: 3, co_municipio: 1100015, municipio: "ALTA FLORESTA D'OESTE", dependencia: "Municipal",
      ano, prazo_execucao: null, prazo_prestacao: null, definido_em: null }] });
  }),
  http.put("/api/rede/pdde/prazos", async ({ request }) => {
    if (auth(request) !== `Bearer ${REDE_TOKEN}`) return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    const b = await request.json();
    return HttpResponse.json({ ano: b.ano, redes: [{ tp_dependencia: 3, co_municipio: 1100015, municipio: "ALTA FLORESTA D'OESTE", dependencia: "Municipal",
      ano: b.ano, prazo_execucao: b.prazo_execucao, prazo_prestacao: b.prazo_prestacao, definido_em: "2026-12-02" }] });
  }),
  http.get("/api/rede/pdde/adimplencia", ({ request }) => {
    if (auth(request) !== `Bearer ${REDE_TOKEN}`) return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    // #758: sem ?ano=, o último exercício com dado (2025), não o ano corrente
    const ano = Number(new URL(request.url).searchParams.get("ano")) || 2025;
    return HttpResponse.json({ ano, anos: [2025, 2024], n_escolas: 3, inadimplentes: 1, suspensas: 1, com_pendencia: 2, sem_dado: 1,
      com_pendencia_uex: 1, com_pendencia_eex: 1, exercicios_pendencia_eex: [2025],
      // #788: o PDDE devido e o pago no exercício da pendência, pelo dono
      retido: { exercicios: [2025], metodo: "pdde-retido-v2",
        aviso: "O FNDE não publica o motivo de cada pagamento retido: a tela mostra que a pendência e a falta de pagamento coincidem, sem afirmar que uma causou a outra.",
        linhas: [
          { dono: "sem", rotulo: "sem pendência", escolas: 0, devido: 0, pago: 0, sem_pagar: 0, escolas_sem_pagamento: 0 },
          { dono: "uex", rotulo: "pendência só da escola (UEx)", escolas: 1, devido: 800, pago: 0, sem_pagar: 800, escolas_sem_pagamento: 1 },
          { dono: "eex", rotulo: "pendência da prefeitura (EEx/EM)", escolas: 1, devido: 3500, pago: 0, sem_pagar: 3500, escolas_sem_pagamento: 1 },
        ] },
      escolas: [
        { cod_inep: 11000023, nome: "EMEF Rede Um", situacoes: "PDDE: Inadimplente", inadimplente: true, suspensao: true, pendencia_atual: true,
          pendencia_uex: true, pendencia_eex: false, pendencia_exercicio: 2025, devido: 800, pago: 0 },
        { cod_inep: 11000031, nome: "EMEF Rede Dois", situacoes: "PDDE: Adimplente", inadimplente: false, suspensao: false, pendencia_atual: true,
          pendencia_uex: false, pendencia_eex: true, pendencia_exercicio: 2025, devido: 3500, pago: 0 },
      ] });
  }),
  // #716: o saldo do PDDE parado nas escolas da rede
  http.get("/api/rede/pdde/saldo-parado", ({ request }) => {
    if (auth(request) !== `Bearer ${REDE_TOKEN}`) return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    return HttpResponse.json({ dias: 120, n_escolas: 3, escolas: [{ cod_inep: 11000023, nome: "EMEF Rede Um", valor: 500, desde: "202409", dias: 400 }] });
  }),
  http.get("/api/rede/custos", ({ request }) => {
    if (auth(request) !== `Bearer ${REDE_TOKEN}`) return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    const ex = Number(new URL(request.url).searchParams.get("exercicio")) || null;
    if (ex === 2026) return HttpResponse.json(clone(REDE_CUSTOS_2026));
    if (ex) return HttpResponse.json({ ...clone(REDE_CUSTOS_2026), exercicio: ex,
      consolidado: { por_fonte: [], total: 0, total_executado: null, n_acoes_sem_custo: 0, n_acoes_sem_executado: 0,
                     n_acoes_sem_prazo: 1, n_executado_sem_data: 0, n_escolas_com_custo: 0, exercicio: ex, exercicios: [2025, 2026] },
      escolas: [] });
    return HttpResponse.json(clone(REDE_CUSTOS));
  }),
  http.get("/api/rede/escolas/:inep/planos/:id/relatorio", ({ request, params }) => {
    if (auth(request) !== `Bearer ${REDE_TOKEN}`) return HttpResponse.json({ error: "Acesso restrito às contas de rede." }, { status: 403 });
    if (!REDE_PAINEL.escolas.some((e) => e.cod_inep === Number(params.inep))) {
      return HttpResponse.json({ error: "Esta escola não é de uma rede da sua conta." }, { status: 403 });
    }
    const p = Number(params.inep) === 11000040 ? planoMockPorId(params.id) : null;
    if (!p) return HttpResponse.json({ error: "Plano não encontrado." }, { status: 404 });
    return HttpResponse.json(relatorioMock(p, "Técnica pedagógica", Number(new URL(request.url).searchParams.get("exercicio")) || null));
  }),

  // --- admin ---
  http.get("/api/admin/rede/contas", ({ request }) => exigeAdmin(request) ?? HttpResponse.json({ contas: clone(contas) })),
  http.post("/api/admin/rede/contas", async ({ request }) => {
    const negado = exigeAdmin(request);
    if (negado) return negado;
    const b = await request.json();
    if (contas.some((c) => c.email === b.email)) {
      return HttpResponse.json({ error: "Este e-mail já tem conta na plataforma." }, { status: 409 });
    }
    const conta = { id: proximo++, nome: b.nome, email: b.email, cargo: b.cargo ?? null, senha_definida: false,
                    convite_pendente: { expira_em: "2026-11-19T12:00:00" }, vinculos: [], criada_em: "2026-11-12T12:00:00" };
    contas.push(conta);
    audita(conta.id, "conta_criada");
    audita(conta.id, "convite_gerado");
    return HttpResponse.json({ conta, convite: { token: tokenNovo(), expira_em: "2026-11-19T12:00:00" } }, { status: 201 });
  }),
  http.post("/api/admin/rede/contas/:id/convite", ({ request, params }) => {
    const negado = exigeAdmin(request);
    if (negado) return negado;
    const c = contas.find((x) => x.id === Number(params.id));
    if (!c) return HttpResponse.json({ error: "Conta de rede não encontrada." }, { status: 404 });
    c.convite_pendente = { expira_em: "2026-11-19T12:00:00" };
    audita(c.id, "convite_gerado");
    return HttpResponse.json({ token: tokenNovo(), expira_em: "2026-11-19T12:00:00" }, { status: 201 });
  }),
  http.post("/api/admin/rede/contas/:id/vinculos", async ({ request, params }) => {
    const negado = exigeAdmin(request);
    if (negado) return negado;
    const c = contas.find((x) => x.id === Number(params.id));
    const { tp_dependencia, co_municipio } = await request.json();
    const mun = MUNICIPIOS[co_municipio];
    if (!mun) return HttpResponse.json({ error: "Município não encontrado no Censo." }, { status: 400 });
    if (c.vinculos.some((v) => v.tp_dependencia === tp_dependencia && v.co_municipio === co_municipio)) {
      return HttpResponse.json({ error: "Esta conta já tem esta rede." }, { status: 409 });
    }
    const v = { id: proximo++, tp_dependencia, dependencia: tp_dependencia === 2 ? "Estadual" : "Municipal",
                co_municipio, municipio: mun.municipio, uf: mun.uf, concedido_em: "2026-11-12T12:00:00" };
    c.vinculos.push(v);
    audita(c.id, "vinculo_concedido");
    return HttpResponse.json(v, { status: 201 });
  }),
  http.delete("/api/admin/rede/contas/:id/vinculos/:vid", ({ request, params }) => {
    const negado = exigeAdmin(request);
    if (negado) return negado;
    const c = contas.find((x) => x.id === Number(params.id));
    c.vinculos = c.vinculos.filter((v) => v.id !== Number(params.vid));
    audita(c.id, "vinculo_revogado");
    return HttpResponse.json({ revogado: true });
  }),
  http.get("/api/admin/rede/contas/:id/auditoria", ({ request, params }) => exigeAdmin(request)
    ?? HttpResponse.json({ auditoria: clone(auditoria[Number(params.id)] ?? []) })),
];
