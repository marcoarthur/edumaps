// src/features/gestor/mocks/muralHandlers.js
// MSW do Mural Público (lado do gestor, #953/#955). Estado em memória por
// "tipo:id". Reproduz as regras que a tela precisa ver: a prévia com o
// conteúdo, o 422 quando não pode, o cargo no lugar do nome (MP-04).
import { http, HttpResponse } from "msw";
import { SESSION_TOKEN } from "./fixtures.js";

const BASE = "/api/gestor/:cod_inep/mural";

function okAuth(request) {
  const auth = request.headers.get("Authorization") ?? "";
  if (auth !== `Bearer ${SESSION_TOKEN}`) {
    return HttpResponse.json({ error: "Faça login como gestor." }, { status: 401 });
  }
  return null;
}

let publicados = new Map(); // "tipo:id" -> { estado, primeira_publicacao }
let campos = new Map(); // "acao:id" -> { responsavel_cargo, mostrar_nome, resumo_publico }
let contestacoes = [];
let foraDoAr = null;
let imagensPendentes = { fora_do_ar: 0, na_fila: 0 };
export function resetMuralMock({ comContestacao = false, suspenso = false, imagens = { fora_do_ar: 0, na_fila: 0 } } = {}) {
  imagensPendentes = imagens;
  foraDoAr = suspenso ? { motivo: "suspensa", texto: "O Mural desta escola está suspenso pela secretaria de educação. Nada foi apagado." } : null;
  publicados = new Map();
  campos = new Map();
  contestacoes = comContestacao
    ? [{ id: 1, texto: "A parceria terminou em agosto.", resposta: null, titulo: "Instituto Ler Mais", em: "2026-12-10", prazo: "2026-12-25", respondida_em: null }]
    : [];
}
resetMuralMock();

