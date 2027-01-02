# Ciclo 2027-01-02: quem mora em volta da escola

- **Período:** 2027-01-02 (modo autônomo, merge com o CI verde).
- **História:** PR #1180 (issue #1179).
- **Engenharia:** nota técnica 405.
- **Rodada de personas:** AI (`avaliacoes/2027-01-02-rodada-ai.md`).
- **Ambiente:** só no Docker local; o LXC volta por volta de 2027-01-06.

## Resumo

- **"Quem mora em volta da escola?"** A até 1 km (ou 500 m, ou 2 km), a população, a renda do responsável, o analfabetismo e o saneamento, do Censo 2022, com o aviso quando parte do entorno está sem dado.
- **"Como se usa?"** 34 das 58 funcionalidades têm vídeo.

## P1 — Gestor escolar

**Veredito:** mantido. **Impacto alto.** A seção deixa de mostrar só a população e passa a responder o que a diretora leva ao PPP e à busca ativa: a renda, quem não sabe ler e o saneamento do bairro.

## P2 — Secretaria municipal

**Veredito:** mantido. **Impacto baixo.** Não vê a seção (a área é só do gestor), mas o retrato do território que pede às escolas passa a sair do mesmo lugar para todas.

## P3 — Rede privada

**Sem impacto.** A seção é do painel do gestor da escola pública.

## P4 — Academia

**Sem impacto.** Não tem a seção.

## P5 — Órgãos de controle

**Sem impacto.** Idem.

## P6 — Terceiro setor

**Sem impacto.** A seção segue só do gestor; a leitura agregada pública fica como decisão do developer.
