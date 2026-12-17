<script>
  // src/features/gestor/components/mural/MuralControle.svelte
  //
  // #955 (épico #962): o controle de publicação no Mural Público, ao lado do
  // objeto da gestão (ação e meta do plano; os outros tipos entram nas
  // #956 a #960). Fechado, diz se está no Mural. Aberto, mostra a prévia,
  // exatamente como vai ao ar, com o selo; publicar pede a confirmação;
  // tirar do Mural é um clique com confirmação e o objeto da gestão não muda.
  // Para a ação, o cargo do responsável vai no lugar do nome (MP-04); o nome
  // só aparece com a escolha explícita do gestor.
  import { getMuralItem, publicarNoMural, despublicarDoMural, salvarCamposMural } from "../../api/gestorMuralApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { addToast } from "@/shared/stores/toastStore.js";

  /** @type {{ inep: string|number, tipo: "acao"|"meta"|"documento"|"parceria"|"reuniao"|"consulta"|"pdde", origemId: number, titulo: string, publicado?: boolean, onMudou?: (publicado: boolean) => void }} */
  let { inep, tipo, origemId, titulo, publicado = false, onMudou = () => {} } = $props();

  let aberto = $state(false);
  let carregando = $state(false);
  let ocupado = $state(false);
  let item = $state(null);
  let erro = $state(null);
  let form = $state(null);
  let confirmar = $state(false);

  const ROTULOS = {
    data: "Data", deliberacoes: "Deliberações", conselho: "Conselho escolar",
    periodo: "Período", total_respostas: "Respostas", metodologia: "Metodologia",
    exercicio: "Exercício", nota: "Nota da escola",
    situacao: "Situação", prazo: "Prazo", concluida_em: "Concluída em", plano: "Plano", objetivo: "Objetivo",
    meta: "Meta", responsavel: "Responsável", resumo: "Resumo", evidencias: "Evidências", indicador: "Indicador",
    unidade: "Unidade", sentido: "Sentido", linha_base: "Linha de base", alvo: "Alvo", ultima_medicao: "Última medição",
    tipo_documento: "Tipo", versao: "Versão", versao_data: "Data da versão", arquivo: "Arquivo",
    cnpj: "CNPJ", assunto: "Assunto", finalidade: "Finalidade", vigencia: "Vigência", base_legal: "Base legal",
    cadastro: "Cadastro", area: "Área de atuação",
  };
  const brl = (v) => Number(v ?? 0).toLocaleString("pt-BR", { style: "currency", currency: "BRL" });
  const fmtData = (v) => (typeof v === "string" && /^\d{4}-\d{2}-\d{2}$/.test(v) ? v.split("-").reverse().join("/") : v);
  function fmt(k, v) {
    if (v === null || v === undefined || v === "") return "—";
    if (k === "evidencias") return v.length ? v.map((e) => (e.titulo ? `${e.tipo}: ${e.titulo}` : e.tipo)).join("; ") : "nenhuma";
    if (k === "ultima_medicao") return `${v.valor} (${fmtData(v.referencia)}, ${v.origem})`;
    if (k === "arquivo") return `${v.formato}, ${v.tamanho} (qualquer pessoa pode baixar)`;
    return String(fmtData(v));
  }
  const linhas = $derived(item ? Object.keys(ROTULOS).filter((k) => k in item.previa.conteudo).map((k) => [ROTULOS[k], fmt(k, item.previa.conteudo[k])]) : []);
  const noAr = $derived(item ? item.publicado === true || item.publicado === 1 : publicado);
  const pode = $derived(item ? item.previa.pode === true || item.previa.pode === 1 : false);

  function msg(e, padrao) {
    return e instanceof ApiError ? e.data?.error ?? padrao : padrao;
  }

  async function abrir() {
    aberto = !aberto;
    if (!aberto) return;
    carregando = true;
    erro = null;
    confirmar = false;
    try {
      item = await getMuralItem(inep, tipo, origemId);
      const c = item.previa.campos;
      form = !c ? null
        : tipo === "pdde"
          ? { nota: c.nota ?? "" }
        : tipo === "consulta"
          ? { metodologia: c.metodologia ?? "", padrao: c.metodologia_padrao ?? "" }
        : tipo === "reuniao"
          ? { deliberacoes: c.deliberacoes ?? "", conselho_aprovou_em: c.conselho_aprovou_em ?? "" }
        : tipo === "parceria"
          ? { base_legal: c.base_legal ?? "" }
        : tipo === "documento"
          ? { tipo_documento: c.tipo_documento ?? "", descricao_publica: c.descricao_publica ?? "", arquivo_publico: !!c.arquivo_publico, conferi_arquivo: !!c.arquivo_publico, tipos: c.tipos ?? [] }
          : { responsavel_cargo: c.responsavel_cargo ?? "", mostrar_nome: !!c.mostrar_nome, resumo_publico: c.resumo_publico ?? "", nome: c.responsavel ?? "" };
    } catch (e) {
      erro = msg(e, "Não foi possível abrir a prévia do Mural.");
    } finally {
      carregando = false;
    }
  }

  async function salvarCampos() {
    ocupado = true;
    try {
      const campos = tipo === "pdde"
        ? { nota: form.nota.trim() || null }
        : tipo === "consulta"
        ? { metodologia: form.metodologia.trim() || null }
        : tipo === "reuniao"
        ? { deliberacoes: form.deliberacoes.trim() || null, conselho_aprovou_em: form.conselho_aprovou_em || null }
        : tipo === "parceria"
        ? { base_legal: form.base_legal.trim() || null }
        : tipo === "documento"
        ? { tipo_documento: form.tipo_documento || null, descricao_publica: form.descricao_publica.trim() || null,
            arquivo_publico: form.arquivo_publico, conferi_arquivo: form.conferi_arquivo }
        : { responsavel_cargo: form.responsavel_cargo.trim() || null, mostrar_nome: form.mostrar_nome,
            resumo_publico: form.resumo_publico.trim() || null };
      item = await salvarCamposMural(inep, tipo, origemId, campos);
      addToast("Prévia atualizada.", "success");
    } catch (e) {
      addToast(msg(e, "Não foi possível salvar."), "error");
    } finally {
      ocupado = false;
    }
  }

  async function publicar() {
    ocupado = true;
    try {
      await publicarNoMural(inep, tipo, origemId);
      item = await getMuralItem(inep, tipo, origemId);
      confirmar = false;
      addToast("Publicado no Mural da escola.", "success");
      onMudou(true);
    } catch (e) {
      addToast(msg(e, "Não foi possível publicar."), "error");
    } finally {
      ocupado = false;
    }
  }

  async function despublicar() {
    if (!window.confirm(`Tirar "${titulo}" do Mural? Sai da página pública na hora; o plano não muda.`)) return;
    ocupado = true;
    try {
      await despublicarDoMural(inep, tipo, origemId);
      item = await getMuralItem(inep, tipo, origemId);
      addToast("Retirado do Mural.", "success");
      onMudou(false);
    } catch (e) {
      addToast(msg(e, "Não foi possível tirar do Mural."), "error");
    } finally {
      ocupado = false;
    }
  }
