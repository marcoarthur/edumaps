# Especificação: o Mural Público da Escola (v1.1)

**v1.1 de 17/12/2026.** A v1.0 foi trazida pelo developer em 17/12. Esta versão incorpora:
- a avaliação das personas (rodada MP, [`avaliacoes/2026-12-17-mural-publico.md`](../personas/publicos/avaliacoes/2026-12-17-mural-publico.md), achados MP-01 a MP-11);
- a literatura ([`mural-publico-literatura.md`](mural-publico-literatura.md));
- as decisões do developer de 17/12.

O que mudou em relação à v1.0 está marcado **(v1.1)**.

## 1. O que é

O EduMaps tem um módulo de gestão em que a escola registra:
- o plano de gestão (metas e ações);
- os documentos (PPP e planos);
- as relações institucionais;
- as reuniões com ata;
- as pesquisas à comunidade.

O Mural torna **parte desse acervo** visível numa página pública da escola, permanente e pesquisável.

**O Mural não cria conteúdo.** Ele publica uma projeção do que a gestão já registra, por um controle "Publicar no Mural" em cada objeto. Não há formulário paralelo, e despublicar é um clique.

**(v1.1) O Mural é uma publicação voluntária da escola.** A página diz isso, e diz que o Mural não substitui o portal de transparência da prefeitura ou do estado. A obrigação de transparência ativa é do ente e da rede (LAI, art. 8º; LDB, art. 14-A). A base que a ajuda cita é o dever da escola de informar as famílias sobre a execução da proposta pedagógica (LDB, art. 12, VII).

## 2. Objetos publicáveis

| Objeto de origem | No Mural | O que vai a público |
|---|---|---|
| Ação do plano | Ação | título, situação, prazo, **(v1.1) o cargo ou a função do responsável**, não o nome; o nome só de servidor no exercício da função e por escolha explícita do gestor (MP-04); resumo público opcional; evidência vinculada |
| Meta do plano | Meta | descrição, indicador, linha de base, alvo, última medição |
| Documento (PPP, plano) | Documento | nome, tipo, versão atual e descrição curta opcional. **(v1.1)** A ata não entra como documento: a reunião tem o próprio tipo |
| Relação institucional | Parceria | **(v1.1) só entidade com CNPJ** (MP-02): nome, CNPJ, assunto, finalidade, status, vigência, área temática e base legal (texto livre). A relação com família ou pessoa física nunca é publicável |
| Reunião | Reunião | título, data e **(v1.1) as "deliberações para o Mural"**, um campo próprio escrito para publicar, nunca a ata (MP-01). Pode trazer "aprovada pelo conselho escolar em dd/mm" |
| Pesquisa | Consulta | título, total de respostas, contagem e percentual por opção das perguntas de escolha, metodologia breve e período. **(v1.1)** Só com 10 respostas ou mais; opções com menos de 3 respostas vão para "outras" (MP-03) |
| **(v1.1)** Dinheiro do PDDE | Demonstrativo | **o recebido** (dado oficial do FNDE) e **o gasto** (autodeclarado pela gestão), agregados por exercício e destinação. Nunca a lista de bens com marca, modelo ou local de guarda |

**Regra transversal.** O Mural nunca publica:
- resposta livre de pesquisa;
- contato de pessoa;
- nome de responsável externo;
- texto de ata;
- dado de aluno.

## 3. Publicação, atualização e histórico

- **O controle.** Todo objeto publicável tem dois estados visíveis: "Publicado no Mural" (com a data) e "Não publicado". Tudo começa não publicado.
- **Ver antes de publicar (v1.1).** Antes de confirmar, o gestor vê exatamente a entrada como vai aparecer.
- **Despublicar.** Um clique com confirmação. A entrada sai do feed na hora; o objeto da gestão não muda.
- **Atualização.** A entrada acompanha o objeto de origem (por exemplo, a ação concluída) e mantém a data da primeira publicação.
- **(v1.1) A projeção publicada é guardada** (MP-09). Hoje, apagar um plano, uma reunião ou uma pesquisa apaga tudo em cascata. O Mural guarda o que foi ao ar e quando, com quem publicou e quem despublicou. A exclusão da origem tira a entrada do feed e a mantém como histórico interno.
- **Documentos.** Só a versão atual; o histórico de versões fica privado.

## 4. A página pública da escola

- **Acesso:** sem login. **(v1.1)** É renderizada no servidor para ser indexável; a SPA sozinha não é lida pelos buscadores (MP-08).
- **Listagem:** cronológica, com filtro por tipo e paginação.
- **Cada entrada:** o tipo, o título, os campos, a data e o selo fixo **"dado autodeclarado pela gestão"**. O recebido do PDDE leva o selo do dado oficial, com a fonte.
- **(v1.1) O denominador é público** (MP-06, decisão do developer). Por tipo, quantos objetos a escola tem e quantos publicou (ex.: "3 de 12 ações do plano"). Um mural seletivo sem o denominador vira propaganda; a literatura só apoia o dado que se pode conferir.
- **(v1.1) A contestação** (MP-07). Cada parceria tem "contestar esta informação", e quem responde é o gestor da escola (decisão do developer). A contestação fica registrada com a data e a resposta. Sem resposta num prazo a definir, a entrada mostra "contestada".
- **(v1.1) Texto curto, em linguagem simples.** O boletim obrigatório da Califórnia fracassou por ser ilegível.

## 5. A rede (v1.1)

