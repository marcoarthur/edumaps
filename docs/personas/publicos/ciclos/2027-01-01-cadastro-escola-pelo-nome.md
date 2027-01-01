# Ciclo 2027-01-01 (noite): o cadastro da diretora procura a escola pelo nome

- **Período:** 2027-01-01 (modo autônomo, merge com o CI verde).
- **História:** PR #1178 (issue #1177).
- **Engenharia:** nota técnica 404.
- **Rodada de personas:** CG (`avaliacoes/2027-01-01-rodada-cg.md`).
- **Ambiente:** só no Docker local; o LXC volta por volta de 2027-01-06.

## Resumo

- **"Qual é a minha escola?"** A diretora procura pelo nome, vê o município, a UF e a rede, e confirma a escola antes de cadastrar, sem precisar do código INEP.
- **"E depois do cadastro?"** A tela diz que a secretaria confirma a conta quando a rede usa o EduMaps, e o que fica fechado até lá.
- **"Como se usa?"** 33 das 58 funcionalidades têm vídeo.

## P1 — Gestor escolar

**Veredito:** mantido. **Impacto alto.** A primeira tela deixa de exigir um número que a diretora não sabe, e a conta não nasce mais na escola errada por um INEP trocado.

## P2 — Secretaria municipal

**Veredito:** mantido. **Impacto médio.** A diretora chega sabendo que a secretaria confirma a conta, e cai a recusa mais comum: a conta na escola errada.

## P3 — Rede privada

**Sem impacto.** A conta de gestão é da escola pública.

## P4 — Academia

**Sem impacto.** Não tem conta de escola.

## P5 — Órgãos de controle

**Sem impacto.** Idem.

## P6 — Terceiro setor

**Sem impacto.** Idem.
