---
titulo: A equipe da escola e da rede
modulo: busca
status: ativo
audiencia: [gestor, rede, pesquisador, controle]
relacionadas: [folha-pagamento, escolas, comparar-redes-municipais]
---

# A equipe da escola e da rede

> Módulo: `busca` · Status: 🟢 ativo · Público: gestor, rede, pesquisador, controle
>
> Antes chamada "Busca de pessoas". Nome e escopo decididos pelo developer em
> 2026-12-30, depois da rodada BP de personas.

## Resumo

Capacidade planejada de mapear a equipe da escola e da rede pela folha de
pagamento que o município declara ao SIOPE: a composição por função e vínculo,
quem trabalha em mais de uma escola e, por rede, o indício de acúmulo de
cargos.

## Para quem

- **Gestor da escola:** a equipe dele e quem a divide com outra escola.
- **Secretaria (conta da rede):** a equipe de cada escola e onde cada pessoa
  está lotada.
- **Pesquisa e controle:** a composição e o indício de acúmulo em contagens,
  comparáveis entre as redes da UF.

## O que o sistema permite

- Sistema pode mostrar ao gestor a equipe da escola pela folha do SIOPE, por
  função (magistério, auxiliar, apoio e administração) e vínculo (efetivo,
  temporário, outro), com a parte de temporários ao lado da rede, e quem da
  equipe trabalha também em outra escola da rede, com a outra escola. (#1116)
- Sistema pode mostrar à secretaria a equipe de cada escola da rede, quantas
  pessoas estão em mais de uma escola e quantas estão só no total da
  Secretaria, e achar pelo nome onde uma pessoa da rede está na folha: só
  dentro da rede da conta, sem CPF e sem contato. (#1116)
- Sistema pode mostrar a parte de efetivos no magistério e nos não docentes de
  cada rede, ao lado da referência do PNE (90% e 50%): em público, na
  comparação das redes da UF; na conta da rede, no alto da equipe das escolas.
  (#1121)
- Sistema pode mostrar a equipe da escola em público, só em contagens, na
  folha da escola (a composição, a parte de temporários ao lado da rede e
  quantas pessoas estão em outra escola), e levar as mesmas contagens à base
  de análise. (#1122)
- Sistema pode contar, por rede municipal, os profissionais com a carga
  horária somada acima de 60 h ou na folha de outro município no mesmo mês,
  como **indício** e não como irregularidade: em público, só as contagens de
  cada rede da UF, na comparação das redes; para a conta da própria rede, os
  nomes, com a carga na rede, a carga somada, as escolas e os outros
  municípios, sem CPF. A pessoa conta uma vez por escola, função e carga (o
  SIOPE repete a pessoa em linhas por fonte). (#1117)
- Sistema pode entregar à conta da rede a lista do acúmulo e a equipe das
  escolas em CSV, com o que a tela mostra, para o RH conferir antes do envio
  ao SIOPE; sem CPF nem contato. (#1151)

## O que o sistema não faz

- **Não busca pessoas pelo nome entre escolas e municípios em público.** A
  busca pelo nome fica no escopo da conta: a escola vê a dela, a rede vê a
  dela. Em público, só as contagens.
- **Não guarda nem mostra contato** (telefone, e-mail) de profissionais. O
  contato entre escolas segue pela escola.
- Não exibe CPF.

## Valor

Planejar o horário e a equipe, corrigir a folha antes do próximo envio ao
SIOPE e ver o indício de acúmulo antes do tribunal, sem criar um índice de
pessoas.

## Relacionadas

- [Folha de pagamento](../analise/folha-pagamento.md)
- [Busca de escolas](escolas.md)
- [Comparar as redes municipais da UF](../analise/comparar-redes-municipais.md)
