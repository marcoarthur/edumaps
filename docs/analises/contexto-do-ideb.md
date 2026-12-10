# O contexto do IDEB: a escola no território e a síntese da rede (`contexto-v4`)

Método da base do épico #689. A versão `contexto-v1` cobre a ligação de cada escola
ao setor censitário (#690). A síntese de correlações (#691) e as telas
entram nas versões seguintes deste documento.

**Base de origem:** EPIFÂNIO, I. M. R. *Mapeamento multidimensional das
condições territoriais, institucionais e socioeconômicas das notas do IDEB
da rede municipal de São José dos Campos – SP*. TGI, Geografia, FFLCH-USP,
2025.

## 1. A unidade: o setor censitário que contém a escola

Cada escola em funcionamento no Censo Escolar (o ano mais recente, ou o ano
pedido) é ligada ao setor do Censo Demográfico 2022 que contém a coordenada
dela. A ligação é por ponto-em-polígono, em SIRGAS 2000 (4674). O setor
precisa ser do mesmo município da escola.

| Situação | Resultado |
|---|---|
| A coordenada está num setor do município da escola | `codigo_setor` preenchido |
| A escola não tem coordenada | sem setor, `motivo_sem_setor = sem_coordenada` |
| A coordenada cai fora de qualquer setor do município da escola (inclusive no setor de um município vizinho) | sem setor, `motivo_sem_setor = fora_do_municipio` |

A escola nunca recebe o setor vizinho em silêncio.

**A alternativa:** a área de influência, isto é, a média dos setores
ponderada pela área dentro de um raio, continua em
`clean.escola_entorno_socioeconomico` (`influencia-v1`, raio de 1 km). Onde
ela não foi calculada, a leitura diz "área não calculada".

## 2. Os indicadores do setor

| Coluna | Conta (Censo 2022 por setor) |
|---|---|
| `renda_media` | rendimento nominal médio mensal do responsável pelo domicílio (R$) |
| `pct_branca`, `pct_preta`, `pct_parda`, `pct_indigena` | pessoas da cor ÷ pessoas de cor declarada (branca, preta, amarela, parda, indígena) |
| `pct_analfabeto_15mais` | pessoas de 15 anos ou mais que não sabem ler e escrever ÷ pessoas de 15 anos ou mais |
| `pct_esgoto_inadequado` | DPPO com fossa rudimentar, vala, rio/lago ou sem esgoto ÷ DPPO com destinação conhecida |
| `pct_agua_sem_rede` | DPPO sem água da rede geral ÷ DPPO com abastecimento conhecido |

**Formato:** as proporções vão de 0 a 1. O saneamento usa a mesma
classificação do bloco B do IVET.

**Não publicado por setor no Censo 2022 (#238):** escolaridade dos adultos
e renda per capita. Essas colunas não existem nesta base. O TGI também não
as usa: usa a renda e o analfabetismo.

## 3. Ausência não é zero (#154)

**A supressão é tratada por variável.** O IBGE escreve "X" na célula
suprimida por sigilo, e a carga grava NULL. Uma proporção fica ausente
quando alguma contagem de que ela depende é NULL.

**A marca do setor é só proveniência.** O flag `supressao_celula_pequena`
quer dizer "alguma célula suprimida", e vira a marca `setor_suprimido`.
Hoje 409.864 dos 468.097 setores têm o flag, e a maioria tem renda, cor e
alfabetização. Tirar o setor inteiro deixaria quase todas as escolas sem
dado.

## 4. Materialização e versão

- **Tabela e refresh:** `analytics.escola_territorio`, preenchida por
  `analytics.refresh_escola_territorio(ano, uf, escolas)`. O refresh é
  idempotente e pode rodar por UF.
- **Task do Minion:** `refresh_escola_territorio`, na fila `analytics`.
- **Tempo:** no Docker local, SP inteiro levou cerca de 13 s e o país
  inteiro, 39 s.
- **Resultado no país (Censo Escolar 2025, 180.540 escolas em
  funcionamento):**
  - 145.208 com setor;
  - 34.806 sem coordenada;
  - 526 fora do município.
- **Versão:** `contexto-v1`. Mudar uma conta desta página sobe a versão.

## 5. Conferência com o TGI

São José dos Campos, rede municipal, IDEB 2023, escolas com setor:

| Etapa | Escolas | Renda | % pretos | % analfabetos |
|---|---|---|---|---|
| Anos iniciais | 65 de 66 | +0,29 | −0,35 | −0,46 |
| Anos finais | 45 de 45 | +0,58 | −0,60 | −0,57 |

O coeficiente é o de Pearson. As direções são as mesmas do TGI. A síntese
com intervalo e classificação é a #691.

## 6. A síntese: o que pesa no IDEB da rede (`contexto-v2`, #691)

Para uma rede municipal e uma etapa (anos iniciais ou finais), a síntese
mede a associação do IDEB das escolas com cada fator, sempre **dentro da
rede**. Juntar municípios dilui a relação: em SP, a renda cai de +0,34, a
mediana dentro de cada rede, para +0,19 com todas as escolas juntas.

**Escolas:** as da rede municipal (dependência 3) em funcionamento, com
IDEB na edição mais recente da etapa na UF.

| Grupo | Fator | Fonte | Esperado |
|---|---|---|---|
| Território | renda média do responsável no setor | §2 | + |
| Território | % de pessoas pretas no setor | §2 | − |
| Território | % de analfabetos (15 anos ou mais) no setor | §2 | − |
| Território | % de domicílios com esgoto inadequado no setor | §2 | − |
| Alunos | INSE da escola (SAEB mais recente) | `clean.inse` | + |
| Alunos | % de alunos brancos entre os de cor declarada | Censo Escolar | + |
| Alunos | distorção idade-série da etapa (ano da edição, ou o mais próximo) | INEP | − |
| Gestão e estrutura | % de docentes com licenciatura (proxy da formação adequada) | Censo Escolar | + |
| Gestão e estrutura | infraestrutura: parte de 5 itens (quadra, biblioteca ou sala de leitura, laboratório de informática, de ciências, internet para os alunos) | Censo Escolar | + |
| Gestão e estrutura | IRD, IED, ICG, ATU, HAD | INEP (#698) | dado a carregar |

**As contas:**
- **Coeficiente:** Spearman, com postos médios nos empates. O Pearson vai
  junto, para o CSV.
- **Intervalo de 95%:** bootstrap com 1.000 reamostragens das escolas, que
  reamostra os pares de postos da amostra original (uma aproximação usual).
  A semente é fixa por rede, etapa e fator, então a resposta se repete.
- **Tipo:** a relação é **nula** quando o intervalo cruza o zero. Senão, é
  positiva ou negativa, com força fraca (|ρ| < 0,3), moderada (< 0,5) ou
  forte. A direção **confirma** a literatura ou é **contraintuitiva**.
- **Mínimo:** 15 escolas com IDEB e com o fator. Abaixo disso, não há
  coeficiente:
  - para a rede: "rede pequena demais para esta leitura";
  - para o fator: "sem dado".
- **Frase de leitura, gerada por regra:** compara a mediana de |ρ| dos
  grupos de território e de alunos com a do grupo de gestão, e cita as duas
  relações mais fortes e as contraintuitivas.
- **Avisos fixos:** associação não é causa; a correlação é entre escolas,
  não entre alunos (falácia ecológica); os anos dos dados são diferentes.

**Reprodução:** `edumapsr::contexto_ideb_sintese(dados)` refaz a síntese a
partir da base. O bootstrap do R usa o gerador do R, então os limites do
intervalo podem diferir na segunda casa.

**Replicação do TGI** (São José dos Campos, base local, 2026-12-01):

| Fator | Anos iniciais (66 escolas) | Anos finais (45 escolas) | TGI |
|---|---|---|---|
| Renda do setor | positiva 0,49 | positiva 0,63 | positiva |
| % pretos no setor | negativa −0,28 | negativa −0,50 | negativa |
| % analfabetos no setor | negativa −0,43 | negativa −0,43 | negativa |
| INSE | positiva 0,87 | positiva 0,80 | maiores notas com INSE mais alto |
| % brancos na matrícula | positiva 0,67 | positiva 0,62 | positiva |
| Distorção idade-série | negativa −0,54 | negativa −0,61 | negativa |
| % docentes com licenciatura | nula | nula | nula ou negativa fraca |
| Infraestrutura | nula | nula | positiva em geral (por item) |

Todas as direções batem com o TGI. A infraestrutura sai nula no índice; o
TGI olhou item a item, e os itens ficam no CSV (#696).

## 7. A base, os CSVs e a reprodução fora da plataforma (#696)

- **Bloco "Contexto do IDEB" na base de análise** (`/base-analise`, uma UF
  por vez). Ele traz:
  - o setor da escola e o motivo de ficar sem setor;
  - a marca de célula suprimida;
  - os indicadores do setor (§2);
  - a % de brancos na matrícula;
  - a distorção idade-série dos anos iniciais e finais (no ano mais próximo
    da edição do IDEB);
  - o índice de infraestrutura do contexto.

  Com os blocos desempenho (IDEB), inse e docencia (`prop_licenciatura`), a
  base tem todas as colunas da síntese. As versões vão no fim:
  `ano_setores`, `ano_distorcao` e `versao_contexto`.
- **A síntese de todas as redes da UF:**
  `/api/base-analise/contexto-ideb-redes.csv?uf=`, com o dicionário em
  `/api/base-analise/contexto-ideb-redes-dicionario.csv`. Tem uma linha por
  rede, etapa e fator (a tabela da #695).
- **A síntese de uma rede:** o botão "Baixar CSV da síntese" na página
  traz os fatores e a correlação de cada item de infraestrutura.
- **Reprodução em R:**

  ```bash
  cd analysis/edumapsr
  Rscript inst/scripts/contexto_ideb_replicar.R http://localhost:8080 SP 3549904 anos_finais
  ```

  O script baixa a base, chama `contexto_ideb_de_base()` e
  `contexto_ideb_sintese()`, e mostra a síntese. Em São José dos Campos, nos
  anos finais, os nove ρ batem com os da plataforma. Os limites do intervalo
  podem diferir na segunda casa, porque o gerador do bootstrap é outro.
- **Cartão em Fontes e metodologia:** "Contexto do IDEB do EduMaps", com a
  versão citável e o histórico (`contexto-v1`, `contexto-v2`).

## 8. Além do INSE: a correlação parcial (`contexto-v3`, #707)

Em quase toda rede, o território do setor e o perfil dos alunos andam
juntos com o nível socioeconômico da escola. A frase "acompanha o território
e o perfil dos alunos" podia ser lida como duas forças separadas. A
avaliação da P4 (CX-02) mediu isso com a correlação parcial: com o INSE na
conta, quase toda a relação do território some.

**A conta:**
- **Fatores:** para cada fator que não é o INSE, a correlação parcial de
  Spearman do fator com o IDEB, dado o INSE da escola, calculada sobre os
  postos com a fórmula `(ρxy − ρxz·ρyz) / √((1−ρxz²)(1−ρyz²))`.
- **Escolas:** só as que têm o fator, o IDEB e o INSE, no mínimo 15.
- **Intervalo de 95%:** o mesmo bootstrap de 1.000 reamostragens, agora das
  triplas de postos, com semente fixa.
- **Tipo da parcial:**
  - **resiste ao INSE:** o intervalo não cruza o zero e o sinal é o da
    relação simples;
  - **some com o INSE:** o intervalo cruza o zero;
  - **inverte:** o intervalo não cruza o zero, mas o sinal é o oposto;
  - **já era nula:** a relação simples já era nula, e a parcial é só
    informada.
- **Limite:** a parcial controla só o INSE, não os outros fatores.

**A frase de leitura:**
- **Segunda frase:** diz o que deixa de acompanhar o IDEB com o INSE na
  conta e o que continua.
- **Primeira frase:** quando algum fator do território com relação clara
  tem parcial calculada e nenhum deles resiste, ela deixa de separar
  território e alunos ("acompanha o perfil dos alunos e o território, que
  andam juntos com o nível socioeconômico").

**Na tela:** o gráfico de intervalos ganha, embaixo de cada fator, uma
linha cinza mais fina com a parcial; o ponto fica vazado quando a relação
some com o INSE. A tabela ganha as colunas "ρ além do INSE" e "Além do
INSE". A comparação entre as redes diz em quantas redes com relação clara o
fator resiste ao INSE.

**Nos CSVs e no R:**
- **Colunas novas:** `rho_parcial_inse`, `ic95_parcial_inferior`,
  `ic95_parcial_superior`, `n_escolas_parcial` e `tipo_parcial`, no CSV da
  síntese e no das redes da UF.
- **R:** `contexto_ideb_sintese()` calcula a mesma parcial quando os dados
  têm a coluna `inse`.

**Exemplos (base local, 2026-12-01):**

| Rede, etapa | Fator | ρ | ρ além do INSE | Tipo |
|---|---|---|---|---|
| Taubaté, anos iniciais | renda do setor | +0,47 | −0,01 | some com o INSE |
| Taubaté, anos iniciais | distorção idade-série | −0,55 | −0,26 | resiste ao INSE |
| São José dos Campos, anos iniciais | renda do setor | +0,49 | +0,07 | some com o INSE |
| São José dos Campos, anos finais | renda do setor | +0,63 | +0,19 | some com o INSE |

**O que muda na leitura do TGI:** em Taubaté e em São José dos Campos, o
peso do território no IDEB passa, em boa parte, pelo perfil
socioeconômico dos alunos que a escola atende. Na Figura 34 do TGI, as
duas aparecem como forças separadas.

## 9. O aviso sobre a cor (#706)

**Quando aparece:** quando um fator de cor (`pct_preta`,
`pct_brancos_matricula`) entra na frase de leitura, seja entre as duas
relações mais fortes, seja na frase do "além do INSE". Nesse caso, a síntese
traz o campo `aviso_cor`.

**O texto:**
- **base fixa:** a cor mede a desigualdade do território e da matrícula,
  não um atributo dos alunos;
- **complemento, pela parcial da própria rede (§8):**
  - **some:** a relação acompanha a renda e o perfil socioeconômico;
  - **resiste ou inverte:** pode refletir desigualdades que o INSE não mede;
  - **sem parcial:** a frase geral.

**Onde aparece:** na tela, junto da frase de leitura e no quadro das pontas,
e como linha de nota nos CSVs da síntese e dos extremos.

**Versão:** o aviso não muda a conta, e a versão continua `contexto-v3`.

## 10. No limite (#708)

**O problema:** o bootstrap do backend e o do R usam geradores diferentes.
Quando uma ponta do intervalo encosta no zero, o tipo pode mudar de um para
o outro. Em Taubaté, nos anos iniciais, o analfabetismo do setor sai "nula"
na plataforma (−0,59 a +0,01) e "negativa" no R (−0,61 a −0,02).

**A marca:** o fator fica **no limite** quando uma das pontas do intervalo
de 95% está a menos de **0,03** do zero. A regra vale para o ρ e para a
parcial (§8).

**Onde aparece:**
- **na tela:** " · no limite" no tipo do fator, na linha "além do INSE" e
  na tabela, com uma explicação ao passar o mouse;
- **nos CSVs:** as colunas `no_limite` e `no_limite_parcial`, com "sim" ou
  "não";
- **no R:** `contexto_ideb_no_limite()` aplica a mesma regra.

**O que não muda:** a frase de leitura, a conta e a versão, que continua
`contexto-v3`.

**Para citar:** o tipo de um fator no limite deve ser citado com o
intervalo, e não sozinho.

## 11. A rede estadual e o ensino médio (`contexto-v4`, #826)

**A pergunta:** a Secretaria Estadual não tinha a leitura territorial da
própria rede. A consulta fixava a rede municipal.

**O que muda:** a rede é um parâmetro (`rede=estadual`). Para a rede
estadual do município, valem:
- a mesma síntese (§6), a parcial (§8), os extremos e o mapa do território,
  com as escolas estaduais;
- o **ensino médio** como etapa, com o IDEB `ensino_medio` e a distorção
  idade-série da etapa `em` do INEP.

**O que não muda:**
- a rede municipal: as mesmas escolas, as mesmas etapas e a mesma semente do
  bootstrap, logo os mesmos números;
- a **comparação entre as redes** (§7) segue a das redes municipais. A tabela
  pré-calculada (`analytics.contexto_ideb_redes`) não tem a rede, e as linhas
  dela continuam com a versão da conta que as fez (`contexto-v3`, a
  `versao_contexto` dos CSVs da base de análise). Comparar a rede estadual
  entre os municípios pede outra tabela; até lá, o mapa da UF com a rede
  estadual mostra o IDEB dela por município.

**O mínimo é o mesmo:** 15 escolas com IDEB na etapa. Em SP, nos anos finais,
51 municípios passam do mínimo com a rede estadual, e somam 62% das escolas
estaduais com IDEB. O mapa do território vale para todos.

**Semente:** a da rede estadual leva a rede na chave
(`código|etapa|estadual|fator`), e a resposta se repete.

**Exemplos (2026-12-10, base local):**

| Rede | Etapa | Escolas | A relação mais forte | Com o INSE na conta |
|---|---|---|---|---|
| São José dos Campos, estadual | ensino médio | 43 | distorção, ρ −0,65 | resiste |
| São José dos Campos, estadual | anos finais | 42 | INSE, ρ +0,68 | a distorção some |
| São Paulo, estadual | ensino médio | 432 | distorção, ρ −0,76 | resiste |
| São Paulo, estadual | anos finais | 520 | distorção, ρ −0,68 | resiste |

## 12. As divisões do município no mapa da rede (#827)

**O problema:** no mapa da rede, cada escola era "acima" ou "abaixo" da média,
um ponto. Numa capital, a pergunta do núcleo de avaliação é em que parte da
cidade se concentra o baixo desempenho, e os pontos não mostram isso. Na rede
municipal de São Paulo, 1.233 das 1.689 escolas não têm IDEB nos anos
iniciais (as EMEI e os CEI), e dominavam o mapa.

**A unidade: as divisões do IBGE.** A malha de setores do Censo 2022
(`BR_setores_CD2022.gpkg`) traz o distrito, o subdistrito e o bairro de cada
setor, com o nome (`clean.setor_divisao`). A área é a união dos setores dela
(`analytics.mv_divisao_municipio`, simplificada a 0,0005°, cerca de 50 m).
Cada município se divide de um jeito, e o distrito só serve em poucos:

| Município | Distritos | Subdistritos | Bairros |
|---|---|---|---|
| São Paulo | 96 | 96 | — |
| Rio de Janeiro | 1 | 33 | 162 |
| Salvador | 1 | 22 | 170 |
| Belo Horizonte | 3 | 14 | 476 |
| Brasília | 1 | 33 | — |
| Porto Alegre | 1 | 1 | 94 |

Entram os níveis com 2 áreas ou mais no município; o subdistrito, só quando
é mais fino que o distrito. No país, são 7.351 distritos (2.223 municípios),
803 subdistritos (54) e 17.543 bairros (863). O bairro pode não cobrir o
município inteiro: a tela diz a parte dos setores sem bairro.

**A medida da área:** a parte das escolas com IDEB que estão abaixo da média
da rede (a mesma média do mapa, §6), com o n. A cor usa quebras fixas de 20
pontos (até 20%, …, 80% ou mais), para o sentido da cor não mudar entre os
municípios. **O mínimo é de 8 escolas com IDEB:** abaixo dele, a área fica
cinza e mostra a contagem, porque com 5 escolas uma escola mexe a parte em
20 pontos.

**O nível padrão** é o que tem mais áreas com cor; no empate, o de menos
áreas. O usuário troca o nível no seletor.

**Os pontos:** o IDEB de cada escola nos quintis da rede (no corte, a classe
de baixo), no lugar de acima ou abaixo da média. As escolas sem IDEB na etapa
ficam num filtro à parte, desligado.

**Exemplos (2026-12-10, base local, IDEB 2023):**

| Rede | Nível | Áreas com cor | Mais concentrada | Menos concentrada |
|---|---|---|---|---|
| São Paulo, municipal, anos iniciais | distrito | 15 de 96 | Cidade Tiradentes, 17 de 19 (89%) | Vila Jacuí, 1 de 8 (12%) |
| Rio de Janeiro, municipal, anos iniciais | subdistrito | 23 de 33 | Maré, 13 de 14 (93%) | Barra da Tijuca, 4 de 18 (22%) |
| Rio de Janeiro, municipal, anos iniciais | bairro | 18 de 162 | Maré, 13 de 14 | Barra da Tijuca, 0 de 8 |
| São Paulo, estadual, ensino médio | distrito | 11 de 96 | Grajaú, 24 de 25 (96%) | Itaim Paulista e Vila Matilde, 3 de 8 |

**O que não muda:** a síntese, a parcial e a versão (`contexto-v4`). A
divisão só agrega o que o mapa já mostrava.

**Para citar:** a parte de uma área vem sempre com o n ("17 de 19"), e a área
sem cor não é "sem problema": é uma área com poucas escolas com IDEB.
