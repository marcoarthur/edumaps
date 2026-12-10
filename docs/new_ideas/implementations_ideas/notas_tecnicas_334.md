# Nota técnica 334: as normas do PDDE, a busca e o método que diz se a despesa tem base (#838, #839, gate da #840)

Ciclo de 2026-12-10, depois do ciclo da nota 333. As três primeiras peças do épico #837 ("o que as normas do PDDE dizem sobre a ação da escola"), que saiu do caso de uso do developer, revisto pelas personas (`docs/personas/publicos/avaliacoes/2026-12-10-diretrizes-normativas.md`). Ainda não há tela: o painel é a #840, o relatório de prestação de contas a #841 e a visão da rede a #842. Cada merge teve o OK do developer.

## O ponto de partida

Quem planeja ou presta contas de uma ação paga com o PDDE pergunta: **a norma permite essa despesa?** A resposta estava espalhada em resoluções do FNDE em PDF, umas alterando as outras, sem ligação com a destinação do repasse que a escola recebe.

## O que foi construído

| Issue | PR | Peça |
|---|---|---|
| #838 | #843 (5ff259f6) | **O acervo.**<br>O manifesto curado `data_pipeline/normas/pdde.yml`, com 9 resoluções: a URL oficial, o que cada uma altera e revoga, e as destinações do PDDE Info que rege.<br>O job `NormasPdde` recorta o PDF em trechos por dispositivo, com o contexto do pai, e corta a página do DOU na norma. Recusa o texto embaralhado: a 22/2023 é a página de jornal em colunas.<br>O cartão `normas_pdde` em `/fontes`. |
| #839, PR 1 | #844 (d3d6a96f) | **A busca híbrida.**<br>O texto em português (`tsvector`) e o vetor do `bge-m3`, fundidos por RRF.<br>A busca é restrita às normas da destinação e do exercício da ação, mais as gerais vigentes.<br>A marca de vedação é lida no texto do trecho e no do pai.<br>O job `NormasPddeEmbed`. |
| #839, PR 2 | #845 (8437133e) | **O método `diretrizes-v1`.**<br>A ação e os candidatos (a busca e **todas** as vedações) vão ao `qwen3.5:9b` local, que responde um de três estados (há base, há vedação, não encontrei) com o trecho.<br>As regras duras ficam no código.<br>A chave do Painel que libera o provedor remoto, desligada por padrão.<br>O conjunto de avaliação e o runner `avaliar.pl`. |
| gate da #840 | #846 (e9021a6c) | **O conjunto v2:** 30 vedações. O v1 reprovou com 1 erro grave. |
| gate da #840 | #847 (471389d4) | **O método `diretrizes-v2`.**<br>A base curada no manifesto e a regra 4 ("há base" só citando trecho que autoriza despesa).<br>A checagem de vedação: uma segunda pergunta, só com as vedações. |

## Decisões

- **Do developer:**
  - o corpus é só o PDDE;
  - o embedding é o `bge-m3`, local ou remoto;
  - três estados, com o trecho obrigatório e um gate de avaliação;
  - **o gate da tela: zero erro grave ("há base" quando a norma veda) com cerca de 30 vedações**.
- **Dois modelos, duas funções.** O vetor é sempre do `bge-m3`, um modelo de embedding. O `qwen3.5:9b` só classifica: o Ollama nem gera vetor nele. A busca só compara vetores do mesmo modelo.
- **Todas as vedações vão ao classificador.** "Pagar o vigia" ficava na posição 271 de 548 para o vetor de "gastos com pessoal". A busca acha a base; a vedação não pode depender dela.
- **As regras no código, não no prompt.** O trecho citado tem de estar entre os candidatos. A base que cita vedação vira vedação. A vedação sem trecho de vedação vira "não encontrei". A base sem trecho de base vira "não encontrei" (v2). A resposta guarda o estado do modelo e a regra que o mudou.
- **A base é curada, não adivinhada.** Uma regex sobre "destinam-se", "aquisição de" pegava os artigos de procedimento. A lista no manifesto é auditável, e o rótulo errado recusa a carga da norma.
- **A privacidade:** a descrição da ação não sai do servidor enquanto o Painel não liberar o remoto, no embedding e na classificação.
- **Temperatura 0 e semente fixa.** Sem elas, duas rodadas deram 26 e 23 estados certos em 31, e uma teve um erro grave. A avaliação mede o método, não a sorte.
- **O raciocínio do modelo fica desligado.** Custa cerca de 1 min por ação e não melhorou o acerto nas 8 difíceis.
- **O conjunto não é ajustado depois da rodada.** As ações da v1 seguem iguais na v2, e um teste confere.

## Resultados (base local, `qwen3.5:9b`, conjunto v2: 49 ações, 30 vedações)

| Medida | Método v1 | **Método v2** |
|---|---|---|
| Estado certo | 45 de 49 | **46 de 49** |
| Estado e dispositivo | 37 de 49 | **38 de 49** |
| **Erro grave** | 1 de 30 | **0 de 30** |
| Vedação falsa | 1 de 16 | **0 de 16** |

- **O acervo:** 8 normas e 548 trechos, todos com o vetor do `bge-m3`; 17 vedações e 20 trechos de base.
- **A cobertura:** 6 de 39 destinações de 2025 têm norma própria (o PDDE Básico).

**Main ao fim do ciclo:** o backend com 262 arquivos e 2.432 testes; o R inteiro passa. O frontend não mudou. As imagens Docker locais foram conferidas pelo md5.

## Achados registrados, não apurados

- **"Não encontrei" é o estado mais fraco** (1 de 3): a reunião com as famílias e a vacinação saem "há base". A tela (#840) deve tratar a resposta como "confira", nunca como "pode".
- **O art. 2º da 6/2023 é uma base larga** (a finalidade de proteção no ambiente escolar).
- **O custo da regra 4:** o cartório da UEx (B09) virou "não encontrei", porque o modelo citou o art. 8º.
- **As ações do conjunto são escritas à mão:** não há ações reais do PDDE no banco. Trocar por ações reais quando houver usuários.
- **O acervo:** a alteração não é aplicada ao texto da 15/2021, e faltam normas com link oficial (Educação Conectada, Escola e Comunidade e as do PDDE Equidade).

## O que deu errado e foi corrigido

- **Um `has log` duplicado** na base dos jobs recursava sem fim e travava o teste.
- **O R novo fora do `Collate`** quebrou o build do `analytic`.
- **A change com o CHECK do modelo** falhou nos vetores antigos sem modelo; agora os zera antes.
- **O plumber entrega a lista de objetos como `data.frame`,** e o `auto_unbox` faz da lista de um item um escalar. A entrada foi normalizada, e a saída usa `I()` no R e é normalizada no Perl.
- **O nome do anexo entre aspas** ("Rol … das Proibições") marcava vedação.
- **O inventário de dependências do CI** pediu `Mojo::Server` no cpanfile.
- **Um `pkill -f` pegou o próprio shell,** e um `until pgrep` casou com a própria linha de comando. O processo agora é esperado pelo PID.

## Pendências

- **#840** (o painel), **#841** (o relatório de prestação de contas) e **#842** (a visão da rede).
- **O deploy no LXC**, com os itens do roteiro `docs/admin/deploy-lxc-2026-11-16.md`:
  - as changes `clean_normas_pdde`, `clean_normas_trecho_busca` e `clean_normas_trecho_base`;
  - as cargas `NormasPdde` e `NormasPddeEmbed`;
  - o Ollama com o `bge-m3` e o `qwen3.5:9b`, ou o remoto liberado no Painel.
