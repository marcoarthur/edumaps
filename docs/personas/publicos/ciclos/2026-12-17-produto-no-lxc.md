# Ciclo 2026-12-17: o produto no LXC e as telas que não abriam

- **Período:** 2026-12-16 e 17.
- **Histórias:**

  | PR | Issue(s) |
  |---|---|
  | #950 | #947 |
  | #951 | #948 |
  | #952 | #949 |
  | #964 | #963 (adendo) |

- **Engenharia:** nota técnica 358.
- **Rodadas de personas:**
  - **A rodada LX** ([`avaliacoes/2026-12-17-produto-no-lxc.md`](../avaliacoes/2026-12-17-produto-no-lxc.md)): viu o produto no LXC, com o volume real, e originou o ciclo.
  - **A rodada MP** ([`avaliacoes/2026-12-17-mural-publico.md`](../avaliacoes/2026-12-17-mural-publico.md)): avaliou a proposta do Mural Público e virou o épico #962, depois das decisões do developer.

## Resumo

Com a base inteira, várias telas públicas passavam de 3 minutos: as fontes, a comparação das redes da UF, o dicionário e o CSV da folha da base de análise. O PDDE retido passava de 1 minuto. Agora abrem em poucos segundos. Quando uma consulta passa do limite, o produto interrompe e avisa, em vez de travar as outras telas.

## P1 — Gestor escolar (diretora de escola municipal)

**Veredito:** adotaria (mantido). **Impacto baixo:** a página da cidade e as fontes abrem.

O Mural (#962) é dela, mas está só planejado.

## P2 — Secretaria municipal (secretário de educação)

**Veredito:** adotaria em piloto (mantido). **Impacto alto:**
- a comparação das redes da UF, que o secretário usa para se situar, passou de mais de 5 minutos para 8 s;
- o PDDE retido das prefeituras da UF, de 62 s para 4 s.

A rede vai ver e suspender o Mural das escolas (decisão do developer, #961).

## P3 — Rede privada (mantenedor)

**Veredito:** adotaria em piloto (mantido). **Sem impacto:** as telas corrigidas são das redes públicas e da folha municipal.

## P4 — Academia (pesquisadora)

**Veredito:** adotaria (mantido). **Impacto alto:**
- o dicionário e o CSV da folha da base de análise passaram de mais de 3 minutos para 5 s;
- `/fontes`, onde se citam as versões, passou para 12 s.

Adendo (#963): a base por escola com a remuneração também abre, em 5 s para MT e 8 s para SP, quando passava de 17 min.

## P5 — Órgãos de controle e conselhos

**Veredito:** adotaria em piloto (mantido). **Impacto médio:**
- o PDDE retido da UF (as prefeituras com a pendência que segura o dinheiro das escolas) abre em segundos;
- as fontes abrem.

O Mural traz a transparência da escola com o denominador público (#954).

## P6 — Terceiro setor e jornalismo de dados

**Veredito:** adotaria (mantido). **Impacto médio:** a comparação das redes e o CSV da folha, insumos da pauta, abrem. O Mural, sem exportação na v1, serve pouco à pauta.
