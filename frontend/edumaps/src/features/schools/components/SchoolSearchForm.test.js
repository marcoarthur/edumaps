import { render, screen, fireEvent } from "@testing-library/svelte";
import { fetchMunicipioSuggestions, fetchSchoolSuggestions } from "../api/autocompleteApi.js";
import { describe, it, expect, vi, afterEach } from "vitest";
import SchoolSearchForm from "./SchoolSearchForm.svelte";
import { eventBus } from "@/shared/events";
import { SCHOOL_EVENTS } from "../constants/events.js";

// SchoolSearchForm agora usa InputAutocomplete, que chama essas funções
// reais de API — mockadas aqui pra manter os testes deste componente
// isolados de rede (o comportamento de busca/debounce do autocomplete
// em si é coberto em InputAutocomplete.test.js).
vi.mock("../api/autocompleteApi.js", () => ({
  fetchSchoolSuggestions: vi.fn().mockResolvedValue([]),
  fetchMunicipioSuggestions: vi.fn().mockResolvedValue([]),
}));

describe("SchoolSearchForm", () => {
  // eventBus é uma instância compartilhada (singleton) — cada teste que
  // registra um handler guarda a função de cancelamento aqui e desfaz no
  // afterEach, pra não vazar handler de um teste pro próximo.
  const unsubscribers = [];

  function listen(type, handler) {
    unsubscribers.push(eventBus.on(type, handler));
  }

  afterEach(() => {
    unsubscribers.splice(0).forEach((unsubscribe) => unsubscribe());
  });

  it("mantém o botão de busca desabilitado com menos de 3 caracteres nos dois campos", async () => {
    render(SchoolSearchForm);
    expect(screen.getByRole("button", { name: /buscar escolas/i })).toBeDisabled();

    await fireEvent.input(screen.getByLabelText("Nome da Escola"), { target: { value: "ab" } });
    expect(screen.getByRole("button", { name: /buscar escolas/i })).toBeDisabled();
  });

  it("habilita o botão quando um dos campos atinge 3 caracteres", async () => {
    render(SchoolSearchForm);
    await fireEvent.input(screen.getByLabelText("Município"), { target: { value: "SP" } });
    expect(screen.getByRole("button", { name: /buscar escolas/i })).toBeDisabled();

    await fireEvent.input(screen.getByLabelText("Município"), { target: { value: "SPD" } });
    expect(screen.getByRole("button", { name: /buscar escolas/i })).not.toBeDisabled();
  });

  it("ao submeter, chama onSearch com os filtros e emite SCHOOL_EVENTS.SEARCH no bus", async () => {
    const onSearch = vi.fn();
    const busHandler = vi.fn();
    listen(SCHOOL_EVENTS.SEARCH, busHandler);

    render(SchoolSearchForm, { onSearch });

    await fireEvent.input(screen.getByLabelText("Nome da Escola"), { target: { value: "Paulo Freire" } });
    await fireEvent.click(screen.getByRole("button", { name: /buscar escolas/i }));

    const expectedFilters = { escola: "Paulo Freire", municipio: "", codigo_ibge: null };
    expect(onSearch).toHaveBeenCalledWith(expectedFilters);
    expect(busHandler).toHaveBeenCalledWith(
      expectedFilters,
      expect.objectContaining({ source: "SchoolSearchForm" })
    );
  });

  it("município escolhido no autocompletar vai como codigo_ibge; editar o texto descarta (#431)", async () => {
    fetchMunicipioSuggestions.mockResolvedValueOnce([
      { codigo_ibge: 3205309, nome: "Vitória", uf: "ES" },
      { codigo_ibge: 4120002, nome: "Porto Vitória", uf: "PR" },
    ]);
    const onSearch = vi.fn();
    render(SchoolSearchForm, { onSearch });

    const campo = screen.getByLabelText("Município");
    await fireEvent.input(campo, { target: { value: "Vitória" } });
    const opcao = await screen.findByText("Vitória", { selector: "[role=option] *" }, { timeout: 2000 });
    await fireEvent.mouseDown(opcao.closest("[role=option]"));
    await fireEvent.click(screen.getByRole("button", { name: /buscar escolas/i }));
    expect(onSearch).toHaveBeenLastCalledWith({ escola: "", municipio: "Vitória", codigo_ibge: 3205309 });

    await fireEvent.input(campo, { target: { value: "Vitória da" } });
    await fireEvent.click(screen.getByRole("button", { name: /buscar escolas/i }));
    expect(onSearch).toHaveBeenLastCalledWith({ escola: "", municipio: "Vitória da", codigo_ibge: null });
  });

  it("a sugestão de escola paralisada ou extinta diz a situação (#1081)", async () => {
    fetchSchoolSuggestions.mockResolvedValueOnce([
      { id: 60108101, nome: "Escola Paralisada", municipio: "Teste", situacao: "paralisada", ano_censo: 2025 },
      { id: 60108103, nome: "Escola Ativa", municipio: "Teste", situacao: "em_atividade", ano_censo: 2025 },
    ]);
    render(SchoolSearchForm, {});
    await fireEvent.input(screen.getByLabelText("Nome da Escola"), { target: { value: "Escola" } });
    await screen.findByText("Escola Paralisada", { selector: "[role=option] *" }, { timeout: 2000 });
    const marcas = screen.getAllByTestId("sugestao-situacao");
    expect(marcas).toHaveLength(1);
    expect(marcas[0]).toHaveTextContent("paralisada no Censo de 2025");
  });

  it("não submete (nem chama onSearch, nem emite) quando canSubmit é falso", async () => {
    const onSearch = vi.fn();
    const busHandler = vi.fn();
    listen(SCHOOL_EVENTS.SEARCH, busHandler);

    render(SchoolSearchForm, { onSearch });
    await fireEvent.click(screen.getByRole("button", { name: /buscar escolas/i }));

    expect(onSearch).not.toHaveBeenCalled();
    expect(busHandler).not.toHaveBeenCalled();
  });

  it("ao limpar, reseta os campos, chama onClear e emite SCHOOL_EVENTS.CLEAR no bus", async () => {
    const onClear = vi.fn();
    const busHandler = vi.fn();
    listen(SCHOOL_EVENTS.CLEAR, busHandler);

    render(SchoolSearchForm, { onClear });

    await fireEvent.input(screen.getByLabelText("Nome da Escola"), { target: { value: "Paulo Freire" } });
    // nome exato "Limpar": o InputAutocomplete também tem um botão de
    // limpar próprio (aria-label "Limpar Nome da Escola"), que também
    // fica visível assim que o campo tem valor — nome exato evita
    // ambiguidade entre os dois botões.
    await fireEvent.click(screen.getByRole("button", { name: "Limpar" }));

    expect(screen.getByLabelText("Nome da Escola")).toHaveValue("");
    expect(onClear).toHaveBeenCalledOnce();
    expect(busHandler).toHaveBeenCalledOnce();
  });

  it("desabilita os campos e o botão de busca durante loading", () => {
    render(SchoolSearchForm, { loading: true });
    expect(screen.getByLabelText("Nome da Escola")).toBeDisabled();
    expect(screen.getByLabelText("Município")).toBeDisabled();
    expect(screen.getByRole("button", { name: /buscando/i })).toBeDisabled();
  });
});
