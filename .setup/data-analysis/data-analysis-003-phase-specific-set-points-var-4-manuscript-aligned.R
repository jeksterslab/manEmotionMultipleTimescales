data_analysis_phase_specific_set_points <- function() {
  root <- rprojroot::is_rstudio_project

  raw_data <- root$find_file(
    ".setup",
    "data-private",
    "daily.Rds"
  )

  if (!file.exists(raw_data)) {
    message("Raw data file does not exist: ", raw_data)
    return(invisible(NULL))
  }

  source(
    root$find_file(
      ".setup",
      "data-analysis",
      "data-analysis-000-set-point-family-manuscript-aligned.R"
    )
  )
  data_analysis_phase_specific_set_points_var_4()

  # Clean up compilation files generated in the project root.
  project_root <- root$find_file()

  files_to_delete <- list.files(
    path = project_root,
    pattern = "\\.(c|s|so|o)$",
    full.names = TRUE,
    recursive = FALSE,
    ignore.case = TRUE
  )

  if (length(files_to_delete) > 0L) {
    file.remove(files_to_delete)
  }

  invisible(NULL)
}
data_analysis_phase_specific_set_points()
rm(data_analysis_phase_specific_set_points)

rm(data_analysis_daily)

rm(set_point_get_neg_log_likelihood)
rm(set_point_make_positive_definite)
rm(set_point_reconstruct_covariance)
rm(set_point_extract_vcov)
rm(set_point_extract_hessian)
rm(set_point_get_internal_parameters)
rm(set_point_parameter_diagnostics)
rm(set_point_run_multistart)
rm(set_point_linear_combination)

rm(data_analysis_set_points_var_4)

rm(data_analysis_static_set_points_var_4)
rm(data_analysis_phase_specific_set_points_var_4)
