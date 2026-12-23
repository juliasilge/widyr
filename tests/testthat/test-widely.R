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

test_that("widely and pairwise/widely helpers support tidy eval embracing", {
  d <- tibble::tibble(
    col = rep(c("a", "b", "c"), each = 3),
    row = rep(c("d", "e", "f"), 3),
    value = c(1, 2, 3, 6, 5, 4, 7, 9, 8)
  )

  wrap_widely <- function(data, var1, var2, var3) {
    data |>
      widely(dist)({{ var1 }}, {{ var2 }}, {{ var3 }})
  }
  wrap_dist <- function(data, var1, var2, var3) {
    data |>
      pairwise_dist({{ var1 }}, {{ var2 }}, {{ var3 }})
  }
  wrap_delta <- function(data, var1, var2, var3) {
    data |>
      pairwise_delta({{ var1 }}, {{ var2 }}, {{ var3 }})
  }
  wrap_pmi <- function(data, var1, var2) {
    data |>
      pairwise_pmi({{ var1 }}, {{ var2 }})
  }
  wrap_sim <- function(data, var1, var2, var3) {
    data |>
      pairwise_similarity({{ var1 }}, {{ var2 }}, {{ var3 }})
  }
  wrap_svd <- function(data, var1, var2, var3) {
    data |>
      widely_svd({{ var1 }}, {{ var2 }}, {{ var3 }})
  }
  wrap_hclust <- function(data, var1, var2, var3) {
    data |>
      widely_hclust({{ var1 }}, {{ var2 }}, {{ var3 }}, k = 2)
  }
  wrap_kmeans <- function(data, var1, var2, var3) {
    data |>
      widely_kmeans({{ var1 }}, {{ var2 }}, {{ var3 }}, k = 2)
  }

  expect_equal(wrap_widely(d, col, row, value), widely(dist)(d, col, row, value))
  expect_equal(wrap_dist(d, col, row, value), pairwise_dist(d, col, row, value))
  expect_equal(wrap_delta(d, col, row, value), pairwise_delta(d, col, row, value))
  expect_equal(wrap_pmi(d, col, row), pairwise_pmi(d, col, row))
  expect_equal(wrap_sim(d, col, row, value), pairwise_similarity(d, col, row, value))
  expect_equal(wrap_svd(d, col, row, value), widely_svd(d, col, row, value))

  dists <- pairwise_dist(d, col, row, value)
  expect_equal(
    wrap_hclust(dists, item1, item2, distance),
    widely_hclust(dists, item1, item2, distance, k = 2)
  )

  set.seed(1)
  km_wrapped <- wrap_kmeans(d, col, row, value)
  set.seed(1)
  km_direct <- widely_kmeans(d, col, row, value, k = 2)
  expect_equal(km_wrapped, km_direct)
})
