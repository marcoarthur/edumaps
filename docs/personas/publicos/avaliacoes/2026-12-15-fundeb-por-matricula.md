# Avaliação: o Fundeb por matrícula, de 2026-12-15

Rodada no modo autônomo, sobre a tabela "O Fundeb das redes municipais" que acabou de entrar (#906, PR #908). A pergunta da P2 e da P5: **o Fundeb por matrícula da minha rede se compara com o das outras?**

- **Avaliaram:** P2 (a secretaria, que compara a rede com as do porte) e P5 (o auditor, que procura a rede fora da curva).
- **Não se aplica:**
  - P1: não lê o Fundeb;
  - P3: não recebe Fundeb;
  - P4 e P6: avaliaram a tabela na rodada FU; o achado também vale para elas e entra na issue.
- **Material:**
  - a comparação das redes municipais (SP e BA), com a seção do Fundeb;
  - o Censo Escolar 2025 na base local.
- ⚠️ É uma simulação, não substitui usuários reais.

## Medições

**1. O que o Fundeb do município paga.** O Fundeb do município é distribuído pelas matrículas da rede municipal **e** das instituições conveniadas com o município (creches e pré-escolas comunitárias, confessionais e filantrópicas). No Censo 2025, as privadas em parceria com o poder público são:

| Parceria com | Escolas | Matrículas |
|---|---|---|
| o município | 7.507 | 958.454 |
| o estado | 1.147 | 167.350 |
| o estado e o município | 1.011 | 90.841 |

**2. O denominador da tabela.** A tabela divide o Fundeb e a complementação pelas matrículas só das escolas municipais.

| Redes | Quantas |
|---|---|
| Com as conveniadas do município acima de 10% das matrículas municipais | 268 |
| Acima de 25% | 52 |

- São Paulo capital: 287 mil matrículas em parceria (com qualquer esfera) contra 703 mil municipais (41%).
- Nessas redes, o Fundeb por matrícula e a complementação por matrícula saem **superestimados**. A tabela ordena pela complementação por matrícula, então elas sobem no ranking.

**3. O que funciona.** O filtro de porte vale para a tabela do Fundeb. A parte da União fica "—" sem o DCA (na Bahia, em todas), e a nota diz por quê.

## Achados

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| FR-01 | atrapalha | **O "por matrícula" do Fundeb ignora as conveniadas com o município.** Em 268 redes, o Fundeb e a complementação por matrícula ficam superestimados, e a ordem da tabela muda. | Medições 1 e 2. | P2, P5, P4, P6 |

**Não é achado:** o peso das matrículas (os fatores de ponderação do Fundeb) e o Censo do ano anterior que a distribuição usa. O "por matrícula" é uma aproximação, e a nota da tabela passa a dizer isso. Refazer a distribuição do FNDE é outro método.

## Vereditos

| Persona | Veredito |
|---|---|
| P2 | adotaria em piloto (mantido) |
| P5 | adotaria em piloto (mantido) |
| P1, P3, P4, P6 | não se aplica (P4 e P6 entram na issue) |

## Encaminhamento (modo autônomo, decisão recomendada)

**FR-01 vira issue e correção (#911):**
- o denominador do "por matrícula" do Fundeb passa a ser as matrículas que o Fundeb do município paga: a rede municipal mais as conveniadas com o município (parceria municipal ou estadual e municipal);
- a tabela e o CSV mostram as duas contagens;
- a nota diz que é uma aproximação (sem os fatores de ponderação).

O repasse por aluno do #723 tem o mesmo denominador. Fica registrado na issue, fora do escopo.
