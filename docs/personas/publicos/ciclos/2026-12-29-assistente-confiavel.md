# Ciclo 2026-12-29: a resposta confiável do Assistente do Censo

- **Período:** 2026-12-29.
- **História:** PR #1097 (#1095: AC-01, AC-02, AC-04) e PR #1098 (o vídeo do Assistente).
- **Engenharia:** nota técnica 400.
- **Rodada de personas:** a rodada AC pediu. A entrega foi medida com as 10 perguntas da rodada (de 4 para 6 certas) mas não reavaliada pelas personas; os vereditos ficam **mantidos**.
- **Ambiente:** o LXC está fora desde 25/12. A entrega chega lá na volta.

## Resumo

- **"Qual é o IDEB da minha escola e da minha rede?"** O Assistente responde com a mesma consulta dos painéis: a escola, o oficial do INEP da rede e a média das escolas, cada um com o nome e a edição.
- **"Quantos alunos eu tenho, e a matrícula caiu?"** As matrículas por etapa e a série das edições saem de uma consulta pronta, a do painel.
- **"Posso confiar nesse número?"** A conferência lista todas as consultas. Um aviso amarelo diz qual número da resposta não veio de nenhuma delas. E a resposta não volta mais em branco.

## P1 — Gestor escolar (diretora de escola municipal)

**Veredito:** mantido. **Impacto alto:** as perguntas da escola que ela levaria à reunião (o IDEB, os alunos, a matrícula, os professores) saem certas e em menos de um minuto. Quando o modelo inventa um número, a tela avisa. O PDDE segue em #1096.

## P2 — Secretaria municipal

**Veredito:** mantido. **Impacto baixo:** a conta da rede ainda não entra no Assistente (AC-05, decisão do developer). Para a técnica que usa a conta de uma escola, o IDEB da rede sai o oficial, e as perguntas de lista da rede seguem instáveis.

## P3 — Rede privada (mantenedor)

**Sem impacto.** O mantenedor não tem conta de gestor de escola pública.

## P4 — Academia (pesquisadora)

**Sem impacto.** A pesquisadora usa a base de análise.

## P5 — Órgãos de controle (conselheiro do CACS/CAE)

**Sem impacto.** O conselheiro não tem conta de gestor.

## P6 — Terceiro setor (fundação)

**Sem impacto.** A fundação não tem conta de gestor.

## Adendo: o PDDE no Assistente (#1096, PR #1099)

- **P1, impacto médio:** "quanto recebi de PDDE em 2025?" sai com o valor do painel, R$ 10.018,00 em 3 repasses, e diz até que mês vai o ano aberto.
- **Os outros públicos:** sem mudança no impacto.

## Adendo: a rodada AE e o IDEB só da última edição (#1100, PR #1102)

- **P1, impacto alto:** o IDEB da escola agora vem só da edição atual. A etapa sem nota aparece dita, sem número antigo. Um "quantos professores…" errado agora ganha o aviso.
- **P2:** sem mudança. As contagens da rede (#1101) esperam o AC-05.
- **P3 a P6:** sem impacto.

## Adendo: as contagens da rede no Assistente (#1101, PR #1103)

- **P2, impacto médio:** "quantas escolas da rede ficam abaixo de 6?", "quantos alunos na creche da rede?" e "quais as 5 escolas com o IDEB mais baixo?" saem com os números do painel da rede e os nomes das escolas. Por ora só pela conta de escola: a conta da rede espera o AC-05.
- **P1, impacto baixo:** o gestor compara a escola com a rede do município sem sair do Assistente.
- **P3 a P6:** sem impacto.

## Adendo: a rodada AF e a escola em frases (#1104, PR #1106)

- **P1, impacto médio:** "quantos professores têm pós-graduação?", "a escola tem biblioteca e banheiro acessível?" e "quantas turmas e alunos por turma?" saem certos, sem nome de coluna. As turmas de 2025, que não estão na base, aparecem ditas.
- **P2:** sem mudança. A série da matrícula da rede (#1105) e a conta da rede (AC-05) seguem.
- **P3 a P6:** sem impacto.

## Adendo: a série da matrícula da rede (#1105, PR #1107)

- **P2, impacto médio:** "a rede perdeu ou ganhou matrícula de 2024 para 2025?" sai com a diferença certa, no total e por etapa, da mesma série do painel. Por ora pela conta de escola; a conta da rede espera o AC-05.
- **P1, impacto baixo:** o gestor vê se a queda da escola acompanha a da rede.
- **P3 a P6:** sem impacto.

## Adendo: a rodada AG, o SAEB e a educação especial (#1108, PR #1111)

- **P1, impacto médio:** as notas do SAEB e a aprovação saem com o IDEB. "Estou abaixo da rede?" compara todas as etapas. A educação especial (classes comuns, exclusivas, sala de AEE) sai certa, com o total da escola ao lado.
- **P2:** sem mudança. Seguem as escolas que perderam matrícula (#1109) e a conta da rede (AC-05).
- **P3 a P6:** sem impacto.

## Adendo: o aviso não marca soma certa (#1110, PR #1112)

- **P1 e P2, impacto baixo:** o aviso amarelo deixa de marcar as somas certas (pretos e pardos, a educação infantil) e fica para o número que não vem das consultas.
- **P3 a P6:** sem impacto.

## Adendo: a ferramenta escola diz o que não cobre (#1113, PR #1114)

- **P1, impacto baixo:** o transporte, o tempo integral e a cor/raça dos alunos voltam a sair certos.
- **P2 a P6:** sem impacto.

## Adendo: as escolas que perderam matrícula (#1109, PR #1115)

- **P2, impacto médio:** "quantas escolas da rede perderam matrícula?" e "quais mais perderam?" saem com a contagem e os nomes. É a lista de visitas da secretaria. Por ora pela conta de escola; a conta da rede espera o AC-05.
- **P1, impacto baixo:** o gestor vê a escola dele entre as maiores quedas ou altas da rede.
- **P3 a P6:** sem impacto.
