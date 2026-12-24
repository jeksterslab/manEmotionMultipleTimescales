#' Manuscript Values
#'
#' Reads the results of the set-point models and the derived quantities for
#' the manuscript, the supplement, and the cover letter (EMO-2026-2640).
#' Only aggregate results are read; no participant-level file.
#'
#' @author Ivan Jacob Agaloos Pesigan
#'
#' @returns Returns a list of results,
#'   or `NULL` if the results folder is absent
#'   (the public repository holds it back until acceptance).
#'
#' @keywords manuscript internal
#' @noRd
.ManuscriptValues <- function() {
  root <- rprojroot::is_rstudio_project
  io <- root$find_file(".setup", "data-analysis", "data-analysis-results-io.R")
  derived <- file.path(
    root$find_file(".setup"),
    "data-analysis",
    "results",
    "derived"
  )
  if (!file.exists(io) || !dir.exists(paths = derived)) {
    NULL
  } else {
    .ManuscriptValuesRead(io = io, root = root)
  }
}
