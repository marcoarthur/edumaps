# #1095 (rodada AC): a resposta confiável do Assistente do Censo

test_that("chat_select_estrela pega SELECT * e t.*, não count(*)", {
  f <- edumapsAnalytics:::chat_select_estrela
  expect_true(f("SELECT * FROM clean.censo_matriculas WHERE co_entidade = 1 LIMIT 1"))
  expect_true(f("select distinct * from clean.censo_escolas"))
  expect_true(f("SELECT e.* FROM clean.censo_escolas e"))
  expect_true(f("SELECT a, b.* FROM clean.x b"))
  expect_false(f("SELECT count(*) FROM clean.censo_escolas"))
  expect_false(f("SELECT co_entidade, qt_mat_bas FROM clean.censo_matriculas"))
  expect_false(f(NULL))
})

test_that("chat_numeros_texto lê os números em PT-BR e deixa de fora percentual, ano e contagem pequena", {
  n <- edumapsAnalytics:::chat_numeros_texto(
    "O IDEB é **5,34** em 2025; a rede tem 6.972,40 de salário, 8\u202f784 crianças, 93% superior, as 5 escolas e 226 alunos."
  )
  expect_equal(n$texto, c("5,34", "6.972,40", "8784", "226"))
  expect_equal(n$valor, c(5.34, 6972.4, 8784, 226))
  expect_equal(n$passo, c(0.005, 0.005, 0.5, 0.5))
  expect_equal(nrow(edumapsAnalytics:::chat_numeros_texto("")), 0)
})

test_that("chat_numeros_sem_fonte: o IDEB inventado da rodada AC é apontado", {
  # a consulta da rodada: uma linha qualquer da tabela, de outra escola
  res <- data.frame(id_escola = 11000023, ano = 2005, etapa = "fundamental_i", ideb_observado = 3.4)
  soltos <- edumapsAnalytics:::chat_numeros_sem_fonte(
    "O IDEB da sua escola é **5,34** em Fundamental II; a rede municipal está em **5,3**.",
    list(res)
  )
  expect_equal(soltos, c("5,34", "5,3"))
})

test_that("chat_numeros_sem_fonte aceita o arredondamento, a soma da coluna e os números da pergunta", {
  ideb <- data.frame(quem = c("a escola", "a rede"), ideb = c(7.0, 6.43), escolas = c(NA, 46L))
  f <- edumapsAnalytics:::chat_numeros_sem_fonte
  expect_length(f("A escola tem 7,0; a rede, 6,4, com 46 escolas.", list(ideb)), 0)
  criancas <- data.frame(etapa = c("creche", "pre"), total = c(8784, 6814))
  expect_length(f("Creche 8 784, pré 6 814, total 15 598.", list(criancas)), 0)
  expect_length(f("As 20 escolas de 3554102 com IDEB 6,4", list(ideb), pergunta = "as 20 escolas de 3554102"), 0)
  expect_equal(f("São 300 alunos.", list(ideb)), "300")
  # a diferença entre dois valores do resultado (a escola 0,6 acima da rede)
  expect_length(f("A escola está 0,6 acima da rede.", list(data.frame(ideb = c(7.0, 6.4)))), 0)
  # o INEP da escola na resposta não é número sem fonte (falso positivo da medição)
  expect_length(f("A EMEF (INEP: 35195819) tem 7,0.", list(ideb)), 0)
})

test_that("chat_fechar: texto vazio com resultado vira o resumo; sem resumo, 'vazia'", {
  estado <- new.env(parent = emptyenv())
  res <- data.frame(nu_ano_censo = c(2025, 2024, 2023), qt_mat_bas = c(226, 232, 242))
  edumapsAnalytics:::chat_registrar_consulta(estado, "SELECT nu_ano_censo, qt_mat_bas FROM clean.censo_matriculas_serie", res)
  out <- list(resposta = "", sql = estado$sql, resultado = res)

  com <- edumapsAnalytics:::chat_fechar(out, estado, "A matrícula caiu?", list(),
    resumir = function(...) "Caiu: 242 em 2023, 232 em 2024 e 226 em 2025.")
  expect_equal(com$redacao, "resumo")
  expect_match(com$resposta, "226")
  expect_length(com$numeros_sem_fonte, 0)
  expect_length(com$consultas, 1)

  sem <- edumapsAnalytics:::chat_fechar(out, estado, "A matrícula caiu?", list(), resumir = function(...) "")
  expect_equal(sem$redacao, "vazia")
  expect_length(sem$numeros_sem_fonte, 0)

  erro <- edumapsAnalytics:::chat_fechar(out, estado, "x", list(), resumir = function(...) stop("fora do ar"))
  expect_equal(erro$redacao, "vazia")

  ok <- edumapsAnalytics:::chat_fechar(list(resposta = "São 226.", resultado = res), estado, "x", list())
  expect_equal(ok$redacao, "modelo")
})

