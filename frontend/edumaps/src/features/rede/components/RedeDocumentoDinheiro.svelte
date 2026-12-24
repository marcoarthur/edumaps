<!-- src/features/rede/components/RedeDocumentoDinheiro.svelte -->
<script>
  import { untrack } from "svelte";
  // #763 (DE-06): "O dinheiro da educação" no documento da rede para o
  // conselho. Monta-se dos MESMOS endpoints das telas da rede (o dinheiro da
  // rede, a execução e os mínimos, a situação no FNDE), então os números são
  // os mesmos por construção. Cada bloco carrega à parte: um erro não derruba
  // o documento nem os outros blocos.
  import { getRedeDinheiro, getRedeExecucao, getRedePddeAdimplencia } from "../api/redeApi.js";
  import { fmtMoeda } from "@/features/gestor/constants/planos.js";
  import { lacunas, TEXTO_LACUNA } from "@/shared/utils/lacunaPrograma.js";
  import { textoPendencia, textoRetido, textoValorEscola } from "@/shared/utils/pendenciaFnde.js";
  import PddeRetido from "@/shared/components/PddeRetido.svelte";   // #788
  import ExecucaoEducacaoTabela from "./ExecucaoEducacaoTabela.svelte";
  import MinimosLegais from "./MinimosLegais.svelte";
  import { anosDinheiro, anoRepasse, coberturaRepasse } from "../utils/anosDinheiro.js";

  // #1056 (AR-03): a página recebe os anos que este bloco mostra
  // #1060 (SV-02): com o ano de referência, cada bloco usa esse ano quando
  // há dado dele; senão, o último, como antes
  let { onAnos = null, ano = null } = $props();

  // quantas escolas com pendência entram na folha; as demais, só contadas
  const MAX_PENDENTES = 20;

  let dinheiro = $state(null);
  let execucao = $state(null);
  let fnde = $state(null);
  let falhou = $state({ dinheiro: false, execucao: false, fnde: false });

  const TH = "text-left font-semibold border-b border-gray-300 px-2 py-1";
  const TD = "border-b border-gray-100 px-2 py-1 align-top";

  // o último ano com repasse de cada rede, com o rótulo e a lacuna (#744, #749)
  const ultimoAno = (t) => {
    const a = anoRepasse(t, ano);
    const lac = lacunas(t.lacunas);
    return { ano: a, ate: coberturaRepasse(t, a), linhas: t.linhas.filter((l) => l.ano === a), lacuna: (p) => lac(a, p) };
  };
  const periodo = (x) => (x.fechado ? `exercício ${x.exercicio}, fechado` : `${x.exercicio}, até o ${x.bimestre}º bimestre`);
  let pendentes = $derived((fnde?.escolas ?? []).filter((e) => e.pendencia_atual));
  let municipais = $derived((dinheiro?.vinculos ?? []).filter((v) => v.tp_dependencia === 3));

  async function bloco(nome, f) {
    try {
      return await f();
    } catch {
      falhou = { ...falhou, [nome]: true };
      return null;
    }
  }

  // o PDDE: o último exercício traz os anos com dado; se o de referência é
  // um deles, pede esse
  async function pddeDoAno(a) {
    const ultimo = await getRedePddeAdimplencia();
    return a && a !== ultimo?.ano && (ultimo?.anos ?? []).includes(a) ? getRedePddeAdimplencia(a) : ultimo;
  }

  let carregadoDinheiro = false;
  async function carregar(a) {
    falhou = { ...falhou, execucao: false, fnde: false };
    const [d, e, f] = await Promise.all([
      carregadoDinheiro ? dinheiro : bloco("dinheiro", () => getRedeDinheiro()),
      bloco("execucao", () => getRedeExecucao(a ?? undefined)),
      bloco("fnde", () => pddeDoAno(a)),
    ]);
    if (a !== ano) return;   // outro ano já foi pedido
    carregadoDinheiro = true;
    [dinheiro, execucao, fnde] = [d, e, f];
    onAnos?.(anosDinheiro(d, e, f, a));
  }
  // só o ano é dependência: a carga lê e grava o estado fora do rastreio
  $effect(() => {
    const a = ano;
    untrack(() => carregar(a));
  });
</script>

