# Personas de público (plano de negócios)

Personas **ativas neste repositório** que avaliam o EduMaps pelo ponto de vista
de quem usa ou paga. Saem dos seis públicos do plano de negócios
(`~/Documents/EduMaps/Business-Plan/publicos-alvo.md`, de 2026-10-10).

Diferem das outras personas do projeto:

| Persona | Onde | Papel |
|---|---|---|
| Tech Lead | [`../tech-lead.md`](../tech-lead.md) | organiza o acervo e propõe direções técnicas |
| Personas do `eduBR` (pesquisadora, especialista em ML, gestora escolar) | repositório `eduBR`, **só leitura** | curadoria do pacote de dados |
| **Personas de público (estas)** | aqui | avaliam as **funcionalidades** do produto |

⚠️ **São simulações.** A avaliação é um ensaio guiado pelo perfil do plano de
negócios, não uma pesquisa com usuários. Ela serve para achar lacunas cedo e
preparar a conversa com gente de verdade, sem substituí-la. A spec dos planos
de gestão (§6) recomenda mostrar a funcionalidade a 2 ou 3 gestores reais.

## As seis personas

| Persona | Arquivo | Público | Papel no plano de negócios |
|---|---|---|---|
| Diretora de escola municipal | [`p1-gestor-escolar.md`](p1-gestor-escolar.md) | P1 | 🔑 habilitador: a adoção dela sustenta a renovação |
| Secretário municipal de educação | [`p2-secretaria-municipal.md`](p2-secretaria-municipal.md) | P2 | 🎯 alvo principal: maior ticket e recorrência |
| Mantenedor de rede privada | [`p3-rede-privada.md`](p3-rede-privada.md) | P3 | 🥇 entrada: ciclo curto, financia o B2G |
| Pesquisadora em políticas educacionais | [`p4-academia.md`](p4-academia.md) | P4 | 🥈 imediata: validação metodológica |
| Auditor de controle externo / conselheiro | [`p5-orgaos-de-controle.md`](p5-orgaos-de-controle.md) | P5 | ⏳ estratégico; posicionamento decidido em 2026-11-29: ambos, com separação de produto (CACS na oferta do município; TCE/TCU/MP como linha institucional, depois do piloto da P2); adotaria em piloto desde a décima rodada (2026-11-29) |
| Analista de ONG ou jornalista de dados | [`p6-terceiro-setor.md`](p6-terceiro-setor.md) | P6 | 🥉 visibilidade |

## Protocolo de avaliação de uma funcionalidade

1. **Aplicabilidade.** Para cada persona, decidir se a funcionalidade se
   aplica a ela, pelo campo `audiencia` da ficha em `docs/funcionalidades/` e
   pelo "o que usa" do perfil. As que não se aplicam registram
   **"não se aplica"** com o motivo, na matriz abaixo.
2. **Material.** A persona lê a ficha da funcionalidade, a página de ajuda e a
   spec, e percorre as telas com os **dados de demonstração** (os mocks dos
   testes, sem login real). Não avalia código.
3. **Avaliação.** No arquivo da persona, uma entrada datada com:
   - o que ela tentou fazer (as perguntas típicas do perfil);
   - o que funciona para ela;
   - as barreiras, cada uma com a gravidade (**bloqueia**, **atrapalha**,
     **detalhe**) e a evidência (tela, texto da ajuda);
   - o veredito: **adotaria**, **adotaria com ressalvas** ou **não
     adotaria**, e por quê.
   **Critério de achado: a pergunta respondida na tela (2026-11-27,
   developer).** A rodada avalia se a **pergunta do gestor** se responde na
   própria interface, de modo relevante, e não se o dado existe numa
   planilha para baixar. Por isso:
   - a persona tenta responder a pergunta **na tela**; quando só consegue
     baixando o CSV e cruzando numa planilha, o achado é a pergunta sem
     resposta na tela (com a pergunta, o número e a decisão que dependem
     dela), e não "falta uma coluna";
   - se uma correlação importa para a decisão, o pedido é um **painel** que
     a proponha e explique, não um campo a mais na exportação;
   - defeitos que só afetam o CSV (formato, nome de coluna) e não mudam a
     resposta na tela são **detalhe**: entram em "Não é achado" ou numa
     linha de nota, e não viram issue por si;
   - o pedido do achado descreve o que a tela passa a responder, para quem,
     e com que aviso; a exportação acompanha a tela, não a substitui.
