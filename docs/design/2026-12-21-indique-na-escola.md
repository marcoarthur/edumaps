# Plano: o Indique na escola (#1033)

Da rodada OP ([avaliação](../personas/publicos/avaliacoes/2026-12-20-proximo-ciclo-gestao.md), OP-07).

**As perguntas:**
- "como a nossa comunidade avalia a escola, e o que vamos fazer primeiro?" (P1);
- "em que dimensões a rede está pior, e o que as escolas me pedem?" (P2).

**O limite da rodada:** sem nota comparada entre escolas. O Indique é participativo e não é ranking.

## O que o caderno diz (lido em 21/12)

Fonte: *Indicadores da Qualidade na Educação: Ensino Fundamental*. Ação Educativa, Unicef, Pnud, Inep e SEB/MEC (coord.). São Paulo: Ação Educativa, 4ª ed. ampliada, 2013. ISBN 978-85-86382-27-7.

- **A licença:** a reprodução parcial ou total só é permitida com a autorização dos organizadores. Por isso o EduMaps **não reproduz as perguntas** (decisão do developer, 21/12). Traz só a estrutura, com a citação e o link para o caderno oficial.
- **A estrutura:** 7 dimensões e 32 indicadores:
  1. Ambiente educativo (6);
  2. Prática pedagógica e avaliação (6);
  3. Ensino e aprendizagem da leitura e da escrita (6);
  4. Gestão escolar democrática (5);
  5. Formação e condições de trabalho dos profissionais da escola (3);
  6. Acesso e permanência dos alunos na escola (3);
  7. Ambiente físico escolar (3).
- **A dinâmica:**
  - grupos por dimensão, com todos os segmentos e até 20 pessoas, cada um com coordenador e relator;
  - cada pergunta recebe verde, amarelo ou vermelho;
  - o grupo decide a cor do indicador e da dimensão. **Não é uma média das respostas.** A divergência se registra e vai à plenária;
  - a plenária define as prioridades, que viram o plano de ação (problema, o que fazer, responsável, prazo);
  - repetir a cada um ou dois anos: o plano funciona se as cores melhoram;
  - o caderno recomenda expor o painel de cores na escola;
  - os problemas que não dependem só da escola são **encaminhados à secretaria** (governabilidade);
  - o Conselho Escolar pode coordenar;
  - para quem é daltônico, usar formas além das cores.

## Decisões do developer (21/12)

1. **O conteúdo:** só a estrutura citada (nomes das dimensões e dos indicadores, a fonte, o link). As perguntas ficam no caderno. Pedir a autorização à Ação Educativa fica a critério do developer, em paralelo.
2. **A participação:** a escola **registra o que o coletivo decidiu**. O EduMaps não calcula cor. Uma pesquisa de escuta antes do dia é opcional, pelas Pesquisas que já existem, e não gera cor.
3. **A rede:** vê o agregado por dimensão e indicador, sem nome de escola, e os problemas que cada escola decidiu encaminhar à secretaria.
4. **Os volumes:** só o Ensino Fundamental.

## O que existe e se reaproveita

- **O plano de gestão** (objetivos, metas, ações com responsável e prazo): as prioridades viram objetivos.
- **As pesquisas com a comunidade:** a escuta opcional antes do dia.
- **O escopo da rede e a confirmação da conta** (#897): a mesma regra dos pedidos da rede.

## O que se constrói

1. **O catálogo** (`EduMaps::Model::Indique`): a versão (`indique-ef-2013`), a citação, o link, as 7 dimensões e os 32 indicadores. Fica no código, não no banco: muda só com outro caderno.
2. **Dados** (migração; dado interno, **sem GRANT** ao `edumaps_leitor` e na lista de sensíveis):
   - `clean.autoavaliacoes`: uma por escola e ano. Guarda a situação (rascunho ou concluída), a data da avaliação, quantos participaram por segmento (só números, sem nomes), quem coordenou (texto livre, ex. "Conselho Escolar") e a observação;
   - `clean.autoavaliacao_cores`: a cor de cada indicador e de cada dimensão, a divergência, o porquê, e se o problema vai à secretaria (com o texto do problema);
   - `clean.autoavaliacao_prioridades`: o problema, a dimensão e o indicador, a ordem, e o objetivo do plano para o qual foi levado.
3. **A escola** (`/gestor/autoavaliacao`):
   - **a frase-resposta:** "Autoavaliação 2026: 5 de 7 dimensões registradas, 3 prioridades no plano" ou "Ainda não há autoavaliação este ano";
   - **o painel:** as 7 dimensões, com a cor de cada indicador e o histórico por ano lado a lado. Cada cor leva também uma forma (círculo, triângulo, quadrado), como o caderno recomenda;
   - **a impressão do painel**, para expor na escola;
   - **o registro em página própria** (`/gestor/autoavaliacao/:ano/editar`): por dimensão, recolhida; a cor do indicador e da dimensão, o porquê, a divergência e "encaminhar à secretaria";
   - **as prioridades:** a escola escreve e ordena as prioridades e as leva ao plano. Pode escolher um plano em rascunho ou vigente, ou criar um plano de ação novo ("Plano de ação do Indique 2026"). Cada prioridade vira um objetivo, e o vínculo fica guardado;
   - **concluir** fecha o registro; reabrir fica registrado.
   - O link para o caderno oficial e a nota da licença aparecem na página.
4. **A rede** (`/rede/autoavaliacao`):
   - **a frase-resposta:** "12 de 40 escolas registraram a autoavaliação de 2026; Ambiente físico tem mais vermelho";
   - **o agregado do ano**, por dimensão e indicador: quantas escolas em verde, amarelo e vermelho. Sem nome de escola, sem média e sem ordem de escolas;
   - **o piso de privacidade:** o agregado só aparece com pelo menos 5 escolas concluídas no ano. Abaixo disso, só a contagem de escolas, para a cor não apontar uma escola;
   - **os encaminhados à secretaria:** o problema, a escola, a dimensão e o indicador. É a escola quem decide mandar.
   - Só contam as escolas com a conta confirmada pela rede.
5. **Documentação:** ficha nova `gestor/autoavaliacao-indique.md`, ajuda da escola e da rede, README e a entrada na auditoria de telas.

## Fora do escopo

- As perguntas do caderno (dependem da autorização).
- Os volumes Infantil, Médio e Relações Raciais.
- Comparar escolas, as semelhantes ou a média da rede.
- O dado para pesquisa (P4): só com o consentimento das escolas, em outra issue.
- O documento do conselho.

## Testes

- Backend:
  - o catálogo;
  - o registro e a conclusão;
  - o 404 de outra escola;
  - as prioridades levadas ao plano (objetivo criado, vínculo guardado);
  - o agregado da rede com e sem o piso;
  - nenhum nome de escola no agregado;
  - os encaminhados;
  - `leitor_grants`;
  - INEPs de teste com prefixo 60 e Censo no passado.
- Frontend: as páginas da escola (painel, registro, prioridades) e a da rede, a forma junto da cor e a impressão.
- Auditoria das telas com a conta.
