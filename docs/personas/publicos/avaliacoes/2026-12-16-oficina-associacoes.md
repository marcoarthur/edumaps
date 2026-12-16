# Avaliação: a oficina do Projeto de Formação e as associações do entorno (rodada OF, 2026-12-16)

**O que se avalia:** o que foi entregue no ciclo `2026-12-16-oscs-oficina` (#933 e #932, `assessor-v10`, `associacoes-v1`). A escola que recebeu o PDDE Escola e Comunidade vê no assessor como contratar a oficina e as associações de cultura, esporte e educação a até 3 km. Rodada pedida pelo developer depois do fechamento do ciclo, em modo autônomo.

**Quem avalia:** P1 (o aponte é da escola), P2 (a parceria é da secretaria), P5 (a neutralidade da lista) e P6 (a associação na lista). **Não se aplica:** P3, porque a escola privada não recebe o PDDE; P4, porque a base não tem acesso pela API e a avaliação é da tela.

**Material:**
- a ficha (`funcionalidades/gestor/assessor-do-gestor.md`), a ajuda (`ajuda/gestor/o-que-merece-atencao.md`) e o método (`analises/assessor.md`, `analises/associacoes-entorno.md`);
- a tela da escola 52091627 (Goiânia);
- a medição abaixo, na base local.

## O que a tela mostra, medido (escolas com o Escola e Comunidade pago em 2025 ou 2026)

| | Escolas |
|---|---|
| Recebem o aponte | 29.750 |
| Com 3 associações ou mais a até 3 km (mediana 13) | 19.602 (66%) |
| …mas só com 3 ou mais pelo centro do CEP | 1.856 |
| Com 1 ou 2 (menos que os 3 orçamentos) | 2.399 |
| Com nenhuma | 7.749 |
| Rurais | 7.756, das quais **5.742 com nenhuma** e 975 com 3 ou mais |
| **Sem a coordenada da escola** (a tela diz "nenhuma a até 3 km") | **2.104** |
| Com os equipamentos do OSM levantados (a "visita guiada") | **0** |
| Com alguma associação de capoeira (pelo nome) a até 3 km | 5.521 |
| Entidades de nome religioso entre as mostradas | 4,6% |
| A consulta das associações por escola (lista e total) | 688 ms cada; **9 ms** com o filtro pelo índice |

## Avaliações

**P1 — Gestor escolar (diretora de escola municipal).** *Adotaria (mantido).* Na escola urbana, a tela responde à pergunta: quem assina, o que pedir, as vedações e 13 associações perto, com a busca "capoeira". Mas há três problemas.
- Na escola rural, a tela diz "nenhuma a até 3 km" e para por aí. A diretora não sabe se há alguém no município nem o que fazer para ter os três orçamentos.
- Na escola sem coordenada, a tela afirma uma coisa que não mediu.
- A "visita guiada a um equipamento público" nunca aparece, porque o entorno não foi levantado. O custo zero, que é o que interessa à escola com R$ 2.500, fica só no texto.

**P2 — Secretaria municipal (secretário de educação).** *Adotaria em piloto (mantido).* O aponte diz que a parceria com repasse ou o acordo de cooperação são da secretaria. Mas a secretaria não vê, na visão da rede, quais escolas receberam o Escola e Comunidade e quantas têm menos de três associações perto. É ali que um chamamento ou um acordo de cooperação da rede ajudaria. Sem essa visão, o aponte joga para a secretaria um caminho que ela não enxerga.

**P5 — Órgãos de controle e conselhos.** *Adotaria em piloto (mantido).*
- **O que funciona:** a lista é neutra, pela distância, e as vedações aparecem.
- **Ressalva:** com menos de três perto, a escola vai cotar com quem está longe ou justificar (Res. 15/2021, Art. 23, § 6º). A tela não diz isso, e é exatamente o ponto em que a cotação de fachada aparece.

**P6 — Terceiro setor e jornalismo de dados.** *Adotaria (mantido).* A associação aparece para a escola perto sem cadastro, e só com o institucional. As entidades religiosas na lista (4,6%) não incomodam, porque o cartão avisa. Na zona rural, onde a associação local mais faria diferença, ela quase nunca aparece; o raio de 3 km é urbano.

## Achados

| Código | Gravidade | O quê | Público |
|---|---|---|---|
| OF-01 | **atrapalha** (erro) | **A escola sem coordenada (2.104) lê "nenhuma associação a até 3 km".** O perfil devolve a lista vazia quando não há o ponto da escola. Tem de dizer que a escola não tem localização no cadastro e mostrar as do município, sem distância. | P1 |
| OF-02 | **atrapalha** | **Com menos de três perto (10.148 escolas, a maioria rural), a tela para.** Tem de dizer o que a norma prevê: menos de três orçamentos só com justificativa (Res. 15/2021, Art. 23, § 6º). E tem de mostrar, **à parte e marcadas como mais longe**, as mais perto além dos 3 km (até 20 km). Não completa a lista dos 3 km com elas (a literatura, AS e OS). | P1, P5, P6 |
| OF-03 | atrapalha | **A consulta das associações leva 688 ms por chamada** (duas por escola): o `geom::geography` não usa o índice espacial. Com o filtro pela caixa (`&& ST_Expand`), cai para 9 ms. O assessor relê o perfil de cada escola com plano no resumo diário. | P1, P2 |
| OF-04 | atrapalha | **A "visita guiada" nunca aparece** (0 de 29.750 escolas com o entorno levantado). O levantamento do OSM é sob demanda, no painel da escola. O cartão tem de oferecer o levantamento ali mesmo, com o botão que o painel já usa, e não só um link. | P1 |
| OF-05 | atrapalha | **A secretaria não vê o Escola e Comunidade das escolas nem quantas têm menos de três associações perto.** Na visão da rede (o assessor da rede), por escola: o recebido e as associações a até 3 km, com as de menos de três destacadas. É o insumo do acordo de cooperação ou do chamamento, que são dela. | P2 |
| OF-06 | detalhe | As entidades de nome religioso (4,6% das mostradas) ficam, com o aviso. Filtrar pelo nome seria uma curadoria que a lista neutra não faz. | — |
| OF-07 | detalhe | O PDDE Diversidades segue fora: o guia da SECADI proíbe o pagamento de pessoal e de consultoria. Falta ler como a oficina de letramento étnico-racial é paga ali. | — |

## Leitura da curadoria

A feature responde à P1 na cidade e falha onde a pergunta é mais difícil: no campo e na escola sem ponto. Os três achados que mexem na tela (OF-01, OF-02, OF-04) são do mesmo cartão e cabem numa issue cada. OF-03 é correção de desempenho e vai junto da OF-01, que mexe na mesma consulta. OF-05 é da rede.

## Decisões (modo autônomo, 2026-12-16, opção recomendada)

- **Issues:**
  - OF-01 e OF-03, juntos, porque mexem na mesma consulta;
  - OF-02;
  - OF-04;
  - OF-05.
- **Ordem:** OF-01/03, OF-02, OF-05, OF-04.
- **OF-02:** o raio estendido vai até 20 km; a contagem do município é à parte; nada se mistura com a lista dos 3 km.
- **Sem issue:** OF-06 e OF-07 ficam registrados.
- **Sem merge:** as PRs ficam abertas, esperando o OK do developer.
- **Issues abertas:** #939 (OF-01 e OF-03), #936 (OF-02), #937 (OF-05), #938 (OF-04). A #939 e a #936 vão numa PR só, porque mexem na mesma consulta e no mesmo cartão.
- **PRs abertas (sem merge):** #940 (#939 + #936), #941 (#937), #942 (#938).
- **Achados durante a implementação, com issue e PR:**
  - #945 (PR #946): todo nome do OSM com acento estava com dupla codificação ("MarÃ§o"), e a #942 mostra esses nomes no cartão;
  - #943 (PR #944): cinco testes gravavam Censo em ano futuro, o que muda o ano global do Censo nos testes paralelos.
