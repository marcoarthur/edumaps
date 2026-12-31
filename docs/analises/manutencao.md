# O plano de manutenção (`manutencao-v3`)

Issue #718, épico #712. Código: `EduMaps::Model::Manutencao`.

## A lista curada do Censo

Não entra "todo item ausente": entra uma lista versionada de necessidades, cada
uma com a sua regra.

| Necessidade | Falta quando | Categoria |
|---|---|---|
| Água potável | `in_agua_potavel` = 0 | essencial |
| Energia elétrica | `in_energia_inexistente` = 1, ou rede, gerador e renovável = 0 | essencial |
| Esgotamento sanitário | `in_esgoto_inexistente` = 1, ou rede e fossa séptica = 0 (a fossa comum não basta) | essencial |
| Coleta de lixo | `in_lixo_servico_coleta` = 0 | essencial |
| Banheiro | `in_banheiro` = 0 | essencial |
| Cozinha | `in_cozinha` = 0 | essencial |
| Banheiro acessível | `in_banheiro_pne` = 0 | essencial |
| Rampas | `in_acessibilidade_rampas` = 0 | essencial |
| Corrimão | `in_acessibilidade_corrimao` = 0 | desejável |
| Sinalização de acessibilidade | sonora, tátil, visual e geral = 0 | desejável |
| Biblioteca ou sala de leitura | as duas = 0 | desejável |
| Quadra de esportes | quadra, coberta e descoberta = 0 | desejável |
| Pátio | coberto e descoberto = 0 | desejável |
| Área verde | `in_area_verde` = 0 | desejável |
| Material pedagógico de educação especial (v2) | `qt_mat_esp` > 0 no mesmo ano do Censo e `in_material_ped_edu_esp` = 0 | essencial |
| Sala de atendimento educacional especializado (v2) | `qt_mat_esp` > 0 no mesmo ano do Censo e `in_sala_atendimento_especial` = 0 | desejável |

Regras gerais:

- Quando todas as colunas de uma necessidade estão **sem dado**, ela não entra:
  ausência de dado não é falta.
- Quando a necessidade deixa de faltar no Censo seguinte, fica "resolvida (pelo
  Censo)". Se voltar a faltar, reabre.
- Ficam fora o elevador, o auditório e os laboratórios, porque dependem do
  prédio e da etapa da escola.

## O inventário

O item ganhou o campo `conservacao` (bom, regular, ruim ou inservível). "Ruim" e
"inservível" viram uma necessidade: "Reparar ou substituir: <bem>". Desde a
`manutencao-v3` (#1156), o bem importado do Censo herda a categoria que a
lista do Censo dá ao item (o pátio e a área verde são desejáveis; a cozinha e
o banheiro, essenciais); o bem cadastrado pelo gestor, ou fora da lista,
segue essencial.
Quando o bem volta a "bom" ou "regular", a necessidade fica resolvida (pelo
inventário).

## O que o gestor decide

- O custo, a fonte, o descarte (com motivo) e as necessidades próprias são dele.
  A sincronização com o Censo e o inventário nunca sobrescreve essas decisões.
- **Virar ação:** a ação entra no objetivo "Manutenção e infraestrutura" do
  plano escolhido (criado uma vez), com o custo previsto e a fonte. Quando a ação
  é concluída, a necessidade fica resolvida; quando é cancelada ou apagada, a
  necessidade volta à lista.

## A rede

Por escola: as essenciais e desejáveis abertas, o custo informado, o número sem
custo, o repasse do PDDE por aluno (recebido no ano ÷ matrículas do Censo) e o
saldo estimado (recebido − executado PDDE do ano). **Sem nota composta.** A
ordem padrão é "mais essenciais, menos recurso por aluno", e a tabela ordena por
qualquer coluna.
