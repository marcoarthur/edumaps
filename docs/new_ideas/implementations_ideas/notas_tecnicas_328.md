# Nota técnica 328: a rodada DT, do PDDE retido às redes que perdem alunos (#788–#791)

Ciclo de 2026-12-07. A rodada com os seis públicos depois da nota 327 achou quatro perguntas sem resposta na tela (DT-01 a DT-04). As quatro viraram histórias e foram entregues no mesmo dia. Cada plano teve as decisões do developer, e cada merge teve o OK dele.

## O ponto de partida

A rodada (`docs/personas/publicos/avaliacoes/2026-12-07-todas-as-personas.md`) usou as telas da nota 327 sobre os dados reais:
- a página dizia que a prefeitura tinha pendência no FNDE, mas não quanto dinheiro a escola deixou de receber;
- a rede e a escola perdiam alunos, e a tela não dizia para onde eles foram;
- a comparação de redes não tinha a evolução das matrículas;
- o mercado do raio mostrava as públicas só na edição atual.

## O que foi construído

| Issue | PR | Peça |
|---|---|---|
| #788 (DT-01) | #792 | **O PDDE devido e o pago pelo dono da pendência** (`pdde-retido-v1`). Na página pública, no CSV, no PDDE da rede e no documento, há três linhas: sem pendência, só da escola (UEx) e da prefeitura (EEx/EM). A escola com as duas pendências conta na prefeitura. A tela avisa que o FNDE não publica o motivo do pagamento retido. |
| #789 (DT-02) | #793 | **As outras redes do município.** Uma change nova, `censo_matriculas_serie_rede`, guarda a rede e o município da escola em cada edição. A carga lê `TP_DEPENDENCIA` e `CO_MUNICIPIO`, e 2023 e 2024 foram recarregados dos CSVs locais. O painel da rede mostra as redes do município e o total, por etapa. O painel da escola mostra a variação da rede ao lado de cada etapa. |
| #790 (DT-03) | #794 | **As matrículas das redes na comparação.** O bloco cobre todas as redes municipais da UF: as matrículas da primeira e da última edição, a variação, o repasse federal e a folha por aluno. Tem a frase da UF, o filtro "perdeu mais de X%" com "pelo menos 1.000 alunos" e o CSV. A variação aparece também na tabela das redes com folha. |
| #791 (DT-04) | #795 | **As públicas do raio no mercado.** Uma linha com o total por edição e uma linha por rede. As fechadas ficam à parte, como nas privadas. A frase põe o mesmo período ao lado do mercado privado. |

## Decisões

- **A rede de cada edição, não a de hoje.** Classificar 2023 pela rede de 2025 tiraria as escolas fechadas antes de 2025, que tinham 308 mil matrículas em 2023, e poria a escola que mudou de rede na rede errada. Na pergunta "para onde foram os alunos?", a escola privada que fechou é justamente o que importa. Por isso a change nova e a recarga, em vez da junção com `censo_escolas`.
- **Só com a rede carregada em todas as edições.** Antes da recarga, a edição antiga não tem a coluna e a soma sairia errada. As telas dizem "ainda não está carregada" (`serie_sem_rede`) em vez de mostrar um número incompleto.
- **A coincidência não é causa, e as três telas dizem isso.** O FNDE não publica o motivo de cada pagamento retido. O Censo não segue o aluno. O número de crianças do raio (Censo 2022) não tem série. Cada tela mostra o que aconteceu junto, com o aviso.
- **O dono da pendência: a prefeitura ganha do empate.** A escola com pendência da UEx e da EEx conta na linha da prefeitura, porque o pagamento à escola depende da prestação de contas da EEx.
- **As fechadas, a mesma regra em todo lugar.** No mercado, a pública fechada fica fora da soma e é contada à parte, como a privada (#781), para as duas linhas serem comparáveis. Na série por rede, a fechada conta enquanto existiu.
- **"Pelo menos 1.000 alunos" ligado por padrão.** Numa rede pequena, poucos alunos mudam muito o percentual. O filtro tira o ruído sem esconder nada.

## Resultados

- **Santa Rosa do Purus/AC (2025):** 47 escolas com pendência da prefeitura, R$ 247.072 devidos e nada pago.
- **Taubaté, de 2023 a 2025:** rede municipal −4,4%, estadual −14,6%, privadas +0,5% e o município −5,0%.
- **SP, de 2023 a 2025:** 469 de 645 redes municipais perderam alunos e 175 ganharam, com a soma em −2,4%. A rodada tinha medido 465 e −2,3%; a diferença vem das fechadas, que agora contam. Ilha Solteira lidera entre as redes de mil alunos ou mais, com −14,5%.
- **35005466, a 2 km:** as públicas perderam 331 alunos (−7,4%) e as privadas ganharam 820 (+5,0%). Por rede, a estadual caiu 13,8% e a municipal 0,5%.
- **Main ao fim do ciclo:** backend com 250 arquivos e 2.361 testes; vitest com 191 arquivos e 1.732 testes. Docker local reconstruído, com o md5 dos modelos e o bundle conferidos.

## O que deu errado e foi corrigido

- **Um teste paralelo falhou uma vez.** O teste da carga da série gravava a edição 2091 por um instante, e isso mudava as "três últimas edições" dos testes que rodavam ao mesmo tempo. A carga do teste passou a usar a edição 1991, abaixo das reais.
- **Uma imagem do frontend saiu velha.** Um rebuild em segundo plano leu a árvore de trabalho já no branch seguinte, antes das edições do frontend. A API estava certa, mas a página não tinha as linhas novas. A conferência visual pegou o problema. A imagem foi reconstruída, e o bundle passou a ser conferido pelo `data-testid` novo.
- **Faltavam espaços entre frases** no painel da escola. O Svelte corta o espaço em volta do `{#if}`, e agora o espaço é explícito.
- **O painel da rede foi conferido sem mexer na sessão do developer.** A conta temporária `visual.789@edumaps.test` entrou em `127.0.0.1:8080`, outra origem do navegador, e foi removida depois.

## Deploy no LXC

O roteiro (`docs/admin/deploy-lxc-2026-11-16.md`) tem os quatro itens. A ordem importa: primeiro `deploy_db_dev`, depois a recarga de 2023 e 2024 com `CensoMatriculasSerie`, e só então os deploys do backend e do frontend. O #790 depende da recarga.
