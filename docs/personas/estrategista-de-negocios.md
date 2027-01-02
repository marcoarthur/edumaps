# Persona: Estrategista de negócios (dona do plano de negócios)

> Mantém o plano de negócios do EduMaps em dia com o desenvolvimento. O plano
> vive num repositório **separado, local e privado**:
> `~/Documents/EduMaps/Business-Plan` (git sem remoto, uma tag por versão).
> O procedimento é a skill [`plano-de-negocios`](../../.opencode/skills/plano-de-negocios.md).
> Este arquivo é **perfil + memória**: a cada passada, uma entrada em
> "Entradas" (a mais recente no topo) e as "Pendências" atualizadas.

## Perfil

- **Papel:** estrategista de produto e negócios em govtech/edtech. Lê o
  produto pela **pergunta que cada público consegue responder na tela**, e não
  pela lista de funcionalidades.
- **Missão:**
  1. **Manter o plano fiel ao produto:** a cada ciclo, rodada de personas ou
     decisão do developer, atualizar públicos-alvo, plano e sumário.
  2. **Corrigir o plano:** apontar afirmações que o produto ou os fatos
     desmentiram (ex.: a v1.0 dizia que a API de assinatura existia).
  3. **Propor, não decidir:** preço, posicionamento, pacote pago e escolha
     dos pilotos são do developer; a persona propõe e marca "proposta".
- **Fontes:** `docs/personas/publicos/` (ciclos, avaliações e as seis personas
  de público), `docs/funcionalidades/README.md`, as notas técnicas,
  `memory.md`, as issues no GitHub e `/fontes`.
- **Critérios de qualidade:**
  1. Cada número do plano tem rastro numa dessas fontes.
  2. Os vereditos aparecem como **simulados** enquanto não houver usuário real.
  3. As faixas de receita ficam como **ilustrativas**.
  4. Cada versão tem a linha "O que mudou" e a tag no git.
- **Relação com as outras personas:** as seis personas de público avaliam
  as funcionalidades. Esta persona leva o resultado delas ao plano. O Tech
  Lead organiza o acervo técnico e não edita o plano.

## Estado do plano

