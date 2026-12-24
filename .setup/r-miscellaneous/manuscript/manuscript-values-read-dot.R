#' Read the Manuscript Values
#'
#' Called by `.ManuscriptValues()` when the results folder exists.
#'
#' @author Ivan Jacob Agaloos Pesigan
#'
#' @returns Returns a list: `derived` (the derived quantities), `phase`,
#'   and `static` (the model results; `NULL` if absent).
#'
#' @param io Character string.
#'   Path of `data-analysis-results-io.R`.
#' @param root `rprojroot` criterion.
#'
#' @keywords manuscript internal
#' @noRd
.ManuscriptValuesRead <- function(io,
                                  root) {
  env <- new.env()
  sys.source(file = io, envir = env)
  read_model <- function(tag) {
    env$set_point_read_results(
      tag = tag,
      parts = c("meta", "estimates", "inference", "multistart"),
      root = root
    )
  }
  list(
    derived = env$set_point_read_derived(root = root),
    phase = read_model(tag = "phase"),
    static = read_model(tag = "static")
  )
}
