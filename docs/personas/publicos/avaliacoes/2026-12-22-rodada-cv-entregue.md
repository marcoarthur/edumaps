# Avaliação: a rodada CV como entregue (rodada AR, 2026-12-22)

**O que se avalia:** o que a rodada CV (22/12) pediu, entregue no mesmo dia.
- o convite vencido na lista e o reenvio em lote (#1048);
- a falha do serviço de mapas em palavras e a secretaria no e-mail do convite (#1049);
- o ano de referência no documento do conselho (#1050).

**Quem avalia:**

| Persona | O que avalia |
|---|---|
| P1, a diretora | a mensagem quando a busca do entorno falha; o e-mail do convite |
| P2, a secretaria | o convite vencido, o reenvio em lote e o painel da rede depois disso |
| P5, o controle e os conselhos | o documento do conselho com o ano de referência |

**Não se aplica:**
- **P3:** a mensagem do entorno vale igual para a escola privada, e a P1 já a avalia; o convite e o conselho são da rede pública.
- **P4:** nada novo é público.
- **P6:** nada muda nas páginas públicas.

**Material:**
- as fichas e ajudas atualizadas no ciclo (`gestor/visao-da-rede.md`, `rede/contas-das-escolas.md`, `gestor/equipamentos-no-entorno.md`, `rede/acompanhar-planos-da-rede.md`, `rede/autoavaliacao-das-escolas.md`);
- as telas da conta com os dados de demonstração (os testes de 22/12 e a auditoria `--conta`, 32 páginas);
- a frase-resposta do painel da rede (o que ela conta);
- medições no LXC, só leitura, e as buscas do entorno de 22/12 (escolas 22000232, Barras/PI, e 35002276, São Paulo).

⚠️ É uma simulação e não substitui usuários reais. A rodada não baixou nenhuma base.

## O que o LXC mostra

| Medida (LXC, 22/12) | Valor |
|---|---|
| Contas de rede / convites de escola em aberto / o e-mail da plataforma | **0 / 0 / não configurado** (sem piloto) |
| A busca do entorno fora do ar | **~19 h**: o último sucesso às 23h53 de 21/12, o seguinte às 18h42 de 22/12; 6 buscas falharam no meio (00h21, 08h07, 11h36) |
| São Paulo (35002276), 1 km com as vias, depois da volta | **completa em 77 s**: 30 equipamentos, a malha medida (15,8 km de via por km², 500 m) |
| Barras (22000232), a mesma busca | completa em 19 s; a medida das vias falhou (502), os equipamentos ficaram, e a tela diz que a confiabilidade não foi medida |
| O último ano dos repasses (CGU) e do PDDE no LXC | **2025** (os dois); o documento do conselho abre em **2026** até março |

## Avaliações

**P1, a diretora.** *Adotaria (mantido).*
- **Funciona:**
  - a falha agora diz o que houve, que a busca anterior continua e quando tentar; nada do caminho do servidor;
  - o e-mail diz qual secretaria convidou;
  - a busca de 1 km com as vias funciona em São Paulo: a falha de antes era o serviço fora do ar, não a cidade densa;
  - quando só a medida das vias falha, a tela diz isso e os equipamentos ficam.
- **Atrapalha (AR-02):** a frase está certa, mas a busca ficou cerca de 19 horas sem funcionar, porque depende de um único servidor público do OpenStreetMap. Numa semana de reunião do conselho escolar, a diretora não tem o mapa do entorno por um dia inteiro.

**P2, a secretaria.** *Adotaria em piloto (mantido).*
- **Funciona:**
  - a conta diz "O link venceu em …", e um clique reenvia a todas as vencidas;
  - sem o e-mail da plataforma, o botão fica desligado e diz o caminho manual.
- **Atrapalha (AR-01):** o aviso dos vencidos só aparece na página das escolas. O painel da rede, onde ela abre o dia, diz "Nada pede ação na rede agora." mesmo com 120 convites vencidos: a frase-resposta conta as contas a confirmar, mas não os convites vencidos.
- **Não é achado:** o e-mail que falhou com o link ainda válido fica fora do reenvio em lote. A conta diz "O e-mail do convite falhou", e o reenvio é dela; o caso é raro e já tem o caminho.

**P5, o controle e os conselhos.** *Adotaria em piloto, com ressalva (mantido).*
- **Funciona:** em janeiro o documento já abre no ano que passou; o ano escolhido sai impresso, com as seções que ele rege; o link guarda o ano.
- **Detalhe (AR-03):** o dinheiro da educação não segue o ano de referência. Hoje o documento diz "Ano de referência: 2026" e, mais acima, os repasses e o PDDE são de 2025 (o dado mais recente). Cada bloco diz o próprio ano, então não há número errado, mas o conselheiro lê "2026" no cabeçalho e precisa achar, bloco a bloco, que o dinheiro é de outro ano.

## Achados

| Achado | Quem | Gravidade | O que a tela passa a responder |
|---|---|---|---|
| **AR-01** | P2 | atrapalha | A frase-resposta do painel da rede conta os convites com o link vencido ("N convites de escola venceram sem uso"), com "Reenviar" levando à página das escolas. |
| **AR-02** | P1 | atrapalha | A busca do entorno tenta um segundo servidor do OpenStreetMap quando o primeiro não responde; a administração escolhe os servidores no Painel de Configuração. |
| **AR-03** | P5 | detalhe | O cabeçalho do documento do conselho diz também o ano do dinheiro ("o dinheiro: o último ano com dado, 2025"), ao lado do ano de referência. |

**Não é achado:**
- **A cidade densa:** São Paulo com 1 km e as vias completou; a pendência das rodadas OE e CV fecha.
- **O e-mail que falhou com o link válido:** pelo motivo acima.
- **O e-mail da plataforma no LXC:** passo do piloto.

## Encaminhamento proposto

Issues só com o OK do developer.

1. **AR-01, os convites vencidos no painel da rede.** Recomendado primeiro: pequeno, e fecha o caminho do piloto da P2.
2. **AR-02, um segundo servidor para a busca do entorno.** O servidor alternativo precisa respeitar a política de uso (o User-Agent da aplicação) e ficar configurável; o padrão segue o servidor de hoje. É o risco já registrado na §9 do plano.
3. **AR-03, o ano do dinheiro no cabeçalho.** Pode ir junto de outra mudança do documento.

## Issues abertas (com o OK do developer, 22/12)

| Achado | Issue |
|---|---|
| AR-01 | #1054 |
| AR-02 | #1055 |
| AR-03 | #1056 |
