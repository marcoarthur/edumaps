---
titulo: "Painel público da escola"
publico: [comunidade]
modulo: comunidade
nivel: basico
status: ativo
relacionadas: [buscar-escola, posicao-da-escola, fontes-e-metodologia, privacidade]
funcionalidade: ../../funcionalidades/analise/painel-escola.md
ultima_revisao: 2026-12-18
---

# Painel público da escola

> **Para quem:** quem quer conhecer uma escola: famílias, a comunidade, quem pesquisa
> **Tempo de leitura:** ~4 min

## Em 30 segundos

O painel mostra o retrato de uma escola com dados públicos. No alto, numa
frase, o **IDEB mais recente**, a **posição** dele no município e o que o
Censo registra de **básico faltando** (água, energia, esgoto, alimentação).
Depois, os indicadores e a série do IDEB; as etapas e a infraestrutura, as
escolas parecidas, a vulnerabilidade de acesso, o mapa e as matrículas ficam
em seções fechadas, com o resumo numa linha. Cada bloco diz de onde vem o
dado. Um × quer dizer "não tem"; **n/d** quer dizer
que o dado não existe, e nunca é lido como "não tem".

## Passo a passo

1. **Onde ir:** busca de escolas → escolha a escola → **Painel**.
2. **O que ver:** o cabeçalho (o nome, a rede, o município, as matrículas
   com o ano do Censo e o INEP, e os links **Perfil analítico**, **Painel
   financeiro**, **Mercado em volta**, **Mural da escola** e **Você é o
   gestor?**), a frase do alto e o índice **Nesta página** (no celular, um
   seletor). Depois, os blocos de cima para baixo (tabela abaixo).
3. **O que fazer:** clique no título de uma seção fechada para abri-la; passe
   o mouse num ícone para ler o item e o estado; **Ver a posição da escola**,
   no título dos indicadores (ou **Ver a posição**, na frase do alto), abre a
   posição da escola no município, no estado e no Brasil.

| Bloco | O que mostra | Fonte e ano |
|---|---|---|
| Cabeçalho | rede e matrículas | Censo Escolar (o mais recente carregado, dito ao lado do número) |
| A frase do alto | o IDEB mais recente por etapa, a posição do IDEB no município e o básico que falta | INEP e Censo Escolar |
| Indicadores | os seis índices do EduMaps, o IDEB e a taxa de aprovação, com a posição no município | índices: Censo Escolar; IDEB e aprovação: INEP, edição dita no cartão |
| Desempenho | a série do IDEB por etapa e **onde o IDEB perde**: o aprendizado (a nota do SAEB) e o fluxo (a aprovação), comparados com o município e com as escolas semelhantes | INEP |
| Etapas e infraestrutura (fechada; o resumo diz o que a escola oferece e o que falta) | | |
| Etapas de ensino | creche, pré-escola, anos iniciais e finais, médio, EJA e educação profissional | Censo Escolar, mesmo ano |
| Infraestrutura | água potável, energia, esgoto, coleta de lixo, internet, biblioteca ou sala de leitura, laboratórios, quadra, rampas de acessibilidade e alimentação | Censo Escolar, mesmo ano |
| Escolas semelhantes (fechada) | as três escolas do município com as notas mais parecidas | os seis índices |
| Vulnerabilidade de acesso (fechada) | o IVET da escola | ver [IVET](../gestor/ivet.md) |
| Localização (fechada) | o mapa e a área de influência | coordenadas do Censo Escolar |
| As matrículas da escola (fechada) | ver abaixo | Censo Escolar |

## Entendendo os números

- **Onde o IDEB perde:** o IDEB é a nota padronizada do SAEB (o
  aprendizado, de 0 a 10) vezes o indicador de rendimento (o fluxo, de 0 a 1,
  que cai com a reprovação e o abandono). O painel mostra as duas partes de
  cada etapa, na última edição com IDEB, e diz o que pesa:
  - **o aprendizado**, quando quase todos são aprovados e o fluxo tira menos
    de 0,3 ponto: uma escola que aprova 98% e tem IDEB 4,5 perde no
    aprendizado, não na reprovação;
  - **o fluxo**, quando a reprovação ou o abandono tiram 0,3 ponto ou mais e
    a nota está na mediana do município ou acima;
  - **os dois**, quando o fluxo pesa e a nota está abaixo da mediana.

  A comparação é com a mediana das escolas da mesma rede no município, na
  mesma edição, e com as escolas semelhantes. Sem o SAEB da escola na edição,
  o painel diz que falta e mostra só o rendimento. Método `ideb-decomposto-v1`.