test_that("chat_registrar_consulta guarda todas as consultas, e a última segue em sql", {
  estado <- new.env(parent = emptyenv())
  r <- edumapsAnalytics:::chat_registrar_consulta
  r(estado, "SELECT a FROM clean.censo_escolas", data.frame(a = 1))
  r(estado, "SELECT b FROM clean.censo_matriculas", data.frame(b = 1:2))
  expect_length(estado$consultas, 2)
  expect_equal(estado$consultas[[2]]$linhas, 2L)
  expect_equal(estado$sql, "SELECT b FROM clean.censo_matriculas")
  expect_setequal(estado$origem, c("clean.censo_escolas", "clean.censo_matriculas"))
})

test_that("chat_ideb_sql: a escola, a rede oficial e a média, cada uma dita", {
  sql <- edumapsAnalytics:::chat_ideb_sql("35195819", "3554102")
  expect_match(sql, "id_escola = 35195819", fixed = TRUE)
  expect_match(sql, "clean.ideb_redes", fixed = TRUE)
  expect_match(sql, "IDEB oficial do INEP", fixed = TRUE)
  expect_match(sql, "média das escolas", fixed = TRUE)
  sem_escola <- edumapsAnalytics:::chat_ideb_sql(NULL, "3554102")
  expect_false(grepl("id_escola =", sem_escola, fixed = TRUE))
})

test_that("chat_raciocinio: ligado por padrão; EDUMAPS_CHAT_RACIOCINIO=0 desliga", {
  antes <- Sys.getenv("EDUMAPS_CHAT_RACIOCINIO", NA)
  on.exit(if (is.na(antes)) Sys.unsetenv("EDUMAPS_CHAT_RACIOCINIO") else Sys.setenv(EDUMAPS_CHAT_RACIOCINIO = antes))
  Sys.unsetenv("EDUMAPS_CHAT_RACIOCINIO")
  expect_true(edumapsAnalytics:::chat_raciocinio())
  Sys.setenv(EDUMAPS_CHAT_RACIOCINIO = "0")
  expect_false(edumapsAnalytics:::chat_raciocinio())
})

test_that("chat_escola_sql: as matrículas da série e os professores, filtrados na escola", {
  sql <- edumapsAnalytics:::chat_escola_sql("35195819")
  expect_named(sql, c("matriculas", "professores"))
  expect_match(sql$matriculas, "clean.censo_matriculas_serie s", fixed = TRUE)
  expect_match(sql$matriculas, "s.co_entidade = 35195819", fixed = TRUE)
  expect_match(sql$matriculas, "anos iniciais do fundamental", fixed = TRUE)
  expect_match(sql$professores, "co_entidade = 35195819", fixed = TRUE)
  expect_match(sql$professores, "com_curso_superior", fixed = TRUE)
  expect_false(edumapsAnalytics:::chat_select_estrela(sql$matriculas))
  expect_false(edumapsAnalytics:::chat_select_estrela(sql$professores))
  expect_error(edumapsAnalytics:::chat_escola_sql("123"))
})

test_that("chat_pdde_sql (#1096): os totais, os meses e o ano aberto, filtrados na escola", {
  sql <- edumapsAnalytics:::chat_pdde_sql("35195819")
  expect_named(sql, c("totais", "meses", "aberto"))
  expect_match(sql$totais, "analytics.pdde_escola_mes WHERE codigo_inep = 35195819", fixed = TRUE)
  expect_match(sql$meses, "right(ano_mes, 2)", fixed = TRUE)
  expect_match(sql$aberto, "clean.pdde_uex", fixed = TRUE)
  expect_false(edumapsAnalytics:::chat_select_estrela(sql$totais))
  expect_error(edumapsAnalytics:::chat_pdde_sql("x"))
})

test_that("chat_pdde_aviso_aberto: o ano aberto diz até que mês; sem ele, os anos estão completos", {
  f <- edumapsAnalytics:::chat_pdde_aviso_aberto
  expect_match(f(data.frame(ano_aberto = 2026L, carregado_ate_o_mes = 5L)), "2026 está ABERTO: a base vai até maio")
  expect_match(f(data.frame(ano_aberto = 2026L, carregado_ate_o_mes = NA_integer_)), "Nenhum ano aberto")
  expect_match(f(NULL), "Nenhum ano aberto")
})

test_that("os R$ do PDDE da rodada AC passam na conferência dos números", {
  totais <- data.frame(ano = c(2024L, 2025L), meses_com_repasse = c(3L, 3L), total_recebido = c(10218, 10018))
  expect_length(edumapsAnalytics:::chat_numeros_sem_fonte(
    "Em 2025, a escola recebeu **R$ 10.018,00** do PDDE, em 3 repasses.", list(totais)), 0)
})

