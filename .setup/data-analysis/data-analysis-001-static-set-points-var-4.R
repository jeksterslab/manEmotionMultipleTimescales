## ---------------------------------------------------------------------------
## Standalone analysis script
##
## This file contains every function it requires. It does not source any other
## analysis script. Run it from the project root so rprojroot can locate
## .setup/data-raw/daily.Rds and write derived files to .setup/data-raw/.
## ---------------------------------------------------------------------------

## Embedded preprocessing function

data_analysis_daily <- function(overwrite = FALSE,
                                support_min_fraction = 0.20) {
  root <- rprojroot::is_rstudio_project

  raw_data <- root$find_file(
    ".setup",
    "data-raw",
    "daily.Rds"
  )

  if (!file.exists(raw_data)) {
    message(
      "Raw data file does not exist: ",
      raw_data
    )
    return(invisible(NULL))
  }

  set.seed(42)

  output <- root$find_file(
    ".setup",
    "data-raw",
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
        !identical(cached_version, "smooth_set_points_supported_range_v2") ||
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

  ## Convert NaN values to NA.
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
    "PE10",
    "NE10",
    "PE10_7DAY_BASE",
    "PE10_FULL_BASE",
    "DAILYDES_AMUSE",
    "DAILYDES_ANGRY",
    "DAILYDES_ASHM",
    "DAILYDES_AWE",
    "DAILYDES_SCORN",
    "DAILYDES_DISG",
    "DAILYDES_EMB",
    "DAILYDES_GRATE",
    "DAILYDES_GUILT",
    "DAILYDES_HATE",
    "DAILYDES_HOPE",
    "DAILYDES_INSP",
    "DAILYDES_INTER",
    "DAILYDES_GLAD",
    "DAILYDES_LOVE",
    "DAILYDES_PROUD",
    "DAILYDES_SAD",
    "DAILYDES_SCARE",
    "DAILYDES_SERE",
    "DAILYDES_STRE",
    "DAILYDIET_FRUIT",
    "DAILYDIET_VEG",
    "DAILYDIET_POS",
    "DAILYDIET_NEG",
    "DAILYPA_VIG",
    "DAILYPA_VIGTIME",
    "DAILYPA_VIGPOS",
    "DAILYPA_VIGNEG",
    "DAILYPA_MOD",
    "DAILYPA_MODTIME",
    "DAILYPA_MODPOS",
    "DAILYPA_MODNEG",
    "DAILYPA_STR",
    "DAILYPA_STRPOS",
    "DAILYPA_STRNEG",
    "DAILYTOB",
    "DAILYTOB_TIME",
    "DAILYTOB_POS",
    "DAILYTOB_NEG",
    "DAILYALC",
    "DAILYALC_NUM",
    "DAILYALC_POS",
    "DAILYALC_NEG",
    "DAILYMED",
    "DAILYMED_TIME",
    "DAILYMED_POS",
    "DAILYMED_NEG",
    "DAILYMED_INF",
    "DAILYSPI_1",
    "DAILYSPI_2",
    "DAILYSPI_3",
    "DAILYSPI_4",
    "DAILYINT"
  )

  missing_daily_columns <- setdiff(daily_columns, names(data))

  if (length(missing_daily_columns) > 0L) {
    stop(
      "The raw data are missing expected daily columns: ",
      paste(missing_daily_columns, collapse = ", ")
    )
  }

  data[data$BIWEEKLY == 1, daily_columns] <- NA

  ## Recover each participant's active intervention window.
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

  ## Day zero is the first day of the participant-specific intervention window.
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

  ## ---------------------------------------------------------------------------
  ## Empirical support for intervention-relative time
  ## ---------------------------------------------------------------------------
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

  ## Select the contiguous threshold-satisfying run containing day zero.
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
    "smooth_set_points_supported_range_v2"
  attr(data, "analysis_variables") <- analysis_variables
  attr(data, "support_min_fraction") <- support_min_fraction
  attr(data, "relative_day_support_table") <- support_table
  attr(data, "supported_relative_day_range") <- supported_range
  attr(data, "number_eligible_participants") <-
    total_eligible_participants

  saveRDS(
    object = data,
    file = output,
    compress = "xz"
  )

  invisible(data)
}

