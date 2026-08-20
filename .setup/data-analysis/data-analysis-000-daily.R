## ---------------------------------------------------------------------------
## Standalone analysis script
##
## This file contains every function it requires. It does not source any other
## analysis script. Run it from the project root so rprojroot can locate
## .setup/data-raw/daily.Rds and write derived files to .setup/data-raw/.
## ---------------------------------------------------------------------------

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

data_analysis_daily()

rm(data_analysis_daily)