test_that("chat_ideb_sql (#1100): todos os blocos na edição mais recente, não a última nota de cada etapa", {
  sql <- edumapsAnalytics:::chat_ideb_sql("29000785", "2903201")
  expect_false(grepl("x.etapa = e.etapa", sql, fixed = TRUE))
  expect_false(grepl("x.etapa = r.etapa", sql, fixed = TRUE))
  expect_match(sql, "ano = (SELECT max(ano) FROM clean.ideb_notas_escolas WHERE ideb_observado IS NOT NULL)", fixed = TRUE)
  expect_match(sql, "ano = (SELECT max(ano) FROM clean.ideb_redes WHERE ideb_observado IS NOT NULL)", fixed = TRUE)
})

test_that("chat_ideb_antigas_sql e o aviso: a etapa sem nota na edição, sem o número", {
  sql <- edumapsAnalytics:::chat_ideb_antigas_sql("29000785", "2903201")
  expect_match(sql, "HAVING max(ano) <", fixed = TRUE)
  expect_false(grepl("ideb_observado, 1", sql, fixed = TRUE))
  expect_false(grepl("id_escola", edumapsAnalytics:::chat_ideb_antigas_sql(NULL, "2903201")))
  av <- edumapsAnalytics:::chat_ideb_aviso_antigas(
    data.frame(quem = "a escola", etapa = "anos iniciais", ultimo_ano = 2009L, edicao = 2025L))
  expect_match(av, "a escola, anos iniciais: sem IDEB na edição 2025 (a última nota é de 2009)", fixed = TRUE)
  expect_false(grepl("3,8|3\\.8", av))
  expect_identical(edumapsAnalytics:::chat_ideb_aviso_antigas(data.frame()), "")
})

test_that("AE-02 (#1100): só com ferramentas prontas, os inteiros pequenos também são conferidos", {
  prof <- data.frame(ano = 2025L, professores = 28L, com_licenciatura = 28L, sem_curso_superior = 0L, com_mestrado = 2L)
  txt <- "Na sua escola, há 3 professores que não têm licenciatura."
  expect_length(edumapsAnalytics:::chat_numeros_sem_fonte(txt, list(prof)), 0)
  expect_identical(edumapsAnalytics:::chat_numeros_sem_fonte(txt, list(prof), pequenos = TRUE), "3")
  # o zero e o que está no resultado passam; a contagem da pergunta também
  expect_length(edumapsAnalytics:::chat_numeros_sem_fonte(
    "Nenhum: 0 sem licenciatura, e 2 com mestrado.", list(prof), pequenos = TRUE), 0)
  expect_length(edumapsAnalytics:::chat_numeros_sem_fonte(
    "As 5 escolas: 28 professores.", list(prof), "Quais as 5 escolas?", pequenos = TRUE), 0)
})

test_that("chat_so_prontas: só quando todas as consultas são de ferramenta pronta", {
  f <- edumapsAnalytics:::chat_so_prontas
  expect_false(f(list()))
  expect_true(f(list(list(pronta = TRUE), list(pronta = TRUE))))
  expect_false(f(list(list(pronta = TRUE), list(pronta = FALSE))))
  e <- new.env()
  edumapsAnalytics:::chat_registrar_consulta(e, "SELECT 1", data.frame(x = 1))
  edumapsAnalytics:::chat_registrar_consulta(e, "SELECT 2", data.frame(x = 2), "t", pronta = TRUE)
  expect_identical(vapply(e$consultas, `[[`, logical(1), "pronta"), c(FALSE, TRUE))
})

test_that("chat_ideb_linhas: uma frase por linha, com quem, etapa e ano juntos", {
  res <- data.frame(quem = c("a escola", "a rede (IDEB oficial do INEP)", "a média das escolas da rede"),
                    rede = c("municipal", "municipal", "municipal"), etapa = c("anos finais", "anos finais", "anos iniciais"),
                    ano = 2025L, ideb = c(4.4, 4.8, 5.6), escolas = c(NA, NA, 35L))
  txt <- edumapsAnalytics:::chat_ideb_linhas(res)
  expect_match(txt, "- a escola do gestor (rede municipal), anos finais, 2025: IDEB 4,4", fixed = TRUE)
  expect_match(txt, "- a rede municipal (IDEB oficial do INEP), anos finais, 2025: IDEB 4,8", fixed = TRUE)
  expect_match(txt, "- a média das 35 escolas da rede municipal (não é o IDEB oficial), anos iniciais, 2025: IDEB 5,6", fixed = TRUE)
  expect_match(edumapsAnalytics:::chat_ideb_linhas(data.frame()), "Nenhum IDEB")
})

