# Avaliação: a personalização do Mural entregue (rodada PE, 2026-12-17)

**O que se avalia:** a foto da escola, os links das redes sociais e a galeria, como entregues nas PRs #982 (#980) e #983 (#981). A rodada PZ ([`2026-12-17-mural-personalizacao.md`](2026-12-17-mural-personalizacao.md)) avaliou a proposta; esta confere o que foi entregue contra os achados PZ-01 a PZ-10 e procura o que só aparece com o produto pronto.

**Quem avalia:**
- **Tech Lead:** o código e o deploy;
- **Estrategista de negócios:** o lugar no plano;
- **as personas de público** P1, P2, P3, P5 e P6.

A P4 não se aplica: imagem e link não são dado de pesquisa.

**Material:**
- a ficha (`funcionalidades/gestor/mural-publico.md`), as três ajudas (gestor, comunidade e rede) e a spec (§5a);
- os vídeos `mural-identidade` e `mural-galeria`, com os dados de demonstração (escola 60974001, Vila Esperança/ZZ; as imagens são desenhos fictícios, sem pessoas);
- os testes `mural_identidade.t` e `mural_galeria.t` e os mocks do painel do gestor e do quadro da rede.

## Os achados da PZ contra o que foi entregue

| PZ | Pedido | Entregue | Situação |
|---|---|---|---|
| PZ-01 | sem aluno identificável, a regra na tela, a declaração | a regra no cartão da foto e no da galeria; a declaração a cada envio, guardada com o texto | ✅ |
| PZ-02 | a regra contra a promoção pessoal; a legenda **não aceita nome de autoridade**; a rede retira | a regra e a retirada pela rede (só ela repõe) | 🟡 a legenda passa só pelo filtro de CPF, e-mail e telefone (PE-04) |
| PZ-03 | só links, de domínios aceitos, com o aviso | `https`, os cinco domínios, o caminho do perfil, `nofollow noopener noreferrer` e "Perfis mantidos pela escola" | ✅ |
| PZ-04 | a redução no navegador e a limpeza no servidor | até 1600 px e 600 KB no navegador; o servidor confere os bytes e tira o EXIF (o teste confere que o GPS sai) | ✅ |
| PZ-05 | a rede escolhe a galeria e as redes | as duas opções no quadro da rede; desligar não apaga | ✅ |
| PZ-06 | a imagem ligada a uma entrada, com a data; o limite de 12 | ligada a ação, meta, parceria ou PDDE, dentro da publicação, com a data; sai junto quando a publicação sai do ar | ✅ |
| PZ-07 | o aviso do PDDE | aparece ao escolher o PDDE | ✅ |
| PZ-08 | a retirada sem login, na hora, e **a rede avisada** | a retirada funciona; a rede vê o total no quadro | 🟡 ninguém é avisado ativamente (PE-02), e o pedido repetido derruba de novo a imagem já revisada (PE-01) |
| PZ-09 | a capa como `og:image` | `og:image` absoluto, com o tipo, o tamanho e o texto alternativo, e `twitter:card` | ✅ |
| PZ-10 | o texto alternativo obrigatório | de 10 a 200 caracteres, pelo filtro de dados pessoais | ✅ (a legenda o repete: PE-06) |

## Avaliações

**Tech Lead.** *Entregue como desenhado, com uma dívida de escala.*
- **Conferido no código:**
  - a imagem servida responde 304 pela ETag e pela data (o `reply->file` do Mojolicious): o `no-cache` não faz a família baixar de novo;
  - o `rex prepare` sincroniza sem `--delete`: as imagens enviadas no LXC (`var/uploads/<INEP>/mural/`) não são apagadas no deploy;
  - o `/opt` do LXC tem 8,1 GB livres: com no máximo cerca de 8 MB por escola, cabem mil escolas.
