context("widely_hclust")

suppressPackageStartupMessages(library(dplyr))

test_that("widely_hclust gives the same clusters if each pair is listed once", {
  d <- tibble(item = rep(letters[1:6], each = 2),
              feature = rep(c("x", "y"), 6),
              value = c(0, 1, 1, 0, 1, 1, 9, 8, 8, 9, 9, 9))

  both <- d |>
    pairwise_dist(item, feature, value) |>
    widely_hclust(item1, item2, distance, k = 2)
  once <- d |>
    pairwise_dist(item, feature, value, upper = FALSE) |>
    widely_hclust(item1, item2, distance, k = 2)

  clusters <- function(x) split(sort(x$item), x$cluster[order(x$item)])
  expected <- list(`1` = c("a", "b", "c"), `2` = c("d", "e", "f"))
  expect_equal(clusters(both), expected)
  expect_equal(clusters(once), expected)
})
