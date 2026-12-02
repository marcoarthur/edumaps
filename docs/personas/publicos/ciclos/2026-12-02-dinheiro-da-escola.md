# Ciclo 2026-12-02: o dinheiro da escola (1ª leva)

- **Período:** 2026-12-01 a 2026-12-02.
- **Histórias:** a 1ª leva do épico #712 (#713 a #719), a pesquisa e a carga do PDDE Info (#724 e #729), o menu do painel do gestor (PR #733) e a barra do topo no celular (#734).
- **Engenharia:** nota técnica 321.

## Resumo

- **O dinheiro da escola:** os repasses do PDDE mês a mês, o calendário usual, o recebido × planejado × executado, o saldo parado, a prestação de contas assistida e o plano de manutenção.
- **A UEx ligada à escola:** pelo cadastro do FNDE, pelo nome e pela confirmação do gestor.
- **O dinheiro da rede**, para a secretaria.
- **A navegação** ficou legível no celular.

## P1 — Gestor escolar (diretora de escola municipal)

**Veredito:** adotaria (mantido). **Impacto alto:** é a dor que motivou o épico. A diretora vê quanto e quando a escola recebeu, se a parcela veio depois do calendário usual, o saldo, o que falta para prestar contas (com o relatório para levar ao conselho) e o que consertar. Em todos esses pontos, o custo é ela quem informa, e nada é enviado ao FNDE.

## P2 — Secretaria municipal (secretário de educação)

**Veredito:** adotaria, em piloto numa rede (mantido). **Impacto alto:** "O dinheiro da rede" mostra:
- os repasses federais do município por programa;
- as escolas com alerta (parcela atrasada, saldo parado, inadimplência ou pendência no FNDE, escola sem UEx), com CSV;
- os prazos da prestação de contas, que só a rede pode definir;
- a manutenção, sem nota que decida por ela.

## P3 — Rede privada (mantenedor)

**Veredito:** adotaria (mantido). **Sem impacto:** o PDDE é das escolas públicas. A manutenção e o menu servem a qualquer escola, mas não mudam a decisão do mantenedor.

## P4 — Academia (pesquisadora)

**Veredito:** adotaria (mantido). **Impacto médio:**
- a base pública do PDDE por UEx e por escola, com os métodos versionados (`uex-escola-v2`, `pdde-calendario-v1`, `manutencao-v1`);
- a calibração da ligação pelo nome contra o FNDE (99,6% de acerto na alta);
- o calendário medido nos dados.

## P5 — Órgãos de controle e conselhos

**Veredito:** adotaria em piloto (mantido; orienta produto). **Impacto alto:**
- a adimplência do FNDE ao lado do que a escola registrou;
- o saldo parado de quem acompanha a execução;
- o relatório da prestação de contas no formato do demonstrativo;
- o repasse da CGU conferível por escola.

## P6 — Terceiro setor e jornalismo de dados

**Veredito:** adotaria (mantido). **Impacto médio:** o dinheiro que chega a cada escola, com a fonte e a data da carga. A ligação UEx → escola com a confiança declarada evita atribuir o repasse à escola errada.

## O que este ciclo ensinou

- **Medir antes de calibrar.** O par oficial do FNDE mediu a ligação pelo nome (99,6% na alta) e confirmou os limiares, que antes eram um palpite.
- **Um alerta que dispara em 100% das escolas não é alerta.** O "saldo parado" sem plano de gestão era falta de registro, não dinheiro parado.
- **Conferir com dados reais encontra o que o teste não encontra:** a consulta de 30 s e os "R$ 0,00" que eram "sem dado".