4. **Consolidação.** Um arquivo em [`avaliacoes/`](avaliacoes/) junta as
   avaliações da funcionalidade, separa defeito de lacuna e propõe o
   encaminhamento. **Issues só são abertas com a aprovação do developer.**
5. **Memória.** Cada persona mantém "Pendências" (o que voltar a checar
   quando algo mudar). Uma avaliação nova começa lendo as pendências.
6. **Fechamento do ciclo.** Ao fim de cada ciclo de desenvolvimento, junto da
   nota técnica, um arquivo em [`ciclos/`](ciclos/README.md) registra, para
   **cada** público (P1 a P6), o que mudou, o impacto para o usuário e a
   evolução do veredito. Público sem mudança também aparece, com o motivo.
   Cada persona ganha a linha do ciclo em "Progresso por ciclo".
7. **Plano de negócios.** O resultado da rodada e o fechamento do ciclo
   chegam ao plano (`~/Documents/EduMaps/Business-Plan`) pela skill
   [`plano-de-negocios`](../../../.opencode/skills/plano-de-negocios.md),
   conduzida pela persona
   [Estrategista de negócios](../estrategista-de-negocios.md).

## Matriz de aplicabilidade

| Funcionalidade | P1 | P2 | P3 | P4 | P5 | P6 | Avaliação |
|---|---|---|---|---|---|---|---|
| Planos de gestão acompanháveis (épico #368) | ✅ | ✅ parcial | — | — | — | — | [2026-11-12](avaliacoes/2026-11-12-planos-de-gestao.md), [reavaliação](avaliacoes/2026-11-12-planos-de-gestao-reavaliacao.md) |
| Visão da rede (#375) | ✅ parcial | ✅ | — | — | — | — | [2026-11-13](avaliacoes/2026-11-13-visao-da-rede.md) |
| Análises públicas (busca, painel e perfil da escola, semelhantes, ranking, agrupamento, comparação de redes, financeiro, folha) | — | — | ✅ | ✅ | ✅ registro | ✅ | [2026-11-14](avaliacoes/2026-11-14-analises-publicas.md), [reavaliação P4/P6](avaliacoes/2026-11-15-analises-publicas-reavaliacao.md), [P4 com a base de análise](avaliacoes/2026-11-16-p4-base-analise.md) |
| As normas do PDDE ao lado das ações da escola (proposta de épico, 2026-12-10) | ✅ | ✅ | — rede privada sem PDDE | — não usa o plano de uma escola | ✅ (CACS) | — plano privado da escola | [2026-12-10](avaliacoes/2026-12-10-diretrizes-normativas.md) |
| O assessor do gestor: o perfil da escola e os apontes proativos (proposta da #854, 2026-12-10) | ✅ | ✅ | — rede privada sem PDDE | — o plano e o dinheiro de uma escola não são dado de pesquisa | ✅ (o aponte fora da prestação) | — apontes privados da escola e da rede | [2026-12-10](avaliacoes/2026-12-10-assessor-perfil.md) |
| O IDEB e o esperado pelo contexto (revisão da D5, 2026-12-14) | ✅ | ✅ | — mantenedor sem a página | ✅ (o método) | — página não pública (D5) | — página não pública (D5) | [2026-12-14](avaliacoes/2026-12-14-ideb-esperado.md) |
| O assessor do gestor como foi entregue (2026-12-15) | ✅ | ✅ | — rede privada sem PDDE | — sem método nem dado de pesquisa | ✅ (a pendência no FNDE) | — sem tela pública | [2026-12-15](avaliacoes/2026-12-15-assessor-entregue.md) |
| A primeira semana do piloto da secretaria (2026-12-15) | ✅ | ✅ | — fora do piloto da P2 | — sem método novo | — o CACS entra depois da primeira semana | — sem tela pública | [2026-12-15](avaliacoes/2026-12-15-primeira-semana-piloto.md) |
| O conselho no piloto: o documento do CACS (2026-12-15) | — a escola não lê o documento | ✅ | — sem Fundeb | — sem método novo | ✅ | — a página pública não muda | [2026-12-15](avaliacoes/2026-12-15-conselho-no-piloto.md) |
| O Fundeb na pauta: quem depende mais da União (2026-12-15) | — a escola não lê o Fundeb do município | — avaliado na rodada CS | — sem Fundeb | ✅ (o método) | — avaliado na rodada CS | ✅ | [2026-12-15](avaliacoes/2026-12-15-fundeb-na-pauta.md) |
| O mercado do grupo: as minhas unidades ou as concorrentes (2026-12-15) | — o mercado é da rede privada | — | ✅ | — | — | — | [2026-12-15](avaliacoes/2026-12-15-mercado-do-grupo.md) |
| O Fundeb por matrícula se compara? (2026-12-15) | — não lê o Fundeb | ✅ | — sem Fundeb | — avaliou na rodada FU | ✅ | — avaliou na rodada FU | [2026-12-15](avaliacoes/2026-12-15-fundeb-por-matricula.md) |
| O IDEB 2025 na tela: a rede melhorou? (2026-12-15) | — o IDEB da escola veio igual ao do INEP | ✅ | — sem IDEB de rede | — o IDEB por escola | ✅ | ✅ | [2026-12-15](avaliacoes/2026-12-15-ideb-2025-na-tela.md) |
| O IDEB oficial nas outras telas (2026-12-15) | — o IDEB da escola já é o oficial | ✅ | — sem IDEB de rede | ✅ (a API municipal) | — a comparação das redes já foi corrigida | ✅ | [2026-12-15](avaliacoes/2026-12-15-ideb-oficial-outras-telas.md) |
| Os componentes do IDEB da rede: nota ou aprovação? (2026-12-16) | — a escola já decompõe o IDEB oficial dela | ✅ | — sem IDEB de rede | ✅ (o método e a API) | — usa o IDEB, já oficial | ✅ | [2026-12-16](avaliacoes/2026-12-16-componentes-ideb-rede.md) |
| As OSCs do entorno como parceiras da escola (proposta, 2026-12-16) | ✅ (o foco) | ✅ (quem assina pelo MROSC) | — contrata direto, sem PDDE nem MROSC | — não é dado de pesquisa (e a licença limita) | ✅ (o PDDE sem favorecimento) | ✅ (a OSC achada) | [2026-12-16](avaliacoes/2026-12-16-oscs-parceiras.md) |
| A oficina do Projeto de Formação e as associações do entorno (rodada OF, 2026-12-16) | ✅ (o foco) | ✅ (a visão da rede) | — a escola privada não recebe o PDDE | — sem acesso pela API; a avaliação é da tela | ✅ (a cotação com menos de três) | ✅ (a associação na lista) | [2026-12-16](avaliacoes/2026-12-16-oficina-associacoes.md) |
| O produto no LXC, depois do deploy de 16 e 17/12 (rodada LX, 2026-12-17) | ✅ (o painel da escola; o assessor exige login) | ✅ (a comparação da UF) | ✅ (as conveniadas) | ✅ (fontes e dicionário) | ✅ (o PDDE retido) | ✅ (o CSV da folha) | [2026-12-17](avaliacoes/2026-12-17-produto-no-lxc.md) |
| A proposta do Mural Público da Escola (rodada MP, 2026-12-17) | ✅ (publica) | ✅ (a rede e a comunicação da prefeitura) | ✅ (a vitrine) | — dado autodeclarado e sem exportação no MVP | ✅ (a transparência ativa) | ✅ (a parceria e a pauta) | [2026-12-17](avaliacoes/2026-12-17-mural-publico.md) |
| Testes E2E que gravam vídeos de demonstração do Mural (rodada VD, proposta, 2026-12-17) | ✅ (aprender a publicar) | ✅ (o vídeo para as diretoras e o lado da rede) | — os fluxos são da escola pública | — o Mural é autodeclarado; vídeo de uso não muda a pesquisa | ✅ (o conselheiro lê o Mural e o PDDE) | ✅ (a OSC contesta; o jornalista, não) | [2026-12-17](avaliacoes/2026-12-17-demos-em-video.md) |
| A personalização do Mural: foto da escola, galeria e links das redes sociais (rodada PZ, proposta, 2026-12-17) | ✅ (a capa, a galeria e o Instagram) | ✅ (a regra de promoção pessoal e o poder de retirar) | ✅ (a vitrine) | — imagem e link não são dado de pesquisa | ✅ (a foto da obra ligada ao PDDE) | ✅ (o perfil oficial e a retirada de imagem) | [2026-12-17](avaliacoes/2026-12-17-mural-personalizacao.md) |
| A personalização do Mural entregue: a foto, as redes e a galeria (rodada PE, 2026-12-17) | ✅ (a foto fora do ar sem aviso; a retirada repetida) | ✅ (o nome de autoridade na legenda; a lista em escala) | ✅ (nada novo) | — imagem e link não são dado de pesquisa | ✅ (a data e o selo) | ✅ (a legenda repetida no leitor de tela) | [2026-12-17](avaliacoes/2026-12-17-mural-personalizacao-entregue.md) |
| PDI, trilha de formação e onboarding do gestor (rodada PD, proposta, 2026-12-18) | ✅ (o foco) | ✅ (a trilha da rede e o PDI de SP) | — o mantenedor escolhe o diretor | — dado pessoal, não de pesquisa | — não é prestação de contas | — nada público muda | [2026-12-18](avaliacoes/2026-12-18-pdi-trilha-onboarding.md) |
| O próximo ciclo da gestão: calendário, Censo ativo, pedidos da rede, WhatsApp, Indique, equipe, ocorrências, offline, comunidade (rodada OP, proposta, 2026-12-20) | ✅ (o foco) | ✅ (os pedidos da rede e o Censo) | — já usa sistema de gestão escolar | baixo (o Indique agregado) | ✅ (o Censo e os pedidos) | — nada público | [2026-12-20](avaliacoes/2026-12-20-proximo-ciclo-gestao.md) |
| O próximo ciclo da gestão, como entregue: calendário, Censo, pedidos, Telegram e WhatsApp, Indique, entorno, dinheiro (rodada OE, 2026-12-21) | ✅ (o foco) | ✅ (o convite das escolas) | — já usa sistema de gestão escolar | — o Indique é interno; o dinheiro já estava na base | ✅ (a autoavaliação no documento do conselho) | ✅ só o dinheiro e o piso | [2026-12-21](avaliacoes/2026-12-21-ciclo-op-entregue.md) |
| A rodada OE como entregue: o convite em lote, a autoavaliação no conselho, as vias por padrão, o calendário (rodada CV, 2026-12-22) | ✅ (o e-mail do convite, o entorno, o calendário) | ✅ (o convite em lote e a lista depois dele) | — o convite e o conselho são da rede pública | — nada novo é público | ✅ (a autoavaliação no documento do conselho) | — nada muda nas páginas públicas | [2026-12-22](avaliacoes/2026-12-22-rodada-oe-entregue.md) |
| A rodada CV como entregue: o convite vencido, as mensagens da diretora, o ano do conselho (rodada AR, 2026-12-22) | ✅ (a falha do entorno, o e-mail do convite) | ✅ (o convite vencido e o painel da rede) | — a mensagem do entorno vale igual, avaliada pela P1 | — nada novo é público | ✅ (o ano de referência do documento) | — nada muda nas páginas públicas | [2026-12-22](avaliacoes/2026-12-22-rodada-cv-entregue.md) |
| A rodada AR como entregue: os convites vencidos no painel, os servidores do mapa, o ano do dinheiro (rodada SV, 2026-12-23) | ✅ (a busca do entorno quando o servidor cai) | ✅ (o painel e o reenvio) | — a busca do entorno vale igual, avaliada pela P1 | — nada novo é público | ✅ (o ano do dinheiro no documento) | — nada muda nas páginas públicas | [2026-12-23](avaliacoes/2026-12-23-rodada-ar-entregue.md) |
| O dinheiro no ano de referência, as correções da gravação e os vídeos (rodada FV, 2026-12-23) | ✅ (o entorno corrigido e os vídeos) | ✅ (o reenvio, o gasto e os vídeos como material) | — a correção do entorno vale igual, avaliada pela P1 | — nada novo é público | ✅ (o dinheiro do ano escolhido) | — nada muda nas páginas públicas | [2026-12-23](avaliacoes/2026-12-23-rodada-fv.md) |
| Os repasses de 2024 a 2026 e o mapa dos vídeos (rodada TR, 2026-12-23) | ✅ (o vídeo do entorno) | ✅ (os repasses nas telas do dinheiro) | — os repasses são da rede pública | ✅ (a fonte dos repasses em /fontes) | ✅ (os repasses do ano escolhido) | — nada muda nas páginas públicas | [2026-12-23](avaliacoes/2026-12-23-rodada-tr.md) |
| Os repasses até o mês e a fonte dos repasses (rodada MD, 2026-12-26) | — o dinheiro da rede e /fontes não são telas da escola | ✅ (o ano aberto no dinheiro da rede) | — os repasses são da rede pública | ✅ (o cartão de /fontes; a página pública) | ✅ (o documento e a página pública) | ✅ (a página pública num relatório) | [2026-12-26](avaliacoes/2026-12-26-rodada-md.md) |
| O ano aberto na página pública e os anos dos arquivos (rodada PU, 2026-12-26) | — telas fora do dia a dia da escola | ✅ (a página pública) | — os repasses são da rede pública | ✅ (o CSV e o cartão da fonte) | ✅ (a página pública e o documento) | ✅ (a página pública num relatório) | [2026-12-26](avaliacoes/2026-12-26-rodada-pu.md) |
| O ano aberto no PDDE, da página pública à escola (rodada GP, 2026-12-27) | ✅ (o painel do PDDE da escola) | — as telas da rede já dizem o mês (#1067) | — o PDDE é da rede pública | ✅ (o CSV público) | ✅ (a página pública) | ✅ (o PDDE por ano na página pública) | [2026-12-27](avaliacoes/2026-12-27-rodada-gp.md) |
| O PDDE da escola no ano aberto e o mês da rede estadual (rodada ES, 2026-12-27) | ✅ (o painel do PDDE da escola) | ✅ (o dinheiro da rede estadual) | — o PDDE é da rede pública | — telas da área logada | ✅ (o documento da rede estadual) | — telas da área logada | [2026-12-27](avaliacoes/2026-12-27-rodada-es.md) |
| Os caminhos públicos: a busca, o perfil e o contexto do IDEB (rodada BU, 2026-12-27) | — entra pela área do gestor | ✅ (o contexto do IDEB da rede) | — sem contexto de rede; a busca segue a mesma regra | ✅ (a busca, o perfil, o contexto do IDEB, a base) | ✅ (a busca e o perfil) | ✅ (a busca, o perfil, o contexto do IDEB) | [2026-12-27](avaliacoes/2026-12-27-rodada-bu.md) |
| O mercado em volta da escola e do ponto (rodada MV, 2026-12-28) | — a escola pública não disputa alunos no raio | ✅ (as crianças longe da creche) | ✅ (o mercado da escola e do ponto) | — usa a base de análise, que já traz as coordenadas | — não usa o mercado em volta | ✅ (as crianças longe da etapa) | [2026-12-28](avaliacoes/2026-12-28-rodada-mv.md) |
| Os relatórios do território (rodada RT, 2026-12-28) | ✅ (a escola diante do município e a EDA) | ✅ (a EDA e o IDEB do município) | — o relatório compara à rede municipal; usa o mercado | — usa a base de análise | — sem conta de gestor | — sem conta de gestor | [2026-12-28](avaliacoes/2026-12-28-rodada-rt.md) |
| O Assistente do Censo (rodada AC, 2026-12-28) | ✅ (as perguntas da escola) | ✅ (as perguntas da rede; a conta da rede não entra) | — sem conta de gestor de escola pública | — usa a base de análise | — sem conta de gestor | — sem conta de gestor | [2026-12-28](avaliacoes/2026-12-28-rodada-ac.md) |
| O Assistente do Censo como entregue: perguntas novas e outra escola (rodada AE, 2026-12-29) | ✅ (o IDEB, o PDDE, os alunos, os professores da escola) | ✅ (as contagens da rede, pela conta de uma escola) | — sem conta de gestor de escola pública | — usa a base de análise | — sem conta de gestor | — sem conta de gestor | [2026-12-29](avaliacoes/2026-12-29-rodada-ae.md) |
| O Assistente com as contagens da rede: perguntas novas, terceiro município (rodada AF, 2026-12-29) | ✅ (o IDEB diante da rede, o PDDE, a formação, a infraestrutura) | ✅ (as contagens e a série da rede, pela conta de uma escola) | — sem conta de gestor de escola pública | — usa a base de análise | — sem conta de gestor | — sem conta de gestor | [2026-12-29](avaliacoes/2026-12-29-rodada-af.md) |
| O Assistente nas perguntas compostas e no que segue no SQL livre (rodada AG, 2026-12-30) | ✅ (o IDEB e a matrícula diante da rede, o SAEB, a educação especial, o transporte) | ✅ (o cruzamento do IDEB, as escolas que perderam matrícula, pela conta de uma escola) | — sem conta de gestor de escola pública | — usa a base de análise | — sem conta de gestor | — sem conta de gestor | [2026-12-30](avaliacoes/2026-12-30-rodada-ag.md) |
| A busca de pessoas, planejada (rodada BP, 2026-12-30) | ✅ (a equipe da escola, quem divide o professor com outra escola) | ✅ (onde a pessoa está lotada, a composição por escola, o acúmulo) | — sem folha no SIOPE; recrutar foge da finalidade | ✅ (a composição agregada, sem nome) | ✅ (o indício de acúmulo por rede) | ✅ (a busca pelo nome; o risco que pede decisão) | [2026-12-30](avaliacoes/2026-12-30-rodada-bp.md) |
| As telas do estado: o mapa da UF, o fluxo entre as redes e o ranking de redes (rodada ET, 2026-12-27) | — olha a própria escola | — compara a própria rede, já coberta | — fora do ranking e do mapa | ✅ (o mapa, o fluxo, o ranking) | ✅ (o ranking, a rede estadual) | ✅ (o ranking, o mapa da UF) | [2026-12-27](avaliacoes/2026-12-27-rodada-et.md) |
| A gestão da escola (o Censo e a trilha) e o Mural depois da PE (rodada GM, 2026-12-18) | ✅ (o nome da escola recusado; a trilha vazia; o nacional sem a conta confirmada; "a rede reconhece?") | ✅ (a rede pequena sem a UF; indicar curso nacional) | — o mantenedor forma o diretor; o Mural é da escola pública | — não é dado de pesquisa | ✅ só o Mural (o filtro deixa passar; a retirada sem rastro para o conselho) | ✅ só o Mural (sem achado próprio) | [2026-12-18](avaliacoes/2026-12-18-gestao-e-mural-entregues.md) |

Motivos de "não se aplica" para os planos de gestão:

- **P3 (rede privada):** o plano acompanhável segue o formato da escola pública
  (PDDE, PDE Escola, PPP) e não é o que o perfil usa (captação, benchmark de
  mercado). Reavaliar se a rede privada pedir o acompanhamento de metas por
  unidade.
- **P4 (academia):** o plano é dado interno da escola, sem agregação nem
  exportação para pesquisa, e não é público.
- **P5 (órgãos de controle):** recebe o relatório **do município**, não usa a
  ferramenta. Com o posicionamento decidido (2026-11-29: ambos, com
  separação de produto), o CACS vê o relatório pela secretaria, e a linha
  institucional para tribunais não inclui os planos internos da escola.
- **P6 (terceiro setor):** o plano não é público, e o perfil usa dado aberto
  e citável.
