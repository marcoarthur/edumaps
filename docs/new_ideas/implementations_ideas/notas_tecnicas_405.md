# Nota técnica 405: quem mora em volta da escola (#1179)

Ciclo de 2027-01-02 (modo autônomo, merge com o CI verde). Uma rodada de personas (AI) e um PR, mergeado com o CI verde. O LXC segue fora até ~2027-01-06.

## O que foi construído

| PR | Issue | Entrega |
|---|---|---|
| #1180 | #1179 | A área de influência responde quem mora em volta da escola (renda do responsável, analfabetismo e saneamento do entorno, por raio), com o aviso do sigilo do IBGE; o texto sem jargão; o demo `gestor-influencia` |

### A leitura que já chegava e não aparecia

O `EduMaps::Model::Influencia->status` anexa a cada anel o `entorno` de `clean.escola_entorno_socioeconomico` (#137, bloco B), com os 17 campos. A tela usava dois, a população e a densidade. A mudança é só de tela.

- **As funções puras** ficam em `constants/influencia.js`:
  - `formatPct`: proporção em [0,1]; abaixo de 0,5% vira "menos de 1%", para não ler "0%" como ausência do problema;
  - `formatReais`, `leiturasEntorno` e `fraseEntorno`; a frase só diz o que tem dado;
  - `avisoSigilo`: dispara com cobertura abaixo de 0,95 ou setor suprimido.
- **D-AI-2:** a renda per capita fica de fora. A coluna existe, mas o IBGE não publica a renda per capita por setor (#238), e ela vem nula.
- **O raio:** começa em 1 km (D-AI-1). Se o raio não existe na camada, a tela usa o primeiro que houver.

### O texto

O título perde "(IVET)". A legenda dos raios passa a falar de "a poucos passos", "o bairro" e "a região". O rodapé troca "influencia-v1 · tier buffer · Censo 2025" por uma frase com a data do cálculo, os dois Censos e o método. O "?" e o estado "ainda não calculada" deixam de falar em materialização.

### O demo

`gestor-influencia`: no banco de fixtures, a escola do seed ganha a mesma coordenada do `escola-entorno`. Os três buffers são feitos com `ST_Buffer` sobre `geography` e convertidos para SRID 4674, como na camada real. O entorno é fictício, e o raio de 1 km tem um setor suprimido, para mostrar o aviso. A limpeza apaga a camada e o entorno do INEP do seed. A cobertura passa a 34 de 58 (59%).

## Armadilhas

- A descrição do demo tem teto de 300 caracteres (`demo.meta`); a primeira versão passou e o teste caiu antes de gravar.
- "1 km" passa a aparecer duas vezes (botão e legenda): o teste antigo usa `selector: "span"`.

## Testes

- vitest: 277 arquivos e 2226 testes passam; o build passa.
- Demo `gestor-influencia` (62 s narrado).
- CI verde; imagens locais reconstruídas, o bundle conferido pelo testid e as duas filas de pé.

## Pendências

- A leitura agregada do entorno poderia ser pública (P6): decisão do developer.
- A comparação com o município pediria outro dado na resposta.
- O LXC (~06/01): o deploy acumulado, e conferir lá o entorno real (o Docker local não tem a tabela preenchida).