// #980: a identidade da escola no Mural (a capa, os links, a retirada).
const REDES = [
  { rede: "instagram", rotulo: "Instagram", exemplo: "https://www.instagram.com/…" },
  { rede: "facebook", rotulo: "Facebook", exemplo: "https://www.facebook.com/…" },
  { rede: "youtube", rotulo: "YouTube", exemplo: "https://www.youtube.com/…" },
  { rede: "tiktok", rotulo: "TikTok", exemplo: "https://www.tiktok.com/…" },
  { rede: "site", rotulo: "Site oficial", exemplo: "https://….gov.br ou https://….edu.br" },
];
let identidade;
export function resetIdentidadeMock({ capa = null, permitidas = REDES.map((r) => r.rede), galeria = [], galeriaPermitida = true, limite = 12 } = {}) {
  identidade = {
    capa, links: [],
    // #981: a galeria
    galeria, galeria_permitida: galeriaPermitida, limite_galeria: limite,
    entradas_ligaveis: [
      { id: 501, tipo: "acao", rotulo: "Ação do plano", titulo: "Horta da escola" },
      { id: 502, tipo: "pdde", rotulo: "Demonstrativo do PDDE", titulo: "PDDE 2026" },
    ],
    aviso_pdde: "Na foto do PDDE, não mostre marca, sala ou local de guarda dos equipamentos: mostre a obra ou o espaço.", redes: REDES, redes_permitidas: permitidas, aviso_links: "Perfis mantidos pela escola. O EduMaps não confere o conteúdo deles.",
    regras: { max_bytes: 614400, max_lado: 1600, min_lado: 200, alt_min: 10, alt_max: 200, formatos: ["image/jpeg", "image/webp"],
              declaracao: "Declaro que a imagem não mostra criança, adolescente ou outra pessoa identificável, nem nomes, símbolos ou slogans de gestão (promoção pessoal)." },
  };
}
resetIdentidadeMock();
const identidadeHandlers = [
  http.get(`${BASE}/identidade`, ({ request }) => okAuth(request) ?? HttpResponse.json(identidade)),
  http.put(`${BASE}/identidade/links`, async ({ request }) => {
    const e = okAuth(request); if (e) return e;
    const { links } = await request.json();
    const bad = links.find((l) => l.url && !l.url.startsWith("https://"));
    if (bad) return HttpResponse.json({ error: "Use o endereço completo, começando com https://." }, { status: 400 });
    identidade.links = links.filter((l) => l.url);
    return HttpResponse.json(identidade);
  }),
  http.post(`${BASE}/identidade/capa`, async ({ request }) => {
    const e = okAuth(request); if (e) return e;
    const f = await request.formData();
    if (f.get("declaracao") !== "1") return HttpResponse.json({ error: "Marque a declaração." }, { status: 400 });
    identidade.capa = { id: 31, papel: "capa", mime: "image/jpeg", largura: 1600, altura: 900, tamanho: 210000,
                        texto_alt: f.get("texto_alt"), enviada_em: "2026-12-17", retirada: null, pedidos: [] };
    return HttpResponse.json(identidade);
  }),
  http.get(`${BASE}/imagens/:id`, ({ request }) => okAuth(request) ?? new HttpResponse(new Blob(["jpeg"], { type: "image/jpeg" }), { headers: { "Content-Type": "image/jpeg" } })),
  http.post(`${BASE}/imagens/:id/repor`, ({ request, params }) => {
    const e = okAuth(request); if (e) return e;
    const id = Number(params.id);
    const img = identidade.capa?.id === id ? identidade.capa : identidade.galeria.find((g) => g.id === id);
    if (img?.retirada?.por === "rede") return HttpResponse.json({ error: "A secretaria de educação retirou esta imagem; só ela pode repor." }, { status: 403 });
    const decisao = img.retirada ? "repor" : "manter";   // #984: no ar com pedido na fila, mantém
    const reposta = { ...img, retirada: null, revisada: { em: "2026-12-17", pela: "escola" },
      pedidos: (img.pedidos ?? []).map((p) => ({ ...p, aberto: false, decisao })) };
    if (identidade.capa?.id === id) identidade.capa = reposta;
    else identidade.galeria = identidade.galeria.map((g) => (g.id === id ? reposta : g));
    return HttpResponse.json(identidade);
  }),
  http.delete(`${BASE}/imagens/:id`, ({ request, params }) => {
    const e = okAuth(request); if (e) return e;
    const id = Number(params.id);
    if (identidade.capa?.id === id) identidade.capa = null;
    identidade.galeria = identidade.galeria.filter((g) => g.id !== id);
    return HttpResponse.json(identidade);
  }),
  // #981: a galeria
  http.post(`${BASE}/identidade/galeria`, async ({ request }) => {
    const e = okAuth(request); if (e) return e;
    const f = await request.formData();
    if (f.get("declaracao") !== "1") return HttpResponse.json({ error: "Marque a declaração." }, { status: 400 });
    if (identidade.galeria.length >= identidade.limite_galeria) return HttpResponse.json({ error: "A galeria tem no máximo 12 imagens." }, { status: 409 });
    const id = 700 + identidade.galeria.length + 1;
    identidade.galeria = [...identidade.galeria, {
      id, papel: "galeria", mime: "image/jpeg", largura: 1600, altura: 1200, tamanho: 200000, texto_alt: f.get("texto_alt"),
      enviada_em: "2026-12-17", retirada: null, pedidos: [], ordem: identidade.galeria.length + 1,
      entrada_id: f.get("entrada_id") ? Number(f.get("entrada_id")) : null, data_foto: f.get("data_foto") || null,
    }];
    return HttpResponse.json(identidade);
  }),
  http.put(`${BASE}/identidade/galeria/ordem`, async ({ request }) => {
    const e = okAuth(request); if (e) return e;
    const { ids } = await request.json();
    identidade.galeria = ids.map((id, i) => ({ ...identidade.galeria.find((g) => g.id === id), ordem: i + 1 }));
    return HttpResponse.json(identidade);
  }),
  http.put(`${BASE}/imagens/:id`, async ({ request, params }) => {
    const e = okAuth(request); if (e) return e;
    const b = await request.json();
    identidade.galeria = identidade.galeria.map((g) => (g.id === Number(params.id)
      ? { ...g, entrada_id: b.entrada_id ?? null, data_foto: b.data_foto || null } : g));
    return HttpResponse.json(identidade);
  }),
];

const chave = (p) => `${p.tipo}:${p.origem_id}`;