Decisões do developer:
- **Ver e suspender.** A secretaria vê o Mural de todas as escolas da rede (o feed do território, com login) e pode suspender o Mural de uma escola ou da rede inteira. Suspender tira tudo do ar e não apaga nada.
- **O período eleitoral fica a critério da rede.**
  - A vedação de publicidade institucional nos três meses antes da eleição alcança também o que já estava no ar (Lei 9.504/1997, art. 73, VI, "b", e a jurisprudência do TSE). Vale só para a esfera em disputa.
  - A rede liga o "modo período eleitoral", com as datas, e o Mural das suas escolas sai do ar no período.
  - O produto lembra a rede quando o período se aproxima. Não liga sozinho.
  - Se o Mural é publicidade institucional, fica **a confirmar com o jurídico**.

## 5a. A identidade da escola (#980, rodada PZ)

Decisões do developer em 17/12 ([`avaliacoes/2026-12-17-mural-personalizacao.md`](../personas/publicos/avaliacoes/2026-12-17-mural-personalizacao.md)):
- **A foto da escola** (a capa): uma imagem, no alto da página e na prévia do link (`og:image`). **Sem pessoa identificável na v1**, nem nomes, símbolos ou slogans de gestão, com a declaração a cada envio e o texto alternativo. O arquivo publicado é reduzido e sem metadados.
- **Os links das redes sociais:** só links, nunca o feed; Instagram, Facebook, YouTube, TikTok e sites `.gov.br` e `.edu.br`; a rede escolhe quais as escolas podem ligar.
- **A retirada:** qualquer pessoa, sem login. A imagem sai do ar no primeiro pedido, até a escola ou a rede revisar. A rede retira e repõe; o que a rede retira, só a rede repõe.
- **A revisão vale (#984, rodada PE, decisão do developer 17/12):** a imagem revisada e mantida fica no ar nos pedidos seguintes; o pedido vai à fila da escola e da rede, e a rede segue podendo retirar. Uma imagem nova (outro arquivo) volta à regra do primeiro pedido. O cartão do Mural avisa a escola das imagens fora do ar e dos pedidos na fila.
- **O quadro da rede em escala (#985, rodada PE):** a fila primeiro (as imagens fora do ar ou com pedido aberto, o pedido mais antigo no alto); as demais, por escola e sob demanda, numa rota que confere o vínculo. Os pedidos vêm numa consulta só: o número de consultas não cresce com o número de imagens.
- **A galeria** (#981): até 12 imagens, com as mesmas regras da foto da escola. A imagem pode ser ligada a uma ação, meta, parceria ou ao PDDE publicados e aparece dentro da publicação, com a data (PZ-06); com a publicação fora do ar, a imagem sai junto. A rede pode desligar a galeria (PZ-05).

## 6. O painel do gestor

- **Contador:** quantos conteúdos estão no Mural e quantos objetos publicáveis ainda não foram publicados.
- **É um lembrete suave:** não obriga a publicar nada.

## 7. Privacidade e LGPD

As regras não negociáveis da v1.0 ficam, mais as da v1.1:
- deliberações próprias para o Mural;
- só entidade com CNPJ vira parceria;
- mínimo de respostas na consulta;
- o cargo no lugar do nome;
- o demonstrativo agregado.

A base é a "transparência por desenho" do guia CGU/ANPD (nov. 2026): separar de antemão o que serve ao controle social do que precisa de proteção. **Um teste automatizado** confere que nenhuma entrada pública traz contato, resposta livre, nome de responsável externo, CPF ou texto de ata.

## 8. Fora da v1

- Perfil público de gestor, seguir, feed social e notificações.
- Comentários e interação, salvo a contestação da parceria.
- Publicação co-assinada pelo conselho.
- Agregação estatística sobre o Mural e exportação em formato aberto (P4 e P6 pedem; fica para depois).

## 9. Em aberto (decisão do developer, 17/12: "mantenha em aberto por hora")

**Confirmado pelo developer em 17/12, ao fechar o épico #962** (eram propostas da implementação):
- **O prazo da contestação:** a escola responde em **15 dias**; passado o prazo, a página mostra que a escola não respondeu.
- **A área temática das parcerias:** só a que vem da base das associações (CNPJ da Receita); nem tags livres nem lista própria.
- **Os limiares das pesquisas:** mínimo de **10 respostas** para publicar e opção com **menos de 3** em "outras". O critério do Saeb por escola, no documento do Inep, segue não lido.
- **O demonstrativo do PDDE** só vai ao ar com o gasto registrado no plano: o recebido sozinho daria a impressão de que a escola não gastou.

Seguem em aberto:
- A política de moderação, além da contestação respondida pelo gestor.
- A herança entre gestões: quem edita o Mural quando a direção muda.

## 10. Critérios de aceite (MVP)

1. O controle de publicação nos sete objetos, com a prévia, a confirmação e a despublicação em um clique.
2. A página pública da escola, renderizada no servidor, com os tipos, o filtro, a paginação, o selo e o denominador.
3. Nenhum dado pessoal em entrada pública, verificado por teste automatizado.
4. A entrada acompanha a origem; a exclusão da origem vira histórico interno.
5. A despublicação e a suspensão pela rede tiram a entrada do feed em menos de um segundo.
6. A rede vê o Mural das escolas, suspende e liga o modo período eleitoral.
7. A contestação da parceria, respondida pelo gestor.
8. O contador no painel do gestor.
