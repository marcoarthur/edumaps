# Reavaliação: P6 transforma a folha por aluno de Cuiabá em reportagem (2026-11-28)

Rodada da P6 (terceiro setor e jornalismo de dados), em modo autônomo a
pedido do developer. A anterior (2026-11-24, comparar a folha das
prefeituras) teve o veredito **adotaria**, com QG-01 → #579 (#581) e QG-02
→ #580 (#582) entregues. Desde então, a folha da rede inteira (#610), a
folha e o Fundeb (#611, #618), o painel pelo município com o ano no
endereço (#614, #615) e, nos PRs #621 e #623, a folha por aluno nas escolas
da rede e na escola (#619, #622).

- **Avaliou:** só a P6.
- **Material:** o painel da rede de Cuiabá pelo município em 2025 (com os
  blocos dos PRs #621 e #623, no ambiente local), o painel de uma escola,
  `/fontes` e a ajuda de financeiro e folha. Telas no Chrome, com os dados
  de demonstração locais.
- **O trabalho que ele faria:** a pauta "em Cuiabá, as escolas mais
  vulneráveis recebem menos por aluno", com o número citável, a fonte e a
  lista das escolas para ouvir as diretoras.
- ⚠️ Simulação: não substitui um jornalista de verdade.

## O que ele fez

1. **O número da pauta:** no painel da rede de 2025, "Nas escolas de nível
   socioeconômico mais baixo (INSE nível IV, 25 escolas), a mediana é de
   R$ 6.523 por aluno; nas de INSE nível V (26 escolas), R$ 7.381: as mais
   vulneráveis recebem menos por aluno." O link
   `/municipio/financeiro?codigo_ibge=5103403&ano=2025` abre no ano certo.
2. **A fonte do número:** o rodapé do painel cita a "Folha de pagamento da
   educação (SIOPE) 2024–2026" e a "Receita do Fundeb dos municípios
   (SICONFI, DCA) 2024–2025". O número também depende das **matrículas do
   Censo Escolar 2025** e do **INSE do INEP**, e nenhum dos dois aparece na
   linha de fonte, com ano e data da carga, como ele precisa para a nota
   metodológica. Em `/fontes` o Censo e o INSE existem, mas não estão
   ligados a esta tela.
3. **Quem são as escolas:** ele quer saber quais são as 25 escolas do nível
   IV e quanto cada uma recebe, para checar a mediana e escolher as
   diretoras a ouvir. O bloco dá a mediana, a faixa e as duas escolas dos
   extremos; a lista não está na tela. O CSV da base tem o gasto de cada
   escola, mas não a matrícula usada nem o valor por aluno: a conferência
   pede planilha.

## O que funciona para ele

- O link estável com o ano, a frase pronta para citar, o aviso de que não é
  a avaliação legal da equidade e de que a etapa pesa.
- A fonte e a data da folha e da receita do Fundeb no rodapé.

## Achados novos

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| QV-01 | atrapalha | **A linha de fonte do painel não cita o Censo nem o INSE, de que a folha por aluno depende.** O número citável (R$ 6.523 por aluno no INSE nível IV) usa as matrículas do Censo Escolar e o INSE do INEP, mas o rodapé do painel só cita o SIOPE e o SICONFI. Pedido: a linha de fonte do painel financeiro cita também o Censo Escolar e o INSE, com o ano e a data da carga, como nas outras telas que os usam. | Rodapé do painel da rede de Cuiabá 2025: só SIOPE e SICONFI; `/fontes` liga o Censo e o INSE a outras telas | P6, P4, P5 |
| QV-02 | atrapalha | **As escolas por trás da mediana não estão na tela.** O bloco da folha por aluno dá a mediana, a faixa e os extremos de cada nível; para checar a mediana e escolher as escolas a ouvir, a lista só sai cruzando o CSV com as matrículas numa planilha. Pedido: no bloco da folha por aluno do painel da rede, a lista das escolas (aberta sob demanda), com a folha por aluno, as matrículas, o nível de INSE, a etapa e os profissionais por 100 alunos, ordenável e filtrável pelo nível, com o link para o painel de cada escola. | Cuiabá 2025: 81 escolas de fundamental e 86 de educação infantil; na tela, só medianas e 4 extremos | P6, P5, P2 |

Não é achado (cobertura): a pauta pediria comparar com outras capitais,
mas só Cuiabá tem folha carregada em MT. É carga, não produto.

## Veredito

**Adotaria** (mantido). A frase e o link citáveis estão prontos; para
publicar, faltam a fonte completa do número e a lista que permite
conferi-lo sem planilha.

## Encaminhamento

Duas issues (modo autônomo): QV-01 → #624 (pequena, no catálogo de fontes) e
QV-02 → #625 (a lista no bloco da rede), depois dos PRs #621 e #623.

## Andamento

- 2026-11-28: #624 e #625 (PR #626) mergeados: QV-01 e QV-02 resolvidos.
  A linha de fonte do painel cita o Censo e o INSE; o bloco da rede tem a
  lista das escolas, filtrável e ordenável, com o painel de cada uma.
