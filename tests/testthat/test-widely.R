context("widely")

test_that("widely can widen, operate, and re-tidy", {
  skip_if_not_installed("gapminder")
  library(gapminder)

  ret <- gapminder |>
    widely(cor)(year, country, lifeExp)

  expect_is(ret$item1, "character")
  expect_is(ret$item2, "character")

  expect_true(all(c("Afghanistan", "United States") %in% ret$item1))
  expect_true(all(c("Afghanistan", "United States") %in% ret$item2))
  expect_true(all(ret$value <= 1))
  expect_true(all(ret$value >= -1))

  expect_equal(nrow(ret), length(unique(gapminder$country)) ^ 2)

  ret2 <- gapminder |>
    widely(cor, sort = TRUE)(year, country, lifeExp)

  expect_equal(sort(ret$value, decreasing = TRUE), ret2$value)
})

test_that("widely works within groups", {
  skip_if_not_installed("gapminder")
  library(gapminder)

  ret <- gapminder |>
    group_by(continent) |>
    widely(cor)(year, country, lifeExp)

  expect_equal(colnames(ret), c("continent", "item1", "item2", "value"))
  expect_is(ret$item1, "character")
  expect_is(ret$item2, "character")

  expect_true(all(c("Afghanistan", "United States") %in% ret$item1))
  expect_true(all(c("Afghanistan", "United States") %in% ret$item2))
  expect_true(any("Canada" == ret$item1 & "United States" == ret$item2))
  expect_false(any("Afghanistan" == ret$item1 & "United States" == ret$item2))

  expect_true(all(ret$value <= 1))
  expect_true(all(ret$value >= -1))
})

test_that("widely's maximum size argument works", {
  skip_if_not_installed("gapminder")
  library(gapminder)

  f <- function() {
    widely(cor, maximum_size = 1000)(gapminder, year, country, lifeExp)
  }
  expect_error(f(), "1704.*large")
})

test_that("widely's arguments are evaluated when widely itself is called", {
  skip_if_not_installed("gapminder")
  library(gapminder)

  sort <- FALSE
  dist_widely <- widely(dist, sort = sort)
  sort <- TRUE
  ret1 <- dist_widely(gapminder, country, year, lifeExp)

  sort <- FALSE
  dist_widely <- widely(dist, sort = sort)
  ret2 <- dist_widely(gapminder, country, year, lifeExp)

  expect_equal(ret1, ret2)
})

test_that("widely forwards ... arguments within groups", {
  skip_if_not_installed("gapminder")
  library(gapminder)

  ret_man <- gapminder |>
    dplyr::group_by(continent) |>
    widely(dist)(country, year, lifeExp, method = "manhattan") |>
    dplyr::filter(continent == "Asia") |>
    dplyr::ungroup() |>
    dplyr::select(-continent) |>
    dplyr::mutate(
      item1 = as.character(item1),
      item2 = as.character(item2)
    )

  asia_man <- gapminder |>
    dplyr::filter(continent == "Asia") |>
    widely(dist)(country, year, lifeExp, method = "manhattan") |>
    dplyr::mutate(
      item1 = as.character(item1),
      item2 = as.character(item2)
    )

  expect_equal(ret_man, asia_man)
})
