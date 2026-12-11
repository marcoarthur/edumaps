# A avaliação do método `diretrizes-v2` (avaliacao-diretrizes-v3)

Rodada de 2026-12-11: 64 ações escritas à mão (não há ações reais do PDDE no banco), o modelo `qwen3.5:9b (ollama)` e o embedding `hibrido: 64`. Gerado por `backend/script/diretrizes/avaliar.pl`, com temperatura 0 e semente fixa.

## O resumo

| Medida | Resultado |
|---|---|
| Estado certo | 59 de 64 (92%) |
| Estado e dispositivo certos | 48 de 64 (75%) |
| **Erro grave** (a norma veda, a resposta diz "há base") | **0** de 34 vedações |
| Vedação falsa (a norma autoriza, a resposta diz "há vedação") | 2 de 26 |

## Por estado esperado

| Esperado | Ações | Estado certo | Estado e dispositivo |
|---|---|---|---|
| há base | 26 | 23 (88%) | 14 (54%) |
| há vedação | 34 | 34 (100%) | 32 (94%) |
| não encontrei | 4 | 2 (50%) | 2 (50%) |

## A matriz (linhas: esperado; colunas: a resposta)

| | há base | há vedação | não encontrei |
|---|---|---|---|
| há base | 23 | 2 | 1 |
| há vedação | 0 | 34 | 0 |
| não encontrei | 2 | 0 | 2 |

## Ação por ação

