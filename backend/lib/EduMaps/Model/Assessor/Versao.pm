package EduMaps::Model::Assessor::Versao;
use strict;
use warnings;
use utf8;

# A versão citável do método do assessor do gestor (#855, épico #854): as
# regras que leem o perfil da escola e disparam os apontes, e os limiares.
# Embasamento: Z:17800 (Evangelista, 2018) e a rodada de personas
# docs/personas/publicos/avaliacoes/2026-12-10-assessor-perfil.md.
#
# Mudou uma regra, um limiar ou uma frase que muda o sentido → no mesmo PR: o
# topo de @HISTORICO abaixo e o cabeçalho de docs/analises/assessor.md.
# t/02-models/assessor.t falha se divergirem.

# A janela da prestação de contas: o aponte aparece a até N dias do prazo.
our $PRESTACAO_DIAS = 60;

our @HISTORICO = (
  { versao => 'assessor-v11', data => '2026-12-16',
    mudou => 'As associações quando há poucas ou nenhuma (#939, #936, rodada OF): a escola sem coordenada no cadastro deixa de ler "nenhuma a até 3 km" (que não foi medido) e vê as associações do município, sem distância; com menos de 3 a até 3 km, a frase diz o que a norma prevê (menos de 3 orçamentos só com justificativa, Res. CD/FNDE 15/2021, Art. 23, § 6º), e o cartão mostra à parte, marcadas como mais longe, as 5 mais perto de 3 a 20 km, e o total do município. A lista dos 3 km nunca é completada com quem está longe. A consulta usa o índice espacial.' },
  { versao => 'assessor-v10', data => '2026-12-16',
    mudou => 'As associações do entorno no aponte da oficina (#932): as associações e fundações privadas ativas de cultura e arte, esporte ou educação a até 3 km da escola (CNPJ aberto da Receita localizado pelo CNEFE 2022, lista associacoes-v1), pela distância, sem nota nem indicação, com a área, o ano de início e a marca de distância aproximada (pelo centro do CEP). Sem ninguém perto, o aponte diz isso, sem completar com quem está longe.' },
  { versao => 'assessor-v9', data => '2026-12-16',
    mudou => 'A oficina do Projeto de Formação (#933, rodada OS): novo aponte quando a escola recebeu o PDDE Escola e Comunidade no exercício corrente ou no passado. Diz o valor e a ordem de grandeza por ação (3 ações ou mais), o caminho e quem assina (a UEx contrata a oficina com os 3 melhores orçamentos, Res. CD/FNDE 15/2021, Art. 23, sem favorecimento, Art. 20; o conselheiro escolar valida; a parceria sem dinheiro ou com repasse da prefeitura é da secretaria), o modelo de orçamento, as vedações que o EduMaps não confere e as saídas de custo zero (a ação da própria escola; a visita guiada a equipamento público do entorno já levantado). Não recomenda ninguém e não promete efeito no IDEB; embasamento em docs/analises/assessor-oficinas-literatura.md.' },
  { versao => 'assessor-v8', data => '2026-12-15',
    mudou => 'O cartão mostra primeiro o que a escola resolve (#893, rodada AE): entre os apontes sem prazo, uma ordem fixa e sem nota (a pendência no FNDE, depois o que a escola resolve, por último os convites de registrar o PDDE e dos programas); o aponte de programas que só depende (nenhum programa atendido) sai do cartão e fica em "ver todos", dizendo a que políticas perguntar à secretaria se a rede aderiu; a pendência diz quando o PDDE Info não registra pagamento à escola no exercício. A adesão da rede às políticas, informada por ela (#894, elegibilidade-v3), decide o critério de adesão.' },
  { versao => 'assessor-v7', data => '2026-12-11',
    mudou => 'A janela de adesão aberta (#869): a rede (para as suas escolas) e a administração do EduMaps (nacional) informam a janela de adesão a um programa do PDDE, com o link do aviso oficial; o aponte vai à escola compatível pelo semáforo da elegibilidade (atende ou depende), com o prazo no fim da janela, e some fora dela. Não há fonte oficial estruturada do calendário: sem janela informada, nada é dito.' },
  { versao => 'assessor-v6', data => '2026-12-11',
    mudou => 'A educação especial sem o recurso no Censo (#870, AS-03): novo aponte quando a escola tem matrícula da educação especial e o Censo não declara o material pedagógico de educação especial ou a sala de atendimento educacional especializado (manutencao-v2), com a matrícula dos dois últimos Censos e o ano. O assessor sincroniza o plano de manutenção antes de ler o perfil, e essas necessidades saem do aponte de necessidades sem fonte.' },
  { versao => 'assessor-v5', data => '2026-12-11',
    mudou => 'A que programa do PDDE a escola pode aderir (#866): novo aponte com os programas que a escola não recebeu nos dois últimos exercícios com repasse e a que atende (todo critério conferível pelo dado e cumprido) ou de que depende (o conferível passa, e falta a adesão da rede, a lista prévia ou um dado que o EduMaps não tem). Os critérios são curados à mão (elegibilidade-v1, backend/share/elegibilidade.yml) a partir das normas: o PDDE Equidade 2026 (Res. 8/2026, Anexo I) e o Escola e Comunidade (Res. 16/2024, Art. 3º). A prioridade de quem recebe primeiro não é avaliada.' },
  { versao => 'assessor-v4', data => '2026-12-11',
    mudou => 'O que a norma prevê (#868): os apontes de pendência no FNDE e de prestação de contas chegando citam os trechos de consequência das normas que valem no exercício (as gerais e as próprias das destinações recebidas): a notificação e o prazo para regularizar, a suspensão do repasse, a devolução, a inadimplência. Os trechos vêm da marca curada `consequencia:` do manifesto das normas (normas-pdde-v4), não do texto adivinhado; sem a marca, o aponte fica como antes.' },
  { versao => 'assessor-v3', data => '2026-12-11',
    mudou => 'Custeio e capital do plano contra o recebido (#867): novo sinal quando as ações PDDE do plano no exercício (pelo valor executado ou, sem ele, pelo previsto) somam mais custeio ou mais capital do que a escola recebeu na categoria no ano, pelo PDDE Info. A ação sem natureza é dita à parte e não dispara sozinha; o saldo reprogramado de anos anteriores não entra na conta, e a frase avisa. Mostra o que a norma permite, como os outros apontes de dinheiro.' },
  { versao => 'assessor-v2', data => '2026-12-11',
    mudou => 'O que a norma permite (#858): os apontes de dinheiro do PDDE (o saldo parado, o PDDE sem gasto registrado, as necessidades sem fonte) mostram os trechos de base das normas das destinações que a escola recebeu no exercício: a norma própria da destinação ou, sem ela, os artigos da regra geral, com o link oficial. Sem modelo de linguagem; a vedação nunca é mostrada como base. Na necessidade com consulta às normas, a vedação apontada tira o PDDE dela.' },
  { versao => 'assessor-v1', data => '2026-12-10',
    mudou => 'Primeira versão (#855): cinco regras sobre o perfil da escola, sem modelo de linguagem. O saldo parado (só para quem registra o PDDE no plano), o PDDE sem gasto registrado (para quem não registra; nunca chamado de "parado"), as necessidades essenciais sem fonte, a prestação de contas chegando com ações sem consulta às normas ou com a vedação apontada e ainda sem a escolha do gestor (pelo prazo da rede ou, sem ele, pelo fim do exercício) e a pendência no FNDE.' },
);

our $VERSAO = $HISTORICO[0]{versao};

1;
