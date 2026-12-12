# Nota técnica 341: onde o IDEB perde, aprendizado ou fluxo (#871)

Ciclo de 2026-12-12, depois da nota 340. Inclui:
- a PR #878 (janelas nacionais no admin e o Marajó pela mesorregião do Censo, `elegibilidade-v2`);
- a PR #879, que fecha a #871 (épico #689), a última issue da consulta do diretor.

As duas foram mergeadas com o OK do developer.

## O que foi construído

| Peça | PR | O que entrega |
|---|---|---|
| #869/#866 | #878 (7a1aff12) | A tela `/config/adesoes` para as janelas nacionais. O Marajó passa a ser conferido pela mesorregião do IBGE que o Censo traz (`elegibilidade-v2`; gate de 42 casos). |
| #871 | #879 (9e2b3030) | O indicador de rendimento (P) na base, dos mesmos CSVs do INEP. O método `ideb-decomposto-v1` e o bloco "Onde o IDEB perde" no painel público. |

## Decisões

- **Sem download.** O P já estava nos arquivos do INEP da carga original (`VL_INDICADOR_REND_<ano>`); a carga só não o guardava. A change nova relê `/data` com colunas de texto (o arquivo tem vazios). As fixtures do CI têm os mesmos cabeçalhos. A mesorregião do Marajó também já estava no Censo.
- **O método é o do INEP.** IDEB = N × P (Fernandes, 2007), e o fluxo tira N × (1 − P), que é o IDEB sem reprovação nem abandono menos o observado. A conferência na base dá N × P a até 0,06 do IDEB em 705 mil linhas; a folga é a N guardada com duas casas.
- **O limiar de 0,3 ponto separa o aprendizado do fluxo.** Abaixo dele, o IDEB é quase todo aprendizado. Acima, a nota contra a mediana do município (mesma rede, etapa e edição, com pelo menos 3 escolas) separa o fluxo de "os dois". O limiar é desta versão do método e está documentado em `docs/analises/ideb-decomposto.md`.
- **Sem SAEB, não decompõe.** A edição mais nova sem SAEB (a EMEF nos anos finais de 2023) é dita à parte, com o rendimento; a decomposição fica na última edição com IDEB.
- **Um comentário errado no banco.** `aprovacao_si_4` era descrita como "indicador de rendimento", e é a taxa de aprovação da etapa. A change corrige o comentário.

## Validação

- Perl: 274 arquivos e 2.558 testes (novo `t/02-models/ideb_decomposto.t`: a conferência N × P na base, as frases e a mediana, INEP 60871001–4).
- vitest: 216 arquivos e 1.876 testes; build ok. CI verde.
- EMEF 35053454, anos iniciais de 2023: o fluxo tira 0,1 ponto, e a N de 4,53 fica contra a mediana municipal de 5,67. O caso é o aprendizado, a resposta ao "aprovo 98,6% e o meu IDEB é 4,5".

## Pendências

- O LXC (a partir de 18/12): a change `ideb_indicador_rendimento`, que precisa dos CSVs do IDEB no `/data` do banco, e as imagens.
- A validação visual do bloco pelo developer.
