## ---------------------------------------------------------------------------
## Manuscript-aligned set-point model family
##
## This file implements two models that differ ONLY in the slow set-point
## function while sharing the same latent-state parameterization, initial
## condition, fast VAR(1), innovation covariance, between-person set-point
## covariance, measurement-error variance, optimization strategy, and
## diagnostics.
##
## Latent states:
##   z_i,t : within-person deviation from the current person-/time-specific
##           set point
##   u_i   : participant-specific, time-invariant set-point deviation
##
## Common fast process:
##   z_i,t = B z_i,t-1 + epsilon_i,t
##   u_i,t = u_i,t-1
##
## Common measurement representation:
##   y_i,t = mu_i,t + z_i,t + e_i,t
##
## where mu_i,t differs by slow model:
##   static: mu_i,t = kappa + u_i
##   phase : mu_i,t = kappa + u_i + delta_I I_i,t + delta_P P_i,t
##
## This z-state parameterization is algebraically equivalent to
##   eta_i,t = mu_i,t + B [eta_i,t-1 - mu_i,t-1] + epsilon_i,t
## with eta_i,t = mu_i,t + z_i,t.
##
## Initial condition (matching the manuscript):
##   E(z_i,1) = 0
##   Var(z_i,1) = initial_deviation_variance * I
##   E(u_i) = 0
##   Var(u_i) = Sigma_u (freely estimated)
##
## Run from the project root so rprojroot can locate .setup/data-private/daily.Rds.
##
## Results are saved in small files by kind under .setup/data-analysis/results/<model>/
## (see data-analysis-results-io.R and .setup/ai/specs/2026-11-13-modular-results.md).
## ---------------------------------------------------------------------------

source(
  rprojroot::is_rstudio_project$find_file(
    ".setup", "data-analysis", "data-analysis-results-io.R"
  )
)

## ---------------------------------------------------------------------------
## Preprocessing
## ---------------------------------------------------------------------------

