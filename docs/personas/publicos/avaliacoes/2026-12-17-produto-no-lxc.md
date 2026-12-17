# Avaliação: o produto no LXC (rodada LX, 2026-12-17)

**O que se avalia:** o EduMaps no ambiente do produto (o LXC), depois de seis semanas fora do ar (de 02/11 a 16/12) e do deploy de 16 e 17/12. Cada persona confere se a sua pergunta principal tem resposta lá, com os dados de lá. Rodada pedida pelo developer junto com o deploy ("atualize ele agora e depois rode a curadoria").

**Quem avalia:** as seis personas (P1 a P6), cada uma nas telas públicas da sua pergunta principal. As telas que exigem login (o assessor do gestor e o da rede) não foram abertas: não há conta de teste no LXC, e o agente não usa credenciais do developer.

**Material:**
- o deploy: código do `main` (c397db7f), as 219 changes (eram 137), as 18 cargas que faltavam copiadas do banco local, as MVs, o ranking pré-calculado e os jobs derivados refeitos;
- 21 rotas públicas medidas no local e no LXC, com Goiânia (5208707) e a escola 52091627;
- as consultas presas no banco do LXC durante a medição.

## O que muda entre o local e o produto

| | Local (Docker) | LXC (produto) |
|---|---|---|
| Folha de pagamento (`remuneracao_municipal`) | 857.691 linhas | **32.581.804 linhas** (38 vezes) |
| Máquina do banco | 12 CPUs, 15 GB | 4 CPUs, 7 GB |
| `statement_timeout` | — | nenhum |

A base local tem só uma parte da folha. Todas as telas feitas desde novembro foram medidas e testadas contra ela.

## O que a tela mostra, medido (segundos)

| Persona | Tela (rota) | Local | LXC |
|---|---|---|---|
| P1 | Painel da escola (perfil) | 3,7 | 4,4 |
| P1 | Indicadores, evolução, IVET da escola | até 2,2 | até 0,3 |
| P2 | Resumo e desempenho da rede | 0,02 | 0,2 |
| P2 | Contexto do IDEB da rede | 4,4 | 7,4 |
| P2 | Território e IDEB decomposto da rede | 0,4 | 0,6 |
| P2 | O dinheiro do município | 1,3 | 1,6 |
| P2 | Mapa da UF | 0,5 | 1,1 |
| P2, P5, P6 | **Comparar as redes da UF** | 3,2 | **mais de 300** |
| P3 | As conveniadas da rede | 0,4 | 0,5 |
| P4, P5 | **Fontes e métodos (`/fontes`)** | 5,2 | **mais de 180** (a consulta sozinha: 137) |
| P4 | **Dicionário da base de análise** | 2,6 | **mais de 180** |
| P5 | Anos das finanças do município | 0,05 | 0,8 |
| P5 | **O PDDE retido na UF** | 4,1 | **62** |
| P6 | **CSV da folha dos municípios da UF** | 3,5 | **mais de 180** |

Cada pedido que estoura o tempo deixa a consulta rodando no banco, em três cópias. Na medição, o load do banco chegou a 19.

## Avaliações

**P1 — Gestor escolar (diretora de escola municipal).** *Adotaria (mantido).* O painel público da escola abre no produto como no local. O assessor, que é o que a diretora mais usa, exige login e não foi visto no LXC.

**P2 — Secretaria municipal (secretário de educação).** *Adotaria em piloto (mantido, com ressalva nova).* A rede, o território, o contexto do IDEB e o dinheiro do município abrem. Mas a comparação das redes da UF não abre: é a tela que diz ao secretário onde a rede dele está entre as vizinhas. Num piloto, ela trava na frente do usuário.

**P3 — Rede privada (mantenedor).** *Adotaria em piloto (mantido).* As conveniadas da rede abrem. Nenhuma tela da P3 depende da folha.

**P4 — Academia (pesquisadora).** *Adotaria (rebaixado a "adotaria com ressalva").* O que a P4 cita é a página de fontes e métodos e o dicionário da base de análise. No produto, nenhum dos dois abre. A versão citável existe e não pode ser consultada.

**P5 — Órgãos de controle e conselhos.** *Adotaria em piloto (mantido, com ressalva nova).* O PDDE retido leva um minuto e a comparação da UF não abre. As fontes, que o conselheiro usa para conferir de onde vem o número, também não.

**P6 — Terceiro setor e jornalismo de dados.** *Adotaria (mantido, com ressalva nova).* O CSV da folha por UF, que é a pauta da P6, não sai no produto.

## Achados

| Código | Gravidade | O quê | Público |
|---|---|---|---|
| LX-01 | **bloqueia** | **A página de fontes não abre no produto.** O período da folha sai de um `min/max(ano)` sobre a `remuneracao_municipal` inteira, sem índice em `ano` e sem cache no servidor: 137 s por pedido. | P4, P5 (todos citam) |
| LX-02 | **bloqueia** | **A comparação das redes da UF, o dicionário da base de análise e o CSV da folha por UF não abrem no produto.** Todos agregam a folha inteira (32,5 milhões de linhas) a cada pedido. No local, com 857 mil, levam de 3 a 4 s. A saída é agregar a folha uma vez (MV ou tabela por município, ano e mês), como já se faz na `mv_salario_rede`, e ler dali. | P2, P4, P5, P6 |
| LX-03 | atrapalha | **O PDDE retido da UF leva 62 s no produto** (4 s no local), com os mesmos dados do PDDE. Falta achar a parte lenta (a consulta das escolas da UF no Censo aparece presa junto). | P5, P2 |
| LX-04 | atrapalha | **Sem `statement_timeout`, a consulta continua depois que o cliente desiste.** Cada pedido lento deixa três consultas rodando, e elas derrubam as outras telas. Um limite por papel do banco (o do app) protege o resto. | todos |
| LX-05 | atrapalha (processo) | **A base local não representa o produto.** A folha local tem 3% do tamanho real, e as medições das rodadas e da CI são feitas nela. Um teste de desempenho, ou uma medição no LXC antes do merge, deve fazer parte do ciclo de toda tela que agrega a folha. | — |
| LX-06 | detalhe | A unit `edumaps-analytic` no host do backend está quebrada desde 12/11 (o R roda no host `analytic`). É uma sobra; pode ser desativada. | — |

## Leitura da curadoria

O deploy funcionou: o código, as changes e os dados estão no produto, e as telas que não tocam a folha abrem em tempos parecidos com os do local. O que falha é a escala. A folha do produto é 38 vezes maior que a local, e quatro telas públicas, que servem a quatro públicos, deixam de abrir. Para o piloto da P2, LX-01 e LX-02 bloqueiam; LX-04 evita que uma tela lenta derrube as outras.

## Decisões

- Os achados viram issue só com o OK do developer. Proposta:
  - uma issue para LX-01 e LX-02, porque têm a mesma causa e a mesma saída (a folha agregada);
  - uma para LX-03;
  - uma para LX-04;
  - LX-05 entra como regra no AGENTS.md;
  - LX-06 fica registrado.
