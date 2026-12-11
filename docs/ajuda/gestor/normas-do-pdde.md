---
titulo: "O que as normas do PDDE dizem sobre a ação"
publico: [gestor]
modulo: gestor
nivel: intermediario
status: ativo
relacionadas: [planos-de-gestao.md, prestar-contas-pdde.md, reunioes-e-atas.md]
funcionalidade: ../../funcionalidades/gestor/normas-do-pdde.md
ultima_revisao: 2026-12-10
---

# O que as normas do PDDE dizem sobre a ação

> **Para quem:** a gestora que planeja uma ação paga com o PDDE.
> **Tempo de leitura:** ~3 min

## Em 30 segundos

Na ação do plano com a fonte **PDDE**, o painel "O que as normas do PDDE dizem" lê as resoluções do FNDE da destinação que a escola recebeu e responde: **há base**, **a norma veda** ou **não encontrei base clara**. A resposta traz o trecho e o link do texto oficial. Você registra a decisão junto com a ação.

## Passo a passo

1. **Onde ir:** `Planos de gestão > o plano > Adicionar ação` (ou ✎ numa ação já criada).
2. **O que fazer:** descreva a ação e escolha **Fonte do recurso: PDDE**. O painel aparece abaixo dos campos do pagamento.
3. **Escolha a destinação:** a lista mostra só o que a escola recebeu no ano da ação, segundo o PDDE Info (o ano do prazo, senão o do início).
4. **Consulte:** clique em **Consultar as normas**. A resposta leva alguns segundos.
5. **Decida:**
   - **Há base** ou **não encontrei**: marque "Li o que as normas dizem e confirmo a ação".
   - **A norma veda**: mude a descrição da ação e consulte de novo, ou marque **Seguir apesar da vedação** e diga por quê numa linha (obrigatório).
   - Se a decisão saiu de uma reunião, escolha a reunião: a ata fica ligada.
6. **Como saber que deu certo:** depois de salvar, a linha da ação mostra "Normas: …" com a decisão. Se você salvar sem decidir, a consulta fica com a ação do mesmo jeito; quando a norma veda, a linha diz "sem decisão".

Na **prestação de contas**, o relatório traz, por ação, o trecho indicado, o que o sistema apontou e a sua decisão, com a norma, a data do ato, o link e quando a norma foi lida (ver [Prestar contas do PDDE](prestar-contas-pdde.md)).

No **plano de manutenção**, o painel aparece em **Custo e fonte** quando a fonte é o PDDE, com o ano corrente. A decisão fica na necessidade e vai junto quando ela vira ação do plano.

## Entendendo a resposta

- **Há base:** um artigo autoriza esse tipo de despesa. Confira o trecho citado.
- **A norma veda:** um artigo proíbe. O método prefere dizer "confira" a dizer "pode" quando a norma proíbe.
- **Não encontrei base clara:** as normas consultadas não tratam disso com clareza. **Não é uma proibição**: confirme com a secretaria ou o FNDE.
- Se a escola não recebeu repasse do PDDE no ano, o painel diz que não há norma de destinação a consultar.
- Se a descrição mudar depois da consulta, a linha da ação avisa: consulte de novo.

## Limitações conhecidas

- É uma resposta automática (método `diretrizes-vN`, versão em `/fontes`), não um parecer jurídico. Confira sempre o texto oficial.
- O acervo tem as resoluções gerais do PDDE e as próprias de algumas destinações: o Toda Matemática, o Escola e Comunidade e o PDDE Equidade (sala de recursos multifuncionais, Diversidades, Água e Campo). Sem a resolução própria, o painel avisa que só as regras gerais foram lidas.
- A **Educação Conectada** não tem resolução própria do FNDE: o critério de repasse sai em portaria anual do MEC, e o gasto segue as regras gerais do PDDE. O **Cantinho da Leitura** tem resolução, mas o texto oficial disponível não pôde ser lido; vale a regra geral até haver outra versão do texto.
- Quando o ano da ação passa do último ano do PDDE Info, a lista usa as destinações do último ano, e o painel avisa.

## Privacidade

A descrição da ação é lida por um modelo de linguagem **dentro do servidor**. Ela só vai a um provedor externo se o administrador liberar isso no Painel de Configuração. A consulta e a decisão ficam registradas para a escola e não entram nos relatórios públicos. A secretaria da rede, com a conta de rede, vê as ações em que a norma veda ou em que não se encontrou base, com a sua decisão e o motivo (ver [Acompanhar os planos da rede](../rede/acompanhar-planos-da-rede.md)).

## Perguntas frequentes

**Posso seguir com uma ação que a norma veda?** A decisão é da escola. O sistema pede o motivo e o registra, para a prestação de contas e o conselho.

**Por que não aparece a destinação que eu quero?** A lista vem do PDDE Info: só o que a escola recebeu no ano da ação.
