# Avaliação: a que programa do PDDE a escola pode aderir (proposta da #866), de 2026-12-11

A #866 nasceu da consulta simulada do developer a um diretor de escola municipal de capital (EMEF Ary Parreiras, INEP 35053454, SP). O diretor disse que não sabe a que programa a escola pode aderir: "mil e uma regras do MEC". A issue pede, antes de implementar, uma rodada curta com P1, P2 e P5. A rodada foi feita no modo autônomo do developer (2026-12-11), e as decisões foram avisadas pelo Telegram.

- **Avaliaram:** P1 (quem recebe o aponte), P2 (quem faz a adesão da rede) e P5 (para quem o aponte não pode virar promessa nem fundamento).
- **Não se aplica:**
  - **P3:** a rede privada não recebe o PDDE;
  - **P4:** é a regra de um programa aplicada a uma escola, não um dado de pesquisa;
  - **P6:** os apontes são privados da escola e da rede.
- **Material:**
  - a issue #866;
  - o acervo `normas-pdde-v4`, em especial o Anexo I da Res. CD/FNDE nº 8/2026 e o Art. 3º da 16/2024;
  - a verificação na base local (abaixo).
- ⚠️ É uma simulação, e a funcionalidade ainda não existe: a avaliação é da proposta.

## 1. O que a verificação encontrou

| Insumo | Verificação (base local, 2026-12-11) |
|---|---|
| Os critérios no acervo | Estão no texto oficial, mas o **Anexo I da 8/2026 é uma tabela em duas colunas** (a elegibilidade e a priorização lado a lado), e o PDF a embaralha. Ler o critério pelo texto daria a priorização como elegibilidade. **Os critérios têm de ser curados à mão**, com o dispositivo, como a `base:` (#840). |
| O que o Censo confere | Estes critérios saem do Censo: escola ativa e com matrícula; o prédio próprio (`tp_ocupacao_predio_escolar` = 1: 121.610 escolas públicas ativas; alugado: 4.884; cedido: 8.748; sem dado: 2.128); a matrícula da educação especial (`qt_mat_esp`); a escola do campo, indígena ou quilombola (a localização e a localização diferenciada); a EJA; o Conselho Escolar (`in_orgao_conselho_escolar`). |
| O que o PDDE Info confere | A UEx: o CNPJ da UEx no repasse (`cnpj_uex`). Sem repasse com UEx, o dado não diz. |
| O que nenhum dado confere | A adesão da rede às políticas (PNEEI, Novo Pronacampo, PNEERQ, PNEEI-TEE, Pacto da EJA); a lista prévia da Secadi (Res. 8/2026, Art. 5º); o professor com formação em educação especial. |
| O exemplo do diretor | Para o PDDE SRM, a EMEF atende ao que o dado confere: ativa com 613 matrículas, prédio próprio, UEx, 35 matrículas da educação especial. Mas a adesão da rede à PNEEI e a lista prévia não são conferíveis. É o caso **depende**, não "atende". |

## 2. As avaliações

### P1: a diretora (quem recebe o aponte)

**A pergunta dela:** "Vale a pena eu correr atrás deste programa?"

| Id | Achado | Gravidade |
|---|---|---|
| EL-01 | **"Atende" só quando tudo é conferível.** Se falta conferir a adesão da rede, o semáforo é **depende**, com o que falta e quem resolve ("a rede precisa ter aderido à PNEEI: pergunte à secretaria"). Um "atende" que depois não se confirma é pior do que não dizer nada. | bloqueia |
| EL-02 | **O "não atende" diz o critério e encerra a dúvida.** Por exemplo: "o eixo Água, Campo e Agroecologia é para escolas do campo, indígenas e quilombolas; a escola é urbana". É o "não perca tempo" do diretor. | atrapalha |
| EL-03 | **Um aponte só, com os programas dentro.** O aponte lista os programas que a escola **ainda não recebe** e a que pode aderir (atende ou depende); os detalhes ficam recolhidos. Não é um aponte por programa (AS-01). | atrapalha |

**Veredito:** adotaria, com EL-01. A pergunta dela vira uma lista curta, com o critério ao lado.

### P2: o secretário (quem faz a adesão da rede)

| Id | Achado | Gravidade |
|---|---|---|
| EL-04 | **O "depende da rede" é com ele.** Se o aponte diz à escola que depende da adesão da rede, a escola liga para a secretaria. A frase tem de dizer **qual** política, com a norma, para que ele saiba o que responder. | atrapalha |
| EL-05 | **A visão da rede depois.** Ele gostaria de ver quantas escolas da rede atendem a cada programa, para decidir a adesão. Fica para depois da v1: a rede já vê os apontes por escola e sinal (#859). | detalhe |

**Veredito:** adotaria em piloto (mantido).

### P5: o conselheiro e o auditor

| Id | Achado | Gravidade |
|---|---|---|
| EL-06 | **Não é promessa nem direito.** A frase é "pelos critérios que o dado confere, a escola atende a…", nunca "a escola tem direito" e nunca "solicite". A priorização (quem recebe primeiro) não é avaliada: dizer isso no aponte. | bloqueia |
| EL-07 | **Os critérios são versionados e públicos.** O arquivo curado tem versão (`elegibilidade-v1`), citada no aponte e em `/fontes`, com o dispositivo de cada critério. Mudou a norma, muda a versão. | atrapalha |
| EL-08 | **O gate:** nunca "atende" quando a norma exclui. Um conjunto de perfis de escola com o semáforo esperado, no CI. | bloqueia |

**Veredito:** aceitaria como apoio, com EL-06 e EL-08.

## 3. Decisões (modo autônomo, avisadas por Telegram)

1. **Critérios curados à mão** num arquivo versionado (`data_pipeline/normas/elegibilidade.yml`, `elegibilidade-v1`). Cada critério leva o dispositivo e o que o confere: o Censo, o PDDE Info, ou "não conferível pelo dado", com quem resolve.
2. **O semáforo em três estados:**
   - **não atende** quando um critério conferível falha;
   - **depende** quando o que o dado confere passa, mas falta algo não conferível (ou o dado falta);
   - **atende** só se tudo é conferível e passa (EL-01).
3. **Os programas da v1:** os eixos e subeixos do PDDE Equidade 2026 (Res. 8/2026, Anexo I) e o Escola e Comunidade (Res. 16/2024, Art. 3º). O Toda Matemática (24/2025) não traz critério de elegibilidade da escola, além da pendência (já no aponte de pendência, #868).
4. **Um aponte** (`programa_elegivel`), com os programas que a escola não recebeu no último ano com repasse e a que atende ou depende. A frase segue a EL-06.
5. **O gate:** o conjunto de perfis com o semáforo esperado. O erro grave é "atende" indevido.
6. **A visão da rede por programa** (EL-05) fica para depois.
