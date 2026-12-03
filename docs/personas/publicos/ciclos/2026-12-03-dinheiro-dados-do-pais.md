# Ciclo 2026-12-03: o dinheiro da educação com os dados do país

- **Período:** 2026-12-02 e 2026-12-03 (noite em modo autônomo).
- **Histórias:** #724 (a conferência) e #743 a #749 e #755 (os achados da rodada).
- **Engenharia:** nota técnica 323. Avaliação em [`../avaliacoes/2026-12-02-dinheiro-da-educacao.md`](../avaliacoes/2026-12-02-dinheiro-da-educacao.md).

## Resumo

A rodada com os dados reais do país corrigiu o que confundia cada público:
- o falso "saldo parado" (P1);
- o PDDE da rede inflado (P2);
- os códigos internos no lugar do nome dos programas (P5, P6);
- os mínimos sem série (P5, P2);
- os alertas sem peso (P5, P6);
- a pergunta da Amazônia Legal sem resposta na tela (P6, P4).

## P1 — Gestor escolar (diretora de escola municipal)

**Veredito:** adotaria (mantido). **Impacto médio:** o alerta de "saldo parado" deixa de acusar a escola que presta contas em dia no FNDE. Quem não usa o plano para o PDDE recebe o convite para registrar, em vez de um alarme.

## P2 — Secretaria municipal (secretário de educação)

**Veredito:** adotaria em piloto (mantido). **Impacto alto:** muda o que o secretário vê no dinheiro da rede:
- o PDDE da rede municipal é o das escolas municipais;
- os programas aparecem com nome;
- os mínimos mostram a série e a margem;
- a execução mostra o peso de cada subfunção;
- o ano sem repasse de um programa aparece marcado.

## P3 — Rede privada (mantenedor)

**Veredito:** adotaria (mantido). **Sem impacto:** é tudo orçamento público.

## P4 — Academia (pesquisadora)

**Veredito:** adotaria (mantido). **Impacto médio:**
- a conferência do PDDE Info do país, com a precisão da ligação pelo nome medida em todo o país;
- o denominador do repasse por aluno, agora dito;
- o quadro dentro × fora da Amazônia Legal.

## P5 — Órgãos de controle e conselhos

**Veredito:** adotaria em piloto (mantido; orienta produto). **Impacto alto:** o conselho vê na página pública:
- o MDE "na margem";
- a série dos mínimos;
- o peso de cada alerta;
- os programas com nome;
- a lacuna do PNAE de 2024, que é uma pergunta a fazer ao município.

## P6 — Terceiro setor e jornalismo de dados

**Veredito:** adotaria (mantido). **Impacto alto:**
- a pauta da Amazônia Legal tem resposta na tela (no MA, os dois lados ficam parecidos);
- o "pago 102%" vem explicado;
- os programas aparecem com nome.

## O que este ciclo ensinou

- **Dado real acha o que o mock não acha:** o "parado há 1.281 dias" de uma escola adimplente.
- **A resposta pode contrariar a pauta.** A Amazônia Legal não recebe mais por aluno dentro do MA, e a tela mostra isso.
- **Vigiar jobs pelo id, não por janela de tempo.**
