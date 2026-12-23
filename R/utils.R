#' Comes from tidyr
#' @noRd
col_name <- function(x, default = stop("Please supply column name", call. = FALSE))
{
  if (rlang::is_quosure(x)) {
    if (rlang::quo_is_missing(x))
      return(default)
    x <- rlang::quo_get_expr(x)
    if (rlang::is_quosure(x))
      return(col_name(x, default = default))
  }
  if (is.character(x))
    return(x)
  if (identical(x, quote(expr = )))
    return(default)
  if (is.name(x))
    return(as.character(x))
  if (is.null(x))
    return(x)
  stop("Invalid column specification", call. = FALSE)
}
