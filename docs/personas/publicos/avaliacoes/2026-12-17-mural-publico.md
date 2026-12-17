# Avaliação: a proposta do Mural Público da Escola (rodada MP, 2026-12-17)

**O que se avalia:** a especificação "Mural Público da Escola" (v1.0, MVP), trazida pelo developer em 17/12. É uma proposta, não uma funcionalidade entregue. O Mural seria uma camada de publicação derivada do módulo de gestão: ações e metas do plano, documentos, relações institucionais, reuniões com ata e pesquisas viram entradas de uma página pública da escola, por um controle "Publicar no Mural", com o selo "dado autodeclarado pela gestão".

**Quem avalia:** as seis personas. P1 publica; P2 responde pela rede e pela comunicação da prefeitura; P3 veria uma vitrine para as famílias; P4 e P6 leriam o Mural; P5 o usaria como transparência.

**Material:**
- a spec (no histórico da conversa do developer, 17/12);
- o módulo de gestão como está: as fichas `funcionalidades/gestor/` (planos, documentos, relações institucionais, reuniões e atas, pesquisas) e as tabelas de origem;
- a rodada OS (`avaliacoes/2026-12-16-oscs-parceiras.md`), sobre as parcerias com OSCs, e a decisão do developer de 16/12 sobre a fonte (o CNPJ da Receita).

## A spec contra o que o módulo de gestão guarda hoje

| Objeto da spec | O que existe | Diferença |
|---|---|---|
| Ação | `planos_acoes`: descrição, situação, prazo, responsável, evidências | "responsável" é texto livre: pode ser o nome de um pai ou de um voluntário |
| Meta | `planos_metas` e as medições | bate com a spec |
| Documento | `escola_documentos` e as versões | não há "tipo" nem descrição; o arquivo é privado |
| Parceria | `relacoes` e `relacoes_entidades` | a entidade pode ser **família** ou **comunidade**, e o identificador é texto livre (pode ser CPF). Não há "área temática" nem "base legal" |
| Reunião | `reunioes.ata_texto` | a ata é **um texto livre**; não há "deliberações" separadas |
| Consulta | `gestor_pesquisas` e as respostas | a contagem por opção sai das respostas; não há mínimo de respostas |
| Exclusão vira histórico | apagar um plano, uma reunião ou uma pesquisa apaga em cascata | não há o que guardar como histórico hoje |
| Página "indexável" | a SPA é renderizada no navegador | um buscador vê a página vazia |

## Avaliações

**P1 — Gestor escolar (diretora de escola municipal).** *Adotaria com ressalvas.*
- **O que ganha:** mostrar à comunidade o que a escola faz e prestar contas ao conselho sem escrever nada de novo.
- **O medo é o que vai a público sem querer.** A ata da reunião de pais cita aluno e família pelo nome; a relação com uma família está no mesmo cadastro das parcerias; uma pesquisa com 6 respostas mostra quem respondeu o quê.
- **O que pede:** ver, antes de confirmar, exatamente como a entrada vai aparecer; tudo começa "não publicado".
- **A sucessão:** quem herda o Mural quando ela sair da direção?

**P2 — Secretaria municipal (secretário de educação).** *Adotaria em piloto, com condição.*
- **A escola municipal fala em nome da prefeitura.** O secretário quer ver o que as escolas da rede publicam (o feed do município, que a spec deixa para usuários autenticados) e poder suspender o Mural da rede.
- **O período eleitoral:** a publicidade institucional é vedada nos três meses antes da eleição (Lei 9.504/1997, art. 73, VI, b). Um mural de escola pública pode cair nessa regra, e a dúvida é jurídica, não do produto.
- **A moderação:** a reclamação de uma entidade que nega a parceria chega à secretaria. A spec deixa em aberto quem responde.

**P3 — Rede privada (mantenedor).** *Adotaria em piloto.* Para a escola privada, o Mural é uma vitrine para as famílias: os projetos, as parcerias e o resultado das pesquisas de satisfação. O selo "autodeclarado" não incomoda. Falta saber se o módulo de gestão é usado na rede privada; hoje ele nasceu para a escola pública e para o PDDE.

**P4 — Academia (pesquisadora).** *Não se aplica no MVP.* O dado é autodeclarado, seletivo (a escola escolhe o que publica) e sem exportação (fora da v1). Para pesquisa, valeria o agregado com a taxa de publicação, que a spec também deixa de fora.

**P5 — Órgãos de controle e conselhos.** *Adotaria com ressalva.*
- **O que vale:** as parcerias e as deliberações à vista, com data, são transparência ativa (Lei 12.527/2011, art. 8).
- **O risco é o viés de seleção.** A escola publica a ação concluída e deixa a atrasada; o Mural vira propaganda com selo.
- **O que pede:** que o Mural mostre, por tipo, quantos objetos a escola tem e quantos publicou ("3 de 12 ações do plano").
- **A parceria com repasse:** a relação das parcerias celebradas tem de estar no sítio oficial da administração (Lei 13.019/2014, arts. 10 e 11). O Mural ajuda, mas não substitui essa relação, e não deve parecer que substitui.

**P6 — Terceiro setor e jornalismo de dados.** *Adotaria com ressalva.*
- **Para a OSC:** aparecer como parceira de uma escola é visibilidade.
- **Para o jornalista:** o feed do município fechado e sem exportação não serve à pauta.
- **O risco para a OSC:** a escola pode declarar uma parceria que não existe, ou que acabou, e a entidade não tem como contestar.

## Achados