## Embedded shared fitting and diagnostic functions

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

  ## Remove any floating-point asymmetry introduced by reconstruction.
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
        return(answer)
      }
    }
  }

  if (
    !is.null(vcov_matrix) &&
      nrow(vcov_matrix) == ncol(vcov_matrix) &&
      all(is.finite(vcov_matrix))
  ) {
    answer <- tryCatch(
      solve(vcov_matrix),
      error = function(e) NULL
    )

    if (!is.null(answer)) {
      return(answer)
    }
  }

  NULL
}

set_point_parameter_diagnostics <- function(fit,
                                            estimates,
                                            lower_bounds = NULL,
                                            upper_bounds = NULL,
                                            bound_tolerance = 1e-5,
                                            eigen_tolerance = 1e-8) {
  vcov_matrix <- set_point_extract_vcov(fit)
  hessian <- set_point_extract_hessian(fit, vcov_matrix)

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
    standard_errors[common] <- sqrt(variance_values)
  }

  invalid_standard_error <-
    !is.finite(standard_errors) | standard_errors < 0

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

  at_lower_bound <- setNames(
    rep(FALSE, length(estimates)),
    names(estimates)
  )
  at_upper_bound <- at_lower_bound

  if (!is.null(lower_bounds)) {
    common <- intersect(names(estimates), names(lower_bounds))
    finite_lower <- is.finite(lower_bounds[common])
    at_lower_bound[common[finite_lower]] <-
      estimates[common[finite_lower]] <=
        lower_bounds[common[finite_lower]] + bound_tolerance
  }

  if (!is.null(upper_bounds)) {
    common <- intersect(names(estimates), names(upper_bounds))
    finite_upper <- is.finite(upper_bounds[common])
    at_upper_bound[common[finite_upper]] <-
      estimates[common[finite_upper]] >=
        upper_bounds[common[finite_upper]] - bound_tolerance
  }

  list(
    vcov = vcov_matrix,
    hessian = hessian,
    standard_errors = standard_errors,
    invalid_standard_error = invalid_standard_error,
    invalid_standard_error_names =
      names(standard_errors)[invalid_standard_error],
    number_invalid_standard_errors = sum(invalid_standard_error),
    hessian_eigenvalues = hessian_eigenvalues,
    hessian_minimum_eigenvalue = if (
      length(hessian_eigenvalues) > 0L
    ) {
      min(hessian_eigenvalues)
    } else {
      NA_real_
    },
    hessian_positive_definite = hessian_positive_definite,
    hessian_condition_number = hessian_condition_number,
    at_lower_bound = at_lower_bound,
    at_upper_bound = at_upper_bound,
    parameters_at_bounds = names(estimates)[
      at_lower_bound | at_upper_bound
    ],
    number_parameters_at_bounds = sum(
      at_lower_bound | at_upper_bound
    )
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

  ## dynr stores model starts on an unconstrained internal scale in xstart.
  ## In particular, freely estimated covariance matrices are represented by
  ## LDL parameters on this scale. Jittering coef(dynr_model), which returns
  ## covariance entries on the reported scale, can destroy positive
  ## definiteness before the next optimization even begins.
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
    converged = FALSE,
    neg_log_likelihood = NA_real_,
    error = NA_character_,
    stringsAsFactors = FALSE
  )

  best_nll <- Inf
  best_fit <- NULL
  best_coef <- NULL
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

    ## Assign directly on dynr's internal optimization scale. Using coef<-
    ## here would apply reverseldl() to the jittered reported covariance
    ## entries and can fail with a non-positive-definite matrix.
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
      start_table$error[start_index] <-
        conditionMessage(optimization_fit)
      next
    }

    current_nll <- set_point_get_neg_log_likelihood(optimization_fit)
    start_table$neg_log_likelihood[start_index] <- current_nll
    start_table$converged[start_index] <- is.finite(current_nll)

    if (is.finite(current_nll) && current_nll < best_nll) {
      best_nll <- current_nll
      best_fit <- optimization_fit
      best_coef <- coef(optimization_fit)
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
      abs(start_table$neg_log_likelihood - best_nll) <=
        replication_tolerance

  start_table$replicates_best <- replicated

  list(
    best_fit = best_fit,
    best_coef = best_coef,
    best_internal_start = best_internal_start,
    best_neg_log_likelihood = best_nll,
    start_table = start_table,
    replicated_optimum_count = sum(replicated),
    optimum_replicated = if (n_starts > 1L) {
      sum(replicated) >= 2L
    } else {
      NA
    },
    n_starts = n_starts,
    start_seed = start_seed,
    start_jitter = start_jitter,
    jitter_scale = "dynr_internal_xstart_ldl",
    replication_tolerance = replication_tolerance
  )
}

