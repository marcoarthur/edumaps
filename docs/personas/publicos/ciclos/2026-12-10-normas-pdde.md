# Ciclo 2026-12-10: as normas do PDDE e o método que diz se a despesa tem base

- **Período:** 2026-12-10.
- **Histórias:** #838 e #839, mais o gate da #840. São as três primeiras peças do épico #837, que saiu do caso de uso do developer e foi revisto pelas personas (`avaliacoes/2026-12-10-diretrizes-normativas.md`).
- **Engenharia:** nota técnica 334. Sem rodada de personas de público neste ciclo: os vereditos se mantêm, e o impacto abaixo é estimado pelo que cada público vai ver.

## Resumo

**Ainda não há tela.** O ciclo construiu o que vem antes dela:
- o acervo das resoluções do FNDE, recortado por artigo;
- a busca nas normas da destinação e do ano da ação;
- o método que responde "há base", "há vedação" ou "não encontrei", sempre com o trecho para conferir.

O método passou no gate decidido pelo developer: **nenhum "há base" quando a norma veda, em 30 ações vedadas**. A descrição da ação não sai do servidor enquanto o Painel não liberar o provedor remoto. A tela é a #840.

## P1 — Gestor escolar (diretora de escola municipal)

**Veredito:** adotaria (mantido). **Impacto pequeno por ora, alto com a #840:** a pergunta dela ("posso gastar o PDDE nisso?") já tem resposta com o artigo da resolução, mas só a tela a põe ao lado do plano de ações. O método erra mais no "não encontrei" (acha base para ação que não é despesa); a tela vai dizer "confira", nunca "pode".

## P2 — Secretaria municipal (secretário de educação)

**Veredito:** adotaria em piloto (mantido). **Impacto pequeno por ora:** a visão da rede (#842) vai mostrar as ações das escolas sem base ou com vedação. O método já distingue as normas por destinação e por ano. Para 33 das 39 destinações de 2025 só as normas gerais respondem, e a resposta vai dizer isso.

## P3 — Rede privada (mantenedor)

**Veredito:** adotaria, em piloto (mantido). **Sem impacto:** a rede privada não recebe o PDDE.

## P4 — Academia (pesquisadora)

**Veredito:** adotaria (mantido). **Impacto pequeno:** o método é citável (`diretrizes-v2`, em `/fontes`), com o conjunto de avaliação e o relatório ação por ação públicos. É um caso de classificação por modelo de linguagem com regras duras e um gate declarado. Ela não usa o plano de uma escola.

## P5 — Órgãos de controle e conselhos

**Veredito:** adotaria em piloto (mantido; orienta produto). **Impacto pequeno por ora, médio com a #841:** o conselheiro do CACS quer saber o que autorizou cada despesa. O relatório de prestação de contas (#841) vai levar o trecho e a URL oficial. O método prefere errar para "há vedação" ou "não encontrei" a dizer "há base" quando a norma veda.

## P6 — Terceiro setor e jornalismo de dados

**Veredito:** adotaria (mantido). **Sem impacto:** a pergunta é sobre o plano de uma escola, que não é público.
