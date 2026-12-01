<script>
  // src/features/contexto-ideb/components/FaixaRedes.svelte
  // #695 (épico #689): um fator entre as redes do grupo. Cada rede é um ponto
  // pequeno no seu ρ (de −1 a +1); a rede escolhida é maior, escura e tem o
  // nome; a mediana é uma linha. Relação nula: ponto vazado (como no gráfico
  // de intervalos). O destaque é por tamanho e rótulo, não só pela cor.
  import { escalaIntervalo, textoRho } from "../utils/contexto.js";

  /** @type {{ fator: object, codigoIbge: string, nome?: string }} */
  let { fator, codigoIbge, nome = "" } = $props();

  const W = 360, H = 34, X0 = 8, X1 = W - 8, Y = 18;
  const X = escalaIntervalo(X0, X1);
  const COR = "#2a78d6";
  // um leve deslocamento vertical determinístico para os pontos não se esconderem
  const dy = (i) => ((i % 5) - 2) * 2;
  const outras = $derived((fator?.redes ?? []).filter((r) => r.codigo_ibge !== codigoIbge));
</script>

<svg viewBox="0 0 {W} {H}" class="w-full h-10" role="img" data-testid="faixa-{fator.id}"
  aria-label="{fator.rotulo}: {fator.n_redes} redes, mediana {textoRho(fator.mediana)}{fator.rede ? `; esta rede ${textoRho(fator.rede.rho)}` : ''}">
  {#each [-1, -0.5, 0, 0.5, 1] as t (t)}
    <line x1={X(t)} x2={X(t)} y1="6" y2={H - 4} stroke={t === 0 ? "#6b7280" : "#e5e7eb"} stroke-width={t === 0 ? 1.5 : 1} />
  {/each}
  {#if fator.mediana != null}
    <line x1={X(fator.mediana)} x2={X(fator.mediana)} y1="4" y2={H - 2} stroke="#111827" stroke-width="1" stroke-dasharray="3 2" data-testid="mediana-{fator.id}" />
  {/if}
  {#each outras as r, i (r.codigo_ibge)}
    <circle cx={X(r.rho)} cy={Y + dy(i)} r="2.5" fill={r.tipo === "nula" ? "#ffffff" : COR} stroke={COR} stroke-width="1" opacity="0.7">
      <title>{r.municipio}: ρ {textoRho(r.rho)}</title>
    </circle>
  {/each}
  {#if fator.rede}
    <circle cx={X(fator.rede.rho)} cy={Y} r="6" fill={fator.rede.tipo === "nula" ? "#ffffff" : "#111827"} stroke="#111827" stroke-width="2" data-testid="rede-{fator.id}">
      <title>{nome}: ρ {textoRho(fator.rede.rho)}</title>
    </circle>
  {/if}
</svg>