function previa(tipo, id) {
  if (tipo === "acao") {
    const c = campos.get(`acao:${id}`) ?? { responsavel_cargo: null, mostrar_nome: false, resumo_publico: null };
    const conteudo = { titulo: `Ação ${id}`, situacao: "Em andamento", prazo: "2026-12-31", plano: "Plano", objetivo: "Objetivo", evidencias: [] };
    if (c.responsavel_cargo) conteudo.responsavel = c.mostrar_nome ? `Maria (${c.responsavel_cargo})` : c.responsavel_cargo;
    if (c.resumo_publico) conteudo.resumo = c.resumo_publico;
    return { tipo, rotulo: "Ação do plano", origem_id: Number(id), conteudo, pode: true, problemas: [], motivo: null, selo: "Dado autodeclarado pela gestão da escola", campos: { responsavel: "Maria", ...c } };
  }
  if (tipo === "pdde") {
    const c = campos.get(`pdde:${id}`) ?? { nota: null };
    const conteudo = { titulo: `PDDE ${id}: o recebido e o gasto`, exercicio: Number(id),
      recebido: { total: 3705, custeio: 2227.5, capital: 1477.5, selo: "Dado oficial do FNDE",
        fonte: { nome: "FNDE, PDDE Info: repasses por escola", url: "https://www.fnde.gov.br/pddeinfo" },
        por_destinacao: [{ destinacao: "PDDE Basico - 1 Parcela", custeio: 1227.5, capital: 1227.5, total: 2455, pago_em: "22/05/2026" },
                         { destinacao: "PDDE Basico - 2 Parcela", custeio: 1000, capital: 250, total: 1250, pago_em: "26/09/2026" }] },
      gasto: { total: 2200.25, n_acoes: 2, selo: "Dado autodeclarado pela gestão da escola" }, saldo: 1504.75 };
    if (c.nota) conteudo.nota = c.nota;
    return { tipo, rotulo: "Dinheiro do PDDE", origem_id: Number(id), conteudo, pode: true, problemas: [], motivo: null,
      selo: "Dado autodeclarado pela gestão da escola", campos: c };
  }
  if (tipo === "consulta") {
    const c = campos.get(`consulta:${id}`) ?? { metodologia: null };
    const padrao = "Pesquisa on-line aberta à comunidade escolar, uma resposta por dispositivo.";
    return { tipo, rotulo: "Consulta à comunidade", origem_id: Number(id),
      conteudo: { titulo: `Pesquisa ${id}`, periodo: "01/12/2026 a 10/12/2026", total_respostas: 12, metodologia: c.metodologia ?? padrao,
        perguntas: [{ pergunta: "O horário está bom?", tipo: "escolha única", respondentes: 12,
          opcoes: [{ opcao: "Sim", n: 7, pct: 58.3 }, { opcao: "Não", n: 4, pct: 33.3 }], outras: { menos_de: 3 } }] },
      pode: true, problemas: [], motivo: null, selo: "Dado autodeclarado pela gestão da escola",
      campos: { metodologia: c.metodologia, metodologia_padrao: padrao } };
  }
  if (tipo === "reuniao") {
    const c = campos.get(`reuniao:${id}`) ?? { deliberacoes: null, conselho_aprovou_em: null };
    const conteudo = { titulo: `Reunião ${id}`, data: "2026-12-10" };
    if (c.deliberacoes) conteudo.deliberacoes = c.deliberacoes;
    if (c.conselho_aprovou_em) conteudo.conselho = `Aprovada pelo conselho escolar em ${c.conselho_aprovou_em.split("-").reverse().join("/")}`;
    return { tipo, rotulo: "Reunião", origem_id: Number(id), conteudo, pode: !!c.deliberacoes, problemas: [],
      motivo: c.deliberacoes ? null : "Escreva as deliberações para o Mural (a ata nunca é publicada).",
      selo: "Dado autodeclarado pela gestão da escola", campos: c };
  }
  if (tipo === "documento") {
    const c = campos.get(`documento:${id}`) ?? { tipo_documento: null, descricao_publica: null, arquivo_publico: false };
    const conteudo = { titulo: `Documento ${id}`, versao: 1, versao_data: "2026-12-01" };
    if (c.tipo_documento) conteudo.tipo_documento = "Projeto político-pedagógico";
    if (c.descricao_publica) conteudo.resumo = c.descricao_publica;
    if (c.arquivo_publico) conteudo.arquivo = { url: `/mural/x/documento/${id}`, formato: "PDF", tamanho: "12 KB" };
    return { tipo, rotulo: "Documento", origem_id: Number(id), conteudo, pode: !!c.tipo_documento, problemas: [],
      motivo: c.tipo_documento ? null : "Informe o tipo do documento (PPP, regimento, plano…).", selo: "Dado autodeclarado pela gestão da escola",
      campos: { ...c, tipos: [{ valor: "ppp", rotulo: "Projeto político-pedagógico" }, { valor: "outro", rotulo: "Outro" }] } };
  }
  return { tipo, rotulo: "Meta do plano", origem_id: Number(id), conteudo: { titulo: `Meta ${id}`, linha_base: 40, alvo: 70 }, pode: true, problemas: [], motivo: null, selo: "Dado autodeclarado pela gestão da escola" };
}

function item(tipo, id) {
  const e = publicados.get(`${tipo}:${id}`);
  return { publicado: e?.estado === "publicado", ...(e ? { estado: e.estado, primeira_publicacao: e.primeira_publicacao } : {}), previa: previa(tipo, id) };
}