<section aria-labelledby="doc-dinheiro" class="space-y-4" data-testid="doc-dinheiro">
  <h2 id="doc-dinheiro" class="text-base font-semibold">O dinheiro da educação</h2>

  <!-- 1. os repasses federais -->
  <div class="space-y-1 print:break-inside-avoid">
    <h3 class="text-sm font-semibold">Repasses federais por programa</h3>
    {#if falhou.dinheiro}
      <p class="text-gray-600" role="alert">Não foi possível carregar os repasses da rede.</p>
    {:else if !dinheiro}
      <p class="text-gray-500">Carregando os repasses…</p>
    {:else}
      {#each dinheiro.totais as t (`${t.tp_dependencia}-${t.co_municipio}`)}
        {@const u = ultimoAno(t)}
        <p class="text-xs font-medium text-gray-700">{t.municipio ?? t.co_municipio} — rede {t.dependencia}{u.ano ? ` (${u.ano}${u.ate ? `, ${u.ate}` : ""})` : ""}</p>
        {#if !u.ano}
          <p class="text-gray-600">Sem repasse carregado para esta rede.</p>
        {:else}
          <table class="w-full border-collapse text-xs" aria-label={`Repasses de ${u.ano}: rede ${t.dependencia} de ${t.municipio ?? t.co_municipio}`}>
            <thead><tr><th class={TH} scope="col">Programa</th><th class={`${TH} text-right`} scope="col">Valor</th></tr></thead>
            <tbody>
              {#each u.linhas as l (l.programa)}
                <tr>
                  <td class={TD}>{l.rotulo ?? l.programa}{#if l.acao}<span class="text-gray-500">{" · ação "}{l.acao}</span>{/if}</td>
                  <td class={`${TD} text-right tabular-nums`}>{#if u.lacuna(l.programa)}<span title={TEXTO_LACUNA}>⚠️ sem registro</span>{:else}{fmtMoeda(l.valor)}{/if}</td>
                </tr>
              {/each}
            </tbody>
          </table>
        {/if}
        <p class="text-[11px] text-gray-500">{t.nota}</p>
      {/each}
    {/if}
  </div>

  <!-- 2. a execução e 3. os mínimos -->
  <div class="space-y-2">
    <h3 class="text-sm font-semibold">A execução orçamentária e os mínimos legais</h3>
    {#if falhou.execucao}
      <p class="text-gray-600" role="alert">Não foi possível carregar a execução orçamentária.</p>
    {:else if !execucao}
      <p class="text-gray-500">Carregando a execução…</p>
    {:else}
      {#each execucao.execucao as e (e.ente)}
        {@const x = e.execucao}
        <div class="space-y-1 print:break-inside-avoid">
          <p class="text-xs font-medium text-gray-700">{e.nome}{x ? ` — ${periodo(x)}` : ""}</p>
          {#if x}
            <ExecucaoEducacaoTabela {x} nome={e.nome} />
          {:else}
            <p class="text-gray-600">Sem a execução deste ente carregada.</p>
          {/if}
          {#if e.minimos}
            <MinimosLegais m={e.minimos} nome={e.nome} />
          {:else}
            <p class="text-gray-600">Os mínimos legais (MDE, Fundeb 70%, VAAT) deste ente não estão carregados.</p>
          {/if}
        </div>
      {/each}
      <p class="text-[11px] text-gray-500">
        {execucao.execucao.find((e) => e.execucao)?.execucao.aviso ?? "É a execução declarada ao Tesouro Nacional (SICONFI), não a auditoria."}
      </p>
    {/if}
  </div>

  <!-- 4. as escolas com pendência no FNDE (#762: UEx × EEx) -->
  <div class="space-y-1 print:break-inside-avoid">
    <h3 class="text-sm font-semibold">As escolas no FNDE (PDDE){fnde ? ` — exercício ${fnde.ano}` : ""}</h3>
    {#if falhou.fnde}
      <p class="text-gray-600" role="alert">Não foi possível carregar a situação das escolas no FNDE.</p>
    {:else if !fnde}
      <p class="text-gray-500">Carregando a situação no FNDE…</p>
    {:else}
      {#if fnde.com_pendencia_eex}
        <p class="font-semibold text-red-800" data-testid="doc-alerta-eex">
          {fnde.com_pendencia_eex} escola(s) com pendência da EEx/EM (a prefeitura ou secretaria){#if (fnde.exercicios_pendencia_eex ?? []).length}{" "}no exercício {fnde.exercicios_pendencia_eex.join(", ")}{/if}: a prestação de contas é da rede.
          {#if textoRetido(fnde.retido)}<span class="block" data-testid="doc-alerta-eex-valor">{textoRetido(fnde.retido)}</span>{/if}
        </p>
      {/if}
      <p>
        {fnde.inadimplentes} inadimplente(s), {fnde.suspensas} com pagamento suspenso e {fnde.com_pendencia} com pendência
        ({fnde.com_pendencia_uex ?? 0} da escola, a UEx; {fnde.com_pendencia_eex ?? 0} da rede, a EEx/EM), de {fnde.n_escolas} escolas
        ({fnde.sem_dado} sem dado do FNDE).
      </p>
      <PddeRetido retido={fnde.retido} />
      {#if pendentes.length}
        <table class="w-full border-collapse text-xs" aria-label="Escolas com pendência no FNDE">
          <thead><tr><th class={TH} scope="col">Escola</th><th class={TH} scope="col">Pendência</th></tr></thead>
          <tbody>
            {#each pendentes.slice(0, MAX_PENDENTES) as e (e.cod_inep)}
              <tr><td class={TD}>{e.nome}<span class="block text-gray-500">INEP {e.cod_inep}</span></td><td class={TD}>{textoPendencia(e)}{#if textoValorEscola(e)}<span class="block text-gray-500">{textoValorEscola(e)}</span>{/if}</td></tr>
            {/each}
          </tbody>
        </table>
        {#if pendentes.length > MAX_PENDENTES}
          <p class="text-[11px] text-gray-500">E mais {pendentes.length - MAX_PENDENTES} escola(s) com pendência: a lista completa está em "O dinheiro da rede".</p>
        {/if}
      {/if}
      <p class="text-[11px] text-gray-500">Fonte: PDDE Info (FNDE). O EduMaps não envia nada ao FNDE.</p>
    {/if}
  </div>

  {#if municipais.length}
    <p class="text-xs">
      {#each municipais as v (v.co_municipio)}
        A página pública do dinheiro da educação de {v.municipio}:
        <a class="text-blue-700 underline" href={`/municipio/dinheiro?codigo_ibge=${v.co_municipio}`}>{`/municipio/dinheiro?codigo_ibge=${v.co_municipio}`}</a>
        <span class="hidden print:inline"> (no site do EduMaps)</span><br />
      {/each}
    </p>
  {/if}
</section>
