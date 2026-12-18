# Nota técnica 361: a personalização do Mural (a foto, as redes sociais e a galeria, #980 e #981)

Ciclo de 2026-12-17, depois da nota 360. Nasceu da rodada PZ ([`avaliacoes/2026-12-17-mural-personalizacao.md`](../../personas/publicos/avaliacoes/2026-12-17-mural-personalizacao.md)), sobre como o gestor personaliza o Mural.

**Decisões do developer (17/12):**
- sem aluno identificável na v1;
- a imagem sai do ar no primeiro pedido de retirada;
- a #980 antes da #981;
- os domínios aceitos: Instagram, Facebook, YouTube, TikTok, `.gov.br` e `.edu.br`.

Cada PR foi mergeada com o OK dele, depois de ele assistir ao vídeo.

| PR | Issue | O quê |
|---|---|---|
| #982 | #980 | A foto da escola, os links das redes sociais e o pedido de retirada |
| #983 | #981 | A galeria, ligada às publicações, e a rede que a permite |

## O que foi construído

- **A imagem conferida em Perl puro (`Mural::Imagem`).** O backend não tem biblioteca de imagem (nem Imager, nem ImageMagick, nem ExifTool), e instalar uma em todos os ambientes não valia para duas operações. A conferência:
  - **o formato** pelos bytes iniciais, só JPEG e WebP (o SVG é recusado: pode carregar script);
  - **as dimensões** lidas do próprio arquivo (o SOF do JPEG; os blocos VP8, VP8L e VP8X do WebP): no máximo 1600 px e no mínimo 200 px, e até 600 KB;
  - **a limpeza:** no JPEG saem os segmentos APP1 a APP15 e os comentários (EXIF com GPS, XMP, ICC); no WebP, os blocos EXIF e XMP, e as bandeiras do VP8X são zeradas;
  - a imagem limpa é conferida de novo antes de gravar.
- **A redução no navegador** (`reduzirImagem.js`): `createImageBitmap` com a orientação aplicada, o canvas e o JPEG, em tentativas de qualidade e tamanho até caber em 600 KB. Redesenhar já descarta o GPS; o servidor confere de novo, porque o cliente não é confiável.
- **O arquivo servido** com `nosniff`, `Content-Security-Policy: default-src 'none'` e, na página pública, `no-cache`, para a retirada valer no próximo acesso.
- **A página pública:**
  - a capa e as tags de prévia (`og:image` absoluto, com o tipo, o tamanho e o texto alternativo, e `twitter:card`);
  - os links com `rel="nofollow noopener noreferrer"` e o aviso "Perfis mantidos pela escola";
  - a galeria "A escola em imagens";
  - as imagens ligadas dentro da publicação, com a data.
- **Os links:**
  - `https`, sem usuário nem porta, e o host na lista de cada rede (o domínio do site por sufixo);
  - a rede social exige o caminho do perfil;
  - um link por rede; a rede escolhe quais as escolas podem ligar (sem linha na tabela, todas).
- **A retirada:**
  - formulário sem login, com a isca (`site`) e o limite de 3 por dia por origem;
  - a origem é o IP real atrás do nginx (`client_ip_app`). A contestação, que usava o `remote_address`, foi corrigida junto: no Docker local, todo mundo dividia o IP do nginx.
- **O que a rede retira, só a rede repõe.** A escola pode apagar.
- **A galeria:**
  - `mural_imagens.papel` passa a aceitar `'galeria'`, com a `ordem`, a `entrada_id` (FK com `ON DELETE SET NULL`) e a `data_foto`;
  - a visibilidade de cada imagem é calculada a cada acesso: não retirada, a galeria permitida pela rede, a publicação ligada no ar e o Mural da escola no ar.
- **O feed público continua sem o id da entrada** (regra do `mural.t`). A página HTML pede o id por uma opção interna (`com_id`) só para pôr a imagem na publicação.
- **LGPD:** as cinco tabelas novas são internas, sem GRANT ao `edumaps_leitor`, e estão na lista do `leitor_grants.t`.

## Decisões de design

- **Sem biblioteca de imagem.** Ler o cabeçalho e cortar segmentos é pouco código e roda igual no host, no Docker, no LXC e no CI. O custo é não recomprimir no servidor: a redução fica no navegador, e o servidor recusa o que passar dos limites.
- **O id aleatório no nome do arquivo**, fora da URL pública: a URL usa o id da linha, e o arquivo da imagem trocada é apagado.
- **A imagem ligada segue a publicação:** quando a publicação sai do ar, a imagem não fica solta na galeria. A ligação continua guardada e volta com a publicação.
- **A retirada no primeiro pedido** (decisão do developer). O abuso é contido pelo limite por origem e pela revisão da escola, que repõe com um clique.

## O que apareceu no caminho

- O botão nativo do arquivo aparecia em inglês no vídeo ("Choose File"). Foi trocado por um botão próprio em português.
- O título da publicação no seletor da galeria saía com a acentuação quebrada ("pÃ¡tio"): o `->>` do jsonb devolve bytes sem decodificar. Ele passou pelo `decode_json`, como o resto do Mural, e o teste usa um título com acento.
- No CI, o teste da #980 e o da galeria dividiam o limite de retirada do 127.0.0.1. Cada arquivo agora manda o seu `X-Real-IP` (endereço de documentação).
- O `t/05-tasks/normas_busca.t` falhou uma vez na suíte local com `-j4` e passa isolado: instável, sem relação com o Mural.

## Números

- **Backend:** 301 arquivos e 2.988 testes. Os novos são `mural_imagem.t`, `mural_identidade.t` (8 blocos) e `mural_galeria.t` (10 blocos).
- **Vitest:** 230 arquivos.
- **Vídeos:** `mural-identidade` (106 s, 22 falas) e `mural-galeria` (76 s, 16 falas), sem sobreposição. As imagens são desenhos fictícios gerados no navegador, sem pessoas. O Mural tem agora 10 vídeos.
- **LXC:** as migrações `mural_identidade` e `mural_galeria`, o backend e o frontend.

## Pendências

- Aluno identificável fica fora da v1. Se um dia entrar, precisa de autorização por família e de revisão.
- O canal no YouTube segue para o futuro: 95% das funcionalidades em vídeo antes de abrir.