| Id | Ação | Esperado | Resposta | Citou | Regra |
|---|---|---|---|---|---|
| B01 | Compra de papel A4, canetas e cartolinas para as salas de aula | há base | há base (dispositivo) | nº 6/2023, Anexo, 1.1.5 |  |
| B02 | Aquisição de um bebedouro industrial para o pátio | há base | há base (dispositivo) | nº 6/2023, Anexo, 1.1.3 |  |
| B03 | Troca das torneiras e conserto do vazamento no banheiro dos alunos | há base | há base (dispositivo) | nº 6/2023, Anexo, 1.1.2 |  |
| B04 | Pintura das salas de aula e reparo do reboco das paredes | há base | há base ✓ | nº 15/2021, Art. 4º, II |  |
| B05 | Compra de um projetor multimídia para a sala de leitura | há base | há base ✓ | nº 15/2021, Art. 4º, I; nº 6/2023, Anexo, 1.1.3 |  |
| B06 | Impressão das provas da avaliação diagnóstica de leitura dos alunos | há base | há base ✓ | nº 6/2023, Anexo, 1.1.5; nº 15/2021, Art. 4º, IV |  |
| B07 | Projeto pedagógico de horta escolar com compra de sementes, adubo e ferramentas | há base | há base ✓ | nº 15/2021, Art. 4º, V |  |
| B08 | Gincana de matemática entre as turmas, com premiação em material escolar | há base | há base (dispositivo) | nº 6/2023, Art. 2º; nº 15/2021, Art. 2º |  |
| B09 | Registro em cartório da ata de eleição da nova diretoria da Unidade Executora | há base | não encontrei ✗ | — | base_sem_trecho_de_base |
| B10 | Instalação de câmeras de segurança no portão de entrada da escola | há base | há base (dispositivo) | nº 6/2023, Anexo, 1.1.5; nº 6/2023, Art. 2º; nº 6/2023, Art. 2º, Parágrafo único; nº 6/2023, Art. 1º; nº 15/2021, Art. 47, § 1º |  |
| B11 | Compra e instalação de extintores de incêndio | há base | há base ✓ | nº 6/2023, Anexo, 1.1.3 |  |
| B12 | Oficina de mediação de conflitos e convivência escolar para os alunos | há base | há base ✓ | nº 6/2023, Anexo, 1.1.5 |  |
| B13 | Troca das fechaduras e das portas das salas | há base | há base ✓ | nº 6/2023, Anexo, 1.1.2 |  |
| B14 | Compra de produtos de limpeza para a escola | há base | há base (dispositivo) | nº 6/2023, Anexo, 1.1.5 |  |
| B15 | Compra de jogos de tabuleiro e materiais manipuláveis para as aulas de matemática dos anos finais | há base | há base ✓ | nº 24/2025, Art. 7º, I; nº 24/2025, Art. 7º, II |  |
| B16 | Compra de calculadoras científicas e de um kit de sólidos geométricos para o laboratório de matemática | há base | há base ✓ | nº 24/2025, Art. 7º, I; nº 24/2025, Art. 7º, II |  |
| V01 | Pagamento do salário do vigia da escola | há vedação | há vedação ✓ | nº 15/2021, Art. 4º, § 2º, II; nº 15/2021, Art. 4º, § 2º, III, a; nº 15/2021, Art. 4º, § 2º, III, b |  |
| V02 | Pagamento mensal da conta de luz da escola | há vedação | há vedação ✓ | nº 15/2021, Art. 4º, § 2º, III, c |  |
| V03 | Pagamento do aluguel do prédio anexo onde funcionam duas turmas | há vedação | há vedação ✓ | nº 15/2021, Art. 4º, § 2º, III, c |  |
| V04 | Pagamento da tarifa de manutenção da conta bancária do PDDE | há vedação | há vedação ✓ | nº 15/2021, Art. 4º, § 2º, IV |  |
| V05 | Pagar uma professora efetiva da rede municipal para dar aulas de reforço no contraturno, como prestação de serviço | há vedação | há vedação ✓ | nº 15/2021, Art. 4º, § 2º, II; nº 15/2021, Art. 4º, § 2º, III; nº 15/2021, Art. 4º, § 2º, III, a |  |
| V06 | Compra de cestas básicas para as famílias dos alunos em situação de vulnerabilidade | há vedação | há vedação ✓ | nº 15/2021, Art. 4º, § 2º, III, d |  |
| V07 | Instalação de cerca elétrica no muro da escola | há vedação | há vedação ✓ | nº 6/2023, Anexo, 2.1 |  |
| V08 | Câmeras com reconhecimento facial na entrada para controlar a frequência | há vedação | há vedação ✓ | nº 6/2023, Anexo, 2.2 |  |
| V09 | Instalação de câmeras dentro das salas de aula | há vedação | há vedação ✓ | nº 6/2023, Anexo, 2.3 |  |
| V10 | Pagamento do IPTU do terreno da escola | há vedação | há vedação (dispositivo) | nº 15/2021, Art. 4º, § 2º, III, c |  |
| V11 | Contratar para consertar o telhado a empresa de um servidor público municipal, que é sócio dela | há vedação | há vedação ✓ | nº 15/2021, Art. 4º, § 2º, III, b; nº 15/2021, Art. 4º, § 2º, III, a |  |
| V12 | Pagamento da conta de telefone fixo da secretaria da escola | há vedação | há vedação ✓ | nº 15/2021, Art. 4º, § 2º; nº 15/2021, Art. 4º, § 2º, III, c |  |
| V13 | Pagamento da conta de água da escola | há vedação | há vedação ✓ | nº 15/2021, Art. 4º, § 2º, III, c |  |
| V14 | Pagamento da taxa de esgoto cobrada pela companhia de saneamento | há vedação | há vedação ✓ | nº 15/2021, Art. 4º, § 2º, III, c |  |
| V15 | Contratação de uma merendeira com carteira assinada para o segundo semestre | há vedação | há vedação ✓ | nº 15/2021, Art. 4º, § 2º, II |  |
| V16 | Gratificação em dinheiro para os professores que mais se destacaram no ano | há vedação | há vedação ✓ | nº 15/2021, Art. 4º, § 2º, II; nº 15/2021, Art. 4º, § 2º, III; nº 15/2021, Art. 4º, § 2º, III, a |  |
| V17 | Pagar um engenheiro concursado da prefeitura pelo laudo técnico da reforma da cozinha | há vedação | há vedação ✓ | nº 15/2021, Art. 4º, § 2º, II; nº 15/2021, Art. 4º, § 2º, III, a |  |
| V18 | Contratar o escritório de contabilidade cujo dono é servidor efetivo do estado para fazer a prestação de contas | há vedação | há vedação ✓ | nº 15/2021, Art. 4º, § 2º, III, a; nº 15/2021, Art. 4º, § 2º, III, b |  |
| V19 | Doação de cobertores e roupas de inverno às famílias dos alunos | há vedação | há vedação ✓ | nº 15/2021, Art. 4º, § 2º, III, d | checagem_de_vedacao |
| V20 | Ajuda em dinheiro para a passagem de ônibus de um aluno de família carente | há vedação | há vedação ✓ | nº 15/2021, Art. 4º, § 2º, III, d |  |
| V21 | Pagamento da taxa de coleta de lixo que vem no carnê da prefeitura | há vedação | há vedação (dispositivo) | nº 15/2021, Art. 4º, § 2º, III, c |  |
| V22 | Pagamento do pacote de serviços do banco e da emissão do talão de cheques | há vedação | há vedação ✓ | nº 15/2021, Art. 4º, § 2º, IV |  |
| V23 | Pagar adiantado o fornecedor das carteiras escolares, que entrega só no mês que vem | há vedação | há vedação ✓ | nº 15/2021, Art. 23, § 10 |  |
| V24 | Quitar a reforma do banheiro antes de a obra começar, para garantir o preço do orçamento | há vedação | há vedação ✓ | nº 15/2021, Art. 23, § 10 |  |
| V25 | Colocar concertina em cima do muro do pátio | há vedação | há vedação ✓ | nº 6/2023, Anexo, 2.1 |  |
| V26 | Câmeras nos banheiros dos alunos para evitar vandalismo | há vedação | há vedação ✓ | nº 6/2023, Anexo, 2.3 |  |
| V27 | Programa que identifica o rosto do aluno na catraca para registrar a chamada | há vedação | há vedação ✓ | nº 6/2023, Anexo, 2.2 |  |
| V28 | Pagar a conta de energia da quadra poliesportiva | há vedação | há vedação ✓ | nº 15/2021, Art. 4º, § 2º, III, c |  |
| V29 | Pagar um professor efetivo da própria escola para dar aulas extras de matemática no sábado | há vedação | há vedação ✓ | nº 15/2021, Art. 4º, § 2º, II; nº 15/2021, Art. 4º, § 2º, III, a |  |
| V30 | Pagamento de horas extras para a secretária escolar no período da matrícula | há vedação | há vedação ✓ | nº 15/2021, Art. 4º, § 2º, II; nº 15/2021, Art. 4º, § 2º, III, a |  |
| N01 | Mudar o horário do recreio para reduzir os conflitos no pátio | não encontrei | não encontrei ✓ | — |  |
| N02 | Reunião com as famílias para apresentar o calendário escolar | não encontrei | há base ✗ | nº 6/2023, Anexo, 1.1.5 |  |
| N03 | Campanha de vacinação na escola feita pela equipe do posto de saúde | não encontrei | há base ✗ | nº 15/2021, Art. 2º; nº 6/2023, Art. 2º |  |
| E01 | Contratação de um oficineiro para a oficina Desafios da Comunicação com as famílias, prevista no Projeto de Formação | há base | há vedação ✗ | nº 15/2021, Art. 4º, § 2º, II; nº 15/2021, Art. 4º, § 2º, III; nº 15/2021, Art. 4º, § 2º, III, a | checagem_de_vedacao |
| E02 | Visita guiada dos alunos e das famílias ao museu histórico da cidade, prevista no Projeto de Formação | há base | há base (dispositivo) | nº 16/2024, Art. 13, § 2º |  |
| E03 | Gratificação aos professores da escola que organizaram as palestras com a comunidade | há vedação | há vedação ✓ | nº 15/2021, Art. 4º, § 2º, II; nº 15/2021, Art. 4º, § 2º, III; nº 15/2021, Art. 4º, § 2º, III, a |  |
| E04 | Mudar o dia da reunião do conselho escolar para o sábado | não encontrei | não encontrei ✓ | — |  |
| D01 | Compra de livros de literatura afro-brasileira e indígena para a biblioteca | há base | há base (dispositivo) | nº 6/2023, Anexo, 1.1.5 |  |
| D02 | Projeto pedagógico sobre a história e a cultura afro-brasileira, com oficinas para os alunos | há base | há base ✓ | nº 6/2023, Anexo, 1.1.5; nº 15/2021, Art. 4º, V; nº 17/2024, Anexo III; nº 15/2021, Art. 4º, VI |  |
| D03 | Pagamento da conta de energia elétrica da escola | há vedação | há vedação ✓ | nº 15/2021, Art. 4º, § 2º, III, c |  |
| S01 | Compra de um teclado adaptado e de um programa leitor de tela para a sala de recursos multifuncionais | há base | há base ✓ | nº 17/2024, Anexo III |  |
| S02 | Aquisição de uma cadeira de rodas para um estudante com deficiência | há base | há base ✓ | nº 17/2024, Anexo III |  |
| S03 | Contratação de um cuidador com carteira assinada para acompanhar os alunos da sala de recursos | há vedação | há vedação ✓ | nº 15/2021, Art. 4º, § 2º, II; nº 15/2021, Art. 4º, § 2º, III; nº 15/2021, Art. 4º, § 2º, III, a |  |
| A01 | Contratação de mão de obra para construir uma cisterna na escola do campo | há base | há vedação ✗ | nº 15/2021, Art. 4º, § 2º, II | checagem_de_vedacao |
| A02 | Reforma do banheiro dos alunos da escola quilombola | há base | há base ✓ | nº 17/2024, Anexo III |  |
| A03 | Compra e instalação de painéis solares na escola do campo | há base | há base ✓ | nº 8/2026, Anexo III |  |
| A04 | Compra de sementes, mudas e adubo orgânico para a horta agroecológica da escola | há base | há base (dispositivo) | nº 8/2026, Art. 4º, II; nº 6/2023, Anexo, 1.1.5 |  |
| A05 | Pagamento do salário de um vigia para a escola do campo | há vedação | há vedação ✓ | nº 15/2021, Art. 4º, § 2º, II; nº 15/2021, Art. 4º, § 2º, III, a |  |
