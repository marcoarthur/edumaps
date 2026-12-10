# Nota técnica 337: o assessor do gestor, v1 (#855, #856): o perfil da escola, os sinais de regra e "O que merece atenção"

Ciclo de 2026-12-10, depois da nota 336. Dois PRs, cada merge com o OK do developer, entregam a v1 do assessor do gestor (épico #854): a que entra no **piloto da P2** (decisão do developer de 2026-12-10).

O embasamento é Evangelista (2018), `Z:17800`, lido antes da proposta. O trabalho aponta como dificuldades do PDDE nas escolas o saldo sem uso, a falta de planejamento e a prestação de contas fora do prazo. O desenho segue a rodada `docs/personas/publicos/avaliacoes/2026-12-10-assessor-perfil.md` (AS-01 a AS-12).

## O que foi construído

| Peça | PR | O que entrega |
|---|---|---|
| #855 | #860 (6c5a0c3c) | **O perfil da escola numa leitura só**, com a procedência de cada bloco: a escola, IVET, INSE, IDEB, matrículas, o PDDE, a manutenção e a prestação.<br>**As cinco regras `assessor-v1`:** o saldo parado (só para quem registra o PDDE no plano), o PDDE sem gasto registrado (para quem não registra), as necessidades essenciais sem fonte, a prestação de contas chegando e a pendência no FNDE.<br>**O rastro** em `clean.assessor_apontes`; a rota de leitura; o cartão `metodo_assessor` em `/fontes`; o método em `docs/analises/assessor.md`. |
| #856 | #861 (2bb83eab) | **"O que merece atenção" no painel da escola:** até três apontes pelo prazo, e o resto em "ver todos". Cada um vira ação do plano, vira necessidade de manutenção ou é dispensado com o motivo.<br>**O desfecho** com o hash da parte estável dos dados; os apontes novos no **resumo das 07:00**, no mesmo e-mail; a origem da ação na auditoria do plano, fora da prestação de contas.<br>A ajuda `o-que-merece-atencao.md`. |

## Decisões

- **Regras, não modelo.** São cinco regras deterministas sobre o perfil, sem modelo de linguagem e sem nota composta. Cada aponte se confere à mão: a frase, os dados que o dispararam (jsonb) e a versão das regras. O modelo de linguagem fica para a peça 3 (#858, o que a norma permite), que espera o acervo das destinações (#857).
- **"Parado" só para quem registra (AS-02).** O saldo parado reaproveita o `PddeEscola::saldo_parado`, que só vale para a escola com ação PDDE no plano. Para a escola que não registra, a regra é outra, e a frase diz "recebeu R$ X… e o plano não registra gasto: registre…". Isso não a acusa diante da secretaria por um gasto que o sistema não vê.
- **Um aponte só para as necessidades (AS-01).** As necessidades essenciais abertas sem fonte formam um aponte com a lista curta e o custeio e o capital recebidos, não um aponte por necessidade.
- **O prazo da prestação tem fallback dito (AS-05).** Vale o prazo da rede (`rede_pdde_prazos`, vazio no dev); sem ele, o fim do exercício, e a frase diz que a rede não informou. A janela é de 0 a 60 dias (`$PRESTACAO_DIAS`).
- **O desfecho vale enquanto o dado estável não muda.** Cada regra declara a parte estável dos dados: o valor e o mês do saldo; o ano e o recebido; os ids das necessidades; o prazo e as contagens; o exercício e o dono da pendência. Os dias que passam ficam de fora; com eles no hash, o aponte dispensado voltaria todo dia. O upsert mantém o desfecho e o `notificado_em` com o mesmo `dados_sha`; dado novo reabre o aponte e o torna novidade no resumo.
- **O resumo não cria um segundo e-mail (AS-04).** Os apontes entram no `PlanosAlertas` como o saldo parado e o prazo da prestação: para os mesmos gestores (plano vigente com alertas ligados), com os ids na assinatura e o `notificado_em` gravado só depois do envio. O consentimento é o mesmo dos alertas do plano.
- **A origem vai ao histórico, não à prestação (AS-08).** A ação criada de um aponte grava a origem (o aponte, a regra e a versão) nos detalhes da auditoria do plano. `acao_criar` só aceita a `origem` vinda do código: a API dos planos filtra os campos por lista. O relatório da prestação continua a citar só a norma consultada e a decisão da escola, e um teste confere isso no modelo e na API.
- **Dados da escola, sem GRANT ao leitor.** `clean.assessor_apontes` entrou na lista de sensíveis do gate; o `/fontes` publica as regras, não os apontes.

## Validação

- **#855:** o perfil e as regras rodaram no Docker local contra duas escolas reais do dev:
  - a 13073281, com pendência da UEx e da EEx em 2025;
  - a 13087983, com R$ 73.718,00 em 2025 e sem plano, que recebe o aponte "recebeu… e o plano não registra gasto".

  As duas rodaram numa transação com rollback, sem deixar rastro.
- **#856:** a tela foi validada pelo developer.
- **Suítes:** Perl com 267 arquivos (`-j4`), PASS; vitest com 211 arquivos e 1.858 testes, mais o build; CI verde nos dois PRs.

## O que deu errado e foi corrigido

- **O `fontes.t` reprova "decis…" em todo o corpo de `/api/fontes`,** um filtro contra a situação interna de licença, e isso inclui o histórico das versões. O cartão e o histórico do `assessor-v1` foram reescritos com "a escolha do gestor".
- **A mensagem de commit da #860 saiu sem a linha em branco depois do assunto,** e o corpo inteiro virou assunto. Foi corrigida com amend no branch, antes do merge.
- **A primeira rodada do backend no CI da #860 falhou no `apt-get` do runner,** sem o espelho do Ubuntu e antes de qualquer teste. Passou na reexecução, sem mudança de código.

## Pendências

- **#857:** o acervo das destinações mais comuns, com o OK do developer para cada download. Ela destrava a #858, o que a norma permite para cada aponte.
- **#859:** os apontes na visão da rede, com o desfecho (AS-06) e o aviso de prazo não informado (AS-05).
- **AS-03:** a infraestrutura do Censo (acessibilidade) entra depois dos sinais do dinheiro, com o ano do Censo e "já resolvido".
- **O deploy no LXC,** a partir de 18/12, inclui as changes `assessor_apontes` e `assessor_desfecho`.
