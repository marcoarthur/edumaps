---
titulo: Visão da rede (secretaria)
modulo: gestor
status: ativo
audiencia: [gestor, administrador]
relacionadas: [planos-gestao, painel]
---

# Visão da rede (secretaria)

> Módulo: `gestor` · Status: 🟢 ativo · Público: secretaria municipal ou estadual, administrador

## Resumo

A secretaria acompanha as escolas da sua rede numa conta própria, separada da
conta de escola. O administrador da plataforma cria a conta, envia um convite e
liga a conta às redes (municipal ou estadual, por município). A conta de rede
só lê: não altera nada do que a escola cadastra.

## O que o sistema permite

- **Conta de rede por convite:** o administrador cria a conta (nome, e-mail,
  cargo) e copia um link de convite que vale uma vez, por 7 dias. A pessoa
  define a própria senha por esse link; ninguém mais a conhece. Um convite
  novo invalida o anterior.
- **Redes por município:** cada conta pode ter uma ou mais redes, cada uma uma
  dependência (municipal ou estadual) e um município. Uma diretoria regional
  vira várias redes, uma por município.
- **Escolas da rede pelo Censo mais recente:** a escola entra na rede pela
  situação mais recente dela no Censo Escolar (dependência e município). Uma
  escola municipalizada ou estadualizada muda de rede junto.
- **Acesso conferido a cada pedido:** revogar uma rede tira o acesso na hora.
  A conta de rede não entra nas telas da escola, e a conta de escola não entra
  nas da rede.
- **Histórico:** criar a conta, gerar convite, definir a senha, conceder e
  revogar redes ficam registrados, com quem fez e quando.