</script>

<div class="text-xs" data-testid={`mural-${tipo}-${origemId}`}>
  <button type="button" onclick={abrir} aria-expanded={aberto} aria-label={`Mural: ${titulo}`}
    class={`px-2 py-0.5 rounded-md font-medium ${noAr ? "bg-emerald-50 text-emerald-800 hover:bg-emerald-100" : "bg-gray-100 text-gray-700 hover:bg-gray-200"}`}>
    {noAr ? "✓ No Mural" : "Publicar no Mural"}
  </button>

  {#if aberto}
    <div class="mt-2 rounded-md border border-emerald-200 bg-emerald-50/40 p-3 space-y-2" role="region" aria-label={`Prévia no Mural: ${titulo}`}>
      {#if carregando}
        <p class="text-gray-500">Carregando a prévia…</p>
      {:else if erro}
        <p class="text-red-700">{erro}</p>
      {:else if item}
        <p class="text-[11px] text-gray-600">Assim fica na página pública da escola, aberta a qualquer pessoa:</p>
        <div class="rounded-md bg-white border border-gray-200 p-2 space-y-1" data-testid="mural-previa">
          <p class="text-sm font-medium text-gray-900">{item.previa.conteudo.titulo}</p>
          <dl class="grid grid-cols-[auto,1fr] gap-x-3 gap-y-0.5">
            {#each linhas as [r, v] (r)}<dt class="text-gray-500">{r}</dt><dd class="text-gray-800">{v}</dd>{/each}
          </dl>
          {#if item.previa.conteudo.recebido}
            {@const rc = item.previa.conteudo.recebido}
            <div class="pt-1 space-y-0.5" data-testid="mural-previa-pdde">
              <p class="font-medium text-gray-800">Recebido do FNDE: {brl(rc.total)} <span class="text-emerald-700">({rc.selo})</span></p>
              <ul class="list-disc pl-5 text-gray-700">
                {#each rc.por_destinacao as d, i (i)}<li>{d.destinacao}{d.pago_em ? `, ${d.pago_em}` : ""}: {brl(d.total)}</li>{/each}
              </ul>
              {#if item.previa.conteudo.gasto}
                <p class="font-medium text-gray-800">Gasto declarado: {brl(item.previa.conteudo.gasto.total)} ({item.previa.conteudo.gasto.n_acoes} {item.previa.conteudo.gasto.n_acoes === 1 ? "ação" : "ações"}) <span class="text-gray-500 font-normal">({item.previa.conteudo.gasto.selo})</span></p>
                <p class="text-gray-700">Saldo estimado: {brl(item.previa.conteudo.saldo)}</p>
              {/if}
            </div>
          {/if}
          {#each item.previa.conteudo.perguntas ?? [] as q, i (i)}
            <div class="pt-1" data-testid="mural-previa-pergunta">
              <p class="font-medium text-gray-800">{q.pergunta} <span class="text-gray-500 font-normal">({q.tipo}, {q.respondentes} responderam)</span></p>
              <ul class="list-disc pl-5 text-gray-700">
                {#each q.opcoes as o (o.opcao)}<li>{o.opcao}: {o.n} ({String(o.pct).replace(".", ",")}%)</li>{/each}
                {#if q.outras}<li>Outras opções: {q.outras.menos_de ? `menos de ${q.outras.menos_de} respostas` : `${q.outras.n} (${String(q.outras.pct).replace(".", ",")}%)`}</li>{/if}
              </ul>
            </div>
          {/each}
          <p class="text-[11px] text-gray-500 italic">{item.previa.selo}</p>
        </div>

        {#if form && tipo === "pdde"}
          <fieldset class="space-y-1.5 border-t border-emerald-100 pt-2">
            <legend class="font-semibold text-gray-700">O que vai ao Mural</legend>
            <label class="block text-gray-600"><span class="block">Nota da escola (opcional, 10 a 500 caracteres; sem dados pessoais)</span>
              <textarea bind:value={form.nota} maxlength="500" rows="2" placeholder="Ex.: o saldo vai para a reforma do pátio." class="mt-0.5 w-full px-2 py-1 rounded-md border border-gray-300 text-sm"></textarea></label>
            <button type="button" disabled={ocupado} onclick={salvarCampos} class="px-2.5 py-1 rounded-md bg-gray-200 text-gray-800 font-medium hover:bg-gray-300 disabled:opacity-50">Salvar e ver a prévia</button>
          </fieldset>
        {:else if form && tipo === "consulta"}
          <fieldset class="space-y-1.5 border-t border-emerald-100 pt-2">
            <legend class="font-semibold text-gray-700">O que vai ao Mural</legend>
            <label class="block text-gray-600"><span class="block">Metodologia breve (opcional, 10 a 400 caracteres; em branco vai o texto padrão)</span>
              <textarea bind:value={form.metodologia} maxlength="400" rows="2" placeholder={form.padrao} class="mt-0.5 w-full px-2 py-1 rounded-md border border-gray-300 text-sm"></textarea></label>
            <button type="button" disabled={ocupado} onclick={salvarCampos} class="px-2.5 py-1 rounded-md bg-gray-200 text-gray-800 font-medium hover:bg-gray-300 disabled:opacity-50">Salvar e ver a prévia</button>
          </fieldset>
        {:else if form && tipo === "reuniao"}
          <fieldset class="space-y-1.5 border-t border-emerald-100 pt-2">
            <legend class="font-semibold text-gray-700">O que vai ao Mural</legend>
            <label class="block text-gray-600"><span class="block">Deliberações para o Mural (10 a 3000 caracteres; sem nome de aluno, família ou servidor)</span>
              <textarea bind:value={form.deliberacoes} maxlength="3000" rows="4" placeholder="Ex.: 1. Aprovado o calendário de 2027." class="mt-0.5 w-full px-2 py-1 rounded-md border border-gray-300 text-sm"></textarea></label>
            <label class="block text-gray-600"><span class="block">Aprovadas pelo conselho escolar em (opcional)</span>
              <input type="date" bind:value={form.conselho_aprovou_em} class="mt-0.5 h-8 px-2 rounded-md border border-gray-300 text-sm" /></label>
            <button type="button" disabled={ocupado} onclick={salvarCampos} class="px-2.5 py-1 rounded-md bg-gray-200 text-gray-800 font-medium hover:bg-gray-300 disabled:opacity-50">Salvar e ver a prévia</button>
          </fieldset>
        {:else if form && tipo === "parceria"}
          <fieldset class="space-y-1.5 border-t border-emerald-100 pt-2">
            <legend class="font-semibold text-gray-700">O que só o Mural mostra</legend>
            <label class="block text-gray-600"><span class="block">Base legal (opcional, ex.: Lei 13.019/2014, termo de colaboração)</span>
              <input bind:value={form.base_legal} maxlength="200" class="mt-0.5 w-full h-8 px-2 rounded-md border border-gray-300 text-sm" /></label>
            <p class="text-[11px] text-gray-500">Nunca vão: o responsável da entidade, o e-mail, o telefone e o endereço. Qualquer pessoa pode contestar a parceria na página; você responde pelo painel.</p>
            <button type="button" disabled={ocupado} onclick={salvarCampos} class="px-2.5 py-1 rounded-md bg-gray-200 text-gray-800 font-medium hover:bg-gray-300 disabled:opacity-50">Salvar e ver a prévia</button>
          </fieldset>
        {:else if form && tipo === "documento"}
          <fieldset class="space-y-1.5 border-t border-emerald-100 pt-2">
            <legend class="font-semibold text-gray-700">O que só o Mural mostra</legend>
            <label class="block text-gray-600"><span class="block">Tipo do documento</span>
              <select bind:value={form.tipo_documento} class="mt-0.5 h-8 px-2 rounded-md border border-gray-300 text-sm bg-white">
                <option value="">Escolha…</option>
                {#each form.tipos as tp (tp.valor)}<option value={tp.valor}>{tp.rotulo}</option>{/each}
              </select></label>
            <label class="block text-gray-600"><span class="block">Descrição para as famílias (opcional, até 280 caracteres)</span>
              <textarea bind:value={form.descricao_publica} maxlength="280" rows="2" class="mt-0.5 w-full px-2 py-1 rounded-md border border-gray-300 text-sm"></textarea></label>
            <label class="flex items-start gap-1.5 text-gray-600">
              <input type="checkbox" bind:checked={form.arquivo_publico} class="mt-0.5" />
              <span>Publicar também o arquivo da versão atual (qualquer pessoa poderá baixar).</span>
            </label>
            {#if form.arquivo_publico}
              <label class="flex items-start gap-1.5 text-amber-900 bg-amber-50 border border-amber-200 rounded-md p-1.5">
                <input type="checkbox" bind:checked={form.conferi_arquivo} class="mt-0.5" />
                <span>Conferi o arquivo: não tem nome de aluno, CPF, telefone, endereço ou outro dado pessoal. O EduMaps não lê o conteúdo do arquivo.</span>
              </label>
            {/if}
            <button type="button" disabled={ocupado} onclick={salvarCampos} class="px-2.5 py-1 rounded-md bg-gray-200 text-gray-800 font-medium hover:bg-gray-300 disabled:opacity-50">Salvar e ver a prévia</button>
          </fieldset>
        {:else if form}
          <fieldset class="space-y-1.5 border-t border-emerald-100 pt-2">
            <legend class="font-semibold text-gray-700">O que só o Mural mostra</legend>
            <label class="block text-gray-600"><span class="block">Cargo ou função do responsável (vai no lugar do nome)</span>
              <input bind:value={form.responsavel_cargo} maxlength="80" placeholder="Ex.: Coordenação pedagógica" class="mt-0.5 w-full h-8 px-2 rounded-md border border-gray-300 text-sm" /></label>
            {#if form.nome}
              <label class="flex items-start gap-1.5 text-gray-600">
                <input type="checkbox" bind:checked={form.mostrar_nome} class="mt-0.5" />
                <span>Mostrar também o nome ({form.nome}). Só para servidor no exercício da função.</span>
              </label>
            {/if}
            <label class="block text-gray-600"><span class="block">Resumo para as famílias (opcional, até 280 caracteres)</span>
              <textarea bind:value={form.resumo_publico} maxlength="280" rows="2" class="mt-0.5 w-full px-2 py-1 rounded-md border border-gray-300 text-sm"></textarea></label>
            <button type="button" disabled={ocupado} onclick={salvarCampos} class="px-2.5 py-1 rounded-md bg-gray-200 text-gray-800 font-medium hover:bg-gray-300 disabled:opacity-50">Salvar e ver a prévia</button>
          </fieldset>
        {/if}

        {#if !pode}
          <div class="rounded-md bg-amber-50 border border-amber-200 p-2 text-amber-900" role="note" data-testid="mural-bloqueio">
            {#if item.previa.motivo}<p>{item.previa.motivo}</p>{/if}
            {#each item.previa.problemas ?? [] as p (p.caminho + p.motivo)}
              <p>Não pode ir a público: "{ROTULOS[p.caminho.split(/[.[]/)[0]] ?? p.caminho}" {p.motivo}.</p>
            {/each}
          </div>
        {/if}

        <div class="flex flex-wrap items-center gap-2">
          {#if noAr}
            <span class="text-emerald-800">No Mural desde {fmtData(item.primeira_publicacao?.slice(0, 10))}.</span>
            <button type="button" disabled={ocupado} onclick={despublicar} class="px-2.5 py-1 rounded-md bg-red-50 text-red-700 font-medium hover:bg-red-100 disabled:opacity-50">Tirar do Mural</button>
          {:else if confirmar}
            <span class="text-gray-700">Publicar? Fica aberto a qualquer pessoa, até você tirar.</span>
            <button type="button" disabled={ocupado} onclick={publicar} class="px-2.5 py-1 rounded-md bg-emerald-600 text-white font-semibold hover:bg-emerald-700 disabled:opacity-50">Confirmar</button>
            <button type="button" onclick={() => (confirmar = false)} class="px-2.5 py-1 rounded-md bg-gray-200 text-gray-700 hover:bg-gray-300">Cancelar</button>
          {:else}
            <button type="button" disabled={ocupado || !pode} onclick={() => (confirmar = true)} class="px-2.5 py-1 rounded-md bg-emerald-600 text-white font-semibold hover:bg-emerald-700 disabled:opacity-50 disabled:cursor-not-allowed">Publicar no Mural</button>
          {/if}
        </div>
      {/if}
    </div>
  {/if}
</div>
