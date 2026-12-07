# Nota técnica 327: a rodada com todas as personas (#778–#782)

Ciclo de 2026-12-06. Uma rodada com os seis públicos depois da nota 326, e as cinco histórias que ela abriu. Os merges foram feitos com o OK do developer.

## O ponto de partida

A rodada (`docs/personas/publicos/avaliacoes/2026-12-06-todas-as-personas.md`) usou os dados reais carregados e achou cinco perguntas sem resposta na tela (DS-01 a DS-05):
- a declaração impossível dos mínimos contava como dado;
- a pendência da prefeitura no FNDE só aparecia na área logada;
- a escola e a rede não viam a evolução das próprias matrículas;
- o mercado do raio não tinha o total por edição;
- a pesquisa não tinha o dinheiro por município numa base.

## O que foi construído

| Issue | PR | Peça |
|---|---|---|
| #778 (DS-01) | #783 | **`minimos-v3`: a faixa plausível.** MDE de 0% a 60%, Fundeb 70% de 0% a 150%, VAAT de 0% a 100%. Fora dela, a declaração continua visível, recebe a marca "fora do plausível" e sai das contagens de abaixo e na margem. |
| #779 (DS-02) | #784 | **A situação das escolas municipais no FNDE na página pública** do município, com a pendência da escola (UEx) separada da da prefeitura (EEx/EM). |
| #780 (DS-03) | #785 | **A evolução das matrículas da escola e da rede** (`MatriculasSerie`), por etapa, nas três edições do Censo carregadas, no painel público da escola e no painel da rede. |
| #781 (DS-04) | #786 | **O total do mercado privado do raio** por edição, em duas linhas: os concorrentes e o mercado inteiro, com as unidades da mesma mantenedora. A frase separa o crescimento das escolas que já existiam da entrada e do fechamento de escolas. |
| #782 (DS-05) | #787 | **O CSV do dinheiro dos municípios da UF** na base de análise, por exercício, com 30 colunas: os mínimos, o repasse federal por aluno, as lacunas, a execução e as pendências do FNDE. Tem dicionário com a fonte de cada coluna. |

## Decisões

- **Fora do plausível não é "abaixo".** Um Fundeb de 5.569,93% é erro de declaração, não descumprimento. Contar como "cumpre" ou "abaixo" punha manchete onde havia erro de digitação. O valor fica visível para quem quiser cobrar a correção.
- **Uma UF e um exercício por vez** no CSV do dinheiro, mantendo a decisão de 2026-11-16 sobre a base pública. O país inteiro (27 arquivos) e a série ficam para a assinatura.
- **Os mesmos modelos das telas.** O CSV chama `MinimosEducacao->redes`, `Redes->repasse_federal`, `ExecucaoEducacao->por_ente` e `PddePrestacao->_pendencias`. Um teste compara o CSV com a resposta da comparação de redes.
- **Cada bloco só no próprio exercício.** Os modelos caem no ano padrão quando o pedido não tem dado. O CSV deixa a célula vazia em vez de misturar anos na mesma linha.
- **As escolas que fecharam ficam fora da soma do mercado.** Elas são contadas à parte, com os alunos da edição inicial. Somar uma escola que deixou de existir confundiria "o mercado encolheu" com "uma escola fechou". As sem coordenada no Censo não podem ser postas no raio, então a contagem é um mínimo.
- **Duas linhas no mercado só quando há mesma mantenedora.** Sem ela, as duas linhas seriam iguais.

## Resultados

- **SP 2025:** 411 de 645 redes declararam; 22 abaixo, 49 na margem e 2 fora do plausível, iguais no CSV e na comparação.
- **Taubaté:** repasse de R$ 247 por aluno; 82,7% da dotação da Educação pago.
- **Escola 35005466, a 1 km:** as privadas foram de 6.523 a 6.883 alunos (+5,5%), sem escola nova e com 2 fechadas (46 alunos em 2023). A 2 km: +5,0%.
- **Main combinado:** backend com 247 arquivos e 2.349 testes; vitest com 188 arquivos. Docker local reconstruído, com o md5 conferido.

## O que deu errado e foi corrigido

- **A primeira frase das fechadas** dizia "2 pararam ou fecharam", sem o sujeito. Agora é "2 escolas pararam ou fecharam".
- **A frase repetia o sinal:** "cresceu +5,5%". Agora o sinal só aparece na comparação dos concorrentes.
- **O teste do CSV esperava "na margem"** num Fundeb de 71,2%, que está 1,2 ponto acima do mínimo, portanto "cumpre". O teste passou a usar 70,6%.
- **Um comando de shell trazia por engano um `ln` sobre `/dev/null`** e foi bloqueado pelo classificador antes de rodar. Foi refeito sem o trecho.
