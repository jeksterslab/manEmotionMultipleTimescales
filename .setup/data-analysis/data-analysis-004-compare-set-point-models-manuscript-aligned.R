data_analysis_compare_set_points_models <- function() {
  root <- rprojroot::is_rstudio_project

  raw_data <- root$find_file(
    ".setup",
    "data-raw",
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
  data_analysis_compare_set_point_models(
    smooth_df = 2:4,
    basis_parameterization = "orthogonal"
  )
}
data_analysis_compare_set_points_models()
rm(data_analysis_compare_set_points_models)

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
rm(data_analysis_smooth_set_points_var_4)

rm(data_analysis_compare_set_point_models)
