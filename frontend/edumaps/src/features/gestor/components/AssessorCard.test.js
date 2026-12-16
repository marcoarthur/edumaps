import { describe, it, expect, beforeEach } from "vitest";
import { render, screen, fireEvent, waitFor, within } from "@testing-library/svelte";
import { server } from "../../../mocks/server.js";
import { http, HttpResponse } from "msw";
import AssessorCard from "./AssessorCard.svelte";

// #856 (épico #854): "O que merece atenção" no painel da escola.
const INEP = "60856001";
const URL = `/api/gestor/${INEP}/assessor`;

const aponte = (id, prazo, frase, extra = {}) => ({
  id,
  sinal: "pdde_sem_registro",
  chave: `k${id}`,
  versao: "assessor-v1",
  frase,
  dados: {},
  prazo,
  fonte: "PDDE Info (FNDE), 2025",
  link: "/gestor/dinheiro",
  sugestao: {
    acao: { descricao: `Sugestão ${id}`, fonte_recurso: "pdde" },
    necessidade: { descricao: `Necessidade ${id}` },
  },
  ...extra,
});

// a API devolve pelo prazo, com os sem prazo no fim
const APONTES = [
  aponte(1, "2026-12-20", "Primeiro pelo prazo"),
  aponte(2, "2026-12-31", "Segundo pelo prazo"),
  aponte(3, "2027-01-15", "Terceiro pelo prazo"),
  aponte(4, null, "Quarto, sem prazo", { sugestao: { acao: { descricao: "S4" }, necessidade: null } }),
];

function logar() {
  localStorage.setItem("edumaps_gestor_token", "tok");
}

function servir(apontes = APONTES) {
  server.use(http.get(URL, () => HttpResponse.json({ versao: "assessor-v1", perfil: {}, apontes })));
}

