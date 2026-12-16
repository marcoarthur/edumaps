# O assessor do gestor: os apontes sobre o perfil da escola (#855)

**Versão do método**: `assessor-v11` (2026-12-16)

Épico #854, peças 1 e 2. O gestor da escola não precisa caçar o que merece atenção em seis telas: o assessor lê o **perfil da escola** e aponta, com o dado e o ano que dispararam cada aponte. Público: P1 (a escola); a rede vê o agregado na #859.

**Embasamento.** Evangelista (2018), *Dificuldades na efetivação do Programa Dinheiro Direto nas Escolas…* (Zotero `Z:17800`): a falta de planejamento, o saldo sem uso e a prestação de contas fora do prazo estão entre as dificuldades do PDDE nas escolas. A rodada de personas que desenhou as regras está em `docs/personas/publicos/avaliacoes/2026-12-10-assessor-perfil.md` (AS-01 a AS-12).

## O que não é

- **Não prescreve.** O aponte aponta ("há R$ X sem gasto registrado"), nunca "compre X" (DN-05).
- **Não é fundamento de despesa** na prestação de contas: o fundamento é a norma (ver `diretrizes.md`).
- **Sem modelo de linguagem e sem nota composta:** cada aponte é uma regra que se pode conferir à mão.
- **Privado da escola:** os apontes só aparecem para a conta da escola; o `/fontes` publica as regras, não os apontes.

## O perfil

Uma leitura só, que reaproveita o que já existe. Cada bloco diz a fonte, o ano e, quando há, a data da carga.

| Bloco | Fonte |
|---|---|
| A escola | Censo Escolar (INEP), o ano mais recente |
| IVET | IVET do EduMaps (`ivet.md`) |
| INSE | INSE (INEP), a edição mais recente |
| IDEB | IDEB (INEP), a última edição de cada etapa |
| Matrículas | Censo Escolar (INEP) |
| PDDE | PDDE Info (FNDE), com estes dados: o último ano com repasse; o custeio e o capital pagos por destinação; se a escola registra o PDDE no plano; o saldo parado; a pendência na prestação de contas |
| Manutenção | O plano de manutenção da escola: as necessidades essenciais abertas |
| Prestação | Para o exercício passado e o corrente: as ações PDDE do plano; as sem consulta às normas e as com a vedação sem decisão; o prazo |
| Natureza | Para o exercício passado e o corrente: as ações PDDE do plano somadas por natureza (custeio ou capital), pelo valor executado ou, sem ele, pelo previsto; as sem natureza e as sem valor; o custeio e o capital recebidos no ano (PDDE Info) |

## As regras

