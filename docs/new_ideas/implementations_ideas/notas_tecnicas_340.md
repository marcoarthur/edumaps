# Nota técnica 340: as dores de um diretor de capital no assessor (#865–#870)

Ciclo de 2026-12-11, depois da nota 339. Vem da consulta simulada do developer ao diretor de uma EMEF de São Paulo (INEP 35053454), conferida contra o banco e o acervo. Seis PRs:
- o #872, com o OK do developer;
- os outros cinco no modo autônomo (10:49 a ~15:49), com merge em CI verde e cada decisão no Telegram.

## O que foi construído

| Peça | PR | O que entrega |
|---|---|---|
| #865 | #872 (2aa8e0ac) | A biblioteca **ou** a sala de leitura no painel público. A grade de infraestrutura passou a tratar 0 e 1 como "não tem" e "tem": antes, só o `false` contava como "não tem". |
| #867 | #873 (80797180) | `assessor-v3`: o custeio ou o capital do plano acima do recebido no ano (`natureza_excede`). |
| #868 | #874 (4577ed0f) | `assessor-v4`: o que a norma prevê nos apontes de pendência e de prazo. A marca curada `consequencia:` (`normas-pdde-v4`), reaplicável sem PDF (`--arg marcas=1`). |
| #866 | #875 (944277d0) | `assessor-v5`: a que programa do PDDE a escola pode aderir. Os critérios curados (`elegibilidade-v1`, `backend/share/elegibilidade.yml`): o PDDE Equidade 2026 (SRM, Água e Campo, sete Diversidades) e o Escola e Comunidade (grupos A a C). O semáforo atende/depende/não atende e um gate de 40 casos. |
| #870 | #876 (ba797bc1) | `assessor-v6` e `manutencao-v2`: o material de educação especial e a sala de AEE, só com matrícula da educação especial. O assessor sincroniza o plano de manutenção. Novo aponte `inclusao_sem_recurso` (de N para M alunos, com o ano do Censo). |
| #869 | #877 (a9c21512) | `assessor-v7`: as janelas de adesão informadas pela rede ou pelo admin, com o link do aviso oficial. O aviso `adesao_aberta` vai à escola compatível, com o prazo no fim da janela. |

## Decisões

- **Os critérios de elegibilidade são curados à mão, não lidos do PDF.** O Anexo I da 8/2026 põe a elegibilidade e a priorização lado a lado, e a extração as embaralha. O arquivo tem versão, e cada critério tem o dispositivo.
- **O arquivo de critérios mora em `backend/share`.** O assessor o lê em produção, e a imagem do backend só leva `backend/`. O acervo de normas segue em `data_pipeline/normas`, porque é carga.
- **"Atende" só com tudo conferível (EL-01).**
  - O que o dado não confere fica "depende", com quem resolve: a adesão da rede às políticas, a lista prévia da Secadi, o professor especializado.
  - O "depende" só por falta de dado não vai ao aponte, porque "pode atender a tudo" seria ruído.
  - O erro grave do gate é "atende" indevido; deu zero em 40 casos.
- **A armadilha do YAML::XS.** O alias (`*diversidades`) é o mesmo valor em todos os programas: atribuir a `criterios` vazava um subeixo para os outros. A lista montada vai para uma chave nova (`lista`), e um teste confere a contagem por subeixo.
- **Nunca promessa (EL-06).** Os textos nunca dizem "tem direito" nem "solicite", e sempre avisam que a prioridade não é avaliada. Os testes conferem os dois.
- **O assessor sincroniza o plano de manutenção (#870).** Só assim a falta do Censo existe sem o gestor abrir a tela (a EMEF tinha zero necessidades). A sincronização é idempotente e não toca no que o gestor decidiu. Ela roda só fora de transação.
- **"Já resolvido" é o descarte da necessidade.** Ele não volta pela sincronização. Dispensar o aponte vale até o dado mudar (outro ano do Censo ou outra matrícula).
- **A fonte do calendário é só o que a rede e o admin informam (#869).** Ler as páginas do MEC e do FNDE seria download. Sem janela informada, nada é dito, e o link do aviso oficial é obrigatório (https).
- **O aviso de adesão só vai à escola que atende ou depende.** A que não atende não é incomodada. O prazo do aponte é o fim da janela; fora dela, o aponte se encerra.
- **O admin informa as janelas nacionais pela API, sem tela por ora.** A rede tem a tela, na página do dinheiro.
- **Sem teto de três apontes no modelo (AS-01).** A ordem pelo prazo já põe os do dinheiro e do prazo primeiro, e um teto esconderia da rede o que ela vê.
- **Um teste intermitente, corrigido.** As normas de teste de #858 e #868 valiam "sem fim" e invadiam os exercícios 2097–2099 do `normas_busca.t` com `-j4`. Agora valem só no próprio exercício.
- **Uma regex do Postgres.** O `CHECK` com `{4,500}` passa do limite de 255 repetições e só falha no INSERT. A troca foi para `\S+` com `length() <= 500`.

## Validação

- Perl: 273 arquivos e 2.552 testes no fim. Os novos:
  - `elegibilidade.t` (o gate);
  - `assessor_inclusao.t` (60870001);
  - `assessor_consequencias.t`;
  - `t/04-api/rede/adesoes.t` (60869001–3).
- vitest: 214 arquivos e 1.871 testes; build ok. CI verde em todos os PRs.
- Na base local, a EMEF 35053454 ganhou três apontes:
  - o aponte do PDDE sem registro;
  - "35 alunos da educação especial (Censo 2025) … não declara material pedagógico de educação especial";
  - o SRM, as Diversidades da Educação Especial, da ERER e das Escolas Sustentáveis como "pode atender, dependendo da adesão da rede".

## Pendências

- O LXC (a partir de 18/12): `deploy_db_dev` (as changes `assessor_*`, `norma_trecho_consequencia` e `adesao_janelas`), `NormasPdde --arg marcas=1` e as imagens.
- A validação visual pelo developer dos novos apontes e da tela de janelas da rede.
- ~~A tela do admin para as janelas nacionais.~~ Feita na PR #878 (12/12), com o OK do developer.
- A #871 (o IDEB decomposto, épico #689) fica fora do assessor.
- ~~A lista dos municípios do Marajó.~~ Feita na PR #878 (`elegibilidade-v2`): a mesorregião do IBGE vem do próprio Censo.
