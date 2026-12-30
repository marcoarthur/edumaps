---
titulo: "O mapa da UF"
publico: [comunidade, gestor]
modulo: comunidade
nivel: intermediario
status: ativo
relacionadas: [comparar-redes, contexto-do-ideb, fontes-e-metodologia]
funcionalidade: ../../funcionalidades/analise/mapa-da-uf.md
ultima_revisao: 2026-12-30
---

# O mapa da UF

> **Para quem:** quem planeja ou estuda a educação de um estado e quer ver onde, no mapa, um problema das redes municipais se concentra
> **Tempo de leitura:** ~5 min

## Em 30 segundos

Escolha a UF, a rede (municipal ou estadual) e o indicador. Cada município da UF ganha uma cor pela classe do valor da rede; o vermelho é sempre a classe crítica. Abaixo do título, uma frase diz se a classe crítica se concentra numa região do estado ou está espalhada. A lista dos municípios críticos e a tabela das regiões dizem o mesmo sem depender das cores.

## Passo a passo

1. **Onde ir:** `/uf/mapa`, ou "Ver no mapa da UF" na comparação das redes municipais.
2. **O que escolher:** a UF, a rede, o indicador e, quando houver, a etapa. Na rede estadual, o IDEB tem o ensino médio, e a matrícula vai por etapa; a geração e o PDDE ficam só na rede municipal, porque são do município e da prefeitura. Os filtros ficam no endereço, e o link leva ao mesmo mapa.
3. **O que ver:**
   - o mapa;
   - a legenda, com o número de municípios em cada classe e o "sem dado";
   - a frase da concentração;
   - a tabela das regiões intermediárias;
   - a lista da classe crítica.
4. **O que fazer:**
   - clique num município (no mapa ou na lista) para ver o valor e a base; na rede municipal, o cartão também leva à rede na comparação e ao perfil da rede;
   - "Baixar CSV" e "Baixar GeoJSON" levam os dados para a planilha ou para o seu SIG.
5. **Como saber que deu certo:** o título mostra o indicador, a etapa e o período, e a legenda soma os municípios da UF.

## Entendendo os números

- **As crianças da pré-escola até o último ano nascido:** a variação das crianças de 4 e 5 anos da edição mais recente do Censo até o último ano em que elas já nasceram, pelos nascidos vivos do SINASC. É a ordem de grandeza da demanda que vem, não a matrícula prevista. A mãe é contada no município onde morava no parto, e as crianças mudam de cidade.
- **A geração e a matrícula:** a variação entre a primeira e a última edição do Censo da série.
- **O "além da geração":** a variação da matrícula menos a das crianças da idade, em pontos percentuais. Abaixo de zero, a rede perdeu mais alunos do que a geração encolheu.
- **O IDEB da rede:** a média do IDEB das escolas municipais na edição mais recente, sem ajuste pelo nível socioeconômico dos alunos. Uma rede com poucas escolas tem uma média frágil; o cartão diz quantas escolas entram.
- **O IDEB contra o esperado pelo INSE:** quanto o IDEB da rede está acima ou abaixo do que o nível socioeconômico (INSE) dos seus alunos sugere, em pontos do IDEB. O IDEB de cada rede é o oficial do INEP (a média das escolas só onde o INEP não divulga a rede, e o cartão diz qual). A plataforma traça a reta do IDEB contra o INSE entre as redes da UF e mede a distância de cada rede até ela. A caixa cinza diz quantas redes entram e o R² (quanto o INSE explica das diferenças). **Não é efeito da gestão:** o INSE é um controle só, e o que sobra mistura a gestão com tudo o que ele não mede. A rede precisa de 3 escolas com IDEB e INSE; com poucas escolas, o valor é instável, e o cartão diz quantas entram.
- **O PDDE retido:** a parte do PDDE devido às escolas com pendência da prefeitura que ficou sem pagamento no exercício. O município sem pendência tem uma classe própria (azul), que não é "sem dado". O FNDE não publica o motivo de cada retenção: a tela mostra que a pendência e a falta de pagamento coincidem, sem afirmar que uma causou a outra.
- **O magistério efetivo:** a parte do magistério da rede municipal com vínculo efetivo na folha que o município declarou ao SIOPE, no mês de referência da folha. As classes são fixas pela referência da estratégia 18.1 do PNE (90%): menos de 30%, de 30% a 50%, de 50% a 70%, de 70% a 90% e 90% ou mais. A classe mostra a distância da referência, não diz se a rede cumpre. A rede que declarou a maior parte da folha sem vínculo fica sem dado, e o cartão diz "vínculo incerto". A folha declarada não é o quadro de pessoal: cedidos e comissionados contam como não efetivos. Com menos de 10 pessoas no magistério, o cartão avisa que a base é pequena: uma pessoa muda a parte em mais de 10 pontos.
- **As classes:**
  - as variações têm quebras fixas (−15, −5, +5 e +15%; no "além da geração", −5, −1, +1 e +5 pp), e a mesma cor quer dizer o mesmo em todas as UFs;
  - o IDEB fica em quintis das redes da própria UF: o 1º quintil é o quinto mais baixo da UF, e não um nível absoluto;
  - o cinza é "sem dado", e ausência nunca é zero.
- **A concentração:** a parte dos municípios de cada região geográfica intermediária do IBGE (2017) que está na classe crítica, comparada à parte da UF. A frase destaca a região que chega a 1,5 vez a parte da UF, com ao menos 3 municípios na classe. Contar só os municípios favoreceria as regiões grandes.

## Limitações conhecidas

- Os contornos dos municípios são simplificados (cerca de 500 m) para o mapa abrir rápido. Servem para ver o padrão, não para medir área.
- Na rede estadual, a comparação em tabela e o perfil da rede ainda não existem: o cartão do município leva só ao [contexto do IDEB](contexto-do-ideb.md) da rede estadual no município.
- A matrícula do ensino médio da rede estadual cai muito de 2024 para 2025 em algumas UFs (em SP, de 1,51 para 1,26 milhão), enquanto a educação profissional sobe. Antes de ler a queda como perda de alunos, confira a etapa e a educação profissional.
- Município pequeno tem variação percentual instável: poucas crianças a menos dão uma queda grande. O cartão mostra a base.

## Perguntas frequentes

- **Por que o IDEB usa quintis e a matrícula usa quebras fixas?** O IDEB é um nível, e o que importa é a posição entre as redes da UF. A variação tem um zero com sentido (perde ou ganha), e as quebras fixas o preservam.
- **Como cito o mapa?** Pela versão do método (`mapa-uf-v5`), que está na legenda e em `/fontes`. O IDEB contra o INSE tem a versão própria (`ideb-inse-uf-v2`), na caixa da reta e em `/fontes`.

## Veja também

- [Comparar as redes municipais](comparar-redes.md)
- [Fontes e metodologia](fontes-e-metodologia.md)
- O método do mapa: [`docs/analises/mapa-uf.md`](../../analises/mapa-uf.md)
- Ficha da funcionalidade: [O mapa da UF](../../funcionalidades/analise/mapa-da-uf.md)
