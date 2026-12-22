# Avaliação: a rodada OE como entregue (rodada CV, 2026-12-22)

**O que se avalia:** o que a rodada OE (21/12) pediu, entregue entre 21 e 22/12.
- o convite das escolas em lote, por e-mail (#1042);
- a autoavaliação no documento do conselho (#1043);
- as vias medidas por padrão, numa consulta própria (#1044, OE-03);
- o dia da autoavaliação no calendário e a frase da rede (#1044, OE-04 e OE-05).

**Quem avalia:**

| Persona | O que avalia |
|---|---|
| P1, a diretora | o e-mail do convite que ela recebe; o entorno com as vias por padrão; o calendário |
| P2, a secretaria | o convite em lote, a lista das contas depois do convite, a frase do Indique |
| P5, o controle e os conselhos | a autoavaliação no documento do conselho |

**Não se aplica:**
- **P3:** o convite e o documento do conselho são da rede pública.
- **P4:** nada novo é público ou aberto ao leitor.
- **P6:** nada muda nas páginas públicas.

**Material:**
- as fichas (`gestor/visao-da-rede.md`, `autoavaliacao-indique.md`, `equipamentos-entorno.md`, `calendario.md`) e as ajudas (`rede/contas-das-escolas.md`, `rede/autoavaliacao-das-escolas.md`, `rede/acompanhar-planos-da-rede.md`, `gestor/equipamentos-no-entorno.md`, `gestor/calendario-da-escola.md`);
- as telas da conta com os dados de demonstração (os mocks dos testes e as capturas da auditoria `--conta` de 21/12, 32 páginas);
- o texto do e-mail do convite (o corpo que o job monta);
- medições no LXC, só leitura, e as buscas do entorno de 21 e 22/12 (escolas 35002276, São Paulo, e 22000232, Barras/PI).

⚠️ É uma simulação e não substitui usuários reais. A rodada não baixou nenhuma base.

## O que o LXC mostra

| Medida (LXC, 22/12) | Valor |
|---|---|
| Contas de rede / vínculos ativos / convites de escola em aberto | **0 / 0 / 0** (sem piloto) |
| O e-mail da plataforma configurado | **não** (o convite em lote fica bloqueado, com aviso) |
| Redes municipais com mais de 500 escolas (o limite do lote) | **3**, com 3.774 escolas; redes estaduais (por município) acima de 500: 2, com 1.842 |
| Escolas municipais nas capitais | 8.457 de 107.372 (**7,9%**) |
| Buscas do entorno no LXC, 21/12 18h a 22/12 01h | 0 de 10 completas desde as 00h (502 e timeout do Overpass público, inclusive em Barras); a medida das vias falhou uma vez sem derrubar a busca |

## Avaliações

**P1, a diretora.** *Adotaria (mantido).*
- **Funciona:**
  - o e-mail do convite traz o nome da escola, o município e a validade de 7 dias, e diz o que fazer se ela não for a gestora;
  - a busca do entorno já mede as vias; quando a medida falha, os equipamentos ficam;
  - o dia da autoavaliação aparece no calendário, junto das reuniões e dos prazos.
- **Atrapalha (CV-03):** quando o serviço de mapas cai, a busca falha e a tela mostra o texto técnico do servidor: "Overpass: falha persistente após 3 tentativas: Overpass retornou HTTP 502: Bad Gateway at /opt/edumaps/backend/lib/EduMaps/Services/OSM.pm line 218." Ela não sabe se o erro é dela, se perdeu a busca anterior, nem quando tentar de novo. Na noite de 21 para 22/12 foram 10 buscas sem sucesso no LXC.
- **Detalhe (CV-04):** o e-mail diz "A secretaria de educação convidou você", sem dizer de qual município ou rede. Um e-mail de uma plataforma que ela não conhece, com um link para criar senha, parece golpe; a secretaria vai ter de avisar por fora.

**P2, a secretaria.** *Adotaria em piloto (mantido).*
- **Funciona:**
  - colar a planilha e ver, por linha, quem vai ser convidada e por que as outras ficam de fora;
  - colar de novo não duplica: a escola já convidada fica de fora com o motivo;
  - a lista diz se o e-mail saiu ou falhou, e o reenvio é um clique;
  - sem o e-mail da plataforma, a tela avisa antes de convidar.
- **Atrapalha (CV-01):** o link vale 7 dias. Depois disso, a escola segue na lista como "convidada (link ainda não usado)" e "Convite enviado por e-mail em …", sem dizer que o link venceu (o dado existe, a tela não mostra). E o reenvio é escola por escola: numa rede de 300 escolas em que 120 não entraram na primeira semana, são 120 cliques, e ela nem sabe quais venceram.
- **Não é achado:** o limite de 500 linhas por vez. Só 3 redes municipais passam dele; a prévia avisa e a lista vai em partes.

**P5, o controle e os conselhos.** *Adotaria em piloto, com ressalva (mantido).*
- **Funciona:** a seção "A autoavaliação das escolas" responde ao PNE 7.4 em totais, com o denominador honesto (as escolas com conta) e a nota de quantas da rede ainda não têm conta.
- **Atrapalha (CV-02):** o documento do conselho mostra a autoavaliação e os pedidos **só do ano corrente**. O conselho (CACS, conselho de educação) analisa o ano que passou, em geral no primeiro trimestre. Em janeiro, as duas seções saem com o ano novo quase vazio, e não há como pedir o ano anterior na tela (o custo por fonte já tem a troca de exercício; essas seções não).

## Achados

| Achado | Quem | Gravidade | O que a tela passa a responder |
|---|---|---|---|
| **CV-01** | P2 | atrapalha | A lista das contas diz quando o link de uma convidada venceu ("o link venceu em …"), conta os vencidos nos totais e reenvia de uma vez a todas as convidadas com o link vencido (um e-mail por conta, a mesma fila). |
| **CV-02** | P5 | atrapalha | O documento da rede, no modo "para o conselho", escolhe o ano de referência; a autoavaliação e os pedidos seguem esse ano. |
| **CV-03** | P1 | atrapalha | Quando o serviço de mapas não responde, a tela diz em palavras: o serviço de mapas (OpenStreetMap) não respondeu agora, a busca anterior continua, tente de novo mais tarde. Sem o texto técnico nem o caminho do servidor. |
| **CV-04** | P1 | detalhe | O e-mail do convite diz qual secretaria convidou (a rede municipal ou estadual e o município). |

**Não é achado:**
- **O limite de 500 linhas do lote.** Pelo motivo acima.
- **O e-mail da plataforma no LXC.** É passo do piloto (configuração da administração), não defeito.
- **A busca de 1 km em São Paulo.** Falhou também sem as vias, mas na mesma noite falharam escolas pequenas: não dá para separar o tamanho da consulta da queda do Overpass. Fica como pendência de medida.

## Encaminhamento proposto

Issues só com o OK do developer.

1. **CV-01, o convite vencido e o reenvio em lote.** Recomendado primeiro: é a segunda semana do piloto da P2, depois do convite em lote. Cuidado: o reenvio em lote usa a mesma fila do e-mail e não muda quem recebe.
2. **CV-03 com CV-04: uma issue de mensagens.** A falha do serviço de mapas em palavras (o texto técnico também não deve sair do servidor) e o nome da secretaria no e-mail do convite. São pequenas.
3. **CV-02, o ano do documento do conselho.** Antes de janeiro, quando o conselho começa a analisar o ano que passou.

## Issues abertas (com o OK do developer, 22/12)

| Achado | Issue |
|---|---|
| CV-01 | #1048 |
| CV-03, CV-04 | #1049 |
| CV-02 | #1050 |
