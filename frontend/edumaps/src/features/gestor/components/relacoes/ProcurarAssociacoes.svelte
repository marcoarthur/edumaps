<script>
  // #989: procurar as associações de cultura, esporte e educação perto da
  // escola (CNPJ aberto da Receita Federal) e registrá-las nas relações.
  // Pela distância, sem nota nem indicação (rodada OS); só o institucional.
  import { buscarAssociacoes, registrarAssociacao } from "../../api/gestorRelacoesApi.js";
  import { ApiError } from "@/shared/api/client.js";

  let { inep, onregistrada = () => {} } = $props();

  let q = $state("");
  let area = $state("");
  let r = $state(null);
  let erro = $state(null);
  let ocupado = $state(false);
  let registradas = $state({});   // cnpj → { entidade, relacao }

  const distancia = (m) => (m < 1000 ? `${m} m` : `${(m / 1000).toFixed(1).replace(".", ",")} km`);

  async function procurar(ev) {
    ev?.preventDefault();
    erro = null;
    ocupado = true;
    try {
      r = await buscarAssociacoes(inep, { q: q.trim(), area });
    } catch (e) {
      erro = e instanceof ApiError ? e.message : "Não foi possível procurar as associações.";
    } finally {
      ocupado = false;
    }
  }

  async function registrar(a) {
    erro = null;
    ocupado = true;
    try {
      const res = await registrarAssociacao(inep, a.cnpj);
      registradas = { ...registradas, [a.cnpj]: res };
      onregistrada(res);
    } catch (e) {
      erro = e instanceof ApiError ? e.message : "Não foi possível registrar a associação.";
    } finally {
      ocupado = false;
    }
  }

  const listas = $derived(
    r?.disponivel
      ? r.escola_sem_ponto
        ? [{ chave: "municipio", titulo: `No município, pelo nome (${r.municipio_total})`, itens: r.municipio }]
        : [
            { chave: "perto", titulo: `A até 3 km, pela distância (${r.total})`, itens: r.perto },
            ...(r.longe?.length ? [{ chave: "longe", titulo: "Mais longe, de 3 a 20 km", itens: r.longe }] : []),
          ]
      : [],
  );
</script>

<section class="rounded-card bg-white border border-gray-200 shadow-card p-4 space-y-3 text-sm" data-testid="procurar-associacoes">
  <div>
    <h3 class="text-sm font-semibold text-gray-900">Procurar perto da escola</h3>
    <p class="text-xs text-gray-600">
      Associações de cultura, esporte e educação do cadastro público de CNPJ (Receita Federal). Registrar cria a entidade e a relação de
      parceria; o contato e o endereço, a associação informa.
    </p>
  </div>
  <form class="flex flex-wrap items-end gap-2" onsubmit={procurar}>
    <label class="text-xs text-gray-600">
      <span class="block">Nome</span>
      <input type="search" bind:value={q} placeholder="ex.: capoeira" class="mt-1 h-9 px-2 rounded-md border border-gray-300 text-sm" data-testid="procurar-nome" />
    </label>
    <label class="text-xs text-gray-600">
      <span class="block">Área</span>
      <select bind:value={area} class="mt-1 h-9 px-2 rounded-md border border-gray-300 text-sm bg-white" data-testid="procurar-area">
        <option value="">Todas</option>
        <option value="cultura">Cultura e arte</option>
        <option value="esporte">Esporte</option>
        <option value="educacao">Educação</option>
      </select>
    </label>
    <button type="submit" disabled={ocupado} class="h-9 px-3 rounded-md bg-blue-600 text-white text-sm font-medium hover:bg-blue-700 disabled:opacity-50">Procurar</button>
  </form>

  {#if erro}<p class="text-xs text-red-700" role="alert">{erro}</p>{/if}

  {#if r && !r.disponivel}
    <p class="text-xs text-gray-600">A lista das associações do entorno ainda não está disponível.</p>
  {:else if r}
    {#if r.escola_sem_ponto}
      <p class="text-xs text-gray-600">A escola não tem localização no cadastro, então a distância não foi medida.</p>
    {/if}
    {#each listas as l (l.chave)}
      <div class="space-y-1" data-testid={`procurar-${l.chave}`}>
        <p class="text-xs font-medium text-gray-800">{l.titulo}</p>
        <ul class="divide-y divide-gray-100 border border-gray-100 rounded-md">
          {#each l.itens as a (a.cnpj)}
            {@const reg = registradas[a.cnpj]}
            <li class="flex flex-wrap items-center justify-between gap-2 p-2 text-xs" data-testid="procurar-item">
              <span>
                <strong class="text-gray-900">{a.nome}</strong>
                ({a.area}{a.distancia_m != null ? `, a ${distancia(a.distancia_m)}` : ""}{a.aproximada ? ", aproximada pelo CEP" : ""}{a.bairro ? `; ${a.bairro}` : ""}{a.desde ? `; desde ${a.desde}` : ""})
              </span>
              {#if reg}
                <a href={`/gestor/relacoes/${reg.relacao.id}`} class="text-emerald-700 font-medium hover:underline">Nas relações: abrir a relação</a>
              {:else}
                <button type="button" disabled={ocupado} onclick={() => registrar(a)}
                  class="px-2.5 py-1 rounded-md bg-gray-100 text-gray-800 font-medium hover:bg-gray-200 disabled:opacity-50">
                  {a.entidade_id ? "Já nas relações: abrir a relação" : "Registrar nas relações"}</button>
              {/if}
            </li>
          {:else}
            <li class="p-2 text-xs text-gray-500">Nenhuma associação {q.trim() ? "com esse nome" : ""}{area ? " nessa área" : ""}.</li>
          {/each}
        </ul>
      </div>
    {/each}
    <p class="text-xs text-gray-500">
      Pela distância, sem nota nem indicação: é um ponto de partida. A área vem da atividade declarada à Receita Federal (CNPJ, edição
      {r.edicao}), que nem sempre está atualizada; confira se a associação existe e atende.
    </p>
  {/if}
</section>
