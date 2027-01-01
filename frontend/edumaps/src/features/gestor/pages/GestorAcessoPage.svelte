<!-- src/features/gestor/pages/GestorAcessoPage.svelte -->
<script>
  // Acesso do gestor: ponto de entrada para login e cadastro. A diretora
  // procura a escola pelo nome (ou pelo INEP) e vê qual é antes de cadastrar
  // (#1177); a secretaria confirma a conta quando a rede usa o EduMaps. Após
  // entrar/cadastrar, vai para o painel do gestor. Reusa os endpoints existentes de /perfil e /login.
  import { onMount } from "svelte";
  import { cadastrarGestor, loginGestor, fetchMe, logoutGestor } from "../api/gestorPesquisasApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { addToast } from "@/shared/stores/toastStore.js";
  import { restaurarSessao } from "../utils/gestorAuth.js";
  import { setSessaoToken, clearSessaoToken } from "../utils/gestorSession.js";
  import GestorLoginCard from "../components/survey/GestorLoginCard.svelte";
  import InputAutocomplete from "@/shared/ui/components/InputAutocomplete.svelte";
  import { fetchSchoolSuggestions } from "@/features/schools/api/autocompleteApi.js";
  import { getSchoolInfo } from "@/features/schools/api/schoolApi.js";

  const params = new URLSearchParams(window.location.search);
  const inepInicial = params.get("inep") ?? "";

  let modo = $state(params.get("modo") === "cadastro" ? "cadastrar" : "entrar");
  let carregando = $state(true);
  let gestorLogado = $state(null);

  let cadastro = $state({
    cod_inep: inepInicial,
    nome: "",
    email: "",
    senha: "",
    telefone: "",
    cargo: "",
  });
  let erro = $state(null);
  let salvando = $state(false);

  // #1177 (CG-01): a diretora procura a escola pelo nome e confirma qual é
  // antes de cadastrar; o INEP continua para quem o sabe.
  const REDES = { municipal: "rede municipal", estadual: "rede estadual", federal: "rede federal", privada: "rede privada" };
  const SITUACOES = { paralisada: "paralisada", extinta: "extinta" };
  let busca = $state("");
  let escolha = $state(null);       // { inep, nome, municipio, uf, rede }
  let porInep = $state(Boolean(inepInicial));
  let erroEscola = $state(null);

  function inep8(id) {
    return String(id).padStart(8, "0");
  }

  function escolher(s) {
    erroEscola = null;
    if (s.situacao && s.situacao !== "em_atividade") {
      // D-CG-2: não há o que gerir numa escola fora de funcionamento
      erroEscola = `${s.nome} está ${SITUACOES[s.situacao] ?? s.situacao}${s.ano_censo ? ` no Censo de ${s.ano_censo}` : ""}: não dá para cadastrar a gestão dela.`;
      return;
    }
    escolha = { inep: inep8(s.id), nome: s.nome, municipio: s.municipio, uf: s.uf, rede: s.rede };
    cadastro.cod_inep = escolha.inep;
  }

  function trocarEscola() {
    escolha = null;
    busca = "";
    cadastro.cod_inep = "";
    erroEscola = null;
  }

  async function conferirInep() {
    erroEscola = null;
    escolha = null;
    const inep = cadastro.cod_inep.trim();
    if (!/^\d{8}$/.test(inep)) return;
    try {
      const info = await getSchoolInfo(inep);
      escolha = {
        inep, nome: info.escola, municipio: info.municipio, uf: info.uf,
        rede: info.tipo ? String(info.tipo).toLowerCase() : null,
      };
    } catch {
      erroEscola = "Não achamos escola com este código INEP. Confira o número ou procure pelo nome.";
    }
  }

  async function verificarSessao() {
    carregando = true;
    restaurarSessao();
    try {
      gestorLogado = await fetchMe();
    } catch {
      gestorLogado = null;
    } finally {
      carregando = false;
    }
  }

  function irParaPainel(inep) {
    window.location.href = inep ? `/gestor/painel?inep=${inep}` : "/gestor/painel";
  }

  async function onLogin(sessao) {
    setSessaoToken(sessao.token);
    // conta de rede (#394) não tem escola: vai para o painel da rede
    if (sessao.gestor?.access_role === "rede") {
      window.location.href = "/rede";
      return;
    }
    irParaPainel(sessao.gestor?.cod_inep);
  }

  async function cadastrar() {
    erro = null;
    const { cod_inep, nome, email, senha } = cadastro;
    if (!escolha || !/^\d{8}$/.test(cod_inep.trim())) {
      erro = "Escolha a sua escola (pelo nome ou pelo código INEP).";
      return;
    }
    if (nome.trim().length < 2) {
      erro = "Informe o seu nome.";
      return;
    }
    if (!/^\S+@\S+\.\S+$/.test(email.trim())) {
      erro = "Informe um e-mail válido.";
      return;
    }
    if (senha.length < 6) {
      erro = "A senha deve ter ao menos 6 caracteres.";
      return;
    }

    salvando = true;
    try {
      await cadastrarGestor({
        cod_inep: cod_inep.trim(),
        nome: nome.trim(),
        email: email.trim(),
        senha,
        telefone: cadastro.telefone.trim() || undefined,
        cargo: cadastro.cargo.trim() || undefined,
      });
      // auto-login após o cadastro (fluxo natural: cadastrou → entra no painel)
      try {
        const sessao = await loginGestor({ email: email.trim(), senha });
        setSessaoToken(sessao.token);
      } catch {
        // se o login automático falhar, o painel pedirá login
      }
      addToast("Cadastro realizado. Bem-vindo(a)!", "success");
      irParaPainel(cod_inep.trim());
    } catch (err) {
      erro = err instanceof ApiError ? err.message : "Não foi possível concluir o cadastro.";
    } finally {
      salvando = false;
    }
  }

  async function sair() {
    try {
      await logoutGestor();
    } finally {
      clearSessaoToken();
      gestorLogado = null;
      modo = "entrar";
    }
  }

  onMount(() => {
    verificarSessao();
    if (inepInicial) conferirInep();
  });