test_that("chat_rede_sql (#1101): os totais do painel da rede e o IDEB das escolas na edição mais recente", {
  sql <- edumapsAnalytics:::chat_rede_sql("3554102")
  expect_named(sql, c("totais", "ideb", "serie", "escolas"))
  expect_match(sql$totais, "analytics.mv_rede_escolas WHERE co_municipio = '3554102' AND rede = 'municipal'", fixed = TRUE)
  expect_match(sql$ideb, "ano = (SELECT max(ano) FROM clean.ideb_notas_escolas WHERE ideb_observado IS NOT NULL)", fixed = TRUE)
  expect_match(edumapsAnalytics:::chat_rede_sql("3554102", "estadual")$ideb, "lower(rede) = 'estadual'", fixed = TRUE)
  expect_error(edumapsAnalytics:::chat_rede_sql("3554102", "privada"))
  expect_error(edumapsAnalytics:::chat_rede_sql("x"))
})

test_that("chat_rede_ideb_texto: conta, ordena e lista as abaixo do limite", {
  ideb <- data.frame(etapa = "anos iniciais", ano = 2025L,
                     escola = c("EMEF A", "EMEF B", "EMEF C", "EMEF D"), ideb = c(5.3, 5.9, 6.4, 7.1))
  txt <- edumapsAnalytics:::chat_rede_ideb_texto(ideb, 6)
  expect_match(txt, "anos iniciais, edição 2025: 4 escolas com nota", fixed = TRUE)
  expect_match(txt, "Abaixo de 6,0: 2 de 4 escolas: EMEF A (5,3); EMEF B (5,9).", fixed = TRUE)
  expect_match(txt, "As mais altas: EMEF D (7,1)", fixed = TRUE)
  expect_match(txt, "Acima de 6,0: 2 de 4 escolas: EMEF D (7,1); EMEF C (6,4).", fixed = TRUE)
  expect_false(grepl("Abaixo", edumapsAnalytics:::chat_rede_ideb_texto(ideb)))
  expect_match(edumapsAnalytics:::chat_rede_ideb_texto(data.frame()), "nenhuma escola")
})

test_that("chat_rede_totais_texto: só as etapas com matrícula", {
  t <- data.frame(rede = "municipal", escolas = 127L, matriculas = 39225L, creche = 5673L, pre_escola = 5606L,
                  anos_iniciais = 15039L, anos_finais = 12454L, ensino_medio = 0L, eja = 93L,
                  educacao_especial = 2014L, educacao_profissional = 0L, professores = 1807L, ano_censo = 2025L)
  txt <- edumapsAnalytics:::chat_rede_totais_texto(t)
  expect_match(txt, "REDE MUNICIPAL (Censo 2025, os números do painel da rede): 127 escolas, 39.225 matrículas, 1.807 professores.", fixed = TRUE)
  expect_match(txt, "- creche: 5.673 matrículas", fixed = TRUE)
  expect_false(grepl("ensino médio", txt))
})

test_that("os números do nome de uma escola não viram número sem fonte", {
  ideb <- data.frame(escola = "EMEF 25 DE JULHO", ideb = 5.3)
  expect_length(edumapsAnalytics:::chat_numeros_sem_fonte("A EMEF 25 de Julho tem 5,3.", list(ideb), pequenos = TRUE), 0)
})

test_that("chat_escola_professores_texto: a especialização conta como pós-graduação (AF-01)", {
  prof <- data.frame(ano = 2025L, professores = 54L, com_curso_superior = 52L, com_licenciatura = 49L,
                     sem_curso_superior = 2L, com_especializacao = 30L, com_mestrado = 1L, com_doutorado = 0L)
  out <- edumapsAnalytics:::chat_escola_professores_texto(prof)
  expect_match(out$texto, "com pós-graduação (especialização, mestrado ou doutorado): entre 30 e 31 de 54", fixed = TRUE)
  expect_match(out$texto, "sem pós-graduação: entre 23 e 24 de 54", fixed = TRUE)
  expect_match(out$texto, "com curso superior: 52 de 54", fixed = TRUE)
  expect_match(out$texto, "Especialização É pós-graduação", fixed = TRUE)
  expect_match(out$texto, "sem licenciatura: 5 de 54", fixed = TRUE)
  expect_equal(out$contagens$pos_graduacao_min, 30L)
  expect_equal(out$contagens$pos_graduacao_max, 31L)
  # um título só: o número exato
  prof$com_mestrado <- 0L
  expect_match(edumapsAnalytics:::chat_escola_professores_texto(prof)$texto, "doutorado): 30 de 54.", fixed = TRUE)
  # a resposta certa (a faixa, os 5 sem licenciatura) não ganha aviso
  expect_length(edumapsAnalytics:::chat_numeros_sem_fonte(
    "Entre 30 e 31 professores têm pós-graduação; 5 não têm licenciatura.",
    list(prof, out$contagens), pequenos = TRUE), 0)
  expect_match(edumapsAnalytics:::chat_escola_professores_texto(data.frame())$texto, "sem dados")
})