- **As contas das escolas conferidas pela rede (#897, #898):** quais escolas
  já entraram (confirmadas, a confirmar, convidadas, sem conta; o último
  acesso; as que entraram na semana). A secretaria confirma ou recusa a conta
  que alguém criou pelo INEP, ou convida a diretora por um link de uso único
  (a conta nasce confirmada). **Em lote (#1042):** a secretaria cola as
  linhas da planilha (INEP, nome, e-mail, cargo), confere a prévia (quem será
  convidada e por que as outras ficam de fora) e convida todas de uma vez:
  cada diretora recebe o link por e-mail da plataforma, e a lista mostra se o
  e-mail saiu ou falhou, com o reenvio. O link vale 7 dias: a lista diz
  quando ele venceu, conta os vencidos e reenvia a todas as convidadas com o
  link vencido de uma vez (#1048). Numa escola de rede com conta de rede, a conta
  da escola só vê a faixa do IDEB esperado e os apontes do assessor depois da
  confirmação.
- **Painel da rede:** cada escola com o plano de gestão vigente, o andamento
  das metas ("N de M medidas"; sem medida não é 0%), as ações atrasadas e as
  que vencem em 7 dias, e as evidências; totais da rede, filtros (sem plano,
  com atrasadas, sem andamento) e ordenação para achar quem precisa de apoio.
  No alto, uma frase diz **o que pede atenção na rede** (#1011): as escolas
  sem plano vigente, as com ações atrasadas, as contas de escola a confirmar,
  os convites que venceram sem uso (#1054) e as fotos do Mural na fila, cada uma com o link que filtra a tabela ou
  abre a página certa. O dinheiro, as matrículas e a gestão no Censo ficam em
  seções recolhidas, com o resumo numa linha; as contas das escolas, o Mural
  e as formações moram em páginas próprias, ligadas no topo do painel.
- **Relatório de cada escola:** o mesmo relatório de acompanhamento que a
  escola imprime, aberto pela rede só para leitura, com o cargo de quem o
  emitiu.
- **Metas comparáveis:** as metas que seguem o mesmo indicador oficial
  aparecem juntas, com quantas escolas têm a meta, quantas mediram, o
  andamento médio e a lista das escolas (base ajustada pela escola marcada).
  Metas manuais ficam à parte. Na escola, a tela sugere o indicador oficial
  quando a descrição de uma meta manual lembra um deles.
- **Custo por fonte de recurso:** previsto × executado por fonte (PDDE,
  Fundeb, recurso próprio, parceria, outro), consolidado na rede e por escola,
  com os mesmos números do relatório de cada escola. Ação cancelada fica fora;
  ação sem valor não vira R$ 0, é contada à parte. Só os planos vigentes
  entram no total; os encerrados aparecem numa linha separada. O custo pode
  ser filtrado por **exercício** (ano): o previsto entra pelo ano do prazo da
  ação e o executado pelo ano da execução; ação sem prazo e executado sem data
  ficam à parte, contados.
- **O dinheiro da rede (#719):** uma página com:
  - os repasses federais por programa e ano (a rede municipal com todos os
    programas do município; a estadual, só com o PDDE das suas escolas);
  - a execução orçamentária da educação por subfunção (#720): a dotação, o
    empenhado, o liquidado e o pago que o município (ou o estado, na rede
    estadual) declarou ao Tesouro, com o alerta de execução baixa (pago
    abaixo de 70% da dotação no exercício fechado; o limite é configurável)
    ou nula (dotação sem empenho). O ano em curso aparece até o último
    bimestre publicado, sem alerta. É a execução declarada, não a auditoria;
  - os mínimos legais da educação declarados (#721): MDE, Fundeb 70% e VAAT
    contra o mínimo legal, com o alerta de abaixo do mínimo no exercício
    fechado;
  - as escolas com os indicadores do PDDE e os alertas (parcela depois do
    calendário, saldo parado, inadimplência ou suspensão, pendência, sem UEx;
    a pendência no FNDE diz se é da escola, a UEx, ou da rede, a EEx/EM, e de
    que exercício, com alerta em destaque para a da rede, #762; o PDDE
    devido e o pago pelo dono da pendência, com o valor de cada escola,
    #788),
    com filtros e CSV. O saldo estimado só conta as escolas que acompanham o
    PDDE no plano; as demais ficam "não acompanhado", nunca com o recebido
    inteiro como saldo (#761);
  - os prazos da prestação de contas que a rede informa;
  - as janelas de adesão aos programas do PDDE que a rede informa, com o
    link do aviso oficial, avisadas pelo assessor às escolas compatíveis;
  - a que políticas nacionais a rede aderiu e o que isso abre (#894): por
    política, em quantas escolas ela decide um programa do PDDE; por
    programa, quantas escolas recebem, atendem, dependem só da adesão da rede
    ou não atendem. A rede informa a adesão, com a data;
  - as normas do PDDE nas ações das escolas (#842): por escola e programa, as
    ações com vedação apontada (sem decisão, ou seguidas apesar dela, com o
    motivo da escola) e as sem base encontrada, com o detalhe da ação, o
    link para o relatório do plano e CSV. A rede só lê a consulta que a
    escola fez;
  - o que o assessor apontou nas escolas (#859): por escola e sinal, o
    desfecho que a escola deu (virou ação, virou necessidade, dispensado com
    o motivo, sem resposta, ainda não viu, resolvido), o aviso quando a rede
    não informou o prazo da prestação de contas, o detalhe e CSV; o resumo
    por sinal, com os totais que acompanham o filtro e, na pendência no FNDE,
    quantas são da escola e quantas da rede (#895); a escola sem conta
    confirmada à parte da que não viu (#898); a leitura gravada, com a data,
    o "atualizar agora" em segundo plano e a atualização sozinha quando a
    leitura passa de um dia (#899); e o PDDE Escola e Comunidade das escolas,
    com quantas associações de cultura, esporte e educação cada uma tem a até
    3 km e as com menos de três em destaque, onde a parceria da secretaria
    ajuda (#937);
  - a manutenção das escolas;
  - as UEx sem escola ligada.

  No painel, um cartão resume (inclusive os alertas da execução) e leva à
  página.

- **As matrículas da rede (#780):** a soma das escolas vinculadas por etapa
  nas três últimas edições do Censo, com a variação, e as escolas que mais
  ganharam e mais perderam alunos. Abaixo, as outras redes do município
  (estadual, privada, federal) e o total, por etapa e com a variação, para
  ver para onde foram os alunos, com o aviso de que o Censo não segue o
  aluno (#789). Na creche e na pré-escola, as crianças da idade nascidas no
  município (nascidos vivos do SINASC, na coorte da idade da matrícula), para
  separar "menos crianças" de "troca de escola" (#801). Na pré-escola, a
  série continua nas edições seguintes cuja geração já nasceu (até 2029),
  com a variação contra a última edição, para planejar as turmas (#807).
- **Documento da rede:** uma folha para imprimir ou salvar em PDF, para o
  conselho municipal, com o resumo, as escolas e os planos, o custo por fonte
  (por exercício, se escolhido), o dinheiro da educação (os repasses do último
  ano, a execução, os mínimos e as escolas com pendência no FNDE, UEx × EEx,
  #763, com o PDDE devido e o pago, #788), o Fundeb inteiro do exercício com
  a complementação da União como parte (#901), as matrículas da rede por
  etapa (#903) e as metas comparáveis. Dois modos: para acompanhar os planos
  e **para o conselho**, que abre pelo dinheiro e pelas matrículas e resume
  as escolas sem plano numa linha (#902). Os mesmos números do painel e do dinheiro da
  rede; a emissão traz a data e o cargo de quem emitiu, sem o nome. No modo
  para o conselho, "As fotos do Mural": os pedidos de retirada do ano e o
  que a escola e a secretaria decidiram, só em totais da rede (#1004); e,
  depois do dinheiro, "A equipe na folha": as pessoas nas escolas, os
  temporários e os efetivos ao lado da referência do PNE, só em contagens
  (#1141).

- **A gestão das escolas no Censo (#992, rodada PD):** a proporção dos
  gestores da rede com formação em gestão de 80 horas ou mais, sem nenhum
  curso de 80 horas, com pós-graduação, e por via de acesso ao cargo, com a
  mesma rede na UF ao lado. Nunca uma escola; com menos de 5 gestores, a
  proporção da rede não aparece, para não expor uma pessoa, mas a UF fica
  como referência, com quantas escolas da rede têm gestor no Censo (#999).
- **A formação em gestão da rede (#993):** a rede cadastra, edita e remove
  a formação que oferece às diretoras, com o link oficial, a carga
  declarada, a fonte e a data da conferência; só as escolas da rede a veem
  na [trilha de formação](formacao-em-gestao.md).

- **O indício de acúmulo na folha (#1117):** quem da folha da rede municipal,
  declarada ao SIOPE, tem a carga somada acima de 60 h ou está na folha de
  outro município no mesmo mês, com a carga, as escolas e os outros
  municípios, sem CPF, para conferir antes do próximo envio. Indício, não
  irregularidade. Só a conta da própria rede vê os nomes.

## Valor

É o primeiro passo do que o plano de negócios chama de alvo principal: a
secretaria governando com evidência, sem pedir uma planilha a cada escola.

## Relacionadas

- [Planos de gestão acompanháveis](planos-gestao.md)
- [Painel do gestor](painel.md)