- **Atrapalha (PE-03):** o quadro da rede monta a lista de todas as imagens de todas as escolas e faz uma consulta de pedidos por imagem. Numa rede de 100 escolas com a galeria cheia, são 1.300 imagens e 1.300 consultas, a cada abertura e a cada ação (toda ação devolve o quadro inteiro). Pela regra da rodada LX, medir no LXC antes de piloto grande.

**Estrategista de negócios.** *Adotaria.* A capa e a prévia no WhatsApp estão prontas para o piloto. O risco do plano ("Imagem no Mural") está mitigado; o que sobra é operacional: a foto que some sem ninguém perceber (PE-02) e o abuso da retirada (PE-01). Os dois afetam a diretora que divulgou o link.

**P1 — Gestor escolar.** *Adotaria* (antes, com ressalvas: o bloqueio PZ-01 foi resolvido).
- **O que funciona:**
  - a foto da fachada sai reduzida do celular, sem passar pelo computador;
  - a ordem das fotos;
  - trocar a capa sem mexer na galeria;
  - a foto da obra pronta dentro da ação do plano.
- **Barreiras:**
  - **atrapalha (PE-02):** a foto sai do ar com um pedido, e ela só descobre se rolar o painel até o cartão da foto. O cartão do Mural, no alto, avisa da contestação pendente, mas não da imagem fora do ar. O link que ela mandou no grupo das famílias fica sem foto até ela notar;
  - **atrapalha (PE-01):** ela revisou, viu que a foto é só a fachada e repôs. No dia seguinte, outro pedido derruba a mesma foto, e de novo. Quem quiser pode manter a foto fora do ar indefinidamente, com três pedidos por dia por endereço (e o endereço do celular muda).

**P2 — Secretaria municipal.** *Adotaria em piloto* (a condição da PZ foi atendida em parte).
- **O que funciona:**
  - as redes sociais por rede e a galeria liga/desliga;
  - retirar com o motivo, que a escola vê e não pode desfazer.
- **Barreiras:**
  - **atrapalha (PE-04):** a PZ-02 pedia que a legenda não aceitasse nome de autoridade. Hoje "Inauguração da quadra com o prefeito João Silva" vai ao ar: o filtro só barra CPF, e-mail e telefone. A regra está na tela, mas a tela não a faz cumprir;
  - **atrapalha (PE-03):** para achar a foto com pedido, ela percorre a lista de todas as fotos de todas as escolas. Ela quer primeiro as que têm pedido ou foram retiradas, e as demais por escola, sob demanda.

**P3 — Rede privada.** *Adotaria com ressalva* (mantido). A foto e o Instagram são a vitrine que pediu. A ressalva da PZ (as regras da escola pública valem também para ela) segue aceita. Nada novo.

**P5 — Órgãos de controle e conselhos.** *Adotaria com ressalva* (mantido).
- **O que funciona:** a foto da obra do PDDE dentro do demonstrativo, com a data, e a imagem que sai do ar junto com a publicação.
- **Detalhe (PE-05):**
  - a data da foto aparece como fato ("· 20/09/2025"), sem dizer que foi informada pela escola;
  - a seção "A escola em imagens" fica fora das publicações e não tem o selo "dado autodeclarado", que cada publicação tem.

**P6 — Terceiro setor e jornalismo de dados.** *Adotaria com ressalva* (mantido).
- **O que funciona:** o perfil oficial pelo link, com o aviso, e o canal de retirada sem login, que ela pediu na PZ.
- **Detalhe (PE-06):** na galeria, a legenda repete o texto alternativo, e o leitor de tela lê a descrição duas vezes.

## Achados