test_that("chat_escola_turmas_texto: as turmas de 2025 fora da base, ditas (AF, detalhe)", {
  tur <- data.frame(ano = c(2025L, 2024L, 2023L), turmas = c(NA, 32L, 30L), matriculas = c(838L, 810L, 790L))
  out <- edumapsAnalytics:::chat_escola_turmas_texto(tur)
  expect_match(out$texto, "as turmas do Censo 2025 ainda não estão na base", fixed = TRUE)
  expect_match(out$texto, "NÃO diga que o Censo não registra turmas", fixed = TRUE)
  expect_match(out$texto, "no Censo 2024: 32 turmas e 810 alunos, cerca de 25,3 alunos por turma", fixed = TRUE)
  expect_equal(out$contagens$alunos_por_turma, 25.3)
  # com as turmas da edição mais recente, sem o aviso
  tur$turmas[1] <- 33L
  expect_false(grepl("não estão na base", edumapsAnalytics:::chat_escola_turmas_texto(tur)$texto))
})

test_that("chat_escola_infra_texto: o que tem e o que não tem, com rótulos (AF-02)", {
  itens <- c(names(edumapsAnalytics:::chat_escola_infra_itens), names(edumapsAnalytics:::chat_escola_acessibilidade_itens))
  infra <- as.data.frame(setNames(as.list(rep(0L, length(itens))), itens))
  infra$ano <- 2025L
  infra[c("in_sala_leitura", "in_laboratorio_informatica", "in_banheiro_pne", "in_acessibilidade_rampas")] <- 1L
  infra$in_auditorio <- NA_integer_
  infra$salas_em_uso <- 20L; infra$salas_acessiveis <- 12L
  infra$computadores_de_mesa_alunos <- 15L; infra$computadores_portateis_alunos <- NA_integer_
  txt <- edumapsAnalytics:::chat_escola_infra_texto(infra)
  expect_match(txt, "- TEM: sala de leitura; laboratório de informática; banheiro acessível a pessoas com deficiência", fixed = TRUE)
  expect_match(txt, "- NÃO TEM: biblioteca;", fixed = TRUE)
  expect_match(txt, "- sem informação: auditório", fixed = TRUE)
  expect_match(txt, "acessibilidade que TEM: rampas; que NÃO TEM: corrimão", fixed = TRUE)
  expect_match(txt, "salas de aula em uso: 20 (12 acessíveis); computadores para os alunos: 15 de mesa e sem informação portáteis", fixed = TRUE)
  expect_false(grepl("in_", txt, fixed = TRUE))
  expect_match(edumapsAnalytics:::chat_escola_infra_texto(data.frame()), "sem dados")
})

test_that("chat_escola_estrutura_sql: turmas da série e infraestrutura, filtradas na escola", {
  sql <- edumapsAnalytics:::chat_escola_estrutura_sql("31012319")
  expect_named(sql, c("turmas", "especial", "infraestrutura"))
  expect_match(sql$turmas, "clean.censo_escolas_serie", fixed = TRUE)
  expect_match(sql$turmas, "e.co_entidade = 31012319", fixed = TRUE)
  expect_match(sql$infraestrutura, "in_banheiro_pne", fixed = TRUE)
  expect_match(sql$infraestrutura, "co_entidade = 31012319", fixed = TRUE)
  expect_false(edumapsAnalytics:::chat_select_estrela(sql$infraestrutura))
  expect_error(edumapsAnalytics:::chat_escola_estrutura_sql("abc"))
})

test_that("chat_rede_sql: a série da matrícula da rede, na rede pedida (#1105)", {
  sql <- edumapsAnalytics:::chat_rede_sql("3129806")
  expect_true("serie" %in% names(sql))
  expect_match(sql$serie, "clean.censo_matriculas_serie", fixed = TRUE)
  expect_match(sql$serie, "co_municipio = 3129806 AND tp_dependencia = 3", fixed = TRUE)
  expect_match(edumapsAnalytics:::chat_rede_sql("3129806", "estadual")$serie, "tp_dependencia = 2", fixed = TRUE)
  expect_false(edumapsAnalytics:::chat_select_estrela(sql$serie))
})

