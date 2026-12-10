# Nota técnica 336: as normas indicadas na prestação de contas e na visão da rede (#841, #842); o fim do épico #837

Ciclo de 2026-12-10, depois do ciclo da nota 335. As duas últimas peças do épico #837 levam a consulta das normas do PDDE para quem não está no plano da escola: o conselheiro, pela prestação de contas, e a secretaria, pela visão da rede. Dois PRs, cada merge com o OK do developer. Com eles, o épico foi fechado.

## O que foi construído

| Peça | PR | O que entrega |
|---|---|---|
| #841 | #851 (ba51121c) | **As normas indicadas no relatório da prestação de contas** (página para PDF e CSV).<br>Por ação PDDE do exercício: o estado apontado, os trechos com a procedência e a decisão da escola, com o motivo e a reunião.<br>"Não consultada" e "sem norma"; a frase de que não é parecer. |
| #842 | #852 (47ed7c26) | **As normas na visão da rede** (`/rede/dinheiro`).<br>Por escola e programa: vedação sem decisão, vedação seguida apesar dela, sem base, não consultadas e o total.<br>Os filtros, o detalhe com o link para o relatório do plano, o prazo da prestação da rede, o CSV.<br>A consulta sem decisão passa a ficar ligada à ação. |

## Decisões

- **A procedência é gravada na consulta (DN-10).** Cada trecho citado guarda a norma, o número e a data do ato, a situação, quando foi lida, o sha256 do PDF e o do texto do trecho. Vai no `resultado` (jsonb), sem migração. A consulta anterior a isso é completada na hora do relatório com o acervo atual e marcada `acervo_atual`. Quem lê sabe se o trecho é o da consulta ou o de hoje. A classificação não muda, então segue `diretrizes-v2`.
- **O vocabulário evita "autoriza" (DN-09).** O relatório diz "trecho indicado" e "o sistema apontou". A frase fixa: "não substituem o parecer da EEx nem a análise do FNDE". O teste falha se aparecer "base que autoriza".
- **A rede só lê, no escopo que já tinha.** São as escolas dos vínculos ativos e as ações PDDE de planos não arquivados, não canceladas, no exercício pelo prazo ou pela execução. É o mesmo critério do relatório da prestação. A rede nunca dispara consulta: a decisão e o motivo continuam sendo da escola.
- **O programa vem da destinação consultada** (PDDE Básico, Qualidade, Equidade), não da ação. A ação não consultada fica em "Sem programa", porque não há destinação a ler.
- **A consulta sem decisão fica ligada à ação.** Este foi o achado da validação. Antes, só a decisão ligava a consulta à ação. A vedação apontada e não decidida, justamente a que a secretaria mais quer ver, ficava solta, e a rede a contaria como "não consultada".
  - Agora o painel sobe a consulta pronta com `decisao: null`. O `PUT .../decisao` sem decisão só liga a consulta, e nunca apaga uma decisão já gravada.
  - A linha da ação diz "· sem decisão".
  - O teste unitário com dados montados à mão não pegava isso. Só o fluxo real, com a consulta criada pela API, mostrou.

## Validação

- **#841:** ponta a ponta com o modelo real na escola 11000368 (2025).
  - "Salário do vigia" deu vedação, com os três trechos da Res. 15/2021 marcados "alterada", a data do ato, a leitura e os hashes.
  - A ação não consultada apareceu como tal. A página e o CSV foram vistos no navegador.
- **#842:** o modelo real, lido via API por uma conta de rede de teste:
  - o vigia, seguido apesar da vedação com o motivo;
  - o buffet de formatura (PDDE Qualidade), vedação sem decisão;
  - o material de limpeza, com base e fora da lista;
  - os livros, não consultados.

  A tela foi validada pelo developer. O auto mode negou ler o token da conta de teste para injetar no navegador.
- Os dados de teste dos dois PRs foram apagados.
- Suítes: Perl com 265 arquivos; vitest com 1.850 testes; CI verde nos dois PRs.

## O que deu errado e foi corrigido

- **Um flake que eu mesmo criei na #841.** O teste da prestação criava uma norma geral de 2097, o mesmo ano em que `t/05-tasks/normas_busca.t` afirma "só a geral vigente". Com `-j4`, os dois colidiam, e o CI da #851 passou por sorte. O teste foi para 2086, ano que nenhum outro usa. Regra: teste que cria norma geral usa um exercício só dele.
- **A regex do CSV** esperava o campo sem aspas. O Text::CSV põe aspas em campo com espaço.
- **`rede_escolas` devolve `cod_inep`/`nome`**, não as colunas do Censo, e não traz `tp_dependencia`. O prazo da rede sai de `rede_vinculos_ativos`.
- **O Svelte apaga o espaço antes de `{#if}`.** O texto "(sem norma…)" colava na palavra anterior. Virou uma expressão com o espaço dentro.

## Pendências

- **#850** (o rótulo interno "T2" na justificativa).
- **DN-08** (as normas da própria rede), fora da v1.
- **O deploy no LXC:** as changes `diretrizes_consultas` e `manutencao_natureza_diretrizes`, o worker da fila `analytics` com o Ollama, e os itens das notas 334 e 335.
