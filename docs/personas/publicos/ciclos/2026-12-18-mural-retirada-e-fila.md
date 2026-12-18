# Ciclo 2026-12-18: a retirada de imagem no piloto e a fila da rede

- **Período:** 2026-12-18.
- **Histórias:**

  | PR | Issue |
  |---|---|
  | #987 | #984 (a revisão vale, e o aviso no painel) |
  | #988 | #985 (o quadro da rede abre pela fila das fotos) |

- **Engenharia:** nota técnica 362.
- **Rodada de personas:** a rodada PE ([`avaliacoes/2026-12-17-mural-personalizacao-entregue.md`](../avaliacoes/2026-12-17-mural-personalizacao-entregue.md)) originou as duas issues. A decisão do developer vale: a imagem revisada e mantida fica no ar nos pedidos seguintes, e a rede segue podendo retirar.

## Resumo

- **A retirada deixa de ser uma porta para derrubar a mesma foto todo dia.**
  - Depois que a escola ou a secretaria revisa e mantém uma foto, um pedido novo vai para a fila das duas, e a foto segue no ar.
  - A diretora é avisada no alto do painel quando há foto fora do ar ou pedido novo.
- **A secretaria abre o quadro e vê primeiro o que pede decisão:** as fotos fora do ar ou com pedido, de todas as escolas. As outras fotos ficam por escola, sob demanda.
- **O quadro não fica lento quando a rede cresce:** são 3 consultas, em vez de uma por imagem.

## P1 — Gestor escolar (diretora de escola municipal)

**Veredito:** adotaria (mantido). **Impacto médio.**
- **PE-01, atendido:** a foto da fachada que ela revisou não cai de novo no dia seguinte. O pedido novo aparece com o motivo, e ela mantém ou apaga.
- **PE-02, atendido:** o cartão do Mural, no alto do painel, avisa a foto fora do ar e o pedido novo, com o atalho até a foto.

## P2 — Secretaria municipal (secretário de educação)

**Veredito:** adotaria em piloto (mantido). **Impacto médio.**
- **PE-03, atendido:** o quadro abre pela fila, com o nome da escola e o pedido mais antigo no alto. As fotos de cada escola só carregam quando a técnica abre a escola.
- **Escala:** medido com 1.300 imagens, o quadro passa de 1.301 consultas (286 ms) para 3 (21 ms).
- **O controle segue com a rede:** ela mantém a foto revisada ou a retira. O que ela retira, só ela repõe.

## P3 — Rede privada (mantenedor)

**Sem impacto.** O Mural é da escola pública.

## P4 — Academia (pesquisadora)

**Sem impacto.** A retirada de imagem não vira dado de pesquisa.

## P5 — Órgãos de controle e conselhos

**Veredito:** adotaria com ressalva (mantido). **Impacto baixo.** O pedido de retirada fica registrado com a decisão (repor, manter ou apagar) e com quem revisou. A trilha é da escola e da rede; ainda não aparece ao público.

## P6 — Terceiro setor e jornalismo de dados

**Sem impacto.** Quem pede a retirada lê que a escola já revisou a foto e que o pedido foi para a escola e para a secretaria. Nada muda no que o público consulta.
