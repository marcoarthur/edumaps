# Reavaliação: P5 fecha o papel de trabalho de Poconé, que entrou pela estimativa (2026-11-29)

12ª rodada da P5 (órgãos de controle e conselhos), orientando produto
(linha institucional). A anterior (11ª, o papel de trabalho da seleção de
MT) teve dois achados:
- QG-09 → #658, entregue (#660);
- QG-10 → #659, no PR #662, com o código no Docker local e o merge esperando o CI.

- **Avaliou:** só a P5, na pergunta da linha institucional.
- **Material:**
  - `/municipio/comparar-redes?uf=MT&ano=2025`: o quadro "gastam mais e entregam menos", na folha estimada (#658);
  - o painel de folha e Fundeb de Poconé e o de Porto Alegre do Norte, com o cartão da folha por aluno da rede (#659);
  - dados locais, com 141 de 142 redes com folha.
- **O trabalho que ele faria:** o auditor do TCE-MT fecha o papel de
  trabalho de Poconé, que entrou na seleção depois da estimativa. Ele
  precisa escrever por que a rede foi selecionada e o quanto a seleção
  depende da estimativa.
- ⚠️ Simulação: não substitui um auditor de verdade.

## O que ele fez

1. **A seleção:** o quadro dos anos iniciais lista 5 redes. O painel de
   cada uma tem o mesmo número da comparação, e o cartão explica a
   diferença para a conta entre as escolas (#659). A trilha do quadro ao
   painel fecha.
2. **Por que Poconé entrou:** com a folha declarada (R$ 7.661), Poconé não
   entraria; com a estimada (R$ 9.058, novembro e dezembro estimados), entra.
   Porto Alegre do Norte também só entra pela estimada (3 meses
   estimados). As outras três entrariam com qualquer das duas. O quadro
   não diz isso. O auditor descobre comparando colunas, mas o papel de
   trabalho precisa escrever "selecionada pela folha estimada, com 2 meses
   estimados".
3. **O quanto a estimativa pesa:** 24 das 141 redes têm de 4 a 6 meses
   estimados, metade do ano no caso extremo. A tela trata a estimativa de 1
   mês e a de 6 meses do mesmo jeito: o mesmo número, o mesmo ponto no
   gráfico, a mesma entrada no quadro. Santa Cruz do Xingu, primeira do
   quadro, tem 5 meses estimados (aqui a declarada também a marcaria).
4. **O Fundeb acima de 100%:** em 4 redes, a parte do Fundeb **estimada**
   passa de 100%, mas a **declarada** não passa:
   - Porto dos Gaúchos: 122,4% estimada, 98,0% declarada;
   - Ribeirão Cascalheira: 108,6% e 92,3%;
   - Porto Alegre do Norte: 107,2% e 87,2%;
   - Gaúcha do Norte: 106,4% e 88,9%.

   A nota da tela diz "pode ser saldo do ano anterior ou erro de declaração".
   Nesses casos, quem passa de 100% é a estimativa: os meses estimados podem
   ter sido pagos por outra fonte, e o mês típico do Fundeb não vale para
   eles.

## O que funciona para ele

- O mesmo número no quadro, na tabela, no CSV e no painel, com a declarada
  ao lado e a regra da estimativa dita. A trilha do quadro ao painel fecha.

## Achados novos

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| QG-11 | atrapalha | **O quadro não diz quais redes dependem da estimativa, nem quanto.** Pedido: <ul><li>no quadro, para cada rede, "também com a folha declarada" ou "só com a estimada (N meses estimados)";</li><li>na tabela e no gráfico, o grau da estimativa, com a rede de muitos meses estimados (ex.: 4 ou mais) marcada como **estimativa frágil**;</li><li>o critério dito na tela.</li></ul> | MT 2025: Poconé (2 meses) e Porto Alegre do Norte (3) entram só pela estimada; 24 redes têm de 4 a 6 meses estimados; Santa Cruz do Xingu, primeira do quadro, tem 5. | P5, P2, P4 |
| QG-12 | atrapalha | **A parte estimada do Fundeb passa de 100% por causa da própria estimativa, e a nota culpa a declaração.** Pedido: <ul><li>quando a estimada passa de 100% e a declarada não, uma nota própria: a estimativa supõe o mês típico do Fundeb nos meses estimados, que podem ter sido pagos por outra fonte, e a declarada é a referência;</li><li>a estimada ficar limitada, ou acompanhada da declarada em destaque, nesses casos.</li></ul> | Porto dos Gaúchos 122,4% (98,0% declarada), Ribeirão Cascalheira 108,6% (92,3%), Porto Alegre do Norte 107,2% (87,2%), Gaúcha do Norte 106,4% (88,9%). | P5, P2, P6 |

**Detalhes** (sem issue própria; podem entrar junto do QG-11):
- O CSV da comparação tem a data da carga de cada rede, mas não o SHA-256
  da planilha do SIOPE, que o CSV da folha por município já tem (#580).
  Para a trilha de evidência, as duas saídas deveriam identificar o
  arquivo de origem do mesmo jeito.

## Veredito

**Adotaria em piloto** (mantido, orientando produto). A condição do piloto
(QG-09) foi cumprida e a trilha do quadro ao painel fecha (#659). Os dois
achados não bloqueiam a seleção. Eles são sobre o que o papel de trabalho
precisa escrever: o quanto cada seleção depende da estimativa (QG-11) e um
Fundeb estimado que passa de 100% sem que a nota diga por quê (QG-12).

## Encaminhamento

Duas issues, com a aprovação do developer: QG-11 → #663 (a dependência e
o grau da estimativa) e QG-12 → #664 (a parte estimada do Fundeb acima de
100%). O
detalhe do SHA-256 entra junto do QG-11.

## Andamento

- QG-11 → #663, entregue (#666, 2026-11-30): o quadro diz, para cada rede, se entraria também com a folha declarada ou só com a estimada (N meses estimados); a marca "estimativa frágil" (4 meses ou mais) no quadro, na tabela e no gráfico; o SHA-256 da planilha no CSV.
- QG-12 → #664, entregue (#665, 2026-11-29): a parte estimada do Fundeb acima de 100%, com a declarada abaixo, volta à declarada; a estimada fica como descartada, com o motivo, na comparação e no painel.
