---
titulo: A equipe da escola e da rede
modulo: busca
status: parcial
audiencia: [gestor, rede, pesquisador, controle]
relacionadas: [folha-pagamento, escolas, comparar-redes-municipais]
---

# A equipe da escola e da rede

> Módulo: `busca` · Status: 🟡 parcial · Público: gestor, rede, pesquisador, controle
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

- *(planejado, #1116)* Sistema poderá mostrar ao gestor a composição da equipe da escola por função
  e vínculo, ao lado da rede, e quem da equipe trabalha também em outra
  escola.
- *(planejado, #1116)* Sistema poderá mostrar à secretaria a equipe de cada escola, quem está em
  mais de uma escola, quem está só no total da Secretaria e onde uma pessoa da
  rede está lotada.
- Sistema pode contar, por rede municipal, os profissionais com a carga
  horária somada acima de 60 h ou na folha de outro município no mesmo mês,
  como **indício** e não como irregularidade: em público, só as contagens de
  cada rede da UF, na comparação das redes; para a conta da própria rede, os
  nomes, com a carga na rede, a carga somada, as escolas e os outros
  municípios, sem CPF. A pessoa conta uma vez por escola, função e carga (o
  SIOPE repete a pessoa em linhas por fonte). (#1117)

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