data_analysis_daily <- function(overwrite = FALSE,
                                support_min_fraction = 0.20) {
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

  output <- root$find_file(
    ".setup",
    "data-private",
    "emotion-data.Rds"
  )

  required_derived_variables <- c(
    "ACTIVE_START_DAY",
    "ACTIVE_END_DAY",
    "PHASE",
    "PHASE_INTERVENTION",
    "PHASE_POST",
    "INTERVENTION_RELATIVE_DAY",
    "INTERVENTION_END_RELATIVE_DAY",
    "ANALYSIS_ANY_OBS",
    "RELATIVE_DAY_N_SCHEDULED",
    "RELATIVE_DAY_N_OBSERVED",
    "RELATIVE_DAY_OBSERVED_FRACTION",
    "RELATIVE_DAY_SUPPORTED"
  )

  if (
    length(support_min_fraction) != 1L ||
      !is.finite(support_min_fraction) ||
      support_min_fraction <= 0 ||
      support_min_fraction > 1
  ) {
    stop("support_min_fraction must be in (0, 1].")
  }

  write <- !file.exists(output) || overwrite

  if (!write && file.exists(output)) {
    cached_data <- readRDS(output)
    cached_version <- attr(cached_data, "emotion_data_version")
    cached_fraction <- attr(cached_data, "support_min_fraction")

    write <-
      !all(required_derived_variables %in% names(cached_data)) ||
        !identical(cached_version, "set_points_supported_range_v2") ||
        !isTRUE(all.equal(cached_fraction, support_min_fraction))
  }

  if (!write) {
    return(invisible(readRDS(output)))
  }

  cat("\ndata_analysis_daily\n")

  Sys.setenv(
    OMP_NUM_THREADS = "1",
    MKL_NUM_THREADS = "1",
    OPENBLAS_NUM_THREADS = "1"
  )

  data <- readRDS(raw_data)

  data[] <- lapply(
    X = data,
    FUN = function(x) {
      if (is.numeric(x)) {
        x[is.nan(x)] <- NA
      }
      x
    }
  )

  daily_columns <- c(
    "PE10", "NE10", "PE10_7DAY_BASE", "PE10_FULL_BASE",
    "DAILYDES_AMUSE", "DAILYDES_ANGRY", "DAILYDES_ASHM",
    "DAILYDES_AWE", "DAILYDES_SCORN", "DAILYDES_DISG",
    "DAILYDES_EMB", "DAILYDES_GRATE", "DAILYDES_GUILT",
    "DAILYDES_HATE", "DAILYDES_HOPE", "DAILYDES_INSP",
    "DAILYDES_INTER", "DAILYDES_GLAD", "DAILYDES_LOVE",
    "DAILYDES_PROUD", "DAILYDES_SAD", "DAILYDES_SCARE",
    "DAILYDES_SERE", "DAILYDES_STRE", "DAILYDIET_FRUIT",
    "DAILYDIET_VEG", "DAILYDIET_POS", "DAILYDIET_NEG",
    "DAILYPA_VIG", "DAILYPA_VIGTIME", "DAILYPA_VIGPOS",
    "DAILYPA_VIGNEG", "DAILYPA_MOD", "DAILYPA_MODTIME",
    "DAILYPA_MODPOS", "DAILYPA_MODNEG", "DAILYPA_STR",
    "DAILYPA_STRPOS", "DAILYPA_STRNEG", "DAILYTOB",
    "DAILYTOB_TIME", "DAILYTOB_POS", "DAILYTOB_NEG",
    "DAILYALC", "DAILYALC_NUM", "DAILYALC_POS", "DAILYALC_NEG",
    "DAILYMED", "DAILYMED_TIME", "DAILYMED_POS", "DAILYMED_NEG",
    "DAILYMED_INF", "DAILYSPI_1", "DAILYSPI_2", "DAILYSPI_3",
    "DAILYSPI_4", "DAILYINT"
  )

  missing_daily_columns <- setdiff(daily_columns, names(data))

  if (length(missing_daily_columns) > 0L) {
    stop(
      "The raw data are missing expected daily columns: ",
      paste(missing_daily_columns, collapse = ", ")
    )
  }

  data[data$BIWEEKLY == 1, daily_columns] <- NA

  active_idx <- !is.na(data$ACTIVE_WORK) & data$ACTIVE_WORK == 1

  active_start <- tapply(
    data$DAY_IN_STUDY[active_idx],
    data$PID[active_idx],
    min,
    na.rm = TRUE
  )

  active_end <- tapply(
    data$DAY_IN_STUDY[active_idx],
    data$PID[active_idx],
    max,
    na.rm = TRUE
  )

  pid_chr <- as.character(data$PID)

  data$ACTIVE_START_DAY <- unname(active_start[pid_chr])
  data$ACTIVE_END_DAY <- unname(active_end[pid_chr])

  data$ACTIVE_WORK_FILL <- ifelse(
    !is.na(data$ACTIVE_START_DAY) &
      data$DAY_IN_STUDY >= data$ACTIVE_START_DAY &
      data$DAY_IN_STUDY <= data$ACTIVE_END_DAY,
    1L,
    ifelse(!is.na(data$ACTIVE_START_DAY), 0L, NA_integer_)
  )

  data$ACTIVE_ALL_FILL <- ifelse(
    !is.na(data$ACTIVE_START_DAY) &
      data$DAY_IN_STUDY >= data$ACTIVE_START_DAY,
    1L,
    ifelse(!is.na(data$ACTIVE_START_DAY), 0L, NA_integer_)
  )

  idx_work <- is.na(data$ACTIVE_WORK)
  data$ACTIVE_WORK[idx_work] <- data$ACTIVE_WORK_FILL[idx_work]

  idx_all <- is.na(data$ACTIVE_ALL)
  data$ACTIVE_ALL[idx_all] <- data$ACTIVE_ALL_FILL[idx_all]

  data$PHASE <- NA_character_
  data$PHASE[data$ACTIVE_ALL == 0] <- "initial"
  data$PHASE[data$ACTIVE_WORK == 1] <- "intervention"
  data$PHASE[data$ACTIVE_ALL == 1 & data$ACTIVE_WORK == 0] <- "post"

  data$PHASE <- factor(
    data$PHASE,
    levels = c("initial", "intervention", "post")
  )

  data$PHASE_INTERVENTION <- as.integer(data$PHASE == "intervention")
  data$PHASE_POST <- as.integer(data$PHASE == "post")

  data$INTERVENTION_RELATIVE_DAY <-
    data$DAY_IN_STUDY - data$ACTIVE_START_DAY

  data$INTERVENTION_END_RELATIVE_DAY <-
    data$DAY_IN_STUDY - data$ACTIVE_END_DAY

  missing_intervention_start <- unique(
    data$PID[is.na(data$ACTIVE_START_DAY)]
  )

  if (length(missing_intervention_start) > 0L) {
    warning(
      "Could not recover ACTIVE_START_DAY for ",
      length(missing_intervention_start),
      " participant(s). Their intervention-relative day is missing."
    )
  }

  analysis_variables <- c(
    "PE10",
    "NE10",
    "DAILYMED_INF",
    "DAILYINT"
  )

  data$ANALYSIS_ANY_OBS <-
    rowSums(!is.na(data[, analysis_variables, drop = FALSE])) > 0L

  valid_relative_day <- is.finite(data$INTERVENTION_RELATIVE_DAY)
  eligible_pid <- unique(data$PID[valid_relative_day])
  total_eligible_participants <- length(eligible_pid)

  if (total_eligible_participants < 1L) {
    stop("No participant has a finite intervention-relative day.")
  }

  support_days <- sort(unique(
    data$INTERVENTION_RELATIVE_DAY[valid_relative_day]
  ))

  support_table <- do.call(
    rbind,
    lapply(
      support_days,
      function(day) {
        day_rows <- valid_relative_day &
          data$INTERVENTION_RELATIVE_DAY == day
        observed_rows <- day_rows & data$ANALYSIS_ANY_OBS

        n_scheduled <- length(unique(data$PID[day_rows]))
        n_observed <- length(unique(data$PID[observed_rows]))

        data.frame(
          INTERVENTION_RELATIVE_DAY = day,
          N_SCHEDULED = n_scheduled,
          N_OBSERVED = n_observed,
          OBSERVED_FRACTION = n_observed / total_eligible_participants,
          stringsAsFactors = FALSE
        )
      }
    )
  )

  support_table$MEETS_FRACTION_THRESHOLD <-
    support_table$OBSERVED_FRACTION >= support_min_fraction

  eligible_rows <- which(support_table$MEETS_FRACTION_THRESHOLD)

  if (length(eligible_rows) == 0L) {
    stop(
      "No intervention-relative day meets support_min_fraction = ",
      support_min_fraction,
      "."
    )
  }

  eligible_days <- support_table$INTERVENTION_RELATIVE_DAY[eligible_rows]
  run_id <- cumsum(c(TRUE, diff(eligible_days) != 1))
  zero_run <- unique(run_id[eligible_days == 0])

  if (length(zero_run) != 1L) {
    stop(
      "Intervention day zero does not belong to a contiguous range meeting ",
      "the empirical-support threshold."
    )
  }

  supported_days <- eligible_days[run_id == zero_run]
  supported_range <- range(supported_days)

  support_table$SUPPORTED_CONTIGUOUS_RANGE <-
    support_table$INTERVENTION_RELATIVE_DAY >= supported_range[1] &
      support_table$INTERVENTION_RELATIVE_DAY <= supported_range[2]

  support_match <- match(
    data$INTERVENTION_RELATIVE_DAY,
    support_table$INTERVENTION_RELATIVE_DAY
  )

  data$RELATIVE_DAY_N_SCHEDULED <-
    support_table$N_SCHEDULED[support_match]
  data$RELATIVE_DAY_N_OBSERVED <-
    support_table$N_OBSERVED[support_match]
  data$RELATIVE_DAY_OBSERVED_FRACTION <-
    support_table$OBSERVED_FRACTION[support_match]
  data$RELATIVE_DAY_SUPPORTED <-
    support_table$SUPPORTED_CONTIGUOUS_RANGE[support_match]

  attr(data, "emotion_data_version") <-
    "set_points_supported_range_v2"
  attr(data, "analysis_variables") <- analysis_variables
  attr(data, "support_min_fraction") <- support_min_fraction
  attr(data, "relative_day_support_table") <- support_table
  attr(data, "supported_relative_day_range") <- supported_range
  attr(data, "number_eligible_participants") <-
    total_eligible_participants

  saveRDS(data, output, compress = "xz")
  invisible(data)
}

## ---------------------------------------------------------------------------
## Shared numerical helpers
## ---------------------------------------------------------------------------

set_point_get_neg_log_likelihood <- function(object) {
  value <- tryCatch(
    as.numeric(object@neg.log.likelihood),
    error = function(e) NA_real_
  )

  if (length(value) != 1L || !is.finite(value)) {
    return(NA_real_)
  }

  value
}

