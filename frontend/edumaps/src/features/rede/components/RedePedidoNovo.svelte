<script>
  // src/features/rede/components/RedePedidoNovo.svelte
  //
  // #1031: o formulário do pedido da rede. O motivo é obrigatório (o cuidado
  // da P1: o pedido diz por quê). Para todas as escolas da rede ou para as
  // escolhidas. Sem e-mail: a escola vê no painel e no calendário.
  import { criarRedePedido } from "../api/redeApi.js";
  import { ApiError } from "@/shared/api/client.js";

  /** @type {{ vinculos: any[], escolas: any[], onCriado: () => void }} */
  let { vinculos = [], escolas = [], onCriado } = $props();

  let titulo = $state("");
  let motivo = $state("");
  let espera = $state("documento");
  let prazo = $state("");
  let redeIdx = $state("0");
  let alcance = $state("todas");
  let escolhidas = $state(new Set());
  let enviando = $state(false);
  let erro = $state("");

  const rede = $derived(vinculos[Number(redeIdx)] ?? null);
  const daRede = $derived(rede ? escolas.filter((e) => e.co_municipio === rede.co_municipio && (!e.dependencia || e.dependencia === rede.dependencia)) : escolas);

  function alternar(inep) {
    const s = new Set(escolhidas);
    s.has(inep) ? s.delete(inep) : s.add(inep);
    escolhidas = s;
  }

  async function enviar(ev) {
    ev.preventDefault();
    erro = "";
    if (alcance === "escolhidas" && !escolhidas.size) { erro = "Escolha ao menos uma escola."; return; }
    enviando = true;
    try {
      await criarRedePedido({
        titulo, motivo, espera, prazo,
        escolas: alcance === "todas" ? "todas" : [...escolhidas].map(String),
        ...(rede ? { tp_dependencia: rede.tp_dependencia, co_municipio: rede.co_municipio } : {}),
      });
      titulo = ""; motivo = ""; prazo = ""; escolhidas = new Set(); alcance = "todas";
      onCriado?.();
    } catch (e) {
      erro = e instanceof ApiError ? e.message : "Não foi possível criar o pedido agora.";
    } finally {
      enviando = false;
    }
  }
</script>

<form class="space-y-3 max-w-xl" onsubmit={enviar} data-testid="pedido-novo">
  {#if vinculos.length > 1}
    <label class="block text-sm"><span class="font-medium text-tinta">A rede</span>
      <select class="mt-1 w-full rounded border border-gray-300 p-2" bind:value={redeIdx}>
        {#each vinculos as v, i (v.id ?? i)}<option value={String(i)}>Rede {v.dependencia.toLowerCase()} de {v.municipio}</option>{/each}
      </select>
    </label>
  {/if}
  <label class="block text-sm"><span class="font-medium text-tinta">O que a rede pede</span>
    <input class="mt-1 w-full rounded border border-gray-300 p-2" maxlength="120" bind:value={titulo} placeholder="Ex.: a ata da última reunião do conselho escolar" data-testid="pedido-titulo" />
  </label>
  <label class="block text-sm"><span class="font-medium text-tinta">Por que a rede precisa disso</span>
    <textarea class="mt-1 w-full rounded border border-gray-300 p-2" rows="2" maxlength="600" bind:value={motivo} data-testid="pedido-motivo"></textarea>
  </label>
  <fieldset class="text-sm"><legend class="font-medium text-tinta">A escola responde com</legend>
    <label class="mr-4"><input type="radio" bind:group={espera} value="documento" /> um documento</label>
    <label><input type="radio" bind:group={espera} value="confirmacao" /> uma confirmação (um texto)</label>
  </fieldset>
  <label class="block text-sm"><span class="font-medium text-tinta">Prazo</span>
    <input type="date" class="mt-1 rounded border border-gray-300 p-2" bind:value={prazo} data-testid="pedido-prazo" />
  </label>
  <fieldset class="text-sm space-y-1"><legend class="font-medium text-tinta">Para quais escolas</legend>
    <label class="mr-4"><input type="radio" bind:group={alcance} value="todas" /> todas as escolas da rede ({daRede.length})</label>
    <label><input type="radio" bind:group={alcance} value="escolhidas" /> escolher</label>
    {#if alcance === "escolhidas"}
      <ul class="mt-2 max-h-56 overflow-y-auto rounded border border-gray-200 p-2" data-testid="pedido-escolas">
        {#each daRede as e (e.cod_inep)}
          <li><label><input type="checkbox" checked={escolhidas.has(e.cod_inep)} onchange={() => alternar(e.cod_inep)} /> {e.nome}</label></li>
        {/each}
      </ul>
    {/if}
  </fieldset>
  {#if erro}<p class="text-sm text-gray-800" role="alert">{erro}</p>{/if}
  <button type="submit" class="rounded bg-acao px-3 py-1.5 text-sm font-medium text-white disabled:opacity-60" disabled={enviando} data-testid="pedido-criar">
    {enviando ? "Enviando…" : "Fazer o pedido"}
  </button>
</form>
