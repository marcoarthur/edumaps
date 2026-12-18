# Nota técnica 366: a trilha curta de formação em gestão (#993)

Ciclo de 2026-12-18, depois da nota 365. Segunda entrega da rodada PD ([`avaliacoes/2026-12-18-pdi-trilha-onboarding.md`](../../personas/publicos/avaliacoes/2026-12-18-pdi-trilha-onboarding.md)), o achado PD-06. No mesmo ciclo entrou o #996: a corrida entre o `ideb_decomposto.t` e os testes que gravam IDEB com `-j4`. Os dois PRs foram mergeados com o OK do developer.

| PR | Issue | O quê |
|---|---|---|
| #996 | — | O `ideb_decomposto.t` confere só INEPs de UF real |
| #997 | #993 | A trilha de formação em gestão: a diretora, a rede e a administração |

## O que foi construído

- **A change `formacoes_gestao`**: a tabela `clean.formacoes_gestao`, interna e sem GRANT ao leitor. Cada oferta guarda:
  - o nome, quem oferece e o link oficial (https);
  - a carga declarada, a modalidade (on-line, presencial ou híbrida) e se é gratuita;
  - a fonte, a data da conferência e uma observação.

  A abrangência sai das colunas:
  - nacional: sem UF e sem rede;
  - UF: `sg_uf` preenchido;
  - a rede: `tp_dependencia` e `co_municipio`, com um CHECK que impede UF e rede juntas.
- **O modelo `EduMaps::Model::FormacoesGestao`**:
  - `para_escola`: a rede da escola, a UF dela e as nacionais;
  - `para_rede`: as redes da conta, as UFs delas (pelo Censo do município) e as nacionais;
  - `para_admin`: as nacionais e as de UF.

  A ordem vem do SQL: a rede, a UF, o nacional, e depois `lower(nome)`. O campo `antiga` marca conferência com mais de 6 meses; `oitenta_ou_mais` marca carga declarada ≥ 80 h.
- **As rotas**:
  - `GET /api/gestor/:inep/formacoes`, com `_gestor_inep_ok` e `_conta_confirmada_ok`;
  - `GET/POST/PUT/DELETE /api/rede/formacoes`, que só edita as redes dos vínculos;
  - as mesmas em `/api/admin/formacoes`, que nunca editam a da rede.
- **A tela**:
  - a lista `FormacoesLista`, a mesma nos três papéis;
  - a página `/gestor/formacao`, com link a partir do cartão do Censo (#992);
  - `RedeFormacoes` na página Rede;
  - o modo admin em `/config/formacoes`.

## Decisões de design

- **Sem ranking.** A ordem é pela abrangência e pelo nome. A palavra "recomendado" não aparece, e o vitest confere isso.
- **Sem promessa sobre o Censo.** A carga é a "declarada" pela oferta. O aviso diz que quem informa o Censo é a escola.
- **O catálogo nasce vazio.** Os dois cursos da rodada não puderam ser conferidos:
  - o catálogo do AVAMEC só abre com login, inclusive pela API;
  - a página do MEC sobre o PRODITEC dá outro nome ao curso, não traz a carga e é de 05/2025.

  Pela regra "só dados reais", nada entra na migração. A administração cadastra pela tela depois de conferir.
- **A rede não põe UF.** O `sg_uf` que a rede manda é ignorado: a UF é da administração.
- **A conta confirmada** vale como nas outras rotas do painel. Sem ela, a formação da rede ficaria visível para quem apenas diz ser da escola.

## Números

- **Backend:** 307 arquivos e 3.077 testes. O teste novo é `t/04-api/gestor/formacoes_gestao.t`, com 21 testes.
- **Vitest:** 234 arquivos e 1.977 testes.
- **Vídeo `formacao-gestao`:** 72 s, sem sobreposição.
- **LXC:** a change implantada. A tabela está vazia e o leitor não tem SELECT.
- **#996:** a corrida foi reproduzida com uma linha de teste sem rendimento. O teste falha sem a correção e passa com ela.

## Pendências

- **Cadastrar as primeiras ofertas.** A administração confere no site oficial: o curso Gestão Escolar, no AVAMEC, e a Mentoria para Diretores Escolares, no PRODITEC.
- **#994 (a literatura):** vem antes do plano privado da diretora e do primeiro ano no cargo.
