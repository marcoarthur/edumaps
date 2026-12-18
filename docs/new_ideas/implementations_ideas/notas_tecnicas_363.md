# Nota técnica 363: as associações do entorno nas Relações institucionais (#989)

Ciclo de 2026-12-18, depois da nota 362. Liga a lista das associações perto da escola, que até então só aparecia no cartão da oficina do Projeto de Formação, às Relações institucionais. A diretora acha a associação, registra a parceria com um clique e, com a parceria acertada, publica no Mural sem redigitar. Atende ao que a rodada OS ([`avaliacoes/2026-12-16-oscs-parceiras.md`](../../personas/publicos/avaliacoes/2026-12-16-oscs-parceiras.md)) deixou em aberto: a busca fora do cartão do PDDE, a ligação com as relações e a medida OS-09.

O PR foi mergeado com o OK do developer, depois de ele assistir ao vídeo.

| PR | Issue | O quê |
|---|---|---|
| #990 | #989 | Procurar as associações perto da escola e registrar a parceria nas relações |

## O que foi construído

- **O modelo `EduMaps::Model::Associacoes`.** A lista sai do perfil do assessor e passa a servir o cartão da oficina e a busca.
  - `entorno`: até 3 km pela distância (30 no máximo); com menos de três, as cinco mais perto até 20 km; o total do município; a escola sem localização vê as do município, sem distância.
  - Os filtros (o nome sem acento, com `contrib.unaccent`, e a área) valem para todas as listas e totais. O `%`, o `_` e a barra invertida da busca são tratados como texto.
  - `por_cnpj`: a associação da base pelo CNPJ.
- **As rotas do gestor:**
  - `GET /api/gestor/:cod_inep/relacoes/associacoes?q=&area=`: as listas, com `entidade_id` quando a associação já é entidade da escola. A localização não sai na resposta.
  - `POST /api/gestor/:cod_inep/relacoes/associacoes/:cnpj`: 201 quando abre a relação, 200 quando reaproveita, 400 para CNPJ que não tem 14 dígitos, 404 fora da base e 409 quando o nome já é de outra entidade com outro CNPJ.
- **O registro (uma transação):**
  - procura a entidade pelo CNPJ; senão, pelo nome. A entidade com o mesmo nome e sem identificador ganha o CNPJ e mantém o tipo;
  - a entidade nova tem o tipo "Instituições parceiras", o CNPJ formatado e só o dado institucional (nome, razão social, área e bairro, com a origem e a edição em `atributos`);
  - a relação de parceria (aberta, prioridade média, a próxima ação "confirmar se a associação existe e atende") é reaproveitada enquanto está aberta; concluída, o próximo registro abre outra.
- **A medida (OS-09):** `indicadores_relacoes` conta as relações que vieram da busca (total, em aberto e concluídas). Só a escola vê.
- **As telas:**
  - "Procurar perto da escola", na aba Entidades externas, com o nome, a área e as três listas;
  - "Registrar nas relações" na busca e no cartão da oficina, que vira o link para a relação;
  - o cartão "Parcerias a partir da busca de associações" nos indicadores.

## Decisões de design

- **O tipo da entidade é "Instituições parceiras", não "associação".** É a categoria padrão das Relações e já tem lugar nos indicadores por grupo. A issue dizia "associação"; o PR registrou a troca.
- **Só o dado institucional.** O endereço e o contato do cadastro de CNPJ podem ser de uma pessoa (o endereço da sede é, muitas vezes, a casa do presidente). A associação informa o contato à escola (OS-06).
- **A neutralidade.** Só a distância ordena; a tela diz a fonte e a edição do cadastro e que a área vem da atividade declarada. Não há nota, ordem por qualidade nem "recomendadas".
- **O nome em conflito dá 409.** Duas entidades com o mesmo nome e CNPJs diferentes confundiriam o histórico. A diretora resolve, renomeando a entidade que já existe.
- **A origem fica em `atributos`.** A medida conta as relações com `origem = associacoes-v1`, sem coluna nova e sem migração.

## Medição (a regra da rodada LX)

No LXC, com as 268.068 associações, na escola mais densa de São Paulo (35177374, com 2.489 associações a até 3 km):

| | antes | depois |
|---|---|---|
| a lista e o total, com o nome e a área | 687 ms | 60 a 90 ms |
| a lista e o total, sem filtro | — | cerca de 70 ms |
| o município, com o nome (escola sem localização; 17.499 em SP) | — | 94 ms |

Com o nome e a área no mesmo `WHERE`, o planejador trocava o índice espacial por uma varredura da tabela inteira. O raio foi para um CTE materializado, com o filtro aplicado depois.

## O que apareceu no caminho

- O vídeo mostrou um defeito antigo no cabeçalho da relação: "Quilombo(Instituições parceiras)", sem o espaço. Corrigido.
- O primeiro título do vídeo passava de 80 caracteres, o limite que o runner dos demos confere; foi encurtado.

## Números

- **Backend:** 304 arquivos e 3.023 testes. O novo é `t/04-api/gestor/relacoes_associacoes.t` (7 blocos).
- **Vitest:** 230 arquivos, com a busca e o registro na página e o registro pelo cartão.
- **Vídeo novo `relacoes-associacoes`:** 105 s, 20 falas, sem sobreposição.
- **LXC:** o backend e o frontend; sem migração.

## Pendências

- A #986 (os textos da imagem: PE-04 a PE-06) segue aberta, à espera do developer.
- As áreas do Mapa das OSCs (OS-01) dependem da consulta ao Ipea, ainda não feita.
