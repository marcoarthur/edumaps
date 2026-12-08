# #801 (DU-05): a contagem dos nascidos vivos do SINASC por município de
# residência, ano e mês. O download e a leitura do .dbc são injetados: o
# teste não usa a rede nem o read.dbc.

fake_baixar <- function(u, d) writeBin(as.raw(1:10), d)

test_that("conta por município (6 dígitos), ano e mês, e apaga o arquivo", {
  dir <- tempfile("sinasc"); dir.create(dir)
  d <- data.frame(
    CODMUNRES = c("355410", "355410", "355410", "3554102", "130080", "", "355410"),
    DTNASC    = c("01042017", "15042017", "02052017", "31032018", "10012017", "01012017", "99999999"),
    OUTRA     = 1:7, stringsAsFactors = FALSE)
  r <- sinasc_contagens("ftp://ftp.datasus.gov.br/x/DNSP2017.dbc", destdir = dir,
                        baixar = fake_baixar, ler = function(a) d)
  expect_equal(r$arquivo, "DNSP2017.dbc")
  expect_equal(r$bytes, 10)
  expect_equal(r$registros, 7L)
  expect_equal(r$sem_data, 2L)   # sem município e mês 99
  c <- r$contagens
  expect_equal(names(c), c("codmunres", "ano", "mes", "nascidos"))
  expect_equal(c$nascidos[c$codmunres == "355410" & c$ano == 2017 & c$mes == 4], 2)
  expect_equal(c$nascidos[c$codmunres == "355410" & c$ano == 2018 & c$mes == 3], 1)  # 7 dígitos vira 6
  expect_equal(sum(c$nascidos), 5)
  expect_false(file.exists(file.path(dir, "DNSP2017.dbc")))
})

test_that("recusa URL que não é .dbc e arquivo sem as colunas", {
  expect_error(sinasc_contagens("ftp://x/a.csv"), class = "edumaps_client_error")
  expect_error(sinasc_contagens("ftp://x/DNAC2020.dbc", destdir = tempdir(), baixar = fake_baixar,
                                ler = function(a) data.frame(X = 1)), "CODMUNRES, DTNASC")
})

test_that("arquivo sem nenhum registro válido devolve a tabela vazia", {
  r <- sinasc_contagens("ftp://x/DNAC2020.dbc", destdir = tempdir(), baixar = fake_baixar,
                        ler = function(a) data.frame(CODMUNRES = "x", DTNASC = "y"))
  expect_equal(nrow(r$contagens), 0)
  expect_equal(r$sem_data, 1L)
})

test_that("sem o .dbc, tenta o .DBC (DNSP2018.DBC no FTP)", {
  pedidas <- character()
  baixar <- function(u, d) {
    pedidas <<- c(pedidas, u)
    if (grepl("\\.dbc$", u)) stop("cannot open URL")
    writeBin(as.raw(1:3), d)
  }
  r <- sinasc_contagens("ftp://x/DNSP2018.dbc", destdir = tempdir(), baixar = baixar,
                        ler = function(a) data.frame(CODMUNRES = "355410", DTNASC = "01012018"))
  expect_equal(pedidas, c("ftp://x/DNSP2018.dbc", "ftp://x/DNSP2018.DBC"))
  expect_equal(r$arquivo, "DNSP2018.dbc")
  expect_equal(sum(r$contagens$nascidos), 1)
  expect_error(sinasc_contagens("ftp://x/DNSP2019.dbc", destdir = tempdir(),
                                baixar = function(u, d) stop("cannot open URL"), ler = identity), "cannot open URL")
})
