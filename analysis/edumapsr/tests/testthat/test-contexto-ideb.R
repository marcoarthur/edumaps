# #691 (épico #689): a síntese de correlações do contexto do IDEB.
test_that("a síntese classifica positiva, negativa e nula, e confirma a literatura", {
  dados <- data.frame(
    ideb = 4 + (1:16) / 10,
    renda_media = 1000 + 100 * (1:16),
    pct_preta = 0.5 - 0.02 * (1:16),
    distorcao = c(9, 3, 14, 6, 1, 12, 8, 16, 4, 11, 2, 15, 7, 13, 5, 10),
    inse = NA_real_
  )
  s <- contexto_ideb_sintese(dados)
  r <- function(f) s[s$fator == f, ]
  expect_equal(r("renda_media")$tipo, "positiva")
  expect_equal(r("renda_media")$rho, 1)
  expect_true(r("renda_media")$confirma)
  expect_equal(r("pct_preta")$tipo, "negativa")
  expect_equal(r("distorcao")$tipo, "nula")
  expect_equal(r("inse")$tipo, "sem_dado")
})

test_that("rede pequena: sem coeficiente", {
  dados <- data.frame(ideb = c(5, 5.1, 5.2), renda_media = c(1, 2, 3))
  s <- contexto_ideb_sintese(dados)
  expect_equal(s$tipo, "sem_dado")
  expect_true(is.na(s$rho))
})

test_that("o bootstrap se repete com a mesma semente", {
  set.seed(1)
  dados <- data.frame(ideb = stats::rnorm(30), renda_media = stats::rnorm(30))
  expect_equal(contexto_ideb_sintese(dados, seed = 7), contexto_ideb_sintese(dados, seed = 7))
})

test_that("#696: a base de análise vira as colunas da síntese (só a rede municipal com IDEB)", {
  base <- utils::read.csv2(testthat::test_path("fixtures", "base-analise-contexto.csv"), stringsAsFactors = FALSE)
  d <- contexto_ideb_de_base(base, "3549904", "anos_iniciais")
  expect_equal(nrow(d), 3)
  expect_equal(d$ideb, c(5.1, 5.2, 5.3))
  expect_equal(d$renda_media, c(1100, 1200, 1300))
  expect_equal(d$distorcao, c(3, 2, 1))
  expect_equal(d$pct_doc_licenciatura, c(1, 1, 1))
  expect_setequal(setdiff(names(d), "ideb"), names(contexto_ideb_esperado()))
  expect_equal(nrow(contexto_ideb_de_base(base, "3549904", "anos_finais")), 0)
})

test_that("#707: a parcial controlando o INSE some quando a relação passa pelo INSE", {
  z <- 1:30
  y <- z + (((1:30) * 7) %% 11) - 5
  x <- z + (((1:30) * 5) %% 13) - 6
  s <- contexto_ideb_sintese(data.frame(ideb = y, renda_media = x, inse = z))
  r <- s[s$fator == "renda_media", ]
  expect_gt(r$rho, 0.6)
  expect_lt(abs(r$rho_parcial), 0.35)
  expect_equal(r$tipo_parcial, "some")
  expect_true(is.na(s[s$fator == "inse", "rho_parcial"]))
  sem <- contexto_ideb_sintese(data.frame(ideb = y, renda_media = x))
  expect_true(is.na(sem$tipo_parcial[sem$fator == "renda_media"]))
})

test_that("#708: no limite quando uma ponta do intervalo encosta no zero", {
  expect_true(contexto_ideb_no_limite(c(-0.59, 0.01)))
  expect_true(contexto_ideb_no_limite(c(-0.61, -0.02)))
  expect_false(contexto_ideb_no_limite(c(-0.5, -0.15)))
  expect_false(contexto_ideb_no_limite(c(0.03, 0.4)))
  expect_true(is.na(contexto_ideb_no_limite(c(NA, NA))))
  s <- contexto_ideb_sintese(data.frame(ideb = 1:20, renda_media = 1:20))
  expect_false(s$no_limite[s$fator == "renda_media"])
})
