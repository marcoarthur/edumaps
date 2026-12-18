---
titulo: "O que merece atenção (o assessor do gestor)"
publico: [gestor]
modulo: gestor
nivel: basico
status: ativo
relacionadas: [painel-do-gestor.md, dinheiro-da-escola.md, prestar-contas-pdde.md, plano-de-manutencao.md, normas-do-pdde.md]
funcionalidade: ../../funcionalidades/gestor/assessor-do-gestor.md
ultima_revisao: 2026-12-15
---

# O que merece atenção (o assessor do gestor)

> **Para quem:** a gestora que quer saber, sem abrir cada tela, o que pede cuidado na escola.
> **Tempo de leitura:** ~3 min

## Em 30 segundos

No painel da escola, o cartão **O que merece atenção** lê os dados da escola (o PDDE recebido, o plano, a manutenção e a prestação de contas) e mostra até **três apontes**, do prazo mais próximo para o mais distante. Entre os que não têm prazo, vem primeiro a **pendência no FNDE**, depois o que a escola resolve e, por último, os convites (registrar o PDDE, os programas). Cada aponte diz o dado e de onde ele veio. Você escolhe o que fazer: **virar ação** do plano, **virar necessidade** de manutenção ou **dispensar** com o motivo.

## Passo a passo

1. **Onde ir:** `Gestor > Painel da escola`. O cartão fica logo abaixo do resumo.
2. **Leia o aponte:** a frase, o prazo (quando há) e a **fonte** do dado, com o ano. O link **abrir** leva à tela do assunto.
3. **Escolha o que fazer:**
   - **Virar ação:** escolha o plano. A descrição, a fonte e a natureza já vêm sugeridas; mude o que quiser e clique em **Criar a ação**. A ação entra no objetivo "O que o assessor apontou".
   - **Virar necessidade:** a descrição vem sugerida; escolha essencial ou desejável e clique em **Criar a necessidade**. Ela entra no plano de manutenção.
   - **Dispensar:** diga o motivo numa linha (obrigatório) e confirme.
4. **Ver todos:** se houver mais de três, clique em **Ver todos**.
5. **Como saber que deu certo:** o aponte sai do cartão, e a ação ou a necessidade aparece no plano.

## Entendendo os apontes

