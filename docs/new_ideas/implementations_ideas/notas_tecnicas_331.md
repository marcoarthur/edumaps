# Nota técnica 331: a rodada DW, o Assistente que confere e a geração que vem (#818, #819)

Ciclo de 2026-12-09 a 2026-12-10. A rodada DW (seis públicos, depois da nota 330 e do Ollama local) achou duas perguntas sem resposta confiável na tela (DW-01 e DW-02). As duas foram entregues. No caminho, o teste manual do developer achou três defeitos, consertados no mesmo ciclo (#820, #817, #822). Cada plano teve as decisões do developer, e cada merge teve o OK dele.

## O ponto de partida

A rodada (`docs/personas/publicos/avaliacoes/2026-12-09-rodada-dw.md`) usou o Assistente do Censo com o modelo local e as telas da nota 330:
- o Assistente errou, com segurança, o que os painéis já mostram. Disse "só 2025, 229 na pré" para a EMEI Albertina, quando o painel mostra 133 → 99 (229 é a escola inteira), e contou 75 escolas com pré em Taubaté, quando são 67. O dicionário dele não tinha a série das matrículas nem os nascidos;
- a comparação de redes mostrava a geração só até 2025, e a queda maior vem até 2029.

## O que foi construído

| Issue | PR | Peça |
|---|---|---|
| #818 (DW-01) | #821 | **O Assistente com a série e os nascidos.**<br>A change `analytics_mv_criancas_idade` cria a MV com a regra do painel (coorte de 31 de março, as 27 UFs, as edições já nascidas), refrescada depois de cada carga.<br>A série e a MV entraram no dicionário, com a regra "pré-escola ≠ educação infantil".<br>Em cada resposta, "Respondido por <modelo> (local/remoto)" e a nota de que os painéis são a referência.<br>No modo `auto`, um aviso (toast) com o modelo, o provedor e o porquê.<br>A conferência manual: oito perguntas com o gabarito tirado do banco. |
| #819 (DW-02) | #823 | **A geração até 2029 na comparação de redes.**<br>Na pré, a coluna "Crianças até 2029", ordenável, o filtro "vão perder 15% ou mais", a frase da UF com a contagem e o CSV.<br>A geração da comparação (do #808 também) passa a vir da mesma MV do Assistente: uma regra só. |
| — | #820 | **As tabelas no markdown do Assistente.** O "markdown simples" do consentimento, usado no chat, juntava as linhas da tabela num parágrafo. Agora é uma `<table>`, sem `{@html}`, com os escapes. |
| — | #817 | **A chave mestra no Docker local.** O compose não passava `EDUMAPS_CONFIG_MASTER_KEY`, e o Painel não salvava segredo nenhum. |
| — | #822 | **O provedor do LLM editável no Painel.** O Provedor, o Modelo e a URL estavam "Em breve". E o 404 do Gemini: com só o provedor no Painel, ficavam o modelo e a URL do provedor do ambiente (o Ollama). |

## Decisões

- **Os nascidos por uma visão pronta, não pela tabela bruta.** A coorte de 31 de março e a cobertura das 27 UFs são fáceis de errar à mão, para o modelo e para a tela. A MV é a mesma para o painel, a comparação e o Assistente, e um teste confere que ela dá os números do painel.
- **O Assistente diz quem respondeu e aponta os painéis.** O modelo local acertou 4 de 8 na conferência (antes, as perguntas da rodada eram erradas, e uma passou a acertar). Ele varia de uma rodada a outra. A tela não promete o que o modelo não entrega.
- **O aviso não é erro.** Quando o modo automático escolhe o provedor, um toast amarelo diz o modelo, o provedor e o porquê. Com o provedor escolhido no Painel, nada aparece.
- **A geração, não a matrícula prevista.** A coluna e a frase dizem "as crianças já nasceram". A creche não tem futuro, porque a coorte inclui o ano corrente.
- **A contagem segue a regra da tela.** O "mil alunos" olha a rede inteira, como no #799. A tela conta 130 de 398 redes que perdem 15% ou mais; a rodada, pela matrícula da pré, contou 30 de 136.

## Resultados

- **Taubaté, pela MV:** a pré 7.939 / 7.800 / 7.295, e 6.962 → 6.436 em 2029, o mesmo do painel.
- **Conferência do `qwen3.5:9b` local (EMEI Albertina): 4 de 8.**
  - Acertou a pré da escola (133 → 99), o total (229), as 127 escolas em funcionamento e as crianças de 2029 (6.436).
  - Errou as escolas com pré (resposta vazia), a creche da rede municipal (7.189, a soma de todas as redes, em vez de 5.673), a pré da rede (um modelo de tabela vazio) e as crianças de 2025 (resposta vazia).
- **SP, pré:** a geração −14,1% até 2029; 130 das 398 redes de mil alunos perdem 15% ou mais. Ribeirão Pires tem −26,7%; Diadema, −21,2%.
- **Main ao fim do ciclo:** backend com 253 arquivos e 2.380 testes; R com 2.487; vitest com 204 arquivos e 1.796. Docker local conferido.

## O que deu errado e foi corrigido

- **O gabarito da conferência virou lixo.** O `count` e o `sum` do RPostgres vêm como `integer64`, e o `as.numeric()` os transformou em 6e-322: duas respostas certas contaram como erradas. Correção: `::int` no SQL e `as.numeric(as.character(x))`.
- **Perguntas ambíguas.** O modelo tomou "a edição mais recente" por 2029. As perguntas passaram a dizer os anos.
- **O 404 do Gemini** (#822), achado no teste do developer.
- **O CI de um PR só de `docker-compose.yml`** (#817) não roda workflow nenhum, porque todos filtram por pasta. O merge "quando o CI passar" não tinha o que esperar. O merge foi feito com a validação local e o OK do developer.

## Deploy no LXC

O roteiro (`docs/admin/deploy-lxc-2026-11-16.md`) tem os itens de #818, #820, #822 e #819. O #818 tem change nova. Se a carga do SINASC já rodou, a MV precisa de um `REFRESH` depois do `deploy_db_dev`.
