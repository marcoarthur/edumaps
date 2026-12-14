# Nota técnica 345: a ajuda do Painel de Configuração (#887)

Ciclo de 2026-12-13 a 14, depois da nota 344. O developer pediu uma página de ajuda que explique cada item da configuração, aberta pelo botão "Ajuda" do Painel, portanto só para administradores. A PR #888 entregou.

## O que foi construído

- **O texto de cada item, no backend:** `EduMaps::Config::Ajuda` guarda a introdução das 6 categorias, a de 10 grupos e, para cada um dos 49 itens, "o que faz", "quando mexer" e, quando cabe, o padrão e o cuidado.
- **A rota `GET /api/admin/config/ajuda`**, atrás do mesmo `_require_admin` do resto do Painel: junta a árvore da configuração (rótulo, descrição, tipo, opções, exemplo, "em breve", "sensível") com a ajuda, **sem nenhum valor**.
- **A página `/config/ajuda`:** a introdução, a busca (sem acento) com a contagem, a navegação por categoria e um bloco por item, com âncora pela chave.
- **Os acessos:** o link "Ajuda" no cabeçalho do Painel e "Ajuda deste item" ao lado de cada campo do editor, que abre a página na âncora do item.

## Decisões

- **A ajuda não vai para `docs/ajuda/`.** Essa pasta é publicada no GitHub Pages, que é público; a ajuda do Painel descreve segredos, integrações e limites internos e é servida pela API de admin. Em `docs/ajuda/administrador/configuracoes-da-plataforma.md` fica só onde encontrá-la.
- **O texto mora ao lado da árvore, e um teste os mantém juntos:** todo item da árvore precisa de "o que faz" e "quando mexer", e nenhuma ajuda pode sobrar para uma chave que não existe. Item novo sem ajuda quebra o CI.
- **Nada de valor na resposta:** nem o atual nem o exemplo de um segredo. A página serve para entender, e não para conferir o que está gravado.
- **Abrir em aba nova:** o roteador da SPA só olha o caminho, não a âncora; o link com `#chave` abre a página inteira, que rola até o item e dá o foco a ele.
- **Só o que se pode afirmar:** frases sobre efeitos não conferidos no código (a reimpressão do QR, o envio pausado, o "religar" da vigia) foram reescritas para dizer só o que o item faz.

## Testes

- `t/04-api/admin/config_ajuda.t`: o gate da cobertura (49 itens, todos com os dois campos, nenhuma ajuda órfã); 401 sem sessão e 403 para quem não é admin; as 6 categorias na ordem; nenhum `value` na resposta.
- `ConfigAjudaPage.test.js` (5) e o teste dos links no `ConfigPage.test.js`.
- Suítes: backend com 277 arquivos e 2.692 testes; frontend com 220 arquivos e 1.889 testes; o build passa. CI verde.
- Docker local: md5 do backend e o bundle do frontend conferidos; a rota sem sessão devolve 401; os workers seguem de pé.

## Pendências

- O LXC, depois de 18/12 (só código; não há change de banco neste ciclo).