describe("AssessorCard", () => {
  beforeEach(() => localStorage.clear());

  it("sem sessão o cartão não aparece", async () => {
    render(AssessorCard, { inep: INEP });
    await new Promise((r) => setTimeout(r, 20));
    expect(screen.queryByText("O que merece atenção")).not.toBeInTheDocument();
  });

  it("gestor de outra escola (403): o cartão não aparece", async () => {
    logar();
    server.use(http.get(URL, () => HttpResponse.json({ error: "x" }, { status: 403 })));
    render(AssessorCard, { inep: INEP });
    await new Promise((r) => setTimeout(r, 30));
    expect(screen.queryByText("O que merece atenção")).not.toBeInTheDocument();
  });

  it("#897: a conta ainda não confirmada pela rede vê o aviso, não os apontes", async () => {
    logar();
    server.use(http.get(URL, () => HttpResponse.json({
      error: "A secretaria (Rede municipal · Porto Velho/RO) ainda não confirmou esta conta. Peça à secretaria que confirme, ou o convite dela.",
      motivo: "conta_nao_confirmada", situacao: "a_confirmar", rede: "Rede municipal · Porto Velho/RO",
    }, { status: 403 })));
    render(AssessorCard, { inep: INEP });
    const aviso = await screen.findByTestId("assessor-conta-nao-confirmada");
    expect(aviso).toHaveTextContent("ainda não confirmou esta conta");
    expect(aviso).toHaveTextContent("O resto do painel segue disponível.");
    expect(screen.queryByText("Dispensar")).not.toBeInTheDocument();
  });

  it("sem apontes: diz que não há nada a apontar", async () => {
    logar();
    servir([]);
    render(AssessorCard, { inep: INEP });
    expect(await screen.findByText(/Nada a apontar agora/)).toBeInTheDocument();
  });

  it("no máximo três, pelo prazo, e o resto em ver todos", async () => {
    logar();
    servir();
    render(AssessorCard, { inep: INEP });
    await screen.findByText("Primeiro pelo prazo");
    const itens = screen.getAllByTestId("aponte");
    expect(itens).toHaveLength(3);
    expect(itens.map((li) => li.querySelector("p").textContent)).toEqual([
      "Primeiro pelo prazo",
      "Segundo pelo prazo",
      "Terceiro pelo prazo",
    ]);
    expect(screen.queryByText("Quarto, sem prazo")).not.toBeInTheDocument();
    expect(within(itens[0]).getByText(/Prazo 20\/12\/2026/)).toBeInTheDocument();
    expect(within(itens[0]).getByText(/Fonte: PDDE Info \(FNDE\), 2025/)).toBeInTheDocument();
    await fireEvent.click(screen.getByRole("button", { name: "Ver todos (4)" }));
    expect(screen.getAllByTestId("aponte")).toHaveLength(4);
    expect(screen.getByText("Quarto, sem prazo")).toBeInTheDocument();
  });

  it("#893: o aponte que só depende da rede não ocupa o cartão e fica em ver todos", async () => {
    logar();
    servir([
      aponte(1, null, "Pendência no FNDE", { sinal: "pendencia_fnde" }),
      aponte(2, null, "Registre o PDDE"),
      aponte(3, null, "Pergunte à secretaria se a rede aderiu a: PNEEI.", { sinal: "programa_elegivel", cartao: 0 }),
    ]);
    render(AssessorCard, { inep: INEP });
    await screen.findByText("Pendência no FNDE");
    expect(screen.getAllByTestId("aponte").map((li) => li.querySelector("p").textContent)).toEqual(["Pendência no FNDE", "Registre o PDDE"]);
    expect(screen.getByTestId("assessor-fora-do-cartao")).toHaveTextContent("1 aponte depende da rede: pergunte à secretaria");
    await fireEvent.click(screen.getByRole("button", { name: "Ver todos (3)" }));
    expect(screen.getAllByTestId("aponte")).toHaveLength(3);
    expect(screen.getByText(/se a rede aderiu a: PNEEI/)).toBeInTheDocument();
    expect(screen.queryByTestId("assessor-fora-do-cartao")).not.toBeInTheDocument();
  });

  it("virar ação: o plano, a descrição sugerida e a fonte; o aponte sai", async () => {
    logar();
    servir();
    let corpo = null;
    server.use(
      http.get(`/api/gestor/${INEP}/planos`, () =>
        HttpResponse.json({ planos: [{ id: 77, titulo: "Plano 2026", situacao: "vigente" }] }),
      ),
      http.post(`${URL}/apontes/1/acao`, async ({ request }) => {
        corpo = await request.json();
        return HttpResponse.json({ id: 1, desfecho: "virou_acao", acao: { id: 9 } }, { status: 201 });
      }),
    );
    render(AssessorCard, { inep: INEP });
    await screen.findByText("Primeiro pelo prazo");
    await fireEvent.click(screen.getAllByRole("button", { name: "Virar ação" })[0]);
    const desc = await screen.findByDisplayValue("Sugestão 1");
    await fireEvent.input(desc, { target: { value: "Comprar material com o saldo" } });
    await fireEvent.click(screen.getByRole("button", { name: "Criar a ação" }));
    await waitFor(() => expect(corpo).not.toBeNull());
    expect(corpo).toMatchObject({ plano_id: 77, descricao: "Comprar material com o saldo", fonte_recurso: "pdde" });
    await waitFor(() => expect(screen.queryByText("Primeiro pelo prazo")).not.toBeInTheDocument());
    // o quarto sobe para os três primeiros
    expect(screen.getByText("Quarto, sem prazo")).toBeInTheDocument();
  });

  it("virar necessidade: a descrição e a categoria; sem a opção quando o aponte já é de manutenção", async () => {
    logar();
    servir([APONTES[0], APONTES[3]]);
    let corpo = null;
    server.use(
      http.post(`${URL}/apontes/1/necessidade`, async ({ request }) => {
        corpo = await request.json();
        return HttpResponse.json({ id: 1, desfecho: "virou_necessidade" }, { status: 201 });
      }),
    );
    render(AssessorCard, { inep: INEP });
    await screen.findByText("Primeiro pelo prazo");
    expect(screen.getAllByRole("button", { name: "Virar necessidade" })).toHaveLength(1);
    await fireEvent.click(screen.getByRole("button", { name: "Virar necessidade" }));
    await screen.findByDisplayValue("Necessidade 1");
    await fireEvent.click(screen.getByRole("button", { name: "Criar a necessidade" }));
    await waitFor(() => expect(corpo).toEqual({ descricao: "Necessidade 1", categoria: "essencial" }));
    await waitFor(() => expect(screen.queryByText("Primeiro pelo prazo")).not.toBeInTheDocument());
  });

  it("dispensar exige o motivo e tira o aponte", async () => {
    logar();
    servir();
    let corpo = null;
    server.use(
      http.put(`${URL}/apontes/2/desfecho`, async ({ request }) => {
        corpo = await request.json();
        return HttpResponse.json({ id: 2, desfecho: "dispensado" });
      }),
    );
    render(AssessorCard, { inep: INEP });
    await screen.findByText("Segundo pelo prazo");
    await fireEvent.click(screen.getAllByRole("button", { name: "Dispensar" })[1]);
    const conf = await screen.findByRole("button", { name: "Confirmar" });
    expect(conf).toBeDisabled();
    await fireEvent.input(screen.getByLabelText("Por que dispensar?"), { target: { value: "Já resolvido com a APM" } });
    await fireEvent.click(conf);
    await waitFor(() => expect(corpo).toEqual({ motivo: "Já resolvido com a APM" }));
    await waitFor(() => expect(screen.queryByText("Segundo pelo prazo")).not.toBeInTheDocument());
  });

  it("erro da API aparece no cartão", async () => {
    logar();
    servir();
    server.use(http.put(`${URL}/apontes/1/desfecho`, () => HttpResponse.json({ error: "Este aponte já tem desfecho." }, { status: 409 })));
    render(AssessorCard, { inep: INEP });
    await screen.findByText("Primeiro pelo prazo");
    await fireEvent.click(screen.getAllByRole("button", { name: "Dispensar" })[0]);
    await fireEvent.input(screen.getByLabelText("Por que dispensar?"), { target: { value: "x" } });
    await fireEvent.click(screen.getByRole("button", { name: "Confirmar" }));
    expect(await screen.findByRole("alert")).toHaveTextContent("Este aponte já tem desfecho.");
  });

  it("#869: a janela de adesão aberta traz o link do aviso oficial", async () => {
    logar();
    servir([
      aponte(1, "2026-12-31", "A adesão a Sala de Recursos Multifuncionais (SRM) está aberta até 31/12/2026", {
        sinal: "adesao_aberta", dados: { aviso_url: "https://www.gov.br/fnde/srm", observacao: "Pelo PDDE Interativo" } }),
      aponte(2, null, "Outro"),
    ]);
    render(AssessorCard, { inep: INEP });
    const [com, outro] = await screen.findAllByTestId("aponte");
    const link = within(com).getByTestId("aviso-adesao");
    expect(link).toHaveAttribute("href", "https://www.gov.br/fnde/srm");
    expect(link).toHaveAttribute("rel", "noopener noreferrer");
    expect(com).toHaveTextContent("Pelo PDDE Interativo");
    expect(within(outro).queryByTestId("aviso-adesao")).toBeNull();
  });

  it("#866: os critérios de cada programa, recolhidos, com o semáforo e quem resolve", async () => {
    logar();
    servir([
      aponte(1, null, "Pelos critérios que o dado confere", {
        sinal: "programa_elegivel",
        dados: {
          versao: "elegibilidade-v1", censo_ano: 2025,
          programas: [
            { id: "equidade-srm", nome: "PDDE Equidade, Sala de Recursos Multifuncionais (SRM)", estado: "depende", adesao: "lista prévia da Secadi",
              criterios: [
                { texto: "funcione em prédio próprio", dispositivo: "Anexo I, SRM, II", estado: "ok" },
                { texto: "a rede tenha aderido à PNEEI", dispositivo: "Anexo I, SRM, VI", estado: "depende", motivo: "a rede: pergunte à secretaria" },
              ] },
            { id: "escola-comunidade", nome: "Escola e Comunidade (Proec)", estado: "depende", adesao: "PAR/Simec",
              grupos: [{ nome: "Grupo A", estado: "nao_atende", criterios: [{ texto: "esteja no Marajó", dispositivo: "Art. 3º, I, d", estado: "falha" }] }] },
          ],
          nao_atende: [{ id: "equidade-agua-campo", nome: "PDDE Equidade, Água, Campo e Agroecologia" }],
        },
      }),
      aponte(2, null, "Outro"),
    ]);
    render(AssessorCard, { inep: INEP });
    const [com, outro] = await screen.findAllByTestId("aponte");
    const bloco = within(com).getByTestId("aponte-elegibilidade");
    expect(bloco.open).toBe(false);
    expect(bloco).toHaveTextContent("Sala de Recursos Multifuncionais (SRM): depende. Como aderir: lista prévia da Secadi.");
    expect(bloco).toHaveTextContent("a rede tenha aderido à PNEEI (Anexo I, SRM, VI): depende (a rede: pergunte à secretaria)");
    expect(bloco).toHaveTextContent("funcione em prédio próprio (Anexo I, SRM, II): cumpre");
    expect(bloco).toHaveTextContent("Grupo A: não atende");
    expect(bloco).toHaveTextContent("Não atende (um critério conferível não é cumprido): Água, Campo e Agroecologia.");
    expect(bloco).toHaveTextContent("Não é promessa nem direito");
    expect(bloco).not.toHaveTextContent(/solicite|tem direito/i);
    expect(within(outro).queryByTestId("aponte-elegibilidade")).toBeNull();
  });

  it("#868: o que a norma prevê, recolhido, com a norma própria e a regra geral", async () => {
    logar();
    servir([
      aponte(1, null, "Pendência", {
        consequencias: {
          exercicio: 2026,
          normas: [
            { id: "res-24", nome: "Resolução CD/FNDE nº 24/2025", url_oficial: "https://www.gov.br/r24", propria: 1,
              destinacoes: ["PDDE QUALIDADE / Toda Matemática 2026"], trechos: [{ dispositivo: "Art. 6º", texto: "não apresentar pendências" }] },
            { id: "res-15", nome: "Resolução CD/FNDE nº 15/2021", url_oficial: "https://www.gov.br/r15", propria: 0,
              destinacoes: [], trechos: [{ dispositivo: "Art. 35", texto: "o FNDE notificará" }] },
          ],
        },
      }),
      aponte(2, null, "Sem consequência"),
    ]);
    render(AssessorCard, { inep: INEP });
    const [com, sem] = await screen.findAllByTestId("aponte");
    const bloco = within(com).getByTestId("aponte-consequencias");
    expect(bloco.open).toBe(false);
    expect(bloco).toHaveTextContent("O que a norma prevê");
    expect(bloco).toHaveTextContent("no exercício de 2026");
    expect(within(bloco).getByRole("link", { name: "Resolução CD/FNDE nº 24/2025" })).toHaveAttribute("href", "https://www.gov.br/r24");
    expect(bloco).toHaveTextContent("(norma de PDDE QUALIDADE / Toda Matemática 2026)");
    expect(bloco).toHaveTextContent("Resolução CD/FNDE nº 15/2021 (regra geral do PDDE)");
    expect(bloco).toHaveTextContent("Art. 35: o FNDE notificará");
    expect(bloco).toHaveTextContent("Não é parecer");
    expect(within(sem).queryByTestId("aponte-consequencias")).toBeNull();
  });

  it("#858: o que a norma permite, recolhido, com a norma, a regra geral e a consulta com vedação", async () => {
    logar();
    servir([
      aponte(1, null, "Com norma", {
        normas: {
          exercicio: 2025,
          normas: [
            { id: "res-16", nome: "Resolução CD/FNDE nº 16/2024", url_oficial: "https://www.gov.br/r16", propria: 1,
              destinacoes: ["PDDE QUALIDADE / Escola e Comunidade 2025"], trechos: [{ dispositivo: "Art. 13", texto: "oficinas, palestras, visitas guiadas" }] },
            { id: "res-15", nome: "Resolução CD/FNDE nº 15/2021", url_oficial: "https://www.gov.br/r15", propria: 0,
              destinacoes: ["PDDE QUALIDADE / Educação Conectada 2025"], trechos: [{ dispositivo: "Art. 4º", texto: "custeio, manutenção" }] },
          ],
          so_geral: ["PDDE QUALIDADE / Educação Conectada 2025"],
          necessidades: [{ id: 9, descricao: "Pagar o vigia", estado: "ha_vedacao", citados: [{ norma: "Resolução CD/FNDE nº 15/2021", dispositivo: "Art. 4º, § 2º, II" }] }],
        },
      }),
      aponte(2, null, "Sem trecho", { normas: { exercicio: 2025, normas: [], so_geral: [], necessidades: [] } }),
      aponte(3, null, "Sem a parte da norma"),
    ]);
    render(AssessorCard, { inep: INEP });
    const [com, sem, fora] = await screen.findAllByTestId("aponte");
    const bloco = within(com).getByTestId("aponte-normas");
    expect(bloco.open).toBe(false);
    expect(within(bloco).getByRole("link", { name: "Resolução CD/FNDE nº 16/2024" })).toHaveAttribute("href", "https://www.gov.br/r16");
    expect(bloco).toHaveTextContent("Art. 13: oficinas, palestras, visitas guiadas");
    expect(bloco).toHaveTextContent("Resolução CD/FNDE nº 15/2021 permite (regra geral do PDDE)");
    expect(bloco).toHaveTextContent("só a regra geral do PDDE foi lida");
    expect(bloco).toHaveTextContent("apontou vedação para “Pagar o vigia” (Resolução CD/FNDE nº 15/2021, Art. 4º, § 2º, II): não use o PDDE para ela");
    expect(bloco).toHaveTextContent("Não é parecer");
    expect(bloco).not.toHaveTextContent(/compre/i);
    expect(within(sem).getByTestId("aponte-normas")).toHaveTextContent("Nenhum trecho de norma para sugerir: confira com a secretaria.");
    expect(within(fora).queryByTestId("aponte-normas")).not.toBeInTheDocument();
  });
});

