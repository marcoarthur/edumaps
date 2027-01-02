---
titulo: "Área de influência da escola"
publico: [gestor]
modulo: gestor
nivel: basico
status: ativo
relacionadas: [painel-da-escola, ivet]
funcionalidade: ../../funcionalidades/gestor/area-de-influencia.md
ultima_revisao: 2027-01-02
---

# Área de influência da escola

> **Para quem:** diretor ou coordenador que quer entender qual território a plataforma considera como o entorno da escola.
> **Tempo de leitura:** ~4 min

## Em 30 segundos

A área de influência é o entorno da escola usado nas leituras de território.
No painel do gestor, o quadro **Quem mora em volta da escola** responde, a até
1 km (ou 500 m, ou 2 km), quantas pessoas moram ali, a renda média do
responsável pelo domicílio, o analfabetismo e o saneamento (Censo 2022 do
IBGE). Abaixo, os três círculos no mapa, com a população, a densidade e a área
de cada um. No painel da escola, a mesma ideia aparece como o alcance a pé em
15 min e de carro em 45 min. Não é a zona oficial de matrícula.

## Passo a passo

1. **Onde ir:** menu **Gestor**, entre com a sua conta e **Ir para o painel**.
   No **Painel do Gestor**, abra **Escolas parecidas e o entorno** e role até
   **Área de influência**.
2. **Quem mora em volta:** o quadro **Quem mora em volta da escola** começa no
   raio de 1 km (o bairro). A primeira frase diz quantas pessoas moram ali, a
   renda média do responsável pelo domicílio e a parte dos domicílios sem água
   da rede. Abaixo, seis números: a renda, as pessoas de 15 anos ou mais que
   não sabem ler e escrever, e os domicílios sem água da rede, com esgoto
   inadequado, sem coleta de lixo e sem banheiro. Os botões **até 500 m**,
   **até 1 km** e **até 2 km** trocam o raio.
3. **O mapa:** à esquerda, a legenda com um item por círculo: o raio, para que
   ele serve (500 m: o que fica a poucos passos; 1 km: o bairro; 2 km: a
   região), a população e a densidade estimadas e a área em km². Ao lado, o
   mapa com a escola e os círculos. Desmarque um círculo na legenda para
   escondê-lo; o botão **?** ao lado do título explica a área.
4. **No painel da escola:** no mapa de **Localização**, a legenda **Área de
   influência** tem as faixas **15 min a pé** e **45 min de carro**; clique numa
   faixa para ligar ou desligar. Passe o mouse num hexágono para ver a
   população daquele trecho.
5. **Como saber que deu certo:** os círculos aparecem no mapa e, abaixo da
   legenda, uma linha diz quando a área foi calculada, com que Censo Escolar
   (a posição da escola) e com o Censo 2022 do IBGE (a população).

## Entendendo os números

- Os números do entorno vêm do Censo 2022 do IBGE, estimados para a parte de
  cada setor censitário que fica dentro do círculo. A renda é a média mensal
  do responsável pelo domicílio; a renda por pessoa não entra, porque o IBGE
  não a publica por setor.
- **Parte do entorno sem dado:** o IBGE não publica setores com poucos
  domicílios, por sigilo. Quando isso acontece no círculo escolhido, a tela
  avisa quanto da área ficou sem dado, e os números valem para o resto.
- **“—”** quer dizer que não há leitura para aquele raio (n/d). Não é zero
  habitantes: a ausência nunca é zero.
- No mapa de isócrona, um hexágono “sem dado de população” também é falta de
  dado, não área vazia.
- Os anéis se sobrepõem: o de 2 km inclui os de 500 m e 1 km.
- A área de influência **não** é a zona de atendimento ou de matrícula: é um
  recorte para análise.

## Limitações conhecidas

- Se a escola ainda não teve a área calculada, a seção avisa “ainda não foi
  calculada” e não desenha nada — a plataforma não inventa um entorno.
- As leituras de equipamentos (estão em **Equipamentos no entorno**), uso do
  solo, queimada e chuva por círculo ainda não aparecem nesta seção.
- O alcance de 15 min a pé e 45 min de carro é uma estimativa e pode não
  existir para todas as escolas; sem ele, a legenda de faixas não aparece.
- A área não é recalculada quando você abre a página; a data do cálculo fica
  na linha abaixo da legenda.

## Privacidade

- O desenho da área por escola só aparece para o gestor da própria escola
  (sem entrar, a seção pede login). Não é dado público.
- Os números são agregados do Censo; nenhum endereço ou pessoa é exibido.

## Perguntas frequentes

- **É a zona de matrícula?** Não. É um recorte analítico, não um critério
  oficial de matrícula.
- **Por que aparece “—” num raio?** Não há leitura do Censo para aquele
  entorno. Trate como “não disponível”, nunca como zero.
- **Posso mudar o tamanho dos raios?** Não. Os raios são fixos e iguais para
  todas as escolas, para que as leituras sejam comparáveis.

## Veja também

- [Painel da escola](painel-da-escola.md)
- [IVET](ivet.md)
- [Glossário](../_glossario.md)
- Ficha da funcionalidade: [Área de influência](../../funcionalidades/gestor/area-de-influencia.md)
