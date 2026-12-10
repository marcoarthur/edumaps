# Nota técnica 335: o painel "O que as normas do PDDE dizem" na ação e no plano de manutenção (#840)

Ciclo de 2026-12-10, depois do ciclo da nota 334. A quarta peça do épico #837: o método `diretrizes-v2`, aprovado no gate da nota 334, chega à tela do gestor. Dois PRs, cada merge com o OK do developer.

## O ponto de partida

O método respondia "há base", "há vedação" ou "não encontrei" para uma ação, uma destinação e um ano, mas só pelo runner de avaliação. Faltava a pergunta aparecer onde o gestor decide: na ação do plano paga com o PDDE e na necessidade do plano de manutenção. Faltava também a decisão dele ficar registrada.

## O que foi construído

| Parte | PR | Peça |
|---|---|---|
| 1 | #848 (28a62aca) | **A consulta na ação do plano.**<br>A change `diretrizes_consultas` (`clean.diretrizes_consultas`, sem GRANT ao `edumaps_leitor`): a consulta, o resultado do método e a decisão.<br>O job `diretrizes_consultar` na fila `analytics`; a tela acompanha a consulta pelo id.<br>As rotas de destinações, consulta e decisão.<br>O `DiretrizesPainel.svelte` no formulário da ação; a linha da ação mostra a última consulta. |
| 2 | #849 (f7c24cc0) | **A consulta no plano de manutenção.**<br>A change `manutencao_natureza_diretrizes`: a natureza da necessidade (custeio ou capital) e a consulta ligada a ela.<br>O painel em "Custo e fonte". Ao virar ação, a natureza e a consulta vão junto. |

## Decisões

- **Só as destinações que a escola recebeu (DN-02).** A lista vem do PDDE Info da escola no exercício da ação: o ano do prazo, senão o do início, senão o corrente. O servidor recusa destinação que a escola não recebeu, para a tela não poder consultar o acervo inteiro. Quando o exercício passa do último ano carregado, usa-se o último, e a tela diz isso.
- **A consulta é um job, não uma chamada síncrona.** O embedding e o modelo levam de 6 a 30 s. A requisição devolve 202 com o id, e a tela pergunta a cada 2 s, por até 2 min. O erro do serviço vira `situacao = 'erro'`, com a mensagem, e o formulário segue livre.
- **A decisão é gravada depois de salvar a ação.** Assim a ação nova já tem id para a ligação. A decisão sobe do painel para a página e vai num segundo pedido, dentro do mesmo "Salvar".
- **Seguir apesar da vedação exige o motivo (DN-03),** no CHECK do banco e no servidor. Só vale quando o estado é vedação. A reunião é opcional e precisa ser da própria escola (DN-11).
- **A consulta guarda o texto consultado.** Se a descrição da ação mudar, a linha avisa "consulte de novo" (`texto_mudou`). A decisão antiga não vale para um texto novo sem aviso.
- **A consulta é dado da escola:** sem GRANT ao `edumaps_leitor`, a tabela na lista de sensíveis do gate, e o verify recusa o GRANT.
- **Na manutenção, o exercício é o ano corrente:** a necessidade não tem data. A natureza só segue para a ação quando a fonte é o PDDE, porque é campo do pagamento do PDDE na ação.
- **Nenhum número de similaridade na tela.** Só o estado, os trechos, o link oficial e a versão do método.

## Validação

- Ponta a ponta com o modelo real, na escola 11000368 (PDDE Básico 2025):
  - "salário do vigia" → **a norma veda** (Res. 15/2021, Art. 4º, § 2º, II);
  - "material de limpeza" → **há base** (Art. 4º, III);
  - "troca das lâmpadas" → **há base** (Res. 6/2023, Anexo 1.1.2).
- Na tela (127.0.0.1:8080): consultar, seguir apesar com o motivo e salvar. A decisão ficou ligada à ação. A necessidade virou ação com a natureza e a decisão.
- Os dados de teste foram apagados depois.
- Suítes: Perl com 2.444 testes; vitest com 1.846; CI verde nos dois PRs.

## Achados registrados

- **#850:** a justificativa do modelo às vezes cita o rótulo interno do candidato ("O trecho T2…"). A correção é no R, depois da resposta, sem mudar o estado.

## O que deu errado e foi corrigido

- **O GitHub deu 500 na criação de PR** por alguns minutos, no GraphQL e no REST. Um laço de reenvio por minuto resolveu.
- **O commit da parte 1 dizia "Closes #840"** e fecharia a issue antes da parte 2. Virou "Refs #840" antes do PR.
- **Um `until pgrep -f` casou com a própria linha de comando** de novo e não terminava. Foi parado; o rebuild é esperado pela notificação da tarefa.

## Pendências

- **#841** (o relatório da prestação de contas com o trecho e a decisão) e **#842** (a visão da rede).
- **#850** (o rótulo na justificativa).
- **O deploy no LXC:** as changes `diretrizes_consultas` e `manutencao_natureza_diretrizes`, o worker da fila `analytics` com acesso ao Ollama, e os itens da nota 334.
