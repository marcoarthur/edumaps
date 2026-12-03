# Avaliação: o dinheiro da educação (épico #712), rodada de 2026-12-02

Rodada em modo autônomo (developer fora até 08:00), depois da carga do PDDE
Info do país e da ligação UEx → escola (#724).

- **Avaliaram:** P1, P2, P4, P5 e P6. **P3: não se aplica**, porque é tudo
  orçamento público e PDDE de escola pública.
- **Material:** as telas locais com os dados reais carregados:
  - "O dinheiro da escola" da EMEI Albertina Lindegger, em Taubaté (P1);
  - "O dinheiro da rede" de Taubaté, municipal e estadual (P2);
  - a página pública de Taubaté e a de São José de Ribamar/MA (P5 e P6);
  - a comparação de redes do MA, com o repasse por aluno (P4 e P6).

  O material inclui também as ajudas e as fichas das funcionalidades.
- ⚠️ É uma simulação, não substitui usuários reais.

## Achados

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| DM-01 | atrapalha | **O "saldo parado" contradiz o FNDE.** A escola que não registra a execução do PDDE no plano aparece com o PDDE de três anos "parado", ao lado da situação **Adimplente** do FNDE. O alerta mistura "não registrado no EduMaps" com "dinheiro parado". | EMEI Albertina Lindegger: "Saldo parado: R$ 29.714,00 recebidos desde 05/2023 sem execução registrada no plano há 1281 dias", e logo abaixo "PDDE Básico em 2025: Adimplente; sem pendência". | P1, P2 |
| DM-02 | atrapalha | **Os programas aparecem com o código interno:** `APOIO_EDUC_BASICA`, `INFRAESTRUTURA_EDUC_BASICA`, `ACAO_00VI`. O conselheiro e o jornalista não sabem que dinheiro é. A ação 00VI de 2024 é o apoio à educação básica com código novo: R$ 1,31 bi em 4.532 municípios, que hoje aparece numa linha à parte da 0509. | A página pública e o dinheiro da rede de Taubaté e de São José de Ribamar. | P5, P6, P2 |
| DM-03 | atrapalha | **Os mínimos aparecem um ano por vez.** O MDE de Taubaté caiu de 27,4% (2024) para 25,2% (2025), a 0,2 ponto do mínimo, e a tela diz só "✓ Cumpre". O conselho quer saber se a margem está acabando. | A página pública de Taubaté, seção 4. | P5, P2 |
| DM-04 | atrapalha | **O alerta de execução não diz o peso da subfunção**, e o pago acima de 100% não tem explicação. A EJA de Taubaté (R$ 21 mil de dotação, 0,002% da Educação) tem o mesmo alerta que a administração geral (R$ 80 mi). Em São José de Ribamar, a educação infantil aparece com "pago 102,1%" (o pago vem do DCA, a dotação do RREO), e um jornalista leria isso como "pagou mais do que o orçado". | As seções 3 das duas páginas públicas. | P5, P6 |
| DM-05 | atrapalha | **A tela não compara dentro × fora da Amazônia Legal.** A pergunta da pauta ("a rede da Amazônia Legal recebe mais por aluno que a de fora, do mesmo porte?") só se responde filtrando e calculando de cabeça. O denominador (as matrículas da rede municipal no Censo, sem as conveniadas) não está dito, embora a complementação siga as matrículas ponderadas do Fundeb. | A comparação de redes do MA: 181 dentro e 36 fora; São José de Ribamar com R$ 14.987 por aluno. | P6, P4 |
| DM-06 | atrapalha | **O PDDE da "rede municipal" soma as UEx estaduais.** Na tabela de repasses da rede municipal, o PDDE é o de todas as UEx do município (R$ 1,99 mi), e as escolas municipais receberam R$ 1,63 mi. | O dinheiro da rede de Taubaté; a seção 1 da página pública. | P2, P5 |
| DM-07 | atrapalha (dados) | **O PNAE de 2024 falta em 44 municípios**, Taubaté entre eles. O país tem 5.524 municípios com PNAE em 2024, contra 5.568 em 2023, e a tela mostra "—" sem dizer por quê. | Os repasses de Taubaté: PNAE 2023 de R$ 7,57 mi, 2024 "—", 2025 de R$ 5,97 mi. | P2, P5, P6 |

**Nota técnica (não é achado de persona):** a ligação UEx → escola de SP
levou 1h10 (645 municípios). Registrada na conferência do PDDE Info.

## O que funciona

- **P1:** a linha do tempo do PDDE com o calendário do país, a ligação "pelo
  FNDE" e a situação no FNDE com o rótulo de cada retrato.
- **P2:** a execução por subfunção com os alertas e os mínimos lado a lado,
  na mesma tela da rede.
- **P5:** a página pública igual para todo município, com a fonte e a data
  em cada seção e o aviso "não é a auditoria".
- **P6:** o selo da Amazônia Legal e o repasse por aluno contra a mediana do
  porte.
- **P4:** os métodos versionados (`execucao-v1`, `minimos-v1`) e a cobertura
  do Anexo 14 declarada.

## Vereditos

| Persona | Veredito |
|---|---|
| P1 | adotaria (mantido), com DM-01 como a barreira que mais incomoda |
| P2 | adotaria em piloto (mantido) |
| P4 | adotaria (mantido) |
| P5 | adotaria em piloto (mantido; orienta produto) |
| P6 | adotaria (mantido) |
| P3 | não se aplica |

## Encaminhamento

As issues foram abertas na hora, autorizadas pelo developer para esta
rodada (modo autônomo de 2026-12-02):

- DM-01 → #743
- DM-02 → #744
- DM-03 → #745
- DM-04 → #746
- DM-05 → #747
- DM-06 → #748
- DM-07 → #749
