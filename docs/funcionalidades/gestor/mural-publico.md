---
titulo: Mural Público da Escola
modulo: gestor
status: ativo
audiencia: [gestor, comunidade, secretaria]
relacionadas: [planos-gestao, documentos-planos, relacoes-institucionais, reunioes-atas, pesquisas, dinheiro-da-escola, visao-da-rede]
---

# Mural Público da Escola

> Módulo: `gestor` · Status: 🟢 ativo (épico #962) · Público: gestor, comunidade, secretaria

## O que é

Uma página pública da escola, sem login, com parte do que a gestão já registra. A escola não escreve nada de novo: publica com um clique e despublica com outro. O que pode ir ao Mural:
- as ações e as metas do plano;
- os documentos (a versão atual);
- as parcerias com entidades com CNPJ;
- as deliberações das reuniões, escritas para publicar;
- o resultado agregado das pesquisas;
- o demonstrativo do PDDE: o recebido, que é dado oficial, e o gasto, autodeclarado.

## Capacidades (planejadas)

- **Publicar com prévia.** O gestor vê a entrada como ela vai aparecer antes de confirmar. Tudo começa não publicado, e despublicar tira a entrada do ar na hora.
- **Página da escola.** A página é indexável e cronológica, com filtro por tipo. Cada entrada tem o selo "dado autodeclarado pela gestão". Por tipo, a página mostra quantos itens a escola tem e quantos publicou.
- **Proteção de dados.** O Mural nunca publica a ata, resposta livre de pesquisa, contato de pessoa ou a relação com família. Pesquisa só com 10 respostas ou mais. O responsável de uma ação aparece pelo cargo.
- **Contestação.** Uma entidade pode contestar a parceria publicada, e o gestor responde.
- **A rede.** A secretaria vê o Mural das escolas, pode suspendê-lo e liga o modo período eleitoral, a seu critério.
- **Histórico.** Fica guardado o que foi ao ar e quando, mesmo que a origem seja apagada.
- **A identidade da escola.** A foto da escola no alto da página e na prévia do link compartilhado, sem pessoa identificável, e os links das redes sociais da escola. Qualquer pessoa pode pedir a retirada de uma imagem, que sai do ar na hora até a escola ou a rede revisar.
- **A galeria.** Até 12 imagens, sem pessoas identificáveis. Ligada a uma ação, meta, parceria ou ao PDDE, a imagem aparece junto da publicação, com a data: o registro do que foi feito.

O Mural é voluntário e não substitui o portal de transparência da prefeitura ou do estado.

## Andamento

- **#953 (a base):** pronta. O sistema guarda o que foi ao ar com a data e com quem publicou ou despublicou. Mostra a prévia antes de publicar e acompanha as mudanças da origem. Quando a origem é apagada, a entrada vira histórico interno. Um filtro barra CPF, e-mail, telefone e os campos que nunca vão a público. O contador e o feed público funcionam pela API.
- **#955 (ações e metas do plano):** pronta. Na tela do plano, cada ação e cada meta têm "Publicar no Mural", com a prévia e a confirmação, e "Tirar do Mural", com confirmação. A ação mostra o cargo ou a função do responsável; o nome só aparece se o gestor escolher, e só para servidor no exercício da função. A ação pode ter um resumo curto para as famílias. Nunca vão o custo, o fornecedor nem o texto da nota ou da ata. A meta mostra o indicador, a linha de base, o alvo e a última medição. Plano em rascunho não publica; plano arquivado sai do Mural. O painel do gestor mostra quantos itens estão publicados de quantos poderiam estar.
- **#954 (a página pública):** pronta. Cada escola tem uma página aberta, sem login e legível pelos buscadores, com o que publicou: a mais recente primeiro, filtro por tipo, páginas, o selo de autodeclarado em cada entrada, o "N de M" por tipo e o aviso de que o Mural é voluntário e não substitui o portal de transparência. O painel da escola leva ao Mural.
- **#956 (documentos):** pronta. Em "Documentos e planos", cada documento tem "Publicar no Mural". Vão o nome, o tipo (PPP, regimento, plano…), a versão atual com a data e uma descrição curta opcional. O arquivo só vai se o gestor escolher e confirmar que conferiu que ele não tem dado pessoal; o link público serve sempre a versão atual, e o histórico de versões fica privado. Ata não entra como documento: entra pela reunião.
- **#957 (parcerias e a contestação):** pronta. Na relação institucional, "Publicar no Mural" só funciona para entidade com CNPJ válido; a relação com família ou pessoa física nunca vai. Vão o nome, o CNPJ, o assunto, a finalidade, a situação, a vigência e a base legal; com o CNPJ na base das associações, também o cadastro na Receita e a área de atuação. Nunca vão o responsável da entidade, o e-mail, o telefone e o endereço. Na página pública, qualquer pessoa pode "contestar esta informação", sem login; o gestor lê o texto e responde (a contestação aparece na frase do alto do painel; a resposta, na página do Mural da escola, #1010), e a resposta aparece na página. Sem resposta em 15 dias (proposta; a definir com o developer), a entrada mostra que a escola não respondeu no prazo. O texto de quem contesta não aparece na página.
- **Decidido pelo developer (17/12):** a escola responde à contestação em 15 dias; a área temática da parceria é só a da base das associações.
- **#958 (as deliberações das reuniões):** pronta. A ata nunca vai a público. Na reunião realizada, o gestor escreve à parte as "deliberações para o Mural" e, se houver, a data em que o conselho escolar as aprovou; a prévia mostra exatamente o texto publicado. Vão o título, a data e as deliberações; nunca a ata, a pauta, os participantes, o local ou o link.
- **#959 (as pesquisas, como consulta à comunidade):** pronta. Vai só o resultado agregado: o título, o período, o total de respostas, a metodologia breve (a do gestor ou um texto padrão que diz que não é amostra estatística) e, das perguntas de escolha, a contagem e o percentual por opção. Precisa de pelo menos 10 respostas; a opção com menos de 3 respostas entra em "outras" (e "outras" com menos de 3 mostra só "menos de 3"); as respostas livres nunca vão. Os limiares (10 e 3) são decisão do developer (17/12); o critério do Saeb por escola, no documento do Inep, segue não lido.
- **#960 (o demonstrativo do PDDE):** pronta. Por exercício, a versão digital do demonstrativo que a UEx já afixa na escola (Res. CD/FNDE 15/2021): o recebido, dado oficial do FNDE por destinação (custeio, capital e data do pagamento), com o selo e a fonte; o gasto, o total executado nas ações do plano de gestão pagas com o PDDE, com o selo de autodeclarado; o saldo estimado e uma nota opcional da escola. Só o agregado: nunca a lista do que foi comprado, o fornecedor ou a nota fiscal. Sem o gasto registrado no plano, o demonstrativo não vai ao ar (decisão do developer, 17/12).
- **#961 (a rede):** pronta. A secretaria vê o Mural de todas as escolas da rede (quantas publicaram, quantas publicações, a situação de cada uma e as publicações mais recentes do território), suspende o Mural de uma escola ou da rede inteira (sai do ar na hora, com o motivo interno, e nada é apagado) e liga o modo período eleitoral com as datas, que tira do ar o Mural das escolas da rede, inclusive o já publicado. O produto sugere as datas e lembra a rede quando a eleição da sua esfera se aproxima; não liga sozinho. Se o Mural é publicidade institucional fica a confirmar com o jurídico.
- **#980 (a foto da escola e as redes sociais, rodada PZ):** pronta. O gestor põe uma foto da escola no alto do Mural, que aparece também na prévia do link no WhatsApp. A foto não pode mostrar pessoa identificável (aluno, servidor, autoridade) nem nomes, símbolos ou slogans de gestão: a regra está na tela, e cada envio leva a declaração. O texto alternativo é obrigatório. O navegador reduz a foto, o que apaga a localização do celular, e o servidor confere de novo o formato, o tamanho e os metadados. Os links das redes sociais vão só como link, nunca o feed, e só de Instagram, Facebook, YouTube, TikTok e sites `.gov.br` ou `.edu.br`; a rede escolhe quais as escolas podem ligar. Qualquer pessoa pode pedir a retirada da foto, sem login: ela sai do ar na hora, e a escola lê o motivo e repõe ou apaga. A rede vê os pedidos, retira (só ela repõe o que retirou) e repõe. Fora do ar pela rede, a foto e os links saem junto. Decisões do developer (17/12): sem aluno identificável na v1; retirada no primeiro pedido; os cinco domínios.
- **#981 (a galeria, rodada PZ):** pronta. O gestor põe até 12 imagens na galeria, com as mesmas regras da foto da escola: sem pessoa identificável, com a declaração, o texto alternativo, a redução no navegador e a conferência no servidor. Cada imagem pode ser ligada a uma ação, meta, parceria ou ao PDDE já publicados e aparece dentro da publicação, com a data da foto; a imagem sem ligação vai à galeria da página. Quando a publicação sai do ar, a imagem ligada sai junto. Na foto do PDDE, a tela pede para não mostrar marca, sala ou local de guarda dos equipamentos. A ordem é da escola. O pedido de retirada vale para cada imagem. A rede pode desligar a galeria das suas escolas: ela sai do ar, e nada é apagado.
- **#984 (a retirada no piloto, rodada PE):** pronta. A revisão vale: depois que a escola ou a rede revisa um pedido e mantém a imagem, os pedidos seguintes vão à fila, e a imagem segue no ar; a rede segue podendo retirar, e uma imagem nova volta à regra do primeiro pedido (decisão do developer, 17/12). A frase do alto do painel do gestor avisa as imagens fora do ar e os pedidos novos, com o link para a página do Mural da escola (#1010), onde ficam o atalho até a foto ou a galeria. O quadro da rede separa as fotos fora do ar das que seguem no ar com pedido na fila.
- **#986 (os textos da imagem, rodada PE):** pronta. O texto alternativo da foto e das imagens da galeria recusa os cargos de autoridade (prefeito, vereador, secretário de, deputado, governador, senador, presidente da Câmara, nos dois gêneros e sem acento), no envio e na edição, com a regra da promoção pessoal; o órgão ("Secretaria Municipal de Educação") passa. A galeria leva o selo de dado autodeclarado, a data aparece como "informada pela escola", e o leitor de tela não lê a descrição duas vezes.
- **#1004 (as retiradas para o conselho, rodada GM):** pronta. O documento da rede para o conselho mostra os pedidos de retirada de foto do ano e o que foi decidido (pela escola ou pela secretaria), só em totais da rede: nunca a escola, o texto do pedido ou a foto. Quem decide por último é a secretaria; o conselho passa a ver.
- **#998 (o nome de lugar no texto da imagem, rodada GM):** pronta. O cargo que faz parte do nome da própria escola (como o Censo o escreve) ou de um lugar ("Escola Estadual Governador Valadares", "Praça Prefeito Mário Covas") passa: é homenagem. Antes, 2,0% das escolas públicas não conseguiam descrever a própria fachada. A pessoa segue recusada ("o prefeito visita a escola"), e o filtro passa a recusar também primeira-dama, ministro, presidente da República e emenda parlamentar.
- **#985 (o quadro da rede em escala, rodada PE):** pronta. O quadro da secretaria abre pela **fila**: as fotos fora do ar ou com pedido de retirada, de todas as escolas, o pedido mais antigo primeiro. As demais fotos ficam por escola e só carregam quando a secretaria abre a escola. O número de consultas do quadro não cresce com o número de imagens.

## Referências

- Spec v1.1: [`docs/analises/mural-publico-spec.md`](../../analises/mural-publico-spec.md)
- Avaliação (rodada MP): [`docs/personas/publicos/avaliacoes/2026-12-17-mural-publico.md`](../../personas/publicos/avaliacoes/2026-12-17-mural-publico.md)
- Literatura: [`docs/analises/mural-publico-literatura.md`](../../analises/mural-publico-literatura.md)
