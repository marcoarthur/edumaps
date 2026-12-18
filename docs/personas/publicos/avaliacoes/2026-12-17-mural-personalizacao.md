# Avaliação: a personalização do Mural (rodada PZ, 2026-12-17)

**O que se avalia:** a pergunta do developer em 17/12, logo depois do ciclo dos vídeos: "como personalizar o Mural, para que o gestor apresente uma foto da escola e uma galeria de imagens, além de links para as redes sociais onde a escola já participa". É uma proposta, não uma funcionalidade entregue.

**Quem avalia:**
- **Tech Lead:** a viabilidade;
- **Estrategista de negócios:** o lugar no plano;
- **as personas de público** a que se aplica: P1, P2, P3, P5 e P6.

A P4 não se aplica: imagem e link não são dado de pesquisa. A especialista geoespacial também não.

**Material:**
- a spec do Mural (`analises/mural-publico-spec.md`, v1.1) e a página pública `/mural/<INEP>`, com os dados de demonstração dos vídeos (escola 60974001, Vila Esperança/ZZ);
- a literatura, numa seção nova de [`mural-publico-literatura.md`](../../analises/mural-publico-literatura.md#rodada-pz-2026-12-17-a-personalização-do-mural).

## A proposta contra o que existe

| A proposta supõe | O que existe | Diferença |
|---|---|---|
| uma foto da escola | a página é só texto: o nome, o município, o INEP e a lista | nada de imagem; a página nem tem a prévia de link (`og:image`) que aparece no WhatsApp |
| uma galeria de imagens | os documentos e as reuniões já recebem arquivo (até 10 MB, PNG e JPEG aceitos) e o documento já vai ao Mural com o arquivo, se o gestor confirmar que conferiu | não há tratamento de imagem: nada reduz a foto do celular (de 3 a 12 MB), nada apaga os metadados (o GPS do EXIF) e o servidor não tem biblioteca de imagem |
| links para as redes da escola | não há campo de link na escola | precisa de um campo novo, com regra de domínio |
| a escola publica o que quiser | a regra do Mural é a "transparência por desenho": cada tipo tem uma projeção e o filtro de dados pessoais; tudo começa não publicado | a imagem é o primeiro conteúdo que o filtro não lê: um rosto ou um nome numa placa não se detectam por texto |
| — | o modo período eleitoral (#961) tira o Mural inteiro do ar | a foto, a galeria e os links saem juntos, sem regra nova |

## Avaliações

**Tech Lead.** *Viável, em duas partes de custo diferente.*
- **Os links e a capa são baratos:** um campo de links com domínios aceitos e a capa como uma imagem só, que vira também o `og:image` da página.
- **A galeria é o caro:**
  - reduzir a imagem e apagar os metadados pede uma biblioteca nova no backend (o `Imager`, com a libjpeg e a libpng nas três imagens e no LXC) ou a redução no navegador com a conferência no servidor (o tipo pelos bytes e um limite de tamanho);
  - o caminho que recomendo é o navegador reduzir (no máximo 1600 px, JPEG ou WebP, o que já apaga o EXIF) e o servidor recusar o que passar de 600 KB, conferir os bytes do formato e remover os blocos de metadados que sobrarem;
  - **o disco:** o `/opt` do LXC tem 8,1 GB livres. Com a capa e até 12 imagens de no máximo 600 KB, são cerca de 8 MB por escola: 100 escolas de piloto cabem; o Brasil inteiro não (essa conta fica para depois dos pilotos).
- **O que pede:** a galeria liga a cada imagem um texto alternativo obrigatório (acessibilidade) e a data; não entra imagem sem o texto.

**Estrategista de negócios.** *Adotaria.* A capa e a prévia do link no WhatsApp são o que faz a diretora divulgar o Mural, e um Mural divulgado é o que a secretaria do piloto mostra. Não muda o preço nem os públicos; entra como melhoria do Mural. **O risco é de imagem do produto:** um caso de foto de criança sem autorização num piloto custa mais que a funcionalidade inteira; a regra precisa ser restritiva desde o início.

**P1 — Gestor escolar.** *Adotaria com ressalvas.*
- **O que quer:**
  - a foto da fachada no alto, para a família reconhecer a escola;
  - a galeria com a festa junina, a feira de ciências e a reforma do banheiro;
  - o link do Instagram, onde a escola já posta tudo.
- **O que funciona:** o link leva ao Instagram, onde as fotos dos alunos já estão, sob as autorizações que a escola colheu na matrícula.
- **Barreiras:**
  - **bloqueia (PZ-01):** se a galeria aceitar foto com aluno, a responsabilidade pelo consentimento fica com ela, e ela não tem como provar a autorização de cada família. Prefere que o Mural **não aceite** aluno identificável e diga isso na tela, a ter de conferir foto por foto;
  - **atrapalha (PZ-04):** a foto sai do celular com 4 MB; se precisar reduzir no computador, ela desiste;
  - **detalhe:** quer escolher a ordem das fotos e trocar a capa sem apagar as outras.

**P2 — Secretaria municipal.** *Adotaria em piloto, com condição.*
- **O que quer:** que o Mural das escolas pareça da rede, com o nome da secretaria, e que nenhuma escola publique o que a prefeitura não pode publicar.
- **Barreiras:**
  - **bloqueia (PZ-02):** a foto do prefeito ou do secretário na inauguração, ou o slogan da gestão, é promoção pessoal (CF, art. 37, §1º), e a responsabilidade é da autoridade. Pede a regra na tela ("sem pessoas em destaque, sem nomes, sem símbolos de gestão") e o poder de **retirar uma imagem** de qualquer escola da rede, além do de suspender o Mural inteiro, que já tem;
  - **atrapalha (PZ-05):** quer escolher se a rede permite a galeria (padrão: permitida) e quais redes sociais as escolas podem ligar, porque algumas prefeituras proíbem perfil próprio de escola;
  - **detalhe:** o brasão do município não entra: é símbolo, e a escola não o controla.

**P3 — Rede privada.** *Adotaria com ressalva.* A vitrine é a razão de ela olhar o Mural (rodada MP), e a foto e o link do Instagram são o que a vitrine pede. **Atrapalha:** as regras pensadas para a escola pública (nada de pessoa em destaque) são mais restritivas que o marketing dela; ela aceita, porque o Mural é transparência, não anúncio, e a escola privada faz o marketing no próprio site.

**P5 — Órgãos de controle e conselhos.** *Adotaria com ressalva.*
- **O que quer:** a foto da obra feita com o PDDE, antes e depois, ao lado do demonstrativo: é evidência que o conselho usa.
- **Barreiras:**
  - **atrapalha (PZ-06):** a galeria solta, sem ligação com uma entrada, vira propaganda e dilui o "N de M". Pede que a imagem possa ser **ligada a uma entrada** (a ação concluída, a obra) e que a data apareça;
  - **atrapalha (PZ-07):** a foto do equipamento comprado mostra o que roubar e onde (a regra do PDDE agregado, na v1.1). A tela avisa que a foto de equipamento não mostra marca, sala ou local de guarda.

**P6 — Terceiro setor e jornalismo de dados.** *Adotaria com ressalva.*
- **O que quer:** o jornalista quer achar o perfil oficial da escola sem confundir com perfil de pais ou de ex-aluno; a OSC quer ver as fotos das atividades da parceria.
- **Barreiras:**
  - **atrapalha (PZ-03):** perfil falso ou pessoal ligado como se fosse da escola. Pede que o link seja só de domínio conhecido, com o aviso "perfil mantido pela escola; o EduMaps não confere o conteúdo";
  - **atrapalha (PZ-08):** precisa de um canal para pedir a retirada de uma imagem (de uma criança, de uma pessoa sem autorização) que não dependa da diretora responder em 15 dias.

## Achados

| Código | Gravidade | Achado | Encaminhamento proposto |
|---|---|---|---|
| PZ-01 | bloqueia | A galeria com aluno identificável põe na escola (e no EduMaps) um consentimento que ninguém pode conferir (LGPD, art. 14; ECA, art. 17) | **sem aluno identificável na v1**: a regra na tela, uma declaração a cada envio ("não há criança ou adolescente identificável") e o canal de retirada (PZ-08). Para foto com aluno, o caminho é o link da rede social da escola |
| PZ-02 | bloqueia | Foto de autoridade, nome ou slogan de gestão é promoção pessoal (CF, art. 37, §1º) | a regra na tela ("sem pessoas em destaque, sem nomes, sem símbolos ou slogans"), na mesma declaração; a legenda passa pelo filtro de dados pessoais e não aceita nome próprio conhecido de cargo; a rede retira a imagem |
| PZ-03 | atrapalha | Link para perfil pessoal ou falso, e o feed embutido que rastreia quem lê | só links (nunca o feed), de domínios aceitos (Instagram, Facebook, YouTube, TikTok, o site `.gov.br` ou `.edu.br`), em `https`, com `rel="nofollow noopener"` e o aviso de que o perfil é mantido pela escola |
| PZ-04 | atrapalha | A foto do celular é grande e carrega o GPS nos metadados | o navegador reduz (até 1600 px, JPEG ou WebP); o servidor confere o formato pelos bytes, recusa acima de 600 KB e apaga os blocos de metadados que restarem |
| PZ-05 | atrapalha | A rede quer decidir se permite a galeria e quais redes sociais | no quadro da rede: galeria permitida ou não (padrão: permitida) e a lista de redes aceitas |
| PZ-06 | atrapalha | A galeria solta vira propaganda e dilui o "N de M" | a imagem pode ser ligada a uma entrada publicada (ação, meta, parceria, PDDE) e aparece nela com a data; a galeria geral tem limite (12 imagens) |
| PZ-07 | atrapalha | Foto de equipamento mostra o que roubar e onde | aviso na tela ao ligar uma foto ao PDDE: sem marca, sala ou local de guarda |
| PZ-08 | atrapalha | Falta um canal de retirada de imagem (ECA Digital, art. 29, por analogia) | "pedir a retirada desta imagem" em cada imagem, sem login (com a mesma isca e o mesmo limite por IP da contestação): a imagem **sai do ar na hora** e volta só se a escola ou a rede a revisar; a rede é avisada |
| PZ-09 | detalhe | A capa é a prévia do link no WhatsApp | a capa vira o `og:image` (e o título e a descrição já existentes viram `og:title` e `og:description`) |
| PZ-10 | detalhe | Imagem sem texto alternativo é inacessível | o texto alternativo é obrigatório (de 10 a 200 caracteres), pelo mesmo filtro de dados pessoais |
| — | em aberto | A herança entre gestões (spec §9) | as imagens são da escola, não do gestor; ficam na troca de direção, como o resto do Mural |
| — | a confirmar com o jurídico | Se o Mural é serviço "de acesso provável" por crianças (ECA Digital, art. 1º) | o desenho acima já atende ao art. 29 e não rastreia quem lê |

## Leitura da curadoria

- **A pergunta tem três pedidos de risco muito diferente:**
  - **os links** são baratos e de risco baixo, se forem só links de domínio conhecido;
  - **a capa** é barata e é o que faz o Mural circular (a prévia no WhatsApp);
  - **a galeria** é cara (tratamento de imagem e disco) e de risco alto (criança e promoção pessoal).
- **O desenho que responde aos dois bloqueios** é o de uma galeria **sem pessoa identificável**: a fachada, os espaços, a obra, o mural pintado, a horta. A foto com aluno fica no Instagram da escola, onde a autorização é dela. Isso não é perder a função: é separar de antemão o que vai ao Mural, como a ata e as deliberações (a "transparência por desenho").
- **A imagem ligada a uma entrada** (a obra do PDDE, a ação concluída) é o que dá à galeria valor de controle social (P5), e não só de vitrine.

## Encaminhamento proposto (as issues só com o OK do developer)

1. **Issue A: a identidade da escola no Mural.**
   - Links das redes sociais (PZ-03) e a lista da rede (parte de PZ-05).
   - A capa, uma imagem só, com a declaração (PZ-01, PZ-02), a redução no navegador e a conferência no servidor (PZ-04), o texto alternativo (PZ-10) e o `og:image` (PZ-09).
   - O canal de retirada (PZ-08), que já vale para a capa.
2. **Issue B: a galeria**, depois da A.
   - Até 12 imagens, a ordem, a ligação a uma entrada com a data (PZ-06) e o aviso do PDDE (PZ-07).
   - A rede permite ou não a galeria e retira uma imagem (PZ-05, PZ-02).
   - Os vídeos de demonstração dos dois fluxos (#975).
3. **Fora da v1:** foto com aluno identificável, vídeo, feed embutido, brasão e logotipo da rede.

## Decisões do developer (17/12)

"Pode confirmar as quatro decisões e abrir as issues":
1. **Sem aluno identificável na v1** (PZ-01). A foto com aluno fica nas redes da escola, pelo link.
2. **A imagem sai do ar no primeiro pedido de retirada** (PZ-08), sem login, até a escola ou a rede revisar.
3. **A ordem:** primeiro a **#980** (a foto da escola, os links e o pedido de retirada); a **#981** (a galeria ligada às entradas) só depois do aceite da #980.
4. **Os domínios aceitos:** Instagram, Facebook, YouTube, TikTok e sites `.gov.br` e `.edu.br`.

## Decisões pedidas ao developer (respondidas acima)

1. **Sem aluno identificável na v1** (PZ-01), com a foto de aluno ficando no Instagram da escola pelo link?
2. **O canal de retirada** (PZ-08): a imagem sai do ar no primeiro pedido, sem login, até a escola ou a rede revisar?
3. **A ordem:** a issue A (links, capa e retirada) primeiro e a B (galeria) depois do aceite dela?
4. **Os domínios aceitos** nos links: Instagram, Facebook, YouTube, TikTok e sites `.gov.br` e `.edu.br`?
