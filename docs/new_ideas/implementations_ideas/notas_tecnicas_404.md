# Nota técnica 404: o cadastro da diretora procura a escola pelo nome (#1177)

Ciclo de 2027-01-01, à noite (modo autônomo, merge com o CI verde). Uma rodada de personas (CG) e um PR, mergeado com o CI verde. O LXC segue fora até ~2027-01-06.

## O que foi construído

| PR | Issue | Entrega |
|---|---|---|
| #1178 | #1177 | O cadastro procura a escola pelo nome, com a UF e a rede; a escola aparece confirmada antes do cadastro; a paralisada não é escolhível; o texto da confirmação pela secretaria; o demo `gestor-acesso` |

### A escola pelo nome (CG-01)

- **Reuso.** O `InputAutocomplete` e o `fetchSchoolSuggestions` da busca de escolas, sobre `/api/school/suggestions`, que lê `clean.censo_escolas` (uma linha por escola, a do Censo mais recente, #1081). A resposta ganha `uf` (`sg_uf`) e `rede` (de `tp_dependencia`). Os campos antigos seguem iguais, e a busca de escolas continua funcionando.
- **O quadro da escola.** Pelo nome, pelo INEP digitado ou pelo INEP da URL (o link "Você é o gestor?" da busca), a escola aparece antes do botão. O INEP resolve pelo `/api/school/:inep/info`, que tem `escola`, `municipio`, `uf` e `tipo`. O envio exige a escola escolhida, e o backend continua conferindo se o INEP existe (`escola_existe`).
- **D-CG-2.** A sugestão da paralisada ou extinta aparece com a marca, como na busca, e a escolha é recusada com a frase do porquê.

### A confirmação (CG-02)

A confirmação pela rede (`_conta_confirmada_ok`, #897) só é exigida quando a rede da escola tem conta. No cadastro, a escola escolhida ainda não diz isso, e perguntar exigiria uma rota anônima que revelaria quais redes usam o EduMaps. Por isso um texto só serve a todos (D-CG-3).

### O demo

`gestor-acesso`: a escola fictícia 60974008 ("Escola Municipal Sucupira") vai ao `censo_escolas` do banco de fixtures. Está entre as vizinhas que a limpeza já apaga, com as contas delas e o que as referencia. O vídeo tira a sessão da diretora do seed (`addInitScript`), porque quem chega ainda não tem conta. A cobertura passa a 33 de 58 (57%).

## Armadilhas

- Com o INEP resolvido, o campo some e dá lugar ao quadro. O teste antigo procurava o valor no campo (`getByDisplayValue`) e passou a procurar o quadro.
- O cache da busca de escolas (`cache_school_search`, quando ligado) serve a resposta antiga, sem `uf` nem `rede`, até vencer. A tela aguenta a falta dos dois.

## Testes

- `t/04-api/school/situacao.t`: a UF e a rede na sugestão.
- vitest: 277 arquivos e 2223 testes passam; o build passa.
- Demo `gestor-acesso` (45 s narrado).
- CI verde; imagens locais reconstruídas, md5 conferido e as duas filas de pé.

## Pendências

- A senha aceita 6 caracteres (detalhe da rodada CG, para uma passada de segurança).
- O LXC (~06/01): o deploy acumulado.
