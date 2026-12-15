<!-- src/features/rede/components/RedePoliticas.svelte -->
<script>
  // #894 (AE-02, épico #854): a que políticas nacionais a rede deveria aderir,
  // e quantas escolas isso abre para os programas do PDDE. A rede informa a
  // adesão (com a data); com ela, o critério "a rede tenha aderido" deixa de
  // ser "depende" na elegibilidade de cada escola. Não há fonte oficial
  // estruturada: o que a rede informa é o que vale. Não é promessa de recurso.
  import { onMount } from "svelte";
  import { getRedePoliticas, putRedePolitica } from "../api/redeApi.js";
  import { ApiError } from "@/shared/api/client.js";

  let dados = $state(null);
  let erro = $state(null);
  let ok = $state(null);
  let salvando = $state(null);
  // edição por "rede|política": { estado: "" | "sim" | "nao", data }
  let edicao = $state({});

  const data = (iso) => (iso ? iso.split("-").reverse().join("/") : "");
  const k = (r, p) => `${r.tp_dependencia}-${r.co_municipio}|${p.id}`;
  const nomeRede = (r) => `${r.municipio ?? r.co_municipio} — rede ${r.dependencia ?? r.tp_dependencia}`;
  const estadoDe = (p) => (!p.adesao ? "" : p.adesao.aderiu ? "sim" : "nao");
  const rotuloAdesao = (p) =>
    !p.adesao
      ? "não informada"
      : p.adesao.aderiu
        ? `aderiu${p.adesao.data_adesao ? ` em ${data(p.adesao.data_adesao)}` : ""}`
        : "não aderiu";

  function iniciar() {
    const e = {};
    for (const r of dados?.redes ?? []) for (const p of r.politicas) e[k(r, p)] = { estado: estadoDe(p), data: p.adesao?.data_adesao ?? "" };
    edicao = e;
  }

  async function carregar() {
    erro = null;
    try {
      dados = await getRedePoliticas();
      iniciar();
    } catch (e) {
      erro = e instanceof ApiError ? e.message : "Não foi possível carregar as políticas da rede.";
    }
  }

  async function salvar(r, p) {
    const e = edicao[k(r, p)];
    salvando = k(r, p);
    erro = null;
    ok = null;
    try {
      await putRedePolitica({
        tp_dependencia: r.tp_dependencia,
        co_municipio: r.co_municipio,
        politica: p.id,
        aderiu: e.estado === "" ? null : e.estado === "sim",
        data_adesao: e.estado === "sim" && e.data ? e.data : null,
      });
      ok = "Adesão registrada. As escolas da rede passam a ver o programa pelo que a rede informou.";
      await carregar();
    } catch (x) {
      erro = x instanceof ApiError ? x.message : "Não foi possível registrar a adesão.";
    } finally {
      salvando = null;
    }
  }

  onMount(carregar);
</script>