set_point_make_positive_definite <- function(x, ridge = 1e-6) {
  x <- as.matrix(x)
  x <- (x + t(x)) / 2
  eigen_x <- eigen(x, symmetric = TRUE)
  eigen_x$values <- pmax(eigen_x$values, ridge)

  answer <- eigen_x$vectors %*%
    diag(eigen_x$values, nrow = length(eigen_x$values)) %*%
    t(eigen_x$vectors)

  answer <- (answer + t(answer)) / 2
  dimnames(answer) <- dimnames(x)
  answer
}

set_point_reconstruct_covariance <- function(parameter_matrix, estimates) {
  answer <- matrix(
    NA_real_,
    nrow = nrow(parameter_matrix),
    ncol = ncol(parameter_matrix),
    dimnames = dimnames(parameter_matrix)
  )

  for (row in seq_len(nrow(parameter_matrix))) {
    for (column in seq_len(ncol(parameter_matrix))) {
      parameter_name <- parameter_matrix[row, column]

      if (
        !identical(parameter_name, "fixed") &&
          parameter_name %in% names(estimates)
      ) {
        answer[row, column] <- estimates[[parameter_name]]
      }
    }
  }

  answer
}

set_point_extract_vcov <- function(object) {
  answer <- tryCatch(
    as.matrix(stats::vcov(object)),
    error = function(e) NULL
  )

  if (!is.null(answer) && length(answer) > 0L) {
    return(answer)
  }

  if (isS4(object)) {
    candidate_slots <- intersect(
      c("vcov", "covariance", "parameter.covariance"),
      methods::slotNames(object)
    )

    for (candidate in candidate_slots) {
      answer <- tryCatch(
        as.matrix(methods::slot(object, candidate)),
        error = function(e) NULL
      )

      if (!is.null(answer) && length(answer) > 0L) {
        return(answer)
      }
    }
  }

  NULL
}

set_point_extract_hessian <- function(object, vcov_matrix = NULL) {
  if (isS4(object)) {
    candidate_slots <- intersect(
      c("hessian", "Hessian", "hess"),
      methods::slotNames(object)
    )

    for (candidate in candidate_slots) {
      answer <- tryCatch(
        as.matrix(methods::slot(object, candidate)),
        error = function(e) NULL
      )

      if (!is.null(answer) && length(answer) > 0L) {
        return(list(value = answer, source = paste0("slot:", candidate)))
      }
    }
  }

  if (
    !is.null(vcov_matrix) &&
      nrow(vcov_matrix) == ncol(vcov_matrix) &&
      all(is.finite(vcov_matrix))
  ) {
    answer <- tryCatch(solve(vcov_matrix), error = function(e) NULL)

    if (!is.null(answer)) {
      return(list(value = answer, source = "inverse_vcov"))
    }
  }

  list(value = NULL, source = NA_character_)
}

set_point_get_internal_parameters <- function(fit, parameter_names) {
  answer <- tryCatch(
    fit@fitted.parameters,
    error = function(e) NULL
  )

  if (is.null(answer) || length(answer) != length(parameter_names)) {
    return(NULL)
  }

  if (is.null(names(answer))) {
    names(answer) <- parameter_names
  }

  answer
}

set_point_parameter_diagnostics <- function(fit,
                                            estimates,
                                            lower_bounds = NULL,
                                            upper_bounds = NULL,
                                            parameter_names = names(estimates),
                                            bound_tolerance = 1e-5,
                                            eigen_tolerance = 1e-8) {
  vcov_matrix <- set_point_extract_vcov(fit)
  hessian_info <- set_point_extract_hessian(fit, vcov_matrix)
  hessian <- hessian_info$value

  standard_errors <- setNames(
    rep(NA_real_, length(estimates)),
    names(estimates)
  )

  if (
    !is.null(vcov_matrix) &&
      nrow(vcov_matrix) == length(estimates) &&
      ncol(vcov_matrix) == length(estimates)
  ) {
    if (is.null(rownames(vcov_matrix))) {
      rownames(vcov_matrix) <- names(estimates)
      colnames(vcov_matrix) <- names(estimates)
    }

    common <- intersect(names(estimates), rownames(vcov_matrix))
    variance_values <- diag(vcov_matrix[common, common, drop = FALSE])
    valid_variance <- is.finite(variance_values) & variance_values >= 0
    standard_errors[common[valid_variance]] <- sqrt(
      variance_values[valid_variance]
    )
  }

  invalid_standard_error <- !is.finite(standard_errors)

  hessian_eigenvalues <- numeric(0)
  hessian_positive_definite <- NA
  hessian_condition_number <- NA_real_

  if (
    !is.null(hessian) &&
      nrow(hessian) == ncol(hessian) &&
      all(is.finite(hessian))
  ) {
    hessian <- (hessian + t(hessian)) / 2
    hessian_eigenvalues <- eigen(
      hessian,
      symmetric = TRUE,
      only.values = TRUE
    )$values

    hessian_positive_definite <-
      min(hessian_eigenvalues) > eigen_tolerance

    if (all(hessian_eigenvalues > 0)) {
      hessian_condition_number <-
        max(hessian_eigenvalues) / min(hessian_eigenvalues)
    } else {
      hessian_condition_number <- Inf
    }
  }

  ## IMPORTANT: dynr covariance parameters are optimized on an internal LDL
  ## scale. Bounds therefore must be checked against fit@fitted.parameters,
  ## not against coef(fit), which is on the reported covariance scale.
  internal_estimates <- set_point_get_internal_parameters(
    fit = fit,
    parameter_names = parameter_names
  )

  at_lower_bound <- setNames(rep(FALSE, length(parameter_names)), parameter_names)
  at_upper_bound <- at_lower_bound

  if (!is.null(internal_estimates)) {
    if (!is.null(lower_bounds)) {
      common <- intersect(names(internal_estimates), names(lower_bounds))
      finite_lower <- is.finite(lower_bounds[common])
      at_lower_bound[common[finite_lower]] <-
        internal_estimates[common[finite_lower]] <=
          lower_bounds[common[finite_lower]] + bound_tolerance
    }

    if (!is.null(upper_bounds)) {
      common <- intersect(names(internal_estimates), names(upper_bounds))
      finite_upper <- is.finite(upper_bounds[common])
      at_upper_bound[common[finite_upper]] <-
        internal_estimates[common[finite_upper]] >=
          upper_bounds[common[finite_upper]] - bound_tolerance
    }
  }

  list(
    vcov = vcov_matrix,
    hessian = hessian,
    hessian_source = hessian_info$source,
    standard_errors = standard_errors,
    invalid_standard_error = invalid_standard_error,
    invalid_standard_error_names =
      names(standard_errors)[invalid_standard_error],
    number_invalid_standard_errors = sum(invalid_standard_error),
    hessian_eigenvalues = hessian_eigenvalues,
    hessian_minimum_eigenvalue = if (length(hessian_eigenvalues) > 0L) {
      min(hessian_eigenvalues)
    } else {
      NA_real_
    },
    hessian_positive_definite = hessian_positive_definite,
    hessian_condition_number = hessian_condition_number,
    internal_estimates = internal_estimates,
    at_lower_bound = at_lower_bound,
    at_upper_bound = at_upper_bound,
    parameters_at_bounds = parameter_names[
      at_lower_bound | at_upper_bound
    ],
    number_parameters_at_bounds = sum(at_lower_bound | at_upper_bound)
  )
}

