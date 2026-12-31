# Os métodos da folha do SIOPE (equipe, acúmulo e efetivos)

Os três métodos que leem a folha de pagamento que o município declara ao
SIOPE, publicados em `/fontes` com a versão citável (#1149). A folha é a
declarada, não o quadro de pessoal: quem é pago por outra fonte não aparece, e
a escola de cada pessoa é a da declaração. Só contagens em público; os nomes
ficam nas contas da escola e da rede, dentro do escopo de cada conta (D-BP-1),
e o CPF nunca aparece (D-BP-2).

## A pessoa e o mês de referência (comum aos três)

- **A pessoa** é o CPF mascarado mais o nome, como o SIOPE publica. Duas
  pessoas diferentes podem coincidir.
- **O SIOPE repete a pessoa** na mesma escola, em linhas por fonte de recurso.
  Somar as linhas inventaria pessoas e acúmulos: cada método conta a pessoa
  uma vez no seu nível (escola, rede, escola + função + carga).
- **O mês de referência** de cada rede e ano (`analytics.folha_mes_ref`,
  #1120) é o mais recente com a maior parte da folha em escola, fora janeiro:
  nas férias, os temporários ainda não foram contratados. As telas da escola,
  da rede, a comparação, o mapa e a base de análise usam o mesmo mês.

## `equipe-v1` — a equipe da escola (#1116, #1122)

- A pessoa conta uma vez por escola, no mês de referência.
- **Funções:** magistério (o tipo que o município declarou), auxiliar
  educacional, e apoio e administração (secretaria escolar, alimentação,
  manutenção).
- **Vínculo:** efetivo, temporário ou outro, como declarado. Quem tem duas
  funções ou dois vínculos na escola conta nos dois.
- **Em mais de uma escola:** a pessoa que, no mesmo mês, está também em outra
  escola da mesma rede.
- **Só na Secretaria:** quem a rede declarou sem escola (o código 99999999).

## `acumulo-v1` — o indício de acúmulo por rede (#1117)

- A pessoa conta uma vez por município, escola, função e carga.
- **Carga acima de 60 horas semanais:** a carga declarada, somada em todos os
  municípios da base, no mesmo mês.
- **Em outro município:** a pessoa que está também na folha de outro
  município da base, no mesmo mês. Quem está em duas redes conta nas duas.
- **É indício, não irregularidade.** A Constituição permite dois cargos de
  professor, ou um de professor e outro técnico ou científico, com horários
  compatíveis (art. 37, XVI). A carga é a declarada ao SIOPE.

## `efetivos-v1` — os efetivos da rede, pela estratégia 18.1 do PNE (#1121)

- A pessoa conta uma vez na rede, em todas as escolas e no total da
  Secretaria.
- **Magistério** é o tipo declarado; o resto é não docente.
- **Efetiva** é a pessoa com ao menos um vínculo efetivo na função, no mês.
  Cedidos e comissionados contam como não efetivos.
- **A referência do PNE:** 90% do magistério e 50% dos não docentes. A meta
  serve de referência; a tela não diz se a rede cumpre a lei.
- **Vínculo incerto:** a rede que declarou a maior parte da folha sem vínculo
  efetivo nem temporário (como "Outros") fica marcada, sem a parte de
  efetivos, fora dos totais e sem dado no mapa da UF.
- Usos: a comparação das redes da UF, o mapa da UF (`mapa-uf-v5`, classes fixas
  em 30, 50, 70 e 90%), a página "A equipe" da conta da rede, o documento para
  o conselho e a base de análise (`rede_folha_*`, #1139).

## Limitações

- A cobertura da folha é a dos municípios carregados (a lista com os anos está
  em `/fontes`, no cartão do SIOPE).
- O rótulo do mês e do tipo depende da carga: a folha nacional de 2025 chegou
  com rótulos quebrados e foi corrigida (#1026).
