# Reavaliação: P2 leva o contexto do IDEB de Taubaté ao conselho (2026-12-01)

Décima primeira rodada da P2 (secretaria municipal), sobre o épico #689
(o contexto do IDEB, #690 a #696). A anterior (2026-11-28, décima) teve o
veredito **adotaria, em piloto**, com QN-01 → #628 (#629) entregue.

- **Avaliou:** a P2, junto com a P4 (avaliação irmã:
  [2026-12-01-p4-contexto-ideb-replicar.md](2026-12-01-p4-contexto-ideb-replicar.md)).
- **Material:**
  - a página "O que pesa no IDEB da rede" de Taubaté (SP), nos anos
    iniciais, com 46 escolas com IDEB: a síntese, o mapa, as escolas nas
    pontas e a rede entre as redes de SP;
  - o cartão no perfil da rede;
  - a ajuda;
  - as telas no Chrome, com os dados de demonstração locais.
- **O trabalho que ele faria:** apresentar ao conselho municipal de
  educação, e depois ao prefeito, por que algumas escolas têm IDEB menor.
  Ele quer pedir ações de moradia, assistência e transporte para os
  territórios mais vulneráveis, sem expor as escolas como culpadas.
- ⚠️ Simulação: não substitui um secretário de verdade.

## O que ele fez

1. **A frase de leitura.** "O IDEB das escolas desta rede acompanha o
   território e o perfil dos alunos mais do que os fatores de gestão e
   estrutura medidos. As relações mais fortes: nível socioeconômico (INSE)
   da escola, % de pessoas pretas no setor." É o argumento que ele quer
   levar: a nota reflete o território.
2. **A raça na frase.** Na tela, "% de pessoas pretas no setor" aparece como
   uma das duas relações mais fortes (ρ −0,71, 20 escolas). Projetada no
   conselho e lida sozinha, a frase pode virar a manchete "escolas em
   bairros negros têm IDEB menor".
   - Os avisos da tela falam de causa e de falácia ecológica.
   - Nenhum aviso diz o que a variável racial mede: a desigualdade do
     território e da matrícula, não um atributo dos alunos. Isso só está na
     ajuda.
   - A P4 mostrou, na conta dela, que a relação com a cor do setor quase
     some quando o INSE entra na conta.
3. **As escolas nas pontas e o mapa.** O quadro das 4 escolas de maior e de
   menor IDEB mostra a renda do entorno das maiores 2,5 vezes a das menores.
   É o slide que ele mostraria. O mapa mostra onde ficam as escolas abaixo
   da média. As duas peças servem ao pedido intersetorial.
4. **"E as minhas escolas que vão melhor do que o bairro permitiria?"** É a
   pergunta seguinte do conselho. Ela está no backlog do épico (#697, com
   login de rede). Não entra como achado novo, mas reforça a prioridade.

## O que funciona para ele

- A frase de leitura e os avisos de causa: o texto contextualiza, não culpa
  as escolas.
- O quadro das pontas com a razão da renda e o CSV para o anexo.
- O mapa com as escolas abaixo da média sobre os setores de menor renda.
- A rede entre as redes. Taubaté segue o padrão de SP, e ele pode dizer que
  não é um caso isolado.

## Achados novos

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| CX-01 | atrapalha | **A tela não diz o que a variável racial mede.** Quando um fator de cor (a % de pessoas pretas no setor, a % de brancos na matrícula) aparece na frase de leitura ou entre as relações mais fortes, falta na própria tela a frase que está só na ajuda: "a cor mede a desigualdade do território e da matrícula, não um atributo dos alunos; a relação acompanha a renda e o nível socioeconômico". Pedido: <ul><li>um aviso fixo junto da frase de leitura sempre que um fator de cor entra nela;</li><li>o mesmo aviso no quadro das pontas e no CSV da síntese, como nota.</li></ul> | Taubaté, anos iniciais: a frase de leitura cita "% de pessoas pretas no setor" (ρ −0,71) como uma das duas relações mais fortes; os avisos da tela não falam da variável racial. | P2, P6, P1 |

## Veredito

**Adotaria, em piloto numa rede** (mantido). A página é o argumento que ele
leva ao conselho: o território pesa, a gestão interna não diferencia as
escolas. Falta a frase sobre a variável racial na própria tela (CX-01). A
pergunta "quem vai melhor que o bairro" continua no backlog (#697).

## Encaminhamento

Uma issue, aberta com a aprovação do developer: CX-01 → #706.

## Andamento

- CX-01 → #706, entregue (#710, 2026-12-01): o aviso "Sobre a cor" junto da frase de leitura e no quadro das pontas, com o que a rede mostra além do INSE (em Taubaté, a relação com a cor some), e a nota nos CSVs.