set_point_run_multistart <- function(dynr_model,
                                     n_starts = 5L,
                                     start_seed = 42L,
                                     start_jitter = 0.10,
                                     replication_tolerance = 1e-4,
                                     verbose = TRUE,
                                     debug_flag = TRUE) {
  n_starts <- as.integer(n_starts)

  if (length(n_starts) != 1L || is.na(n_starts) || n_starts < 1L) {
    stop("n_starts must be a positive integer.")
  }

  if (
    length(start_jitter) != 1L ||
      !is.finite(start_jitter) ||
      start_jitter < 0
  ) {
    stop("start_jitter must be a nonnegative finite number.")
  }

  base_start <- dynr_model@xstart

  if (is.null(names(base_start))) {
    names(base_start) <- dynr_model$param.names
  }

  lower_bounds <- dynr_model@lb
  upper_bounds <- dynr_model@ub

  if (is.null(names(lower_bounds))) {
    names(lower_bounds) <- dynr_model$param.names
  }
  if (is.null(names(upper_bounds))) {
    names(upper_bounds) <- dynr_model$param.names
  }

  lower_bounds <- lower_bounds[names(base_start)]
  upper_bounds <- upper_bounds[names(base_start)]

  set.seed(start_seed)

  start_table <- data.frame(
    start = seq_len(n_starts),
    finite_solution = FALSE,
    neg_log_likelihood = NA_real_,
    error = NA_character_,
    stringsAsFactors = FALSE
  )

  best_nll <- Inf
  best_fit <- NULL
  best_internal_start <- NULL

  for (start_index in seq_len(n_starts)) {
    model_start <- dynr_model
    start_values <- base_start

    if (start_index > 1L && start_jitter > 0) {
      jitter_scale <- start_jitter * pmax(abs(base_start), 1)
      start_values <- base_start +
        stats::rnorm(length(base_start), sd = jitter_scale)
      names(start_values) <- names(base_start)

      finite_lower <- is.finite(lower_bounds)
      finite_upper <- is.finite(upper_bounds)

      start_values[finite_lower] <- pmax(
        start_values[finite_lower],
        lower_bounds[finite_lower]
      )
      start_values[finite_upper] <- pmin(
        start_values[finite_upper],
        upper_bounds[finite_upper]
      )
    }

    model_start@xstart <- start_values

    optimization_fit <- tryCatch(
      dynr::dynr.cook(
        model_start,
        optimization_flag = TRUE,
        hessian_flag = FALSE,
        verbose = verbose,
        debug_flag = debug_flag
      ),
      error = function(e) e
    )

    if (inherits(optimization_fit, "error")) {
      start_table$error[start_index] <- conditionMessage(optimization_fit)
      next
    }

    current_nll <- set_point_get_neg_log_likelihood(optimization_fit)
    start_table$neg_log_likelihood[start_index] <- current_nll
    start_table$finite_solution[start_index] <- is.finite(current_nll)

    if (is.finite(current_nll) && current_nll < best_nll) {
      best_nll <- current_nll
      best_fit <- optimization_fit
      best_internal_start <- optimization_fit@fitted.parameters

      if (is.null(names(best_internal_start))) {
        names(best_internal_start) <- names(base_start)
      }
    }
  }

  if (
    is.null(best_fit) ||
      is.null(best_internal_start) ||
      !is.finite(best_nll)
  ) {
    stop("None of the multistart optimizations returned a finite likelihood.")
  }

  replicated <-
    is.finite(start_table$neg_log_likelihood) &
      abs(start_table$neg_log_likelihood - best_nll) <= replication_tolerance

  start_table$replicates_best <- replicated

  list(
    best_fit = best_fit,
    best_internal_start = best_internal_start,
    best_neg_log_likelihood = best_nll,
    start_table = start_table,
    replicated_optimum_count = sum(replicated),
    optimum_replicated = if (n_starts > 1L) sum(replicated) >= 2L else NA,
    n_starts = n_starts,
    start_seed = start_seed,
    start_jitter = start_jitter,
    jitter_scale = "dynr_internal_xstart_ldl",
    replication_tolerance = replication_tolerance
  )
}

set_point_linear_combination <- function(estimates,
                                         vcov_matrix,
                                         weights,
                                         level = 0.95) {
  weights <- weights[weights != 0]
  missing <- setdiff(names(weights), names(estimates))

  if (length(missing) > 0L) {
    stop("Missing parameters for linear combination: ", paste(missing, collapse = ", "))
  }

  estimate <- sum(weights * estimates[names(weights)])
  standard_error <- NA_real_

  if (
    !is.null(vcov_matrix) &&
      all(names(weights) %in% rownames(vcov_matrix))
  ) {
    V <- vcov_matrix[names(weights), names(weights), drop = FALSE]
    variance <- as.numeric(t(weights) %*% V %*% weights)
    if (is.finite(variance) && variance >= 0) {
      standard_error <- sqrt(variance)
    }
  }

  z <- stats::qnorm(1 - (1 - level) / 2)

  c(
    estimate = estimate,
    standard_error = standard_error,
    lower = if (is.finite(standard_error)) estimate - z * standard_error else NA_real_,
    upper = if (is.finite(standard_error)) estimate + z * standard_error else NA_real_
  )
}

## ---------------------------------------------------------------------------
## Shared model-fitting function
## ---------------------------------------------------------------------------

