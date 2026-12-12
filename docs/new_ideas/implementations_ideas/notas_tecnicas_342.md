# Nota técnica 342: onde o IDEB perde, na rede e entre as redes (#880–#882)

Ciclo de 2026-12-12, depois da nota 341. A rodada de personas DX
(`docs/personas/publicos/avaliacoes/2026-12-12-ideb-decomposto-rede.md`) mostrou que o IDEB decomposto
respondia à escola, mas não à rede nem à comparação entre as redes. O developer aprovou as três issues, e a PR #883
as entregou.

## O que foi construído

| Issue | Pergunta | Entrega |
|---|---|---|
| #880 (DX-01) | Quais escolas da rede perdem o IDEB pela reprovação? | Um bloco no contexto do IDEB da rede: as escolas por caso, a lista do fluxo que mais tira ao que menos tira, as escolas sem SAEB à parte, e o CSV. |
| #881 (DX-02) | O IDEB subiu porque se aprova mais ou porque se ensina mais? | A série de N e P na escola e na rede (as medianas, com as escolas por edição e o aviso de composição); a frase da variação; `rendimento_<etapa>` na base de análise. |
| #882 (DX-03) | Onde a reprovação mais derruba o IDEB? | A página pública `/ideb/fluxo-redes`: as redes municipais da UF ou do país pelo quanto o fluxo tira da escola mediana, com CSV. |

## Decisões

- **A variação separada com a conta exata do produto:** N1·P1 − N0·P0 = ΔN·(P0+P1)/2 + ΔP·(N0+N1)/2. Na escola, as duas partes somam a variação de N × P. Na rede, a conta usa as medianas, uma aproximação que a documentação diz.
- **A composição da série muda.** O INEP publica o IDEB só das escolas com participação suficiente no SAEB, e na rede municipal de SP a contagem vai de 83 a 537 por edição. A série mostra o número de escolas de cada edição e avisa quando a maior contagem passa de 1,5 vez a menor.
- **A rede é lida pelas escolas do município**, como no contexto do IDEB (municipal ou estadual). A mediana que separa "o fluxo" de "os dois" é a da rede na edição, a mesma do painel da escola.
- **Entre as redes:**
  - só as redes municipais, com 15 escolas ou mais com IDEB;
  - a marca vai para as redes em que a escola mediana perde 0,5 ponto ou mais (42 das 192 nos anos finais de 2023);
  - o aviso diz que a ordem é descritiva, e que o fluxo depende também da rede.
- **Público.** O bloco da rede seguiu a página do contexto do IDEB, que é aberta (o IDEB por escola é público no INEP).
- **Os testes ficam na UF ZZ, com os anos reais (2019 a 2023).** Um ano no futuro, como o 2093 do ciclo anterior, mudaria o max(ano) global de outros testes rodando em paralelo.

## Validação

- **Feira de Santana**, anos finais de 2023: o fluxo pesa em 10 escolas, os dois em 9 e o aprendizado em 2. A série atribui +0,3 à nota e +0,5 ao rendimento, e o aviso de composição aparece (de 7 a 29 escolas).
- **Taubaté:** o fluxo pesa em 1 das 34 escolas.
- **Testes:** Perl com 274 arquivos e 2.559 testes; vitest com 218 arquivos e 1.881 testes; build ok. CI verde.

## Pendências

- O LXC (a partir de 18/12): a change `ideb_indicador_rendimento` e as imagens.
- A validação visual das duas telas pelo developer.
- Backlog do épico #689:
  - #697 (o esperado pelo contexto), que pede uma rodada de P1 e P2;
  - #698 (os indicadores do INEP), que exige download.