| Código | Gravidade | Achado | Encaminhamento proposto |
|---|---|---|---|
| PE-01 | atrapalha | A imagem já revisada e reposta pela escola (ou pela rede) cai de novo no próximo pedido: dá para manter a foto fora do ar indefinidamente | **decisão do developer:** a imagem revisada e mantida fica no ar nos pedidos seguintes; o pedido novo vai à fila da escola e da rede, e a rede segue podendo retirar. Trocar o arquivo zera a revisão |
| PE-02 | atrapalha | A diretora só descobre a imagem fora do ar no cartão da foto; o cartão do Mural, no alto do painel, não avisa. Ninguém é avisado ativamente (a PZ-08 pedia "a rede é avisada") | o cartão do Mural mostra "N imagens fora do ar por pedido de retirada", com o link ao cartão, como já faz com a contestação; o aviso por e-mail ou mensagem fica para quando o Mural tiver notificação |
| PE-03 | atrapalha | O quadro da rede lista todas as imagens de todas as escolas, com uma consulta por imagem (1.300 numa rede de 100 escolas) | a lista mostra primeiro as imagens com pedido aberto ou retiradas pela rede; as demais, por escola, sob demanda; os pedidos numa consulta só; medir no LXC |
| PE-04 | atrapalha | A legenda aceita o nome de autoridade (PZ-02 pedia que não) | o texto alternativo recusa os cargos de autoridade (prefeito, vice, secretário de, vereador, deputado, governador, senador, com o feminino), com a mensagem da regra |
| PE-05 | detalhe | A data da foto e a galeria geral aparecem sem o selo de autodeclarado | "data informada pela escola" e o selo na seção da galeria |
| PE-06 | detalhe | Na galeria, a legenda repete o texto alternativo | a legenda visível fica escondida do leitor de tela (`aria-hidden`), ou mostra só a data |

**Não é achado:**
- o peso da página (a imagem responde 304);
- o deploy apagar as imagens (o rsync não apaga);
- o disco do LXC (cabem mil escolas);
- a herança entre gestões: as imagens são da escola, pelo INEP, e quem enviou vira nulo se a conta for apagada.

## Leitura da curadoria

- **O desenho da PZ chegou ao produto.** Os dois bloqueios (aluno identificável e promoção pessoal) têm a regra, a declaração e a retirada. O que falta é fazer a regra de promoção pessoal valer também no texto (PE-04).
- **A retirada imediata tem dois lados.** Protege a criança no primeiro pedido e, sem a revisão valer, vira instrumento para derrubar a foto de uma escola (PE-01). Junto com a diretora que não fica sabendo (PE-02), a foto pode ficar fora do ar dias seguidos sem ninguém perceber. É o ponto de atenção para o piloto.
- **PE-03 é escala:** não pesa na rede de demonstração, mas pesa na rede de cem escolas que o piloto da P2 pretende.

## Encaminhamento proposto (as issues só com o OK do developer)

1. **Issue A: a retirada no piloto (PE-01, PE-02).** A revisão vale nos pedidos seguintes (se o developer decidir) e o aviso no cartão do Mural.
2. **Issue B: o quadro da rede em escala (PE-03).** A fila dos pedidos primeiro, as demais por escola, e a consulta única, medida no LXC.
3. **Issue C: os textos da imagem (PE-04, PE-05, PE-06).** Os cargos de autoridade, o selo e a data informada, e a legenda sem repetição para o leitor de tela.

## Decisões do developer (17/12)

"Pode confirmar a decisão da PE-01 e abrir as issues":
1. **PE-01:** a imagem revisada e mantida fica no ar nos pedidos seguintes. O pedido vai à fila da escola e da rede, e a rede segue podendo retirar. Trocar o arquivo zera a revisão.
2. **As issues abertas:**
   - **#984:** a retirada no piloto (PE-01, PE-02);
   - **#985:** o quadro da rede em escala (PE-03);
   - **#986:** os textos da imagem (PE-04 a PE-06).

## Decisões pedidas ao developer (respondidas acima)

1. **PE-01:** a imagem revisada e mantida fica no ar nos pedidos seguintes (o pedido vai à fila; a rede segue podendo retirar)? Ou fica a regra atual, de sair do ar a cada pedido?
2. **As três issues** (A, B e C), nessa ordem?