| Aponte | Quando aparece |
|---|---|
| **Saldo do PDDE sem gasto registrado** | A escola registra o PDDE no plano e há repasse sem execução registrada há mais tempo que o limite do administrador (por padrão, 120 dias). |
| **A escola recebeu o PDDE e o plano não registra gasto** | A escola ainda não registra as ações pagas com o PDDE no plano. Não quer dizer que o dinheiro está parado: sem o registro, o EduMaps não sabe. |
| **Necessidades essenciais sem fonte** | Há necessidades essenciais abertas no plano de manutenção sem a fonte do recurso, e a escola recebeu PDDE de custeio ou capital. |
| **A prestação de contas está chegando** | Faltam até 60 dias para o prazo e há ações do PDDE sem consulta às normas ou com a vedação sem a sua escolha. O prazo é o da rede; sem ele, o fim do exercício. |
| **Pendência no FNDE** | O PDDE Info registra pendência na prestação de contas, da escola (UEx) ou da prefeitura (EEx/EM). Quando o PDDE Info não registra pagamento à escola no ano da pendência, o aviso diz. |
| **Adesão aberta a programa do PDDE** | A rede (ou a administração do EduMaps) informou que está aberta a adesão a um programa do PDDE que a escola atende, pelos critérios que o dado confere, ou de que depende da adesão da rede. O prazo é o fim da janela, e o aviso traz o link do aviso oficial. Converse com a secretaria antes do prazo. Fora da janela, o aviso some. |
| **Educação especial sem o recurso no Censo** | A escola tem alunos da educação especial e o Censo não declara o material pedagógico de educação especial ou a sala de atendimento educacional especializado. A frase diz quantos alunos havia nos dois últimos Censos e de que ano é o dado. O Censo pode estar atrás da escola: se ela já tem o recurso, descarte a necessidade no plano de manutenção como **já resolvido**, e o aviso não volta. |
| **A oficina do Projeto de Formação** | A escola recebeu o PDDE Escola e Comunidade, que paga as ações do Projeto de Formação com as famílias e a comunidade (oficinas, palestras, visitas guiadas, rodas de conversa). Abra "Como contratar a oficina" para ver quem assina (a oficina paga é contratada pela UEx com três orçamentos; a parceria com uma associação, sem dinheiro ou com repasse da prefeitura, é da secretaria), o que pedir em cada orçamento, o que conferir antes de contratar (quem dá a oficina não pode ser servidor da ativa) e o que pode ter custo zero, como a visita guiada a uma biblioteca ou um centro cultural perto da escola. Se o entorno da escola ainda não foi levantado, clique em **Levantar agora** no próprio cartão (é preciso estar na conta de gestor da escola): em alguns segundos aparecem as bibliotecas, os museus, os teatros, os centros culturais e as praças com nome a até 1 km, pelo OpenStreetMap, e o painel "Equipamentos no entorno" é atualizado junto. Embaixo, as associações de cultura, esporte e educação a até 3 km, pela distância, com uma busca pelo nome (por exemplo, "capoeira"). A lista vem do cadastro público de CNPJ da Receita Federal: a área é a atividade que a associação declarou, e "aproximada pelo CEP" quer dizer que a distância foi medida até o centro do CEP. Se houver menos de três perto, o cartão lembra que, com menos de três orçamentos, a UEx registra a justificativa e a aprova (Res. CD/FNDE 15/2021, Art. 23, § 6º), e mostra à parte as mais perto de 3 a 20 km e quantas há no município. Se a escola não tem localização no cadastro, a distância não pode ser medida: o cartão diz isso e mostra as do município, pelo nome. Confira se a associação existe e atende antes de pedir orçamento. O EduMaps não indica ninguém: a escolha é da escola e do conselho. Cada associação da lista tem **Registrar nas relações**: ela vira entidade da escola, com o CNPJ, e abre a relação de parceria. |
| **Programas do PDDE a que pode aderir** | Há programa do PDDE que a escola não recebeu nos últimos dois anos e a que ela atende, pelos critérios que o dado confere, ou que depende da adesão da rede. Abra **Os critérios de cada programa** para ver, critério a critério, o que a escola cumpre, o que não cumpre e quem resolve o resto. Quando nenhum programa é atendido e tudo depende da adesão da rede, o aponte não ocupa um dos três lugares: fica em **Ver todos** e diz a que políticas perguntar à secretaria. Quando a rede informa a adesão no EduMaps, o programa passa a "atende" ou "não atende". |
| **Custeio ou capital acima do recebido** | As ações do PDDE no plano somam, no ano, mais custeio ou mais capital do que a escola recebeu naquela categoria. Cada ação conta pelo valor executado ou, sem ele, pelo previsto. O aponte diz também quantas ações estão sem a natureza informada. O saldo reprogramado de anos anteriores não entra na conta, porque o PDDE Info não o traz: confira no extrato da conta. |

- O aponte **dispensado não volta** enquanto o dado for o mesmo. Se o dado mudar (um repasse novo, outra necessidade), ele volta.
- Quando o dado deixa de valer (você registrou o gasto, a pendência saiu), o aponte some sozinho.

## O que a norma permite

Nos apontes do dinheiro do PDDE (o saldo sem gasto registrado e as necessidades sem fonte), abra **O que a norma permite**. Ali estão os trechos das resoluções do FNDE que autorizam o uso do recurso das destinações que a escola recebeu no ano. Cada trecho vem com o link do texto oficial.

