# Nota técnica 375: o Indique na escola, a confiabilidade do mapa e a página do dinheiro (#1033, #1028, #1024)

Ciclo de 2026-12-21, depois da nota 374. Fecha a rodada OP com a autoavaliação
participativa (OP-07) e a completude das vias (OP-02), e tira da auditoria de
telas as três páginas pendentes. PRs #1039, #1040 e #1041, mergeados com o OK
do developer. O plano do Indique está em
[`docs/design/2026-12-21-indique-na-escola.md`](../../design/2026-12-21-indique-na-escola.md).

**Decisões do developer (21/12, Indique):**
- a estrutura citada: os nomes das 7 dimensões e dos 32 indicadores, com a citação e o link, sem reproduzir as perguntas do caderno (a reprodução pede autorização dos organizadores);
- o registro do coletivo: a escola registra a cor que o grupo decidiu; nenhuma cor é calculada;
- para a rede, o agregado e os problemas encaminhados;
- só o volume do Ensino Fundamental.

As decisões da #1028 e da #1024 foram tomadas no modo autônomo e estão comentadas nas issues e nos PRs.

## O que foi construído

- **A autoavaliação (#1033, PR #1039):**
  - a change `autoavaliacao_indique` cria três tabelas internas, sem GRANT ao leitor;
  - a escola registra, por ano, a cor de cada indicador e da dimensão, as divergências e as prioridades;
  - leva as prioridades ao plano de ação (novo ou existente) como objetivos;
  - conclui e reabre;
  - a rede vê quantas escolas concluíram e os problemas encaminhados; o agregado das cores só aparece com 5 escolas concluídas ou mais.
- **A confiabilidade do mapa (#1028, PR #1040):**
  - a busca dos equipamentos pode medir as vias em volta (perfil `malha_viaria`), só com raio de 500 m a 1 km;
  - a tela mostra as vias mapeadas por km² num raio de 500 m, com aviso abaixo de 5 km/km²;
  - as vias ficam fora do resumo e do mapa de equipamentos.
- **A página do dinheiro (#1024, PR #1041):**
  - `folha_resumo_rede` lê a `analytics.mv_folha_mes` (anos, meses, fontes e a parcela de 70% por mês) e só conta as pessoas na folha bruta;
  - `_folha_fundeb` aceita a parcela por mês já agregada;
  - a tabela do piso rola dentro da página no celular.

## Decisões de design

- **O Indique é estrutura citada, não conteúdo copiado.** A tela traz os nomes e a fonte; o grupo usa o caderno impresso. O catálogo tem versão (`indique-ef-2013`), para um volume novo não misturar anos.
- **A prioridade levada ao plano é congelada:** o texto não muda depois, só a ordem; o objetivo apagado no plano solta o vínculo.
- **A confiabilidade é uma densidade, não uma porcentagem.** Sem malha oficial de referência, "N% mapeado" seria inventado. O corte de 5 km/km² é dito como referência do EduMaps.
- **A página do dinheiro não monta o painel inteiro.** O resumo segue as chaves que a página lê e foi conferido igual ao do painel em quatro municípios do LXC.

## O que se aprendeu

- **A lentidão do LXC era o volume, não a falta de índice:** o índice por município é usado, e São Paulo tem ~880 mil linhas da folha por ano. A saída foi a MV agregada e não montar o que a página não usa.
- **Svelte 5:** `bind:group` não aceita o parâmetro de um snippet (usar `checked` e `onchange`); `bind:aberta={undefined}` num `$bindable` com padrão quebra (iniciar o mapa com `false`).
- **Três PRs juntos no ar:** o deploy é do working tree; para um PR não tirar o outro do ar, o LXC e o Docker rodaram um branch local de integração, que ficou idêntico ao `main` depois dos merges.

## Números

- **Rota do dinheiro no LXC:**

  | Município | Antes | Depois |
  |---|---|---|
  | São Paulo | 29 s | 4,1 s |
  | Fortaleza | 12 s | 3,4 s |
  | Cuiabá | 7,1 s | 2,9 s |
  | Alta Floresta | 3,3 s | 1,3 s |

- **Auditoria pública:** 38/38, sem página pendente.
  - Dinheiro: 3,6 telas no desktop e 5,6 no celular (teto 4,5 e 7).
  - Financeiro: 3,7 e 5,7 (teto 4,5 e 7).
  - Piso: 1,8 e 2,2 (teto 2,5 e 3).
- **Auditoria de conta:** 32/32. A autoavaliação ocupa 1,2 tela; a edição, 2,1; a da rede, 1.
- **Testes:**
  - `autoavaliacao.t`;
  - o subteste do resumo enxuto em `finance_fundeb.t`;
  - os casos novos de `osm_pois.t`, que só o CI roda (Minion do host);
  - vitest: 254 arquivos e 2.076 testes na rodada do Indique.

## Pendências

- **A autorização da Ação Educativa** para reproduzir as perguntas do caderno, se o developer quiser a tela com elas (indicadores@acaoeducativa.org).
- **Os outros volumes do Indique** (Educação Infantil, relações raciais).
- **Medir as vias** ainda depende de o gestor pedir; nenhuma escola tem a medida no LXC.
- **O serviço `edumaps-analytic`** aparece falho no contêiner do backend do LXC (não é o do `analytic.edumaps`); não foi mexido.
