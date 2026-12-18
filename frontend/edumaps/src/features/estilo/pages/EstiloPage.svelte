<script>
  // src/features/estilo/pages/EstiloPage.svelte
  //
  // O guia visual da base (#1008): as seis cores, a escala de tipo e os
  // componentes montados num painel de exemplo, para validar a direção antes
  // de refazer as páginas (#1010 a #1014). Fora do menu; os dados são
  // ilustrativos. Ver docs/design/2026-12-18-revisao-ux-por-publico.md.
  import { Secao, Resposta, ComoLer, Aviso, IndiceSecoes } from "@/shared/ui";

  const CORES = [
    ["Tinta", "tinta", "#1B2A41", "texto e títulos"],
    ["Papel", "papel", "#F6F7F9", "fundo"],
    ["Régua", "regua", "#D3D9E1", "divisórias e bordas"],
    ["Azul EduMaps", "acao", "#1E40AF", "só ação e link"],
    ["Atenção", "atencao", "#B45309", "só o que pede ação"],
    ["Em dia", "emdia", "#15803D", "só o que está resolvido"],
  ];
  const TIPOS = [
    ["text-destaque", "31 px", "Título de página de entrada"],
    ["text-resposta", "25 px", "A frase-resposta"],
    ["text-secao", "20 px", "Título de seção"],
    ["text-base", "16 px", "Texto corrido e tabelas"],
    ["text-sm", "14 px", "Notas, rótulos e o índice"],
  ];
  const SECOES = [
    { id: "matriculas", rotulo: "Matrículas" },
    { id: "docentes", rotulo: "Docentes" },
    { id: "infraestrutura", rotulo: "Infraestrutura" },
    { id: "parecidas", rotulo: "Escolas parecidas" },
    { id: "base", rotulo: "A base visual" },
  ];
  const MATRICULAS = [["2023", 426, "—"], ["2024", 415, "−2,6%"], ["2025", 409, "−1,4%"]];
</script>

<div class="mx-auto max-w-5xl px-4 pb-16" data-testid="estilo">
  <header class="pt-8">
    <p class="text-sm text-gray-600">Guia visual, exemplo com dados ilustrativos</p>
    <h1 class="mt-1 text-pagina font-semibold">Escola Municipal Ipê Amarelo</h1>
    <p class="mt-1 text-gray-700">Vila Esperança (ZZ), rede municipal, Censo 2025</p>
  </header>

  <Resposta
    frase="A escola tem 2 coisas para resolver:"
    itens={[
      { texto: "uma foto do Mural está fora do ar por um pedido de retirada", acao: { rotulo: "Revisar a foto", href: "#base" } },
      { texto: "a secretaria ainda não confirmou a conta da escola", acao: { rotulo: "Como pedir", href: "#base" } },
      { texto: "o plano de gestão 2025 está vigente, com uma meta medida", nivel: "emdia" },
    ]}
  />

  <IndiceSecoes secoes={SECOES} />

  <Secao id="matriculas" titulo="Matrículas" resumo="409 alunos em 2025; caiu 4% em 3 anos.">
    {#snippet acoes()}<a class="text-acao underline underline-offset-2 hover:no-underline" href="#matriculas">Baixar CSV</a>{/snippet}
    <p class="max-w-prose">A escola tem <strong>409 alunos</strong> em 2025. Caiu 4% em três anos; a rede municipal caiu 2% no mesmo período.</p>
    <table class="mt-3 w-full max-w-md text-left">
      <thead class="border-b border-regua text-sm text-gray-600">
        <tr><th class="py-1.5 font-normal">Ano</th><th class="py-1.5 text-right font-normal">Alunos</th><th class="py-1.5 text-right font-normal">Variação</th></tr>
      </thead>
      <tbody>
        {#each MATRICULAS as [ano, n, v] (ano)}
          <tr class="border-b border-regua/60"><td class="py-1.5">{ano}</td><td class="py-1.5 text-right">{n}</td><td class="py-1.5 text-right">{v}</td></tr>
        {/each}
      </tbody>
    </table>
    <ComoLer>
      <p>As matrículas são as do Censo Escolar de cada ano, contadas na data de referência do Censo (a última quarta-feira de maio). A variação compara com o ano anterior.</p>
    </ComoLer>
  </Secao>

  <Secao id="docentes" titulo="Docentes" resumo="18 docentes; 61% com formação na área em que dão aula." recolhivel aberta={false}>
    <p class="max-w-prose">Conteúdo da seção, aberto sob demanda.</p>
  </Secao>

  <Secao id="infraestrutura" titulo="Infraestrutura" resumo="Tem 10 dos 11 itens; falta laboratório de ciências." recolhivel aberta={false}>
    <p class="max-w-prose">Conteúdo da seção, aberto sob demanda.</p>
  </Secao>

  <Secao id="parecidas" titulo="Escolas parecidas" resumo="4 escolas do município com o mesmo perfil de oferta e de alunos." recolhivel aberta={false}>
    <p class="max-w-prose">Conteúdo da seção, aberto sob demanda.</p>
  </Secao>

  <Secao id="base" titulo="A base visual">
    <h3 class="font-semibold">As seis cores</h3>
    <ul class="mt-2 grid gap-3 sm:grid-cols-3">
      {#each CORES as [nome, token, hex, papel] (token)}
        <li class="flex items-center gap-3">
          <span class="h-10 w-10 shrink-0 rounded border border-regua" style="background:{hex}"></span>
          <span><span class="font-semibold">{nome}</span> <span class="text-sm text-gray-600">{hex}</span><br /><span class="text-sm">{papel}</span></span>
        </li>
      {/each}
    </ul>

    <h3 class="mt-6 font-semibold">A escala de tipo</h3>
    <ul class="mt-2 space-y-2">
      {#each TIPOS as [classe, px, uso] (classe)}
        <li class="flex flex-wrap items-baseline gap-x-4"><span class="w-14 text-sm text-gray-600">{px}</span><span class="{classe}">{uso}</span></li>
      {/each}
    </ul>
    <p class="mt-3 max-w-prose">Os números de tabela são tabulares: 1.111 e 8.888 ocupam a mesma largura. A fonte distingue 1, l e I, e 0 e O: INEP 51040140.</p>

    <h3 class="mt-6 font-semibold">Os avisos</h3>
    <Aviso nivel="acao">A secretaria ainda não confirmou esta conta. Até a confirmação, o IDEB esperado e os apontes do assessor não aparecem. <a class="text-acao underline" href="#base">Como pedir</a></Aviso>
    <Aviso>Dados do Censo Escolar 2025 (INEP).</Aviso>
    <ComoLer titulo="Quando usar cada nível">
      <p>Ação: só o que pede uma providência de quem lê. Nota: uma ressalva do dado. Como ler: a explicação do número, junto dele.</p>
    </ComoLer>
  </Secao>
</div>