</script>

<div class="space-y-6 max-w-xl mx-auto">
  <header class="text-center space-y-2 py-4">
    <h1 class="text-2xl font-bold text-gray-900">Área do gestor</h1>
    <p class="text-sm text-gray-600">
      Entre ou cadastre-se para gerir pesquisas, reuniões, inventário e relações da sua escola.
    </p>
  </header>

  {#if carregando}
    <div class="text-center py-10"><p class="text-gray-500">Carregando…</p></div>
  {:else if gestorLogado}
    <div class="rounded-card bg-white border border-gray-200 shadow-card p-6 text-center space-y-3">
      <p class="text-sm text-gray-600">Você já está logado como</p>
      <p class="text-lg font-semibold text-gray-900">{gestorLogado.nome}</p>
      <p class="text-xs text-gray-500">{gestorLogado.access_role === "rede" ? "Conta de rede" : `Escola ${gestorLogado.cod_inep}`} · {gestorLogado.email}</p>
      <div class="flex justify-center gap-2 pt-1">
        <button
          type="button"
          onclick={() => (gestorLogado.access_role === "rede" ? (window.location.href = "/rede") : irParaPainel(gestorLogado.cod_inep))}
          class="px-5 py-2 rounded-md bg-brand-700 text-white text-sm font-semibold hover:bg-brand-600 transition-colors"
        >Ir para o painel</button>
        <button
          type="button"
          onclick={sair}
          class="px-4 py-2 rounded-md bg-gray-200 text-gray-700 text-sm font-medium hover:bg-gray-300 transition-colors"
        >Sair</button>
      </div>
    </div>
  {:else}
    <nav class="flex gap-1" aria-label="Acesso do gestor">
      <button
        type="button"
        onclick={() => (modo = "entrar")}
        class={`flex-1 py-2 rounded-md text-sm font-medium transition-colors ${modo === "entrar" ? "bg-blue-600 text-white" : "bg-gray-100 text-gray-600 hover:bg-gray-200"}`}
      >Já tenho conta</button>
      <button
        type="button"
        onclick={() => (modo = "cadastrar")}
        class={`flex-1 py-2 rounded-md text-sm font-medium transition-colors ${modo === "cadastrar" ? "bg-blue-600 text-white" : "bg-gray-100 text-gray-600 hover:bg-gray-200"}`}
      >Criar conta</button>
    </nav>

    {#if modo === "entrar"}
      <GestorLoginCard
        onLogin={onLogin}
        titulo="Entrar"
        descricao="Use o e-mail e a senha do seu cadastro."
      />
    {:else}
      <div class="rounded-card bg-white border border-gray-200 shadow-card p-6 space-y-4">
        <header>
          <h2 class="text-lg font-bold text-gray-900">Cadastrar como gestor</h2>
          <p class="mt-1 text-sm text-gray-600" data-testid="cadastro-confirmacao">
            <!-- #1177 (CG-02, D-CG-3) -->
            Procure a sua escola e informe os seus dados. Se a secretaria da sua rede usa o EduMaps,
            ela confirma a sua conta; até lá, os apontes do painel ficam fechados, e o resto funciona desde já.
          </p>
        </header>
        {#if escolha}
          <div class="rounded-md border border-emerald-200 bg-emerald-50 p-3 flex items-start justify-between gap-3" data-testid="cadastro-escola">
            <div class="text-sm">
              <p class="text-xs text-emerald-800">Você vai se cadastrar na gestão de</p>
              <p class="font-semibold text-gray-900">{escolha.nome}</p>
              <p class="text-xs text-gray-700">
                {escolha.municipio}{escolha.uf ? ` (${escolha.uf})` : ""}{escolha.rede && REDES[escolha.rede] ? ` · ${REDES[escolha.rede]}` : ""} · INEP {escolha.inep}
              </p>
            </div>
            <button type="button" onclick={trocarEscola} class="text-xs text-blue-700 hover:underline shrink-0">Trocar</button>
          </div>
        {:else if !porInep}
          <div data-testid="cadastro-busca-escola">
            <InputAutocomplete
              id="cadastro-escola"
              label="Sua escola"
              placeholder="Digite o nome da escola"
              bind:value={busca}
              fetchSuggestions={fetchSchoolSuggestions}
              getOptionLabel={(e) => e.nome}
              getOptionKey={(e) => e.id}
              noResultsText="Nenhuma escola com este nome"
              onSelect={escolher}
            >
              {#snippet option(e)}
                <span>{e.nome}</span>
                <span class="text-gray-500"> · {e.municipio}{e.uf ? ` (${e.uf})` : ""}{e.rede && REDES[e.rede] ? ` · ${REDES[e.rede]}` : ""}</span>
                {#if e.situacao && e.situacao !== "em_atividade"}
                  <span class="ml-1 text-xs text-amber-800 bg-amber-100 rounded px-1">{SITUACOES[e.situacao] ?? e.situacao}</span>
                {/if}
              {/snippet}
            </InputAutocomplete>
            <button type="button" onclick={() => { porInep = true; erroEscola = null; }} class="mt-1 text-xs text-blue-700 hover:underline">
              Sei o código INEP da escola
            </button>
          </div>
        {:else}
          <label class="block">
            <span class="block text-sm font-medium text-gray-700">Código INEP da escola</span>
            <input
              bind:value={cadastro.cod_inep}
              oninput={() => { if (/^\d{8}$/.test(cadastro.cod_inep.trim())) conferirInep(); else escolha = null; }}
              inputmode="numeric"
              placeholder="8 dígitos"
              class="mt-1 w-full h-10 px-3 rounded-md border border-gray-300 text-sm focus:outline-none focus:ring-2 focus:ring-blue-500"
            />
          </label>
          <button type="button" onclick={() => { porInep = false; cadastro.cod_inep = ""; erroEscola = null; }} class="text-xs text-blue-700 hover:underline">
            Procurar pelo nome
          </button>
        {/if}
        {#if erroEscola}
          <p class="text-sm text-amber-800" role="alert" data-testid="cadastro-escola-erro">{erroEscola}</p>
        {/if}
        <label class="block">
          <span class="block text-sm font-medium text-gray-700">Seu nome</span>
          <input bind:value={cadastro.nome} placeholder="Seu nome completo" class="mt-1 w-full h-10 px-3 rounded-md border border-gray-300 text-sm focus:outline-none focus:ring-2 focus:ring-blue-500" />
        </label>
        <label class="block">
          <span class="block text-sm font-medium text-gray-700">E-mail</span>
          <input type="email" bind:value={cadastro.email} placeholder="voce@escola.gov.br" class="mt-1 w-full h-10 px-3 rounded-md border border-gray-300 text-sm focus:outline-none focus:ring-2 focus:ring-blue-500" />
        </label>
        <label class="block">
          <span class="block text-sm font-medium text-gray-700">Senha</span>
          <input type="password" bind:value={cadastro.senha} autocomplete="new-password" placeholder="Mínimo 6 caracteres" class="mt-1 w-full h-10 px-3 rounded-md border border-gray-300 text-sm focus:outline-none focus:ring-2 focus:ring-blue-500" />
        </label>
        <div class="grid gap-3 sm:grid-cols-2">
          <label class="block">
            <span class="block text-sm font-medium text-gray-700">Telefone (opcional)</span>
            <input bind:value={cadastro.telefone} class="mt-1 w-full h-10 px-3 rounded-md border border-gray-300 text-sm focus:outline-none focus:ring-2 focus:ring-blue-500" />
          </label>
          <label class="block">
            <span class="block text-sm font-medium text-gray-700">Cargo (opcional)</span>
            <input bind:value={cadastro.cargo} placeholder="Diretor(a), coordenador(a)…" class="mt-1 w-full h-10 px-3 rounded-md border border-gray-300 text-sm focus:outline-none focus:ring-2 focus:ring-blue-500" />
          </label>
        </div>

        {#if erro}
          <p class="text-sm text-red-600" role="alert">{erro}</p>
        {/if}

        <button
          type="button"
          onclick={cadastrar}
          disabled={salvando}
          class="w-full h-11 rounded-md bg-green-600 text-white text-sm font-semibold hover:bg-green-700 disabled:opacity-50 transition-colors"
        >{salvando ? "Cadastrando…" : "Cadastrar e entrar"}</button>
      </div>
    {/if}
  {/if}
</div>
