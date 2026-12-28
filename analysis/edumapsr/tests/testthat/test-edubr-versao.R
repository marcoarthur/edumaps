test_that("edubr_lock lê o pino (#1091)", {
  f <- tempfile(fileext = ".lock")
  on.exit(unlink(f), add = TRUE)
  writeLines(c("Pacote: eduBR", "Repositorio: marcoarthur/eduBR", "Tag: v0.1.0",
               "Commit: ea9b2c14f498199a9d222fa9f2079b54d3d160b2"), f)
  p <- edubr_lock(f)
  expect_equal(p$tag, "v0.1.0")
  expect_equal(p$commit, "ea9b2c14f498199a9d222fa9f2079b54d3d160b2")
  expect_null(edubr_lock(file.path(tempdir(), "nao-existe.lock")))
})

test_that("o pino do pacote tem tag e commit", {
  p <- edubr_lock(test_path("..", "..", "inst", "edubr.lock"))
  expect_match(p$tag, "^v[0-9]+\\.[0-9]+\\.[0-9]+$")
  expect_match(p$commit, "^[0-9a-f]{40}$")
})

test_that("edubr_versao_info compara o eduBR instalado com o pino", {
  info <- edubr_versao_info(lock = list(tag = "v0.1.0", commit = "abc"))
  expect_named(info, c("versao", "commit", "tag_fixada", "commit_fixado", "confere"))
  expect_equal(info$tag_fixada, "v0.1.0")
  if (is.na(info$commit)) {
    expect_true(is.na(info$confere))
  } else {
    expect_false(info$confere)
    info2 <- edubr_versao_info(lock = list(tag = "v0.1.0", commit = info$commit))
    expect_true(info2$confere)
  }
  expect_true(is.na(edubr_versao_info(lock = NULL)$confere))
})
