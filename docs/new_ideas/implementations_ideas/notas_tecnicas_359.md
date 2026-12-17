# Nota técnica 359: o Mural Público da Escola (épico #962)

Ciclo de 2026-12-17, depois da nota 358. O épico nasceu da rodada MP ([`avaliacoes/2026-12-17-mural-publico.md`](../../personas/publicos/avaliacoes/2026-12-17-mural-publico.md)), da literatura ([`mural-publico-literatura.md`](../../analises/mural-publico-literatura.md)) e da spec v1.1 ([`mural-publico-spec.md`](../../analises/mural-publico-spec.md)), com as decisões do developer de 17/12. As nove issues foram mergeadas no mesmo dia, uma a uma, com o OK do developer em cada PR.

| PR | Issue | O quê |
|---|---|---|
| #965 | #953 | A base: a projeção publicada, o filtro de dados pessoais e o controle de publicação |
| #966 | #955 | Ações e metas do plano de gestão |
| #967 | #954 | A página pública `/mural/:inep`, HTML no servidor |
| #968 | #956 | Documentos (a versão atual) |
| #969 | #957 | Parcerias com CNPJ válido e a contestação |
| #970 | #958 | As deliberações das reuniões |
| #971 | #959 | O resultado agregado das pesquisas |
| #972 | #960 | O demonstrativo do PDDE |
| #973 | #961 | A rede vê, suspende e liga o período eleitoral |

## O que foi construído

- **A projeção publicada (#953).**
  - **O que vai ao ar:** nunca o objeto da gestão, e sim uma projeção dele (`clean.mural_entradas.conteudo`), montada por tipo (`registrar_tipo`). Antes de ir ao ar, a projeção passa pelo filtro de dados pessoais (`pii_problemas`): CPF, e-mail, telefone e as chaves que nunca vão, como ata, resposta livre, contato e participantes.
  - **A releitura:** cada leitura reprojeta (`atualizar`). Se a origem some, a entrada vira histórico; dado pessoal novo despublica.
  - **O denominador:** o "N de M" é público (MP-06), com o selo "autodeclarado" e o aviso de que o Mural não substitui o portal de transparência.
- **A página pública (#954).** `/mural/:inep` é HTML renderizado no servidor, sem login e sem JavaScript, indexável (MP-08). O nginx do LXC e o do Docker encaminham `/mural/` ao backend.
- **Os tipos.** Cada um tem a sua tabela interna (`clean.mural_*`, sem GRANT ao `edumaps_leitor`) só com o que o Mural usa além da origem:

  | Tipo | O que publica | O que nunca vai |
  |---|---|---|
  | Ação e meta (#955) | situação, prazo, cargo do responsável (o nome só com o OK), resumo, indicador e medição | — |
  | Documento (#956) | tipo, versão atual, descrição; o arquivo só com a confirmação de que foi conferido | ata (bloqueada) |
  | Parceria (#957) | entidade com CNPJ válido (dígitos conferidos), assunto, finalidade, vigência, base legal, cadastro na Receita e área | responsável externo, contato, endereço, observações |
  | Reunião (#958) | título, data e as deliberações escritas para o Mural; "aprovada pelo conselho em dd/mm" | a ata, a pauta, os participantes, o local, o link |
  | Consulta (#959) | o agregado das perguntas de escolha, com mínimo de 10 respostas e a opção com menos de 3 em "outras"; a metodologia | as respostas livres |
  | PDDE (#960) | por exercício, o recebido do FNDE (selo oficial e fonte), o gasto declarado no plano (selo de autodeclarado), o saldo estimado e a nota | a lista do que foi comprado, o fornecedor, a nota fiscal |

- **A contestação (#957, MP-07).**
  - **Na página:** um formulário sem login, com isca para robôs e no máximo 3 envios por origem em 24 h. A origem é guardada como HMAC do IP, nunca o IP.
  - **O que fica público:** o texto de quem contesta não aparece; aparecem a data, o prazo e a resposta.
  - **A resposta da escola:** passa pelo filtro de dados pessoais. O prazo é de 15 dias (proposta).
- **A rede (#961, MP-05).** `clean.mural_suspensoes` e `clean.mural_periodos_eleitorais`.
  - **O fora do ar:** `fora_do_ar` é conferido em cada pedido, no feed, na contestação e no arquivo. Suspender tira tudo do ar e não apaga nada.
  - **O cache:** a página passou a `no-cache` (era `max-age=60`) para a suspensão sair do ar na hora.
  - **O período eleitoral:** o produto sugere as datas, de três meses antes do 1º turno ao último domingo de outubro da eleição da esfera da rede, e lembra 90 dias antes. Não liga sozinho.

## Decisões de design

- **Uma projeção por tipo, um filtro só.** Os tipos se registram na base e trazem a projeção, o "pode publicar" e os campos que só o Mural usa. O gate da LGPD fica num lugar só e vale para todos. Tipo novo não pode esquecer o filtro.
- **A origem é a fonte da verdade.** O Mural não guarda cópia para editar: reprojeta na leitura. O gestor muda a ação e o Mural muda junto; apaga a ação e a entrada vira histórico (MP-09).
- **Texto para publicar à parte do texto interno.** Ata, pauta e descrição interna nunca vão. O que vai é escrito para ser publicado (as deliberações, a metodologia, a base legal, a nota do PDDE) e passa pelo mesmo filtro.
- **O agregado, nunca a lista.** Nas pesquisas, mínimo de 10 e "outras" abaixo de 3; no PDDE, só os totais (o caso da escola assaltada depois de expor a lista de compras, na literatura).
- **O selo diz de onde vem.** No PDDE, os dois selos lado a lado: o recebido é oficial e o gasto é autodeclarado.
- **A rede decide, o produto lembra.** O período eleitoral e a suspensão são da secretaria. O motivo da suspensão é interno; a família lê só que o Mural está suspenso e que nada foi apagado.

## Medições no LXC

| Rota | Tempo |
|---|---|
| `/mural/35009604` (#954 a #961) | 0,10 a 0,19 s |
| feed da API do Mural | 0,09 s |

A conta do PDDE lê a `pdde_fnde_repasse` (1,4 milhão de linhas no local) pelo índice `(codigo_inep, ano)`.

## Testes

| Ponto | Backend | Vitest |
|---|---|---|
| Antes do épico (nota 358) | 2.804 testes | — |
| Ao fim | 298 arquivos e 2.943 testes | 228 arquivos |

O build também passou. Um arquivo de teste por tipo (`t/04-api/gestor/mural*.t`), mais a página (`t/04-api/mural_pagina.t`) e a rede (`t/04-api/rede/mural.t`).

## A CI pegou

- **#973:** o `check_dependencies` acusou o `Time::Seconds` fora do `cpanfile`; trocado pela constante de um dia (PR com o commit de correção).

## Em aberto (propostas a confirmar com o developer)

- o prazo de 15 dias para a escola responder à contestação;
- a taxonomia da área temática das parcerias (hoje só a da base das associações);
- os limiares do Saeb por escola (10 e 3), no documento do Inep, que ainda não foi lido;
- o demonstrativo do PDDE sem gasto registrado não vai ao ar (proposta; a alternativa é publicar o recebido com o aviso);
- com o jurídico: se o Mural é publicidade institucional;
- da spec v1.1, seguem em aberto a moderação e a herança.
