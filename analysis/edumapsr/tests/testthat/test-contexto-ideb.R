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
