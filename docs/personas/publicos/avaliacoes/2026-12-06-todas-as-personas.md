# Avaliação: rodada com todas as personas, de 2026-12-06

Rodada pedida pelo developer depois do ciclo P3 a P6 (nota 326), com as seis personas sobre os dados locais atuais. A rodada já usa os mínimos de 2025 (3.727 entes), o Censo de 2023 a 2025 e as telas novas.

- **Avaliaram:** P1, P2, P3, P4, P5 e P6.
- **Material:**
  - a página pública do dinheiro de Santa Rosa do Purus/AC (1200435) e a de Taubaté;
  - a comparação de redes de SP (mínimos de 2025 e lacunas);
  - o mercado da escola 35005466 (São José dos Campos), em 1 km e 2 km;
  - a base de análise e `/fontes`;
  - os dados da rede e da escola de Taubaté (EMEI Albertina Lindegger).

  O material inclui também as ajudas e as fichas.
- ⚠️ É uma simulação, não substitui usuários reais.

## Achados

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| DS-01 | atrapalha | **A declaração impossível aparece como "cumpre" ou "abaixo".** Os mínimos levam o que o ente declarou sem nenhuma checagem de plausibilidade. Um MDE de milhões por cento ou um Fundeb de 5.570% entra na contagem e no topo da ordenação como "✓ cumpre". O conselheiro e o jornalista leriam como dado. | 2025: Fundeb 70% acima de 100% em 107 entes (Arealva/SP com **5.569,93%**); MDE acima de 60% em 31; MDE negativo em 2 (Jambeiro/SP com −2,72% em 2024). 2023: MDE de **6.297.270,99%** (o valor em reais no campo do percentual). | P5, P6, P4 |
| DS-02 | atrapalha | **A pendência da prefeitura no FNDE não está na página pública.** O conselho do município pergunta "a prefeitura deixou de prestar contas do PDDE?". A resposta existe no PDDE Info, que é dado público, mas só aparece na área logada da rede. | 77 municípios com escolas municipais com pendência da EEx/EM. Em Santa Rosa do Purus/AC, são 47 escolas, e a página pública não diz nada. | P5, P6 |
| DS-03 | atrapalha | **A escola e a rede sem a evolução das matrículas.** A diretora e o secretário perguntam "estamos perdendo alunos?", porque o PDDE e o Fundeb seguem a matrícula. O Censo de 2023 a 2025 está carregado (#773), mas só o mercado o usa. | Rede municipal de Taubaté: 41.051 → 40.365 → 39.225 (−4,4% de 2023 a 2025), com a creche subindo de 5.549 para 5.673. EMEI Albertina: 237 → 234 → 229. | P1, P2 |
| DS-04 | atrapalha | **O mercado privado do raio sem o total por edição.** O mantenedor vê cada concorrente subir ou descer, mas não "o mercado em volta cresce?". Para saber, precisa somar 17 linhas de cabeça. | 35005466: em 1 km, as privadas somam 6.523 → 6.779 → 6.883 (+5,5%); em 2 km, 16.427 → 17.247 (+5,0%). | P3 |
| DS-05 | atrapalha | **O dinheiro por município não tem base nacional.** A pesquisadora quer relacionar o MDE aplicado, o repasse por aluno e o IDEB entre os municípios do país. Hoje os mínimos, o repasse e as lacunas saem por UF (27 telas e 27 CSVs), e a base de análise é só de escolas. | `/base-analise` sem bloco municipal; a comparação de redes, um CSV por UF. | P4 |

**Não é achado:** a ação 00VI segue com o código até a próxima carga da CGU, como já está registrado.

## O que funciona

- **P1:** a prestação de contas diz se a pendência é da escola ou da rede, e de que exercício.
- **P2:** o saldo "não acompanhado", o alerta da EEx e o dinheiro no documento para o conselho.
- **P3:** a evolução de cada concorrente, com a base pequena tratada.
- **P4:** `/fontes` com as fontes e os métodos do dinheiro, versionados.
- **P5:** os mínimos de todas as redes da UF, com o filtro e a contagem.
- **P6:** a lista dos programas sem registro por UF.

## Vereditos

| Persona | Veredito |
|---|---|
| P1 | adotaria (mantido) |
| P2 | adotaria em piloto (mantido) |
| P3 | adotaria, em piloto (mantido) |
| P4 | adotaria (mantido) |
| P5 | adotaria em piloto (mantido; orienta produto), com DS-01 como a barreira de confiança |
| P6 | adotaria (mantido), com DS-01 como o risco de uma reportagem errada |

## Encaminhamento proposto (pede a aprovação do developer)

| Achado | Proposta |
|---|---|
| DS-01 | Uma marca "declaração fora do plausível — confira no SICONFI" para o MDE fora de 0% a 60% e o Fundeb 70% fora de 0% a 150%. Essas declarações saem das contagens de "abaixo" e "na margem", com a contagem à parte, na comparação, na página pública e no dinheiro da rede. O método sobe para `minimos-v3`. |
| DS-02 | Na página pública, na seção do PDDE, a situação das escolas municipais no FNDE: quantas têm pendência da escola (UEx) e quantas da prefeitura (EEx/EM), com o exercício e a lista das escolas. |
| DS-03 | A série das matrículas por etapa (2023 a 2025), com a variação, no painel da escola e no dinheiro da rede (ou no painel da rede). |
| DS-04 | Na vista "Evolução das matrículas" do mercado, uma linha de total das privadas por edição e a frase "o mercado privado do raio cresceu/encolheu X%". |
| DS-05 | Na base de análise, um bloco municipal com os indicadores do dinheiro por exercício (MDE, Fundeb 70% com a marca, repasse por aluno, complementação, execução), com o método e a versão. |

## Issues abertas (2026-12-06, com o OK do developer)

| Achado | Issue |
|---|---|
| DS-01 | #778 |
| DS-02 | #779 |
| DS-03 | #780 |
| DS-04 | #781 |
| DS-05 | #782 |