- Quando a destinação tem resolução própria (ex.: o Escola e Comunidade, o PDDE Equidade, o Toda Matemática), aparece ela.
- Quando não tem (ex.: a Educação Conectada), aparecem os artigos da regra geral do PDDE, e o aponte avisa.
- Se você já consultou as normas para uma necessidade e a consulta apontou **vedação**, o aponte diz para não usar o PDDE nela.
- Sem trecho, o aponte diz para conferir com a secretaria.

Não é parecer: o trecho diz o que a norma permite, não o que comprar. Confira no texto da norma.

## A que programa a escola pode aderir

O aponte **Programas do PDDE a que pode aderir** lista os programas do PDDE Equidade e o Escola e Comunidade que a escola não recebeu nos últimos dois anos. Para cada um, os critérios da norma, com o dispositivo:
- **cumpre** ou **não cumpre:** o Censo Escolar, o PDDE Info ou o INSE dizem;
- **depende:** o EduMaps não tem como saber, e o aponte diz quem resolve. Quase sempre é a adesão da rede a uma política (pergunte à secretaria) ou a lista prévia do MEC.

O programa só aparece como **atende** quando todos os critérios são conferíveis e cumpridos. Quando um critério não é cumprido, o aponte diz qual, para a escola não perder tempo. A prioridade de quem recebe primeiro não é avaliada: atender aos critérios não garante o recurso.

## O que a norma prevê

Nos apontes de **pendência no FNDE** e de **prestação de contas chegando**, abra **O que a norma prevê**. Ali estão os trechos das resoluções do FNDE que dizem o que acontece quando a prestação de contas falta ou tem pendência: a notificação e os 30 dias para regularizar, a suspensão do repasse, a devolução dos recursos. Cada trecho vem com o link do texto oficial.

- Aparecem as normas gerais do PDDE e as próprias dos programas que a escola recebeu no ano. Por exemplo, a do Toda Matemática diz que a escola com pendência de anos anteriores não recebe o apoio.
- Os trechos foram escolhidos à mão pela equipe do EduMaps; não são uma leitura automática do texto.

Não é parecer: confira no texto da norma e com a secretaria.

## O resumo das 07:00

Os apontes **novos** entram no **mesmo e-mail** dos prazos do plano, uma vez só. O e-mail vai para a conta do gestor quando a escola tem um plano vigente com os alertas ligados.

## Limitações conhecidas

- As regras são automáticas e simples (versão `assessor-vN`, publicada em `/fontes`). O aponte aponta; **não é justificativa de despesa**: na prestação de contas, o que vale é a norma consultada e a sua decisão.
- Os dados vêm das cargas do PDDE Info, do Censo e do que a escola registra; um dado atrasado atrasa o aponte.
- **Escola de rede com conta de rede:** os apontes (e o IDEB esperado da escola) só aparecem depois que a secretaria confirma que a conta é da escola. Até lá, o cartão diz que a conta espera a confirmação; o resto do painel segue disponível. Se a secretaria convidou você por um link, a conta já nasce confirmada.

## Privacidade

Os apontes são da escola. A secretaria da rede, com a conta de rede, vê os apontes das escolas da rede e o que a escola fez com cada um (inclusive o motivo da dispensa), sem o nome de quem respondeu (ver [Acompanhar os planos da rede](../rede/acompanhar-planos-da-rede.md)). O desfecho (a ação, a necessidade ou o motivo da dispensa) fica registrado com o seu nome e a data. A origem da ação (o aponte) fica no histórico do plano, não no relatório da prestação de contas.

## Perguntas frequentes

**Por que só três?** Para o painel não virar mais uma lista. Os outros estão em "Ver todos".

**Por que a pendência vem antes do convite?** A pendência pode suspender o repasse, e é a escola (ou a rede) que resolve. O convite para registrar o PDDE e os programas podem esperar. A ordem é fixa; não é uma nota.

**Por que não há nota ou ranking?** Os apontes seguem o prazo. Uma nota esconderia o porquê.