export const gestorMuralHandlers = [
  ...identidadeHandlers,
  http.get(BASE, ({ request }) => {
    const n = okAuth(request); if (n) return n;
    const entradas = [...publicados.entries()].map(([k, v]) => {
      const [tipo, id] = k.split(":");
      return { tipo, origem_id: Number(id), estado: v.estado };
    });
    const pub = entradas.filter((e) => e.estado === "publicado").length;
    return HttpResponse.json({ contador: { publicados: pub, publicaveis: 4, nao_publicados: Math.max(0, 4 - pub), por_tipo: {} }, entradas,
      contestacoes_pendentes: contestacoes.filter((c) => !c.resposta).length, fora_do_ar: foraDoAr, imagens_pendentes: imagensPendentes });
  }),
  http.get(`${BASE}/contestacoes`, ({ request }) => {
    const n = okAuth(request); if (n) return n;
    return HttpResponse.json({ prazo_dias: 15, contestacoes });
  }),
  http.post(`${BASE}/contestacoes/:id/responder`, async ({ request, params }) => {
    const n = okAuth(request); if (n) return n;
    const { resposta } = await request.json();
    if (/\d{4}-\d{4}/.test(resposta ?? "")) {
      return HttpResponse.json({ error: "A resposta é pública e parece um telefone. Tire o dado pessoal." }, { status: 422 });
    }
    const c = contestacoes.find((x) => x.id === Number(params.id));
    if (!c) return HttpResponse.json({ error: "Contestação não encontrada." }, { status: 404 });
    Object.assign(c, { resposta, respondida_em: "2026-12-17" });
    return HttpResponse.json({ ok: true });
  }),
  http.get(`${BASE}/:tipo/:id`, ({ request, params }) => {
    const n = okAuth(request); if (n) return n;
    return HttpResponse.json(item(params.tipo, params.id));
  }),
  http.post(`${BASE}/:tipo/:id/publicar`, ({ request, params }) => {
    const n = okAuth(request); if (n) return n;
    const k = `${params.tipo}:${params.id}`;
    publicados.set(k, { estado: "publicado", primeira_publicacao: publicados.get(k)?.primeira_publicacao ?? "2026-12-17T10:00:00" });
    return HttpResponse.json({ estado: "publicado" });
  }),
  http.post(`${BASE}/:tipo/:id/despublicar`, ({ request, params }) => {
    const n = okAuth(request); if (n) return n;
    const k = `${params.tipo}:${params.id}`;
    if (publicados.get(k)?.estado !== "publicado") return HttpResponse.json({ error: "Esta entrada não está no Mural." }, { status: 404 });
    publicados.set(k, { ...publicados.get(k), estado: "despublicado" });
    return HttpResponse.json({ estado: "despublicado" });
  }),
  http.put(`${BASE}/:tipo/:id/campos`, async ({ request, params }) => {
    const n = okAuth(request); if (n) return n;
    const b = await request.json();
    if (b.mostrar_nome && !b.responsavel_cargo) {
      return HttpResponse.json({ error: "Para mostrar o nome, informe também o cargo ou a função." }, { status: 400 });
    }
    if (params.tipo === "pdde") {
      campos.set(`pdde:${params.id}`, { nota: b.nota || null });
      return HttpResponse.json(item(params.tipo, params.id));
    }
    if (params.tipo === "consulta") {
      campos.set(`consulta:${params.id}`, { metodologia: b.metodologia || null });
      return HttpResponse.json(item(params.tipo, params.id));
    }
    if (params.tipo === "reuniao") {
      campos.set(`reuniao:${params.id}`, { deliberacoes: b.deliberacoes || null, conselho_aprovou_em: b.conselho_aprovou_em || null });
      return HttpResponse.json(item(params.tipo, params.id));
    }
    if (params.tipo === "documento") {
      if (b.arquivo_publico && !b.conferi_arquivo) {
        return HttpResponse.json({ error: "Para publicar o arquivo, confirme que conferiu que ele não tem dado pessoal." }, { status: 400 });
      }
      campos.set(`documento:${params.id}`, { tipo_documento: b.tipo_documento || null, descricao_publica: b.descricao_publica || null, arquivo_publico: !!b.arquivo_publico });
      return HttpResponse.json(item(params.tipo, params.id));
    }
    campos.set(`acao:${params.id}`, { responsavel_cargo: b.responsavel_cargo || null, mostrar_nome: !!b.mostrar_nome, resumo_publico: b.resumo_publico || null });
    return HttpResponse.json(item(params.tipo, params.id));
  }),
];
