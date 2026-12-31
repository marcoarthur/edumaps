---
titulo: O mapa da UF
modulo: analise
status: ativo
audiencia: [secretaria-estadual, secretaria-municipal, pesquisador, terceiro-setor, comunidade]
relacionadas: [comparar-redes-municipais, contexto-do-ideb, dinheiro-da-educacao-municipio]
---

# O mapa da UF

> Módulo: `analise` · Status: 🟢 ativo · Público: `secretaria-estadual, secretaria-municipal, pesquisador, terceiro-setor, comunidade`

## Resumo

Sem login, os municípios de uma UF coloridos por um indicador da rede municipal ou da rede estadual. O mapa mostra **onde** um problema se concentra no estado, e diz se uma região se destaca. A tabela da comparação de redes mostra cada município; o mapa mostra o padrão regional.

## Para quem

- **Núcleos de avaliação e planejamento das secretarias estaduais e das grandes capitais:** a primeira pergunta deles é regional ("onde, no estado?").
- **Secretarias municipais:** veem a sua rede entre as vizinhas.
- **Pesquisa e terceiro setor:** a pauta regional, com o CSV e o GeoJSON para o próprio SIG.

## O que o sistema permite

- **Colorir os municípios da UF** por um indicador:
  - as crianças da idade da pré-escola até o último ano já nascido;
  - as crianças da idade (a geração) da creche e da pré;
  - a variação da matrícula da rede municipal, no total e por etapa;
  - a matrícula "além da geração";
  - o IDEB da rede, nos anos iniciais e finais;
  - o IDEB da rede contra o esperado pelo INSE dos alunos, com a reta das redes da UF, o n e o R² (#825);
  - a parte do PDDE retida sem pagamento;
  - a parte do magistério que é efetiva na folha, pela referência do PNE (#1133).
- **Ver a rede estadual:** o IDEB das escolas estaduais de cada município (anos iniciais, anos finais e ensino médio) e a variação da matrícula da rede estadual, e o IDEB dela contra o esperado pelo INSE. A geração, o "além da geração" e o PDDE são do município e da prefeitura, e ficam na rede municipal.
- **Ler a classificação declarada:**
  - as variações têm quebras fixas em torno de zero, e "perde" e "ganha" não dependem da UF;
  - o IDEB fica em quintis das redes da UF;
  - o PDDE tem as faixas da parte retida, e o município sem pendência numa classe própria;
  - o magistério efetivo tem as classes fixas pela referência do PNE (90%), e a rede de vínculo incerto fica sem dado;
  - a legenda mostra o n de cada classe e o "sem dado".
- **Ver a concentração regional:** a frase diz se a classe crítica se concentra numa região geográfica intermediária do IBGE, quando a parte dos municípios da região chega a 1,5 vez a da UF, ou se está espalhada. A tabela mostra todas as regiões.
- **Usar sem depender das cores:** a lista dos municípios da classe crítica, do pior ao menos pior.
- **Abrir a rede:** o clique no município mostra o valor e a base; na rede municipal, leva à rede na comparação e ao perfil da rede; nas duas redes, leva ao contexto do IDEB da rede no município (o território das escolas, #826).
- **Exportar:** o CSV (com o código do IBGE e a região) e o GeoJSON (os valores e as classes nas propriedades).
- **Citar** a versão do método (`mapa-uf-v5`, e a do IDEB contra o INSE, `ideb-inse-uf-v2`) em `/fontes`.

## Valor

O núcleo estadual decide política por região: onde abrir ou fechar turmas, onde concentrar o apoio pedagógico, onde cobrar a prestação de contas. Uma lista de 645 municípios esconde isso. Em SP:
- a região de São Paulo tem 48% das redes no quintil mais baixo do IDEB dos anos iniciais, contra 23% na UF;
- em MG, a de Teófilo Otoni tem 60%.
