# Avaliação: rodada com todas as personas, de 2026-12-08

Rodada pedida pelo developer depois do ciclo da rodada DT (#788 a #791, nota 328), com as seis personas sobre os dados locais atuais. As personas começaram pelas telas entregues nesse ciclo:

- o PDDE devido e o pago pelo dono da pendência (`pdde-retido-v1`);
- as outras redes do município, no painel da rede e no da escola;
- a evolução das matrículas na comparação de redes;
- as públicas do raio no mercado.

- **Avaliaram:** P1, P2, P3, P4, P5 e P6.
- **Material:**
  - a página pública do dinheiro de Borba/AM (1300805) e de Santa Rosa do Purus/AC (1200435);
  - o painel da EMEI Albertina Lindegger (35211576) e o mercado dela a 1 km;
  - os números do painel da rede de Taubaté (3554102), por etapa;
  - o mercado de 35005466 (São José dos Campos) a 2 km;
  - a comparação de redes de SP e de AM.

  O material inclui também as ajudas e as fichas.
- ⚠️ É uma simulação, não substitui usuários reais.

## Pendências da rodada anterior

As quatro telas da rodada DT respondem as perguntas que as originaram:
- DT-01: Borba/AM mostra 134 escolas com pendência da prefeitura, R$ 529.413 devidos e nada pago;
- DT-02: Taubaté mostra a rede municipal −4,4%, a estadual −14,6% e o município −5,0%;
- DT-03: 469 de 645 redes de SP perderam alunos;
- DT-04: a 2 km de 35005466, as públicas −7,4% e as privadas +5,0%.

Nenhuma volta como achado.

## Achados

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| DU-01 | atrapalha | **Nenhuma tela lista as prefeituras que deixaram escolas sem o PDDE.** O conselheiro e o jornalista perguntam quais municípios da UF (ou do país) têm escolas com pendência da prefeitura e o PDDE retido. O valor só aparece abrindo a página de cada município, um por um. A comparação de redes tem o dinheiro, os mínimos e as matrículas, mas não o PDDE retido. | 2025: 652 escolas municipais em 73 municípios, R$ 5,12 milhões devidos e nada pago. O AM lidera com R$ 1,23 milhão em 3 municípios: Juruá tem 30 escolas e R$ 569.698, e a tela de Borba mostra 134 escolas e R$ 529.413. Em MG são 16 municípios e R$ 750.859. Oiapoque/AP, Santa Rosa do Purus/AC e Senador Sá/CE passam de R$ 240 mil cada. | P5, P6, P2 |
| DU-02 | atrapalha | **A escola perde alunos numa etapa, e a tela não mostra as escolas públicas vizinhas na mesma etapa.** A diretora pergunta se as crianças da pré-escola que ela perdeu foram para a EMEI do lado. O painel da escola tem a variação dela e a da rede. O mercado da escola lista as públicas do raio só pelo nome e pela distância, sem matrículas. | EMEI Albertina, de 2023 a 2025: pré-escola −25,6% (133 → 99), creche +25,0% (104 → 130). Num raio de 1 km: a EMEI Dolores Barreto (530 m) ganhou 16 na pré (104 → 120), a EMEI José Ortiz (956 m) ganhou 23 (27 → 50) e a EMEI Carmelita (747 m) perdeu 33 (79 → 46). | P1, P2 |
| DU-03 | atrapalha | **A comparação de redes mede só o total e esconde em que etapa a rede perde.** O jornalista escreve "as redes que perdem alunos", mas em SP a perda está na educação infantil, e o fundamental cresce. A pesquisadora não separa a creche, que depende da oferta, do fundamental, que segue a demografia. | Redes municipais de SP, de 2023 a 2025: total −2,4%, pré-escola −7,9% (872.832 → 804.172), creche −3,6%, anos iniciais +1,4%. 439 de 642 redes perderam na infantil, e 115 perderam no fundamental enquanto ganhavam na infantil. | P4, P6, P5 |
| DU-04 | atrapalha | **O mercado do raio cresce no total, e a tela não diz em que etapa.** O mantenedor que pensa em abrir educação infantil lê "o privado cresceu 5,0%". A infantil privada encolheu no mesmo raio. A demanda já vem por idade, mas a série das matrículas não vem por etapa. | 35005466, num raio de 2 km, de 2023 a 2025. Privadas: total +5,0%, infantil −7,0% (2.183 → 2.031), anos finais +14,0% e médio +8,3%. Públicas: médio −12,6% (1.198 → 1.047) e infantil +1,3%. | P3 |
| DU-05 | atrapalha | **A tela não diz se há menos crianças ou se os alunos mudaram de escola.** As outras redes do município mostram que todas as redes perdem pré-escola. O secretário pergunta se deve fechar turmas, e isso depende de a cidade ter menos crianças. A população por idade só existe para 2022 (Censo Demográfico) e não tem série. | Taubaté, todas as redes: pré-escola −6,3% (7.827 → 7.335) e creche −1,6%. Havia 7.558 crianças de 4 e 5 anos em 2022. Não há nenhum número de 2023 a 2025 para comparar. | P2, P6 |

**Não é achado:**

- **As quatro escolas de Borba "sem pendência" e sem pagamento** (R$ 98.034). A tela mostra a linha e o aviso. O pagamento pode faltar por outros motivos que o FNDE não publica. É dado, não defeito.
- **A cobertura da pré-escola acima de 100% em 2023** (7.827 matrículas para 7.558 crianças de 2022). Há crianças de fora do município e a idade de corte do Censo. A tela da taxa já avisa que é uma taxa bruta (#549).

## O que funciona

- **P1:** a variação da rede ao lado de cada etapa da escola. A EMEI Albertina perde 3,4% no total, menos que a rede (−4,4%).
- **P2:** as outras redes do município, por etapa, e o PDDE retido na prestação de contas da rede.
- **P3:** as públicas do raio por rede, ao lado das privadas, com as fechadas à parte.
- **P4:** a comparação com as matrículas, o repasse e a folha por aluno de cada rede da UF, e o CSV.
- **P5:** o PDDE devido e o pago por dono da pendência, com o aviso de que a coincidência não é causa e o método `pdde-retido-v1` em `/fontes`.
- **P6:** as pautas da rodada DT saem da tela, com o CSV.

## Vereditos

| Persona | Veredito |
|---|---|
| P1 | adotaria (mantido) |
| P2 | adotaria em piloto (mantido) |
| P3 | adotaria, em piloto (mantido). Para decidir a etapa, DU-04 é a pergunta que falta. |
| P4 | adotaria (mantido) |
| P5 | adotaria em piloto (mantido; orienta produto). Para escolher os municípios a fiscalizar, o conselho precisa da DU-01. |
| P6 | adotaria (mantido). DU-01 e DU-03 são pautas que a tela ainda não entrega inteiras. |

## Encaminhamento proposto (pede a aprovação do developer)

| Achado | Proposta |
|---|---|
| DU-01 | Na comparação de redes, um bloco "PDDE retido pela pendência da prefeitura", com a frase da UF ("N prefeituras, X escolas, R$ Y devidos e nada pago no exercício"). Mostra as redes em ordem do valor sem pagar, com o link para a página de cada município, e reaproveita o aviso do `pdde-retido-v1`. O CSV acompanha a tela. |
| DU-02 | No painel da escola, ao lado da evolução por etapa: as escolas públicas a até 1 km que têm a mesma etapa, com a variação de cada uma. A frase fica assim: "na pré-escola, você perdeu 34; as EMEIs vizinhas ganharam 40 e perderam 33". O aviso diz que o Censo não segue o aluno. |
| DU-03 | Na comparação de redes, um seletor de etapa no bloco das matrículas: total, creche, pré-escola, anos iniciais e anos finais. A frase e o filtro "perdeu mais de X%" seguem a etapa escolhida, e o CSV traz as colunas por etapa. |
| DU-04 | No mercado, a evolução das matrículas do raio por etapa, nas privadas e nas públicas, com a frase da etapa ao lado da faixa de idade da demanda. Exemplo: "a infantil privada caiu 7,0% no raio, onde moram N crianças de 0 a 4 anos". |
| DU-05 | Uma série de crianças por município a partir dos nascidos vivos (SINASC/DATASUS, por ano de nascimento). Ao lado das outras redes, ela diria "nasceram X% menos crianças da idade da pré-escola". Depende de uma fonte nova, e o download pede a permissão do developer. O aviso diz que nascido vivo não é morador: as crianças também mudam de cidade. |

## Issues abertas (2026-12-08, com o OK do developer)

| Achado | Issue |
|---|---|
| DU-01 | #797 |
| DU-02 | #798 |
| DU-03 | #799 |
| DU-04 | #800 |
| DU-05 | #801 (depende do download do SINASC, com permissão) |
