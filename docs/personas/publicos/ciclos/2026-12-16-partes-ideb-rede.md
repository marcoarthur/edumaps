# Ciclo 2026-12-16 (i): as partes do IDEB da rede

- **Período:** 2026-12-16.
- **Histórias:** #928 (PR #930) e #929 (PR #931).
- **Engenharia:** nota técnica 355.
- **Rodada de personas:** a rodada CR ([`avaliacoes/2026-12-16-componentes-ideb-rede.md`](../avaliacoes/2026-12-16-componentes-ideb-rede.md)), que originou o ciclo.

## Resumo

O IDEB da rede já era o oficial do INEP em todas as telas. Agora as duas partes dele também são: a nota padronizada do SAEB e o rendimento (a aprovação). "Onde o IDEB perde" conta a história da rede, e não a da escola mediana. A comparação das redes diz se a variação do IDEB veio da nota ou da aprovação, e quantas redes subiram com a nota caindo.

## P1 — Gestor escolar (diretora de escola municipal)

**Veredito:** adotaria (mantido). **Sem impacto:** o painel da escola já decompunha o IDEB oficial da própria escola. A versão do método muda (`ideb-decomposto-v2`), sem mudar a conta da escola.

## P2 — Secretaria municipal (secretário de educação)

**Veredito:** adotaria em piloto (mantido). **Impacto alto:**
- a série de "onde o IDEB perde" é a da rede e anda junto com o IDEB oficial da comparação das redes (antes, em 13% das redes, ia para o lado oposto);
- a pergunta "subimos por ensinar mais ou por aprovar mais?" se responde na tabela, rede a rede, e na frase da UF.

## P3 — Rede privada (mantenedor)

**Veredito:** adotaria em piloto (mantido). **Sem impacto:** a rede privada não tem IDEB de rede.

## P4 — Academia (pesquisadora)

**Veredito:** adotaria (mantido; a ressalva do CR-03 foi atendida). **Impacto médio:**
- o desempenho da rede pela API traz N, o SAEB e a aprovação da mesma fonte do IDEB, e a conta fecha;
- o método versionado (`ideb-decomposto-v2`), com o histórico e a conta exata da variação.

## P5 — Órgãos de controle e conselhos

**Veredito:** adotaria em piloto (mantido). **Impacto baixo:** o conselho que lê a comparação das redes vê se a alta do IDEB do município veio da aprovação. A leitura principal dela (a folha contra o IDEB) não muda.

## P6 — Terceiro setor e jornalismo de dados

**Veredito:** adotaria (mantido). **Impacto alto:** a pauta "o IDEB subiu, mas a nota caiu" sai da tabela, com a contagem da UF e as partes no CSV (no país, 250 redes municipais nos anos finais, de 2023 a 2025).