test_that("chat_rede_serie_texto: perdeu ou ganhou, já calculado (AF-03)", {
  serie <- data.frame(ano = c(2023L, 2024L, 2025L), escolas = c(35L, 35L, 35L),
    matriculas = c(15913, 15495, 15036), creche = c(877, 838, 907), pre_escola = c(3339, 3186, 2946),
    anos_iniciais = c(7617, 7453, 7321), anos_finais = c(4032, 3968, 3780), ensino_medio = c(0, 0, 0),
    eja = c(48, 50, 82), educacao_especial = c(523, 647, 807), educacao_profissional = c(0, 0, 0))
  out <- edumapsAnalytics:::chat_rede_serie_texto(serie)
  expect_match(out$texto, "- 2025: 15.036 matrículas, em 35 escolas com matrícula", fixed = TRUE)
  expect_match(out$texto, "de 2024 para 2025, a rede PERDEU 459 matrículas (-3,0%) (15.495 → 15.036)", fixed = TRUE)
  expect_match(out$texto, "Por etapa: creche +69; pré-escola -240;", fixed = TRUE)
  expect_false(grepl("ensino médio", out$texto, fixed = TRUE))
  # a edição mais recente primeiro, entre as diferenças
  expect_lt(regexpr("de 2024 para 2025", out$texto), regexpr("de 2023 para 2024", out$texto))
  expect_equal(out$contagens$diferenca[1], -459)
  # a resposta certa não ganha aviso; o número inventado da rodada AF ganha
  f <- edumapsAnalytics:::chat_numeros_sem_fonte
  expect_length(f("A rede perdeu 459 matrículas: de 15.495 para 15.036; a creche ganhou 69.",
                  list(serie, out$contagens), pequenos = TRUE), 0)
  expect_true("7.361" %in% f("Ganho de 7.361 matrículas.", list(serie, out$contagens), pequenos = TRUE))
  # ganhou
  serie$matriculas[3] <- 15600
  expect_match(edumapsAnalytics:::chat_rede_serie_texto(serie)$texto, "a rede GANHOU 105 matrículas", fixed = TRUE)
  expect_match(edumapsAnalytics:::chat_rede_serie_texto(data.frame())$texto, "sem a série")
})

test_that("chat_numeros_texto: o ordinal é posição, não número (#1105)", {
  n <- edumapsAnalytics:::chat_numeros_texto("| 1ª | escola | 3,3 |; a 2º colocada; 459 matrículas", pequenos = TRUE)
  expect_equal(n$texto, c("3,3", "459"))
})

test_that("chat_ideb_linhas: as notas do SAEB e a aprovação na mesma frase (AG-01)", {
  res <- data.frame(quem = c("a escola", "a rede (IDEB oficial do INEP)", "a média das escolas da rede"),
                    rede = "municipal", etapa = c("anos finais", "anos finais", "anos finais"), ano = 2025L,
                    ideb = c(4.1, 4.6, 4.5), escolas = c(NA, NA, 30L),
                    matematica = c(220.30, 233.93, NA), portugues = c(225.13, 242.19, NA), aprovacao = c(100, 99.8, NA))
  txt <- edumapsAnalytics:::chat_ideb_linhas(res)
  expect_match(txt, "- a escola do gestor (rede municipal), anos finais, 2025: IDEB 4,1; notas do SAEB: matemática 220,30 e português 225,13; aprovação (rendimento do IDEB) 100,0%", fixed = TRUE)
  expect_match(txt, "IDEB 4,6; notas do SAEB: matemática 233,93 e português 242,19", fixed = TRUE)
  # a média das escolas fica sem notas
  expect_true(endsWith(txt, "(não é o IDEB oficial), anos finais, 2025: IDEB 4,5"))
  # as notas da resposta conferem com o resultado
  expect_length(edumapsAnalytics:::chat_numeros_sem_fonte(
    "Matemática 220,30 e português 225,13; IDEB 4,1.", list(res), pequenos = TRUE), 0)
  sql <- edumapsAnalytics:::chat_ideb_sql("23100672", "2311306")
  expect_match(sql, "round(nota_matematica, 2) AS matematica", fixed = TRUE)
})

test_that("chat_escola_especial_texto: o total da escola não é o de alunos com deficiência (AG-02)", {
  esp <- data.frame(ano = 2025L, total = 689L, especial = 108L, classes_comuns = 108L, classes_exclusivas = 0L)
  out <- edumapsAnalytics:::chat_escola_especial_texto(esp, data.frame(in_sala_atendimento_especial = 1L))
  expect_match(out$texto, "- 108 de 689 alunos da escola são da educação especial (o total da escola, 689, NÃO é o número de alunos com deficiência)", fixed = TRUE)
  expect_match(out$texto, "em classes comuns (incluídos): 108 de 108; em classes exclusivas (especiais): 0 de 108", fixed = TRUE)
  expect_match(out$texto, "a escola TEM sala de atendimento educacional especializado (AEE)", fixed = TRUE)
  expect_match(edumapsAnalytics:::chat_escola_especial_texto(esp)$texto, "sem informação da sala de AEE", fixed = TRUE)
  expect_equal(out$contagens$classes_comuns, 108L)
  expect_match(edumapsAnalytics:::chat_escola_especial_texto(data.frame())$texto, "sem dados")
  sql <- edumapsAnalytics:::chat_escola_estrutura_sql("23100672")
  expect_match(sql$especial, "qt_mat_esp_cc AS classes_comuns", fixed = TRUE)
  expect_match(sql$especial, "co_entidade = 23100672", fixed = TRUE)
})

