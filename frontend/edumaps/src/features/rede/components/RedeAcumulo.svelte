<script>
  // src/features/rede/components/RedeAcumulo.svelte
  //
  // #1117 (rodada BP, BP-02 da P2): "quem da folha da rede tem a carga
  // somada acima de 60 h, ou está na folha de outro município?", para a
  // secretaria conferir antes do tribunal. Só a conta da própria rede vê os
  // nomes (D-BP-1); o CPF nunca aparece. Indício, não irregularidade.
  import { onMount } from "svelte";
  import { getRedeAcumulo } from "../api/redeApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { Resposta, Secao } from "@/shared/ui";
  import { respostaRedeAcumulo, marcasPessoa, ondePessoa } from "@/features/comparar-redes/utils/acumulo.js";
  import { csv, baixarCsv } from "@/features/ranking-recorte/utils/formato.js";
  import { csvAcumuloRede } from "../utils/listasCsv.js";   // #1151

  let carregando = $state(true);
  let error = $state(null);
  let dados = $state(null);

  async function ler(ano = null) {
    carregando = true;
    try {
      dados = await getRedeAcumulo(ano);
      error = null;
    } catch (err) {
      error = err instanceof ApiError ? err.message : "Não foi possível carregar o indício de acúmulo.";
    } finally {
      carregando = false;
    }
  }
  onMount(() => ler());
</script>

{#if carregando && !dados}
  <p class="text-gray-600">Carregando…</p>
{:else if error}
  <p class="text-gray-700" role="alert">{error}</p>
{:else if dados}
  {#if (dados.anos ?? []).length > 1}
    <label class="text-sm text-gray-700 flex items-center gap-2 mt-2">Ano da folha
      <select class="h-8 px-2 rounded-md border border-gray-300 text-sm bg-white" data-testid="rede-acumulo-ano" disabled={carregando}
        value={String(dados.ano)} onchange={(e) => ler(Number(e.currentTarget.value))}>
        {#each dados.anos as a (a)}<option value={String(a)}>{a}</option>{/each}
      </select>
    </label>
  {/if}
  {#if !dados.redes.length}
    <p class="text-gray-700 mt-4" role="note" data-testid="rede-acumulo-sem-municipal">A folha do SIOPE é a da rede municipal, e esta conta não tem rede municipal ligada.</p>
  {/if}
  {#each dados.redes as rede (rede.co_municipio)}
    {@const resp = respostaRedeAcumulo(rede, dados.limite_horas, dados.ano)}
    <div data-testid="rede-acumulo-{rede.co_municipio}">
      <Resposta frase={resp.frase} itens={resp.itens} />
      {#if rede.pessoas.length}
        <Secao id="acumulo-{rede.co_municipio}" titulo="As pessoas, para conferir">
          <div class="overflow-x-auto">
            <table class="w-full text-sm" aria-label="Profissionais com indício de acúmulo na folha de {rede.municipio}">
              <thead><tr class="text-left text-xs text-gray-500 border-b">
                <th class="py-1 pr-2">Profissional</th>
                <th class="py-1 pr-2 text-right">Carga na rede</th>
                <th class="py-1 pr-2 text-right">Carga somada</th>
                <th class="py-1 pr-2">Onde</th>
                <th class="py-1">Por quê</th>
              </tr></thead>
              <tbody>
                {#each rede.pessoas as p, i (i)}
                  <tr class="border-b border-gray-100 align-top" data-testid="rede-acumulo-pessoa">
                    <th scope="row" class="py-1 pr-2 text-left font-normal">{p.nome}</th>
                    <td class="py-1 pr-2 text-right tabular-nums">{p.carga_rede ?? "—"} h</td>
                    <td class="py-1 pr-2 text-right tabular-nums font-semibold">{p.carga_total ?? "—"} h</td>
                    <td class="py-1 pr-2 text-gray-700">{ondePessoa(p)}</td>
                    <td class="py-1 text-gray-700">{marcasPessoa(p, dados.limite_horas)}</td>
                  </tr>
                {/each}
              </tbody>
            </table>
          </div>
          <button type="button" class="mt-2 text-sm text-acao underline underline-offset-2" data-testid="rede-acumulo-csv"
            onclick={() => { const t = csvAcumuloRede(rede, { ano: dados.ano, limite: dados.limite_horas, metodo: dados.metodo, aviso: dados.aviso }); baixarCsv(t.nome, csv(t.cabecalho, t.linhas)); }}>
            Baixar a lista (CSV), para o RH conferir
          </button>
        </Secao>
      {/if}
    </div>
  {/each}
  {#if dados.estadual_sem_folha}
    <p class="text-sm text-gray-700 mt-3" role="note" data-testid="rede-acumulo-estadual">A rede estadual não declara a folha ao SIOPE municipal: fica fora desta página.</p>
  {/if}
  <div class="border-t border-regua pt-4 mt-4 space-y-2 text-sm text-gray-700 max-w-prose">
    <p role="note" data-testid="rede-acumulo-aviso">⚠️ {dados.aviso}</p>
    <p data-testid="rede-acumulo-como">Método {dados.metodo}: {dados.como} O CPF não é mostrado. Os nomes ficam só nesta conta; a comparação das redes da UF mostra a todos apenas as contagens.</p>
  </div>
{/if}
