<!-- src/features/gestor/components/AponteOficina.svelte -->
<script>
  // #933 (rodada OS): a oficina do Projeto de Formação (PDDE Escola e
  // Comunidade). O caminho e quem assina, o modelo de orçamento, as vedações
  // que o EduMaps não confere e as saídas de custo zero. Lista neutra, pela
  // distância, sem nota nem selo; não recomenda ninguém (OS-07) e não promete
  // efeito no IDEB (docs/analises/assessor-oficinas-literatura.md).
  let { dados } = $props();

  const brl = (v) => Number(v ?? 0).toLocaleString("pt-BR", { style: "currency", currency: "BRL" });
  const TIPO = {
    "amenity=library": "biblioteca",
    "amenity=theatre": "teatro",
    "amenity=arts_centre": "centro cultural",
    "amenity=community_centre": "centro comunitário",
    "amenity=cinema": "cinema",
    "tourism=museum": "museu",
    "tourism=gallery": "galeria",
    "leisure=park": "parque ou praça",
  };
  const distancia = (m) => (m >= 1000 ? `${(m / 1000).toLocaleString("pt-BR", { maximumFractionDigits: 1 })} km` : `${m} m`);
  const equipamentos = $derived(dados.equipamentos ?? []);
  const associacoes = $derived(dados.associacoes ?? null);
  let busca = $state("");
  const semAcento = (t) => (t ?? "").normalize("NFD").replace(/\p{Mn}/gu, "").toLowerCase();
  // Sem busca, as 10 mais perto; a busca percorre as que vieram (até 30)
  const filtradas = $derived(
    busca.trim()
      ? (associacoes ?? []).filter((a) => semAcento(`${a.nome} ${a.razao_social}`).includes(semAcento(busca.trim())))
      : (associacoes ?? []).slice(0, 10),
  );
  const total = $derived(dados.associacoes_total ?? associacoes?.length ?? 0);
</script>

