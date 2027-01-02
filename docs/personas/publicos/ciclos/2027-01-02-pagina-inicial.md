# Ciclo 2027-01-02 (tarde, 2): a página inicial acha a escola pelo nome

- **Período:** 2027-01-02 (modo autônomo, merge com o CI verde).
- **História:** PR #1184 (issue #1183).
- **Engenharia:** nota técnica 407.
- **Rodada de personas:** HI (`avaliacoes/2027-01-02-rodada-hi.md`).
- **Ambiente:** só no Docker local; o LXC volta por volta de 2027-01-06.

## Resumo

- **"Como está esta escola?"** A família digita o nome na página inicial e abre o painel público da escola.
- **"Ainda não tenho conta."** A diretora vê que cria a conta na hora; a secretaria, quem abre a conta da rede e o que já vê sem ela.
- **"Onde atuar?"** O terceiro setor ganha o mapa da UF na entrada.
- **"Como se usa?"** 37 das 58 funcionalidades têm vídeo.

## P1 — Gestor escolar

**Veredito:** mantido. **Impacto médio.** A família que a escola atende chega ao painel da escola em um passo, e a diretora sem conta vê o caminho.

## P2 — Secretaria municipal

**Veredito:** mantido. **Impacto baixo.** A página diz como ter a conta da rede e leva à rede do município sem conta. Falta o canal para pedir a conta (decisão do developer).

## P3 — Rede privada

**Veredito:** mantido. **Impacto baixo.** A escola particular também se acha pelo nome na página inicial.

## P4 — Academia

**Sem impacto.** A entrada de dados já respondia.

## P5 — Órgãos de controle

**Sem impacto.** "Fiscalizar" já respondia.

## P6 — Terceiro setor

**Veredito:** mantido. **Impacto médio.** A entrada passa a nomear o terceiro setor e a perguntar onde atuar, com o mapa da UF.
