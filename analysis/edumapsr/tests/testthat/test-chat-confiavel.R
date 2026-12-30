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
  expect_named(sql, c("totais", "ideb"))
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