## Static set-point analysis

data_analysis_static_set_points_var_4 <- function(overwrite = FALSE,
                                                  init_set_point_var = 0.20,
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
                                                  debug_flag = TRUE) {
  root <- rprojroot::is_rstudio_project

  raw_data <- root$find_file(
    ".setup",
    "data-raw",
    "daily.Rds"
  )

  if (!file.exists(raw_data)) {
    message(
      "Raw data file does not exist: ",
      raw_data
    )
    return(invisible(NULL))
  }

  set.seed(start_seed)

  output <- root$find_file(
    ".setup",
    "data-raw",
    "emotion-static-set-points-var-4-diagnostics.Rds"
  )

  emotion_daily <- root$find_file(
    ".setup",
    "data-raw",
    "emotion-data.Rds"
  )

  if (!file.exists(emotion_daily)) {
    data_analysis_daily(overwrite = TRUE)
  }

  if (!file.exists(emotion_daily)) {
    stop("Processed data file not found: ", emotion_daily)
  }

  write <- !file.exists(output) || overwrite

  if (!write) {
    cached_results <- readRDS(output)

    if (
      identical(cached_results$model, "static_set_points_var_4") &&
        identical(cached_results$analysis_version, "multistart_diagnostics_v3") &&
        identical(
          cached_results$set_point_parameterization,
          "participant_constant_latent_states"
        ) &&
        identical(cached_results$n_starts, as.integer(n_starts)) &&
        identical(cached_results$start_seed, as.integer(start_seed)) &&
        isTRUE(all.equal(cached_results$start_jitter, start_jitter)) &&
        identical(
          cached_results$optimization_strategy,
          "multistart_internal_xstart_then_hessian"
        )
    ) {
      return(invisible(cached_results))
    }
  }

  cat("\ndata_analysis_static_set_points_var_4\n")

  Sys.setenv(
    OMP_NUM_THREADS = "1",
    MKL_NUM_THREADS = "1",
    OPENBLAS_NUM_THREADS = "1"
  )

  data <- readRDS(emotion_daily)

  required_vars <- c(
    "PID",
    "DAY_IN_STUDY",
    "PE10",
    "NE10",
    "DAILYMED_INF",
    "DAILYINT"
  )

  missing_vars <- setdiff(required_vars, names(data))

  if (length(missing_vars) > 0) {
    stop(
      "Missing required variables: ",
      paste(missing_vars, collapse = ", ")
    )
  }

  data <- data[
    order(data$PID, data$DAY_IN_STUDY), ,
    drop = FALSE
  ]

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
      "The static-set-point script assumes a complete one-day schedule within ",
      "participant. At least one adjacent DAY_IN_STUDY difference is not one."
    )
  }

  library(dynr)

  observed <- c(
    "PE10",
    "NE10",
    "DAILYMED_INF",
    "DAILYINT"
  )

  eta_names <- paste0("eta_", observed)
  set_point_deviation_names <- paste0("u_", observed)
  latent <- c(eta_names, set_point_deviation_names)

  k <- length(observed)
  p <- length(latent)
  eta_index <- seq_len(k)
  set_point_index <- k + seq_len(k)

  ## ---------------------------------------------------------------------------
  ## Optional grand-mean centering
  ## ---------------------------------------------------------------------------
  grand_means <- setNames(rep(NA_real_, k), observed)

  if (center_observed) {
    grand_means <- vapply(
      data[, observed, drop = FALSE],
      FUN = mean,
      FUN.VALUE = numeric(1),
      na.rm = TRUE
    )

    if (any(!is.finite(grand_means))) {
      stop(
        "At least one observed variable has no finite mean and cannot be centered."
      )
    }

    data[, observed] <- sweep(
      data[, observed, drop = FALSE],
      MARGIN = 2,
      STATS = grand_means,
      FUN = "-"
    )
  }

  dynr_data <- dynr.data(
    dataframe = data,
    id = "PID",
    time = "DAY_IN_STUDY",
    observed = observed
  )

  init <- dynTools::GetObservedInitial(
    data = data,
    id = "PID",
    time = "DAY_IN_STUDY",
    observed = observed,
    ridge = 1e-6
  )

  ## ---------------------------------------------------------------------------
  ## Starting values for population set points and between-person covariance
  ## ---------------------------------------------------------------------------
  pid_levels <- unique(data$PID)
  pid_character <- as.character(data$PID)

  participant_means <- matrix(
    NA_real_,
    nrow = length(pid_levels),
    ncol = k,
    dimnames = list(
      PID = as.character(pid_levels),
      variable = observed
    )
  )

  kappa_start <- setNames(rep(NA_real_, k), observed)

  for (j in seq_len(k)) {
    y <- data[[observed[j]]]
    kappa_start[j] <- mean(y, na.rm = TRUE)

    if (!is.finite(kappa_start[j])) {
      stop("No finite values are available for ", observed[j], ".")
    }

    by_pid <- tapply(y, pid_character, mean, na.rm = TRUE)
    values <- unname(by_pid[as.character(pid_levels)])
    values[!is.finite(values)] <- kappa_start[j]
    participant_means[, j] <- values
  }

  random_intercept_cov_start <- cov(
    participant_means,
    use = "pairwise.complete.obs"
  )

  if (any(!is.finite(random_intercept_cov_start))) {
    random_intercept_cov_start <- diag(
      init_set_point_var,
      nrow = k,
      ncol = k
    )
  }

  random_intercept_cov_start <- set_point_make_positive_definite(
    random_intercept_cov_start,
    ridge = random_intercept_ridge
  )

  ## ---------------------------------------------------------------------------
  ## Initial state
  ##
  ## u_j is a participant-specific, time-invariant deviation from the population
  ## set point kappa_j. Its initial covariance is the between-person set-point
  ## covariance. Because u_j,t = u_j,t-1 and its process noise is fixed to zero,
  ## it cannot absorb day-to-day fluctuations.
  ## ---------------------------------------------------------------------------
  values.inistate <- c(
    unname(init$mean[observed]),
    rep(0, k)
  )

  params.inistate <- rep("fixed", p)

  ## dynr requires the initial covariance matrix to be symmetric. The
  ## covariance returned by GetObservedInitial() can contain tiny numerical
  ## asymmetries, so explicitly reorder, symmetrize, and regularize it.
  eta_initial_cov <- as.matrix(init$cov)

  if (
    !is.null(rownames(eta_initial_cov)) &&
      !is.null(colnames(eta_initial_cov)) &&
      all(observed %in% rownames(eta_initial_cov)) &&
      all(observed %in% colnames(eta_initial_cov))
  ) {
    eta_initial_cov <- eta_initial_cov[
      observed,
      observed,
      drop = FALSE
    ]
  }

  if (!identical(dim(eta_initial_cov), c(k, k))) {
    stop(
      "The observed initial covariance has dimensions ",
      paste(dim(eta_initial_cov), collapse = " x "),
      "; expected ",
      k,
      " x ",
      k,
      "."
    )
  }

  if (any(!is.finite(eta_initial_cov))) {
    stop("The observed initial covariance contains non-finite values.")
  }

  eta_initial_cov <- set_point_make_positive_definite(
    eta_initial_cov,
    ridge = 1e-6
  )

  values.inicov <- matrix(0, nrow = p, ncol = p)
  values.inicov[eta_index, eta_index] <- eta_initial_cov
  values.inicov[set_point_index, set_point_index] <-
    random_intercept_cov_start

  ## Guarantee symmetry for the complete block matrix before prep.initial().
  values.inicov <- (values.inicov + t(values.inicov)) / 2

  if (!isTRUE(isSymmetric(values.inicov))) {
    stop(
      "Internal error: values.inicov remains asymmetric; maximum difference = ",
      max(abs(values.inicov - t(values.inicov)))
    )
  }

  params.inicov <- matrix("fixed", nrow = p, ncol = p)

  random_intercept_cov_names <- matrix(
    "fixed",
    nrow = k,
    ncol = k
  )

  for (row in seq_len(k)) {
    for (column in seq_len(row)) {
      parameter_name <- paste0(
        "tau_kappa_",
        row,
        "_",
        column
      )

      random_intercept_cov_names[row, column] <- parameter_name
      random_intercept_cov_names[column, row] <- parameter_name
      params.inicov[
        set_point_index[row],
        set_point_index[column]
      ] <- parameter_name
      params.inicov[
        set_point_index[column],
        set_point_index[row]
      ] <- parameter_name
    }
  }

  dynr_initial <- prep.initial(
    values.inistate = values.inistate,
    params.inistate = params.inistate,
    values.inicov = values.inicov,
    params.inicov = params.inicov
  )

  ## ---------------------------------------------------------------------------
  ## Measurement model
  ## ---------------------------------------------------------------------------
  values.load <- matrix(0, nrow = k, ncol = p)
  values.load[, eta_index] <- diag(k)

  params.load <- matrix("fixed", nrow = k, ncol = p)

  dynr_measurement <- prep.measurement(
    values.load = values.load,
    params.load = params.load,
    state.names = latent,
    obs.names = observed
  )

  ## ---------------------------------------------------------------------------
  ## Dynamic model
  ##
  ## mu_ij = kappa_j + u_ij
  ## eta_i,t = mu_i + B (eta_i,t-1 - mu_i) + epsilon_i,t
  ## u_i,t = u_i,t-1
  ## ---------------------------------------------------------------------------
  all_beta <- unlist(
    lapply(
      seq_len(k),
      function(row) {
        paste0("beta_", row, "_", seq_len(k))
      }
    ),
    use.names = FALSE
  )

  diagonal_beta <- paste0(
    "beta_",
    seq_len(k),
    "_",
    seq_len(k)
  )

  cross_beta <- setdiff(all_beta, diagonal_beta)
  kappa_names <- paste0("kappa_", seq_len(k))

  set_point_expression <- paste0(
    "(",
    kappa_names,
    " + ",
    set_point_deviation_names,
    ")"
  )

  eta_formula <- lapply(
    seq_len(k),
    function(row) {
      deviation_terms <- vapply(
        seq_len(k),
        function(column) {
          paste0(
            "beta_",
            row,
            "_",
            column,
            " * (",
            eta_names[column],
            " - ",
            set_point_expression[column],
            ")"
          )
        },
        FUN.VALUE = character(1)
      )

      as.formula(
        paste0(
          eta_names[row],
          " ~ ",
          set_point_expression[row],
          " + ",
          paste(deviation_terms, collapse = " + ")
        )
      )
    }
  )

  set_point_state_formula <- lapply(
    set_point_deviation_names,
    function(x) {
      as.formula(paste0(x, " ~ ", x))
    }
  )

  beta_start <- setNames(
    rep(beta_cr_start, length(all_beta)),
    all_beta
  )
  beta_start[diagonal_beta] <- beta_ar_start

  kappa_start_named <- setNames(
    unname(kappa_start),
    kappa_names
  )

  dynr_dynamics <- prep.formulaDynamics(
    formula = c(
      eta_formula,
      set_point_state_formula
    ),
    startval = c(
      beta_start,
      kappa_start_named
    ),
    isContinuousTime = FALSE
  )

  ## ---------------------------------------------------------------------------
  ## Noise model
  ##
  ## Only the four eta states receive process noise. The constant set-point
  ## deviations have exactly zero process noise.
  ## ---------------------------------------------------------------------------
  values.latent <- matrix(0, nrow = p, ncol = p)
  diag(values.latent)[eta_index] <- process_var_start

  params.latent <- matrix("fixed", nrow = p, ncol = p)

  fast_cov_names <- matrix("fixed", nrow = k, ncol = k)

  for (row in seq_len(k)) {
    for (column in seq_len(row)) {
      parameter_name <- paste0(
        "psi_",
        eta_names[row],
        "_",
        eta_names[column]
      )

      fast_cov_names[row, column] <- parameter_name
      fast_cov_names[column, row] <- parameter_name
      params.latent[eta_index[row], eta_index[column]] <- parameter_name
      params.latent[eta_index[column], eta_index[row]] <- parameter_name
    }
  }

  values.observed <- matrix(0, nrow = k, ncol = k)
  diag(values.observed) <- 1e-4
  params.observed <- matrix("fixed", nrow = k, ncol = k)

  dynr_noise <- prep.noise(
    values.latent = values.latent,
    params.latent = params.latent,
    values.observed = values.observed,
    params.observed = params.observed
  )

  ## ---------------------------------------------------------------------------
  ## Build model and apply bounds
  ## ---------------------------------------------------------------------------
  compiled_files <- c(
    "fit-static-set-points-var-4.c",
    "fit-static-set-points-var-4.s",
    "fit-static-set-points-var-4.so",
    "fit-static-set-points-var-4.o"
  )

  dynr_model <- dynr.model(
    data = dynr_data,
    initial = dynr_initial,
    measurement = dynr_measurement,
    dynamics = dynr_dynamics,
    noise = dynr_noise,
    outfile = compiled_files[1]
  )

  lb <- ub <- rep(NA_real_, length(dynr_model$param.names))
  names(lb) <- dynr_model$param.names
  names(ub) <- dynr_model$param.names

  ar_lower_bound <- -1.50
  ar_upper_bound <- 1.50

  bounded_diagonal_beta <- intersect(diagonal_beta, names(lb))
  lb[bounded_diagonal_beta] <- ar_lower_bound
  ub[bounded_diagonal_beta] <- ar_upper_bound

  variance_parameters <- intersect(
    c(
      diag(fast_cov_names),
      diag(random_intercept_cov_names)
    ),
    names(lb)
  )

  lb[variance_parameters] <- -10

  dynr_model@lb <- lb
  dynr_model@ub <- ub
  dynr_model@options$maxeval <- maxeval

  ## ---------------------------------------------------------------------------
  ## Fit the model from multiple starts and calculate the Hessian once at
  ## the best replicated optimum.
  ## ---------------------------------------------------------------------------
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
      "The final Hessian evaluation did not reproduce the optimized ",
      "negative log likelihood. Optimized NLL = ",
      optimized_nll,
      "; final NLL = ",
      final_nll,
      "; tolerance = ",
      final_likelihood_tolerance,
      "."
    )
  }

  ## ---------------------------------------------------------------------------
  ## Diagnostics
  ## ---------------------------------------------------------------------------
  coef_fit <- coef(fit)

  parameter_diagnostics <- set_point_parameter_diagnostics(
    fit = fit,
    estimates = coef_fit,
    lower_bounds = lb,
    upper_bounds = ub
  )

  missing_beta <- setdiff(all_beta, names(coef_fit))
  missing_kappa <- setdiff(kappa_names, names(coef_fit))

  if (length(missing_beta) > 0) {
    stop(
      "Could not find fitted beta parameters: ",
      paste(missing_beta, collapse = ", ")
    )
  }

  if (length(missing_kappa) > 0) {
    stop(
      "Could not find fitted population set points: ",
      paste(missing_kappa, collapse = ", ")
    )
  }

  B_hat <- matrix(
    coef_fit[all_beta],
    nrow = k,
    ncol = k,
    byrow = TRUE,
    dimnames = list(
      outcome = observed,
      predictor = observed
    )
  )

  kappa_hat <- setNames(
    unname(coef_fit[kappa_names]),
    observed
  )

  centering_shift <- if (center_observed) {
    grand_means
  } else {
    setNames(rep(0, k), observed)
  }

  kappa_original_scale <- kappa_hat + centering_shift

  eigen_B <- eigen(B_hat, only.values = TRUE)$values
  spectral_radius_B <- max(Mod(eigen_B))
  stable_B <- spectral_radius_B < 1

  if (!stable_B) {
    warning(
      "The estimated fast-process B matrix is not stable: spectral radius = ",
      round(spectral_radius_B, 4),
      "."
    )
  }

  fast_innovation_cov_hat <- set_point_reconstruct_covariance(
    fast_cov_names,
    coef_fit
  )

  random_intercept_cov_hat <- set_point_reconstruct_covariance(
    random_intercept_cov_names,
    coef_fit
  )

  number_free_parameters <- length(coef_fit)
  aic <- 2 * final_nll + 2 * number_free_parameters

  results <- list(
    model = "static_set_points_var_4",
    analysis_version = "multistart_diagnostics_v3",
    set_point_parameterization = "participant_constant_latent_states",
    set_point_equation = "mu_ij = kappa_j + u_ij; u_i,t = u_i,t-1",
    fast_process_equation =
      "eta_i,t = mu_i + B [eta_i,t-1 - mu_i] + epsilon_i,t",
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
    AIC = aic,
    parameter_diagnostics = parameter_diagnostics,
    hessian_positive_definite =
      parameter_diagnostics$hessian_positive_definite,
    hessian_minimum_eigenvalue =
      parameter_diagnostics$hessian_minimum_eigenvalue,
    hessian_condition_number =
      parameter_diagnostics$hessian_condition_number,
    number_invalid_standard_errors =
      parameter_diagnostics$number_invalid_standard_errors,
    invalid_standard_error_names =
      parameter_diagnostics$invalid_standard_error_names,
    number_parameters_at_bounds =
      parameter_diagnostics$number_parameters_at_bounds,
    parameters_at_bounds = parameter_diagnostics$parameters_at_bounds,
    fit = fit,
    optimization_fit = optimization_fit,
    dynr_model = dynr_model,
    data = data,
    observed = observed,
    latent = latent,
    eta_names = eta_names,
    set_point_deviation_names = set_point_deviation_names,
    init = init,
    values_inistate = values.inistate,
    params.inistate = params.inistate,
    values.inicov = values.inicov,
    params.inicov = params.inicov,
    values_latent = values.latent,
    params.latent = params.latent,
    values_observed = values.observed,
    params.observed = params.observed,
    init_set_point_var = init_set_point_var,
    process_var_start = process_var_start,
    beta_ar_start = beta_ar_start,
    beta_cr_start = beta_cr_start,
    ar_lower_bound = ar_lower_bound,
    ar_upper_bound = ar_upper_bound,
    center_observed = center_observed,
    grand_means = grand_means,
    variable_order = setNames(seq_along(observed), observed),
    all_beta = all_beta,
    diagonal_beta = diagonal_beta,
    cross_beta = cross_beta,
    kappa_names = kappa_names,
    dynamics_formula = c(eta_formula, set_point_state_formula),
    fast_cov_names = fast_cov_names,
    random_intercept_cov_names = random_intercept_cov_names,
    participant_means = participant_means,
    random_intercept_cov_start = random_intercept_cov_start,
    B_hat = B_hat,
    kappa_hat = kappa_hat,
    kappa_original_scale = kappa_original_scale,
    eigen_B = eigen_B,
    spectral_radius_B = spectral_radius_B,
    stable_B = stable_B,
    fast_innovation_cov_hat = fast_innovation_cov_hat,
    random_intercept_cov_hat = random_intercept_cov_hat
  )

  saveRDS(
    object = results,
    file = output,
    compress = "xz"
  )
  
  invisible(results)
}

data_analysis_static_set_points_var_4()

rm(data_analysis_static_set_points_var_4)
