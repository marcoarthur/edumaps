# Ciclo 2026-11-29: a folha por aluno da rede no painel

- **Período:** 2026-11-29.
- **Histórias:** #659 (PR #662), achado QG-10 da
  [11ª avaliação da P5](../avaliacoes/2026-11-29-p5-papel-de-trabalho-mt.md);
  #661 (o CI do main, colisão de código de teste).
- **Engenharia:** nota técnica 305.

## Resumo

- **O mesmo número nas duas telas:** o painel da rede ganhou o cartão
  "Folha por aluno da rede", com a estimada, a declarada, a frase da
  diferença para a conta entre as escolas e o link para a comparação com a
  rede destacada.

## P1 — Gestor escolar (diretora de escola municipal)

**Veredito:** adotaria (mantido). **Sem impacto relevante.**

## P2 — Secretaria municipal (secretário de educação)

**Veredito:** adotaria, em piloto numa rede (mantido). **Impacto alto:** o
painel da própria rede mostra o número que a comparação usa, e um link
abre a rede ao lado das outras da UF.

## P3 — Rede privada (mantenedor)

**Veredito:** adotaria (mantido). **Sem impacto relevante.**

## P4 — Academia (pesquisadora)

**Veredito:** adotaria (mantido). **Impacto baixo:** as duas contas de
folha por aluno ditas e separadas.

## P5 — Órgãos de controle e conselhos

**Veredito:** adotaria em piloto (mantido; orienta produto). **Resolvido:**
QG-10. A trilha do quadro ao painel fecha com o mesmo número. A 12ª rodada
abriu QG-11 e QG-12, sobre o grau da estimativa.

## P6 — Terceiro setor e jornalismo de dados

**Veredito:** adotaria (mantido). **Impacto médio:** um número só por rede
na pauta, com a diferença explicada.

## O que este ciclo ensinou

- Duas contas certas com o mesmo nome, sem explicação, parecem uma conta
  errada. O mesmo número em duas telas só fica garantido com uma função
  comum e um teste de igualdade.
- O código de teste precisa ser único em todos os prefixos que o sistema
  usa como chave, e não só no código completo.
