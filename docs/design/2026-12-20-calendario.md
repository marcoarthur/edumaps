# Plano: o calendário da escola e da rede (#1029)

Da rodada OP ([avaliação](../personas/publicos/avaliacoes/2026-12-20-proximo-ciclo-gestao.md), OP-03).

**As perguntas:**
- "o que vence este mês?" (P1, a diretora);
- "o que vence na rede este mês?" (P2, a secretaria).

**A regra:** o calendário **junta** o que já tem data no produto. Não cria prazo novo nem tabela nova.

## Embasamento

- **Horng, Klasik e Loeb (2010)**, *American Journal of Education* 116(4). Observaram diretores o dia inteiro, em blocos de 5 minutos. O tempo em gestão da organização se associou a resultados melhores da escola.
- **Grissom, Loeb e Mitani (2015)**, *Journal of Educational Administration* 53(6). Quase 300 diretores de Miami-Dade. Quem gerencia melhor o tempo tem menos estresse e dedica mais tempo à gestão pedagógica. A relação com o desempenho é mista.
- **No Brasil:** os estudos são qualitativos (Instituto Unibanco; teses da Unesp; um artigo sobre diretores de São Paulo). Eles apontam o peso das demandas burocráticas e a dificuldade de gerir o tempo, sem medir quanto tempo vai nos prazos.

**O que o calendário promete:** diminuir o trabalho de achar os prazos. **Não promete** melhorar resultado.

## As fontes (inventário de 20/12)

| Fonte | A data | Quem vê | Situação |
|---|---|---|---|
| Ações do plano de gestão | `planos_acoes.prazo` | escola; a rede, as contagens | atrasada (regra `sql_atrasada`), vence em 7 dias, concluída |
| Metas do plano | `planos_metas.prazo` | escola | — |
| Vigência do plano | `planos_gestao.fim` | escola | vigente / encerrado |
| Prazos do PDDE informados pela rede | `rede_pdde_prazos.prazo_execucao`, `prazo_prestacao` | escola e rede | vencido / vence em breve (30 dias) / no prazo |
| Apontes do assessor | `assessor_apontes.prazo` (aberto) | escola; a rede, o resumo | aberto |
| Janelas de adesão | `adesao_janelas.inicio`/`fim` | rede; escola pelo aponte | aberta (derivada) |
| Reuniões | `reunioes.quando` | escola | agendada / realizada / cancelada |
| Relações: prazo e tarefas | `relacoes.prazo`, `relacoes_tarefas.prazo` | escola (já há a aba "Agenda") | vencida (derivada) |
| Período eleitoral do Mural | `mural_periodos_eleitorais.inicio`/`fim` | rede; escola pelo contador | vigente |

**Ficam fora:**
- o calendário usual do PDDE, que é uma estatística e não uma obrigação;
- a manutenção, as pesquisas e as formações, que não têm data de prazo;
- o "calendário de repasses informado pela rede" que a issue citava, que não existe.

**Entra depois:** o prazo do Censo vem com a #1030, como mais uma fonte.

## O desenho

**Backend:** um modelo `EduMaps::Model::Calendario`, só de leitura.
- Cada fonte devolve itens no mesmo formato: `data`, `fim` (se for janela), `tipo`, `titulo`, `situacao`, `link` (a tela de origem) e `escola` (na visão da rede).
- As fontes reaproveitam as regras que já existem (`sql_atrasada`, `vence_em_breve`) para o calendário não discordar das telas.
- "Hoje" é sempre America/Sao_Paulo.

**Rotas:**
- `GET /api/gestor/:cod_inep/calendario?de=&ate=` e `…/calendario.ics`, com o escopo do gestor (`_gestor_inep_ok`);
- `GET /api/rede/calendario?de=&ate=` e `…/calendario.ics`, com o escopo da rede (`rede_escolas`).

**ICS:**
- escrito à mão (RFC 5545: `VEVENT` de dia inteiro, `UID` estável por item, escape e dobra de linha), sem dependência nova;
- o título leva o tipo e a escola, não dado pessoal;
- a descrição leva o link da tela.

**O que a rede vê:**
- os prazos dela (PDDE, janelas de adesão, período eleitoral);
- por dia, quantas ações das escolas vencem e quantas estão atrasadas, com a lista das escolas;
- **não** vê cada ação de cada escola no calendário. Quem abre o plano da escola é a tela que já existe.

**Frontend:** a página `/gestor/calendario` e a `/rede/calendario`, pela base visual (#1008).
- **No alto, a frase-resposta**, por exemplo: "Este mês vencem 4 prazos; 1 está atrasado: a prestação de contas do PDDE".
- **O padrão é a lista por semana**: responde a "o que vence" e cabe no celular. A grade do mês é opcional, reaproveitando o `ChatCalendar`.
- **Filtros por tipo**, com os atrasados sempre no alto.
- **"Baixar para a agenda do celular (.ics)" e "Imprimir"**, com CSS de impressão de uma página.
- **Ligações:** um link "próximo prazo" na frase-resposta do painel do gestor e do da rede, e uma entrada no menu.
- **Auditoria de telas:** as duas páginas entram com teto.

**Testes:**
- modelo: escola de teste com INEP `60…` e Censo de um ano passado;
- uma fonte por vez, mais a situação;
- escopo: a escola de outro gestor dá 403, e a rede não vê escola fora dela;
- o `.ics`: o content-type e o `UID` estável;
- vitest da página.

**Documentação:**
- a ficha `gestor/calendario.md`;
- as ajudas da diretora e da rede;
- a linha no README das funcionalidades.

**Sem migração:** nada novo no banco, nada novo para o `edumaps_leitor`.

## Decisões do developer (20/12/2026)

- **O `.ics`:** baixar o arquivo. O link de assinatura fica fora.
- **A visão da rede:** os prazos dela e as contagens por dia das ações das escolas.

## Decisões que estavam em aberto

1. **O `.ics`:** baixar o arquivo (recomendado na v1), ou assinar por um link com token, que a agenda do celular atualiza sozinha. O link é mais útil, mas é um segredo na URL que dá acesso aos prazos da escola a quem o tiver, e precisa de um jeito de revogar.
2. **A visão da rede:** os prazos dela mais as contagens por dia das ações das escolas (recomendado), ou cada ação de cada escola no calendário.
3. **O resumo diário por e-mail** não muda nesta issue: hoje ele já leva as ações, o saldo parado, a prestação e os apontes. As reuniões e as relações ficam para depois.
