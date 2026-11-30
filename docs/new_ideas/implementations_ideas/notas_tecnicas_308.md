# Nota técnica 308: a estimativa frágil pelo peso (#667)

Um PR: #669. Achado QG-13 da 13ª avaliação da P5 (o peso da estimativa na
seleção de MT).

## O problema

A marca "estimativa frágil" (#663) contava meses estimados (4 ou mais). Só
que o número de meses não diz quanto a estimativa muda a folha:
- um mês pela metade que já está no valor de um mês típico não soma nada;
- dois meses que faltam podem subir a folha em quase 20%.

Em MT 2025, Tabaporã (6 meses, +0,0%) era frágil. Poconé (2 meses, +18,2%)
e Porto Alegre do Norte (3, +22,9%) não eram, e são justamente as duas que
só entram no quadro pela estimada.

## Decisões (do developer)

- **Peso da estimativa:** `(estimada − declarada) / declarada`, em %.
- **Estimativa frágil:** peso acima de 10%.
- Só o peso decide a marca. Os meses estimados ficam como detalhe.

## Construção

- `EduMaps::Model::Redes`:
  - `peso_estimativa($estimada, $declarada)` e `estimativa_fragil($peso)`,
    com `$FRAGIL_MIN_PESO = 10`, usados pela comparação e pelo painel
    (`folha_por_aluno_rede`);
  - o corte em `criterio_gasta.fragil_min_peso`.
- Tela:
  - o peso ao lado da declarada, no aviso e na dependência do quadro;
  - a nota e a legenda com o corte;
  - o CSV com `peso_estimativa_pct`;
  - no painel da rede, o cartão com o peso e a marca.
- MT 2025: 10 redes frágeis, entre elas Poconé e Porto Alegre do Norte.
  Tabaporã e Salto do Céu deixam de ser frágeis.

## Nota

A variável global foi declarada depois de `folha_por_aluno_rede`, que a
usa. O `prove` de três arquivos passou porque rodou antes dessa edição. A
suíte inteira acusou o erro de compilação, que entrou corrigido no PR.
Declarar os `our` no topo do módulo evita o problema.
