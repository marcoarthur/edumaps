# Ciclo 2026-12-28: os relatórios do território pela conta da rede

- **Período:** 2026-12-28.
- **História:** PR #1094 (#1092, RT-03).
- **Engenharia:** nota técnica 399.
- **Rodada de personas:** a rodada RT pediu. A entrega ainda não foi avaliada, então os vereditos ficam **mantidos**.
- **Ambiente:** o LXC está fora desde 25/12. A entrega chega lá na volta.

## Resumo

- **"Posso gerar a EDA do município sem pedir à diretora?"** Pode: a conta da rede gera a EDA e os relatórios por tema, com o município da rede já escolhido, e salva os seus.
- **"O relatório da minha escola é mesmo o da minha escola?"** Agora é sempre: o cache não troca mais a "Minha escola" entre gestores do mesmo município.

## P1 — Gestor escolar (diretora de escola municipal)

**Veredito:** mantido. **Impacto médio:** a diretora não precisa mais gerar a EDA para a secretaria. E o capítulo "Minha escola" deixa de poder trazer a escola de outra diretora do município, que o cache servia antes.

## P2 — Secretaria municipal

**Veredito:** mantido. **Impacto alto:** a técnica gera pela própria conta a EDA do município que leva ao plano e ao conselho, sem depender de uma escola. O relatório sai sem dado de escola, e os salvos ficam na conta dela.

## P3 — Rede privada (mantenedor)

**Sem impacto.** O mantenedor não tem conta de rede pública nem gera relatórios do território.

## P4 — Academia (pesquisadora)

**Sem impacto.** A pesquisadora usa a base de análise.

## P5 — Órgãos de controle (conselheiro do CACS/CAE)

**Impacto baixo.** O conselheiro pode receber da secretaria a EDA do município, com as fontes no rodapé. Ele mesmo não gera relatórios.

## P6 — Terceiro setor (fundação)

**Sem impacto.** Os relatórios exigem a conta do gestor ou da rede.
