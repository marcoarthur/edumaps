# Avaliação: rodada com todas as personas, de 2026-12-09

Rodada pedida pelo developer depois do ciclo da rodada DU (#797 a #801, nota 329), com as seis personas sobre os dados locais atuais. As personas começaram pelas telas entregues nesse ciclo:

- a lista das prefeituras com o PDDE retido, na UF e no país;
- as escolas públicas vizinhas na mesma etapa, no painel da escola;
- as matrículas das redes por etapa, na comparação;
- a série do mercado do raio por etapa;
- as crianças da idade da creche e da pré-escola (nascidos vivos do SINASC), nas outras redes do município.

- **Avaliaram:** P1, P2, P3, P4, P5 e P6.
- **Material:**
  - o painel público da EMEI Albertina Lindegger (35211576), com as vizinhas a 1 km e a 2 km;
  - o painel da rede de Taubaté (3554102), com as outras redes e as crianças da idade;
  - o mercado de 35005466 (São José dos Campos) a 2 km, por etapa;
  - a comparação de redes de SP por etapa;
  - a lista das prefeituras com o PDDE retido em AM e no país;
  - `/fontes`, com o cartão do SINASC.

  O material inclui também as ajudas e as fichas.
- ⚠️ É uma simulação, não substitui usuários reais.

## Pendências da rodada anterior

As cinco telas da rodada DU respondem as perguntas que as originaram:
- DU-01: no país, 73 prefeituras, 646 escolas e R$ 5,1 milhões retidos em 2025. No AM são 3 prefeituras e R$ 1,23 milhão, nada pago;
- DU-02: a EMEI Albertina perdeu 34 alunos na pré, e as EMEIs a 1 km ganharam 40 (3 escolas) e perderam 33 (1);
- DU-03: em SP, a pré-escola das redes municipais cai 7,9%, e os anos iniciais crescem 1,4%;
- DU-04: a 2 km de 35005466, o privado cresce 5%, e a pré-escola privada cai 13,8%;
- DU-05: em Taubaté, as crianças da idade da pré caíram 8,1%, e as matrículas de todas as redes 6,3%.

Nenhuma volta como achado.

## Achados

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| DV-01 | atrapalha | **As crianças dos próximos anos já nasceram, e a tela mostra só o passado.** O secretário pergunta quantas turmas de pré vai precisar, e o mantenedor pergunta se a demanda da infantil vai cair na cidade. A coorte da pré-escola de 2026 a 2029 já está nos nascidos vivos (abril de Y−6 a março de Y−4), mas a tela para na edição de 2025. O mercado mostra as crianças do raio só no Censo 2022. | Taubaté, crianças da idade da pré: 7.295 em 2025, 6.962 em 2026, 6.814 em 2027, 6.693 em 2028 e 6.436 em 2029 (−11,8%; a de 2029 com dado preliminar). São José dos Campos: −13,3% de 2025 a 2029. SP inteiro: −14,1%. | P2, P3, P1 |
| DV-02 | atrapalha | **A comparação de redes por etapa não tem a geração ao lado.** A pesquisadora e o jornalista leem "a pré-escola das redes municipais de SP cai 7,9%" sem saber que a geração do estado caiu 8,1%. A tela não diz quais redes perdem mais alunos que crianças, a pergunta que separa a natalidade da perda para outras redes. | SP, pré-escola, de 2023 a 2025: as redes municipais −7,9%, todas as redes −5,8%, as crianças da idade −8,1%. Das 140 redes municipais com mil alunos ou mais na pré, 11 perdem mais de 5 pontos além da geração (Itupeva −7,8% com a geração +0,8%; Mogi das Cruzes −12,0% com −5,3%; São José dos Campos −16,2% com −9,5%), e 24 perdem menos. | P4, P6, P5 |
| DV-03 | atrapalha | **O painel público da escola não tem as crianças da idade.** A geração aparece só nas outras redes do município, no painel da rede, com login. A diretora e o jornalista veem a escola e a rede, mas não a cidade. | EMEI Albertina, pré-escola de 2023 a 2025: a escola −25,6%, a rede municipal −5,7%, as crianças da idade de Taubaté −8,1%. A escola perde três vezes a geração, e a tela pública não mostra o terceiro número. | P1, P6 |
| DV-04 | atrapalha | **A lista do PDDE retido mostra só a pendência mais recente, e a prefeitura que regularizou some com o atrasado.** O conselheiro pergunta se as prefeituras com pendência pagaram depois. A lista usa o último registro de cada escola: quando a pendência de 2024 acaba em 2025, a prefeitura sai da lista, e a tela não diz se o dinheiro retido chegou. | 2024: 59 prefeituras, 780 escolas com pendência da EEx, R$ 9,12 milhões devidos e R$ 1,30 milhão pagos no exercício. Nenhuma tem pendência em 2025, e as linhas de 2024 (carga de 02/12/2026) seguem sem o pagamento. 2025: 73 prefeituras, nenhuma delas entre as de 2024. | P5, P6 |

**Não é achado:**

- **692 nascidos sem município** (código `UF0000`, município ignorado). São 0,003% do total. O log da carga lista os códigos, e eles não entram em nenhum município.
- **A creche com metade das crianças da idade matriculada** (Taubaté: 7.189 matrículas para 13.250 crianças de 0 a 3 anos). A creche não é obrigatória, e a taxa de atendimento e as vagas para a meta já têm tela própria (#533, #547).
- **O nascido não é o morador.** A tela já diz isso no aviso dos nascidos.

## O que funciona

- **P1:** as vizinhas na mesma etapa. Na pré, a EMEI Albertina perdeu 34, e as EMEIs a 1 km ganharam 40 e perderam 33.
- **P2:** as crianças da idade ao lado das matrículas de todas as redes. Em Taubaté, a queda da pré acompanha a geração.
- **P3:** o quadro do mercado por etapa, com a frase da divergência.
- **P4:** a etapa na comparação, com o CSV, e o método dos nascidos em `/fontes`.
- **P5:** a lista das prefeituras que seguram o PDDE, com o exercício de cada escola e a linha do país.
- **P6:** as três pautas da rodada DU saem da tela, com fonte e CSV.

## Vereditos

| Persona | Veredito |
|---|---|
| P1 | adotaria (mantido) |
| P2 | adotaria em piloto (mantido). Para planejar as turmas, falta a DV-01. |
| P3 | adotaria, em piloto (mantido) |
| P4 | adotaria (mantido) |
| P5 | adotaria em piloto (mantido; orienta produto). Para cobrar o atrasado, falta a DV-04. |
| P6 | adotaria (mantido). A DV-02 evita que a matéria acuse a rede pela natalidade. |

## Encaminhamento proposto (pede a aprovação do developer)

| Achado | Proposta |
|---|---|
| DV-01 | Ao lado das crianças da idade, as edições seguintes cuja coorte já nasceu (a pré até 2029; a creche até onde a coorte estiver completa), com a frase "nasceram X crianças da idade da pré-escola de 2029, Y% menos que as de 2025". No painel da rede e no mercado (pelo município da unidade). O aviso diz que é a geração, não a matrícula prevista, e marca o preliminar. |
| DV-02 | Na comparação de redes, com a etapa creche ou pré-escola, a variação das crianças da idade de cada município ao lado da variação das matrículas, a frase da UF ("as redes perdem 7,9%; as crianças da idade caíram 8,1%") e o filtro "perde mais que a geração". O CSV acompanha a tela. |
| DV-03 | No painel público da escola, na linha da creche e da pré, as crianças da idade do município ao lado da variação da rede. Exemplo: "a escola −25,6%; a rede −5,7%; as crianças da idade em Taubaté −8,1%". O aviso dos nascidos vai junto. |
| DV-04 | Na lista do PDDE retido, um seletor de exercício (2024, 2025), cada um com as pendências daquele ano e o devido e o pago do ano. A frase diz quantas prefeituras do exercício anterior saíram da lista sem o pagamento do atrasado. O aviso do `pdde-retido-v1` vai junto. |

## Issues abertas (2026-12-09, com o OK do developer)

| Achado | Issue |
|---|---|
| DV-01 | #807 |
| DV-02 | #808 |
| DV-03 | #809 |
| DV-04 | #810 |