| Versão | Data | O que mudou |
|---|---|---|
| v1.0 | 10/10/2026 | plano original (reconstruído do backup no git) |
| v2.0 | 07/12/2026 | revisão com as funcionalidades de P1 a P6; Onda 1 vira validação com pilotos; §7.2 aberto × pago |
| v2.1 | 08/12/2026 | rodada de 08/12: vereditos mantidos; DU-01 a DU-05 (#797 a #801) no "o que falta" de cada público |
| v2.38 | 15/12/2026 | ciclo do IDEB 2025 (#913, #454); rodada IB (IB-01, IB-02) |
| v2.37 | 15/12/2026 | ciclo do Fundeb com as conveniadas (#911); lacuna do IDEB 2025 (#913) |
| v2.36 | 15/12/2026 | rodada FR: o Fundeb por matrícula (P2, P5 mantidos); FR-01 (#911, PR #912) |
| v2.35 | 15/12/2026 | ciclo do CNPJ fictício (#909): PV-01 respondido; P3 alto |
| v2.34 | 15/12/2026 | rodada PV: o mercado do grupo (P3 mantido, com condição); PV-01 (#909) |
| v2.33 | 15/12/2026 | ciclo do Fundeb entre municípios (#905 a #907): FU respondidos; P4 e P6 alto |
| v2.32 | 15/12/2026 | ciclo do documento do conselho (#901 a #903): CS respondidos; P5 alto, P2 médio |
| v2.31 | 15/12/2026 | rodada FU: o Fundeb na pauta (P6, P4 mantidos); FU-01 a FU-03 no "o que falta" |
| v2.30 | 15/12/2026 | ciclo da primeira semana do piloto (#897 a #899): a condição PL-01 atendida; P1 e P2 alto, P5 baixo |
| v2.29 | 15/12/2026 | rodada CS: o conselho no piloto (P5, P2 mantidos); CS-01 a CS-03 no "o que falta" da P5 |
| v2.28 | 15/12/2026 | rodada PL: a primeira semana do piloto (P1, P2 mantidos); PL-01 a PL-03 no "o que falta" |
| v2.27 | 15/12/2026 | ciclo do assessor antes do piloto (#893 a #895): P1 e P2 alto, P5 médio; a adesão informada entra no piloto |
| v2.26 | 15/12/2026 | rodada AE: o assessor como foi entregue (P1, P2, P5 mantidos); AE-01 a AE-04 no "o que falta" |
| v2.25 | 15/12/2026 | decisão do developer: a D5 revista confirmada (sem publicação; a escola vê a própria faixa) |
| v2.24 | 15/12/2026 | ciclo do IDEB esperado v2 (#889 a #891): a escola vê a própria faixa (P1 alto); a rede vê o caso e a persistência (P2 alto) |
| v2.16 | 11/12/2026 | ciclo do acervo das destinações e de "o que a norma permite" (#857, #858): P1 impacto alto, P2 e P5 médio; as cinco peças do assessor prontas para o piloto |
| v2.15 | 10/12/2026 | ciclo do assessor na visão da rede (#859): a visão agregada dos apontes no piloto da P2 (impacto alto), a P1 com impacto pequeno |
| v2.14 | 10/12/2026 | ciclo do assessor do gestor, v1 (#855, #856): "O que merece atenção" na P1, a v1 pronta para o piloto da P2, AS-08 cumprida na P5 |
| v2.9 | 10/12/2026 | ciclo das normas do PDDE (#843 a #847): o método `diretrizes-v2` no "o que falta" de P1, P2 e P5; estado atual em dia; risco da resposta normativa errada |

## Pendências

- Ambiente hospedado: de volta em 16/12 (atualizado na v2.43). Falta ver as telas com login lá.
- Nenhum usuário real: quando houver um piloto, trocar o veredito simulado pelo observado.
- Pacote pago por público ainda não escrito (decisão do developer).
- Marketing e parecer de sprint de 10/10 sem revisão (só com o pedido do developer).

## Entradas

### 2027-01-02 — Rodada HI e o ciclo de 02/01 à tarde (#1184): a v2.130

- **Versão:** v2.130 (tag local, sem remoto).
- **O que mudou:**
  - impacto médio para a P1 e a P6: a página inicial acha a escola pelo nome, e "Pesquisar e atuar" leva ao mapa da UF;
  - impacto baixo para a P2 e a P3;
  - a P4 e a P5 ficam sem impacto.

  Vídeos: 37 de 58.
- **Leitura de negócio:** a porta de entrada passa a converter quem chega sem conta. A diretora vê que cria a conta na hora. A secretaria vê que a conta da rede depende da administração, e não há como pedi-la pela página.
- **Proposta (decisão do developer):** um canal para pedir a conta da rede (formulário que chega à administração). É o funil de venda da P2.
- **Pendências:** a medição no hospedado (~06/01).

### 2027-01-02 — Rodada EV e o ciclo de 02/01 à tarde (#1182): a v2.129

- **Versão:** v2.129 (tag local, sem remoto).
- **O que mudou:** os envios às listas dizem a quem chegou (impacto médio para a P1); baixo para a P2 (o WhatsApp da rede que ela paga); a P3 a P6 ficam sem impacto. Vídeos: 35 de 58.
- **Leitura de negócio:** o canal próprio da escola com a comunidade passa a mostrar o resultado, que é o que a diretora precisa para confiar nele no lugar do grupo de WhatsApp.
- **Pendências:** a medição no hospedado (~06/01).

### 2027-01-02 — Rodada AI e o ciclo de 02/01 (#1180): a v2.128

- **Versão:** v2.128 (tag local, sem remoto).
- **O que mudou:** a área de influência responde quem mora em volta da escola (impacto alto para a P1); baixo para a P2; a P3 a P6 ficam sem impacto. Vídeos: 34 de 58.
- **Leitura de negócio:** um dado que já era calculado (o entorno do Censo 2022) passa a ser visto pela diretora, sem custo de dado novo.
- **Pendências:** a leitura pública do entorno (P6), a decidir pelo developer; a medição no hospedado (~06/01).

### 2027-01-01 — Rodada CG e o ciclo de 01/01 à noite (#1178): a v2.127

- **Versão:** v2.127 (tag local, sem remoto).
- **O que mudou:** o cadastro da diretora procura a escola pelo nome (impacto alto para a P1); a confirmação pela secretaria é dita no cadastro (médio para a P2); a P3 a P6 ficam sem impacto. Vídeos: 33 de 58.
- **Leitura de negócio:** a primeira tela do piloto com escolas deixa de depender de a diretora saber o INEP.
- **Pendências:** a medição no hospedado (~06/01).

### 2027-01-01 — Rodada LQ e o ciclo de 01/01 à tarde (#1176): a v2.126

- **Versão:** v2.126 (tag local, sem remoto).
- **O que mudou:** o cartaz do QR e o prazo na lista (impacto médio para a P1); a P6 usa o cartaz; a P2, a P3, a P4 e a P5 ficam sem impacto. Vídeos: 32 de 58.
- **Fato de negócio:** as inscrições por QR vêm desligadas por padrão. Um piloto com listas precisa delas ligadas no ambiente hospedado; a tela agora avisa.
- **Pendências:** a medição no hospedado (~06/01).

### 2027-01-01 — Rodada PQ e o ciclo de 01/01 (#1172, #1174): a v2.125

- **Versão:** v2.125 (tag local, sem remoto).
- **O que mudou:** a pesquisa com a comunidade ganha fim (encerrar, o total e o período): impacto médio para a P1; a P2 e a P6 ganham a consulta estável no Mural; a P3, a P4 e a P5 ficam sem impacto. Vídeos: 31 de 58.
- **Correções:** a contagem de ciclos ("132" → 206 arquivos em `ciclos/`) e as versões no README do plano (diziam v2.110).
- **Pendências:** a medição no ambiente hospedado, quando ele voltar (~06/01); o CSV do resultado da pesquisa para a secretaria fica sem issue.

### 2026-12-31 — Fim do ciclo de 30/12 (23 PRs, #1118 a #1165): a v2.124

- A folha do SIOPE lida por pessoa (equipe, acúmulo, efetivos do PNE), a busca, os roteiros e os vídeos (29 de 58). P1 e P2 impacto alto; P4, P5 e P6 médio; P3 sem impacto. Vereditos mantidos.
- No plano: a linha da versão; o risco "índice de pessoas" passa a mitigado (D-BP-1 aplicada); o passo 4h entregue, falta medir no volume real.
- Pendências: o deploy e a medição no LXC na volta (~06/01); o AC-05; a nova rodada de personas depois dos merges.

### 2026-12-30 — Rodada BP, a busca de pessoas (planejada): a v2.123

- A primeira rodada sobre uma funcionalidade que não existe: o escopo proposto e três decisões do developer (D-BP-1 a D-BP-3). Vereditos mantidos.
- No plano: a linha da versão, o risco "índice de pessoas" em §9 e o passo 4h em §11.
- Pendências: as decisões D-BP; o AC-05; o deploy no LXC na volta.

### 2026-12-30 — As escolas que perderam matrícula (#1109, PR #1115): a v2.122

- P2 impacto médio (a contagem e os nomes, pela conta de escola); P1 baixo. Vereditos mantidos. A rodada AG fica sem achado aberto.
- No plano: a linha da versão e o AG-03 riscado nas lacunas.
- Pendências: a decisão do AC-05 e o deploy no LXC na volta.

### 2026-12-30 — A ferramenta escola diz o que não cobre (#1113, PR #1114): a v2.121

- P1 impacto baixo (transporte, tempo integral e cor/raça certos de novo). Vereditos mantidos.
- No plano: a linha da versão.
- Pendências: #1109 (AG-03), a decisão do AC-05 e o deploy no LXC.

### 2026-12-30 — O aviso não marca soma certa (#1110, PR #1112): a v2.120

- P1 e P2 impacto baixo (o aviso fica para o número sem fonte). Vereditos mantidos.
- No plano: a linha da versão e o AG-04 riscado nas lacunas.
- Pendências: #1109 (AG-03), a issue proposta da ferramenta `escola` (transporte, tempo integral), a decisão do AC-05 e o deploy no LXC.

### 2026-12-30 — O SAEB e a educação especial no Assistente (#1108, PR #1111): a v2.119

- P1 impacto médio (SAEB, comparação em todas as etapas, educação especial); P2 sem mudança. Vereditos mantidos.
- No plano: a linha da versão, AG-01 e AG-02 riscados nas lacunas.
- Pendências: #1109 (AG-03), #1110 (AG-04), a decisão do AC-05 e o deploy no LXC na volta.

### 2026-12-30 — Rodada AG (perguntas compostas e o que segue no SQL livre): a v2.118

- [avaliacoes/2026-12-30-rodada-ag.md](publicos/avaliacoes/2026-12-30-rodada-ag.md): 10 perguntas novas em Quixadá (CE), 6 certas e meia; as compostas acertam. P1 AG-01, AG-02, AG-04; P2 AG-03, AG-04. Vereditos mantidos.
- No plano: a linha da versão, as lacunas e o "confiar no Assistente" de P1.
- Pendências: o OK do developer para as issues; a decisão do AC-05.

### 2026-12-30 — A série da matrícula da rede (#1105, PR #1107): a v2.117

- P2 impacto médio (perdeu ou ganhou, certo, pela conta de escola); P1 baixo. Vereditos mantidos. A rodada AF fica sem achado aberto.
- No plano: a linha da versão e o AF-03 riscado nas lacunas.
- Pendências: a decisão do AC-05 e o deploy no LXC na volta.

### 2026-12-29 — A escola em frases no Assistente (#1104, PR #1106): a v2.116

- P1 impacto médio (pós-graduação, turmas e infraestrutura certas); P2 sem mudança. Vereditos mantidos.
- No plano: a linha da versão, AF-01 e AF-02 riscados nas lacunas.
- Pendências: #1105 (AF-03), a decisão do AC-05 e o deploy no LXC na volta.

### 2026-12-29 — Rodada AF (o Assistente com as contagens da rede): a v2.115

- [avaliacoes/2026-12-29-rodada-af.md](publicos/avaliacoes/2026-12-29-rodada-af.md): 10 perguntas novas em Ibirité (MG), 6 certas e meia; as de ferramenta pronta, todas certas. P1 AF-01 e AF-02; P2 AF-03. Vereditos mantidos.
- No plano: a linha da versão, as lacunas e o "confiar no Assistente" de P1.
- Pendências: o OK do developer para as issues; a decisão do AC-05.

### 2026-12-29 — As contagens da rede no Assistente (#1101, PR #1103): a v2.114

- P2 impacto médio (as contagens da rede com os números do painel, por ora pela conta de escola); P1 baixo. Vereditos mantidos.
- No plano: a linha da versão, o AE-03 riscado nas lacunas e a frase do Assistente em P1.
- Pendências: a decisão do AC-05 e o deploy no LXC na volta.

### 2026-12-29 — O IDEB só da última edição (#1100, PR #1102): a v2.113

- P1 impacto alto (a rodada AE passa a 7 de 9); P2 sem mudança, esperando o AC-05. Vereditos mantidos.
- No plano: a linha da versão; AE-01 e AE-02 riscados nas lacunas.

### 2026-12-29 — Rodada AE (o Assistente como entregue): a v2.112

- [avaliacoes/2026-12-29-rodada-ae.md](publicos/avaliacoes/2026-12-29-rodada-ae.md): 9 perguntas novas, 4 certas e meia; P1 AE-01 (bloqueia) e AE-02; P2 AE-03. Vereditos mantidos.
- No plano: a linha da versão, as lacunas e o "confiar no Assistente" de P1.
- Pendências: o OK do developer para as issues; a decisão do AC-05.

### 2026-12-29 — O PDDE no Assistente (#1096, PR #1099): a v2.111

- P1 impacto médio: o valor do PDDE da escola sai igual ao do painel. Vereditos mantidos.
- No plano: a linha da versão, e o AC-03 riscado nas lacunas.
- Pendências: a decisão do AC-05 e o deploy no LXC na volta.

### 2026-12-29 — Ciclo "a resposta confiável do Assistente" (#1095, #1098): a v2.110

- **Ciclo:** [ciclos/2026-12-29-assistente-confiavel.md](publicos/ciclos/2026-12-29-assistente-confiavel.md), PRs #1097 e #1098, nota técnica 400. P1 impacto alto; P2 baixo; P3 a P6 sem impacto. Vereditos mantidos.
- **No plano:** a linha da versão; AC-01, AC-02 e AC-04 riscados nas lacunas; o "confiar no Assistente" de P1 com a medição (6 de 10).
- **Pendências:** #1096 (o PDDE no Assistente), a decisão do AC-05 e o deploy no LXC na volta.

### 2026-12-28 — Rodada AC (o Assistente do Censo): a v2.109

- **Rodada:** [avaliacoes/2026-12-28-rodada-ac.md](publicos/avaliacoes/2026-12-28-rodada-ac.md), modelo local, provedor remoto não avaliado. 4 de 10 respostas certas. Vereditos gerais mantidos.
- **No plano:** a linha da versão; AC-01 a AC-05 nas lacunas; o "confiar no Assistente" de P1 com os números da rodada.
- **Pendências:** as issues da rodada (OK do developer) e a decisão do AC-05.

### 2026-12-28 — Ciclo "os relatórios pela conta da rede" (#1092): a v2.108

- **Ciclo:** [ciclos/2026-12-28-relatorios-pela-rede.md](publicos/ciclos/2026-12-28-relatorios-pela-rede.md), PR #1094, nota técnica 399. P2 impacto alto; P1 médio; P5 baixo; P3, P4 e P6 sem impacto. Vereditos mantidos.
- **No plano:** a linha da versão; RT-03 riscado nas lacunas (entregue na v2.108). A rodada RT fica sem achado aberto.
- **Pendências:** o deploy no LXC na volta (banco e serviço analítico incluídos).

### 2026-12-28 — Ciclo "os relatórios na edição mais recente do IDEB" (#1091): a v2.107

- **Ciclo:** [ciclos/2026-12-28-relatorios-ideb-ultima-edicao.md](publicos/ciclos/2026-12-28-relatorios-ideb-ultima-edicao.md), PR #1093, nota técnica 398. P1 e P2 impacto alto; P3 e P4 baixo; P5 e P6 sem impacto. Vereditos mantidos.
- **No plano:** a linha da versão; RT-01 e RT-02 riscados nas lacunas (entregues na v2.107); RT-03 (#1092) segue como decisão do developer.
- **Pendências:** o deploy no LXC na volta, agora com o banco e o serviço analítico.

### 2026-12-28 — Rodada RT (os relatórios do território): a v2.106

- **Rodada:** [avaliacoes/2026-12-28-rodada-rt.md](publicos/avaliacoes/2026-12-28-rodada-rt.md), com os 18 relatórios gerados no serviço local (texto em modo de demonstração). Vereditos mantidos; a especialista geoespacial confirmou o RT-01.
- **Achados (issues só com o OK do developer):** RT-01 (atrapalha; P1, P2), o IDEB dos relatórios na edição 2023 fixa e em média das escolas, com o 2025 e o oficial na base; RT-02 (atrapalha; P2), a edição de cada IDEB na tabela das redes; RT-03 (lacuna; P2), os relatórios para a conta da rede. Issues: RT-01 e RT-02 → #1091, RT-03 → #1092.
- **No plano:** a linha da versão; as lacunas.

### 2026-12-28 — Ciclo "as crianças longe e as escolas sem coordenada" (#1087): a v2.105

- **Ciclo:** [ciclos/2026-12-28-longe-escolas-sem-coordenada.md](publicos/ciclos/2026-12-28-longe-escolas-sem-coordenada.md). Vereditos mantidos; P2 e P6 impacto médio; P3 baixo; P1, P4 e P5 sem impacto.
- **No plano:** a linha da versão; em P6, o "onde faltam creches" com o teto (Manaus, 137 de 311); o MV-01 riscado nas lacunas. A rodada MV fica sem achado aberto.
- **Pendências:** o deploy no LXC (~06/01) com doze PRs; FV-02 (decisão do developer).

### 2026-12-28 — Ciclo "o mercado da escola sem coordenada" (#1088): a v2.104

- **Ciclo:** [ciclos/2026-12-28-mercado-escola-sem-coordenada.md](publicos/ciclos/2026-12-28-mercado-escola-sem-coordenada.md). Vereditos mantidos; P3 impacto alto; P6 baixo; P1, P2, P4 e P5 sem impacto.
- **No plano:** a linha da versão; a pergunta nova em P3 ("e o mercado da minha escola sem o ponto no Censo?"), o MV-02 respondido e riscado nas lacunas; o MV-01 (#1087) segue aberto.
- **Pendências:** #1087; o deploy no LXC (~06/01) com onze PRs; FV-02 (decisão do developer).

### 2026-12-28 — Rodada MV (o mercado em volta da escola e do ponto): a v2.103

- **Rodada:** [avaliacoes/2026-12-28-rodada-mv.md](publicos/avaliacoes/2026-12-28-rodada-mv.md), com as rotas conferidas nas telas. Vereditos mantidos; a especialista geoespacial confirmou o MV-01.
- **Achados (issues abertas com o OK do developer: #1087 e #1088):** MV-01 (atrapalha; P6, P2), a conta das crianças longe da etapa não vê as escolas sem coordenada e não diz (Manaus, creche: 137 de 310 fora); MV-02 (atrapalha; P3), o mercado da escola sem coordenada (32% das privadas) para numa frase, sem o atalho para o mercado do ponto.
- **No plano:** a linha da versão; o "o que falta" de P3; as lacunas.

### 2026-12-27 — Ciclo "a rede estadual no ranking" (#1085): a v2.102

- **Ciclo:** [ciclos/2026-12-27-ranking-rede-estadual.md](publicos/ciclos/2026-12-27-ranking-rede-estadual.md). Vereditos mantidos; P4 e P5 impacto alto; P6 médio; P2 baixo; P1 e P3 sem impacto.
- **No plano:** a linha da versão; a pergunta nova em P4 e P5 ("onde a rede do estado entrega menos?"), com SP no ensino médio (225 redes estaduais por município, eram 3 municipais); o ET-01 riscado nas lacunas. Corrigido na v2.102: o item da rodada BU nas lacunas estava repetido e fora de ordem.
- **Pendências:** o deploy no LXC (~06/01) com dez PRs; FV-02 (decisão do developer).

### 2026-12-27 — Rodada ET (as telas do estado: o mapa da UF, o fluxo e o ranking de redes): a v2.101

- **Rodada:** [avaliacoes/2026-12-27-rodada-et.md](publicos/avaliacoes/2026-12-27-rodada-et.md), com as rotas conferidas nas telas (a lição da BU). Vereditos mantidos; a especialista geoespacial, sem achado no mapa.
- **Achado (issue aberta com o OK do developer: #1085):** ET-01 (atrapalha; P4, P5, P6), o ranking de redes compara só as municipais: no ensino médio, 6 no Brasil e 3 em SP, contra 18,5 mil escolas estaduais.
- **No plano:** a linha da versão; o "o que falta" de P4, P5 e P6.

### 2026-12-27 — Ciclo "a escola paralisada ou extinta" (#1081): a v2.100

- **Ciclo:** [ciclos/2026-12-27-escola-fora-de-funcionamento.md](publicos/ciclos/2026-12-27-escola-fora-de-funcionamento.md). Vereditos mantidos; P4, P5 e P6 impacto médio; P1, P2 e P3 baixo.
- **Versão:** v2.100, menor depois da v2.99 (a tese, os públicos e a receita não mudaram: não é v3.0).
- **No plano:** a linha da versão; BU-01 entregue, com a correção da rodada (a busca pública já filtrava; o caminho era a sugestão, os links e o INEP digitado). A rodada BU fica sem achado aberto.
- **Pendência:** FV-02; o deploy no LXC na volta.

### 2026-12-27 — Ciclo "o contexto do IDEB sem espera nas capitais" (#1082): a v2.99

- **Ciclo:** [ciclos/2026-12-27-contexto-ideb-cache.md](publicos/ciclos/2026-12-27-contexto-ideb-cache.md). Vereditos mantidos; P2 e P4 impacto médio; P5 e P6 baixo.
- **No plano:** a linha da versão; BU-02 entregue; BU-01 (#1081) segue aberta.
- **Pendência:** #1081; FV-02; o deploy no LXC na volta.

### 2026-12-27 — Rodada BU (os caminhos públicos: a busca, o perfil e o contexto do IDEB): a v2.98

- **Rodada:** [avaliacoes/2026-12-27-rodada-bu.md](publicos/avaliacoes/2026-12-27-rodada-bu.md), rotas públicas medidas na base local (LXC fora); sai do fio "até que mês". Vereditos mantidos.
- **Achados (issues abertas com o OK do developer: #1081 e #1082):** BU-01 (atrapalha; P4, P5, P6), a escola paralisada ou extinta na busca leva a "Escola não encontrada" (16% das escolas da base); BU-02 (atrapalha; P2, P4), o contexto do IDEB das capitais leva de 8 a 11 s, todas as vezes.
- **No plano:** a linha da versão; o "o que falta" de P2, P4, P5 e P6.

### 2026-12-27 — Ciclo "o mês do PDDE nas redes não municipais" (#1079): a v2.97

- **Ciclo:** [ciclos/2026-12-27-rede-pdde-mes-da-carga.md](publicos/ciclos/2026-12-27-rede-pdde-mes-da-carga.md). Vereditos mantidos; P2 e P5 impacto médio; os demais sem impacto.
- **No plano:** a linha da versão; ES-01 entregue.
- **Pendência:** FV-02; o deploy no LXC na volta.

### 2026-12-27 — Rodada ES (o PDDE da escola no ano aberto e o mês da rede estadual): a v2.96

- **Rodada:** [avaliacoes/2026-12-27-rodada-es.md](publicos/avaliacoes/2026-12-27-rodada-es.md), código e base local (LXC fora). Vereditos mantidos.
- **Achado (issue só com o OK do developer):** ES-01 (atrapalha; P2, P5), o mês do PDDE nas redes não municipais vem do último pagamento (2024 fechado aparece "até <mês>" em 64% das redes estaduais por município).
- **No plano:** a linha da versão; o "o que falta" de P2 e P5 com ES-01.

### 2026-12-27 — Ciclo "o ano aberto no painel do PDDE da escola" (#1077): a v2.95

- **Ciclo:** [ciclos/2026-12-27-pdde-escola-ano-aberto.md](publicos/ciclos/2026-12-27-pdde-escola-ano-aberto.md). Vereditos mantidos; P1 impacto alto; P2 baixo; P3 a P6 sem impacto.
- **No plano:** a linha da versão; GP-01 entregue; o "o que falta" de P1 sem o GP-01.
- **Pendência:** FV-02; o deploy no LXC na volta.

### 2026-12-27 — Rodada GP (o ano aberto no PDDE, da página pública à escola): a v2.94

- **Rodada:** [avaliacoes/2026-12-27-rodada-gp.md](publicos/avaliacoes/2026-12-27-rodada-gp.md), código e base local (LXC fora). Vereditos mantidos.
- **Achado (issue só com o OK do developer):** GP-01 (atrapalha; P1), o ano aberto no painel do PDDE da escola (a frase da inconstância e o "por aluno" incluem o ano que não acabou).
- **No plano:** a linha da versão; o "o que falta" de P1 com GP-01.

### 2026-12-27 — Ciclo "o ano aberto no PDDE da página pública" (#1075): a v2.93

- **Ciclo:** [ciclos/2026-12-27-pdde-ano-aberto.md](publicos/ciclos/2026-12-27-pdde-ano-aberto.md). Vereditos mantidos; P4, P5 e P6 impacto médio; P2 baixo; P1 e P3 sem impacto.
- **No plano:** a linha da versão; PU-01 entregue no passo 4g.
- **Pendência:** FV-02; o deploy no LXC na volta.

### 2026-12-26 — Rodada PU (o ano aberto na página pública e os anos dos arquivos): a v2.92

- **Rodada:** [avaliacoes/2026-12-26-rodada-pu.md](publicos/avaliacoes/2026-12-26-rodada-pu.md), base local (LXC fora). Vereditos mantidos.
- **Achado (issue só com o OK do developer):** PU-01 (atrapalha; P4, P5, P6), o ano aberto na seção do PDDE por rede da página pública.
- **No plano:** a linha da versão; o passo 4g com a rodada.

### 2026-12-26 — Ciclo "o ano aberto na página pública e os anos dos arquivos" (#1071, #1072): a v2.91

- **Ciclo:** [ciclos/2026-12-26-ano-aberto-e-anos-dos-arquivos.md](publicos/ciclos/2026-12-26-ano-aberto-e-anos-dos-arquivos.md). Vereditos mantidos; P4, P5 e P6 impacto médio; P2 baixo; P1 e P3 sem impacto.
- **No plano:** a linha da versão; MD-01 e MD-02 entregues no passo 4g; o deploy no ambiente hospedado segue pendente.
- **Pendência:** FV-02 (decisão do developer); o deploy no LXC na volta.

### 2026-12-26 — Rodada MD (os repasses até o mês e a fonte dos repasses): a v2.90

- **Rodada:** [avaliacoes/2026-12-26-rodada-md.md](publicos/avaliacoes/2026-12-26-rodada-md.md), medida na base local (LXC fora). Vereditos mantidos.
- **Achados (issues só com o OK do developer):** MD-01 (atrapalha; P4, P5, P6), o ano aberto dos repasses na página pública do dinheiro do município; MD-02 (detalhe; P4), de que anos são os arquivos no cartão de `/fontes`.
- **No plano:** a linha da versão; o "o que falta" de P4, P5 e P6 com MD-01; o passo 4g com a rodada.

### 2026-12-26 — Ciclo "a licença e os arquivos dos repasses em /fontes" (#1068): a v2.89

- **Ciclo:** [ciclos/2026-12-26-fontes-repasses.md](publicos/ciclos/2026-12-26-fontes-repasses.md). Vereditos mantidos; P4 impacto médio; P2, P5 e P6 baixo; P1 e P3 sem impacto.
- **No plano:** a linha da versão; o passo 4g com o TR-02 entregue; o ambiente hospedado fora por ~12 dias (desde 25/12), com o deploy pendente.
- **Pendência:** FV-02 (decisão do developer); o deploy no LXC na volta.

### 2026-12-24 — Ciclo "os repasses dizem até que mês vão" (#1067): a v2.88

- **Ciclo:** [ciclos/2026-12-24-repasses-ate-o-mes.md](publicos/ciclos/2026-12-24-repasses-ate-o-mes.md). Vereditos mantidos; P2 e P5 impacto médio; P1, P3, P4 e P6 sem impacto.
- **No plano:** a linha da versão; em P5, o TR-01 respondido; o passo 4g com o TR-01 entregue.
- **Pendência:** #1068 (TR-02); FV-02 (decisão do developer).

### 2026-12-23 — Rodada TR (o ciclo dos repasses como entregue): a v2.87

- **Rodada:** [avaliacoes/2026-12-23-rodada-tr.md](publicos/avaliacoes/2026-12-23-rodada-tr.md). Vereditos mantidos (P1, P2, P4, P5); P3 e P6 não se aplicam.
- **No plano:** a linha da versão; em P5, o mês dos repasses do ano corrente (TR-01); o passo 4g.
- **Pendência:** as issues TR-01 e TR-02 só com o OK do developer; FV-02 (decisão).

### 2026-12-23 — Ciclo "os repasses de 2024 e 2026 e o mapa dos vídeos" (#1063, #1064): a v2.86

- **Ciclo:** [ciclos/2026-12-23-repasses-e-mapa-dos-videos.md](publicos/ciclos/2026-12-23-repasses-e-mapa-dos-videos.md). Vereditos mantidos; P5 impacto alto; P2 médio; P1 e P4 baixo; P3 e P6 sem impacto.
- **No plano:** a linha da versão; P5 com os repasses do ano analisado (FV-01 resolvido); o passo 4f com FV-01 e FV-03 entregues.
- **Pendência:** FV-02 (decisão do developer); o e-mail da plataforma no piloto.

### 2026-12-23 — Rodada FV (o ciclo de 23/12 como entregue): a v2.85

- **Rodada:** [avaliacoes/2026-12-23-rodada-fv.md](publicos/avaliacoes/2026-12-23-rodada-fv.md). Vereditos mantidos (P1, P2, P5); P3, P4 e P6 não se aplicam.
- **No plano:** a linha da versão; em P5, os repasses de 2024 e 2026 que faltam (FV-01); o passo 4f.
- **Pendência:** o OK de download dos repasses (FV-01); a decisão de onde os vídeos ficam até o canal (FV-02); as issues FV-01 (a falha de 14/10) e FV-03 só com o OK.

### 2026-12-23 — Ciclo "o dinheiro no ano de referência e os demos" (#1060): a v2.84

- **Ciclo:** [ciclos/2026-12-23-demos-e-dinheiro-do-ano.md](publicos/ciclos/2026-12-23-demos-e-dinheiro-do-ano.md). Vereditos mantidos; P1, P2 e P5 impacto médio; P3 baixo; P4 e P6 sem impacto.
- **No plano:** a linha da versão; P5 com o dinheiro do ano analisado; a §6.1 com os 20 demos e a regra do demo por funcionalidade (decisão do developer); o passo 4e com o SV-02 entregue.
- **Pendência:** o e-mail da plataforma no ambiente do piloto; o canal no YouTube espera 95% das funcionalidades com demo.

### 2026-12-23 — Decisão do developer: os servidores públicos do Overpass (a v2.83)

- **Decisão (developer, 23/12):** manter os servidores públicos do Overpass como decisão final; sem servidor próprio (SV-01).
- **No plano:** a linha da versão; a §9 com o risco aceito por decisão do developer; o passo 4e com a decisão e a issue #1060 (SV-02).
- **Pendência:** #1060; o e-mail da plataforma no ambiente do piloto.

### 2026-12-23 — Rodada SV (a rodada AR como entregue): a v2.82

- **Rodada:** [avaliacoes/2026-12-23-rodada-ar-entregue.md](publicos/avaliacoes/2026-12-23-rodada-ar-entregue.md). Vereditos mantidos (P1, P2, P5); P3, P4 e P6 não se aplicam.
- **No plano:** a linha da versão; a medida dos servidores alternativos (caíram junto e voltaram depois do de sempre); o próximo passo 4e, com a decisão do servidor Overpass próprio e o SV-02.
- **Pendência:** a decisão do developer sobre o servidor próprio (SV-01); a issue SV-02 só com o OK; o e-mail da plataforma no ambiente do piloto.

### 2026-12-23 — Ciclo "o ano do dinheiro no documento do conselho" (#1056): a v2.81

- **Ciclo:** [ciclos/2026-12-23-conselho-ano-dinheiro.md](publicos/ciclos/2026-12-23-conselho-ano-dinheiro.md), nota técnica 384, PR #1059.
- **No plano:** a linha da versão; o passo 4d dado como entregue (a rodada AR inteira).
- **Pendência:** a decisão sobre o servidor Overpass próprio; o e-mail da plataforma no ambiente do piloto; uma nova rodada para avaliar a AR como entregue.

### 2026-12-23 — Ciclo "os servidores do mapa em ordem" (#1055): a v2.80

- **Ciclo:** [ciclos/2026-12-23-overpass-servidores.md](publicos/ciclos/2026-12-23-overpass-servidores.md), nota técnica 383, PR #1058.
- **No plano:** a linha da versão; a pergunta da P1 "por que o mapa ficou um dia sem funcionar?" respondida em parte; a §9 com a mitigação entregue e o achado da validação (os servidores públicos caem juntos); a proposta de um servidor próprio, decisão do developer.
- **Pendência:** #1056; a decisão sobre o servidor próprio; o e-mail da plataforma no ambiente do piloto.

### 2026-12-22 — Ciclo "os convites vencidos no painel da rede" (#1054): a v2.79

- **Ciclo:** [ciclos/2026-12-22-painel-convites-vencidos.md](publicos/ciclos/2026-12-22-painel-convites-vencidos.md), nota técnica 382, PR #1057.
- **No plano:** a linha da versão; a pergunta da P2 "o que pede ação hoje?" marcada respondida; o passo 4d com AR-01 entregue.
- **Pendência:** #1055, #1056; o e-mail da plataforma no ambiente do piloto.

### 2026-12-22 — Rodada AR (a rodada CV como entregue): a v2.78

- **Rodada:** [avaliacoes/2026-12-22-rodada-cv-entregue.md](publicos/avaliacoes/2026-12-22-rodada-cv-entregue.md). Vereditos mantidos (P1, P2, P5); P3, P4 e P6 não se aplicam.
- **No plano:** a linha da versão; o risco do serviço de mapas corrigido na §9 (não era o tamanho da consulta; ~19 h fora do ar); duas perguntas novas em "o que falta" (P2, AR-01; P1, AR-02); o próximo passo 4d.
- **Pendência:** as issues AR-01 a AR-03 só com o OK do developer; o e-mail da plataforma no ambiente do piloto.

### 2026-12-22 — Ciclo "o ano de referência no documento do conselho" (#1050): a v2.77

- **Ciclo:** [ciclos/2026-12-22-conselho-ano.md](publicos/ciclos/2026-12-22-conselho-ano.md), nota técnica 381, PR #1053.
- **No plano:** a linha da versão; a pergunta da P5 "as escolas fizeram a autoavaliação no ano que passou?" marcada respondida; o passo 4c dado como entregue (a rodada CV inteira).
- **Pendência:** a medida de São Paulo; o e-mail da plataforma no ambiente do piloto; uma nova rodada para avaliar a CV como entregue.

### 2026-12-22 — Ciclo "as mensagens da diretora em palavras" (#1049): a v2.76

- **Ciclo:** [ciclos/2026-12-22-mensagens-diretora.md](publicos/ciclos/2026-12-22-mensagens-diretora.md), nota técnica 380, PR #1052.
- **No plano:** a linha da versão; a pergunta da P1 "o que eu faço quando a busca do entorno falha?" marcada respondida; o próximo passo 4c com CV-03 e CV-04 entregues.
- **Pendência:** #1050; a medida de São Paulo; o e-mail da plataforma no ambiente do piloto.

### 2026-12-22 — Ciclo "o convite vencido e o reenvio em lote" (#1048): a v2.75

- **Ciclo:** [ciclos/2026-12-22-convite-vencido.md](publicos/ciclos/2026-12-22-convite-vencido.md), nota técnica 379, PR #1051.
- **No plano:** a linha da versão; a pergunta da P2 "quem não entrou depois de uma semana?" marcada respondida; o próximo passo 4c com o CV-01 entregue.
- **Pendência:** #1049 e #1050; a medida de São Paulo; o e-mail da plataforma no ambiente do piloto.

### 2026-12-22 — Rodada CV (a rodada OE como entregue): a v2.74

- **Rodada:** [avaliacoes/2026-12-22-rodada-oe-entregue.md](publicos/avaliacoes/2026-12-22-rodada-oe-entregue.md). Vereditos mantidos (P1, P2, P5); P3, P4 e P6 não se aplicam.
- **No plano:** a linha da versão; três perguntas novas em "o que falta" (P2: quem não entrou depois de uma semana, CV-01; P5: a autoavaliação do ano que passou, CV-02; P1: o que fazer quando a busca do entorno falha, CV-03 e CV-04); o próximo passo 4c.
- **Pendência:** as issues CV-01 a CV-04 só com o OK do developer; a medida de São Paulo quando o Overpass estabilizar; o e-mail da plataforma no ambiente do piloto.

### 2026-12-22 — Ciclo "os ajustes da rodada OE" (#1044): a v2.73

- **Ciclo:** [ciclos/2026-12-22-ajustes-oe.md](publicos/ciclos/2026-12-22-ajustes-oe.md), nota técnica 378, PR #1047.
- **No plano:** a linha da versão; a pergunta da P1 "posso confiar no mapa do entorno sem saber da opção?" marcada respondida; a rodada OE fechada no próximo passo 4b; o risco do serviço de mapas público (Overpass instável; a busca de 1 km em cidade densa falha).
- **Pendência:** a medida de São Paulo quando o Overpass estabilizar; o e-mail da plataforma no ambiente do piloto; a próxima frente (decisão do developer).

### 2026-12-21 — Ciclo "a autoavaliação no documento do conselho" (#1043): a v2.72

- **Ciclo:** [ciclos/2026-12-21-autoavaliacao-conselho.md](publicos/ciclos/2026-12-21-autoavaliacao-conselho.md), nota técnica 377, PR #1046.
- **No plano:** a linha da versão; a pergunta da P5 "as escolas fizeram a autoavaliação participativa (PNE 7.4)?" marcada respondida; o próximo passo 4b com o OE-02 entregue.
- **Pendência:** #1044; o e-mail da plataforma no ambiente do piloto.

### 2026-12-21 — Ciclo "o convite das escolas em lote" (#1042): a v2.71

- **Ciclo:** [ciclos/2026-12-21-convite-em-lote.md](publicos/ciclos/2026-12-21-convite-em-lote.md), nota técnica 376, PR #1045.
- **No plano:** a linha da versão; a pergunta da P2 "como ponho as escolas da rede no EduMaps?" marcada respondida; o próximo passo 4b com o OE-01 entregue.
- **Pendência:** o e-mail da plataforma configurado no ambiente do piloto (decisão e ação da administração); #1043 e #1044 da rodada OE.

### 2026-12-21 — Rodada OE (o próximo ciclo da gestão como entregue): a v2.70

- **Rodada:** [avaliacoes/2026-12-21-ciclo-op-entregue.md](publicos/avaliacoes/2026-12-21-ciclo-op-entregue.md).
- **No plano:** a linha da versão; três perguntas novas no "o que falta" da P1 (OE-03), da P2 (OE-01) e da P5 (OE-02); no próximo passo 4b, o convite em lote antes do piloto da P2 (30 a 80 escolas). Os vereditos ficam mantidos.
- **Pendência:** a decisão do developer sobre as issues da rodada (recomendado: OE-01 primeiro).

### 2026-12-21 — Ciclo "o Indique na escola, o mapa do entorno e a página do dinheiro" (#1033, #1028, #1024): a v2.69

- **Ciclo:** [ciclos/2026-12-21-indique.md](publicos/ciclos/2026-12-21-indique.md), nota técnica 375, PRs #1039 a #1041.
- **No plano:** a linha da versão; duas perguntas respondidas (a P1, a autoavaliação e o plano; a P2, o que as escolas tiraram dela); a §3.3 com 58 capacidades; o risco "desempenho no volume real" sem a pendência do dinheiro; a rodada OP fechada no próximo passo. **Corrigido na v2.69:** os cabeçalhos do plano e dos públicos diziam v2.67.
- **Pendência:** a autorização da Ação Educativa, se o developer quiser as perguntas do caderno na tela; os outros volumes do Indique; a próxima frente depois da rodada OP (decisão do developer).

### 2026-12-21 — Ciclo "o Telegram e o WhatsApp da rede" (#1032): a v2.68

- **Ciclo:** [ciclos/2026-12-21-whatsapp-telegram.md](publicos/ciclos/2026-12-21-whatsapp-telegram.md), nota técnica 374, PRs #1037 e #1038.
- **No plano:** a linha da versão; no "o que falta" da P1 e da P2, o aviso fora do EduMaps e o gasto da rede com o WhatsApp passam a respondidos; o risco "custo do WhatsApp" fica com a mitigação feita. **Corrigido na v2.68:** a §3.3 dizia 51 funcionalidades (são 57).
- **Pendência:** o Indique (#1033); a conta da Meta e os modelos aprovados como passo do piloto da P2; conferir a estimativa contra a fatura da Meta.

### 2026-12-21 — Ciclo "os pedidos da rede" (#1031): a v2.67

- **Ciclo:** [ciclos/2026-12-21-pedidos-da-rede.md](publicos/ciclos/2026-12-21-pedidos-da-rede.md), nota técnica 373, PR #1036.
- **No plano:** a linha da versão; no "o que falta" da P1 e da P2, os pedidos da rede passam a respondidos. A confirmação das contas das escolas entra como passo do piloto da P2.
- **Pendência:** o WhatsApp (#1032, a rede paga) e o Indique (#1033).

### 2026-12-21 — Ciclo "a conferência do Censo" (#1030): a v2.66

- **Ciclo:** [ciclos/2026-12-21-conferencia-censo.md](publicos/ciclos/2026-12-21-conferencia-censo.md), nota técnica 372, PR #1035.
- **No plano:** a linha da versão; no "o que falta" da P1, "o Censo deste ano vai sair certo?" passa a respondido, com as turmas e a gestão comparadas como pendência.
- **Pendência:** os pedidos da rede (#1031), a prioridade da P2.

### 2026-12-21 — Ciclo "o calendário" (#1029): a v2.65

- **Ciclo:** [ciclos/2026-12-21-calendario.md](publicos/ciclos/2026-12-21-calendario.md), nota técnica 371, PR #1034.
- **No plano:** a linha da versão; no "o que falta" da P1, "o que vence este mês?" passa a respondido e fica a conferência do Censo (#1030).
- **Pendência:** os pedidos da rede (#1031), a prioridade da P2.

### 2026-12-20 — Ciclo "a folha do LXC" (#1024 a #1026): a v2.64

- **Ciclo:** [ciclos/2026-12-20-folha-lxc.md](publicos/ciclos/2026-12-20-folha-lxc.md), nota técnica 370, PR #1027.
- **No plano:** a linha da versão; o risco "Desempenho no volume real" com o que já abre e o que falta; o parágrafo da P5 em públicos-alvo (duas das três rotas corrigidas).
- **Pendência:** a #1024 (o dinheiro de uma capital leva 26 s); a AN-12 da P5 pode ser reavaliada.

### 2026-12-20 — Decisão: a rede paga o WhatsApp: a v2.63

- **Decisão do developer (20/12), OP-06:** a rede paga a mensagem, pelo número dela. No plano: a linha da versão, o risco "Custo do WhatsApp" rebaixado a baixo, o item 4a da §11 e o "o que falta" da P2.
- **Pendência:** mostrar à secretaria o gasto da rede quando o envio existir.

### 2026-12-20 — Rodada OP, o próximo ciclo da gestão: a v2.62

- **Rodada:** [avaliacoes/2026-12-20-proximo-ciclo-gestao.md](publicos/avaliacoes/2026-12-20-proximo-ciclo-gestao.md) (proposta do developer, dez frentes; simulação).
- **No plano:** uma linha em "O que mudou"; o "o que falta" da P1 (o calendário e a conferência do Censo) e da P2 (os pedidos da rede); o risco "Custo do WhatsApp" na §9; o item 4a da §11.
- **Proposta, não decisão:** a ordem calendário → Censo → pedidos da rede; fora do ciclo a equipe, as ocorrências com aluno, a comunidade e o offline.
- **Pendências:**
  - a decisão do developer sobre OP-01 a OP-08;
  - quem paga a mensagem do WhatsApp (OP-06).

### 2026-12-19 — A revisão de UX por público (#1008 a #1015): a v2.61

- **Ciclo:** [ciclos/2026-12-19-revisao-ux.md](publicos/ciclos/2026-12-19-revisao-ux.md); nota técnica 369.
- **No plano:** uma linha em "O que mudou"; a dimensão "Usabilidade" na §3.3; a síntese dos públicos cita a revisão e as #1024 a #1026 da P5.
- **Corrigido na v2.61:** o rodapé de `publicos-alvo.md` dizia v2.16, de 11/12.
- **Decisões do developer, registradas:** começar pela base visual nova; as rotas de edição podem mudar; a frase-resposta no frontend, sem rota nova.
- **Pendências:**
  - uma rodada de personas sobre as páginas revistas (os vereditos ficaram mantidos sem avaliação);
  - #1024 a #1026 (o dinheiro e o piso no ambiente hospedado).

### 2026-12-18 — Fecha a rodada GM (#1002 a #1004): a v2.60

- **Ciclo:** [ciclos/2026-12-18-gm-indica-e-conselho.md](publicos/ciclos/2026-12-18-gm-indica-e-conselho.md); nota técnica 368.
- **No plano:** uma linha em "O que mudou"; o "o que falta" da P1 deixa de citar o GM-06.
- **Decisões do developer, registradas:** "a rede indica", sem efeito de carreira; as retiradas vão ao documento do conselho, só em totais.
- **Pendências:**
  - conferir com um conselho real se os totais bastam;
  - cadastrar as ofertas conferidas da trilha.

### 2026-12-18 — Ciclo da rodada GM (#998, #999): a v2.59

- **Ciclo:** [ciclos/2026-12-18-gm-filtro-e-trilha.md](publicos/ciclos/2026-12-18-gm-filtro-e-trilha.md); nota técnica 367.
- **No plano:**
  - uma linha em "O que mudou";
  - no "o que falta" da P1, a trilha resolvida (GM-04, GM-05) e o GM-01 fora da lista.
- **Pendências:** o GM-03 e o GM-06 (decisão do developer); cadastrar as primeiras ofertas da trilha.

### 2026-12-18 — Rodada GM (a gestão e o Mural, como entregues): a v2.58

- **Rodada:** [avaliação](publicos/avaliacoes/2026-12-18-gestao-e-mural-entregues.md). Vereditos mantidos: P1 adotaria, P2 em piloto, P5 com ressalva.
- **No plano:** uma linha em "O que mudou"; no "o que falta" da P1, a trilha (GM-04 a GM-06) e a foto com o nome da escola (GM-01).
- **Pendências:** a decisão do developer sobre GM-01 a GM-07; cadastrar as primeiras ofertas da trilha.

### 2026-12-18 — Ciclo "a trilha de formação em gestão": a v2.57

- **Ciclo:** #993 (PR #997) e #996 (um teste), nota técnica 366, [`ciclos/2026-12-18-trilha-formacao.md`](publicos/ciclos/2026-12-18-trilha-formacao.md).
- **No plano:**
  - P1: "onde faço as 80 horas?" respondida, com a ressalva de que o catálogo nasce vazio;
  - P2: a pergunta da formação da rede;
  - "O que mudou" ganha uma linha;
  - vereditos mantidos.
- **Pendências:** cadastrar as primeiras ofertas conferidas (a administração); a #994.

### 2026-12-18 — Ciclo "a gestão da escola no Censo": a v2.56

- **Ciclo:** #992 (PR #995), nota técnica 365, [`ciclos/2026-12-18-gestao-no-censo.md`](publicos/ciclos/2026-12-18-gestao-no-censo.md).
- **No plano:**
  - P1: uma pergunta nova respondida ("tenho a formação em gestão que as outras diretoras têm?"); o "o que falta" da rodada PD marca o diagnóstico como respondido.
  - P2: a pergunta do agregado da rede.
  - "O que mudou" ganha uma linha.
  - Vereditos mantidos.
- **Pendências:** a trilha curta (#993) e a literatura (#994).

### 2026-12-18 — Decisão do developer sobre a rodada PD: a v2.55

- O plano de desenvolvimento é só da diretora; o EduMaps não atende ao PDI imposto pela rede. O índice de capacidade gestora mantém a via de acesso.
- Issues: #992 (a gestão da escola no Censo), #993 (a trilha curta) e #994 (a literatura, antes do plano privado e do primeiro ano no cargo).
- **No plano:** "O que mudou" e o "o que falta" da P1.

### 2026-12-18 — Rodada PD (PDI, trilha e onboarding do gestor): a v2.54

- **Rodada:** proposta do developer, foco na P1 ([avaliação](publicos/avaliacoes/2026-12-18-pdi-trilha-onboarding.md)).
  - O diagnóstico do Censo e a trilha curta: adotaria.
  - O plano de desenvolvimento: com ressalvas, só se for privado da diretora.
  - O onboarding pela via de acesso: não adotaria.
  - A P2 quer a trilha da rede e o agregado.
- **No plano:** uma linha em "O que mudou" e, em públicos-alvo, a pergunta nova da P1 no "o que falta". Proposta, não decisão.
- **Pendências:** a decisão do developer sobre PD-01 a PD-06 (o plano só da diretora ou também o PDI da rede; o índice de capacidade gestora com a via de acesso); a literatura sobre a formação e a indução de diretores.

### 2026-12-18 — Ciclo "os textos da imagem no Mural": a v2.53

- **Ciclo:** #986 (PR #991, merge com o OK do developer; nota técnica 364; [ciclo](publicos/ciclos/2026-12-18-mural-textos-imagem.md)). O texto da imagem recusa os cargos de autoridade (o órgão passa); a galeria leva o selo e a data "informada pela escola"; o leitor de tela lê a descrição uma vez. A rodada PE fica sem achado aberto.
- **Vereditos mantidos.** P2 impacto médio; P1, P5 e P6 baixo; P3 e P4 sem impacto.
- **No plano:** uma linha em "O que mudou"; §3.3 com os testes (305 arquivos e 3.048 no backend); o risco "Imagem no Mural" sem a ressalva da PE-04 (resta o nome próprio sem o cargo).
- **Pendência:** as áreas do Mapa das OSCs (OS-01), à espera da consulta ao Ipea pelo developer.

### 2026-12-18 — Ciclo "as associações nas Relações institucionais": a v2.52

- **Ciclo:** #989 (PR #990, merge com o OK do developer; nota técnica 363; [ciclo](publicos/ciclos/2026-12-18-associacoes-nas-relacoes.md)).
  - A busca das associações perto da escola sai do cartão do PDDE e vai às Relações, para qualquer escola, com o nome e a área, pela distância e sem nota.
  - Um clique registra a associação (com o CNPJ, só o dado institucional) e abre a relação de parceria, que vai ao Mural sem redigitar. A medida OS-09 fica só para a escola.
- **Vereditos mantidos.** P1 impacto alto; P6 médio; P2 e P5 baixo; P3 e P4 sem impacto.
- **No plano:** uma linha em "O que mudou"; §3.3 com os testes (304 arquivos e 3.023 no backend); em públicos-alvo, a pergunta da oficina da P1 ganha a v2.52.
- **Pendências:** a #986 (PE-04 a PE-06); as áreas do Mapa das OSCs (OS-01) seguem dependendo da consulta ao Ipea.

### 2026-12-18 — Ciclo "a retirada de imagem e a fila da rede": a v2.51

- **Ciclo:** #984 e #985 (PRs #987 e #988, merge com o OK do developer; nota técnica 362; [ciclo](publicos/ciclos/2026-12-18-mural-retirada-e-fila.md)).
  - A revisão vale: a foto mantida segue no ar nos pedidos seguintes, e o painel avisa a diretora (PE-01, PE-02).
  - O quadro da secretaria abre pela fila: 3 consultas em 21 ms com 1.300 imagens, em vez de 1.301 em 286 ms (PE-03).
- **Vereditos mantidos.** P1 e P2 com impacto médio; P5 baixo; P3, P4 e P6 sem impacto.
- **No plano:** uma linha em "O que mudou"; §3.3 com os testes (303 arquivos e 3.006 testes no backend); o risco "Imagem no Mural" com PE-01 e PE-02 resolvidos.
- **Pendência:** a #986 (os textos da imagem: PE-04 a PE-06).

### 2026-12-17 — Rodada PE (a personalização do Mural entregue): a v2.50

- **Rodada PE:** confere o entregue nas #980 e #981 contra a PZ. Oito dos dez achados atendidos. Achados novos: PE-01 (a imagem revisada cai de novo a cada pedido), PE-02 (a diretora não é avisada da foto fora do ar), PE-03 (o quadro da rede em escala), PE-04 (o nome de autoridade na legenda); PE-05 e PE-06 são detalhe.
- **Vereditos:** P1 de "com ressalvas" para **adotaria**; P2 em piloto (mantido, condição atendida em parte); P3, P5 e P6 com ressalva (mantido); P4 não se aplica.
- **No plano:** uma linha em "O que mudou"; no risco "Imagem no Mural", o abuso da retirada e a foto que some sem aviso.
- **Decisão do developer (17/12):** a imagem revisada fica no ar nos pedidos seguintes (PE-01); issues #984, #985 e #986 abertas. Sem nova versão do plano: é regra de produto, já descrita na v2.50.

### 2026-12-17 — Ciclo "a personalização do Mural": a v2.49

- **O que mudou:** a foto da escola, os links das redes sociais e a galeria ligada às publicações, sem pessoa identificável, com a retirada sem login e o controle da secretaria (#980, #981; PRs #982, #983; nota técnica 361).
- **No plano:** uma linha em "O que mudou"; o risco "Imagem no Mural" passa de proposta a mitigado no produto (resta a declaração falsa); os vídeos do Mural passam a 10; a resposta da P1 ganha a foto e a galeria. O inventário de capacidades não muda (51): é parte do Mural.
- **Por público:** P1 alto; P2 médio; P5 e P6 baixo; P3 e P4 sem impacto. Vereditos mantidos.
- **Pendências da v2.48, resolvidas:** as quatro decisões da rodada PZ (confirmadas pelo developer e implementadas).
- **Pendências:** o número de testes do frontend no sumário (não recontado nesta passada).

### 2026-12-17 — Rodada PZ (a personalização do Mural) e a decisão do canal: a v2.48

- **Decisão do developer:** o canal no YouTube fica para o futuro, com planejamento cuidadoso e vídeos cobrindo 95% das funcionalidades antes de abrir.
- **Rodada PZ:** a foto da escola, a galeria e os links das redes sociais. Vereditos: P1 com ressalvas (bloqueio: aluno identificável, PZ-01); P2 em piloto com condição (bloqueio: promoção pessoal, PZ-02); P3, P5 e P6 com ressalva; P4 não se aplica.
- **No plano:** uma linha em "O que mudou"; no go-to-market, o canal com a condição dos 95%; nos riscos, a foto de criança sem autorização num piloto.
- **Pendências:** as quatro decisões da rodada (aluno identificável, retirada, ordem das issues, domínios).

### 2026-12-17 — Ciclo "os vídeos de demonstração do Mural": a v2.47

- **O que mudou:** oito vídeos narrados do Mural, com legendas e dados fictícios, gerados por testes que validam cada fluxo (#974, #975, #978; PRs #976, #977, #979; nota técnica 360).
- **No plano:** uma linha em "O que mudou" e, no go-to-market (§8, Fase 1), os vídeos como material do piloto da P2. O inventário de capacidades não muda (51): os demos são ferramenta de teste e de material, não funcionalidade.
- **Por público:** P2 médio (o vídeo do lado da rede, a condição da rodada VD); P1, P5 e P6 baixo; P3 e P4 sem impacto. Vereditos mantidos.
- **Pendências:**
  - o canal no YouTube e a publicação de cada vídeo (decisão do developer; o marketing do plano segue histórico até ele pedir);
  - a pronúncia das siglas, que precisa de ouvido humano.

### 2026-12-17 — Rodada VD (vídeos de demonstração): sem versão nova

- **O que se avaliou:** a proposta de testes E2E que gravam vídeos para o canal do EduMaps no YouTube.
- **No plano:** nada muda por ora. Os vereditos são os mesmos, e o canal e a publicação são decisão do developer (o plano trata o marketing como histórico até ele pedir). Se o developer decidir pelo canal, entra em §8 (go-to-market) como material do piloto da P2.
- **O que pedi à rodada:** dado fictício nos vídeos (escola, município e gestora) e o aviso de demonstração.
- Consolidação em [`publicos/avaliacoes/2026-12-17-demos-em-video.md`](publicos/avaliacoes/2026-12-17-demos-em-video.md).

### 2026-12-17 — Ciclo "o Mural Público da Escola": a v2.45

- **O que mudou:** o épico #962 (issues #953 a #961, PRs #965 a #973, cada merge com o OK do developer). A escola publica para as famílias, com a prévia e sob o selo de autodeclarado, parte do que já registra; a secretaria vê, suspende e liga o modo período eleitoral.
- **No plano:**
  - "o que falta" de P1, P2 e P5 marcado como respondido;
  - perguntas novas em P1 e a nota da pauta em P6;
  - §3.1 com o Mural na escola e na rede;
  - §3.3, §6.1 e o sumário com 51 funcionalidades e os testes (2.943 / 1.947);
  - o próximo passo de ver as telas com login inclui o Mural e a consulta ao jurídico.
- **Corrigido na v2.45:**
  - o plano contava 50 funcionalidades; com o Mural, que entrou na v2.43, eram 51;
  - o cabeçalho do `business-plan.md` dizia v2.23, de 14/12.
- **Por público:** P1 e P2 alto, com as condições da rodada MP atendidas; P5 médio; P3 e P6 baixo; P4 sem impacto. Vereditos mantidos.
- **Pendências:**
  - ~~as propostas do Mural~~: confirmadas pelo developer em 17/12 (o prazo de 15 dias, a área só da base das associações, os limiares 10 e 3, o PDDE sem gasto não publica); no plano, a v2.46;
  - com o jurídico: se o Mural é publicidade institucional;
  - as telas com login no ambiente hospedado.

### 2026-12-17 — Adendo do ciclo "o produto no LXC": a v2.44

- **O que mudou:** a base de análise por escola com a remuneração abre no ambiente hospedado (#963, PR #964, com o OK do developer). O CSV de uma UF sai em 5 a 8 s, quando passava de 17 min; o resumo, em cerca de 10 s, quando levava 108 s.
- **No plano:** o item "o que falta" da P4 foi marcado como respondido, e o próximo passo deixou de citar a base.
- **Por público:** P4 alto e P6 médio, os dois que baixam a base; os outros sem impacto.
- **Pendências:** as mesmas da v2.43.

### 2026-12-17 — O ambiente hospedado de volta, as rodadas LX e MP e o ciclo "o produto no LXC": a v2.43

- **O que mudou:**
  - **O ambiente hospedado (LXC) voltou em 16/12,** com o deploy completo. A rodada LX viu as telas públicas no volume real, e o ciclo de 17/12 corrigiu as que não abriam (#947 a #949; PRs #950 a #952, com o OK do developer).
  - **A rodada MP e o Mural:** a rodada avaliou o Mural Público da Escola. Com a literatura e as decisões do developer, virou a spec v1.1 e o épico #962.
- **No plano:**
  - **corrigido na v2.43:** o plano dizia o ambiente hospedado fora do ar desde 03/11; a linha caiu do bloqueio principal, das lacunas, dos riscos e dos próximos passos;
  - **o risco no lugar dele** é o desempenho no volume real, médio, mitigado por "medir no LXC antes do merge";
  - **"o que falta":** o Mural entrou na P1, na P2 e na P5, e a base por escola na P4;
  - **outra correção:** o cabeçalho do `publicos-alvo.md` dizia v2.23.
- **Por público:** P2 e P4 com impacto alto; P5 e P6 médio; P1 baixo; P3 sem impacto. Vereditos mantidos.
- **Decisões do developer (17/12):**
  - a rede vê e suspende o Mural;
  - o período eleitoral fica a critério da rede;
  - o "N de M publicados" é público;
  - o gestor responde à contestação;
  - o demonstrativo do PDDE traz o recebido e o gasto;
  - a taxonomia, a moderação e a herança ficam em aberto.
- **Pendências:**
  - ver as telas com login no LXC;
  - o pacote pago por público;
  - nenhum usuário real.

### 2026-12-16 — Rodada OF e ciclo "a oficina onde falta associação perto": a v2.42

- **Gatilho:**
  - a rodada OF (P1, P2, P5, P6; `avaliacoes/2026-12-16-oficina-associacoes.md`), feita no modo autônomo, que mediu o aponte da oficina nas 29.750 escolas com o Escola e Comunidade;
  - o ciclo das #939, #936, #938, #937, #943 e #945 (PRs #940 a #942, #944 e #946; nota técnica 357), com o merge autorizado pelo developer.
- **Leitura de negócio:**
  - Um terço das escolas com o Escola e Comunidade (10.148) tem menos de três associações a até 3 km, a maioria rural. A v2.41 respondia à P1 na cidade; a v2.42 responde também no campo, que é onde o recurso mais pesa.
  - A visão da rede dá à P2 um motivo concreto para o chamamento ou o acordo de cooperação: a lista das escolas onde falta quem dê a oficina. Reforça a oferta do primeiro piloto.
  - Citar a norma da justificativa, em vez de completar a lista com quem está longe, mantém o argumento de neutralidade para a P5.
- **v2.42 (tag `v2.42`):**
  - a linha "O que mudou";
  - a pergunta da P1 atualizada e as perguntas novas da P2 e da P5;
  - os testes (2.794 / 1.932);
  - 161 ciclos.
- **Pendência de negócio:** nenhuma nova.

### 2026-12-16 — Rodada OS e ciclo "a oficina do Projeto de Formação": a v2.41

- **Gatilho:**
  - a rodada OS (P1, P2, P5, P6; `avaliacoes/2026-12-16-oscs-parceiras.md`) sobre a proposta do developer de um módulo de parcerias com OSCs;
  - as **decisões do developer**: o CNPJ aberto da Receita como fonte (o Mapa das OSCs proíbe o uso comercial) e um aponte do assessor, não um módulo;
  - o ciclo das #933 e #932 (PRs #934 e #935; nota técnica 356), com o merge autorizado.
- **Leitura de negócio:**
  - A proposta original era uma vitrine de OSCs. A rodada a trouxe de volta à pergunta do dinheiro que a escola já recebe: o PDDE Escola e Comunidade chegou a 28.771 escolas em 2025, e a diretora precisa de três orçamentos.
  - A tela não indica ninguém, o que protege o produto do risco de favorecimento que o TCE-SP aponta nas cotações do PDDE. É o argumento para a P5.
  - A licença decidiu a fonte: usar uma base não comercial travaria a oferta paga.
- **v2.41 (tag `v2.41`):**
  - a linha "O que mudou";
  - a pergunta da P1 respondida (como contratar a oficina, e quem perto pode dar);
  - os testes;
  - 160 ciclos.
- **Pendência de negócio:** nenhuma nova. A licença das fontes passa a ser um critério explícito de escolha de dados (decisão de 16/12).

### 2026-12-16 — Rodada CR e ciclo "as partes do IDEB da rede": a v2.40

- **Gatilho:**
  - a rodada CR (P2, P4, P6; `avaliacoes/2026-12-16-componentes-ideb-rede.md`), pedida pelo developer;
  - o ciclo das #928 e #929 (PRs #930 e #931; nota técnica 355), com as issues e o merge autorizados pelo developer.
- **Leitura de negócio:** depois do número oficial, a explicação oficial. A secretaria pode dizer ao prefeito se a alta veio do aprendizado ou da aprovação, e a imprensa acha "o IDEB subiu, mas a nota caiu" na tabela. É a leitura que diferencia o produto de uma planilha do INEP. "Onde o IDEB perde" deixa de contar uma história diferente da comparação das redes (13% das redes, antes).
- **v2.40 (tag `v2.40`):** a linha "O que mudou"; a pergunta da P2 com a série da rede e a variação decomposta; a pauta da P6 respondida; os testes; 159 ciclos. Rodada e ciclo na mesma versão.
- **Sem pendência de negócio nova.**

### 2026-12-15 — Ciclo "o IDEB oficial da rede" e rodada IO: a v2.39

- **Gatilho:**
  - o ciclo das #915, #916, #919, #920, #921 e #925 (PRs #917, #918, #922 a #924 e #926; nota técnica 354), no modo autônomo da noite, com o merge autorizado pelo developer;
  - a rodada IO (P2, P4, P6; `avaliacoes/2026-12-15-ideb-oficial-outras-telas.md`), feita no meio do ciclo.
- **Leitura de negócio:** cai o risco de credibilidade apontado na v2.38. O número da rede é o que o INEP publica, e a secretaria e a imprensa veem o mesmo valor que conferem. A rodada IO achou um erro maior, porque público: o "IDEB do município" da API era o máximo entre as escolas. Ele foi corrigido antes de qualquer usuário real. A pauta "quem mais melhorou" (P6) passa a ser respondida na tela.
- **v2.39 (tag `v2.39`):** a linha "O que mudou"; a pauta da P6 respondida; os testes; 158 ciclos.
- **Sem pendência de negócio nova.** O resumo das redes e o relatório "redes no território" também passaram ao oficial (#925, achado na implementação).

### 2026-12-15 — Ciclo "o IDEB 2025" e rodada IB: a v2.38

- **Gatilho:** o ciclo da #913 e da #454 (PR #914, nota técnica 353), com o download e o merge autorizados pelo developer; e a rodada IB (P2, P5, P6; `avaliacoes/2026-12-15-ideb-2025-na-tela.md`), feita logo depois.
- **Leitura de negócio:** cai o risco aberto na v2.37, e o produto passa a falar da edição corrente. A rodada achou um risco de credibilidade maior que o atraso: o "IDEB da rede" não é o número que o INEP publica. A secretaria confere e vê outro número, e a pauta da P6 sai com outra lista. Para P2 e P6, isso pesa mais que qualquer funcionalidade nova.
- **v2.38 (tag `v2.38`):** a linha "O que mudou"; o "o que ainda falta" da P6; testes 2.761 / 1.914; 157 ciclos.
- **Pendência (decisão do developer):** as issues do IB-01 (o IDEB oficial da rede) e do IB-02 (a variação).

### 2026-12-15 — Ciclo "o Fundeb com as conveniadas": a v2.37

- **Gatilho:** o ciclo da #911 (PR #912, nota técnica 352), mergeado com o OK do developer.
- **Leitura de negócio:** a comparação do Fundeb entre redes passa a valer para as capitais e as redes com creches conveniadas, justamente as maiores contas de P2 e P5.
- **Risco novo:** o IDEB 2025 saiu em 5/8/2026 e a base vai até 2023 (#913). Para a P6 e para a P2, o número mais citado do produto está um ciclo atrás. A carga depende do download.
- **v2.37 (tag `v2.37`):** a linha "O que mudou"; testes 2.753 / 1.914; 156 ciclos.

### 2026-12-15 — Rodada FR (o Fundeb por matrícula): a v2.36

- **Gatilho:** a rodada FR (P2 e P5; `avaliacoes/2026-12-15-fundeb-por-matricula.md`), no modo autônomo, sobre a tabela que acabou de entrar.
- **Leitura de negócio:** um ranking com o denominador errado põe no topo as redes com muitas creches conveniadas, como São Paulo. Para a P5 isso é falso positivo; para a P2, é comparação injusta. A correção vem antes de qualquer pauta da P6 sair com esse número.
- **v2.36 (tag `v2.36`):** a linha "O que mudou".
- **Pendência:** o OK do developer para o merge da PR #912.

### 2026-12-15 — Ciclo "o CNPJ fictício": a v2.35

- **Gatilho:** o ciclo da #909 (PR #910, nota técnica 351), vindo da rodada PV; no modo autônomo, com o merge autorizado pelo developer.
- **Leitura de negócio:** cai a condição que a P3 pôs na rodada PV. O mercado em volta, o argumento de venda da P3, volta a responder certo quem é concorrente.
- **v2.35 (tag `v2.35`):** a linha "O que mudou"; a P3 "respondido na v2.35"; testes 2.752 / 1.914; 155 ciclos.
- **Pendência (decisão do developer):** a camada paga da P3 (a exportação do raio, o painel do grupo).

### 2026-12-15 — Rodada PV (o mercado do grupo): a v2.34

- **Gatilho:** a rodada PV (P3; `avaliacoes/2026-12-15-mercado-do-grupo.md`), no modo autônomo.
- **Leitura de negócio:** o mercado em volta é o argumento da P3, e ele errava a pergunta central (quem é concorrente) para quase 2 mil privadas. Corrigir antes do segundo piloto é condição. A medição dá o tamanho do painel do grupo: 481 mantenedoras com 4 unidades ou mais. É o insumo para o developer decidir a camada paga.
- **v2.34 (tag `v2.34`):** a linha "O que mudou"; o "o que falta" da P3.
- **Pendência (decisão do developer):** a exportação do raio e o painel do grupo, abertos ou pagos.

### 2026-12-15 — Ciclo "o Fundeb entre municípios": a v2.33

- **Gatilho:** o ciclo de #905 a #907 (PR #908, nota técnica 350), vindo da rodada FU.
- **Leitura de negócio:** a pauta da P6 ("quem depende mais da União") sai de uma tabela da UF, a visibilidade que o plano espera dela. O número calculado ganhou nome certo e precisão antes de alguém citá-lo errado: protege a P4 e, pelo documento do conselho, a P2.
- **v2.33 (tag `v2.33`):** a linha "O que mudou"; P4 e P6 "respondido na v2.33"; testes 2.751 / 1.914; 154 ciclos.
- **Pendência:** o deploy no LXC depois de 18/12.

### 2026-12-15 — Ciclo "o documento do conselho": a v2.32

- **Gatilho:** o ciclo de #901 a #903 (PR #904, nota técnica 349), vindo da rodada CS; sem download novo, por decisão do developer.
- **Leitura de negócio:** o risco de contestação na reunião do conselho (a complementação lida como o Fundeb) cai antes do piloto. O documento na ordem do conselho reforça a oferta do município ao CACS (decisão de 29/11).
- **v2.32 (tag `v2.32`):** a linha "O que mudou"; a P5 "respondido na v2.32"; testes 2.736 / 1.911; 153 ciclos.
- **Pendência:** as issues da rodada FU (o developer decide); o deploy no LXC depois de 18/12.

### 2026-12-15 — Rodada FU (o Fundeb na pauta): a v2.31

- **Gatilho:** a rodada FU (P6 e P4; `avaliacoes/2026-12-15-fundeb-na-pauta.md`), pedida pelo developer.
- **Leitura de negócio:** o Fundeb inteiro abre uma pauta nacional ("quem depende mais da União") que é visibilidade para a P6. Mas sem a tabela entre municípios ela não sai, e um número calculado sem versão é risco de citação para a P4: um erro publicado custa mais que a pauta rende.
- **v2.31 (tag `v2.31`):** a linha "O que mudou"; o "o que falta" da P4 e da P6.
- **Pendência:** issues abertas em 15/12 (#906, #905, #907); a ordem proposta começa pela #905 (FU-02).

### 2026-12-15 — Ciclo "a primeira semana do piloto": a v2.30

- **Gatilho:** o ciclo de #897 a #899 (PR #900, nota técnica 348), vindo da rodada PL e mergeado com o OK do developer.
- **Leitura de negócio:** cai o bloqueio que o developer pôs no início do piloto (PL-01): a conta da escola passa a ser conferida pela secretaria. A secretaria ganha o "quem entrou", a métrica de adoção da primeira semana. Uma capital abre sem espera, e a primeira impressão deixa de ser risco.
- **v2.30 (tag `v2.30`):** a linha "O que mudou"; P1 e P2 "respondido na v2.30"; testes 2.735 / 1.907; 152 ciclos.
- **Pendência:** as issues da rodada CS (o documento do conselho) e o deploy no LXC depois de 18/12.

### 2026-12-15 — Rodada CS (o conselho no piloto): a v2.29

- **Gatilho:** a rodada CS (P5 e P2; `avaliacoes/2026-12-15-conselho-no-piloto.md`), pedida pelo developer.
- **Leitura de negócio:** o CACS entra pela oferta do município, e o documento é o que ele recebe. Um "Fundeb" que mostra só a complementação da União pode virar contestação em reunião do conselho: é risco para a P2, não só lacuna da P5. A página pública que confere o documento reforça a neutralidade decidida em 29/11.
- **v2.29 (tag `v2.29`):** a linha "O que mudou"; o "o que falta" da P5.
- **Pendência:** issues abertas em 15/12 (#901, #902, #903), implementadas sem download (decisão do developer) na #904.

### 2026-12-15 — Rodada PL (a primeira semana do piloto): a v2.28

- **Gatilho:** a rodada PL (P1 e P2; `avaliacoes/2026-12-15-primeira-semana-piloto.md`), pedida pelo developer.
- **Leitura de negócio:** o risco do piloto não é a falta de funcionalidade, e sim a confiança. Uma conta de escola sem conferência expõe a faixa que a D5 fechou, e a secretaria não sabe quem entrou. Para a P2, o PL-01 é condição do piloto. O tempo de uma capital (PL-03) é risco de primeira impressão.
- **v2.28 (tag `v2.28`):** a linha "O que mudou"; P1 e P2 no "o que falta".
- **Pendência:** issues abertas em 15/12 (#897, #898, #899); o PL-01 bloqueava o início do piloto (decisão de 15/12), resolvido na #900.

### 2026-12-15 — Ciclo "o assessor antes do piloto": a v2.27

- **Gatilho:** o ciclo de #893 a #895 (PR #896, nota técnica 347), vindo da rodada AE e mergeado com o OK do developer. A adesão informada pela rede entra no piloto (decisão do developer, 15/12).
- **Leitura de negócio:** o assessor deixa de falar com a escola sobre o que é decisão da rede, e a rede ganha uma pergunta de valor imediato para o piloto: a que aderir e quantas escolas isso abre. A pendência no FNDE vira argumento para a P5.
- **v2.27 (tag `v2.27`):** a linha "O que mudou"; P1, P2 e P5 "respondido na v2.27"; testes 2.708 / 1.899; 151 ciclos.
- **Pendência:** ver no piloto se a secretaria informa a adesão.

### 2026-12-15 — Rodada AE (o assessor como foi entregue): a v2.26

- **Gatilho:** a rodada AE (P1, P2 e P5; `avaliacoes/2026-12-15-assessor-entregue.md`), pedida pelo developer, a última leitura do assessor antes do piloto da P2.
- **Leitura de negócio:** o assessor é peça da oferta do piloto, mas hoje fala à escola sobretudo do que é decisão da rede (a adesão às políticas). A secretaria do piloto vai perguntar, na primeira semana, a que aderir e quantas escolas isso abre (AE-02). A pendência no FNDE é o argumento de valor mais forte para a P5 e para o próprio piloto (repasse em risco), e está mal posicionada (AE-03, AE-04).
- **v2.26 (tag `v2.26`):** a linha "O que mudou"; P1, P2 e P5 no "o que falta".
- **Pendência:** ~~o developer decide as issues e se a adesão informada pela rede entra no piloto~~ decidido em 15/12 (issues #893 a #895; a adesão entra no piloto).

### 2026-12-15 — Decisão do developer: a D5 revista confirmada (v2.25)

- **Gatilho:** o developer confirmou a D5 revista na rodada IE.
- **Leitura de negócio:** o IDEB esperado não é argumento público de venda para P5 e P6 até o piloto da P2; para a P1 e a P2 ele é parte da oferta logada.
- **v2.25 (tag `v2.25`):** a linha "O que mudou" com a decisão.

### 2026-12-15 — Ciclo "o IDEB esperado, onde a escola perde e há quanto tempo": a v2.24

- **Gatilho:** o ciclo de #889 a #891 (PR #892, nota técnica 346), vindo da rodada IE e mergeado com o OK do developer.
- **Leitura de negócio:** a P1 deixa de ser só objeto da faixa e passa a vê-la; a P2 ganha a separação entre o ruído de uma edição e a escola que fica abaixo sempre, o que reduz o risco do piloto (a escola cobrada pelo ruído).
- **v2.24 (tag `v2.24`):**
  - a linha "O que mudou"; P1 e P2 "respondido na v2.24" no "o que falta";
  - testes 2.694 / 1.893 / 2.611; 150 ciclos.
- **Pendência:** ~~o developer confirmar a D5 revista~~ confirmada na v2.25.

### 2026-12-14 — Rodada IE (revisão da D5, modo autônomo): a v2.23

- **Gatilho:** a rodada IE sobre o IDEB esperado pelo contexto (P1, P2 e P4; `avaliacoes/2026-12-14-ideb-esperado.md`), em modo autônomo com a recomendação adotada.
- **Leitura de negócio:** a faixa de uma edição só é ruidosa; mostrar à rede uma lista de "abaixo" sem a persistência arrisca o piloto da P2 (a escola cobrada pelo ruído). A revisão da D5 mantém a página fechada e dá à escola a própria faixa.
- **v2.23 (tag `v2.23`):** a linha "O que mudou"; P1 e P2 em "o que falta" (#889 a #891, PR #892).
- **Pendência:** a D5 revista é recomendação adotada em modo autônomo; o developer confirma ao revisar a PR #892.

### 2026-12-14 — Ciclo "a ajuda do Painel de Configuração": a v2.22

- **Gatilho:** o ciclo da #887 (PR #888, nota técnica 345), pedido pelo developer e mergeado com o OK dele.
- **Leitura de negócio:** não é feature para os públicos, e sim uma ferramenta da administração. Reduz o risco do bus factor num piloto: quem opera o Painel sabe o que cada item faz sem perguntar ao developer.
- **v2.22 (tag `v2.22`):**
  - a linha "O que mudou";
  - §9 (bus factor e escopo);
  - testes 2.692 / 1.889 / 2.611; 149 ciclos.

### 2026-12-13 — Ciclo "a vigia diária do dados.gov.br": a v2.21

- **Gatilho:** o ciclo da #885 (PR #886, nota técnica 344), pedido pelo developer e mergeado com o OK dele.
- **Leitura de negócio:** não é feature para os públicos, e sim uma ferramenta da curadoria de fontes. Por isso não fere o congelamento de escopo antes dos pilotos (§9) e ajuda a fechar a lacuna das fontes (§6.3, item 6).
- **v2.21 (tag `v2.21`):**
  - a linha "O que mudou";
  - §6.3, item 6, e §9 (escopo);
  - testes 2.614 / 1.883 / 2.611; 148 ciclos.
- **Pendência:** a chave pessoal da API, que só o developer pode gerar. Sem ela, a vigia não roda.

### 2026-12-13 — Ciclo "o IDEB e o esperado pelo contexto": a v2.20

- **Gatilho:** o ciclo da #697 (PR #884, nota técnica 343), mergeado com o OK do developer.
- **Decisão do developer usada:** a D5 (2026-12-12): só com login de rede, com a publicação revista depois de uma rodada da P1 e da P2.
- **v2.20 (tag `v2.20`):**
  - P2: "esta escola rende o que o perfil dos alunos permite?";
  - estado atual: testes 2.564 / 1.883 / 2.611; 147 ciclos;
  - o rodapé corrigido desde a v2.19.

### 2026-12-12 — Rodada DX e ciclo "onde o IDEB perde, na rede": a v2.19

- **Gatilho:** a rodada DX (`avaliacoes/2026-12-12-ideb-decomposto-rede.md`) e o ciclo #880–#882 (PR #883, nota técnica 342), aprovados e mergeados com o OK do developer.
- **v2.19 (tag `v2.19`):**
  - P2: as escolas da rede por caso e a série;
  - P5: a série e as redes em que o fluxo mais tira, na tabela do "o que a tela responde";
  - estado atual: testes 2.559 / 1.881 / 2.611; 146 ciclos.
- **Pendência:** o rodapé do `business-plan.md` ainda diz "Plano v2.0".

### 2026-12-12 — Ciclo "onde o IDEB perde": a v2.18

- **Gatilho:** fim do ciclo da #871 (PR #879) e da PR #878 (nota técnica 341, `ciclos/2026-12-12-ideb-decomposto.md`), mergeados com o OK do developer.
- **v2.18 (tag `v2.18`):**
  - P1: "aprovo quase todos e o IDEB é baixo: onde perco?" passa a respondido;
  - estado atual: testes 2.558 / 1.876 / 2.611; 145 ciclos.
- **Decisão do developer usada:** a validação do ciclo do diretor (12/12) e o OK de cada merge.
- **Pendência:** o rodapé do `business-plan.md` ainda diz "Plano v2.0".

### 2026-12-11 — Ciclo das dores de um diretor de capital e rodada da elegibilidade: a v2.17

- **Gatilho:** fim do ciclo #865 a #870 (PRs #872 a #877, nota técnica 340, `ciclos/2026-12-11-assessor-diretor.md`) e a rodada da elegibilidade (`avaliacoes/2026-12-11-elegibilidade.md`), no modo autônomo autorizado pelo developer.
- **v2.17 (tag `v2.17`):**
  - P1: "a que programa a escola pode aderir, e quando?" passa a respondido, com o "depende" da rede e sem prometer recurso;
  - P2: nova pergunta respondida, "que escolas devem aderir ao programa que abriu?" (as janelas de adesão informadas pela rede);
  - estado atual: testes 2.552 / 1.871 / 2.611; 144 ciclos;
  - riscos: o escopo segue crescendo antes do piloto, dentro da regra de 10/12 (público e literatura; a #866 teve rodada antes).
- **Decisão do developer usada:** o modo autônomo de 11/12 (merge em CI verde) e a fonte do calendário recomendada (só o que a rede e o admin informam).
- **Pendência:** o rodapé do `business-plan.md` ainda diz "Plano v2.0".

### 2026-12-11 — Ciclo do acervo das destinações e de "o que a norma permite": a v2.16

- **Gatilho:** fim do ciclo #857 + #858 (PRs #863 e #864, nota técnica 339, `ciclos/2026-12-11-assessor-normas.md`).
- **v2.16 (tag `v2.16`):**
  - P1: "o que a norma permite para cada aponte" passa a respondido;
  - estado atual: testes 2.530 / 1.864 / 2.611; 143 ciclos; cobertura das normas de 26 em 39 destinações;
  - próximos passos: as cinco peças do assessor estão prontas para o piloto; a AS-03 só entra com o OK do developer.
- **Decisão do developer usada:** o OK de cada download (as três resoluções, em 11/12).
- **Pendência pequena:** o rodapé do `business-plan.md` ainda diz "Plano v2.0".

### 2026-12-10 — Ciclo do assessor na visão da rede: a v2.15

- **Gatilho:** fim do ciclo da #859 (PR #862, nota técnica 338, `ciclos/2026-12-10-assessor-rede.md`), no modo autônomo autorizado pelo developer.
- **v2.15 (tag `v2.15`):**
  - P2: o "o que as escolas poderiam fazer antes do prazo" passa a respondido na rede (o desfecho de cada aponte, "ainda não viu" separado de "sem resposta", o aviso do prazo não informado); falta ver, no piloto, se a secretaria age a partir disso;
  - estado atual: testes 2.525 / 1.863 / 2.611; 142 ciclos; as capacidades seguem 50 (a visão da rede ampliou a do assessor e a da rede);
  - próximos passos: o que vem depois do assessor (#857, #858) espera o OK de cada download.
- **Sem decisão nova do developer.** O rodapé do `business-plan.md` ainda diz "Plano v2.0": ficou de fora de versões anteriores; não corrigido nesta passada, fica como pendência pequena.

### 2026-12-10 — Ciclo do assessor do gestor, v1: a v2.14

- **Gatilho:** o fechamento do ciclo #855 + #856 (PRs #860 e #861; nota técnica 337; `ciclos/2026-12-10-assessor-v1.md`).
- **v2.14 (tag `v2.14`):**
  - P1: "o que eu deveria olhar esta semana?" passa a respondido, com a linha nova em "o que a tela responde" (impacto alto). Falta ver a diretora agir a partir dos apontes no piloto, e a #858.
  - P2: a v1 está pronta para o piloto; a visão da rede (#859) segue no "o que falta".
  - P5: a condição AS-08 está cumprida; a origem fica no histórico, e um teste garante que a prestação não cita o aponte.
  - Estado atual: 50 capacidades (38 🟢), 27 cartões em `/fontes` (o `metodo_assessor`), testes 2.514 / 1.858 / 2.597, 141 ciclos.
- **Pendências:**
  - a escolha da secretaria do piloto (decisão do developer);
  - o ambiente hospedado, quando o LXC voltar (18/12).

### 2026-12-10 — Decisões do developer: o assessor no piloto da P2 e a regra de escopo (v2.13)

- **Gatilho:** decisão de negócio do developer, sobre a proposta da v2.12.
- **Decisões (developer, 2026-12-10):**
  1. A v1 do assessor do gestor (#855, #856) **entra no piloto da P2**, como parte da oferta do município.
  2. **A regra de escopo muda.** O crescimento planejado de features não prejudica o piloto desde que cada feature:
     - enfoque os públicos P1 a P6;
     - tenha embasamento na literatura, lida antes da proposta.

     O caso atual é o exemplo: o trabalho "Dificuldades na efetivação do Programa Dinheiro Direto na Escola nas instituições de ensino básico do Brasil" foi lido antes de propor as normas do PDDE e o assessor.
- **v2.13 (tag `v2.13`):**
  - "Congelar features novas até os pilotos" saiu da mitigação do risco de escopo, do passo 4 da §11 e dos próximos passos do sumário. No lugar entrou a regra acima.
  - A P2 registra o assessor no piloto.
- **Pendências:**
  - o trabalho citado tem rastro: `Z:17800` (Evangelista, S. R., 2018; coleção Zotero **Literatura**) (resolvido no mesmo dia; a primeira busca do agente não o achou);
  - a escolha da secretaria do piloto.

### 2026-12-10 — Rodada do assessor do gestor: a v2.12

- **Gatilho:** a rodada de personas sobre a #854 (avaliação
  `docs/personas/publicos/avaliacoes/2026-12-10-assessor-perfil.md`), a
  extensão da DN-05 pedida pelo developer antes de fechar o épico #837.
- **v2.12 (tag `v2.12`):**
  - O "o que falta" da P1, da P2 e da P5 ganhou o assessor, com as condições
    de cada uma (AS-01 e AS-02; AS-05 e AS-06; AS-08) e as issues #855 a #859.
  - O risco "escopo que cresce sem pilotos" registra o assessor como escopo
    novo antes dos pilotos. **Proposta** (não decisão): levar a v1 (#855,
    #856), que só usa dados que já existem, ao piloto da P2 como parte da
    oferta.
  - Vereditos gerais mantidos; contagens sem mudança (rodada, não ciclo).
- **Pendências:** a decisão do developer sobre a proposta do piloto; o
  acervo das destinações (#857) antes da peça 3.

### 2026-12-10 — Fim do ciclo das normas na prestação e na rede: a v2.11

- **Gatilho:** fim do ciclo da #841 e da #842 (PRs #851 e #852; nota técnica
  336; ciclo `docs/personas/publicos/ciclos/2026-12-10-normas-prestacao-e-rede.md`).
  O épico #837 fechou.
- **v2.11 (tag `v2.11`):**
  - Os dois "o que falta" das normas passaram a "respondido": o da P2 (as
    ações com vedação ou sem base, antes do prazo, DN-07) e o da P5 (o trecho
    e a decisão na prestação de contas).
  - A P1 ganhou a prestação de contas com as normas.
  - A capacidade passou de 🟡 a 🟢 (49: 37 🟢, 10 🟡, 2 ⚪); testes
    2.490/1.850/2.597; 140 ciclos.
  - Vereditos mantidos. O risco "resposta normativa errada" (§9) segue como
    estava: a mitigação é a mesma, agora visível à rede e ao conselho.
- **Pendências:** medir o método e o uso da visão da rede com o piloto da P2;
  um conselheiro real conferir o formato da prestação; #850; DN-08 (as normas
  da própria rede), fora da v1.

### 2026-12-10 — Fim do ciclo do painel das normas do PDDE: a v2.10

- **Gatilho:** fim do ciclo da #840 (PRs #848 e #849; nota técnica 335; ciclo
  `docs/personas/publicos/ciclos/2026-12-10-painel-normas-pdde.md`).
- **v2.10 (tag `v2.10`):** "posso gastar o PDDE nisso?" passou do "o que
  falta" ao "o que a tela responde" da P1, na ação do plano e no plano de
  manutenção, com a decisão da escola registrada. Na P2 (#842) e na P5 (#841),
  o "o que falta" agora diz que a decisão já fica registrada. A capacidade
  passou de ⚪ a 🟡 (49: 36 🟢, 11 🟡, 2 ⚪); testes 2.444/1.846/2.597; 139
  ciclos. A mitigação do risco "resposta normativa errada" (§9) ganhou a
  decisão registrada. Vereditos mantidos.
- **Pendências:** medir o método com ações reais do piloto; #841, #842 e #850
  (o rótulo interno na justificativa).

### 2026-12-10 — Fim do ciclo das normas do PDDE: a v2.9

- **Gatilho:** fim do ciclo de #838 e #839 e do gate da #840 (PRs #843 a #847;
  nota técnica 334; ciclo `docs/personas/publicos/ciclos/2026-12-10-normas-pdde.md`).
  O épico #837 veio de um caso de uso do developer, revisto pelas personas.
- **v2.9 (tag `v2.9`):** o método `diretrizes-v2` e o gate cumprido (zero
  "há base" quando a norma veda, em 30 vedações) no "o que falta" de P1
  (#840), P2 (#842) e P5 (#841): ainda sem tela, então nada muda no "o que a
  tela responde". O estado atual foi posto em dia: 49 capacidades (3 ⚪),
  26 cartões em `/fontes`, testes 2.432/1.835/2.597, 168 itens no roteiro e
  138 ciclos. A tabela "Estado atual" do sumário estava em 09/12. Vereditos
  mantidos.
- **Risco novo (§9):** a resposta normativa errada, com a mitigação do gate. O
  conjunto de teste é escrito à mão: medir de novo com ações reais do piloto.
- **Pendências:** o "congelar features novas" (§11) segue sem cumprir; a
  Secretaria Estadual como público segue proposta.

### 2026-12-10 — Fim do ciclo das divisões e do IDEB contra o INSE: a v2.8

- **Gatilho:** fim do ciclo de #827 e #825 parte 2 (PRs #835 e #836; nota
  técnica 333; ciclo `docs/personas/publicos/ciclos/2026-12-10-divisoes-e-ideb-inse.md`).
  Fecha o backlog da persona especialista em análise geoespacial (GE-01 a GE-03).
- **v2.8 (tag `v2.8`):** as áreas da cidade no contexto do IDEB e o IDEB
  contra o esperado pelo INSE no "o que a tela responde" de P2, P4, P5 e P6;
  24 cartões em `/fontes`; 164 itens no roteiro; 137 ciclos; as 48
  capacidades (36 ativas) não mudaram. Vereditos mantidos.
- **Ressalva:** o INSE explica pouco das diferenças entre as redes (18% em
  SP). O plano apresenta o resíduo como triagem, não como ranking de gestão.
- **Pendências:** a Secretaria Estadual como público segue proposta; o risco
  do escopo sem pilotos (§9) e o "congelar features novas" (§11) seguem sem
  cumprir.

### 2026-12-10 — Fim do ciclo do mapa da UF: a v2.7

- **Gatilho:** fim do ciclo do mapa da UF (#828, #830, #831, #833, #834;
  nota técnica 332; ciclo `docs/personas/publicos/ciclos/2026-12-10-mapa-da-uf.md`).
  O ciclo veio da persona especialista em análise geoespacial, que é
  avaliadora, não público.
- **v2.7 (tag `v2.7`):** o mapa da UF e o contexto da rede estadual no "o que
  a tela responde" de P2, P4, P5 e P6; 48 capacidades (36 ativas); 23 cartões
  em `/fontes`; 162 itens no roteiro; 136 ciclos. Vereditos mantidos.
- **Proposta (não decisão):** a Secretaria Estadual como público. A entrega
  abre a porta (o IDEB estadual por município e o contexto das escolas), mas
  o plano não a lista entre os seis públicos nem no §4.4.
- **Risco (§9) reforçado:** o escopo cresce sem pilotos; o próximo passo
  imediato "congelar features novas" segue sem cumprir.

### 2026-12-10 — Fim do ciclo DW: a v2.6

- **Gatilho:** fim do ciclo DW (#818 e #819, e os defeitos #817, #820 e #822
  do teste do developer; nota técnica 331; ciclo
  `docs/personas/publicos/ciclos/2026-12-10-rodada-dw.md`).
- **v2.6 (tag `v2.6`):** #818 e #819 saíram do "o que falta" e entraram no
  "o que a tela responde" (P1, P2, P4, P6). O risco "Assistente com número
  errado" (§9) foi revisto com o número da conferência: o modelo local acerta
  4 de 8.
- **Proposta (não decisão):** escolher o provedor do piloto da P2 pela
  conferência (medir o Gemini com as mesmas oito perguntas).
- **Conferência:** 2.380 + 1.796 + 2.487 testes; 157 itens no roteiro; 135
  ciclos; vereditos mantidos.

### 2026-12-09 — Rodada DW: a v2.5

- **Gatilho:** a rodada com todas as personas depois do ciclo DV e do Ollama
  local (`docs/personas/publicos/avaliacoes/2026-12-09-rodada-dw.md`).
- **v2.5 (tag `v2.5`):** #818 e #819 no "o que falta" de P1, P2, P4 e P6;
  vereditos mantidos; P3 e P5 sem achado novo.
- **Risco novo (§9):** o Assistente com o modelo local respondeu errado, com
  segurança, números que os painéis mostram. É um risco à confiança da P1 e
  da P2 no piloto: até #818, o painel é a fonte.

### 2026-12-09 — Fim do ciclo DV e o Ollama local: a v2.4

- **Gatilho:** fim do ciclo DV (#807 a #810, nota técnica 330, ciclo
  `docs/personas/publicos/ciclos/2026-12-09-rodada-dv.md`) e o Ollama local
  (#815), pedido do developer.
- **v2.4 (tag `v2.4`):** as quatro perguntas da rodada DV saíram do "o que
  falta" e entraram no "o que a tela responde hoje", com os números do dado
  real (Taubaté, pré: 6.436 crianças da idade em 2029, −11,8%; SP: 45 de 398
  redes perdem mais de 5 pontos além da geração; 59 prefeituras de 2024 com
  R$ 7,6 mi sem pagamento). §3.1 menciona o Assistente com o modelo local.
- **Proposta (não decisão):** §7.3 ganhou o custo do modelo de linguagem: ≈
  zero com o Ollama local, e a sugestão de oferecer o modelo local à P2 e à
  P5 pela LGPD. Preço e oferta seguem decisões do developer.
- **Conferência:** testes 2.378 + 1.782 + 2.464 (R); roteiro com 153 itens;
  134 ciclos; as 46 capacidades sem mudança de status. Vereditos mantidos.
- **Pendências:** nenhuma pergunta de rodada em aberto; os bloqueios seguem
  o deploy, os pilotos reais e o pacote pago (§7.2).

### 2026-12-09 — Rodada DV: a v2.3

- **Gatilho:** a rodada com todas as personas depois do ciclo DU
  (`docs/personas/publicos/avaliacoes/2026-12-09-todas-as-personas.md`).
- **v2.3 (tag `v2.3`):** o "o que falta" de P1 a P6 ganhou DV-01 a DV-04
  (#807 a #810), com os números do dado real. Vereditos mantidos; estado
  atual sem mudança desde a v2.2.
- **Leitura de negócio:** a DV-01 é a primeira pergunta sobre o futuro (as
  turmas até 2029) e fortalece a P2 no piloto; a DV-04 dá à P5 o atrasado
  que some da lista, um argumento para a linha institucional.
- **Pendências:** mover #807 a #810 para "o que a tela responde" quando
  entregues.

### 2026-12-09 — Fim do ciclo DU: a v2.2

- **Gatilho:** fim do ciclo DU (#797 a #801, nota técnica 329, ciclo
  `docs/personas/publicos/ciclos/2026-12-09-rodada-du.md`).
- **v2.2 (tag `v2.2`):** as cinco perguntas da rodada de 08/12 saíram do "o
  que falta" e entraram no "o que a tela responde hoje" de P1 a P6, com os
  números do dado real (Taubaté: crianças da pré −8,1%, matrículas −6,3%;
  país: 73 prefeituras e R$ 5,1 mi de PDDE retido). §3.1 e §11 revistos.
- **Conferência:** `/fontes` passou a 22 cartões (18 fontes, com o SINASC);
  testes 2.373 + 1.762 + 2.408 (R); roteiro do LXC com 148 itens; 133
  ciclos. As 46 capacidades (34/10/2) não mudaram. Vereditos mantidos.
- **Nova ressalva (P2):** a série de crianças vem dos nascidos, não da
  população de hoje; conferir no piloto se a ordem de grandeza basta.
- **Pendências:** nenhuma pergunta de rodada em aberto; os bloqueios
  continuam o deploy, os pilotos reais e o pacote pago (§7.2).

### 2026-12-08 — Primeira passada: git, skill e a v2.1

- **Gatilho:** pedido do developer de manter o plano sempre atualizado com o
  desenvolvimento, mais a rodada com todas as personas de 08/12.
- **Repositório do plano:** `git init` local, sem remoto. A v1.0 foi
  reconstruída do backup `Business-Plan-backup-2026-12-07-v1.0` (tag `v1.0`),
  e a v2.0 de 07/12 recebeu a tag `v2.0`.
- **v2.1:** `publicos-alvo.md` tem o "o que falta" de P1 a P6 com os achados
  DU-01 a DU-05 e as issues #797 a #801. `business-plan.md` ganhou a tabela
  "Versões seguintes". O sumário e o README foram para a v2.1. Vereditos sem
  mudança. Site e PDFs regerados.
- **Conferência:** o estado atual (46 capacidades, 34/10/2; 2.361 + 1.732
  testes) continua certo; não houve ciclo de código desde a v2.0.
- **Pendências novas:** quando #797 a #801 forem entregues, mover cada uma do
  "o que falta" para "o que a tela responde hoje".
