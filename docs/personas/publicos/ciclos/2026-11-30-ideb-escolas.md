# Ciclo 2026-11-30: de quantas escolas vem o IDEB

- **Período:** 2026-11-30.
- **Histórias:** #683 (PR #685), achado QG-21 da
  [19ª avaliação da P5](../avaliacoes/2026-11-30-p5-entrega-persistente-mt.md).
- **Engenharia:** nota técnica 316.

## Resumo

- **O IDEB de cada rede diz de quantas escolas vem,** no quadro, na tabela
  e no CSV. Quando vem de uma escola só, a rede leva o aviso de que a nota
  varia muito entre edições, e uma frase no topo conta as marcadas nessa
  situação (em MT, 3 das 5 nos anos iniciais).

## P1 — Gestor escolar (diretora de escola municipal)

**Veredito:** adotaria (mantido). **Sem impacto relevante.**

## P2 — Secretaria municipal (secretário de educação)

**Veredito:** adotaria, em piloto numa rede (mantido). **Impacto médio:** o
secretário de uma rede pequena vê que o IDEB da rede é o de uma escola, e
pode explicar isso ao conselho.

## P3 — Rede privada (mantenedor)

**Veredito:** adotaria (mantido). **Sem impacto relevante.**

## P4 — Academia (pesquisadora)

**Veredito:** adotaria (mantido). **Impacto médio:** o número de escolas no
CSV permite ponderar ou filtrar as redes de uma escola.

## P5 — Órgãos de controle e conselhos

**Veredito:** adotaria em piloto (mantido; orienta produto).
**Resolvido:** QG-21. O auditor sabe que o núcleo depende do IDEB de uma
escola. Fica QG-22 (#684), se a entrega menor se repete nas edições.

## P6 — Terceiro setor e jornalismo de dados

**Veredito:** adotaria (mantido). **Impacto médio:** evita a matéria que
chama de "pior rede" o resultado de uma escola só.

## O que este ciclo ensinou

- A cobertura que já se mostrava para o INSE valia também para o IDEB. Um
  número que a API já devolvia ficou fora da tela por oito ciclos.