- **Ícone aceso:** a escola oferece a etapa ou tem o item.
- **Ícone com ×:** não oferece ou não tem, segundo o Censo.
- **Ícone com n/d:** o Censo não traz o dado da escola. Ausência nunca é
  zero (#154).
- **Esgoto e energia:** o ícone acende quando a escola tem o serviço, seja da
  rede pública, seja por outra solução (fossa, gerador, placa solar). O
  texto abaixo do ícone diz qual: "rede pública" ou "outra solução". O × fica
  só para a escola que não tem esgoto ou energia nenhuma. É a mesma regra da
  [base de análise](base-de-analise.md) (`in_esgoto_inexistente`,
  `in_energia_inexistente`).
- **Biblioteca ou sala de leitura:** o ícone acende quando a escola declara
  uma das duas, como no índice de infraestrutura. O texto ao passar o mouse
  diz qual: "biblioteca", "sala de leitura" ou as duas. Até a #865, a escola
  só com sala de leitura aparecia com ×.
- **Rampas de acessibilidade:** o ícone mede só as rampas, a mesma coluna da
  base (`in_acessibilidade_rampas`). As outras partes da acessibilidade
  (corrimão, piso tátil, sinalização, banheiro adaptado) entram no índice de
  infraestrutura.
- **Matrículas:** o total da educação básica da escola no Censo
  (`qt_mat_bas`), que já inclui a educação infantil, a EJA e o médio. O
  painel não classifica a escola por porte: não há uma classificação oficial
  de porte de escola, e o número com o ano basta.
- **Cartões de indicadores:** "N de T" é a posição no município; quando
  outras escolas têm o mesmo valor, o cartão diz "empatada com N escolas", e
  "acima de X% das outras escolas" conta só as de valor menor. Se o empate é
  no topo ou no fim da lista, o cartão diz "1º lugar, dividido com N
  escolas" ou "último lugar, dividido com N escolas". O texto não tem cor de
  bom ou ruim: a posição e o total dizem onde a escola está. A regra está em
  [Posição da escola](posicao-da-escola.md).

### As matrículas da escola

A seção **As matrículas da escola** (fechada até você clicar no título) mostra as matrículas por etapa nas três
últimas edições do Censo Escolar (hoje 2023, 2024 e 2025) e a variação da
primeira à última, com ▲ (ganhou) ou ▼ (perdeu). Ele responde "a escola está
perdendo alunos? em que etapa?", e a resposta importa porque o PDDE e o Fundeb
seguem a matrícula.
- Sem a edição anterior, a variação não é calculada (nunca +100%).
- Com menos de 30 alunos na primeira edição, só a diferença em alunos.

Ao lado de cada etapa, a coluna da **rede da escola no município** (por
exemplo, "Rede municipal de Taubaté") traz a variação da rede no mesmo
período. Ela responde "a escola perde mais que a rede?". A rede soma todas
as escolas dela no município, inclusive esta, cada uma pela rede em que
estava em cada edição.

Na **creche** e na **pré-escola**, a coluna **Crianças da idade em
<município>** responde "a escola perde porque há menos crianças?": a
variação das crianças nascidas no município na idade da etapa (nascidos
vivos do SINASC, na idade de 31 de março de cada edição). Abaixo da tabela,
uma frase põe os três números lado a lado. Por exemplo: "Na pré-escola: a
escola -25,6%; a rede municipal de Taubaté -5,7%; as crianças da idade em
Taubaté -8,1%; as de 2029 já nasceram: -11,8% sobre 2025". Na pré, a frase
diz também quantas crianças da idade já nasceram para as próximas edições.
- É o **município inteiro**, não o bairro da escola.
- O nascido é contado onde a mãe morava no nascimento, e as crianças mudam
  de cidade: é a ordem de grandeza da geração.
- A escola que perde mais que a geração pode ter perdido alunos para outras
  escolas ou para fora da cidade; a tela não diz qual.

Abaixo da tabela, **As escolas públicas vizinhas** responde "as escolas do
lado ganharam os alunos que a escola perdeu?". Escolha o raio (500 m, 1 km ou
2 km) e a etapa; o painel abre na etapa em que a escola mais perdeu. A frase
diz quanto a escola perdeu ou ganhou e quanto somam as vizinhas que ganharam
e as que perderam. Por exemplo: "Na pré-escola, de 2023 a 2025, a escola
perdeu 34 aluno(s) (-25,6%). Nas 4 escolas públicas vizinhas a até 1 km com
a etapa, as que ganharam somam +40 (3 escolas) e as que perderam somam −33
(1 escola)." A lista traz cada vizinha, com a rede, a distância e a variação.
- Só as escolas municipais, estaduais e federais. As privadas estão no
  [mercado em volta da escola](mercado-em-volta.md).
- A vizinha que fechou no período conta como perda de todos os alunos da
  etapa ("fechou"). A que abriu conta como ganho ("abriu"), nunca +100%.
- A distância é em linha reta e ignora rio, rodovia e o transporte escolar.
- O Censo conta as matrículas de cada escola e não segue o aluno. A escola
  que perde ao lado de vizinhas que ganham é uma coincidência no período, e
  não prova que os alunos mudaram de escola.

## Limitações conhecidas

- Os dados do Censo são de um ano só (o mais recente carregado); o painel
  ainda não mostra a série do Censo.
- Os números do painel são os mesmos da base de análise, que é a fonte para
  quem quer refazer as contas.

## Privacidade

- **Sem dado pessoal:** nada de alunos, professores ou famílias aparece aqui;
  só dados da escola.
- O princípio é o do mínimo necessário (LGPD). Ver [Privacidade](privacidade.md).

## Perguntas frequentes

- **Por que o painel diz menos matrículas do que antes?** Até novembro de
  2026 o número somava a educação infantil, a EJA e o médio de novo ao total
  da educação básica, que já os contém. Agora é o total do Censo.
- **A escola tem fossa. Por que o esgoto aparece aceso?** Porque ela tem
  esgotamento sanitário, só que não da rede pública: o texto do ícone diz
  "outra solução".
- **Por que um ícone tem n/d e não ×?** O Censo não informa aquele item para
  a escola. Não dá para dizer que ela não tem.

## Veja também

- [Buscar escola](buscar-escola.md)
- [Posição da escola](posicao-da-escola.md)
- [Fontes e metodologia](fontes-e-metodologia.md)
- [Base de análise](base-de-analise.md)
- [Privacidade](privacidade.md)
- Ficha da funcionalidade: [Painel da escola](../../funcionalidades/analise/painel-escola.md)
