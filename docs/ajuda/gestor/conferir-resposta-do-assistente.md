---
titulo: "Conferir a resposta do Assistente do Censo"
publico: [gestor, rede]
modulo: gestor
nivel: basico
status: ativo
relacionadas: [historico-do-assistente.md, ajuda-guiada-painel.md]
funcionalidade: ../../funcionalidades/analise/assistente-censo.md
ultima_revisao: 2026-12-09
---

# Conferir a resposta do Assistente do Censo

> **Para quem:** quem usa o Assistente do Censo e vai levar o número para uma reunião ou um documento.
> **Tempo de leitura:** ~2 min

## Em 30 segundos

O Assistente responde com um **modelo de linguagem**, que pode errar. Os
números dos **painéis** (o da escola e o da rede) são a referência. Embaixo
de cada resposta, veja **quem respondeu** e a **nota** com o link do painel
da escola, e confira lá antes de usar o número.

## Passo a passo

1. Faça a pergunta. Exemplos: "Quantos alunos a minha escola tinha na
   pré-escola na primeira e na última edição do Censo?", "Quantas crianças
   da idade da pré-escola a minha cidade terá em 2029?".
2. Embaixo da resposta:
   - **Ver SQL executado** e **Ver resultado**: a consulta e os dados que o
     Assistente usou;
   - **Tabelas**: de onde vieram os números;
   - **Respondido por …**: o modelo, local (na instalação) ou remoto;
   - **a nota**, com o link do painel da escola.
3. Abra o painel e confira o número antes de levá-lo adiante.

**O aviso amarelo** aparece quando a instalação está no modo automático
(#815). Ele diz qual modelo e qual provedor responderam e por quê: o modelo
local estava disponível, ou estava fora do ar e o provedor remoto assumiu.
Não é um erro. Para usar sempre um provedor, o administrador o escolhe no
Painel de Configuração (Integrações › Assistente do Censo › Provedor).

## Entendendo os números

- **Pré-escola** (4 e 5 anos) não é **educação infantil**, que soma a creche
  e a pré-escola. Se a resposta disser "educação infantil", o número inclui a
  creche.
- **A evolução das matrículas** (2023, 2024, 2025) vem da série de três
  edições do Censo, a mesma do painel. O Assistente passou a enxergá-la em
  09/12/2026 (#818).
- **As crianças da idade** são os nascidos vivos do município na idade da
  etapa (SINASC), os mesmos números do painel da rede, inclusive os dos
  próximos anos, que já nasceram. É a geração, não a matrícula prevista.
- **O gráfico de dispersão** (peça "um gráfico de dispersão do IDEB contra o
  INSE das escolas") põe um ponto por escola ou município. Passe o mouse no
  ponto para ver o nome. Abaixo do gráfico, o **r de Pearson** vai de −1 a 1:
  perto de 1, as duas medidas sobem juntas; perto de 0, não andam juntas.
  É associação, não causa. A tabela "Ver os dados do gráfico" traz cada
  ponto com os dois valores.

## Limitações conhecidas

- O modelo pode montar uma consulta errada e responder com segurança. A
  conferência da instalação mede quantas perguntas de referência ele acerta
  (`docs/admin/llm-provedor.md`).
- O modelo local é mais lento (de 30 s a 1 min por pergunta) que o remoto.
- Na dispersão, confira na consulta se as escolas e a etapa são as pedidas:
  o modelo pode juntar etapas ou redes que você não pediu.

## Veja também

- [Reencontrar conversas com o Assistente do Censo](historico-do-assistente.md)
- [A ajuda guiada no painel](ajuda-guiada-painel.md)