data_analysis_set_points_var_4 <- function(
  slow_model = c("phase", "static"),
  overwrite = FALSE,
  initial_deviation_variance = 1e-6,
  measurement_error_variance = 1e-4,
  result_tag = NULL,
  beta_ar_start = 0.20,
  beta_cr_start = 0.00,
  process_var_start = 0.20,
  random_intercept_ridge = 1e-4,
  center_observed = FALSE,
  hessian_flag = TRUE,
  maxeval = 100000,
  final_likelihood_tolerance = 1e-6,
  n_starts = 5L,
  start_seed = 42L,
  start_jitter = 0.10,
  replication_tolerance = 1e-4,
  verbose = TRUE,
  debug_flag = TRUE
) {
  slow_model <- match.arg(slow_model)

  if (
    length(initial_deviation_variance) != 1L ||
      !is.finite(initial_deviation_variance) ||
      initial_deviation_variance <= 0
  ) {
    stop("initial_deviation_variance must be one positive finite number.")
  }

  if (
    length(measurement_error_variance) != 1L ||
      !is.finite(measurement_error_variance) ||
      measurement_error_variance <= 0
  ) {
    stop("measurement_error_variance must be one positive finite number.")
  }

  root <- rprojroot::is_rstudio_project
  raw_data <- root$find_file(".setup", "data-private", "daily.Rds")

  if (!file.exists(raw_data)) {
    message("Raw data file does not exist: ", raw_data)
    return(invisible(NULL))
  }

  data_analysis_daily(overwrite = FALSE)

  emotion_daily <- root$find_file(".setup", "data-private", "emotion-data.Rds")

  if (!file.exists(emotion_daily)) {
    stop("Processed data file not found: ", emotion_daily)
  }

  tag <- set_point_result_tag(slow_model = slow_model)
  ## A sensitivity fit (for example another initial condition) is saved under its
  ## own folder so that it never replaces the primary results.
  if (!is.null(result_tag)) {
    tag <- result_tag
  }

  if (!overwrite) {
    cached <- set_point_read_results(tag = tag, root = root)
    if (
      !is.null(cached) &&
        identical(cached$analysis_version, "manuscript_aligned_z_state_v1") &&
        identical(cached$slow_model, slow_model)
    ) {
      return(invisible(cached))
    }
  }

  cat("\ndata_analysis_set_points_var_4: slow_model = ", slow_model, "\n", sep = "")

  Sys.setenv(
    OMP_NUM_THREADS = "1",
    MKL_NUM_THREADS = "1",
    OPENBLAS_NUM_THREADS = "1"
  )

  data <- readRDS(emotion_daily)

  required_vars <- c(
    "PID", "DAY_IN_STUDY", "PHASE", "PHASE_INTERVENTION", "PHASE_POST",
    "PE10", "NE10", "DAILYMED_INF", "DAILYINT"
  )

  missing_vars <- setdiff(required_vars, names(data))
  if (length(missing_vars) > 0L) {
    stop("Missing required variables: ", paste(missing_vars, collapse = ", "))
  }

  data <- data[order(data$PID, data$DAY_IN_STUDY), , drop = FALSE]

  if (any(duplicated(data[, c("PID", "DAY_IN_STUDY")]))) {
    stop("There are duplicated PID-DAY_IN_STUDY rows.")
  }

  day_difference <- ave(
    data$DAY_IN_STUDY,
    data$PID,
    FUN = function(x) c(NA_real_, diff(x))
  )

  if (any(day_difference[!is.na(day_difference)] != 1)) {
    stop(
      "The model assumes a complete one-day schedule within participant. ",
      "At least one adjacent DAY_IN_STUDY difference is not one."
    )
  }

  if (any(is.na(data$PHASE))) {
    stop("PHASE is missing for at least one scheduled row.")
  }

  library(dynr)

  observed <- c("PE10", "NE10", "DAILYMED_INF", "DAILYINT")
  k <- length(observed)

  z_names <- paste0("z_", observed)
  set_point_deviation_names <- paste0("u_", observed)
  latent <- c(z_names, set_point_deviation_names)
  p <- length(latent)
  z_index <- seq_len(k)
  set_point_index <- k + seq_len(k)

  grand_means <- setNames(rep(0, k), observed)

  if (center_observed) {
    grand_means <- vapply(
      data[, observed, drop = FALSE],
      mean,
      numeric(1),
      na.rm = TRUE
    )
    data[, observed] <- sweep(
      data[, observed, drop = FALSE],
      2,
      grand_means,
      "-"
    )
  }

  ## -------------------------------------------------------------------------
  ## Slow-model covariates
  ## -------------------------------------------------------------------------
  exo_names <- character(0)

  if (slow_model == "phase") {
    exo_names <- c("PHASE_INTERVENTION", "PHASE_POST")
  }

  dynr_data_args <- list(
    dataframe = data,
    id = "PID",
    time = "DAY_IN_STUDY",
    observed = observed
  )

  if (length(exo_names) > 0L) {
    dynr_data_args$covariates <- exo_names
  }

  dynr_data <- do.call(dynr.data, dynr_data_args)

  ## -------------------------------------------------------------------------
  ## Starts for kappa, phase effects, and between-person set-point covariance
  ## -------------------------------------------------------------------------
  phase_means <- matrix(
    NA_real_,
    nrow = k,
    ncol = 3L,
    dimnames = list(observed, c("initial", "intervention", "post"))
  )

  for (j in seq_len(k)) {
    for (phase_name in colnames(phase_means)) {
      value <- mean(
        data[[observed[j]]][data$PHASE == phase_name],
        na.rm = TRUE
      )
      phase_means[j, phase_name] <- if (is.finite(value)) value else NA_real_
    }
  }

  kappa_start <- setNames(phase_means[, "initial"], observed)
  overall_means <- vapply(
    data[, observed, drop = FALSE],
    mean,
    numeric(1),
    na.rm = TRUE
  )
  kappa_start[!is.finite(kappa_start)] <-
    overall_means[!is.finite(kappa_start)]

  delta_intervention_start <-
    phase_means[, "intervention"] - phase_means[, "initial"]
  delta_post_start <- phase_means[, "post"] - phase_means[, "initial"]
  delta_intervention_start[!is.finite(delta_intervention_start)] <- 0
  delta_post_start[!is.finite(delta_post_start)] <- 0

  pid_levels <- unique(data$PID)
  pid_character <- as.character(data$PID)

  participant_initial_means <- matrix(
    NA_real_,
    nrow = length(pid_levels),
    ncol = k,
    dimnames = list(as.character(pid_levels), observed)
  )

  participant_wide_means <- participant_initial_means

  for (j in seq_len(k)) {
    y <- data[[observed[j]]]

    initial_by_pid <- tapply(
      y[data$PHASE == "initial"],
      pid_character[data$PHASE == "initial"],
      mean,
      na.rm = TRUE
    )

    wide_by_pid <- tapply(y, pid_character, mean, na.rm = TRUE)

    initial_values <- unname(initial_by_pid[as.character(pid_levels)])
    wide_values <- unname(wide_by_pid[as.character(pid_levels)])

    initial_values[!is.finite(initial_values)] <-
      wide_values[!is.finite(initial_values)]
    initial_values[!is.finite(initial_values)] <- kappa_start[j]
    wide_values[!is.finite(wide_values)] <- kappa_start[j]

    participant_initial_means[, j] <- initial_values
    participant_wide_means[, j] <- wide_values
  }

  random_intercept_cov_start <- cov(
    participant_initial_means,
    use = "pairwise.complete.obs"
  )

  random_intercept_cov_start <- set_point_make_positive_definite(
    random_intercept_cov_start,
    ridge = random_intercept_ridge
  )

  ## -------------------------------------------------------------------------
  ## Initial condition: z_1 approximately zero; u random and time invariant
  ## -------------------------------------------------------------------------
  values.inistate <- rep(0, p)
  params.inistate <- rep("fixed", p)

  values.inicov <- matrix(0, nrow = p, ncol = p)
  values.inicov[z_index, z_index] <-
    diag(initial_deviation_variance, nrow = k)
  values.inicov[set_point_index, set_point_index] <-
    random_intercept_cov_start

  params.inicov <- matrix("fixed", nrow = p, ncol = p)
  random_intercept_cov_names <- matrix(
    "fixed",
    nrow = k,
    ncol = k,
    dimnames = list(observed, observed)
  )

  for (row in seq_len(k)) {
    for (column in seq_len(row)) {
      parameter_name <- paste0("tau_kappa_", row, "_", column)
      random_intercept_cov_names[row, column] <- parameter_name
      random_intercept_cov_names[column, row] <- parameter_name
      params.inicov[set_point_index[row], set_point_index[column]] <-
        parameter_name
      params.inicov[set_point_index[column], set_point_index[row]] <-
        parameter_name
    }
  }

  dynr_initial <- prep.initial(
    values.inistate = values.inistate,
    params.inistate = params.inistate,
    values.inicov = values.inicov,
    params.inicov = params.inicov
  )

  ## -------------------------------------------------------------------------
  ## Measurement model: y = kappa + z + u + slow covariates + e
  ## -------------------------------------------------------------------------
  values.load <- matrix(0, nrow = k, ncol = p)
  values.load[, z_index] <- diag(k)
  values.load[, set_point_index] <- diag(k)
  params.load <- matrix("fixed", nrow = k, ncol = p)

  kappa_names <- paste0("kappa_", seq_len(k))
  values.int <- matrix(
    unname(kappa_start),
    nrow = k,
    ncol = 1,
    dimnames = list(observed, "intercept")
  )
  params.int <- matrix(
    kappa_names,
    nrow = k,
    ncol = 1,
    dimnames = list(observed, "intercept")
  )

  exo_parameter_names <- character(0)
  values.exo <- NULL
  params.exo <- NULL

  if (slow_model == "phase") {
    values.exo <- cbind(
      intervention = unname(delta_intervention_start),
      post = unname(delta_post_start)
    )
    params.exo <- matrix("fixed", nrow = k, ncol = 2L)

    delta_intervention_names <- paste0("delta_", seq_len(k), "_I")
    delta_post_names <- paste0("delta_", seq_len(k), "_P")
    params.exo[, 1] <- delta_intervention_names
    params.exo[, 2] <- delta_post_names
    rownames(values.exo) <- rownames(params.exo) <- observed
    colnames(values.exo) <- colnames(params.exo) <- exo_names
    exo_parameter_names <- c(delta_intervention_names, delta_post_names)
  }

  measurement_args <- list(
    values.load = values.load,
    params.load = params.load,
    values.int = values.int,
    params.int = params.int,
    obs.names = observed,
    state.names = latent
  )

  if (length(exo_names) > 0L) {
    measurement_args$values.exo <- values.exo
    measurement_args$params.exo <- params.exo
    measurement_args$exo.names <- exo_names
  }

  dynr_measurement <- do.call(prep.measurement, measurement_args)

  ## -------------------------------------------------------------------------
  ## Fast dynamics: z_t = B z_t-1 + epsilon_t; u_t = u_t-1
  ## -------------------------------------------------------------------------
  all_beta <- unlist(
    lapply(seq_len(k), function(row) paste0("beta_", row, "_", seq_len(k))),
    use.names = FALSE
  )
  diagonal_beta <- paste0("beta_", seq_len(k), "_", seq_len(k))
  cross_beta <- setdiff(all_beta, diagonal_beta)

  z_formula <- lapply(
    seq_len(k),
    function(row) {
      terms <- vapply(
        seq_len(k),
        function(column) {
          paste0("beta_", row, "_", column, " * ", z_names[column])
        },
        character(1)
      )
      as.formula(paste0(z_names[row], " ~ ", paste(terms, collapse = " + ")))
    }
  )

  set_point_state_formula <- lapply(
    set_point_deviation_names,
    function(x) as.formula(paste0(x, " ~ ", x))
  )

  beta_start <- setNames(rep(beta_cr_start, length(all_beta)), all_beta)
  beta_start[diagonal_beta] <- beta_ar_start

  dynr_dynamics <- prep.formulaDynamics(
    formula = c(z_formula, set_point_state_formula),
    startval = beta_start,
    isContinuousTime = FALSE
  )

  ## -------------------------------------------------------------------------
  ## Noise: full innovation covariance for z; exactly zero process noise for u
  ## -------------------------------------------------------------------------
  values.latent <- matrix(0, nrow = p, ncol = p)
  diag(values.latent)[z_index] <- process_var_start
  params.latent <- matrix("fixed", nrow = p, ncol = p)

  fast_cov_names <- matrix(
    "fixed",
    nrow = k,
    ncol = k,
    dimnames = list(observed, observed)
  )

  for (row in seq_len(k)) {
    for (column in seq_len(row)) {
      parameter_name <- paste0("psi_", row, "_", column)
      fast_cov_names[row, column] <- parameter_name
      fast_cov_names[column, row] <- parameter_name
      params.latent[z_index[row], z_index[column]] <- parameter_name
      params.latent[z_index[column], z_index[row]] <- parameter_name
    }
  }

  values.observed <- diag(measurement_error_variance, nrow = k)
  params.observed <- matrix("fixed", nrow = k, ncol = k)

  dynr_noise <- prep.noise(
    values.latent = values.latent,
    params.latent = params.latent,
    values.observed = values.observed,
    params.observed = params.observed
  )

  compiled_stem <- paste0("fit-manuscript-aligned-", slow_model, "-var-4")
  compiled_files <- paste0(compiled_stem, c(".c", ".s", ".so", ".o"))

  dynr_model <- dynr.model(
    data = dynr_data,
    initial = dynr_initial,
    measurement = dynr_measurement,
    dynamics = dynr_dynamics,
    noise = dynr_noise,
    outfile = compiled_files[1]
  )

  lb <- ub <- rep(NA_real_, length(dynr_model$param.names))
  names(lb) <- names(ub) <- dynr_model$param.names

  ar_lower_bound <- -1.50
  ar_upper_bound <- 1.50
  bounded_diagonal_beta <- intersect(diagonal_beta, names(lb))
  lb[bounded_diagonal_beta] <- ar_lower_bound
  ub[bounded_diagonal_beta] <- ar_upper_bound

  variance_parameters <- intersect(
    c(diag(fast_cov_names), diag(random_intercept_cov_names)),
    names(lb)
  )
  lb[variance_parameters] <- -10

  dynr_model@lb <- lb
  dynr_model@ub <- ub
  dynr_model@options$maxeval <- maxeval

  on.exit(unlink(compiled_files), add = TRUE)

  multistart <- set_point_run_multistart(
    dynr_model = dynr_model,
    n_starts = n_starts,
    start_seed = start_seed,
    start_jitter = start_jitter,
    replication_tolerance = replication_tolerance,
    verbose = verbose,
    debug_flag = debug_flag
  )

  optimized_nll <- multistart$best_neg_log_likelihood
  optimization_fit <- multistart$best_fit
  dynr_model@xstart <- multistart$best_internal_start

  if (hessian_flag) {
    fit <- dynr.cook(
      dynr_model,
      optimization_flag = FALSE,
      hessian_flag = TRUE,
      verbose = verbose,
      debug_flag = debug_flag
    )
  } else {
    fit <- optimization_fit
  }

  final_nll <- set_point_get_neg_log_likelihood(fit)

  if (
    !is.finite(final_nll) ||
      abs(final_nll - optimized_nll) > final_likelihood_tolerance
  ) {
    stop(
      "The final Hessian evaluation did not reproduce the optimized negative ",
      "log likelihood within tolerance. Optimized NLL = ", optimized_nll,
      "; final NLL = ", final_nll,
      "; tolerance = ", final_likelihood_tolerance, "."
    )
  }

  coef_fit <- coef(fit)

  parameter_diagnostics <- set_point_parameter_diagnostics(
    fit = fit,
    estimates = coef_fit,
    lower_bounds = lb,
    upper_bounds = ub,
    parameter_names = dynr_model$param.names
  )

  required_parameter_names <- c(all_beta, kappa_names, exo_parameter_names)
  missing_parameters <- setdiff(required_parameter_names, names(coef_fit))
  if (length(missing_parameters) > 0L) {
    stop("Could not find fitted parameters: ", paste(missing_parameters, collapse = ", "))
  }

  B_hat <- matrix(
    coef_fit[all_beta],
    nrow = k,
    ncol = k,
    byrow = TRUE,
    dimnames = list(outcome = observed, predictor = observed)
  )

  kappa_hat <- setNames(unname(coef_fit[kappa_names]), observed)
  centering_shift <- if (center_observed) grand_means else setNames(rep(0, k), observed)
  kappa_original_scale <- kappa_hat + centering_shift

  eigen_B <- eigen(B_hat, only.values = TRUE)$values
  spectral_radius_B <- max(Mod(eigen_B))
  stable_B <- spectral_radius_B < 1

  fast_innovation_cov_hat <- set_point_reconstruct_covariance(
    fast_cov_names,
    coef_fit
  )
  random_intercept_cov_hat <- set_point_reconstruct_covariance(
    random_intercept_cov_names,
    coef_fit
  )
  random_intercept_cor_hat <- stats::cov2cor(random_intercept_cov_hat)

  number_free_parameters <- length(coef_fit)
  expected_number_free_parameters <- switch(slow_model,
    static = 40L,
    phase = 48L
  )

  if (number_free_parameters != expected_number_free_parameters) {
    stop(
      "Unexpected number of free parameters for ", slow_model,
      " model: found ", number_free_parameters,
      "; expected ", expected_number_free_parameters, "."
    )
  }

  aic <- 2 * final_nll + 2 * number_free_parameters

  phase_results <- NULL

  if (slow_model == "phase") {
    delta_I_hat <- setNames(
      unname(coef_fit[delta_intervention_names]),
      observed
    )
    delta_P_hat <- setNames(
      unname(coef_fit[delta_post_names]),
      observed
    )

    phase_rows <- vector("list", k * 6L)
    idx <- 0L
    V <- parameter_diagnostics$vcov

    for (j in seq_len(k)) {
      definitions <- list(
        initial = setNames(1, kappa_names[j]),
        intervention = setNames(c(1, 1), c(kappa_names[j], delta_intervention_names[j])),
        post = setNames(c(1, 1), c(kappa_names[j], delta_post_names[j])),
        intervention_minus_initial = setNames(1, delta_intervention_names[j]),
        post_minus_initial = setNames(1, delta_post_names[j]),
        post_minus_intervention = setNames(
          c(1, -1),
          c(delta_post_names[j], delta_intervention_names[j])
        )
      )

      for (contrast_name in names(definitions)) {
        idx <- idx + 1L
        value <- set_point_linear_combination(
          estimates = coef_fit,
          vcov_matrix = V,
          weights = definitions[[contrast_name]]
        )

        if (contrast_name %in% c("initial", "intervention", "post")) {
          value[c("estimate", "lower", "upper")] <-
            value[c("estimate", "lower", "upper")] + centering_shift[j]
        }

        phase_rows[[idx]] <- data.frame(
          variable = observed[j],
          quantity = contrast_name,
          estimate = value["estimate"],
          standard_error = value["standard_error"],
          lower_95 = value["lower"],
          upper_95 = value["upper"],
          stringsAsFactors = FALSE
        )
      }
    }

    phase_set_point_table <- do.call(rbind, phase_rows)
    rownames(phase_set_point_table) <- NULL

    joint_wald_rows <- lapply(
      seq_len(k),
      function(j) {
        names_j <- c(delta_intervention_names[j], delta_post_names[j])
        estimate_j <- coef_fit[names_j]
        statistic <- NA_real_

        if (
          !is.null(V) &&
            all(names_j %in% rownames(V))
        ) {
          V_j <- V[names_j, names_j, drop = FALSE]
          statistic <- tryCatch(
            as.numeric(t(estimate_j) %*% solve(V_j, estimate_j)),
            error = function(e) NA_real_
          )
        }
        data.frame(
          variable = observed[j],
          chi_square = statistic,
          df = 2L,
          p_value = if (is.finite(statistic)) {
            stats::pchisq(statistic, df = 2, lower.tail = FALSE)
          } else {
            NA_real_
          },
          stringsAsFactors = FALSE
        )
      }
    )

    phase_results <- list(
      delta_intervention_hat = delta_I_hat,
      delta_post_hat = delta_P_hat,
      phase_set_point_table = phase_set_point_table,
      joint_phase_wald = do.call(rbind, joint_wald_rows)
    )
  }

  set_point_equation <- switch(slow_model,
    static = "mu_i,t = kappa + u_i",
    phase = paste(
      "mu_i,t = kappa + u_i + delta_I * PHASE_INTERVENTION_i,t +",
      "delta_P * PHASE_POST_i,t"
    )
  )

  results <- list(
    model = paste0(slow_model, "_set_points_var_4_manuscript_aligned"),
    slow_model = slow_model,
    analysis_version = "manuscript_aligned_z_state_v1",
    state_parameterization = "deviation_state_z_plus_constant_person_set_point_u",
    set_point_equation = set_point_equation,
    deviation_equation = "z_i,t = B z_i,t-1 + epsilon_i,t",
    equivalent_true_score_equation =
      "eta_i,t = mu_i,t + B [eta_i,t-1 - mu_i,t-1] + epsilon_i,t",
    measurement_equation = "y_i,t = mu_i,t + z_i,t + e_i,t",
    initial_condition_equation = paste0(
      "E(z_i,1)=0; Var(z_i,1)=", initial_deviation_variance,
      " I; E(u_i)=0; Var(u_i)=Sigma_u"
    ),
    initial_deviation_variance = initial_deviation_variance,
    measurement_error_variance = measurement_error_variance,
    no_set_point_process_noise = TRUE,
    optimization_strategy = "multistart_internal_xstart_then_hessian",
    n_starts = multistart$n_starts,
    start_seed = multistart$start_seed,
    start_jitter = multistart$start_jitter,
    multistart_jitter_scale = multistart$jitter_scale,
    replication_tolerance = multistart$replication_tolerance,
    start_table = multistart$start_table,
    replicated_optimum_count = multistart$replicated_optimum_count,
    optimum_replicated = multistart$optimum_replicated,
    optimized_neg_log_likelihood = optimized_nll,
    final_neg_log_likelihood = final_nll,
    final_likelihood_tolerance = final_likelihood_tolerance,
    number_free_parameters = number_free_parameters,
    expected_number_free_parameters = expected_number_free_parameters,
    AIC = aic,
    parameter_diagnostics = parameter_diagnostics,
    hessian_positive_definite = parameter_diagnostics$hessian_positive_definite,
    hessian_minimum_eigenvalue = parameter_diagnostics$hessian_minimum_eigenvalue,
    hessian_condition_number = parameter_diagnostics$hessian_condition_number,
    hessian_source = parameter_diagnostics$hessian_source,
    number_invalid_standard_errors = parameter_diagnostics$number_invalid_standard_errors,
    invalid_standard_error_names = parameter_diagnostics$invalid_standard_error_names,
    number_parameters_at_bounds = parameter_diagnostics$number_parameters_at_bounds,
    parameters_at_bounds = parameter_diagnostics$parameters_at_bounds,
    fit = fit,
    optimization_fit = optimization_fit,
    dynr_model = dynr_model,
    data = data,
    observed = observed,
    latent = latent,
    z_names = z_names,
    set_point_deviation_names = set_point_deviation_names,
    values_inistate = values.inistate,
    params.inistate = params.inistate,
    values.inicov = values.inicov,
    params.inicov = params.inicov,
    values_latent = values.latent,
    params.latent = params.latent,
    values_observed = values.observed,
    params.observed = params.observed,
    beta_ar_start = beta_ar_start,
    beta_cr_start = beta_cr_start,
    process_var_start = process_var_start,
    ar_lower_bound = ar_lower_bound,
    ar_upper_bound = ar_upper_bound,
    center_observed = center_observed,
    grand_means = grand_means,
    phase_means_start = phase_means,
    participant_initial_means = participant_initial_means,
    participant_wide_means = participant_wide_means,
    random_intercept_cov_start = random_intercept_cov_start,
    all_beta = all_beta,
    diagonal_beta = diagonal_beta,
    cross_beta = cross_beta,
    kappa_names = kappa_names,
    exo_names = exo_names,
    exo_parameter_names = exo_parameter_names,
    dynamics_formula = c(z_formula, set_point_state_formula),
    fast_cov_names = fast_cov_names,
    random_intercept_cov_names = random_intercept_cov_names,
    B_hat = B_hat,
    kappa_hat = kappa_hat,
    kappa_original_scale = kappa_original_scale,
    eigen_B = eigen_B,
    spectral_radius_B = spectral_radius_B,
    stable_B = stable_B,
    fast_innovation_cov_hat = fast_innovation_cov_hat,
    random_intercept_cov_hat = random_intercept_cov_hat,
    random_intercept_cor_hat = random_intercept_cor_hat,
    phase_results = phase_results
  )

  set_point_save_results(results = results, tag = tag, root = root)
  invisible(results)
}

## ---------------------------------------------------------------------------
## Convenience wrappers
## ---------------------------------------------------------------------------

data_analysis_static_set_points_var_4 <- function(...) {
  data_analysis_set_points_var_4(slow_model = "static", ...)
}

data_analysis_phase_specific_set_points_var_4 <- function(...) {
  data_analysis_set_points_var_4(slow_model = "phase", ...)
}
