# Ciclo 2026-12-28: os relatórios na edição mais recente do IDEB

- **Período:** 2026-12-28.
- **História:** PR #1093 (#1091, RT-01 e RT-02); eduBR v0.1.0 (marcoarthur/eduBR#182).
- **Engenharia:** nota técnica 398.
- **Rodada de personas:** a rodada RT pediu. A entrega ainda não foi avaliada, então os vereditos ficam **mantidos**.
- **Ambiente:** o LXC está fora desde 25/12. A entrega chega lá na volta.

## Resumo

- **"Qual é o IDEB do meu município e da minha escola, na última edição?"** Todos os relatórios e capítulos da EDA usam o IDEB 2025. No município, o IDEB oficial do INEP da rede aparece ao lado da média das escolas. Em Taubaté, 6,4 nos dois; antes, 6,1 de 2023.
- **"Esse IDEB da rede é de quando?"** A tabela das redes diz a edição quando não é a mais recente, por exemplo "4,6 (2011)" na rede estadual.
- **"De qual versão saiu o relatório?"** O rodapé diz o pacote que fez as contas, e a página de fontes diz qual está em uso.

## P1 — Gestor escolar (diretora de escola municipal)

**Veredito:** mantido. **Impacto alto:** a EDA que ela leva à reunião de pais passa a ter um IDEB só, o de 2025, para a escola e para o município. O cartão da escola deixa de mostrar a nota de uma etapa que ela não oferta mais.

## P2 — Secretaria municipal

**Veredito:** mantido. **Impacto alto:** a técnica lê o IDEB oficial da rede (o que ela cita) ao lado da média das escolas, cada um com o nome. Na tabela das redes, sabe de que ano é cada IDEB. A EDA pela conta da rede segue em #1092.

## P3 — Rede privada (mantenedor)

**Impacto baixo.** O mantenedor não gera relatórios do território. Na tabela das redes, o IDEB da privada vem como "média das escolas", com a edição.

## P4 — Academia (pesquisadora)

**Impacto baixo.** A pesquisadora usa a base de análise. O ganho é o rastro: a versão e o commit do eduBR em cada relatório e em `/fontes`.

## P5 — Órgãos de controle (conselheiro do CACS/CAE)

**Sem impacto.** O controle não usa os relatórios do território.

## P6 — Terceiro setor (fundação)

**Sem impacto.** A fundação usa as páginas públicas, e os relatórios exigem a conta do gestor.