<section class="space-y-2" aria-labelledby="rede-politicas" data-testid="rede-politicas">
  <h2 id="rede-politicas" class="text-lg font-semibold text-gray-900">A que políticas a rede aderiu, e o que isso abre</h2>
  <p class="text-sm text-gray-600">
    Vários programas do PDDE exigem que a rede tenha aderido a uma política nacional (a PNEEI, a Educação Ambiental Escolar,
    o Pacto da EJA…). O quadro diz em quantas escolas da rede essa adesão é o critério que falta conferir. Informe a adesão,
    e cada escola passa a ver o programa pelo que a rede informou.
  </p>
  {#if erro}<p class="text-sm text-red-700" role="alert">{erro}</p>{/if}
  {#if ok}<p class="text-sm text-green-800" role="status">{ok}</p>{/if}
  {#if dados}
    <p class="text-xs text-gray-700 border border-gray-200 rounded p-2 bg-white">{dados.aviso}</p>
    {#each dados.redes as r (`${r.tp_dependencia}-${r.co_municipio}`)}
      <div class="space-y-2" data-testid="rede-politicas-rede">
        <h3 class="text-sm font-semibold text-gray-800">{nomeRede(r)} · {r.n_escolas} escola(s)</h3>
        <div class="overflow-x-auto">
          <table class="w-full text-sm bg-white border border-gray-200" aria-label={`Políticas da rede ${nomeRede(r)}`}>
            <thead class="bg-gray-50 text-xs text-gray-600">
              <tr>
                <th class="text-left px-3 py-2">Política</th>
                <th class="text-right px-3">Escolas em que decide</th>
                <th class="text-left px-3">Programas</th>
                <th class="text-left px-3">Adesão da rede</th>
                <th class="text-left px-3">Informar</th>
              </tr>
            </thead>
            <tbody>
              {#each r.politicas as p (p.id)}
                <tr class="border-t align-top">
                  <th scope="row" class="text-left font-normal px-3 py-2">{p.nome}<span class="block text-xs text-gray-500">{p.norma}</span></th>
                  <td class="px-3 py-2 text-right tabular-nums">{p.escolas}</td>
                  <td class="px-3 py-2 text-xs text-gray-700">
                    {#each p.programas as g, i (g.id)}{i ? "; " : ""}{g.nome.replace(/^PDDE Equidade, /, "")} ({g.escolas}){/each}
                    {#if !p.programas.length}—{/if}
                  </td>
                  <td class="px-3 py-2 text-xs" data-testid={`adesao-${p.id}`}>{rotuloAdesao(p)}</td>
                  <td class="px-3 py-2">
                    {#if edicao[k(r, p)]}
                      <div class="flex flex-wrap items-center gap-1">
                        <select class="h-7 px-1 rounded border border-gray-300 text-xs bg-white" aria-label={`Adesão a ${p.nome}`}
                          bind:value={edicao[k(r, p)].estado}>
                          <option value="">não informada</option>
                          <option value="sim">aderiu</option>
                          <option value="nao">não aderiu</option>
                        </select>
                        {#if edicao[k(r, p)].estado === "sim"}
                          <input type="date" class="h-7 px-1 rounded border border-gray-300 text-xs" aria-label={`Data da adesão a ${p.nome}`}
                            bind:value={edicao[k(r, p)].data} />
                        {/if}
                        <button type="button" class="h-7 px-2 bg-gray-800 text-white text-xs rounded disabled:opacity-50"
                          disabled={salvando === k(r, p)} onclick={() => salvar(r, p)}>Salvar</button>
                      </div>
                    {/if}
                  </td>
                </tr>
              {/each}
            </tbody>
          </table>
        </div>
        <div class="overflow-x-auto">
          <table class="w-full text-sm bg-white border border-gray-200" aria-label={`Programas do PDDE na rede ${nomeRede(r)}`}>
            <thead class="bg-gray-50 text-xs text-gray-600">
              <tr>
                <th class="text-left px-3 py-2">Programa</th>
                <th class="text-right px-3">Já recebem</th>
                <th class="text-right px-3">Atendem</th>
                <th class="text-right px-3">Dependem só da adesão da rede</th>
                <th class="text-right px-3">Dependem de outro dado</th>
                <th class="text-right px-3">Não atendem</th>
              </tr>
            </thead>
            <tbody>
              {#each r.programas as g (g.id)}
                <tr class="border-t">
                  <th scope="row" class="text-left font-normal px-3 py-1">{g.nome}</th>
                  <td class="px-3 text-right tabular-nums">{g.recebe}</td>
                  <td class="px-3 text-right tabular-nums">{g.atende}</td>
                  <td class={`px-3 text-right tabular-nums ${g.depende_rede ? "text-amber-800 font-semibold" : ""}`}>{g.depende_rede}</td>
                  <td class="px-3 text-right tabular-nums">{g.depende}</td>
                  <td class="px-3 text-right tabular-nums">{g.nao_atende}</td>
                </tr>
              {/each}
            </tbody>
          </table>
        </div>
      </div>
    {/each}
  {/if}
</section>
