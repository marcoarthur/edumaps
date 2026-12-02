# A ligação da UEx à escola (`uex-escola-v2`)

Issue #714, épico #712 (o dinheiro da escola). Código: `EduMaps::Model::UexEscola`.

## O problema

O PDDE é pago à **Unidade Executora (UEx)**, a associação da escola. A carga
mensal da CGU (`clean.pdde_uex`, #713) traz o CNPJ e o nome da UEx, mas **não o
INEP da escola**. Também não achamos uma base aberta do FNDE com os dois juntos
(verificado em 2026-12-01). Por isso a ligação UEx → escola sai do nome, dentro
do município, e o gestor confirma.

## O método

1. **Candidatos:** as escolas públicas (federal, estadual e municipal) do Censo
   no município da UEx, em qualquer situação de funcionamento, porque uma escola
   que fechou depois pode ter recebido o repasse. A UEx sem município resolvido
   não liga.
2. **Normalização do nome**, igual dos dois lados:
   - tira acento, caixa e pontuação;
   - tira as palavras da associação (Caixa Escolar, APM/APMF/APP, Conselho
     Escolar, Círculo de Pais e Mestres…), as genéricas (escola, ensino,
     colégio…), os títulos (Prof., Profa., Dona, Padre…) e as preposições;
   - as siglas de tipo (EMEF, EMEI, EMEFI, EE, EEEFM, CMEI…) viram **marcas**:
     municipal ou estadual, infantil, fundamental ou médio;
   - abreviações comuns do nome próprio: STA → SANTA, STO → SANTO, N SRA →
     NOSSA SENHORA.
3. **Pontuação:** Dice ponderado sobre os **conjuntos** de palavras (a ordem não
   importa: a UEx põe o tipo antes do nome e o Censo depois). O peso de cada
   palavra é o IDF entre as escolas do município, para que as palavras raras
   pesem mais. Palavras a uma letra de distância casam (SOUSA × SOUZA) quando as
   duas têm 5 letras ou mais.
4. **Desempate pelo tipo:**
   - mesma dependência: +0,05; dependência conflitante (municipal × estadual):
     −0,25;
   - etapa em comum: +0,03; etapas sem interseção (EMEI × EMEF): −0,20.
   - A dependência da escola vem do Censo, não do nome.
5. **Confiança**, pela pontuação (limitada a 1 na exibição) e pela margem para o
   segundo candidato (calculada antes do limite):

   | Confiança | Pontuação | Margem |
   |---|---|---|
   | alta | ≥ 0,85 | ≥ 0,15 |
   | média | ≥ 0,65 | ≥ 0,10 |
   | baixa | o resto com candidato | |

   Duas escolas com o mesmo nome no município dão margem zero: a ligação é
   **baixa** e fica para o gestor.

## O que vale

- **A confirmação do gestor** (`clean.uex_escola_confirmacao`) vale sobre tudo. O
  gestor confirma a sugestão, escolhe outra UEx do município ou marca "sem UEx".
- Sem confirmação, vale a **ligação automática alta ou média**, desde que a UEx
  não tenha sido confirmada para outra escola.
- O resultado fica materializado em `analytics.pdde_escola_mes`, por escola, mês
  e UEx, com a origem (gestor ou automática), a confiança e a versão. Ele é
  refeito por município pelo job `ligar_uex_escola` e a cada confirmação.
- As UEx sem escola ligada são contadas por rede
  (`/api/redes/:ibge/pdde/uex-nao-ligadas`).

## Limitações

- Nome muito diferente entre a UEx e o Censo fica sem ligação até o gestor
  confirmar.
- O PDDE pago à prefeitura (EEx) não tem escola e fica no total da rede.
- Os limiares são os do plano. A calibração na carga real de 2023 a 2025, com
  uma amostra conferida à mão, pode mudá-los, e qualquer mudança sobe a versão.

## O calendário usual (`pdde-calendario-v1`, #715)

O FNDE paga o PDDE em parcelas por semestre, sem um dia fixo. Por isso o
"calendário esperado" é medido nos próprios dados (`analytics.pdde_calendario`).
O job `ligar_uex_escola` o refaz assim:

1. Para cada UEx e ano, toma o **primeiro mês com soma positiva**. Um mês só de
   estorno não conta.
2. Para cada ano, guarda o mês da **mediana** e o do **p75** dessas primeiras
   parcelas, entre as UEx do país, e o número de UEx.
3. A primeira parcela da escola **depois do p75** aparece como "depois do
   calendário usual", com o mês da mediana ao lado. O texto não fala em
   "atraso", porque o calendário é o observado, não uma data normativa.

O ano precisa estar carregado por inteiro (os 12 ZIPs): um ano parcial puxa o
calendário para os primeiros meses.

## O repasse por aluno (#715)

O repasse por aluno é o total da escola no último ano carregado dividido pelas
matrículas da educação básica (Censo mais recente). A comparação usa as **escolas
semelhantes** do painel: o mesmo método do "Escolas semelhantes" (porte,
localização, INSE e etapas, por pgvector), primeiro no município e, se menos de
3 delas tiverem repasse ligado, no estado.

- Só entram as semelhantes com UEx ligada (confirmada, alta ou média).
- A escola fica **acima** ou **abaixo** da mediana quando passa de ±10% dela;
  dentro desse intervalo, fica **perto**.
- Com menos de 3 semelhantes, não há comparação.

## O saldo parado (#716)

- **Recebido:** o PDDE da escola em `analytics.pdde_escola_mes`. É o único
  recebido conhecido na escola. As outras fontes do plano (FUNDEB, próprio,
  parceria) ficam "sem fonte".
- **Planejado e executado:** os do plano de gestão, pelo mesmo `_pl_custos` do
  relatório da escola e da rede. O previsto conta pelo ano do prazo e o
  executado pelo ano da execução; as canceladas ficam fora.
- **Saldo estimado:** o recebido menos o executado registrado com a fonte PDDE.
  Não é o saldo bancário.
- **Saldo parado:** são os repasses positivos do PDDE recebidos **depois** da
  última execução PDDE registrada (uma ação não cancelada, com o executado e a
  data da execução). Se o mais antigo deles passou de **N dias**, contados do fim
  do mês do repasse, a escola tem saldo parado. O valor é a soma desses repasses.
  - N vem de `dinheiro.pdde.saldo_parado_dias` (padrão 120, D4).
  - Entra no resumo diário dos alertas (#373), com a assinatura do mês de início
    e do valor: sem novidade, não reenvia.

## A ligação oficial do FNDE (`uex-escola-v2`, #729)

O PDDE Info do FNDE traz o par **INEP ↔ CNPJ da UEx** de cada escola (o
relatório por escola, em `clean.pdde_fnde_repasse`). A ordem do que vale passa a
ser:

1. **A confirmação do gestor** (`clean.uex_escola_confirmacao`).
2. **O FNDE:** todos os pares INEP ↔ CNPJ do PDDE Info, se a escola não tem
   confirmação.
3. **O nome**, com confiança alta ou média, se a escola não tem confirmação nem
   par do FNDE, e a UEx também não tem par do FNDE nem confirmação.

**UEx de várias escolas.** Um CNPJ de UEx pode representar mais de uma escola.
O repasse da CGU chega por CNPJ, então é dividido entre as escolas do grupo:

- pela proporção do **pago do FNDE** de cada escola no ano, se todas as escolas
  do grupo têm pago positivo naquele ano;
- em **partes iguais**, caso contrário.

A fração usada fica em `analytics.pdde_escola_mes.fracao`, e o valor já vem
multiplicado.

A ligação pelo nome (`uex-escola-v1`) continua para as UEx que o FNDE não cobre.
A conferência dela contra o FNDE, por confiança, é a calibração dos limiares:
fica em `docs/analises/pdde-info-conferencia.md`, depois da carga.

## A prestação de contas assistida (#717)

- **Calendário:** o prazo da prestação de contas da UEx é definido pela EEx
  (Comunicado Eletrônico FNDE 72/2021, sobre a Resolução CD/FNDE 15/2021). A
  rede informa os prazos em `clean.rede_pdde_prazos`, por rede e ano. Sem prazo,
  não há alerta. "Vence em breve" vale para 30 dias ou menos.
- **Checklist do exercício**, com as ações PDDE dos planos não arquivados, sem
  as canceladas, cujo prazo ou cuja execução caem no ano:
  1. a execução registrada (o valor e a data);
  2. o comprovante (uma evidência do tipo nota ou documento) nas executadas;
  3. os dados do pagamento (documento fiscal, CNPJ do fornecedor e natureza)
     nas executadas;
  4. a ata (uma evidência do tipo ata em qualquer ação PDDE do ano);
  5. o saldo estimado (o recebido do ano menos o executado no ano).
- **Situação no FNDE:** a situação do exercício por programa
  (`clean.pdde_fnde_prestacao`) e o texto da pendência atual do relatório por
  escola (`clean.pdde_fnde_repasse.pc_texto`). São retratos diferentes e podem
  divergir: a escola 35000024 aparecia "Adimplente" em 2024 e com pendência na
  consulta do dia.
- **Relatório:** o demonstrativo (saldo anterior e rendimentos "a preencher",
  recebido, despesa de custeio e de capital, saldo estimado) e a relação de
  pagamentos, em PDF (impressão) e CSV. Não é o documento oficial, e o EduMaps
  não envia nada ao FNDE.
