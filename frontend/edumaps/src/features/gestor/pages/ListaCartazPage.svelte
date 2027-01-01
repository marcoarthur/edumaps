<script>
  // #1175 (rodada LQ): o cartaz da lista com QR, para imprimir (A4, retrato).
  // D-LQ-1: o QR é desenhado no navegador (SVG), sem arquivo no servidor; o
  // "Imprimir" do navegador também salva em PDF.
  // D-LQ-2: só o que é público: a escola, a lista, a descrição, o QR, o link,
  // a validade e o aviso de privacidade. Nada de inscritos.
  // D-LQ-3: só com o QR ativo; senão, manda gerar outro.
  // Não abre o link público: abrir conta no funil da lista.
  import { onMount } from "svelte";
  import QRCode from "qrcode";
  import { getLista } from "../api/gestorCanaisApi.js";
  import { fetchMe } from "../api/gestorPesquisasApi.js";
  import { getSchoolInfo } from "@/features/schools/api/schoolApi.js";
  import { restaurarSessao } from "../utils/gestorAuth.js";
  import { setSessaoToken } from "../utils/gestorSession.js";
  import GestorLoginCard from "../components/survey/GestorLoginCard.svelte";
  import { ApiError } from "@/shared/api/client.js";
  import { QR_ESTADOS, estadoQr } from "../utils/qrEstado.js";
  import { linkAbsoluto } from "../utils/qrLink.js";

  let carregando = $state(true);
  let precisaLogin = $state(false);
  let error = $state(null);
  let lista = $state(null);
  let escola = $state("");
  let svg = $state("");

  const estado = $derived(estadoQr(lista?.qrcode ?? null));
  const url = $derived(linkAbsoluto(lista?.qrcode?.url));
  // LQ-04: com as inscrições desligadas no Painel, o link não abre
  const desligada = $derived(lista?.inscricao_habilitada === false);

  function dataBr(iso) {
    const d = new Date(iso);
    return Number.isNaN(d.getTime()) ? "" : d.toLocaleDateString("pt-BR");
  }

  async function carregar() {
    carregando = true;
    error = null;
    precisaLogin = false;
    const id = new URLSearchParams(window.location.search).get("lista");
    try {
      const me = await fetchMe();
      if (!id || !/^\d+$/.test(id)) throw new Error("Lista não informada.");
      lista = await getLista(me.cod_inep, id);
      // o nome da escola vem do perfil público; sem ele, o cartaz segue sem a linha
      escola = await getSchoolInfo(String(me.cod_inep).padStart(8, "0"))
        .then((s) => s?.escola ?? "")
        .catch(() => "");
      if (lista.inscricao_habilitada !== false && estadoQr(lista.qrcode ?? null) === "ativo" && lista.qrcode?.url) {
        svg = await QRCode.toString(linkAbsoluto(lista.qrcode.url), {
          type: "svg", margin: 1, width: 360, errorCorrectionLevel: "M",
        });
      }
    } catch (err) {
      if (err instanceof ApiError && err.status === 401) precisaLogin = true;
      else if (err instanceof ApiError && err.status === 404) error = "Lista não encontrada nesta escola.";
      else error = err instanceof Error ? err.message : "Não foi possível montar o cartaz.";
    } finally {
      carregando = false;
    }
  }

  async function onLogin(sessao) {
    setSessaoToken(sessao.token);
    restaurarSessao();
    await carregar();
  }

  onMount(() => {
    restaurarSessao();
    carregar();
  });
</script>

<svelte:head>
  <style>
    @page { size: A4 portrait; margin: 14mm; }
  </style>
</svelte:head>

<div class="max-w-3xl mx-auto space-y-4">
  <div class="flex flex-wrap items-center justify-between gap-2 print:hidden">
    <a href="/gestor/listas" class="text-sm text-blue-700 hover:underline">← Listas e QR</a>
    {#if svg}
      <button
        type="button"
        onclick={() => window.print()}
        class="px-4 py-2 rounded-md bg-blue-600 text-white text-sm font-semibold hover:bg-blue-700"
      >Imprimir cartaz</button>
    {/if}
  </div>

  {#if carregando}
    <p class="text-center py-12 text-gray-500">Montando o cartaz…</p>
  {:else if precisaLogin}
    <GestorLoginCard onLogin={onLogin} mensagem="Entre para imprimir o cartaz da lista." />
  {:else if error}
    <div class="rounded-md bg-red-50 border border-red-200 text-red-700 text-sm p-4">{error}</div>
  {:else if desligada}
    <div class="rounded-md bg-amber-50 border border-amber-200 text-amber-900 text-sm p-4 space-y-1" data-testid="cartaz-sem-qr">
      <p class="font-semibold">As inscrições por QR estão desligadas na plataforma.</p>
      <p>O link deste QR não abre para as famílias. Peça à administração para ligá-las antes de imprimir o cartaz.</p>
    </div>
  {:else if estado !== "ativo"}
    <div class="rounded-md bg-amber-50 border border-amber-200 text-amber-900 text-sm p-4 space-y-1" data-testid="cartaz-sem-qr">
      <p class="font-semibold">
        {estado ? `O QR desta lista está ${QR_ESTADOS[estado].rotulo.toLowerCase()}.` : "Esta lista ainda não tem QR."}
      </p>
      <p>Um cartaz com este QR não funcionaria. Gere um QR novo em "Listas e QR" e volte aqui.</p>
    </div>
  {:else}
    <p class="text-xs text-gray-500 print:hidden">
      Prévia do cartaz (A4). No "Imprimir" do navegador, dá também para salvar em PDF.
    </p>
    <article
      class="bg-white border border-gray-300 rounded-lg px-10 py-12 text-center space-y-6 print:border-0 print:rounded-none print:p-0"
      data-testid="cartaz"
    >
      {#if escola}
        <p class="text-lg text-gray-700">{escola}</p>
      {/if}
      <h1 class="text-4xl font-bold text-gray-900 leading-tight">{lista.nome}</h1>
      {#if lista.descricao}
        <p class="text-xl text-gray-800">{lista.descricao}</p>
      {/if}
      <p class="text-xl text-gray-900">Aponte a câmera do celular para o código e deixe o seu contato com a escola.</p>
      <div class="mx-auto w-[360px] max-w-full [&>svg]:w-full [&>svg]:h-auto" aria-label="QR code da lista" role="img">
        {@html svg}
      </div>
      <p class="text-sm text-gray-700 break-all" data-testid="cartaz-url">Ou abra: {url}</p>
      {#if lista.qrcode?.expira_em}
        <p class="text-base font-semibold text-gray-900" data-testid="cartaz-validade">
          Inscrições até {dataBr(lista.qrcode.expira_em)}.
        </p>
      {/if}
      <p class="text-sm text-gray-600 border-t border-gray-200 pt-4" data-testid="cartaz-privacidade">
        Seus dados ficam só com a escola, para ela falar com você. Você pode sair quando quiser, pelo link que recebe ao se inscrever.
      </p>
    </article>
  {/if}
</div>
