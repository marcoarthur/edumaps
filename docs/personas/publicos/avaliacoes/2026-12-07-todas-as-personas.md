# Avaliação: rodada com todas as personas, de 2026-12-07

Rodada pedida pelo developer depois do ciclo de #778 a #782 (nota 327), com as seis personas sobre os dados locais atuais. As personas usaram as telas entregues nesse ciclo:

- a declaração fora do plausível (`minimos-v3`);
- a situação das escolas municipais no FNDE na página pública;
- a evolução das matrículas da escola e da rede;
- o total do mercado privado do raio;
- o dinheiro dos municípios na base de análise.

- **Avaliaram:** P1, P2, P3, P4, P5 e P6.
- **Material:**
  - a página pública do dinheiro de Santa Rosa do Purus/AC (1200435);
  - o painel da escola e o painel da rede de Taubaté (3554102);
  - o mercado de 35005466 (São José dos Campos), em 1 km e 2 km;
  - a comparação de redes de SP;
  - a base de análise (o bloco do dinheiro dos municípios de SP em 2025).

  O material inclui também as ajudas e as fichas.
- ⚠️ É uma simulação, não substitui usuários reais.

## Achados

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| DT-01 | atrapalha | **A página diz que há pendência da prefeitura, mas não diz quanto dinheiro a escola deixou de receber.** O conselheiro e o jornalista leem quantas escolas têm pendência da EEx/EM. Não ficam sabendo que essas escolas ficaram sem o PDDE do ano, nem de quanto. O FNDE publica o valor devido a cada escola, e a carga guarda esse valor, mas nenhuma tela o lê. | 2025 (carga de 2026-12-02, pagamentos até 2025-12-31): 652 escolas municipais com pendência da EEx/EM em 73 municípios, com **R$ 5,12 milhões devidos e R$ 0 pagos**. Entre as 106.176 sem pendência, 94% receberam. Em Santa Rosa do Purus/AC: 47 escolas, **R$ 247.072 devidos e nada pago**. A tela só mostra que a rede municipal não aparece entre os repasses de 2025. Em 2024: 1.829 linhas com pendência e sem pagamento, R$ 7,8 milhões. | P5, P6, P2, P1 |
| DT-02 | atrapalha | **A rede e a escola perdem alunos, mas a tela não diz para onde eles foram.** O secretário pergunta se os alunos foram para a privada ou para a estadual, ou se a cidade tem menos crianças. A diretora pergunta se ela perde mais que a rede. O painel da rede mostra só a rede municipal, e o da escola só a escola. | Taubaté, de 2023 a 2025: a rede municipal perdeu 4,4% no total. No fundamental, a municipal perdeu 3,3% (28.430 → 27.493) e a privada ganhou 1,5% (9.192 → 9.331). Na infantil, a municipal perdeu 1,9% e a privada 10,7%. A EMEI Albertina (237 → 229) não aparece ao lado da rede. | P2, P1 |
| DT-03 | atrapalha | **A comparação de redes não tem a evolução das matrículas.** O jornalista pergunta quais redes da UF mais perdem alunos. A pesquisadora pergunta se quem perde alunos é quem recebe menos por aluno. A comparação traz o dinheiro e o IDEB, mas não a série do Censo que já está carregada. | SP: 465 das 645 redes municipais perderam matrículas de 2023 a 2025, com a UF em −2,3%. Oito redes com mais de mil alunos perderam mais de 10%. Nenhuma tela lista essas redes. | P6, P5, P4 |
| DT-04 | atrapalha | **O mercado do raio não mostra a série das escolas públicas.** O mantenedor vê que o privado cresce no raio, mas não sabe se esse crescimento vem da escola pública em volta (alunos que migram) ou de mais crianças. A leitura mostra as públicas só na edição atual. | 35005466, num raio de 2 km: as privadas foram de 16.427 para 17.247 (+5,0%), e as 10 públicas do raio de 4.495 para 4.164 (−7,4%). As públicas perderam 331 alunos, e as privadas ganharam 820. | P3 |

**Não é achado:**

- **A base de escolas sem a série das matrículas** (P4). Afeta só o CSV, e a pergunta já tem resposta nos painéis. Entra como detalhe.
- **A escola 35005466 sem a série no painel.** A escola está paralisada (situação 2) e não tem matrícula no Censo. O vazio é dado.

## O que funciona

- **P1:** a série da própria escola por etapa, com a variação e o aviso de base pequena.
- **P2:** o painel da rede com as escolas que mais ganharam e mais perderam alunos.
- **P3:** o total do mercado privado do raio, com as escolas que entraram e as que fecharam.
- **P4:** o CSV do dinheiro por município, que bate com a comparação. Com o `codigo_ibge`, ele se junta ao contexto do IDEB das redes, na mesma base.
- **P5:** a declaração fora do plausível sai das contagens e continua visível, com o valor.
- **P6:** a pendência da prefeitura na página pública, com a lista das escolas.

## Vereditos

| Persona | Veredito |
|---|---|
| P1 | adotaria (mantido) |
| P2 | adotaria em piloto (mantido) |
| P3 | adotaria, em piloto (mantido) |
| P4 | adotaria (mantido) |
| P5 | adotaria em piloto (mantido; orienta produto). Para o conselho, DT-01 é a pergunta que falta: a prefeitura custou à escola. |
| P6 | adotaria (mantido). DT-01 e DT-03 são pautas prontas, que a tela ainda não entrega. |

## Encaminhamento proposto (pede a aprovação do developer)

| Achado | Proposta |
|---|---|
| DT-01 | Ao lado da situação das escolas no FNDE, na página pública, no PDDE da rede e na prestação de contas: o valor devido e o valor pago no exercício, e quanto ficou sem pagar nas escolas com pendência da prefeitura. Exemplo: "47 escolas com pendência da prefeitura: R$ 247.072 devidos em 2025, nada pago". A tela deve avisar que o FNDE não diz o motivo de cada pagamento retido. Ela mostra a coincidência entre a pendência e a falta de pagamento, sem afirmar causa. |
| DT-02 | No painel da rede, a série das outras redes do município: estadual, privada e o total do município, com a mesma variação. No painel da escola, a variação da rede ao lado da variação da escola. |
| DT-03 | Na comparação de redes, a evolução das matrículas de cada rede (primeira e última edição, com a variação) e um filtro por "perdeu mais de X%". O CSV acompanha a tela. |
| DT-04 | Na vista "Evolução das matrículas" do mercado, uma linha com o total das públicas do raio por edição, e a frase "as públicas do raio perderam/ganharam X% no mesmo período". |

## Issues abertas (2026-12-07, com o OK do developer)

| Achado | Issue |
|---|---|
| DT-01 | #788 |
| DT-02 | #789 |
| DT-03 | #790 |
| DT-04 | #791 |

As quatro foram entregues em 2026-12-07 (PRs #792 a #795); o fechamento está em [`../ciclos/2026-12-07-rodada-dt.md`](../ciclos/2026-12-07-rodada-dt.md) e na nota técnica 328.