| Aponte | Dispara quando | Não dispara quando |
|---|---|---|
| **Saldo parado** | A escola **registra** o PDDE no plano (alguma ação com fonte PDDE) e tem repasse sem gasto registrado há mais de N dias. N vem do Painel (`dinheiro.pdde.saldo_parado_dias`) e por padrão é 120. | A escola registra a execução; ou o FNDE já a dá como adimplente no ano. |
| **PDDE sem gasto registrado** | A escola **não registra** o PDDE no plano e recebeu repasse no último ano. A frase nunca diz "parado" (AS-02): sem registro, o EduMaps não sabe se o dinheiro foi gasto. | Não houve repasse. |
| **Necessidades essenciais sem fonte** | Há necessidade essencial aberta no plano de manutenção sem fonte de recurso, e a escola recebeu PDDE (custeio ou capital) no último ano. É **um aponte só**, com a lista (AS-01). | Todas têm fonte; ou não há PDDE. |
| **Prestação de contas chegando** | Faltam de 0 a 60 dias para o prazo e há ação PDDE do exercício sem consulta às normas ou com a vedação apontada e sem decisão. O prazo é o da rede; sem ele, o fim do exercício, e a frase diz que a rede não informou (AS-05). | Está longe do prazo; o prazo passou; ou tudo foi consultado e decidido. |
| **Pendência no FNDE** | O PDDE Info registra pendência na prestação de contas. A frase diz de quem é: da escola (UEx) ou da rede (EEx/EM). Desde a v8 (#893), diz também quando o PDDE Info não registra pagamento à escola no exercício da pendência. Diz o fato, sem afirmar a causa. | Não há pendência. |
| **Adesão aberta a programa do PDDE** (#869, v7) | Há janela de adesão aberta hoje (informada pela rede da escola ou, nacional, pela administração do EduMaps, sempre com o link do aviso oficial) a um programa que a escola atende ou de que depende pelo semáforo da elegibilidade (`elegibilidade-v3`). O prazo do aponte é o fim da janela. Não há fonte oficial estruturada do calendário: o sistema não inventa prazo. | Sem janela informada; fora da janela (o aponte se encerra); ou a escola não atende ao programa. |
| **Educação especial sem o recurso no Censo** (#870, v6) | A escola tem matrícula da educação especial e o Censo não declara o material pedagógico de educação especial ou a sala de atendimento educacional especializado (necessidades do plano de manutenção, `manutencao-v2`). A frase traz a matrícula dos dois últimos Censos e o ano. O assessor sincroniza o plano de manutenção antes de ler o perfil; essas necessidades saem do aponte de necessidades sem fonte. | O Censo declara o recurso; sem matrícula da educação especial; ou a necessidade foi descartada ("já resolvido"), que não volta. |
| **Programas do PDDE a que pode aderir** (#866, v5) | Há programa que a escola não recebeu nos dois últimos exercícios com repasse e a que ela atende pelos critérios curados (`elegibilidade-v3`, ver `docs/analises/elegibilidade.md`), ou de que depende pela adesão da rede ou por dado que o EduMaps não lê. Um aponte só, com os programas e os critérios recolhidos. A prioridade de quem recebe primeiro não é avaliada. Desde a v8 (#893), a frase diz a que políticas perguntar à secretaria se a rede aderiu. Sem nenhum programa atendido, o aponte fica fora do cartão, em "ver todos". A adesão informada pela rede (#894, `elegibilidade-v3`) decide o critério. | Recebe todos; não atende a nenhum; ou só "depende" porque falta o dado. |
| **A oficina do Projeto de Formação** (#933, v9, rodada OS) | A escola recebeu o **PDDE Escola e Comunidade** no exercício corrente ou no passado (o ano do pagamento, no PDDE Info). Diz o valor e a ordem de grandeza por ação (o Projeto de Formação tem 3 ações ou mais); o caminho e quem assina (a UEx contrata a oficina com os 3 melhores orçamentos, Res. CD/FNDE 15/2021, Art. 23, I, sem favorecimento, Art. 20; o conselheiro escolar valida; a parceria sem dinheiro ou com repasse da prefeitura é da secretaria, Lei 13.019/2014); o modelo de orçamento e as vedações que o EduMaps não confere; as saídas de custo zero (a ação da própria escola; a visita guiada a equipamento público do entorno já levantado pelo OSM). Desde a v10 (#932), lista as associações de cultura, esporte e educação a até 3 km, pela distância e sem nota (`associacoes-entorno.md`). Desde a v11 (#939, #936), com menos de 3 perto, diz a norma do § 6º do Art. 23 da Res. 15/2021 e mostra à parte as mais perto até 20 km; sem a coordenada da escola, mostra as do município. **Não recomenda ninguém e não promete efeito no IDEB** (embasamento: `assessor-oficinas-literatura.md`). Fica entre os convites, depois do que a escola resolve. | Sem o repasse do Escola e Comunidade nos dois exercícios. |
| **Custeio ou capital acima do recebido** (#867, v3) | No exercício passado ou no corrente, as ações PDDE do plano somam mais custeio ou mais capital do que a escola recebeu naquela categoria no ano. A frase traz os dois valores, as ações sem natureza e o aviso de que o saldo reprogramado de anos anteriores não entra na conta (o PDDE Info não o traz). Mostra o que a norma permite, como os outros apontes de dinheiro. | O plano fecha nas duas categorias; não houve repasse no ano; ou só há ações sem natureza (ditas no aponte, se ele dispara, mas não disparam sozinhas). |

## O rastro e o desfecho

Cada aponte guarda a versão das regras, os dados que o dispararam e a data (AS-09), e é único por escola, regra e ocorrência (o ano, o exercício). O aponte que deixa de valer é **encerrado**, não apagado.

O desfecho (#856) é do gestor: **virou ação** (a origem vai ao histórico da ação, não ao relatório da prestação de contas, AS-08), **virou necessidade** ou **dispensado** com o motivo, com quem e quando. O desfecho vale enquanto a **parte estável** dos dados não muda (o valor e o mês do saldo; o ano e o recebido; as necessidades; o prazo e as contagens; o exercício e o dono da pendência). Os dias que passam não contam. Dado novo reabre o aponte.

## No painel e no resumo (#856)

- No painel da escola, no máximo três apontes, pelo prazo; o resto em "ver todos" (AS-01).
- Entre os apontes sem prazo (v8, #893, rodada AE), a ordem é fixa e não é nota:
  1. a pendência no FNDE, que pode suspender o repasse;
  2. o que a escola resolve: o saldo, as necessidades sem fonte, a natureza e a educação especial;
  3. os convites: registrar o PDDE e os programas.
- O aponte de programas sem nenhum programa atendido fica fora do cartão, em "ver todos". Na rodada AE, ele aparecia em quase toda escola e, em 811 de 811 casos, só dependia da adesão da rede.
- No resumo das 07:00, no mesmo e-mail dos prazos do plano (AS-04), só os apontes ainda não enviados, para os gestores com plano vigente e os alertas ligados. Dado novo torna o aponte novidade de novo.

## Na visão da rede (#859)

A secretaria vê os apontes das escolas do vínculo, por escola e sinal, com o estado de cada um. As regras rodam para essas escolas quando a seção abre, as mesmas do painel; a rede não decide nada.

| Estado | Quando |
|---|---|
| virou ação / virou necessidade / dispensado | o desfecho que a escola deu (o dispensado com o motivo) |
| sem resposta | a escola viu o aponte (no painel ou no resumo diário) e não deu desfecho |
| a escola ainda não viu | o aponte está aberto e a escola não o viu |
| resolvido | o sinal deixou de valer no ano corrente |

"Viu" zera quando o dado muda, como o desfecho. Sem prazo da prestação de contas informado para o exercício (AS-05), a rede é avisada de que o aviso às escolas usa o fim do exercício.

## O que a norma permite (#858)

Cada aponte de dinheiro do PDDE (o saldo parado, o PDDE sem gasto registrado, as necessidades sem fonte) mostra o que as normas permitem fazer com o recurso. É a busca das normas ao contrário: do aponte para os **trechos de base** (curados à mão no acervo, `docs/analises/normas-pdde.md`) das normas das destinações que a escola recebeu no exercício.

- **A norma própria da destinação** (ex.: a Res. 16/2024 do Escola e Comunidade; a 8/2026 do PDDE Equidade): os trechos-raiz de base dela, o anexo dos gastos elegíveis inclusive.
- **Sem norma própria** (ex.: a Educação Conectada): os artigos de base da regra geral (a Res. 15/2021, Art. 4º), e o aponte diz que só a regra geral foi lida.
- **A necessidade com consulta às normas** (#840): se a consulta apontou vedação, o aponte diz isso e não sugere o PDDE para ela; se achou base, cita o trecho.
- **Sem trecho**, o aponte aparece sem a parte da norma: "confira com a secretaria".

Não há modelo de linguagem: só SQL sobre o acervo, a cada abertura do painel. A frase é "a norma permite (dispositivo)", com o link oficial e "não é parecer"; nunca "compre X". **O gate é zero trecho de vedação mostrado**: a marca `base` exclui a vedação na carga, e o conjunto de avaliação (`data_pipeline/normas/avaliacao-assessor-normas-v1.yml`, relatório em `docs/analises/assessor-normas-avaliacao-v1.md`) confere isso e mede a cobertura (o trecho esperado está entre os mostrados), como pediu a AS-11.

## O que a norma prevê (#868)

Os apontes de **pendência no FNDE** e de **prestação de contas chegando** mostram o que as normas dizem que acontece quando a prestação de contas falta ou tem pendência: a notificação e o prazo para regularizar, a suspensão do repasse, a devolução dos recursos, a inadimplência.

- **Os trechos** são os de **consequência**, marcados à mão no manifesto das normas (`consequencia:`, `normas-pdde-v4`, ver `docs/analises/normas-pdde.md`). Nada é adivinhado pelo texto.
- **As normas** são as que valem no exercício do aponte: as gerais (a Res. 15/2021, a 7/2024, a 11/2024) e as próprias das destinações que a escola recebeu (ex.: a Res. 24/2025, Art. 6º, do Toda Matemática: a pendência de exercícios anteriores impede o apoio). A norma própria vem primeiro.
- **Sem trecho marcado**, o aponte fica como antes.

A frase é "o que a norma prevê", com o link oficial e "não é parecer". Nunca "você será punido".

## Versões

| Versão | Data | O que mudou |
|---|---|---|
| `assessor-v11` | 2026-12-16 | Quando há poucas associações ou nenhuma (#939, #936, rodada OF): a escola sem coordenada vê as do município (nunca "nenhuma a até 3 km"); com menos de 3 a até 3 km, a norma (menos de 3 orçamentos só com justificativa, Res. 15/2021, Art. 23, § 6º) e, à parte, as 5 mais perto de 3 a 20 km e o total do município. A consulta usa o índice espacial. |
| `assessor-v10` | 2026-12-16 | As associações do entorno no aponte da oficina (#932): as de cultura, esporte e educação a até 3 km (CNPJ da Receita e CNEFE 2022, `associacoes-entorno.md`), pela distância, sem nota; a distância pelo centro do CEP é marcada como aproximada. |
| `assessor-v9` | 2026-12-16 | A oficina do Projeto de Formação (#933, rodada OS): o PDDE Escola e Comunidade recebido, o caminho e quem assina (a UEx com 3 orçamentos; a secretaria na parceria), o modelo de orçamento, as vedações e as saídas de custo zero. Não recomenda ninguém. |
| `assessor-v8` | 2026-12-15 | O cartão mostra primeiro o que a escola resolve (#893): a ordem fixa dos sem prazo, os programas que só dependem fora do cartão e a pendência com o pagamento que não veio. A adesão da rede às políticas, informada por ela (#894). |
| `assessor-v7` | 2026-12-11 | A janela de adesão aberta (#869). |
| `assessor-v6` | 2026-12-11 | A educação especial sem o recurso no Censo (#870). |
| `assessor-v5` | 2026-12-11 | A que programa do PDDE a escola pode aderir (#866). |
| `assessor-v4` | 2026-12-11 | O que a norma prevê (#868): os trechos de consequência nos apontes de pendência e de prazo. |
| `assessor-v3` | 2026-12-11 | Custeio e capital do plano contra o recebido no ano (#867). |
| `assessor-v2` | 2026-12-11 | O que a norma permite (#858): os trechos de base das normas das destinações recebidas nos apontes de dinheiro do PDDE. |
| `assessor-v1` | 2026-12-10 | Primeira versão: as cinco regras acima. |

Mudou uma regra, um limiar ou o sentido de uma frase → no mesmo PR, o topo de `@HISTORICO` (`EduMaps::Model::Assessor::Versao`) e o cabeçalho deste documento. O `t/02-models/assessor.t` falha se divergirem.
