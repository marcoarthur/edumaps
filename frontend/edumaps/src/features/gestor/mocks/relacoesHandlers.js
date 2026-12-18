// src/features/gestor/mocks/relacoesHandlers.js
// MSW handlers das Relações Institucionais (base /api/gestor/:cod_inep/relacoes).
// Exigem a sessão do gestor (Bearer SESSION_TOKEN) — espelha o backend.
import { http, HttpResponse } from "msw";
import {
  CATEGORIAS_RELACOES,
  ENTIDADES_RELACOES,
  RELACOES_RELACOES,
  INTERACOES_RELACAO,
  DOCUMENTOS_RELACAO,
  TAREFAS_RELACAO,
  INDICADORES_RELACOES,
  INEP_RELACOES,
} from "./relacoesFixtures.js";
import { SESSION_TOKEN } from "./fixtures.js";

const BASE = "/api/gestor/:cod_inep/relacoes";

function okAuth(request) {
  const auth = request.headers.get("Authorization") ?? "";
  if (auth !== `Bearer ${SESSION_TOKEN}`) {
    return HttpResponse.json({ error: "Faça login como gestor." }, { status: 401 });
  }
  return null;
}

const clone = (x) => JSON.parse(JSON.stringify(x));

const mem = new Map();
function stateFor(inep) {
  if (!mem.has(inep)) {
    mem.set(inep, {
      categorias: clone(CATEGORIAS_RELACOES),
      entidades: clone(ENTIDADES_RELACOES),
      relacoes: clone(RELACOES_RELACOES).map((r) => ({
        ...r,
        interacoes: r.id === 1 ? clone(INTERACOES_RELACAO) : [],
        documentos: r.id === 1 ? clone(DOCUMENTOS_RELACAO) : [],
        tarefas: r.id === 1 ? clone(TAREFAS_RELACAO) : [],
      })),
      proximos: { categoria: 100, entidade: 100, relacao: 500, interacao: 100, documento: 100, tarefa: 100 },
    });
  }
  return mem.get(inep);
}

function entNome(estab, id) {
  return estab.entidades.find((e) => e.id === id)?.nome ?? null;
}
function entTipo(estab, id) {
  return estab.entidades.find((e) => e.id === id)?.tipo ?? null;
}

function relacaoOut(estab, r) {
  const { interacoes, documentos, tarefas, ...rest } = r;
  return {
    ...rest,
    entidade_nome: entNome(estab, r.entidade_id),
    entidade_tipo: entTipo(estab, r.entidade_id),
  };
}

// #989: as associações do entorno (fictícias) e o registro nas relações
export const ASSOCIACOES_ENTORNO = [
  { cnpj: "98900001000155", nome: "Capoeira Água de Beber", razao_social: "ASSOCIACAO DE CAPOEIRA AGUA DE BEBER",
    areas: ["cultura", "esporte"], area: "cultura e arte, esporte", bairro: "Jardim das Flores", desde: "2010",
    edicao: "2026-11", distancia_m: 540, aproximada: 0 },
  { cnpj: "98900002000107", nome: "Leitura Viva", razao_social: "INSTITUTO LEITURA VIVA",
    areas: ["educacao"], area: "educação", bairro: "Centro", desde: "2015", edicao: "2026-11", distancia_m: 1200, aproximada: 0 },
];
function buscaAssociacoes(estab, q, area) {
  const sem = (t) => (t ?? "").normalize("NFD").replace(/\p{Mn}/gu, "").toLowerCase();
  const reg = Object.fromEntries(estab.entidades.filter((e) => e.identificador).map((e) => [e.identificador.replace(/\D/g, ""), e.id]));
  const perto = ASSOCIACOES_ENTORNO
    .filter((a) => (!q || sem(`${a.nome} ${a.razao_social}`).includes(sem(q))) && (!area || a.areas.includes(area)))
    .map((a) => ({ ...a, entidade_id: reg[a.cnpj] ?? null }));
  return { disponivel: true, escola_sem_ponto: 0, perto, total: perto.length, longe: [], municipio: [], municipio_total: 9,
           edicao: "2026-11", areas: [{ area: "cultura" }, { area: "esporte" }, { area: "educacao" }] };
}