test_that("chat_fechar: sem redação, o resumo parte do texto das ferramentas prontas (#1108)", {
  estado <- new.env()
  edumapsAnalytics:::chat_registrar_consulta(estado, "SELECT 1", data.frame(in_biblioteca = 0L), pronta = TRUE)
  txt <- edumapsAnalytics:::chat_guardar_texto(estado, "PROFESSORES:\n- com pós-graduação: entre 30 e 31 de 54")
  expect_equal(txt, "PROFESSORES:\n- com pós-graduação: entre 30 e 31 de 54")
  visto <- NULL
  out <- edumapsAnalytics:::chat_fechar(list(resposta = "", sql = "SELECT 1", resultado = data.frame(in_biblioteca = 0L)),
    estado, "Quantos têm pós?", list(), resumir = function(pergunta, sql, res, cfg) { visto <<- res; "Entre 30 e 31 de 54." })
  expect_equal(out$redacao, "resumo")
  expect_equal(visto$linha, c("PROFESSORES:", "- com pós-graduação: entre 30 e 31 de 54"))
})

test_that("chat_ideb_comparacao: a escola diante da rede em todas as etapas (AG-01)", {
  res <- data.frame(quem = c("a escola", "a escola", "a rede (IDEB oficial do INEP)", "a rede (IDEB oficial do INEP)", "a rede (IDEB oficial do INEP)"),
                    rede = c("municipal", "municipal", "municipal", "municipal", "estadual"),
                    etapa = c("anos iniciais", "anos finais", "anos iniciais", "anos finais", "ensino médio"),
                    ano = 2025L, ideb = c(5.3, 4.1, 5.8, 4.6, 3.9))
  out <- edumapsAnalytics:::chat_ideb_comparacao(res)
  expect_match(out$texto, "- anos iniciais: a escola 5,3, a rede 5,8 (IDEB oficial): ABAIXO da rede (0,5 ponto a menos)", fixed = TRUE)
  expect_match(out$texto, "- anos finais: a escola 4,1, a rede 4,6 (IDEB oficial): ABAIXO da rede (0,5 ponto a menos)", fixed = TRUE)
  expect_false(grepl("ensino médio", out$texto))
  expect_equal(out$contagens$diferenca_ideb, c(0.5, 0.5))
  expect_equal(edumapsAnalytics:::chat_ideb_comparacao(res[3:5, ])$texto, "")
})

test_that("chat_numeros_sem_fonte: soma e diferença de dois valores de uma consulta não ganham aviso (AG-04)", {
  f <- edumapsAnalytics:::chat_numeros_sem_fonte
  # pretos + pardos (SQL livre, uma linha)
  cor <- data.frame(qt_mat_bas_preta = 2L, qt_mat_bas_parda = 606L, qt_mat_bas_branca = 75L, qt_mat_bas_nd = 3L)
  expect_length(f("2 pretos e 606 pardos: 608 no total.", list(cor), pequenos = TRUE), 0)
  # creche + pré-escola e EJA + educação especial (os totais da rede)
  ibi <- data.frame(rede = "municipal", escolas = 35L, matriculas = 15036L, creche = 907L, pre_escola = 2946L,
                    anos_iniciais = 7321L, anos_finais = 3780L, ensino_medio = 0L, eja = 82L,
                    educacao_especial = 807L, educacao_profissional = 0L, professores = 1178L, ano_censo = 2025L)
  expect_length(f("A educação infantil tem 3.853 matrículas; EJA e educação especial, 889.", list(ibi)), 0)
  # a diferença entre duas linhas da série da escola, com muitas outras consultas juntas
  serie <- data.frame(ano = rep(c(2023L, 2024L, 2025L), each = 3), etapa = rep(c("total", "anos iniciais", "anos finais"), 3),
                      matriculas = c(667L, 400L, 267L, 715L, 430L, 285L, 689L, 410L, 279L))
  muitos <- data.frame(x = seq(1001, 1200, by = 3))
  expect_length(f("A escola caiu 26 alunos, de 715 para 689.", list(serie, muitos)), 0)
  # os números inventados das rodadas seguem com aviso
  tau <- data.frame(rede = "municipal", escolas = 127L, matriculas = 39225L, creche = 5673L, pre_escola = 5606L,
                    anos_iniciais = 15039L, anos_finais = 12454L, ensino_medio = 0L, eja = 93L,
                    educacao_especial = 2014L, educacao_profissional = 360L, professores = 1807L, ano_censo = 2025L)
  tau_serie <- data.frame(ano = 2023:2025, escolas = c(123L, 123L, 124L), matriculas = c(41051L, 40365L, 39225L),
                          creche = c(5549L, 5863L, 5673L), pre_escola = c(5946L, 5994L, 5606L))
  expect_true("26.847" %in% f("A rede tem 26.847 alunos na creche.", list(tau, tau_serie)))
  ibi_serie <- data.frame(ano = 2023:2025, escolas = 35L, matriculas = c(15913L, 15495L, 15036L),
                          creche = c(877L, 838L, 907L), pre_escola = c(3339L, 3186L, 2946L))
  sem <- f("Em 2024 eram 8.675 matrículas: um ganho de 7.361.", list(ibi, ibi_serie))
  expect_true(all(c("8.675", "7.361") %in% sem))
  # consulta grande: sem pares
  expect_length(edumapsAnalytics:::chat_pares_consulta(data.frame(x = 1:40 * 7)), 0)
  # os anos não entram nos pares
  expect_false(4049 %in% edumapsAnalytics:::chat_pares_consulta(data.frame(ano = 2024L, n = 2025L)))
})