<details class="text-xs text-gray-700" data-testid="aponte-oficina">
  <summary class="cursor-pointer text-gray-800 font-medium">Como contratar a oficina e o que pode ter custo zero</summary>
  <div class="mt-2 space-y-3">
    <section>
      <p class="font-medium text-gray-900">O caminho e quem assina</p>
      <ul class="list-disc pl-4 space-y-1">
        <li data-testid="oficina-uex">
          <strong>A oficina paga</strong> com o PDDE é contratada pela UEx (a APM ou o caixa escolar), com os
          <strong>3 melhores orçamentos</strong> (Res. CD/FNDE 15/2021, Art. 23, I), sem favorecimento (Art. 20) e, de preferência, no
          comércio local. Menos de três só com justificativa (§ 6º); evite repetir os mesmos fornecedores (§ 7º).
        </li>
        <li>O conselheiro escolar (que não é o diretor) valida as ações do Projeto de Formação.</li>
        <li data-testid="oficina-secretaria">
          A parceria sem dinheiro (acordo de cooperação) ou com repasse da prefeitura a uma associação é da
          <strong>secretaria</strong>, pelo Marco Regulatório das OSCs (Lei 13.019/2014), e não da escola.
        </li>
        <li>
          A 1ª ação tem o tema definido pelo MEC. Recebido em {dados.ano}: {brl(dados.valor)}, cerca de {brl(dados.por_acao)} por ação se
          forem 3, todo em custeio.
        </li>
      </ul>
    </section>

    <section data-testid="oficina-orcamento">
      <p class="font-medium text-gray-900">O que pedir em cada orçamento</p>
      <p>
        O objeto (o tema da oficina), o número de encontros (de preferência 3) e a carga horária, o público (20 familiares ou membros da
        comunidade, no mínimo), o valor unitário e o total, o CNPJ ou o CPF, o endereço e o telefone, e a data. Pessoa física comprova com
        recibo ou RPA.
      </p>
    </section>

    <section data-testid="oficina-vedacoes">
      <p class="font-medium text-gray-900">O que o EduMaps não confere (confira antes de contratar)</p>
      <ul class="list-disc pl-4">
        <li>Quem dá a oficina não pode ser agente público da ativa.</li>
        <li>A empresa ou a associação não pode ter servidor público da ativa como sócio ou dirigente.</li>
        <li>Os que cotam não podem ter parentesco nem sócios em comum.</li>
      </ul>
    </section>

    <section data-testid="oficina-custo-zero">
      <p class="font-medium text-gray-900">O que pode ter custo zero</p>
      <ul class="list-disc pl-4">
        <li>A ação feita pela própria escola (professores, funcionários, a comunidade escolar).</li>
        <li>A associação que topa a parceria voluntária, sem pagamento.</li>
        <li>
          A visita guiada a um equipamento público.
          {#if equipamentos.length}
            Perto da escola (OpenStreetMap):
            <ul class="list-[circle] pl-4" data-testid="oficina-equipamentos">
              {#each equipamentos as e (e.nome + e.distancia_m)}
                <li>{e.nome} ({TIPO[e.categoria] ?? "equipamento"}, a {distancia(e.distancia_m)})</li>
              {/each}
            </ul>
          {:else}
            Os equipamentos do entorno ainda não foram levantados para esta escola: levante-os em
            <a class="underline" href="#osm-pois">Equipamentos no entorno</a>, neste painel.
          {/if}
        </li>
      </ul>
    </section>

    <section data-testid="oficina-associacoes">
      <p class="font-medium text-gray-900">Associações perto da escola</p>
      {#if associacoes === null}
        <p>A lista das associações do entorno (CNPJ da Receita Federal) ainda não está disponível.</p>
      {:else if associacoes.length === 0}
        <p>Nenhuma associação de cultura, esporte ou educação a até 3 km da escola, pelo CNPJ da Receita Federal.</p>
      {:else}
        <label class="block">
          <span class="sr-only">Buscar pelo nome</span>
          <input type="search" class="border border-gray-300 rounded px-2 py-1 w-full max-w-xs" placeholder="Buscar pelo nome (ex.: capoeira)"
                 bind:value={busca} data-testid="oficina-busca" />
        </label>
        <ul class="list-disc pl-4" data-testid="oficina-lista">
          {#each filtradas as a (a.cnpj)}
            <li>
              {a.nome} ({a.area}, a {distancia(a.distancia_m)}{a.aproximada ? ", aproximada pelo CEP" : ""}{a.desde ? `; desde ${a.desde}` : ""})
            </li>
          {:else}
            <li class="list-none">Nenhuma com esse nome perto da escola.</li>
          {/each}
        </ul>
        {#if !busca.trim() && total > filtradas.length}
          <p class="text-gray-600" data-testid="oficina-mais">
            As {filtradas.length} mais perto de {total} a até 3 km{associacoes.length < total ? `; a busca procura entre as ${associacoes.length} mais perto` : "; use a busca para ver as outras"}.
          </p>
        {/if}
        <p class="text-gray-500">
          Até 3 km, pela distância, sem nota nem indicação: é um ponto de partida para pedir orçamento ou propor parceria. A área vem da
          atividade declarada à Receita Federal (entidades religiosas ou de outros fins podem aparecer, se declararam uma atividade de cultura) (CNPJ, edição {associacoes[0]?.edicao}), que nem sempre está atualizada; confira se a
          associação existe e atende.
        </p>
      {/if}
      <p class="text-gray-600">
        A capoeira pode ser ensinada por capoeiristas e mestres tradicionais reconhecidos (Estatuto da Igualdade Racial, art. 22, § 2º),
        sem exigir registro em conselho profissional nem filiação a uma federação.
      </p>
    </section>

    <p class="text-gray-500">
      O objetivo do Projeto de Formação é a participação das famílias e da comunidade; o EduMaps não promete efeito no IDEB.
      <a class="underline" href="/fontes#fonte-metodo_assessor">Como é feito</a>
    </p>
  </div>
</details>