// #933 (rodada OS): a oficina do Projeto de Formação.
describe("AssessorCard — a oficina do Projeto de Formação (#933)", () => {
  beforeEach(() => {
    localStorage.clear();
    logar();
  });

  const ctx = (o) => ({ escola_sem_ponto: 0, perto: [], total: 0, longe: [], municipio_total: 0, municipio: [], edicao: "2026-12", ...o });
  const oficina = (dados) =>
    aponte(9, null, "A escola recebeu R$ 2.500,00 do PDDE Escola e Comunidade em 2025", {
      sinal: "oficina_proec",
      dados: { ano: 2025, valor: 2500, por_acao: 833.33, equipamentos: [], associacoes: null, ...dados },
    });

  it("mostra o caminho, o orçamento, as vedações e o custo zero, sem recomendar", async () => {
    servir([oficina({ equipamentos: [{ nome: "Biblioteca Parque", categoria: "amenity=library", distancia_m: 1250 }] })]);
    render(AssessorCard, { props: { inep: INEP } });
    const bloco = await screen.findByTestId("aponte-oficina");
    expect(within(bloco).getByTestId("oficina-uex").textContent).toMatch(/3 melhores orçamentos/);
    expect(within(bloco).getByTestId("oficina-secretaria").textContent).toMatch(/Lei 13\.019\/2014/);
    expect(within(bloco).getByTestId("oficina-vedacoes").textContent).toMatch(/agente público da ativa/);
    expect(within(bloco).getByTestId("oficina-orcamento").textContent).toMatch(/20 familiares/);
    expect(within(bloco).getByTestId("oficina-equipamentos").textContent).toMatch(/Biblioteca Parque \(biblioteca, a 1,3 km\)/);
    expect(within(bloco).getByTestId("oficina-associacoes").textContent).toMatch(/ainda não está disponível/);
    expect(bloco.textContent).not.toMatch(/recomend|indicad/i);
  });

  it("sem equipamento levantado aponta o painel; sem associação perto diz isso", async () => {
    servir([oficina({ associacoes: ctx({}) })]);
    render(AssessorCard, { props: { inep: INEP } });
    const bloco = await screen.findByTestId("aponte-oficina");
    expect(within(bloco).queryByTestId("oficina-equipamentos")).toBeNull();
    expect(within(bloco).getByTestId("oficina-custo-zero").textContent).toMatch(/ainda não foram levantados/);
    expect(within(bloco).getByTestId("oficina-associacoes").textContent).toMatch(/Nenhuma associação/);
  });

  it("lista as associações perto, pela distância, com a busca pelo nome", async () => {
    servir([
      oficina({
        associacoes: ctx({ total: 3, perto: [
          { cnpj: "1", nome: "Grupo de Capoeira Axé", razao_social: "ASSOCIACAO AXE", area: "cultura e arte, esporte", distancia_m: 450, aproximada: 0, desde: "2010", edicao: "2026-12" },
          { cnpj: "2", nome: "Clube da Vila", razao_social: "CLUBE", area: "esporte", distancia_m: 2100, aproximada: 1, desde: null, edicao: "2026-12" },
          { cnpj: "3", nome: "Liga do Bairro", razao_social: "LIGA", area: "esporte", distancia_m: 2900, aproximada: 0, desde: null, edicao: "2026-12" },
        ] }),
      }),
    ]);
    render(AssessorCard, { props: { inep: INEP } });
    const bloco = await screen.findByTestId("aponte-oficina");
    const lista = within(bloco).getByTestId("oficina-lista");
    expect(lista.textContent).toMatch(/Grupo de Capoeira Axé \(cultura e arte, esporte, a 450 m; desde 2010\)/);
    expect(lista.textContent).toMatch(/Clube da Vila \(esporte, a 2,1 km, aproximada pelo CEP\)/);
    expect(within(bloco).getByTestId("oficina-associacoes").textContent).toMatch(/edição 2026-12/);
    await fireEvent.input(within(bloco).getByTestId("oficina-busca"), { target: { value: "capoeira" } });
    expect(lista.textContent).not.toMatch(/Clube da Vila/);
    await fireEvent.input(within(bloco).getByTestId("oficina-busca"), { target: { value: "xyz" } });
    expect(lista.textContent).toMatch(/Nenhuma com esse nome/);
  });

  it("mostra as 10 mais perto e a busca percorre todas as que vieram", async () => {
    const as = Array.from({ length: 12 }, (_, i) => ({
      cnpj: String(i), nome: i === 11 ? "Grupo Capoeira Longe" : `Associação ${i}`, razao_social: "X", area: "esporte",
      distancia_m: 100 * (i + 1), aproximada: 0, desde: null, edicao: "2026-12",
    }));
    servir([oficina({ associacoes: ctx({ perto: as, total: 40 }) })]);
    render(AssessorCard, { props: { inep: INEP } });
    const bloco = await screen.findByTestId("aponte-oficina");
    const lista = within(bloco).getByTestId("oficina-lista");
    expect(lista.querySelectorAll("li").length).toBe(10);
    expect(within(bloco).getByTestId("oficina-mais").textContent).toMatch(/As 10 mais perto de 40 a até 3 km; a busca procura entre as 12 mais perto/);
    await fireEvent.input(within(bloco).getByTestId("oficina-busca"), { target: { value: "capoeira" } });
    expect(lista.textContent).toMatch(/Grupo Capoeira Longe/);
  });

  it("com menos de 3 perto: a norma, as mais longe à parte e o total do município (#936)", async () => {
    servir([oficina({ associacoes: ctx({
      total: 1, municipio_total: 9,
      perto: [{ cnpj: "1", nome: "Grupo Perto", razao_social: "X", area: "esporte", distancia_m: 800, aproximada: 0, desde: null }],
      longe: [{ cnpj: "2", nome: "Clube Distante", razao_social: "Y", area: "cultura e arte", distancia_m: 7400, aproximada: 0, desde: "2001" }],
    }) })]);
    render(AssessorCard, { props: { inep: INEP } });
    const bloco = await screen.findByTestId("aponte-oficina");
    expect(within(bloco).getByTestId("oficina-menos-tres").textContent).toMatch(/Art\. 23, § 6º\).*No município há 9 associações/s);
    expect(within(bloco).getByTestId("oficina-lista").textContent).not.toMatch(/Clube Distante/);
    expect(within(bloco).getByTestId("oficina-longe").textContent).toMatch(/de 3 a 20 km.*Clube Distante \(cultura e arte, a 7,4 km; desde 2001\)/s);
  });

  it("escola sem coordenada: não diz \"nenhuma a até 3 km\"; mostra as do município (#939)", async () => {
    servir([oficina({ associacoes: ctx({
      escola_sem_ponto: 1, municipio_total: 2,
      municipio: [{ cnpj: "1", nome: "Associação Alfa", razao_social: "X", area: "esporte", distancia_m: null, aproximada: 0, desde: null }],
    }) })]);
    render(AssessorCard, { props: { inep: INEP } });
    const bloco = await screen.findByTestId("aponte-oficina");
    expect(within(bloco).getByTestId("oficina-sem-ponto").textContent).toMatch(/não tem localização no cadastro.*do município \(2\)/s);
    expect(within(bloco).getByTestId("oficina-lista").textContent).toMatch(/Associação Alfa \(esporte\)/);
    expect(within(bloco).queryByTestId("oficina-menos-tres")).toBeNull();
    expect(within(bloco).getByTestId("oficina-associacoes").textContent).not.toMatch(/a até 3 km da escola/);
  });
});