export const gestorRelacoesHandlers = [
  http.get(`${BASE}/associacoes`, ({ request, params }) => {
    const denied = okAuth(request);
    if (denied) return denied;
    const u = new URL(request.url);
    return HttpResponse.json(buscaAssociacoes(stateFor(params.cod_inep), u.searchParams.get("q"), u.searchParams.get("area")));
  }),
  http.post(`${BASE}/associacoes/:cnpj`, ({ request, params }) => {
    const denied = okAuth(request);
    if (denied) return denied;
    const a = ASSOCIACOES_ENTORNO.find((x) => x.cnpj === params.cnpj);
    if (!a) return HttpResponse.json({ error: "Associação não encontrada." }, { status: 404 });
    const estab = stateFor(params.cod_inep);
    let ent = estab.entidades.find((e) => (e.identificador ?? "").replace(/\D/g, "") === a.cnpj);
    const entidade_nova = !ent;
    if (!ent) {
      ent = { id: estab.proximos.entidade++, tipo: "Instituições parceiras", nome: a.nome, identificador: a.cnpj, responsavel_externo: null,
              email: null, telefone: null, site: null, endereco: null, observacoes: null,
              atributos: { origem: "associacoes-v1", cnpj: a.cnpj, bairro: a.bairro }, n_relacoes: 0, updated_at: new Date().toISOString() };
      estab.entidades.push(ent);
    }
    let rel = estab.relacoes.find((r) => r.entidade_id === ent.id && r.atributos?.origem === "associacoes-v1" && !["concluida", "cancelada"].includes(r.status));
    const relacao_nova = !rel;
    if (!rel) {
      rel = { id: estab.proximos.relacao++, entidade_id: ent.id, finalidade: "Parceria", assunto: `Parceria com ${a.nome}`, descricao: null,
              status: "aberta", prioridade: "media", responsavel_interno: null, inicio: null, proxima_acao: null, prazo: null, vencida: 0,
              atributos: { origem: "associacoes-v1" }, interacoes: [], documentos: [], tarefas: [], updated_at: new Date().toISOString() };
      estab.relacoes.push(rel);
      ent.n_relacoes += 1;
    }
    return HttpResponse.json({ entidade: ent, relacao: relacaoOut(estab, rel), entidade_nova: entidade_nova ? 1 : 0, relacao_nova: relacao_nova ? 1 : 0 },
                             { status: relacao_nova ? 201 : 200 });
  }),
  // ------------------------------ índice -----------------------------------
  http.get(BASE, ({ request, params }) => {
    const denied = okAuth(request);
    if (denied) return denied;
    if (params.cod_inep !== INEP_RELACOES) {
      return HttpResponse.json({ categorias: [], entidades: [], relacoes: [] });
    }
    const estab = stateFor(params.cod_inep);
    const url = new URL(request.url);
    const status = url.searchParams.get("status");
    const prioridade = url.searchParams.get("prioridade");
    const entidade = url.searchParams.get("entidade_id");
    const vencidas = url.searchParams.get("vencidas");
    const q = url.searchParams.get("q");

    let relacoes = estab.relacoes.map((r) => relacaoOut(estab, r));
    if (status) relacoes = relacoes.filter((r) => r.status === status);
    if (prioridade) relacoes = relacoes.filter((r) => r.prioridade === prioridade);
    if (entidade) relacoes = relacoes.filter((r) => r.entidade_id === Number(entidade));
    if (vencidas) relacoes = relacoes.filter((r) => r.vencida);
    if (q) {
      const t = q.toLowerCase();
      relacoes = relacoes.filter(
        (r) =>
          r.assunto.toLowerCase().includes(t) ||
          (r.entidade_nome ?? "").toLowerCase().includes(t),
      );
    }

    return HttpResponse.json({
      categorias: estab.categorias,
      entidades: estab.entidades,
      relacoes,
    });
  }),

  // ---------------------------- categorias ---------------------------------
  http.post(`${BASE}/categorias`, async ({ request, params }) => {
    const denied = okAuth(request);
    if (denied) return denied;
    const body = await request.json();
    if (!body.eixo || !body.nome) {
      return HttpResponse.json({ error: "Informe eixo e nome da categoria." }, { status: 400 });
    }
    const estab = stateFor(params.cod_inep);
    if (estab.categorias.some((c) => c.eixo === body.eixo && c.nome.toLowerCase() === body.nome.toLowerCase())) {
      return HttpResponse.json({ error: "Já existe uma categoria com este nome para este eixo." }, { status: 409 });
    }
    const cat = { id: estab.proximos.categoria++, eixo: body.eixo, nome: body.nome, origem: "manual", n_entidades: 0 };
    estab.categorias.push(cat);
    return HttpResponse.json(cat, { status: 201 });
  }),

  http.put(`${BASE}/categorias/:id`, async ({ request, params }) => {
    const denied = okAuth(request);
    if (denied) return denied;
    const body = await request.json();
    const estab = stateFor(params.cod_inep);
    const cat = estab.categorias.find((c) => c.id === Number(params.id));
    if (!cat) return HttpResponse.json({ error: "Categoria não encontrada" }, { status: 404 });
    cat.eixo = body.eixo;
    cat.nome = body.nome;
    return HttpResponse.json(cat);
  }),

  http.delete(`${BASE}/categorias/:id`, ({ request, params }) => {
    const denied = okAuth(request);
    if (denied) return denied;
    const estab = stateFor(params.cod_inep);
    const idx = estab.categorias.findIndex((c) => c.id === Number(params.id));
    if (idx !== -1) estab.categorias.splice(idx, 1);
    return new HttpResponse(null, { status: 204 });
  }),

  // ----------------------------- entidades ---------------------------------
  http.get(`${BASE}/entidades`, ({ request, params }) => {
    const denied = okAuth(request);
    if (denied) return denied;
    const estab = stateFor(params.cod_inep);
    const url = new URL(request.url);
    const tipo = url.searchParams.get("tipo");
    const q = url.searchParams.get("q");
    let lista = estab.entidades;
    if (tipo) lista = lista.filter((e) => e.tipo === tipo);
    if (q) lista = lista.filter((e) => e.nome.toLowerCase().includes(q.toLowerCase()));
    return HttpResponse.json(lista);
  }),

  http.post(`${BASE}/entidades`, async ({ request, params }) => {
    const denied = okAuth(request);
    if (denied) return denied;
    const body = await request.json();
    if (!body.nome || !body.nome.trim()) {
      return HttpResponse.json({ error: "Informe o nome da entidade." }, { status: 400 });
    }
    const estab = stateFor(params.cod_inep);
    if (estab.entidades.some((e) => e.nome.toLowerCase() === body.nome.toLowerCase())) {
      return HttpResponse.json({ error: "Já existe uma entidade com este nome nesta escola." }, { status: 409 });
    }
    const ent = {
      id: estab.proximos.entidade++,
      tipo: body.tipo ?? null,
      nome: body.nome,
      identificador: body.identificador ?? null,
      responsavel_externo: body.responsavel_externo ?? null,
      email: body.email ?? null,
      telefone: body.telefone ?? null,
      site: body.site ?? null,
      endereco: body.endereco ?? null,
      observacoes: body.observacoes ?? null,
      atributos: body.atributos ?? {},
      n_relacoes: 0,
      updated_at: new Date().toISOString(),
    };
    estab.entidades.push(ent);
    return HttpResponse.json(ent, { status: 201 });
  }),

  http.get(`${BASE}/entidades/:id`, ({ request, params }) => {
    const denied = okAuth(request);
    if (denied) return denied;
    const estab = stateFor(params.cod_inep);
    const ent = estab.entidades.find((e) => e.id === Number(params.id));
    if (!ent) return HttpResponse.json({ error: "Entidade não encontrada" }, { status: 404 });
    return HttpResponse.json(ent);
  }),

  http.put(`${BASE}/entidades/:id`, async ({ request, params }) => {
    const denied = okAuth(request);
    if (denied) return denied;
    const body = await request.json();
    const estab = stateFor(params.cod_inep);
    const ent = estab.entidades.find((e) => e.id === Number(params.id));
    if (!ent) return HttpResponse.json({ error: "Entidade não encontrada" }, { status: 404 });
    Object.assign(ent, {
      tipo: body.tipo ?? null,
      nome: body.nome,
      identificador: body.identificador ?? null,
      responsavel_externo: body.responsavel_externo ?? null,
      email: body.email ?? null,
      telefone: body.telefone ?? null,
      site: body.site ?? null,
      endereco: body.endereco ?? null,
      observacoes: body.observacoes ?? null,
      atributos: body.atributos ?? {},
      updated_at: new Date().toISOString(),
    });
    return HttpResponse.json(ent);
  }),

  http.delete(`${BASE}/entidades/:id`, ({ request, params }) => {
    const denied = okAuth(request);
    if (denied) return denied;
    const estab = stateFor(params.cod_inep);
    const id = Number(params.id);
    if (estab.relacoes.some((r) => r.entidade_id === id)) {
      return HttpResponse.json({ error: "Não é possível excluir: a entidade tem relações registradas." }, { status: 409 });
    }
    const idx = estab.entidades.findIndex((e) => e.id === id);
    if (idx !== -1) estab.entidades.splice(idx, 1);
    return new HttpResponse(null, { status: 204 });
  }),

  // ------------------------------ relações ---------------------------------
  http.post(BASE, async ({ request, params }) => {
    const denied = okAuth(request);
    if (denied) return denied;
    const body = await request.json();
    if (!body.entidade_id || !body.assunto) {
      return HttpResponse.json({ error: "Informe a entidade e o assunto." }, { status: 400 });
    }
    const estab = stateFor(params.cod_inep);
    if (!estab.entidades.some((e) => e.id === body.entidade_id)) {
      return HttpResponse.json({ error: "Entidade não encontrada para esta escola" }, { status: 404 });
    }
    const rel = {
      id: estab.proximos.relacao++,
      entidade_id: body.entidade_id,
      finalidade: body.finalidade ?? null,
      assunto: body.assunto,
      descricao: body.descricao ?? null,
      status: body.status ?? "aberta",
      prioridade: body.prioridade ?? "media",
      responsavel_interno: body.responsavel_interno ?? null,
      inicio: body.inicio ?? null,
      proxima_acao: body.proxima_acao ?? null,
      prazo: body.prazo ?? null,
      vencida: 0,
      atributos: body.atributos ?? {},
      updated_at: new Date().toISOString(),
    };
    estab.relacoes.unshift(rel);
    return HttpResponse.json(relacaoOut(estab, rel), { status: 201 });
  }),

  http.get(`${BASE}/agenda`, ({ request, params }) => {
    const denied = okAuth(request);
    if (denied) return denied;
    const estab = stateFor(params.cod_inep);
    const url = new URL(request.url);
    const de = url.searchParams.get("de");
    const ate = url.searchParams.get("ate");

    let lista = estab.relacoes
      .map((r) => relacaoOut(estab, r))
      .filter((r) => !["concluida", "cancelada"].includes(r.status))
      .filter((r) => r.prazo || r.proxima_acao);
    if (de) lista = lista.filter((r) => r.prazo && r.prazo >= de);
    if (ate) lista = lista.filter((r) => r.prazo && r.prazo <= ate);
    lista.sort((a, b) => (a.prazo ?? "9999") .localeCompare(b.prazo ?? "9999"));

    return HttpResponse.json({
      de,
      ate,
      total: lista.length,
      vencidas: lista.filter((r) => r.vencida).length,
      itens: lista.filter((r) => r.prazo),
      sem_prazo: lista.filter((r) => !r.prazo),
    });
  }),

  http.get(`${BASE}/indicadores`, ({ request, params }) => {
    const denied = okAuth(request);
    if (denied) return denied;
    if (params.cod_inep !== INEP_RELACOES) {
      return HttpResponse.json({
        resumo: { relacoes_abertas: 0, vencidas: 0, concluidas: 0, entidades: 0, tarefas_pendentes: 0, tarefas_vencidas: 0 },
        por_grupo: [],
        sem_atividade: [],
        tempo_medio_primeira_interacao_dias: null,
      });
    }
    return HttpResponse.json(clone(INDICADORES_RELACOES));
  }),

  http.get(`${BASE}/:id`, ({ request, params }) => {
    const denied = okAuth(request);
    if (denied) return denied;
    const estab = stateFor(params.cod_inep);
    const rel = estab.relacoes.find((r) => r.id === Number(params.id));
    if (!rel) return HttpResponse.json({ error: "Relação não encontrada" }, { status: 404 });
    return HttpResponse.json({
      ...relacaoOut(estab, rel),
      interacoes: rel.interacoes ?? [],
      documentos: rel.documentos ?? [],
      tarefas: rel.tarefas ?? [],
    });
  }),

  // ------------------------------ tarefas ---------------------------------
  http.post(`${BASE}/:id/tarefas`, async ({ request, params }) => {
    const denied = okAuth(request);
    if (denied) return denied;
    const body = await request.json();
    if (!body.descricao || !body.descricao.trim()) {
      return HttpResponse.json({ error: "Descreva a tarefa." }, { status: 400 });
    }
    const estab = stateFor(params.cod_inep);
    const rel = estab.relacoes.find((r) => r.id === Number(params.id));
    if (!rel) return HttpResponse.json({ error: "Relação não encontrada" }, { status: 404 });
    const tarefa = {
      id: estab.proximos.tarefa++,
      descricao: body.descricao,
      responsavel: body.responsavel ?? null,
      prazo: body.prazo ?? null,
      status: body.status ?? "pendente",
      concluida_em: null,
      created_at: new Date().toISOString(),
      updated_at: new Date().toISOString(),
    };
    rel.tarefas = [...(rel.tarefas ?? []), tarefa];
    return HttpResponse.json(tarefa, { status: 201 });
  }),

  http.put(`${BASE}/:id/tarefas/:tarefa_id`, async ({ request, params }) => {
    const denied = okAuth(request);
    if (denied) return denied;
    const body = await request.json();
    const estab = stateFor(params.cod_inep);
    const rel = estab.relacoes.find((r) => r.id === Number(params.id));
    const tarefa = (rel?.tarefas ?? []).find((t) => t.id === Number(params.tarefa_id));
    if (!tarefa) return HttpResponse.json({ error: "Tarefa não encontrada" }, { status: 404 });
    const status = body.status ?? "pendente";
    Object.assign(tarefa, {
      descricao: body.descricao,
      responsavel: body.responsavel ?? null,
      prazo: body.prazo ?? null,
      status,
      concluida_em: status === "concluida" ? new Date().toISOString() : null,
      updated_at: new Date().toISOString(),
    });
    return HttpResponse.json(tarefa);
  }),

  http.delete(`${BASE}/:id/tarefas/:tarefa_id`, ({ request, params }) => {
    const denied = okAuth(request);
    if (denied) return denied;
    const estab = stateFor(params.cod_inep);
    const rel = estab.relacoes.find((r) => r.id === Number(params.id));
    if (rel) rel.tarefas = (rel.tarefas ?? []).filter((t) => t.id !== Number(params.tarefa_id));
    return new HttpResponse(null, { status: 204 });
  }),

  // --------------------------- interações ---------------------------------
  http.post(`${BASE}/:id/interacoes`, async ({ request, params }) => {
    const denied = okAuth(request);
    if (denied) return denied;
    const body = await request.json();
    if (!body.assunto || !body.assunto.trim()) {
      return HttpResponse.json({ error: "Informe o assunto da interação." }, { status: 400 });
    }
    const estab = stateFor(params.cod_inep);
    const rel = estab.relacoes.find((r) => r.id === Number(params.id));
    if (!rel) return HttpResponse.json({ error: "Relação não encontrada" }, { status: 404 });
    const inter = {
      id: estab.proximos.interacao++,
      data: body.data ?? null,
      canal: body.canal ?? null,
      participante: body.participante ?? null,
      assunto: body.assunto,
      descricao: body.descricao ?? null,
      resultado: body.resultado ?? null,
      created_at: new Date().toISOString(),
      updated_at: new Date().toISOString(),
    };
    rel.interacoes = [...(rel.interacoes ?? []), inter];
    return HttpResponse.json(inter, { status: 201 });
  }),

  http.put(`${BASE}/:id/interacoes/:interacao_id`, async ({ request, params }) => {
    const denied = okAuth(request);
    if (denied) return denied;
    const body = await request.json();
    const estab = stateFor(params.cod_inep);
    const rel = estab.relacoes.find((r) => r.id === Number(params.id));
    const inter = (rel?.interacoes ?? []).find((i) => i.id === Number(params.interacao_id));
    if (!inter) return HttpResponse.json({ error: "Interação não encontrada" }, { status: 404 });
    Object.assign(inter, {
      data: body.data ?? null,
      canal: body.canal ?? null,
      participante: body.participante ?? null,
      assunto: body.assunto,
      descricao: body.descricao ?? null,
      resultado: body.resultado ?? null,
      updated_at: new Date().toISOString(),
    });
    return HttpResponse.json(inter);
  }),

  http.delete(`${BASE}/:id/interacoes/:interacao_id`, ({ request, params }) => {
    const denied = okAuth(request);
    if (denied) return denied;
    const estab = stateFor(params.cod_inep);
    const rel = estab.relacoes.find((r) => r.id === Number(params.id));
    if (rel) rel.interacoes = (rel.interacoes ?? []).filter((i) => i.id !== Number(params.interacao_id));
    return new HttpResponse(null, { status: 204 });
  }),

  // --------------------------- documentos ---------------------------------
  http.post(`${BASE}/:id/documentos`, async ({ request, params }) => {
    const denied = okAuth(request);
    if (denied) return denied;
    const estab = stateFor(params.cod_inep);
    const rel = estab.relacoes.find((r) => r.id === Number(params.id));
    if (!rel) return HttpResponse.json({ error: "Relação não encontrada" }, { status: 404 });

    const form = await request.formData();
    const arquivo = form.get("arquivo");
    const nomePart = form.get("_original_nome");
    const file = typeof arquivo === "string" ? null : arquivo;
    const nome = (nomePart?.toString() || file?.name || file?.filename || "").split("\\").pop().split("/").pop();
    if (!file || !nome) {
      return HttpResponse.json({ error: 'O documento é obrigatório (campo "arquivo").' }, { status: 400 });
    }
    const ext = (nome.split(".").pop() ?? "").toLowerCase();
    const permitidas = ["pdf", "docx", "xlsx", "png", "jpg", "jpeg", "txt"];
    if (!permitidas.includes(ext)) {
      return HttpResponse.json({ error: "Extensão não permitida. Use PDF, DOCX, XLSX, PNG, JPG ou TXT." }, { status: 400 });
    }
    const doc = {
      id: estab.proximos.documento++,
      tipo: form.get("tipo")?.toString() || null,
      data: form.get("data")?.toString() || null,
      referencia: form.get("referencia")?.toString() || null,
      nome_original: nome,
      mime: "application/octet-stream",
      tamanho: file.size ?? 0,
      created_at: new Date().toISOString(),
    };
    rel.documentos = [doc, ...(rel.documentos ?? [])];
    return HttpResponse.json({ id: doc.id, documentos: rel.documentos }, { status: 201 });
  }),

  http.get(`${BASE}/:id/documentos/:documento_id`, ({ request, params }) => {
    const denied = okAuth(request);
    if (denied) return denied;
    const estab = stateFor(params.cod_inep);
    const rel = estab.relacoes.find((r) => r.id === Number(params.id));
    const doc = (rel?.documentos ?? []).find((d) => d.id === Number(params.documento_id));
    if (!doc) return HttpResponse.json({ error: "Documento não encontrado" }, { status: 404 });
    return new HttpResponse("conteudo-do-documento-mock", {
      status: 200,
      headers: { "Content-Disposition": `attachment; filename="${doc.nome_original}"` },
    });
  }),

  http.delete(`${BASE}/:id/documentos/:documento_id`, ({ request, params }) => {
    const denied = okAuth(request);
    if (denied) return denied;
    const estab = stateFor(params.cod_inep);
    const rel = estab.relacoes.find((r) => r.id === Number(params.id));
    if (rel) rel.documentos = (rel.documentos ?? []).filter((d) => d.id !== Number(params.documento_id));
    return new HttpResponse(null, { status: 204 });
  }),

  http.put(`${BASE}/:id`, async ({ request, params }) => {
    const denied = okAuth(request);
    if (denied) return denied;
    const body = await request.json();
    const estab = stateFor(params.cod_inep);
    const rel = estab.relacoes.find((r) => r.id === Number(params.id));
    if (!rel) return HttpResponse.json({ error: "Relação não encontrada" }, { status: 404 });
    Object.assign(rel, {
      entidade_id: body.entidade_id,
      finalidade: body.finalidade ?? null,
      assunto: body.assunto,
      descricao: body.descricao ?? null,
      status: body.status ?? "aberta",
      prioridade: body.prioridade ?? "media",
      responsavel_interno: body.responsavel_interno ?? null,
      inicio: body.inicio ?? null,
      proxima_acao: body.proxima_acao ?? null,
      prazo: body.prazo ?? null,
      atributos: body.atributos ?? {},
      updated_at: new Date().toISOString(),
    });
    return HttpResponse.json(relacaoOut(estab, rel));
  }),

  http.delete(`${BASE}/:id`, ({ request, params }) => {
    const denied = okAuth(request);
    if (denied) return denied;
    const estab = stateFor(params.cod_inep);
    const idx = estab.relacoes.findIndex((r) => r.id === Number(params.id));
    if (idx !== -1) estab.relacoes.splice(idx, 1);
    return new HttpResponse(null, { status: 204 });
  }),
];