| Código | Gravidade | O quê | Público |
|---|---|---|---|
| MP-01 | **bloqueia** (LGPD) | **A ata é texto livre.** A spec publica "as deliberações da ata", que não existem separadas; publicar a ata inteira expõe aluno, família e servidor, e o alerta automático de nome não é confiável. A entrada pública de reunião precisa de um campo próprio, "deliberações para o Mural", escrito para isso. | P1, P5 |
| MP-02 | **bloqueia** (LGPD) | **A relação com família ou pessoa física não pode virar Parceria.** Só entidade com CNPJ é publicável; o identificador em texto livre pode ser CPF. | P1, P6 |
| MP-03 | atrapalha (LGPD) | **Pesquisa com poucas respostas identifica quem respondeu.** Publicar só com um mínimo de respostas (proposta: 10) e juntar as opções com menos de 3 em "outras". | P1 |
| MP-04 | atrapalha | **O responsável de uma ação é texto livre.** No Mural, vai o cargo ou a função (ex.: "coordenação pedagógica"), não o nome, salvo de servidor no exercício da função, e com a escolha explícita do gestor. | P1 |
| MP-05 | atrapalha | **A rede precisa ver e suspender o Mural das escolas**, e o período eleitoral precisa de uma regra (verificar com o jurídico se o Mural é publicidade institucional). | P2, P5 |
| MP-06 | atrapalha | **O viés de seleção.** Mostrar no Mural, por tipo, quantos objetos a escola tem e quantos publicou. Decisão de produto: a spec deixa esse número só no painel do gestor. | P5, P4 |
| MP-07 | atrapalha | **A entidade não tem como contestar a parceria.** Um canal mínimo de contestação (para a secretaria, na escola municipal) é condição para publicar o nome e o CNPJ de terceiros. | P6, P2 |
| MP-08 | atrapalha (técnico) | **"Indexável" exige que a página saia do servidor.** A SPA não é lida pelos buscadores: é preciso pré-renderizar a página pública do Mural. | P1, P3 |
| MP-09 | atrapalha (técnico) | **"A exclusão vira histórico" não existe hoje:** apagar um plano, uma reunião ou uma pesquisa apaga em cascata. O Mural precisa guardar a projeção publicada (o que foi ao ar e quando), não só um ponteiro. | P5 |
| MP-10 | detalhe | A "base de OSCs" do §6 é a das associações (`associacoes-v1`): só associações e fundações ativas de cultura, esporte e educação. Fornecedor (empresa) e OSC de outra área não têm situação cadastral nem área. O Mapa das OSCs fica fora pela licença (decisão de 16/12). | P6 |
| MP-11 | detalhe | Feed do território fechado e sem exportação: baixa utilidade para P4 e P6 no MVP. | P4, P6 |

## Leitura da curadoria

- **O desenho é bom e é do EduMaps.** O Mural não cria conteúdo, publica o que a gestão já registra e separa o autodeclarado do oficial, como o produto faz em outras telas ("aproximada pelo CEP", "estimado"). A transparência ativa da escola serve a P1, P5 e P6.
- **O MVP não está pronto para issue.** Dois achados bloqueiam pela LGPD (MP-01, MP-02), porque a spec supõe campos que o módulo de gestão não tem do mesmo jeito.
- **Faltam decisões de produto e de negócio:**
  - as três que a spec deixa em aberto;
  - a moderação (MP-07);
  - o período eleitoral (MP-05);
  - o número público de publicados (MP-06).
- **A adesão depende do módulo de gestão, que ainda não tem usuário real.** O "já nasce com conteúdo" vale para a escola que usa a gestão, e o primeiro uso real será o piloto da P2.
- **Literatura antes da issue** (decisão de 10/12): ainda não foi lida.

## Decisões

**Decisões do developer (17/12):**
1. A rede vê e suspende o Mural das escolas (MP-05).
2. O modo período eleitoral fica a critério da rede.
3. O número de publicados é público (MP-06).
4. A contestação da parceria é respondida pelo gestor (MP-07).
5. O demonstrativo do PDDE entra com o recebido e o gasto autodeclarado.
6. A taxonomia, a moderação e a herança entre gestões ficam em aberto por ora.

Daí a spec v1.1 ([`analises/mural-publico-spec.md`](../../../analises/mural-publico-spec.md)) e o épico.

**Literatura lida (17/12):** [`analises/mural-publico-literatura.md`](../../../analises/mural-publico-literatura.md). Ela confirma MP-01 a MP-06 e acrescenta: o Mural é voluntário e não substitui o portal da prefeitura; o mural do PDDE já existe em papel (Res. 15/2021, art. 6º); manter no ar no período eleitoral também é vedado; o "N de M publicados" é o que dá credibilidade ao autodeclarado.

Sem issue nesta rodada; os achados viram issue só com o OK do developer. Proposta de caminho:
1. **Literatura antes da issue:**
   - transparência ativa e accountability na escola pública;
   - os murais e portais de transparência escolar já tentados;
   - a gestão democrática (LDB, art. 14) e o papel do conselho escolar;
   - a publicidade das parcerias (Lei 13.019/2014) e a publicidade institucional em período eleitoral.
2. **Decisões do developer:**
   - MP-05: a rede vê e suspende o Mural?
   - MP-06: o número de publicados é público?
   - MP-07: quem modera a contestação?
   - as três que a spec deixa em aberto: a taxonomia da área temática, a moderação e a herança entre gestões.
3. **A spec v1.1, com os ajustes de MP-01 a MP-04 e MP-09:**
   - deliberações próprias para o Mural;
   - só entidade com CNPJ vira parceria;
   - mínimo de respostas na consulta;
   - cargo no lugar do nome;
   - a projeção guardada.

   Só então o épico e as issues.
4. **Ordem sugerida:** depois do piloto da P2 começar, ou dentro dele, porque o Mural só tem conteúdo onde a gestão é usada.
