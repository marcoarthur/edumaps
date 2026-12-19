# Ciclo 2026-12-19: a revisão de UX por público

- **Período:** 2026-12-18 a 2026-12-19.
- **Histórias:**

  | PR | Issue |
  |---|---|
  | #1016 | #1008 (a base visual) |
  | #1017 | #1009 (sem transbordo no celular) |
  | #1018 | #1010 (o painel do gestor) |
  | #1019 | #1011 (o painel da rede) |
  | #1020 | #1012 (o painel público da escola) |
  | #1021 | #1013 (comparar redes e `/fontes`) |
  | #1022 | #1014 (a página inicial e o menu) |
  | #1023 | #1015 (a auditoria de telas) |

- **Engenharia:** nota técnica 369.
- **Rodada de personas:** nenhuma avaliou as páginas novas. O ciclo nasceu
  de um pedido do developer (usuários não acham a informação), não de uma
  rodada. Os vereditos ficam **mantidos** até a próxima rodada.

## Resumo

- **Cada página principal abre com a resposta.** Uma frase no alto diz o que
  pede atenção, com o link para resolver. O resto fica em seções recolhidas,
  com o resumo numa linha.
- **Páginas muito menores.** O painel do gestor foi de 8,3 para 1,8 telas
  no celular; o `/fontes`, de 272 para 4,5; comparar redes, de 44 para 6.
- **Ver e editar separados.** O Mural do gestor e as listas da rede (escolas,
  Mural, formações) ganharam página própria.
- **A página inicial pergunta quem é o visitante** e leva cada público à
  página dele.
- **O teto não deixa a página voltar a crescer:** uma auditoria versionada
  falha quando uma página passa do número de telas dela.

## P1 — Gestor escolar (diretora de escola municipal)

**Veredito:** adotaria (mantido). **Impacto alto.** O painel abre com "o que
falta fazer" (o plano, o Mural, o Censo) e cabe em menos de duas telas no
celular. A edição do Mural deixou de empurrar o painel para baixo. O painel
público da escola, que ela também mostra à comunidade, cabe em 4 telas no
celular, contra 9.

## P2 — Secretaria municipal (secretário de educação)

**Veredito:** adotaria em piloto (mantido). **Impacto alto.** O painel da
rede diz quantas escolas estão sem plano, com ações atrasadas, com conta a
confirmar e com fila no Mural, e cada item leva à lista filtrada. As três
listas de trabalho saíram para páginas próprias. Comparar redes mostra 20
linhas e abre as leituras da rede na própria linha.

## P3 — Rede privada (mantenedor)

**Sem veredito novo.** **Impacto baixo.** O painel público da escola e a
página inicial ficaram mais curtos; o mercado da escola não mudou.

## P4 — Academia (pesquisadora)

**Sem veredito novo.** **Impacto médio.** O `/fontes` ganhou busca e as
fontes em linhas recolhidas: a fonte e o método de um número se acham em
segundos, em vez de rolar 150 telas. A base de análise não mudou.

## P5 — Órgãos de controle e conselhos

**Veredito:** adotaria com ressalva (mantido). **Impacto médio.** Comparar
redes e o `/fontes` ficaram legíveis no celular. A auditoria achou duas
páginas de dinheiro que não abrem no LXC (#1024, #1025) e o piso que diz
"sem folha" (#1026); elas são do interesse direto deste público e estão
abertas.

## P6 — Terceiro setor e jornalismo de dados

**Sem veredito novo.** **Impacto médio.** A página inicial leva o visitante
sem conta ao que ele procura (a escola, o município, a comparação, as
fontes), e o painel público da escola cabe em 3 telas no desktop.
