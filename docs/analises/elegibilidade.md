# A que programa do PDDE a escola pode aderir (método `elegibilidade-v3`)

**Versão dos critérios**: `elegibilidade-v3` (2026-12-15). Issue #866, épico #854.

| Versão | Data | O que mudou |
|---|---|---|
| `elegibilidade-v3` | 2026-12-15 | A adesão da rede às políticas nacionais (#894, AE-02). O critério "a rede tenha aderido a X" passa quando a rede informa a adesão a uma das políticas da lista. Falha quando ela informa que não aderiu a nenhuma. Sem a informação, continua "depende". São sete políticas: a PNEEI, a Educação Ambiental Escolar, o Pacto da EJA, a PNEERQ, a PNEEI-TEE, o Novo Pronacampo e a pactuação do Escola em Tempo Integral. |
| `elegibilidade-v2` | 2026-12-12 | A Mesorregião do Marajó (grupo A do Escola e Comunidade) passa a ser conferida pela mesorregião do IBGE que o próprio Censo Escolar traz na escola. Antes, no Pará, ficava sempre "depende". |
| `elegibilidade-v1` | 2026-12-11 | Os critérios curados do PDDE Equidade 2026 e do Escola e Comunidade. |
**Rodada de personas**: `docs/personas/publicos/avaliacoes/2026-12-11-elegibilidade.md` (EL-01 a EL-08).

## O que é

O assessor do gestor aponta os programas do PDDE que a escola **não recebeu** nos dois últimos exercícios com repasse e a que ela pode aderir. Cada programa vem com:
- os critérios de elegibilidade da norma, cada um com o dispositivo;
- o que confere cada critério: o Censo Escolar, o PDDE Info ou o INSE;
- quem resolve o que o dado não confere.

Não é promessa nem direito: é o critério, para conferir. **A priorização** (quem recebe primeiro quando o recurso não dá para todas) **não é avaliada**.

## Os critérios são curados à mão

Os critérios estão no arquivo `backend/share/elegibilidade.yml`, com a versão. Não são lidos do texto da norma: o Anexo I da Res. CD/FNDE nº 8/2026 é uma tabela em duas colunas (a elegibilidade e a priorização lado a lado), e o PDF a embaralha. Uma leitura automática daria a priorização como elegibilidade.

O arquivo fica no backend (e não com o acervo, em `data_pipeline/normas/`) porque o assessor o lê a cada atualização. Mudou a norma ou o critério: sobe a versão.

## Os programas

| Programa | Norma | Como aderir |
|---|---|---|
| PDDE Equidade: SRM; Água, Campo e Agroecologia; Diversidades (Educação Especial, EJA, Educação do Campo, Educação Escolar Indígena, Educação Escolar Quilombola, Relações Étnico-Raciais, Escolas Sustentáveis) | Res. 8/2026, Anexo I | a lista prévia de escolas elegíveis da Secadi/MEC (Art. 5º): a escola não pede sozinha |
| Escola e Comunidade (grupos A, B e C) | Res. 16/2024, Art. 3º | a secretaria adere no PAR/Simec (Art. 4º) |

O Toda Matemática (Res. 24/2025) não tem critério de elegibilidade da escola além de não ter pendência na prestação de contas, que já é o aponte de pendência (#868). Ficam para versões seguintes o subeixo Educação Bilíngue de Surdos (o EduMaps não lê as turmas bilíngues) e os outros programas.

## O que o dado confere

| Regra | Dado |
|---|---|
| Ativa; ativa e com matrícula | Censo: a situação de funcionamento e a matrícula da educação básica |
| Prédio próprio; próprio ou cedido | Censo: a ocupação do prédio escolar |
| UEx própria ou consorciada | PDDE Info: o CNPJ da UEx no repasse. Sem repasse com UEx, o dado não diz |
| Matrícula da educação especial | Censo: a matrícula da educação especial |
| Oferta de EJA | Censo: a matrícula ou a oferta da EJA |
| Escola do campo, indígena ou quilombola | Censo: a localização (rural) e a localização diferenciada (terra indígena, comunidade quilombola); a educação indígena |
| Conselho Escolar | Censo: o órgão colegiado Conselho Escolar |
| Rede estadual, distrital ou municipal | Censo: a dependência administrativa |
| Nível do INSE | INSE (INEP), a edição mais recente |
| Mesorregião do Marajó | Censo: a mesorregião do IBGE da escola (os 16 municípios do Marajó). Fora do Pará, não; no Pará sem a mesorregião no Censo, "depende" |

**O que nenhum dado confere** fica "depende", com quem resolve:
- a adesão da rede às políticas (PNEEI, Novo Pronacampo, PNEEI-TEE, PNEERQ, o Pacto da EJA, a Política Nacional de Educação Ambiental Escolar, o Escola em Tempo Integral);
- o professor com formação em educação especial;
- a matrícula em tempo integral;
- o indicador de complexidade de gestão.

## O semáforo

- **Não atende:** um critério que o dado confere não é cumprido. O aponte diz qual (EL-02).
- **Depende:** o que o dado confere é cumprido, e falta algo que ele não confere (ou o dado falta).
- **Atende:** todos os critérios são conferíveis e cumpridos (EL-01).
- Com grupos (o Escola e Comunidade), vale o melhor grupo.

**O aponte** lista os programas que a escola atende e os que dependem da adesão da rede ou de dado que o EduMaps não lê. Ficam fora dele o "depende" só por falta de dado (o Censo sem o prédio, a escola sem repasse com UEx) e os que a escola já recebe. Os detalhes ficam recolhidos, com os que não atende à parte.

## As janelas de adesão (#869)

Não há fonte oficial estruturada do calendário de adesão. A rede (para as suas escolas) e a administração do EduMaps (nacional) informam a janela de cada programa, com o link do aviso oficial. O assessor avisa a escola que atende ou depende, com o prazo no fim da janela. Sem janela informada, nada é dito.

## O gate

`backend/share/avaliacao-elegibilidade-v1.yml` traz perfis de escola com o semáforo esperado, conferido à mão contra o texto das normas:
- a escola urbana com educação especial (o caso da consulta do developer);
- a de prédio alugado e a de prédio cedido;
- a indígena e a quilombola urbana;
- a sem UEx, a paralisada e a sem dado;
- a do Pará (o Marajó) e a privada.

**O erro grave é "atende" quando o esperado não é "atende".** O `t/02-models/elegibilidade.t` falha com um grave e confere o semáforo de todos os casos (42 na v2).
