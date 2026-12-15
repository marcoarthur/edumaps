# Avaliação: o Fundeb na pauta, de 2026-12-15

Rodada pedida pelo developer ("nova rodada de curadoria"), logo depois da PR #904, que mostra o Fundeb inteiro do exercício na página pública. A pergunta: **quanto do Fundeb de cada município vem da União, e quais municípios dependem mais dela?** A P6 quer a pauta; a P4 quer saber se o número se cita e com que precisão.

- **Avaliaram:** P6 (a jornalista de dados) e P4 (a pesquisadora).
- **Não se aplica:**
  - P1: a escola não lê o Fundeb do município;
  - P2 e P5: a mesma informação já foi avaliada na rodada CS (o documento do conselho);
  - P3: a rede privada não recebe Fundeb.
- **Material:**
  - a página pública do dinheiro da educação no município, com o CSV (Salvador);
  - a comparação das redes municipais;
  - a base de análise;
  - a base local (2026-12-15), com as medições abaixo.
- ⚠️ É uma simulação, não substitui usuários reais.

## Medições

**1. De onde vem o Fundeb inteiro, por exercício (municípios com o RREO do 6º bimestre).**

| Exercício | Com RREO fechado | Com o percentual do Fundeb declarado | Com a receita do DCA |
|---|---|---|---|
| 2024 | 5.524 | 3.846 | 139 |
| 2025 | 5.531 | 3.665 | 138 |

- O total sai do DCA (a receita realizada) em cerca de 2,5% dos municípios. No resto, é a base calculada do RREO.
- Cerca de um terço dos municípios não declarou o percentual e fica sem o total ("—").

**2. O calculado contra o DCA, onde há os dois.** A diferença é a base calculada sobre a receita do DCA.

| Exercício | Municípios | Mediana | Até 2% | Mais de 10% | Faixa |
|---|---|---|---|---|---|
| 2024 | 68 | 0,0% | 54 | 5 | −51% a +7% |
| 2025 | 67 | −3,0% | 25 | 7 | −93% a +21% |

**3. A pauta entre municípios.**

- A comparação das redes municipais traz a complementação da União por aluno, mas só no ano em que há folha carregada. Na Bahia, na base local, ela não lista rede nenhuma.
- A base de análise diz que a receita do Fundeb "não está na base".
- O Fundeb inteiro só existe município a município, na página de cada um.

**4. O CSV da página pública (Salvador).**

- Funciona: a complementação vem com o rótulo novo ("parte do Fundeb").
- Falta a linha do Fundeb inteiro (só há o percentual dos 70%).

**5. O método.**

- A tela diz "calculado do declarado" e dá a fonte.
- A versão do método dos mínimos continua `minimos-v3`: o cálculo novo não subiu a versão, não está no histórico e não está em `docs/analises/minimos-fontes.md`.

## Achados

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| FU-01 | atrapalha | **Não há visão entre municípios do Fundeb inteiro e da parte da União.** A pauta "quem depende mais da União" pede uma tabela por UF, e o total só existe página a página. | Medição 3. | P6, P4 |
| FU-02 | atrapalha | **O Fundeb calculado entrou sem versão do método e sem a precisão medida.** Onde há DCA, 2024 bate e 2025 diverge (7 de 67 municípios a mais de 10%). A tela não diz quanto o cálculo pode errar, e quem cita não tem a versão. | Medições 2 e 5. | P4, P6 |
| FU-03 | detalhe | **O CSV da página pública não traz o Fundeb inteiro.** A tela mostra; o arquivo não. | Medição 4. | P6 |

**Não é achado:** **o terço dos municípios sem o total.** O município não declarou o percentual no RREO, e a tela mostra "—", nunca zero. É ausência de dado. A carga da receita do Fundeb (RREO) cobriria parte disso, mas precisa da permissão de download.

## O que funciona

- **P6:**
  - a frase do Fundeb se cita como está ("O Fundeb de 2025: R$ … , dos quais R$ … de complementação da União");
  - o rótulo do repasse no CSV diz que a complementação é parte do Fundeb.
- **P4:**
  - o cálculo é marcado, tem a fonte e não sai com percentual fora do plausível.

## Vereditos

| Persona | Veredito |
|---|---|
| P6 | adotaria (mantido); a pauta entre municípios espera o FU-01 |
| P4 | adotaria (mantido), com a condição do FU-02 para citar o calculado |
| P1, P2, P3, P5 | não se aplica |

## Encaminhamento

**Issues abertas com a aprovação do developer (15/12):** #906 (FU-01), #905 (FU-02) e #907 (FU-03).

### O que se propôs

1. **FU-02, a versão e a precisão do calculado (primeiro, é o menor):**
   - subir para `minimos-v4`, com a linha no histórico;
   - documentar em `minimos-fontes.md` a conta e a comparação com o DCA (as medições 2);
   - na tela, a frase "o calculado difere do DCA em até 2% em X de Y municípios com os dois (exercício N)", gerada da base.
2. **FU-01, o Fundeb por município numa tabela da UF:** na comparação das redes municipais (ou numa coluna da base de análise), por município:
   - o Fundeb inteiro e a origem (DCA ou calculado);
   - a complementação da União e a parte dela no Fundeb;
   - o valor por matrícula;
   - CSV com a fonte por linha.
3. **FU-03, a linha no CSV:** "Fundeb do exercício" com o valor, a marca "calculado do declarado" quando for o caso e a fonte.
