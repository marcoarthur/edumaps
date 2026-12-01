# Especificação de Requisitos — O dinheiro da escola: do repasse à prestação de contas

**Data:** 2026-12-01
**Autor:** engenharia de requisitos (agente) com o developer
**Versão:** 0.1, rascunho. As decisões da §7 aguardam o developer
**Issue relacionado:** #712 (épico); sprint #713–#719; segunda leva #720–#723; pesquisa #724
**Base:**
- o diagnóstico de dores orçamentárias das escolas públicas trazido pelo
  developer em 2026-12-01 (§1);
- o inventário de dados e de capacidades do EduMaps (§3), conferido na base
  local na mesma data;
- as personas de público P1, P2, P5 e P6 (`docs/personas/publicos/`);
- as capacidades já entregues: planos de gestão (épico #368), visão da rede
  (#375), financeiro da escola e da rede, folha do SIOPE e comparação de
  redes.

---

## 0. Em uma frase

Dar ao gestor escolar, e à secretaria que responde pela rede, uma tela do
**dinheiro da escola** que cubra o caminho todo:
- **receber:** quanto chegou, de qual programa e quando;
- **usar:** o que foi planejado, executado e o que sobrou;
- **prestar contas:** o que falta, até quando e com quais documentos.

A mesma tela mostra à rede e ao conselho onde o dinheiro atrasa, fica
parado ou falta.

---

## 1. A dor, e o que a plataforma pode resolver

O diagnóstico do developer lista seis grupos de problemas. Nem todos se
resolvem com software. A tabela separa o que a plataforma **resolve**, o
que **torna visível** e o que fica **fora do alcance**.

| Dor | O que a plataforma faz | Alcance |
|---|---|---|
| **Repasses insuficientes, atrasados ou inconstantes** (PDDE e ações agregadas) | A **linha do tempo dos repasses** de cada escola e da rede: valor, programa, mês. Também o **atraso frente ao calendário esperado** e a **inconstância** entre anos. A insuficiência fica visível ao comparar o repasse por aluno com as escolas semelhantes. | torna visível; não aumenta o repasse |
| **Execução nula ou deficiente; planejamento frágil** | **Escola:** o dinheiro recebido contra o previsto e o executado no plano de ação (o plano já tem `custo_previsto`, `custo_executado` e `fonte_recurso`), o **saldo parado** e o prazo de execução. **Rede:** a dotação, o empenho e o pagamento da educação por subfunção (SICONFI), com o alerta de **execução baixa ou nula**. | resolve na escola; torna visível na rede |
| **Transparência e prestação de contas complexa** | Uma **prestação de contas assistida**: o calendário do PDDE, a lista do que falta, os documentos já guardados (planos, evidências, atas) e o relatório pronto no formato pedido. A situação de **adimplência** da escola, quando a fonte permitir. Uma **página pública padronizada** "o dinheiro da educação no município", para o controle social. | resolve |
| **Manutenção e infraestrutura insuficientes** | O **plano de manutenção** da escola: o que o Censo diz que falta, o que o inventário do gestor registra, o custo estimado e a fonte. A rede vê as escolas com mais necessidade e menos recurso. | torna visível e organiza |
| **Equipes sobrecarregadas, pouca capacidade técnica** | **Menos trabalho manual:** alertas de prazo (já existem para os planos), modelos de documentos, passo a passo do PDDE e o relatório gerado a partir do que o gestor já registrou. | reduz a carga |
| **Desigualdades regionais e irregularidades no Fundeb** | Os **mínimos legais do município** a partir do RREO (Anexo 8): 25% em MDE, 70% do Fundeb na remuneração, a parte da educação infantil e de capital do VAAT, com o alerta de descumprimento. O **custo por aluno** comparado entre redes semelhantes, com a marca da Amazônia Legal. | torna visível; não é a verificação legal |

**Fica fora do alcance:**
- aumentar o repasse;
- substituir o SiGPC/FNDE ou o sistema contábil do município;
- fazer a auditoria legal. A plataforma aponta e não julga, como já faz com
  o Fundeb na folha.

---

## 2. O fio que liga as dores

As dores se retroalimentam. Sem saber **quando** o dinheiro chega, o gestor
não planeja. Sem plano, executa tarde ou não executa. A execução tardia
vira saldo parado e pendência na prestação de contas, e a pendência
bloqueia o repasse seguinte. O épico corta esse ciclo em três pontos:

1. **Previsibilidade:** o calendário e o histórico dos repasses da escola.
2. **Execução acompanhada:** o recebido contra o planejado e o executado,
   com o saldo e o prazo à vista.
3. **Prestação de contas sem susto:** o que falta, com antecedência, e o
   relatório montado a partir do que já foi registrado.

---

## 3. Inventário: o que temos e o que falta

| Peça | No EduMaps | Situação |
|---|---|---|
| Plano de ação com custo previsto e executado, fonte (PDDE, Fundeb, próprio, parceria) e data | `clean.planos_acoes` (épico #368, #395) | ✅ tem |
| Evidências, documentos e atas da escola | `clean.planos_evidencias`, documentos, reuniões e atas | ✅ tem |
| Alertas de prazo por e-mail | `clean.planos_alertas_envio` (#373) | ✅ tem |
| Inventário de bens da escola | gestor, inventário | ✅ tem |
| Infraestrutura da escola (Censo) | `analytics.escola_indicadores_meta` (`infra_*`) | ✅ tem |
| Visão da rede (secretaria) | #375 | ✅ tem |
| Folha da rede, Fundeb na folha (70%) | SIOPE e SICONFI DCA, comparação de redes | ✅ tem (MT e parte de SP na base local) |
| Despesa da educação por subfunção (dotação, empenho, liquidação, pagamento) | `clean.siconfi_despesa` | 🟡 a tabela existe; na base local há 139 municípios (MT), sem a subfunção por programa |
| **Transferências federais de educação por município, incluindo o PDDE às UEx** | `clean.transferencia_educ` e job `CGU` (#238) | 🟡 o job existe, a tabela está **vazia** na base local; o download do Portal da Transparência precisa de permissão |
| **Repasse do PDDE por escola** | — | ⚪ a CGU traz o PDDE por UEx (o CNPJ da associação), sem o INEP da escola. A ligação UEx → escola sai por nome e município, ou de uma fonte do FNDE com o INEP (a confirmar, §7 D2) |
| **Situação da prestação de contas / adimplência do PDDE** | — | ⚪ a fonte pública precisa ser confirmada (FNDE). O job `FNDE` é um stub, à espera de e-SIC (decisão de 2026-10-13) |
| **Mínimos legais (RREO Anexo 8: MDE, Fundeb 70%, VAAT infantil e capital)** | job `SICONFI` lê o RREO, mas só o Anexo 01 | 🟡 o endpoint já devolve todos os anexos; falta ler o Anexo 08 |
| Esforço fiscal da educação (receita, despesa, dependência) | `analytics.esforco_fiscal_educacao` | 🟡 a view existe, vazia sem as transferências |
| Amazônia Legal (marca do município) | — | ⚪ lista pública do IBGE, pequena |

**Resumo:**
- **Já existe a parte transacional:** plano, execução, evidências e
  alertas.
- **Falta a parte pública:** os repasses por escola, a adimplência e os
  mínimos legais. Ela depende de **três cargas**, e todas precisam de
  permissão de download:
  1. a CGU, já implementada;
  2. o RREO Anexo 08, uma extensão do job que existe;
  3. uma fonte do FNDE para o PDDE por escola e a adimplência, ainda a
     confirmar.

---

## 4. Para quem

### 4.1 O gestor escolar (P1): a diretora da escola municipal

**A dor:**
- acumula a função financeira sem apoio técnico;
- não sabe quando o PDDE vai cair;
- tem medo de errar a prestação de contas e perder o repasse seguinte;
- precisa consertar o banheiro com um dinheiro que ainda não chegou.

**O que o épico entrega:**
- **"O dinheiro da minha escola":**
  - o que chegou, de qual programa e quando, com o histórico de anos
    anteriores;
  - o que está previsto no plano de ação, o que já foi gasto e o saldo;
  - o prazo de execução.
- **"O que falta para prestar contas":** a lista e o calendário, os
  documentos já guardados e o relatório gerado a partir do plano e das
  evidências.
- **"O que a escola precisa":** a manutenção priorizada, com custo e fonte,
  ligada ao plano de ação.

### 4.2 A secretaria municipal (P2): quem responde pela rede

**A dor:**
- não sabe quais escolas estão com repasse atrasado, saldo parado ou
  pendência;
- complementa a merenda e a manutenção com verba própria sem ver o todo;
- precisa demonstrar os mínimos legais (VAAR, tribunal).

**O que o épico entrega:**
- **"O dinheiro da rede":**
  - o repasse por escola;
  - as escolas com atraso, saldo parado, execução baixa ou pendência de
    prestação de contas;
  - a execução orçamentária da educação por subfunção, com o alerta de
    execução baixa ou nula;
  - os mínimos legais do RREO.
- **Priorização da manutenção:** as escolas com mais necessidade (Censo e
  inventário) e menos recurso.

### 4.3 O conselho e o controle (P5) e o terceiro setor e jornalismo (P6)

- **Página pública padronizada:** "o dinheiro da educação no município"
  responde a reclamação de divulgação heterogênea. Mostra os repasses, a
  execução, os mínimos legais e a folha, com a fonte e a data.
- **Para o CACS-Fundeb:** o painel que a secretaria leva ao conselho.
- **Mesma regra de posicionamento de 2026-11-29:** o dado público é neutro
  e igual para todos.

---

## 5. Escopo: as capacidades do épico

1. **Repasses à escola e à rede.** Carga da CGU (transferências da função
   12, PDDE às UEx), ligação UEx → escola, linha do tempo por escola e por
   rede, e o calendário esperado de cada programa.
2. **Recebido × planejado × executado.** O plano de ação da escola cruzado
   com os repasses: o saldo, o prazo de execução e o alerta de saldo parado.
3. **Prestação de contas assistida.** O calendário do PDDE, o checklist do
   que falta, os documentos já guardados, o relatório pronto e a situação
   de adimplência (se a fonte existir).
4. **Manutenção e infraestrutura.** O plano de manutenção da escola, a
   partir do Censo e do inventário, com custo e fonte e ligado ao plano de
   ação. Na rede, a priorização.
5. **Execução orçamentária da educação no município.** SICONFI por
   subfunção (dotação, empenho, pagamento) e o alerta de execução baixa ou
   nula.
6. **Mínimos legais da educação.** RREO Anexo 08 (MDE 25%, Fundeb 70% na
   remuneração, VAAT 50% na infantil e 15% em capital), com o alerta de
   descumprimento, sem ser a verificação legal.
7. **Página pública "o dinheiro da educação no município".** Padronizada,
   para o controle social.
8. **Custo por aluno e desigualdade regional.** O repasse e o gasto por
   aluno comparados entre redes semelhantes, com a marca da Amazônia Legal.

---

## 6. Requisitos formais

### RF-001: Os repasses federais de educação por município e por escola

**Ator:** sistema (ingestão)
**Descrição:** O sistema deve carregar as transferências federais da
função Educação (CGU, mensal) por município e o PDDE às UEx, e ligar cada
UEx à escola.
**Prioridade:** Essencial
**Critérios de aceitação:**
- [ ] O job `CGU` roda os meses pedidos. O download depende de permissão do
  developer.
- [ ] O PDDE por UEx fica guardado com o CNPJ, o nome, o município, a ação,
  o valor e o mês.
- [ ] **Ligação UEx → escola (D2):** a escola recebe o repasse da UEx
  ligada a ela. A ligação vem de uma fonte com o INEP ou, na falta dela, do
  nome da UEx e da escola no mesmo município, com a confiança da ligação.
  UEx sem escola fica na rede, como "não ligada", e a tela conta quantas.
- [ ] O repasse por escola e por mês fica materializado, com a versão.
- [ ] Ausência não é zero: mês sem repasse é "sem repasse registrado", não
  R$ 0.

### RF-002: A linha do tempo e o calendário dos repasses

**Ator:** P1, P2 (com login de gestor ou de rede); P5 e P6 no agregado
público da rede.
**Descrição:** O sistema deve mostrar, por escola e por rede, os repasses
por programa e mês, os anos anteriores e o atraso frente ao calendário
esperado de cada programa.
**Prioridade:** Essencial
**Critérios de aceitação:**
- [ ] Um gráfico por programa e ano, com o mês de cada parcela.
- [ ] O calendário esperado de cada programa (por exemplo, as parcelas do
  PDDE) é um parâmetro documentado. O atraso é a distância até ele.
- [ ] A inconstância (a variação entre anos) e o repasse por aluno
  comparado com as escolas semelhantes.
- [ ] A fonte e a data da carga ficam visíveis.

### RF-003: Recebido × planejado × executado

**Ator:** P1, P2
**Descrição:** O sistema deve cruzar o que a escola recebeu de cada fonte
com as ações do plano de ação que usam essa fonte, e mostrar o saldo e o
prazo.
**Prioridade:** Essencial
**Critérios de aceitação:**
- [ ] Por fonte e ano, a tela mostra o recebido (RF-001), o previsto
  (`custo_previsto`), o executado (`custo_executado`) e o saldo.
- [ ] **Alerta de saldo parado:** o recebido há mais de N dias sem execução
  registrada (D4).
- [ ] O executado sem informação não é zero. A tela conta as ações sem o
  valor.
- [ ] Na rede, a lista das escolas com saldo parado.

### RF-004: Prestação de contas assistida

**Ator:** P1
**Descrição:** O sistema deve mostrar o calendário da prestação de contas
de cada programa, o checklist do que falta e os documentos já guardados, e
gerar o relatório a partir do plano e das evidências.
**Prioridade:** Essencial
**Critérios de aceitação:**
- [ ] O calendário do PDDE (execução e prestação de contas) e os alertas de
  prazo, usando os alertas que já existem.
- [ ] **Checklist por repasse:**
  - as ações com execução registrada;
  - as notas e evidências anexadas;
  - a ata de aprovação do conselho escolar (reuniões e atas);
  - o saldo a devolver ou a reprogramar.
- [ ] O relatório da prestação de contas em PDF e CSV, no formato mais
  próximo do pedido pelo FNDE (D5).
- [ ] A situação de adimplência, quando a fonte existir (D3). Sem fonte, a
  tela diz que não consulta o FNDE.
- [ ] A plataforma não envia nada ao FNDE: o gestor leva o relatório.

### RF-005: O plano de manutenção da escola

**Ator:** P1, P2
**Descrição:** O sistema deve montar a lista de necessidades da escola a
partir do Censo (o que falta) e do inventário (o que está quebrado), com
custo estimado e fonte, e ligá-la ao plano de ação.
**Prioridade:** Importante
**Critérios de aceitação:**
- [ ] As necessidades vêm do Censo (por exemplo, sem banheiro acessível, sem
  água potável) e do inventário (bens com conservação ruim).
- [ ] O custo estimado é informado pelo gestor (a plataforma não inventa
  preço). Uma necessidade vira ação do plano com um clique.
- [ ] **Na rede:** a priorização das escolas por necessidade e recurso (o
  repasse por aluno e o saldo).

### RF-006: A execução orçamentária da educação no município

**Ator:** P2, P5
**Descrição:** O sistema deve mostrar, por município e ano, a dotação, o
empenho, a liquidação e o pagamento da educação por subfunção, com o alerta
de execução baixa ou nula.
**Prioridade:** Importante
**Critérios de aceitação:**
- [ ] Usa `clean.siconfi_despesa`, completada com a carga por subfunção.
- [ ] O alerta de execução baixa (por exemplo, pago abaixo de X% da dotação
  no fim do exercício) ou nula (dotação sem empenho), com o limite
  documentado (D6).
- [ ] O aviso diz que é a execução declarada ao Tesouro, não a auditoria.

### RF-007: Os mínimos legais da educação

**Ator:** P2, P5, P6
**Descrição:** O sistema deve ler o RREO Anexo 08 de cada município e
mostrar os indicadores legais com o alerta de descumprimento.
**Prioridade:** Importante
**Critérios de aceitação:**
- [ ] O job `SICONFI` passa a guardar o Anexo 08 com:
  - o percentual aplicado em MDE (mínimo 25%);
  - a parte do Fundeb na remuneração dos profissionais (mínimo 70%);
  - a parte do VAAT na educação infantil (50%) e em despesas de capital
    (15%), quando declaradas.
- [ ] O alerta aparece quando o percentual declarado fica abaixo do mínimo,
  com "não é a verificação legal; vale o julgamento do tribunal de contas".
- [ ] Ao lado, o valor já calculado pela plataforma (o Fundeb na folha),
  para conferir.

### RF-008: A página pública "o dinheiro da educação no município"

**Ator:** P5, P6, comunidade (sem login)
**Descrição:** O sistema deve publicar, por município, uma página
padronizada com os repasses, a execução, os mínimos legais e a folha, com a
fonte e a data de cada número.
**Prioridade:** Importante
**Critérios de aceitação:**
- [ ] A mesma estrutura para todo município. Ausência é ausência.
- [ ] Só dados públicos e agregados. Os dados transacionais da escola
  (plano, execução) só entram com a decisão da rede (D7).
- [ ] Exportação em CSV e PDF.

### RF-009: Custo por aluno e desigualdade regional

**Ator:** P2, P4, P5
**Descrição:** O sistema deve comparar o repasse e o gasto por aluno entre
redes semelhantes (porte, UF, região) e marcar os municípios da Amazônia
Legal.
**Prioridade:** Desejável
**Critérios de aceitação:**
- [ ] A marca da Amazônia Legal vem da lista do IBGE.
- [ ] A comparação usa a comparação de redes que já existe, com o repasse
  federal por aluno ao lado da folha por aluno.

---

## 7. Decisões para o developer

| Id | Decisão | Opções | Recomendação |
|---|---|---|---|
| D1 | **Cargas** (todas com download) | (a) CGU primeiro, mais o RREO Anexo 08; (b) também uma fonte do FNDE para o PDDE por escola e a adimplência; (c) só o que já está na base | **(a) agora e (b) como pesquisa:** a CGU e o RREO já têm job; o FNDE pede levantamento da fonte (e-SIC pendente desde 2026-10-13) |
| D2 | **Ligação UEx → escola** | (a) por nome e município, com a confiança; (b) só por uma fonte com o INEP; (c) o gestor confirma a UEx da escola no painel | **(a) + (c):** a ligação automática com a confiança, e o gestor confirma ou corrige. O dado confirmado vale para a escola dele |
| D3 | **Adimplência do PDDE** | entra se houver fonte pública; fica de fora | **entra se houver fonte**; sem ela, a tela diz que não consulta |
| D4 | **Saldo parado** | 90, 120 ou 180 dias sem execução registrada | **120 dias**, com o parâmetro na configuração |
| D5 | **Relatório da prestação de contas** | (a) o formato próprio, legível; (b) o mais próximo do demonstrativo do FNDE | **(b)**, para o gestor copiar sem retrabalho, sem prometer que é o oficial |
| D6 | **Execução baixa** | pago abaixo de 50%, 70% ou 80% da dotação no fim do exercício | **70%**, com a "execução nula" sempre marcada |
| D7 | **O que a página pública mostra** | (a) só dados públicos; (b) também o agregado da execução das escolas, se a rede permitir | **(a) por padrão**; a (b) é uma opção da rede, no painel da rede |
| D8 | **Ordem do sprint** | (a) escola primeiro (P1); (b) rede primeiro (P2) | **(a) escola primeiro:** é a dor do gestor, e o plano de ação já existe |

---

## 8. Proposta de sprint

| Ordem | Issue | Cobre |
|---|---|---|
| 1 | #713: carga da CGU e repasses por município e por UEx (com permissão) | RF-001 (parte) |
| 2 | #714: ligação UEx → escola, com a confirmação do gestor | RF-001 |
| 3 | #715: "O dinheiro da minha escola", a linha do tempo dos repasses | RF-002 |
| 4 | #716: recebido × planejado × executado e o saldo parado | RF-003 |
| 5 | #717: prestação de contas assistida (calendário, checklist, relatório) | RF-004 |
| 6 | #718: plano de manutenção da escola e a priorização na rede | RF-005 |
| 7 | #719: "O dinheiro da rede", a visão da secretaria | RF-002, RF-003, RF-005 (rede) |

**Segunda leva (rede e público):**
- #720: a execução orçamentária por subfunção (RF-006);
- #721: os mínimos legais do RREO Anexo 08 (RF-007);
- #722: a página pública (RF-008);
- #723: o custo por aluno e a Amazônia Legal (RF-009).

**Pesquisa:** #724, a fonte do FNDE para o PDDE por escola e a adimplência
(D3).

As decisões D1 a D8 (§7) são confirmadas no planejamento de cada issue.

---

## 9. Validação

1. **Rodada da P1** (a diretora): montar a prestação de contas do PDDE do
   ano com o que a plataforma já tem, e dizer o que faltou.
2. **Rodada da P2** (o secretário): achar as escolas com saldo parado e
   repasse atrasado e levar a lista à reunião com os diretores.
3. **Rodada da P5** (o CACS e o tribunal): conferir os mínimos legais e a
   execução de um município na página pública.
4. **Dados:** a ligação UEx → escola em uma rede inteira, com a taxa de
   ligação e uma amostra conferida à mão.

---

## 10. Riscos

| Risco | Mitigação |
|---|---|
| **A ligação UEx → escola errada** põe o dinheiro de uma escola em outra | a confiança na tela e a confirmação do gestor (D2); as não ligadas ficam na rede, contadas |
| **O calendário "esperado" vira cobrança injusta** | o parâmetro documentado e o texto de atraso neutro ("depois do calendário usual"); o FNDE pode mudar o calendário |
| **O dado transacional da escola exposto sem querer** | tudo com login de gestor ou de rede; a página pública só com dado público (D7) |
| **Leitura do alerta legal como julgamento** | "não é a verificação legal" em todo alerta, como já se faz com o Fundeb na folha |
| **Fontes do FNDE indisponíveis** (e-SIC pendente) | o épico entrega valor sem elas (CGU, RREO e plano); a adimplência entra só com a fonte |
| **Carga pesada da CGU** (~100 MB por mês) | o job já preserva o bruto; a carga roda por mês, com permissão |
