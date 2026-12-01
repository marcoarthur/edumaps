# Reavaliação: P5 confere se a entrega menor das redes de MT se repete (2026-11-30)

19ª rodada da P5 (órgãos de controle e conselhos), orientando produto
(linha institucional). O achado da anterior (18ª) foi entregue: QG-20 →
#681 (#682).

- **Avaliou:** só a P5, na pergunta da linha institucional.
- **Material:** o quadro "gastam mais e entregam menos" de MT nos anos
  iniciais, depois do #681 (o resultado e o núcleo antes do método). Os
  números de outras edições do IDEB foram tirados da base, não da tela.
- **O que ele faria:** antes de propor a fiscalização das três redes do
  núcleo, o auditor confere se o resultado é estrutural. Uma fiscalização
  não se abre por um número de um ano só.
- ⚠️ Simulação: não substitui um auditor de verdade.

## O que ele fez

1. **O gasto em outro ano.** O filtro "Ano da folha" oferece 2026 e 2025.
   Em 2026 só Cuiabá tem folha, com 2 meses. Na base, MT só tem a folha
   inteira de 2025. Por isso não dá para saber se o gasto alto se repete.
   É uma lacuna de carga, e a tela já diz quantas redes têm folha no ano.
2. **A entrega em outras edições.** O quadro usa o IDEB de 2023, e a base
   tem as edições de 2017, 2019 e 2021. Para as 5 redes marcadas nos anos
   iniciais, ele compara cada edição com o 1º quartil das redes do mesmo
   porte (os portes de hoje):

   | Rede | Abaixo do 1º quartil do porte |
   |---|---|
   | Poconé | 2017, 2019 e 2023 (sem nota em 2021) |
   | Porto Alegre do Norte | 2019, 2021 e 2023 (sem nota em 2017) |
   | Santa Terezinha | 2017, 2019 e 2023 (sem nota em 2021) |
   | Santa Cruz do Xingu | 2021 e 2023; em 2017 e 2019, no corte (5,0 e 5,1) |
   | General Carneiro | 2019 e 2023; acima em 2017 e 2021 |

   Duas das três redes do núcleo têm a entrega menor só em parte das
   edições. As duas que saem do núcleo pela estimativa (Poconé e Porto
   Alegre do Norte) estão abaixo em todas as edições com nota. A tela não
   mostra nada disso.
3. **De quantas escolas vem o IDEB.** As três redes do núcleo têm o IDEB
   dos anos iniciais de 2023 calculado com **uma escola só**. Em MT, 50 das
   133 redes com IDEB nos anos iniciais estão nessa situação (30 de 51 nos
   anos finais). O IDEB de uma escola varia muito de uma edição para outra.
   A linha do INSE já diz "INSE de 1 de 3 escolas", mas o IDEB não diz de
   quantas escolas vem, nem no quadro, nem na tabela, nem no CSV.

## O que funciona para ele

- O resumo no topo (#681) dá ao colegiado o núcleo em uma frase.
- A tela diz que os anos são diferentes (a folha de 2025 e o IDEB de 2023).
- A cobertura da folha por ano aparece no filtro e na frase de cobertura.

## Achados novos

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| QG-21 | atrapalha | **O IDEB da rede não diz de quantas escolas vem.** Pedido: <ul><li>no quadro, junto do IDEB de cada rede, "IDEB de N escolas", como já se faz com o INSE;</li><li>quando for uma escola só, um aviso na rede marcada: "IDEB de uma escola: varia muito de uma edição para outra";</li><li>na tabela, o número de escolas ao lado do IDEB;</li><li>no CSV, a coluna correspondente.</li></ul> | MT, anos iniciais de 2023: as 3 redes do núcleo (Santa Cruz do Xingu, Santa Terezinha e General Carneiro) têm o IDEB de 1 escola; isso vale para 50 das 133 redes com IDEB. | P5, P2, P6 |
| QG-22 | atrapalha | **A entrega menor é de uma edição só, e a tela não diz se ela se repete.** Pedido: <ul><li>cada rede marcada diz em quantas das edições anteriores do IDEB (2017, 2019 e 2021) ficou abaixo do 1º quartil do mesmo porte, por exemplo "abaixo também em 2017 e 2019; sem nota em 2021";</li><li>no resumo do topo, quantas das marcadas ficam abaixo em todas as edições com nota;</li><li>no método, a regra usada e o aviso de que 2021 foi o ano da pandemia;</li><li>no CSV, a coluna correspondente.</li></ul> A regra da seleção não muda: é uma leitura de persistência, como a do INSE parecido. | MT, anos iniciais: Poconé, Porto Alegre do Norte e Santa Terezinha ficam abaixo em todas as edições com nota. Santa Cruz do Xingu fica no corte em 2017 e 2019, e General Carneiro fica acima em 2017 e 2021. | P5, P2, P6 |

**Registro, sem issue:** a persistência do gasto depende da folha de 2024
das redes de MT. Ela não está na base, e baixá-la do SIOPE exige a
permissão do developer.

## Veredito

**Adotaria em piloto** (mantido, orientando produto). O quadro já sustenta
a seleção de um ano. Para propor a fiscalização, o auditor precisa saber se
a entrega menor é estrutural, e o núcleo de hoje depende do IDEB de uma
escola só (QG-21 e QG-22). Os dois achados podem mudar a ordem do
colegiado: as redes que resistem à folha e ao INSE não são as que repetem a
entrega menor.

## Encaminhamento

Duas issues, abertas com a aprovação do developer: QG-21 → #683 e QG-22 → #684.

## Andamento

- QG-21 → #683, entregue (#685, 2026-11-30): "IDEB de N escolas" no quadro, o aviso da rede de uma escola só, a frase "3 das 5 redes marcadas têm o IDEB dos anos iniciais de uma escola só", o número na célula da tabela e as colunas no CSV.
- QG-22 → #684, entregue (#686, 2026-12-01): a linha das edições anteriores em cada rede do quadro, o resumo "3 de 5 ficam abaixo do 1º quartil do porte também em todas as edições anteriores comparáveis do IDEB: Santa Terezinha, Porto Alegre do Norte e Poconé", a regra no método com o aviso de 2021 e as colunas no CSV.
