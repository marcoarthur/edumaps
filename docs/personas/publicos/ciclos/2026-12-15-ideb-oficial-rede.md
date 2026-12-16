# Ciclo 2026-12-15 (ix): o IDEB oficial da rede

- **Período:** 2026-12-15 e 16 (modo autônomo da noite).
- **Histórias:** #915 (PR #917), #916 (PR #918), #920 (PR #922), #919 (PR #923), #921 (PR #924) e #925 (PR #926).
- **Engenharia:** nota técnica 354.
- **Rodadas de personas:**
  - a rodada IB ([`avaliacoes/2026-12-15-ideb-2025-na-tela.md`](../avaliacoes/2026-12-15-ideb-2025-na-tela.md)), que originou o ciclo;
  - a rodada IO ([`avaliacoes/2026-12-15-ideb-oficial-outras-telas.md`](../avaliacoes/2026-12-15-ideb-oficial-outras-telas.md)), no meio dele.

## Resumo

O "IDEB da rede" passa a ser o que o INEP divulga para a rede no município, e não a média das escolas, em todas as telas que o mostram:
- a comparação das redes, agora com a variação desde 2023;
- o mapa da UF, inclusive o IDEB contra o INSE;
- a página da rede do município, o resumo das redes e o relatório "redes no território";
- o "IDEB do município" da API.

Onde o INEP não divulga a rede, a média das escolas aparece marcada.

## P1 — Gestor escolar (diretora de escola municipal)

**Veredito:** adotaria (mantido). **Impacto baixo:** a página da rede do município mostra o IDEB oficial da rede ao lado da escola. O IDEB da própria escola já era o oficial.

## P2 — Secretaria municipal (secretário de educação)

**Veredito:** adotaria em piloto (mantido; a condição do IB-01 foi atendida). **Impacto alto:** o número da rede bate com o do INEP na comparação, no mapa e na página da rede. A variação desde 2023 diz se a rede melhorou, e o IDEB contra o INSE usa o número oficial.

## P3 — Rede privada (mantenedor)

**Veredito:** adotaria em piloto (mantido). **Sem impacto:** a rede privada não tem IDEB de rede.

## P4 — Academia (pesquisadora)

**Veredito:** adotaria (mantido; a condição do IO-02 foi atendida). **Impacto médio:**
- a série oficial 2005–2025 por município e rede, com a carga registrada;
- o "IDEB do município" da API, que antes era o máximo entre as escolas;
- o método do IDEB contra o INSE versionado (`ideb-inse-uf-v2`).

## P5 — Órgãos de controle e conselhos

**Veredito:** adotaria em piloto (mantido). **Impacto médio:** a folha contra o IDEB, na comparação das redes, passa a usar o IDEB oficial da rede.

## P6 — Terceiro setor e jornalismo de dados

**Veredito:** adotaria (mantido; a condição do IB-01 foi atendida). **Impacto alto:**
- a pauta "quais redes mais melhoraram" sai com o número do INEP, ordenável na tabela e com a frase da UF;
- o IDEB da rede estadual e da federal no município é o oficial.
