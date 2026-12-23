context("squarely")

suppressPackageStartupMessages(library(dplyr))

test_that("Can perform 'squarely' operations on pairs of items", {
  if (require("gapminder", quietly = TRUE)) {
    ncountries <- length(unique(gapminder$country))

    closest <- gapminder |>
      squarely(dist)(country, year, lifeExp)

    expect_equal(colnames(closest), c("item1", "item2", "value"))

    expect_equal(nrow(closest), ncountries * (ncountries - 1) / 2)
  }
})

test_that("Can perform 'squarely' within groups", {
  if (require("gapminder", quietly = TRUE)) {
    closest_continent <- gapminder |>
      group_by(continent) |>
      squarely(dist)(country, year, lifeExp)

    expect_equal(colnames(closest_continent), c("continent", "item1", "item2", "value"))
    expect_equal(nrow(closest_continent), 2590)
    expect_equal(unique(closest_continent$continent),
                 unique(gapminder$continent))
  }
})

test_that("squarely forwards ... arguments within groups", {
  skip_if_not_installed("gapminder")
  library(gapminder)

  ret_man <- gapminder |>
    dplyr::group_by(continent) |>
    squarely(dist)(country, year, lifeExp, method = "manhattan") |>
    dplyr::filter(continent == "Asia") |>
    dplyr::ungroup() |>
    dplyr::select(-continent)

  asia_man <- gapminder |>
    dplyr::filter(continent == "Asia") |>
    squarely(dist)(country, year, lifeExp, method = "manhattan")

  expect_equal(ret_man, asia_man)
})

test_that("squarely supports tidy eval embracing", {
  d <- tibble(
    col = rep(c("a", "b", "c"), each = 3),
    row = rep(c("d", "e", "f"), 3),
    value = c(1, 2, 3, 6, 5, 4, 7, 9, 8)
  )

  wrap_squarely <- function(data, var1, var2, var3) {
    data |>
      squarely(dist)({{ var1 }}, {{ var2 }}, {{ var3 }})
  }

  expect_equal(
    wrap_squarely(d, col, row, value),
    squarely(dist)(d, col, row, value)
  )
})