test_that("a ferramenta escola diz o que não cobre e onde buscar (#1113)", {
  fora <- edumapsAnalytics:::CHAT_ESCOLA_FORA
  for (tema in c("cor/raça", "transporte escolar", "tempo integral", "turno")) expect_match(fora, tema, fixed = TRUE)
  expect_match(fora, "run_sql em clean.censo_matriculas", fixed = TRUE)
  expect_match(fora, "qt_transp_publico", fixed = TRUE)
  # o prompt também diz
  glossario <- edumapsAnalytics:::chat_glossary()
  p <- paste(edumapsAnalytics:::chat_system_prompt(edumapsAnalytics:::chat_curated_columns(glossario), glossario,
    list(cod_inep = "23100672", cod_municipio = "2311306")), collapse = " ")
  expect_match(p, "NÃO estão na ferramenta escola", fixed = TRUE)
})

test_that("chat_rede_escolas_texto: quantas escolas perderam e ganharam, com os nomes (AG-03)", {
  esc <- data.frame(escola = c("JOSE BONIFACIO", "JOSE JUCA", "RAIMUNDO", "IGUAL", "SOBE POUCO", "SOBE MUITO", "NOVA"),
                    ano_anterior = 2024L, ano = 2025L,
                    matriculas_anterior = c(524L, 397L, 715L, 100L, 200L, 300L, NA),
                    matriculas = c(431L, 322L, 689L, 100L, 210L, 380L, 50L))
  out <- edumapsAnalytics:::chat_rede_escolas_texto(esc)
  expect_match(out$texto, "ESCOLA A ESCOLA, DE 2024 PARA 2025", fixed = TRUE)
  expect_match(out$texto, "das 6 escolas com matrícula nos dois anos: 3 PERDERAM matrícula, 2 GANHARAM e 1 ficaram iguais", fixed = TRUE)
  expect_match(out$texto, "e 1 escola(s) sem matrícula em 2024", fixed = TRUE)
  expect_match(out$texto, "as maiores quedas: JOSE BONIFACIO (524 → 431, -93); JOSE JUCA (397 → 322, -75); RAIMUNDO (715 → 689, -26)", fixed = TRUE)
  expect_match(out$texto, "as maiores altas: SOBE MUITO (300 → 380, +80); SOBE POUCO (200 → 210, +10)", fixed = TRUE)
  expect_equal(out$contagens[[1]]$perderam, 3L)
  # a resposta com os números da ferramenta não ganha aviso, nem a diferença de uma escola
  # numa consulta grande (sem pares)
  grande <- rbind(esc, data.frame(escola = paste("E", 1:20), ano_anterior = 2024L, ano = 2025L,
                                  matriculas_anterior = 1000L + 1:20 * 37L, matriculas = 1000L + 1:20 * 41L))
  out2 <- edumapsAnalytics:::chat_rede_escolas_texto(grande)
  expect_length(edumapsAnalytics:::chat_numeros_sem_fonte(
    "3 de 6 escolas perderam; a maior queda foi a JOSE BONIFACIO, de 524 para 431 (-93).",
    c(list(esc), out$contagens), pequenos = TRUE), 0)
  expect_length(edumapsAnalytics:::chat_numeros_sem_fonte(
    "A JOSE JUCA caiu 75 alunos, de 397 para 322.", c(list(grande), out2$contagens), pequenos = TRUE), 0)
  expect_match(edumapsAnalytics:::chat_rede_escolas_texto(data.frame())$texto, "sem escolas")
  sql <- edumapsAnalytics:::chat_rede_sql("2311306")$escolas
  expect_match(sql, "co_municipio = 2311306 AND tp_dependencia = 3", fixed = TRUE)
  expect_match(sql, "s.mu = 2311306 AND s.dep = 3", fixed = TRUE)
  expect_false(edumapsAnalytics:::chat_select_estrela(sql))
})
