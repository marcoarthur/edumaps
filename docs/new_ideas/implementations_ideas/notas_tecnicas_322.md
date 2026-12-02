# Nota técnica 322: o dinheiro da educação, 2ª leva (#720–#723)

Épico #712, segunda leva. Os PRs foram #737, #738, #740 e #741. Antes deles, a nota 321 fechou a 1ª leva.

## O ponto de partida

A 1ª leva deu à escola e à rede o dinheiro do PDDE. Faltava o dinheiro da educação do **município**: quanto do orçamento foi executado, se os mínimos legais foram cumpridos e quanto a União repassa por aluno frente às redes parecidas. Faltava também um lugar público e igual para todo município, onde o conselho e o cidadão leiam isso.

## O que foi construído

| Issue | PR | Peça |
|---|---|---|
| #720 | #737 | **A execução da educação por subfunção**, pelo SICONFI: a dotação, o empenhado e o liquidado do RREO Anexo 02 (com fallback no RREO Simplificado) e o pago do DCA I-E. O método `execucao-v1` dá a execução baixa (pago abaixo de 70% da dotação no exercício fechado; limite configurável) e a nula (dotação sem empenho). O ano em curso vai até o bimestre, sem alerta. |
| #722 | #738 | **A página pública `/municipio/dinheiro`**, igual para todo município e só com dado público (D7): os repasses federais, o PDDE por rede, a execução, os mínimos e a folha, com a fonte e a data de cada número, PDF e CSV. |
| #721 | #740 | **Os mínimos legais** (MDE 25%, Fundeb 70%, VAAT 50% e 15%) pelo RREO **Anexo 14**, com o método `minimos-v1`. A comparação é com o mínimo legal fixo. |
| #723 | #741 | **O repasse federal por aluno** de todas as redes municipais da UF (o total e a complementação do Fundeb), contra a mediana do porte, e a **marca da Amazônia Legal** pela lista oficial do IBGE (edição 2024). |

## Descobertas da fonte

- **A subfunção vem só pelo nome no RREO.** A linha "FU12 - Demais Subfunções" fecha a soma com o total. O pago, que só o DCA tem, é atribuído à "Demais" pelo resíduo, e o resíduo bateu com o DCA (Taubaté 2024: R$ 10.223.360,32).
- **O Anexo 08 (MDE) não está na API do SICONFI;** quem o gera é o SIOPE. O Anexo 14 traz o "% aplicado", mas só em 17 de 30 municípios da amostra de 2024, porque falta no RREO Simplificado. A complementação pelo SIOPE é a #739.
- **O "% mínimo a aplicar" declarado vem errado:** Taubaté declarou 0,15. Por isso nada é comparado com o mínimo declarado.
- **O "FUNDEB" da CGU (ação 00SB) é a complementação da União.** Conferido contra o DCA em MT (por exemplo, 5104104: R$ 3,7 mi nas duas fontes). No MA, os valores são altos e reais: São José de Ribamar recebeu R$ 355,8 mi em 2025.

## Resultados (base local)

- **Taubaté 2025:** execução baixa na EJA (18,5%) e na administração geral (63,6%); os mínimos foram cumpridos (MDE 25,2%, Fundeb 80,83%).
- **Estado de SP 2025:** MDE 26,34% e Fundeb 83,12%.
- **Nova Russas (CE) 2025:** os quatro mínimos cumpridos, VAAT incluído.
- **O PDDE de Taubaté por rede em 2025:** R$ 1,62 mi nas escolas municipais, mais R$ 343 mil nas estaduais e R$ 35,5 mil em UEx sem escola, é igual ao total das UEx, que é igual à linha PDDE da CGU.
- **Comparação de redes no MA:** as 217 redes no repasse, 181 delas na Amazônia Legal. Imperatriz fica 25,3% abaixo da mediana das 9 redes do porte.

## Decisões

- **O declarado nunca vira verdade:** todo alerta diz que não é a auditoria nem a verificação legal.
- **Ausência nunca é zero:** "sem fonte", "não declarado" e "não carregado" são três estados diferentes e aparecem na tela.
- **Sem comparação com a mediana quando há menos de 3 redes no porte**, para a rede não se comparar consigo mesma.
- **A tabela da folha da comparação de redes ficou intocada.** O repasse entrou numa seção própria, para não mexer no "gasta mais, entrega menos".

## O que deu errado e foi corrigido

- **Os "Baixar CSV" da #717, #719 e #720 não salvavam nada.** O `apiClient.download` devolve o blob e ninguém o entregava ao navegador, e os testes só conferiam a chamada. Agora existe o `salvarDownload`, com teste próprio.
- **Erros vistos na conferência visual:** "1 escolas", a data em formato ISO, "têm a folha de na base" e a mediana "das 1 redes".
- **Uma carga planejada para rodar em paralelo à outra** passaria de 1 req/s na API. Foi refeita para rodar depois.

## Pendências

- **As cargas do país no Docker local:** a da execução está em andamento (2025 já tem 2.779 entes). Os mínimos de 2025 rodam depois dela.
- **#739:** o SIOPE para os mínimos dos municípios pequenos.
- **#724:** a carga do PDDE Info do país e a conferência.
- **O deploy no LXC:** todas as changes estão no roteiro.
