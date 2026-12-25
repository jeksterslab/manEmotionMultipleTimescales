# Scripts for the Data Analysis

This vignette shows the scripts of the analyses reported in the
manuscript, in the order in which they run: the model with one set point
over the study (static) and the model with three set points, one for
each study phase; and the scripts that produce the descriptive
statistics, the derived quantities, the figures, and the supplemental
tables. The scripts are in `.setup/data-analysis/`. Each script on this
page is read from its file when the page is built, so the page shows the
code as it was run. The scripts are shown, not run, and the page reports
no results.

## Model

The model separates slower changes in participants’ typical levels from
faster day-to-day deviations around those levels. For person $`i`$ on
day $`t`$,

``` math
\begin{equation}
  \mathbf{y}_{i,t} = \boldsymbol{\mu}_{i,t} + \mathbf{z}_{i,t} + \mathbf{e}_{i,t},
\end{equation}
```

where the study-phase set point is

``` math
\begin{equation}
  \boldsymbol{\mu}_{i,t} = \boldsymbol{\kappa} + \mathbf{u}_{i} + \boldsymbol{\delta}_{I} I_{i,t} + \boldsymbol{\delta}_{P} P_{i,t},
\end{equation}
```

and the daily deviations follow

``` math
\begin{equation}
  \mathbf{z}_{i,t} = \mathbf{B}\mathbf{z}_{i,t-1} + \boldsymbol{\varepsilon}_{i,t}.
\end{equation}
```

Here $`\boldsymbol{\kappa}`$ holds the population-average
pre-intervention set points, $`\mathbf{u}_{i}`$ the stable
between-person differences, $`\boldsymbol{\delta}_{I}`$ and
$`\boldsymbol{\delta}_{P}`$ the shifts in set points during and after
the training, and $`\mathbf{B}`$ the one-day autoregressive and
cross-regressive coefficients. The static model sets both shifts to
zero. The four variables are positive emotions, negative emotions,
informal meditation practice, and social integration.

## Data and Results

The daily data of the parent study are not distributed publicly. The
scripts read them from `.setup/data-private/daily.Rds`, and each script
stops with a message, not an error, when that file or the output of an
earlier script is missing. Results are written as small files, one
folder per model, under `.setup/data-analysis/results/` (`static/`,
`phase/`, and `derived/`). Run the scripts from the project root, inside
the project’s container (see the Containers article).

The scripts run in the order of their numbers. Scripts `001` and `003`
fit the models and take the longest. The other scripts fit nothing: they
read the data or the saved results.

| Script | Reads | Writes |
|:---|:---|:---|
| `000` set-point family | the daily data | the analysis data; defines the functions the other scripts call |
| `results-io` |  | defines the functions that write and read the result files |
| `001` static model | the daily data | `results/static/` |
| `003` study-phase model | the daily data | `results/phase/` |
| `005` schedule descriptives | the daily data | the lengths of the study phases |
| `010` schedule checks | the daily data and the analysis data | person-days by study phase, checks of the study-phase coding, sample and measure descriptives, and the figure of the reporting schedule (`results/derived/`) |
| `006` derived quantities | `results/static/`, `results/phase/` | the comparison of the static and study-phase models, covariances and correlations with intervals, impulse responses and half-lives, the variance decomposition, and the adjusted *p* values (`results/derived/`) |
| `007` impulse-response figure | `results/derived/` | the impulse-response figure |
| `008` supplemental tables | `results/derived/` | the tables of the supplement |

In the file names and in the code, “phase-specific” is the study-phase
model.

## Study-Phase Set-Point Model

`.setup/data-analysis/data-analysis-003-phase-specific-set-points-var-4-manuscript-aligned.R`

Fits the model the manuscript reports: set points that differ across the
pre-intervention, intervention, and post-intervention study phases. The
script calls the shared implementation.

\
`data_analysis_phase_specific_set_points`` ``<-`` ``function``(``)`` ``{`\
`  ``root`` ``<-`` ``rprojroot``::`[`is_rstudio_project`](https://rprojroot.r-lib.org/reference/criteria.html)\
\
`  ``raw_data`` ``<-`` ``root``$``find_file``(`\
`    ``".setup"``,`\
`    ``"data-private"``,`\
`    ``"daily.Rds"`\
`  ``)`\
\
`  ``if`` ``(``!`[`file.exists`](https://rdrr.io/r/base/files.html)`(``raw_data``)``)`` ``{`\
`    `[`message`](https://rdrr.io/r/base/message.html)`(``"Raw data file does not exist: "``, ``raw_data``)`\
`    `[`return`](https://rdrr.io/r/base/function.html)`(`[`invisible`](https://rdrr.io/r/base/invisible.html)`(``NULL``)``)`\
`  ``}`\
\
`  `[`source`](https://rdrr.io/r/base/source.html)`(`\
`    ``root``$``find_file``(`\
`      ``".setup"``,`\
`      ``"data-analysis"``,`\
`      ``"data-analysis-000-set-point-family-manuscript-aligned.R"`\
`    ``)`\
`  ``)`\
`  ``data_analysis_phase_specific_set_points_var_4``(``)`\
\
`  ``# Clean up compilation files generated in the project root.`\
`  ``project_root`` ``<-`` ``root``$``find_file``(``)`\
\
`  ``files_to_delete`` ``<-`` `[`list.files`](https://rdrr.io/r/base/list.files.html)`(`\
`    path ``=`` ``project_root``,`\
`    pattern ``=`` ``"\\.(c|s|so|o)$"``,`\
`    full.names ``=`` ``TRUE``,`\
`    recursive ``=`` ``FALSE``,`\
`    ignore.case ``=`` ``TRUE`\
`  ``)`\
\
`  ``if`` ``(`[`length`](https://rdrr.io/r/base/length.html)`(``files_to_delete``)`` ``>`` ``0L``)`` ``{`\
`    `[`file.remove`](https://rdrr.io/r/base/files.html)`(``files_to_delete``)`\
`  ``}`\
\
`  `[`invisible`](https://rdrr.io/r/base/invisible.html)`(``NULL``)`\
`}`\
`data_analysis_phase_specific_set_points``(``)`\
[`rm`](https://rdrr.io/r/base/rm.html)`(``data_analysis_phase_specific_set_points``)`\
\
[`rm`](https://rdrr.io/r/base/rm.html)`(``data_analysis_daily``)`\
\
[`rm`](https://rdrr.io/r/base/rm.html)`(``set_point_get_neg_log_likelihood``)`\
[`rm`](https://rdrr.io/r/base/rm.html)`(``set_point_make_positive_definite``)`\
[`rm`](https://rdrr.io/r/base/rm.html)`(``set_point_reconstruct_covariance``)`\
[`rm`](https://rdrr.io/r/base/rm.html)`(``set_point_extract_vcov``)`\
[`rm`](https://rdrr.io/r/base/rm.html)`(``set_point_extract_hessian``)`\
[`rm`](https://rdrr.io/r/base/rm.html)`(``set_point_get_internal_parameters``)`\
[`rm`](https://rdrr.io/r/base/rm.html)`(``set_point_parameter_diagnostics``)`\
[`rm`](https://rdrr.io/r/base/rm.html)`(``set_point_run_multistart``)`\
[`rm`](https://rdrr.io/r/base/rm.html)`(``set_point_linear_combination``)`\
\
[`rm`](https://rdrr.io/r/base/rm.html)`(``data_analysis_set_points_var_4``)`\
\
[`rm`](https://rdrr.io/r/base/rm.html)`(``data_analysis_static_set_points_var_4``)`\
[`rm`](https://rdrr.io/r/base/rm.html)`(``data_analysis_phase_specific_set_points_var_4``)`

## Static Set-Point Model

`.setup/data-analysis/data-analysis-001-static-set-points-var-4-manuscript-aligned.R`

Fits the model with set points that are constant over the study.

\
`data_analysis_static_set_points`` ``<-`` ``function``(``)`` ``{`\
`  ``root`` ``<-`` ``rprojroot``::`[`is_rstudio_project`](https://rprojroot.r-lib.org/reference/criteria.html)\
\
`  ``raw_data`` ``<-`` ``root``$``find_file``(`\
`    ``".setup"``,`\
`    ``"data-private"``,`\
`    ``"daily.Rds"`\
`  ``)`\
\
`  ``if`` ``(``!`[`file.exists`](https://rdrr.io/r/base/files.html)`(``raw_data``)``)`` ``{`\
`    `[`message`](https://rdrr.io/r/base/message.html)`(``"Raw data file does not exist: "``, ``raw_data``)`\
`    `[`return`](https://rdrr.io/r/base/function.html)`(`[`invisible`](https://rdrr.io/r/base/invisible.html)`(``NULL``)``)`\
`  ``}`\
\
`  `[`source`](https://rdrr.io/r/base/source.html)`(`\
`    ``root``$``find_file``(`\
`      ``".setup"``,`\
`      ``"data-analysis"``,`\
`      ``"data-analysis-000-set-point-family-manuscript-aligned.R"`\
`    ``)`\
`  ``)`\
`  ``data_analysis_static_set_points_var_4``(``)`\
\
`  ``# Clean up compilation files generated in the project root.`\
`  ``project_root`` ``<-`` ``root``$``find_file``(``)`\
\
`  ``files_to_delete`` ``<-`` `[`list.files`](https://rdrr.io/r/base/list.files.html)`(`\
`    path ``=`` ``project_root``,`\
`    pattern ``=`` ``"\\.(c|s|so|o)$"``,`\
`    full.names ``=`` ``TRUE``,`\
`    recursive ``=`` ``FALSE``,`\
`    ignore.case ``=`` ``TRUE`\
`  ``)`\
\
`  ``if`` ``(`[`length`](https://rdrr.io/r/base/length.html)`(``files_to_delete``)`` ``>`` ``0L``)`` ``{`\
`    `[`file.remove`](https://rdrr.io/r/base/files.html)`(``files_to_delete``)`\
`  ``}`\
\
`  `[`invisible`](https://rdrr.io/r/base/invisible.html)`(``NULL``)`\
`}`\
`data_analysis_static_set_points``(``)`\
[`rm`](https://rdrr.io/r/base/rm.html)`(``data_analysis_static_set_points``)`\
\
[`rm`](https://rdrr.io/r/base/rm.html)`(``data_analysis_daily``)`\
\
[`rm`](https://rdrr.io/r/base/rm.html)`(``set_point_get_neg_log_likelihood``)`\
[`rm`](https://rdrr.io/r/base/rm.html)`(``set_point_make_positive_definite``)`\
[`rm`](https://rdrr.io/r/base/rm.html)`(``set_point_reconstruct_covariance``)`\
[`rm`](https://rdrr.io/r/base/rm.html)`(``set_point_extract_vcov``)`\
[`rm`](https://rdrr.io/r/base/rm.html)`(``set_point_extract_hessian``)`\
[`rm`](https://rdrr.io/r/base/rm.html)`(``set_point_get_internal_parameters``)`\
[`rm`](https://rdrr.io/r/base/rm.html)`(``set_point_parameter_diagnostics``)`\
[`rm`](https://rdrr.io/r/base/rm.html)`(``set_point_run_multistart``)`\
[`rm`](https://rdrr.io/r/base/rm.html)`(``set_point_linear_combination``)`\
\
[`rm`](https://rdrr.io/r/base/rm.html)`(``data_analysis_set_points_var_4``)`\
\
[`rm`](https://rdrr.io/r/base/rm.html)`(``data_analysis_static_set_points_var_4``)`\
[`rm`](https://rdrr.io/r/base/rm.html)`(``data_analysis_phase_specific_set_points_var_4``)`

## Schedule Descriptives

`.setup/data-analysis/data-analysis-005-revision-schedule-descriptives.R`

Computes the lengths of the study phases from the study-phase coding of
the analysis.

\
`# Revision descriptives for EMO-2026-2640 (light; no model fitting).`\
`# Study-phase lengths implied by the phase coding used in the analysis scripts.`\
`# Reads the restricted daily data; skips with a message without it.`\
`data_analysis_schedule_descriptives`` ``<-`` ``function``(``)`` ``{`\
`  ``root`` ``<-`` ``rprojroot``::`[`is_rstudio_project`](https://rprojroot.r-lib.org/reference/criteria.html)\
`  ``raw_data`` ``<-`` ``root``$``find_file``(``".setup"``, ``"data-private"``, ``"daily.Rds"``)`\
`  ``if`` ``(``!`[`file.exists`](https://rdrr.io/r/base/files.html)`(``raw_data``)``)`` ``{`\
`    `[`message`](https://rdrr.io/r/base/message.html)`(``"Skipped: data file does not exist: "``, ``raw_data``)`\
`    `[`return`](https://rdrr.io/r/base/function.html)`(`[`invisible`](https://rdrr.io/r/base/invisible.html)`(``NULL``)``)`\
`  ``}`\
`  ``daily`` ``<-`` `[`readRDS`](https://rdrr.io/r/base/readRDS.html)`(``file ``=`` ``raw_data``)`\
`  ``active`` ``<-`` ``!`[`is.na`](https://rdrr.io/r/base/NA.html)`(``daily``$``ACTIVE_WORK``)`` ``&`` ``daily``$``ACTIVE_WORK`` ``==`` ``1`\
`  ``start`` ``<-`` `[`tapply`](https://rdrr.io/r/base/tapply.html)`(``X ``=`` ``daily``$``DAY_IN_STUDY``[``active``]``, INDEX ``=`` ``daily``$``PID``[``active``]``, FUN ``=`` ``min``)`\
`  ``end`` ``<-`` `[`tapply`](https://rdrr.io/r/base/tapply.html)`(``X ``=`` ``daily``$``DAY_IN_STUDY``[``active``]``, INDEX ``=`` ``daily``$``PID``[``active``]``, FUN ``=`` ``max``)`\
`  ``lengths`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``pre ``=`` ``start`` ``-`` ``1``, active ``=`` ``end`` ``-`` ``start`` ``+`` ``1``, post ``=`` ``77`` ``-`` ``end``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(`[`sapply`](https://rdrr.io/r/base/lapply.html)`(``X ``=`` ``lengths``, FUN ``=`` ``function``(``x``)`` ``{`\
`    `[`c`](https://rdrr.io/r/base/c.html)`(`\
`      median ``=`` ``stats``::`[`median`](https://rdrr.io/r/stats/median.html)`(``x``)``, q1 ``=`` `[`unname`](https://rdrr.io/r/base/unname.html)`(``stats``::`[`quantile`](https://rdrr.io/r/stats/quantile.html)`(``x``, ``.25``)``)``,`\
`      q3 ``=`` `[`unname`](https://rdrr.io/r/base/unname.html)`(``stats``::`[`quantile`](https://rdrr.io/r/stats/quantile.html)`(``x``, ``.75``)``)``, min ``=`` `[`min`](https://rdrr.io/r/base/Extremes.html)`(``x``)``, max ``=`` `[`max`](https://rdrr.io/r/base/Extremes.html)`(``x``)`\
`    ``)`\
`  ``}``)``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``daily``$``BIWEEKLY``, useNA ``=`` ``"ifany"``)``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``daily``$``DAY_IN_STUDY``[``daily``$``BIWEEKLY`` ``==`` ``1``]``)``)`\
`  `[`invisible`](https://rdrr.io/r/base/invisible.html)`(``NULL``)`\
`}`\
`data_analysis_schedule_descriptives``(``)`\
[`rm`](https://rdrr.io/r/base/rm.html)`(``data_analysis_schedule_descriptives``)`

## Schedule Checks

`.setup/data-analysis/data-analysis-010-revision-schedule-checks.R`

Counts scheduled and observed person-days and participants by study
phase, checks the study-phase indicators against the observed variables,
computes the sample and measure descriptives reported in the Method
(including multilevel coefficient alpha), and draws the figure of the
reporting schedule in the supplement. It writes aggregate results only.

\
`# Schedule checks for the EMO-2026-2640 revision (F2; light; no model fitting).`\
`# Reads the restricted daily data (.setup/data-private/daily.Rds) and the coded`\
`# analysis data (.setup/data-private/emotion-data.Rds, written by`\
`# data-analysis-000) and writes aggregate results only:`\
`#   .setup/data-analysis/results/derived/F2_person_days.Rds`\
`#     scheduled and observed person-days and participants by study phase`\
`#   .setup/data-analysis/results/derived/F2_active_reports.Rds`\
`#     reports with the active-intervention indicator equal to one, per participant`\
`#   .setup/data-analysis/results/derived/F2_indicator_check.Rds`\
`#     missing indicators against observed variables; consistency of the coding`\
`#   .setup/data-analysis/results/derived/D_descriptives.Rds`\
`#     sample and measure descriptives reported in the Method (counts, study-phase`\
`#     lengths, means, multilevel coefficient alpha)`\
`#   .setup/latex/figures/pdf/emotion-schedule-raster.pdf`\
`#     participant by study day, study phase and observation status`\
`# The script stops if a missing indicator falls on a day with an observed`\
`# analysis variable (the Method states that none does).`\
`data_analysis_schedule_checks`` ``<-`` ``function``(``few_reports`` ``=`` ``7L``)`` ``{`\
`  ``root`` ``<-`` ``rprojroot``::`[`is_rstudio_project`](https://rprojroot.r-lib.org/reference/criteria.html)\
`  ``raw_data`` ``<-`` ``root``$``find_file``(``".setup"``, ``"data-private"``, ``"daily.Rds"``)`\
`  ``coded_data`` ``<-`` ``root``$``find_file``(``".setup"``, ``"data-private"``, ``"emotion-data.Rds"``)`\
`  ``if`` ``(``!`[`file.exists`](https://rdrr.io/r/base/files.html)`(``raw_data``)`` ``||`` ``!`[`file.exists`](https://rdrr.io/r/base/files.html)`(``coded_data``)``)`` ``{`\
`    `[`message`](https://rdrr.io/r/base/message.html)`(``"Data files do not exist: "``, ``raw_data``, ``", "``, ``coded_data``)`\
`    `[`return`](https://rdrr.io/r/base/function.html)`(`[`invisible`](https://rdrr.io/r/base/invisible.html)`(``NULL``)``)`\
`  ``}`\
`  ``daily`` ``<-`` `[`readRDS`](https://rdrr.io/r/base/readRDS.html)`(``file ``=`` ``raw_data``)`\
`  ``coded`` ``<-`` `[`readRDS`](https://rdrr.io/r/base/readRDS.html)`(``file ``=`` ``coded_data``)`\
`  ``key`` ``<-`` `[`match`](https://rdrr.io/r/base/match.html)`(`\
`    x ``=`` `[`paste`](https://rdrr.io/r/base/paste.html)`(``daily``$``PID``, ``daily``$``DAY_IN_STUDY``)``,`\
`    table ``=`` `[`paste`](https://rdrr.io/r/base/paste.html)`(``coded``$``PID``, ``coded``$``DAY_IN_STUDY``)`\
`  ``)`\
`  ``if`` ``(`[`anyNA`](https://rdrr.io/r/base/NA.html)`(``key``)`` ``||`` `[`nrow`](https://rdrr.io/r/base/nrow.html)`(``daily``)`` ``!=`` `[`nrow`](https://rdrr.io/r/base/nrow.html)`(``coded``)``)`` ``{`\
`    `[`stop`](https://rdrr.io/r/base/stop.html)`(``"daily.Rds and emotion-data.Rds do not have the same participant-days."``)`\
`  ``}`\
`  ``coded`` ``<-`` ``coded``[``key``, ``]`\
`  ``observed`` ``<-`` ``coded``$``ANALYSIS_ANY_OBS`\
`  ``phase`` ``<-`` ``coded``$``PHASE`\
`  ``pid`` ``<-`` ``coded``$``PID`\
`  ``start`` ``<-`` ``coded``$``ACTIVE_START_DAY`\
`  ``end`` ``<-`` ``coded``$``ACTIVE_END_DAY`\
`  ``day`` ``<-`` ``coded``$``DAY_IN_STUDY`\
\
`  ``# Person-days by study phase.`\
`  ``person_days`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`    phase ``=`` `[`levels`](https://rdrr.io/r/base/levels.html)`(``phase``)``,`\
`    scheduled ``=`` `[`as.vector`](https://rdrr.io/r/base/vector.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``phase``)``)``,`\
`    observed ``=`` `[`as.vector`](https://rdrr.io/r/base/vector.html)`(`[`tapply`](https://rdrr.io/r/base/tapply.html)`(``X ``=`` ``observed``, INDEX ``=`` ``phase``, FUN ``=`` ``sum``)``)``,`\
`    participants_scheduled ``=`` `[`as.vector`](https://rdrr.io/r/base/vector.html)`(`\
`      `[`tapply`](https://rdrr.io/r/base/tapply.html)`(``X ``=`` ``pid``, INDEX ``=`` ``phase``, FUN ``=`` ``function``(``x``)`` ``{`\
`        `[`length`](https://rdrr.io/r/base/length.html)`(`[`unique`](https://rdrr.io/r/base/unique.html)`(``x``)``)`\
`      ``}``)`\
`    ``)``,`\
`    participants_observed ``=`` `[`as.vector`](https://rdrr.io/r/base/vector.html)`(`\
`      `[`tapply`](https://rdrr.io/r/base/tapply.html)`(``X ``=`` ``pid``[``observed``]``, INDEX ``=`` ``phase``[``observed``]``, FUN ``=`` ``function``(``x``)`` ``{`\
`        `[`length`](https://rdrr.io/r/base/length.html)`(`[`unique`](https://rdrr.io/r/base/unique.html)`(``x``)``)`\
`      ``}``)`\
`    ``)``,`\
`    stringsAsFactors ``=`` ``FALSE`\
`  ``)`\
`  ``person_days``$``observed_fraction`` ``<-`` ``person_days``$``observed`` ``/`` ``person_days``$``scheduled`\
\
`  ``# Reports with the active-intervention indicator equal to one.`\
`  ``active_one`` ``<-`` ``!`[`is.na`](https://rdrr.io/r/base/NA.html)`(``daily``$``ACTIVE_WORK``)`` ``&`` ``daily``$``ACTIVE_WORK`` ``==`` ``1`\
`  ``n_active_reports`` ``<-`` `[`as.vector`](https://rdrr.io/r/base/vector.html)`(`[`tapply`](https://rdrr.io/r/base/tapply.html)`(``X ``=`` ``active_one``, INDEX ``=`` ``daily``$``PID``, FUN ``=`` ``sum``)``)`\
`  ``first`` ``<-`` ``!`[`duplicated`](https://rdrr.io/r/base/duplicated.html)`(``pid``)`\
`  ``active_length`` ``<-`` ``end``[``first``]`` ``-`` ``start``[``first``]`` ``+`` ``1`\
`  ``observed_post`` ``<-`` `[`as.vector`](https://rdrr.io/r/base/vector.html)`(`\
`    `[`tapply`](https://rdrr.io/r/base/tapply.html)`(``X ``=`` ``observed`` ``&`` ``phase`` ``==`` ``"post"``, INDEX ``=`` ``pid``, FUN ``=`` ``sum``)`\
`  ``)`\
`  ``one_day`` ``<-`` `[`which`](https://rdrr.io/r/base/which.html)`(``active_length`` ``==`` ``1``)`\
`  ``one_day_cases`` ``<-`` `[`lapply`](https://rdrr.io/r/base/lapply.html)`(`\
`    X ``=`` ``one_day``,`\
`    FUN ``=`` ``function``(``i``)`` ``{`\
`      ``rows`` ``<-`` ``pid`` ``==`` ``pid``[``first``]``[``i``]`\
`      `[`list`](https://rdrr.io/r/base/list.html)`(`\
`        active_length ``=`` ``active_length``[``i``]``,`\
`        n_active_reports ``=`` ``n_active_reports``[``i``]``,`\
`        last_observed_day ``=`` `[`max`](https://rdrr.io/r/base/Extremes.html)`(``day``[``rows`` ``&`` ``observed``]``)``,`\
`        active_start_day ``=`` ``start``[``first``]``[``i``]``,`\
`        observed_days ``=`` `[`as.vector`](https://rdrr.io/r/base/vector.html)`(`\
`          `[`tapply`](https://rdrr.io/r/base/tapply.html)`(``X ``=`` ``observed``[``rows``]``, INDEX ``=`` ``phase``[``rows``]``, FUN ``=`` ``sum``)`\
`        ``)``,`\
`        scheduled_days ``=`` `[`as.vector`](https://rdrr.io/r/base/vector.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``phase``[``rows``]``)``)`\
`      ``)`\
`    ``}`\
`  ``)`\
`  ``active_reports`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(`\
`    n_participants ``=`` `[`length`](https://rdrr.io/r/base/length.html)`(``n_active_reports``)``,`\
`    few_reports ``=`` ``few_reports``,`\
`    n_few_reports ``=`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``n_active_reports`` ``<`` ``few_reports``)``,`\
`    n_active_reports ``=`` `[`summary`](https://rdrr.io/r/base/summary.html)`(``n_active_reports``)``,`\
`    n_active_reports_table ``=`` `[`table`](https://rdrr.io/r/base/table.html)`(``n_active_reports``)``,`\
`    active_length ``=`` `[`summary`](https://rdrr.io/r/base/summary.html)`(``active_length``)``,`\
`    n_no_observed_post ``=`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``observed_post`` ``==`` ``0``)``,`\
`    n_no_observed_post_few_reports ``=`` `[`sum`](https://rdrr.io/r/base/sum.html)`(`\
`      ``observed_post`` ``==`` ``0`` ``&`` ``n_active_reports`` ``<`` ``few_reports`\
`    ``)``,`\
`    one_day_cases ``=`` ``one_day_cases`\
`  ``)`\
\
`  ``# Missing indicators against observed analysis variables.`\
`  ``missing_work`` ``<-`` `[`is.na`](https://rdrr.io/r/base/NA.html)`(``daily``$``ACTIVE_WORK``)`\
`  ``missing_all`` ``<-`` `[`is.na`](https://rdrr.io/r/base/NA.html)`(``daily``$``ACTIVE_ALL``)`\
`  ``inside`` ``<-`` ``day`` ``>=`` ``start`` ``&`` ``day`` ``<=`` ``end`\
`  ``indicator_check`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(`\
`    n_person_days ``=`` `[`nrow`](https://rdrr.io/r/base/nrow.html)`(``daily``)``,`\
`    n_missing_active_work ``=`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``missing_work``)``,`\
`    n_missing_active_all ``=`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``missing_all``)``,`\
`    n_missing_on_observed_day ``=`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``(``missing_work`` ``|`` ``missing_all``)`` ``&`` ``observed``)``,`\
`    n_observed_person_days ``=`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``observed``)``,`\
`    n_work_zero_inside_window ``=`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``!``missing_work`` ``&`` ``daily``$``ACTIVE_WORK`` ``==`` ``0`` ``&`` ``inside``)``,`\
`    n_all_zero_after_start ``=`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``!``missing_all`` ``&`` ``daily``$``ACTIVE_ALL`` ``==`` ``0`` ``&`` ``day`` ``>=`` ``start``)``,`\
`    n_all_one_before_start ``=`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``!``missing_all`` ``&`` ``daily``$``ACTIVE_ALL`` ``==`` ``1`` ``&`` ``day`` ``<`` ``start``)`\
`  ``)`\
`  ``if`` ``(``indicator_check``$``n_missing_on_observed_day`` ``>`` ``0L``)`` ``{`\
`    `[`stop`](https://rdrr.io/r/base/stop.html)`(`\
`      ``indicator_check``$``n_missing_on_observed_day``,`\
`      ``" missing intervention indicators fall on days with an observed variable."`\
`    ``)`\
`  ``}`\
\
`  ``# Descriptives for the Method.`\
`  ``analysis`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"PE10"``, ``"NE10"``, ``"DAILYMED_INF"``, ``"DAILYINT"``)`\
`  ``complete`` ``<-`` ``stats``::`[`complete.cases`](https://rdrr.io/r/stats/complete.cases.html)`(``coded``[``, ``analysis``]``)`\
`  ``complete_days`` ``<-`` `[`as.vector`](https://rdrr.io/r/base/vector.html)`(`[`tapply`](https://rdrr.io/r/base/tapply.html)`(``X ``=`` ``complete``, INDEX ``=`` ``pid``, FUN ``=`` ``sum``)``)`\
`  ``lengths`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`    pre ``=`` ``start``[``first``]`` ``-`` ``1``,`\
`    active ``=`` ``end``[``first``]`` ``-`` ``start``[``first``]`` ``+`` ``1``,`\
`    post ``=`` `[`max`](https://rdrr.io/r/base/Extremes.html)`(``day``)`` ``-`` ``end``[``first``]`\
`  ``)`\
`  ``length_summary`` ``<-`` `[`sapply`](https://rdrr.io/r/base/lapply.html)`(`\
`    X ``=`` ``lengths``,`\
`    FUN ``=`` ``function``(``x``)`` ``{`\
`      `[`c`](https://rdrr.io/r/base/c.html)`(`\
`        median ``=`` ``stats``::`[`median`](https://rdrr.io/r/stats/median.html)`(``x``)``,`\
`        q1 ``=`` `[`unname`](https://rdrr.io/r/base/unname.html)`(``stats``::`[`quantile`](https://rdrr.io/r/stats/quantile.html)`(``x ``=`` ``x``, probs ``=`` ``0.25``)``)``,`\
`        q3 ``=`` `[`unname`](https://rdrr.io/r/base/unname.html)`(``stats``::`[`quantile`](https://rdrr.io/r/stats/quantile.html)`(``x ``=`` ``x``, probs ``=`` ``0.75``)``)``,`\
`        min ``=`` `[`min`](https://rdrr.io/r/base/Extremes.html)`(``x``)``,`\
`        max ``=`` `[`max`](https://rdrr.io/r/base/Extremes.html)`(``x``)`\
`      ``)`\
`    ``}`\
`  ``)`\
`  ``measures`` ``<-`` `[`sapply`](https://rdrr.io/r/base/lapply.html)`(`\
`    X ``=`` ``analysis``,`\
`    FUN ``=`` ``function``(``x``)`` ``{`\
`      ``y`` ``<-`` ``coded``[[``x``]``]`\
`      `[`c`](https://rdrr.io/r/base/c.html)`(`\
`        mean ``=`` `[`mean`](https://rdrr.io/r/base/mean.html)`(``y``, na.rm ``=`` ``TRUE``)``,`\
`        sd ``=`` ``stats``::`[`sd`](https://rdrr.io/r/stats/sd.html)`(``y``, na.rm ``=`` ``TRUE``)``,`\
`        min ``=`` `[`min`](https://rdrr.io/r/base/Extremes.html)`(``y``, na.rm ``=`` ``TRUE``)``,`\
`        max ``=`` `[`max`](https://rdrr.io/r/base/Extremes.html)`(``y``, na.rm ``=`` ``TRUE``)`\
`      ``)`\
`    ``}`\
`  ``)`\
`  ``items`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(`\
`    PE10 ``=`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(`\
`      ``"DAILYDES_"``,`\
`      `[`c`](https://rdrr.io/r/base/c.html)`(``"AMUSE"``, ``"AWE"``, ``"GRATE"``, ``"HOPE"``, ``"INSP"``, ``"INTER"``, ``"GLAD"``, ``"LOVE"``, ``"PROUD"``, ``"SERE"``)`\
`    ``)``,`\
`    NE10 ``=`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(`\
`      ``"DAILYDES_"``,`\
`      `[`c`](https://rdrr.io/r/base/c.html)`(``"ANGRY"``, ``"ASHM"``, ``"SCORN"``, ``"DISG"``, ``"EMB"``, ``"GUILT"``, ``"HATE"``, ``"SAD"``, ``"SCARE"``, ``"STRE"``)`\
`    ``)`\
`  ``)`\
`  ``alpha`` ``<-`` ``function``(``covariance``)`` ``{`\
`    ``k`` ``<-`` `[`ncol`](https://rdrr.io/r/base/nrow.html)`(``covariance``)`\
`    ``k`` ``/`` ``(``k`` ``-`` ``1``)`` ``*`` ``(``1`` ``-`` `[`sum`](https://rdrr.io/r/base/sum.html)`(`[`diag`](https://rdrr.io/r/base/diag.html)`(``covariance``)``)`` ``/`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``covariance``)``)`\
`  ``}`\
`  ``multilevel_alpha`` ``<-`` `[`sapply`](https://rdrr.io/r/base/lapply.html)`(`\
`    X ``=`` ``items``,`\
`    FUN ``=`` ``function``(``cols``)`` ``{`\
`      ``x`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``coded``[``, ``cols``]``)`\
`      ``person_means`` ``<-`` `[`apply`](https://rdrr.io/r/base/apply.html)`(`\
`        X ``=`` ``x``,`\
`        MARGIN ``=`` ``2``,`\
`        FUN ``=`` ``function``(``y``)`` ``{`\
`          `[`tapply`](https://rdrr.io/r/base/tapply.html)`(``X ``=`` ``y``, INDEX ``=`` ``pid``, FUN ``=`` ``mean``, na.rm ``=`` ``TRUE``)`\
`        ``}`\
`      ``)`\
`      ``centered`` ``<-`` ``x`` ``-`` ``person_means``[`[`match`](https://rdrr.io/r/base/match.html)`(``x ``=`` ``pid``, table ``=`` `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``person_means``)``)``, ``]`\
`      `[`c`](https://rdrr.io/r/base/c.html)`(`\
`        within ``=`` ``alpha``(``covariance ``=`` ``stats``::`[`cov`](https://rdrr.io/r/stats/cor.html)`(``x ``=`` ``centered``, use ``=`` ``"pairwise.complete.obs"``)``)``,`\
`        between ``=`` ``alpha``(``covariance ``=`` ``stats``::`[`cov`](https://rdrr.io/r/stats/cor.html)`(``x ``=`` ``person_means``, use ``=`` ``"pairwise.complete.obs"``)``)`\
`      ``)`\
`    ``}`\
`  ``)`\
`  ``descriptives`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(`\
`    n_participants ``=`` `[`length`](https://rdrr.io/r/base/length.html)`(`[`unique`](https://rdrr.io/r/base/unique.html)`(``pid``)``)``,`\
`    n_days ``=`` `[`max`](https://rdrr.io/r/base/Extremes.html)`(``day``)``,`\
`    n_person_days ``=`` `[`nrow`](https://rdrr.io/r/base/nrow.html)`(``coded``)``,`\
`    n_biweekly ``=`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``daily``$``BIWEEKLY`` ``==`` ``1``, na.rm ``=`` ``TRUE``)``,`\
`    n_any_observed ``=`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``observed``)``,`\
`    n_complete ``=`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``complete``)``,`\
`    complete_days ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(`\
`      mean ``=`` `[`mean`](https://rdrr.io/r/base/mean.html)`(``complete_days``)``,`\
`      sd ``=`` ``stats``::`[`sd`](https://rdrr.io/r/stats/sd.html)`(``complete_days``)``,`\
`      median ``=`` ``stats``::`[`median`](https://rdrr.io/r/stats/median.html)`(``complete_days``)`\
`    ``)``,`\
`    phase_lengths ``=`` ``length_summary``,`\
`    measures ``=`` ``measures``,`\
`    multilevel_alpha ``=`` ``multilevel_alpha`\
`  ``)`\
\
`  ``out_dir`` ``<-`` `[`file.path`](https://rdrr.io/r/base/file.path.html)`(``root``$``find_file``(``".setup"``)``, ``"data-analysis"``, ``"results"``, ``"derived"``)`\
`  `[`saveRDS`](https://rdrr.io/r/base/readRDS.html)`(``object ``=`` ``descriptives``, file ``=`` `[`file.path`](https://rdrr.io/r/base/file.path.html)`(``out_dir``, ``"D_descriptives.Rds"``)``)`\
`  `[`saveRDS`](https://rdrr.io/r/base/readRDS.html)`(``object ``=`` ``person_days``, file ``=`` `[`file.path`](https://rdrr.io/r/base/file.path.html)`(``out_dir``, ``"F2_person_days.Rds"``)``)`\
`  `[`saveRDS`](https://rdrr.io/r/base/readRDS.html)`(``object ``=`` ``active_reports``, file ``=`` `[`file.path`](https://rdrr.io/r/base/file.path.html)`(``out_dir``, ``"F2_active_reports.Rds"``)``)`\
`  `[`saveRDS`](https://rdrr.io/r/base/readRDS.html)`(``object ``=`` ``indicator_check``, file ``=`` `[`file.path`](https://rdrr.io/r/base/file.path.html)`(``out_dir``, ``"F2_indicator_check.Rds"``)``)`\
\
`  ``# Raster: participants (rows, ordered by active start and length) by study day.`\
`  ``# Colour codes study phase (Okabe-Ito); observed days are dark, unobserved light.`\
`  ``ids`` ``<-`` `[`unique`](https://rdrr.io/r/base/unique.html)`(``pid``)`\
`  ``order_ids`` ``<-`` ``ids``[`[`order`](https://rdrr.io/r/base/order.html)`(``start``[``first``]``, ``active_length``)``]`\
`  ``grid`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`\
`    data ``=`` ``NA_integer_``,`\
`    nrow ``=`` `[`length`](https://rdrr.io/r/base/length.html)`(``order_ids``)``,`\
`    ncol ``=`` `[`max`](https://rdrr.io/r/base/Extremes.html)`(``day``)`\
`  ``)`\
`  ``row_of`` ``<-`` `[`match`](https://rdrr.io/r/base/match.html)`(``x ``=`` ``pid``, table ``=`` ``order_ids``)`\
`  ``grid``[`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``row_of``, ``day``)``]`` ``<-`` ``(`[`as.integer`](https://rdrr.io/r/base/integer.html)`(``phase``)`` ``-`` ``1L``)`` ``*`` ``2L`` ``+`` `[`ifelse`](https://rdrr.io/r/base/ifelse.html)`(``observed``, ``2L``, ``1L``)`\
`  ``okabe_ito`` ``<-`` ``grDevices``::`[`palette.colors`](https://rdrr.io/r/grDevices/palette.html)`(``n ``=`` ``8``, palette ``=`` ``"Okabe-Ito"``)`\
`  ``phase_cols`` ``<-`` `[`unname`](https://rdrr.io/r/base/unname.html)`(``okabe_ito``[``2``:``4``]``)`\
`  ``light`` ``<-`` `[`vapply`](https://rdrr.io/r/base/lapply.html)`(`\
`    X ``=`` ``phase_cols``,`\
`    FUN ``=`` ``function``(``col``)`` ``{`\
`      ``grDevices``::`[`colorRampPalette`](https://rdrr.io/r/grDevices/colorRamp.html)`(``colors ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"white"``, ``col``)``)``(``5``)``[``2``]`\
`    ``}``,`\
`    FUN.VALUE ``=`` `[`character`](https://rdrr.io/r/base/character.html)`(``1``)`\
`  ``)`\
`  ``cols`` ``<-`` `[`as.vector`](https://rdrr.io/r/base/vector.html)`(`[`rbind`](https://rdrr.io/r/base/cbind.html)`(``light``, ``phase_cols``)``)`\
`  ``output`` ``<-`` ``root``$``find_file``(``".setup"``, ``"latex"``, ``"figures"``, ``"pdf"``)`\
`  ``grDevices``::`[`pdf`](https://rdrr.io/r/grDevices/pdf.html)`(`\
`    file ``=`` `[`file.path`](https://rdrr.io/r/base/file.path.html)`(``output``, ``"emotion-schedule-raster.pdf"``)``,`\
`    width ``=`` ``6.5``,`\
`    height ``=`` ``6.5`\
`  ``)`\
`  ``graphics``::`[`par`](https://rdrr.io/r/graphics/par.html)`(``mar ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``6.2``, ``4.2``, ``0.6``, ``0.6``)``, mgp ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2.4``, ``0.7``, ``0``)``)`\
`  ``graphics``::`[`image`](https://rdrr.io/r/graphics/image.html)`(`\
`    x ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``grid``)``)``,`\
`    y ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``grid``)``)``,`\
`    z ``=`` `[`t`](https://rdrr.io/r/base/t.html)`(``grid``)``,`\
`    col ``=`` ``cols``,`\
`    breaks ``=`` `[`seq`](https://rdrr.io/r/base/seq.html)`(``from ``=`` ``0.5``, to ``=`` ``6.5``, by ``=`` ``1``)``,`\
`    xlab ``=`` ``"Study day"``,`\
`    ylab ``=`` ``"Participant (ordered by start of active intervention)"``,`\
`    yaxt ``=`` ``"n"``,`\
`    las ``=`` ``1``,`\
`    useRaster ``=`` ``TRUE`\
`  ``)`\
`  ``graphics``::`[`legend`](https://rdrr.io/r/graphics/legend.html)`(`\
`    x ``=`` ``"bottom"``,`\
`    inset ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``0``, ``-``0.2``)``,`\
`    xpd ``=`` ``TRUE``,`\
`    ncol ``=`` ``3``,`\
`    bty ``=`` ``"n"``,`\
`    cex ``=`` ``0.75``,`\
`    fill ``=`` ``cols``,`\
`    legend ``=`` `[`paste`](https://rdrr.io/r/base/paste.html)`(`\
`      `[`rep`](https://rdrr.io/r/base/rep.html)`(``x ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Pre-intervention"``, ``"Active intervention"``, ``"Post-intervention"``)``, each ``=`` ``2``)``,`\
`      `[`rep`](https://rdrr.io/r/base/rep.html)`(``x ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"(no report)"``, ``"(report)"``)``, times ``=`` ``3``)`\
`    ``)`\
`  ``)`\
`  ``grDevices``::`[`dev.off`](https://rdrr.io/r/grDevices/dev.html)`(``)`\
`  `[`invisible`](https://rdrr.io/r/base/invisible.html)`(`[`list`](https://rdrr.io/r/base/list.html)`(`\
`    person_days ``=`` ``person_days``,`\
`    active_reports ``=`` ``active_reports``,`\
`    indicator_check ``=`` ``indicator_check`\
`  ``)``)`\
`}`\
`data_analysis_schedule_checks``(``)`\
[`rm`](https://rdrr.io/r/base/rm.html)`(``data_analysis_schedule_checks``)`

## Derived Quantities

`.setup/data-analysis/data-analysis-006-revision-derived-quantities.R`

Fits no model. From the saved static and study-phase fits it computes
the likelihood-ratio comparison, the between-person and innovation
covariances and correlations with intervals, Monte Carlo impulse
responses and half-lives, the variance decomposition by variable, and
Wald *p* values with the Benjamini–Hochberg adjustment across the
cross-regressive paths. The Monte Carlo draws use the Cholesky factor of
the parameter covariance matrix, so a seed gives the same draws on any
machine.

\
`# Derived quantities for the EMO-2026-2640 revision (A1-A6 in`\
`# .setup/ai/specs/2026-11-13-emo-revision-final-plan.md).`\
`#`\
`# This script does NOT fit models. It reads the saved fits written by scripts`\
`# 001 (static) and 003 (phase-specific) from .setup/data-analysis/results/`\
`# (data-analysis-results-io.R), then computes:`\
`#   A1  static versus phase-specific comparison (LRT, AIC, BIC, B side by side)`\
`#   A2  Sigma_u and Psi with standard errors and CIs; correlations with CIs`\
`#   A3  Monte Carlo impulse responses, half-lives, standardized CR paths`\
`#   A4  variance decomposition (between person, study phase, daily) by process`\
`#   A6  Wald p values with Benjamini-Hochberg adjustment`\
`#`\
`# The Monte Carlo draws use the Cholesky factor of the parameter covariance`\
`# matrix, so the same seed gives the same draws on any machine.`\
`#`\
`# make all sources it (rProject::DataAnalysis()). It needs the private fit`\
`# results (meta, estimates, inference, multistart, analysis-data); without the`\
`# phase-specific fit it skips with a message.`\
\
`data_analysis_revision_derived`` ``<-`` ``function``(``n_draws`` ``=`` ``10000L``,`\
`                                           ``seed`` ``=`` ``20261113L``,`\
`                                           ``horizon`` ``=`` ``14L``,`\
`                                           ``level`` ``=`` ``0.95``)`` ``{`\
`  ``root`` ``<-`` ``rprojroot``::`[`is_rstudio_project`](https://rprojroot.r-lib.org/reference/criteria.html)\
`  `[`source`](https://rdrr.io/r/base/source.html)`(``root``$``find_file``(``".setup"``, ``"data-analysis"``, ``"data-analysis-results-io.R"``)``)`\
`  ``z_crit`` ``<-`` ``stats``::`[`qnorm`](https://rdrr.io/r/stats/Normal.html)`(``1`` ``-`` ``(``1`` ``-`` ``level``)`` ``/`` ``2``)`\
\
`  ``read_fit`` ``<-`` ``function``(``tag``)`` ``{`\
`    ``answer`` ``<-`` ``set_point_read_results``(`\
`      tag ``=`` ``tag``,`\
`      parts ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"meta"``, ``"estimates"``, ``"inference"``, ``"multistart"``, ``"analysis-data"``)``,`\
`      root ``=`` ``root`\
`    ``)`\
`    ``if`` ``(`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``answer``)``)`` ``{`\
`      `[`message`](https://rdrr.io/r/base/message.html)`(``"Fit not found, skipped: "``, ``tag``)`\
`    ``}`\
`    ``answer`\
`  ``}`\
\
`  ``fit_static`` ``<-`` ``read_fit``(``"static"``)`\
`  ``fit_phase`` ``<-`` ``read_fit``(``"phase"``)`\
`  ``if`` ``(`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``fit_phase``)``)`` ``{`\
`    `[`message`](https://rdrr.io/r/base/message.html)`(``"Skipped: the phase-specific fit (script 003) is not available."``)`\
`    `[`return`](https://rdrr.io/r/base/function.html)`(`[`invisible`](https://rdrr.io/r/base/invisible.html)`(``NULL``)``)`\
`  ``}`\
\
`  ``observed`` ``<-`` ``fit_phase``$``observed`\
`  ``k`` ``<-`` `[`length`](https://rdrr.io/r/base/length.html)`(``observed``)`\
`  ``coef_phase`` ``<-`` ``fit_phase``$``coefficients`\
`  ``v_phase`` ``<-`` ``fit_phase``$``parameter_diagnostics``$``vcov`\
\
`  ``if`` ``(`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``v_phase``)`` ``||`` ``!`[`all`](https://rdrr.io/r/base/all.html)`(`[`names`](https://rdrr.io/r/base/names.html)`(``coef_phase``)`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``v_phase``)``)``)`` ``{`\
`    `[`stop`](https://rdrr.io/r/base/stop.html)`(``"The phase fit has no usable parameter covariance matrix."``)`\
`  ``}`\
\
`  ``## -- helpers --------------------------------------------------------------`\
`  ``pair_names`` ``<-`` ``function``(``prefix``)`` ``{`\
`    ``out`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(``""``, nrow ``=`` ``k``, ncol ``=`` ``k``)`\
`    ``for`` ``(``r`` ``in`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``)`` ``{`\
`      ``for`` ``(``c`` ``in`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``r``)``)`` ``{`\
`        ``out``[``r``, ``c``]`` ``<-`` ``out``[``c``, ``r``]`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``prefix``, ``"_"``, ``r``, ``"_"``, ``c``)`\
`      ``}`\
`    ``}`\
`    ``out`\
`  ``}`\
`  ``psi_names`` ``<-`` ``pair_names``(``"psi"``)`\
`  ``tau_names`` ``<-`` ``pair_names``(``"tau_kappa"``)`\
`  ``beta_names`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`\
`    `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"beta_"``, `[`rep`](https://rdrr.io/r/base/rep.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``, each ``=`` ``k``)``, ``"_"``, `[`rep`](https://rdrr.io/r/base/rep.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``, times ``=`` ``k``)``)``,`\
`    nrow ``=`` ``k``,`\
`    byrow ``=`` ``TRUE`\
`  ``)`\
`  ``delta_i_names`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"delta_"``, `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``, ``"_I"``)`\
`  ``delta_p_names`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"delta_"``, `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``, ``"_P"``)`\
\
`  ``build_matrix`` ``<-`` ``function``(``names_matrix``, ``estimates``)`` ``{`\
`    ``out`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(``estimates``[``names_matrix``]``, nrow ``=`` ``k``, ncol ``=`` ``k``)`\
`    `[`dimnames`](https://rdrr.io/r/base/dimnames.html)`(``out``)`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``observed``, ``observed``)`\
`    ``out`\
`  ``}`\
\
`  ``stationary_cov`` ``<-`` ``function``(``b``, ``psi``)`` ``{`\
`    ``vec_psi`` ``<-`` `[`as.vector`](https://rdrr.io/r/base/vector.html)`(``psi``)`\
`    ``sol`` ``<-`` `[`solve`](https://rdrr.io/r/base/solve.html)`(`[`diag`](https://rdrr.io/r/base/diag.html)`(``k`` ``*`` ``k``)`` ``-`` `[`kronecker`](https://rdrr.io/r/base/kronecker.html)`(``b``, ``b``)``, ``vec_psi``)`\
`    ``out`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(``sol``, nrow ``=`` ``k``, ncol ``=`` ``k``)`\
`    ``(``out`` ``+`` `[`t`](https://rdrr.io/r/base/t.html)`(``out``)``)`` ``/`` ``2`\
`  ``}`\
\
`  ``is_pd`` ``<-`` ``function``(``x``)`` ``{`\
`    `[`all`](https://rdrr.io/r/base/all.html)`(`[`eigen`](https://rdrr.io/r/base/eigen.html)`(``x``, symmetric ``=`` ``TRUE``, only.values ``=`` ``TRUE``)``$``values`` ``>`` ``0``)`\
`  ``}`\
\
`  ``## Delta-method SE and CI of g(theta) using a numerical gradient.`\
`  ``delta_method`` ``<-`` ``function``(``g``, ``theta``, ``v_sub``, ``step`` ``=`` ``1e-6``)`` ``{`\
`    ``est`` ``<-`` ``g``(``theta``)`\
`    ``grad`` ``<-`` `[`vapply`](https://rdrr.io/r/base/lapply.html)`(`\
`      X ``=`` `[`seq_along`](https://rdrr.io/r/base/seq.html)`(``theta``)``,`\
`      FUN ``=`` ``function``(``i``)`` ``{`\
`        ``up`` ``<-`` ``theta`\
`        ``dn`` ``<-`` ``theta`\
`        ``h`` ``<-`` ``step`` ``*`` `[`max`](https://rdrr.io/r/base/Extremes.html)`(``1``, `[`abs`](https://rdrr.io/r/base/MathFun.html)`(``theta``[``i``]``)``)`\
`        ``up``[``i``]`` ``<-`` ``up``[``i``]`` ``+`` ``h`\
`        ``dn``[``i``]`` ``<-`` ``dn``[``i``]`` ``-`` ``h`\
`        ``(``g``(``up``)`` ``-`` ``g``(``dn``)``)`` ``/`` ``(``2`` ``*`` ``h``)`\
`      ``}``,`\
`      FUN.VALUE ``=`` `[`numeric`](https://rdrr.io/r/base/numeric.html)`(``1``)`\
`    ``)`\
`    ``se`` ``<-`` `[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(`[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(`[`t`](https://rdrr.io/r/base/t.html)`(``grad``)`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` ``v_sub`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` ``grad``)``)`\
`    `[`c`](https://rdrr.io/r/base/c.html)`(``estimate ``=`` ``est``, se ``=`` ``se``, lower ``=`` ``est`` ``-`` ``z_crit`` ``*`` ``se``, upper ``=`` ``est`` ``+`` ``z_crit`` ``*`` ``se``)`\
`  ``}`\
\
`  ``## -- A2: Sigma_u and Psi with SEs/CIs, correlations -----------------------`\
`  ``cov_table`` ``<-`` ``function``(``names_matrix``, ``label``)`` ``{`\
`    ``rows`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``)`\
`    ``for`` ``(``r`` ``in`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``)`` ``{`\
`      ``for`` ``(``c`` ``in`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``r``)``)`` ``{`\
`        ``nm`` ``<-`` ``names_matrix``[``r``, ``c``]`\
`        ``est`` ``<-`` ``coef_phase``[[``nm``]``]`\
`        ``se`` ``<-`` `[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(``v_phase``[``nm``, ``nm``]``)`\
`        ``rows``[[`[`length`](https://rdrr.io/r/base/length.html)`(``rows``)`` ``+`` ``1L``]``]`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`          matrix ``=`` ``label``,`\
`          row ``=`` ``observed``[``r``]``,`\
`          column ``=`` ``observed``[``c``]``,`\
`          parameter ``=`` ``nm``,`\
`          estimate ``=`` ``est``,`\
`          se ``=`` ``se``,`\
`          lower_95 ``=`` ``est`` ``-`` ``z_crit`` ``*`` ``se``,`\
`          upper_95 ``=`` ``est`` ``+`` ``z_crit`` ``*`` ``se``,`\
`          p_value ``=`` ``2`` ``*`` ``stats``::`[`pnorm`](https://rdrr.io/r/stats/Normal.html)`(``-`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``est`` ``/`` ``se``)``)``,`\
`          stringsAsFactors ``=`` ``FALSE`\
`        ``)`\
`      ``}`\
`    ``}`\
`    `[`do.call`](https://rdrr.io/r/base/do.call.html)`(``what ``=`` ``rbind``, args ``=`` ``rows``)`\
`  ``}`\
\
`  ``cor_table`` ``<-`` ``function``(``names_matrix``, ``label``)`` ``{`\
`    ``sel`` ``<-`` `[`unique`](https://rdrr.io/r/base/unique.html)`(`[`as.vector`](https://rdrr.io/r/base/vector.html)`(``names_matrix``)``)`\
`    ``theta`` ``<-`` ``coef_phase``[``sel``]`\
`    ``v_sub`` ``<-`` ``v_phase``[``sel``, ``sel``, drop ``=`` ``FALSE``]`\
`    ``rows`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``)`\
`    ``for`` ``(``r`` ``in`` ``2``:``k``)`` ``{`\
`      ``for`` ``(``c`` ``in`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``r`` ``-`` ``1L``)``)`` ``{`\
`        ``g`` ``<-`` ``function``(``par``)`` ``{`\
`          ``cov_value`` ``<-`` ``par``[[``names_matrix``[``r``, ``c``]``]``]`\
`          ``cov_value`` ``/`` `[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(``par``[[``names_matrix``[``r``, ``r``]``]``]`` ``*`` ``par``[[``names_matrix``[``c``, ``c``]``]``]``)`\
`        ``}`\
`        ``dm`` ``<-`` ``delta_method``(``g ``=`` ``g``, theta ``=`` ``theta``, v_sub ``=`` ``v_sub``)`\
`        ``## Fisher z interval keeps the CI inside (-1, 1).`\
`        ``fz`` ``<-`` `[`atanh`](https://rdrr.io/r/base/Hyperbolic.html)`(``dm``[[``"estimate"``]``]``)`\
`        ``fz_se`` ``<-`` ``dm``[[``"se"``]``]`` ``/`` ``(``1`` ``-`` ``dm``[[``"estimate"``]``]``^``2``)`\
`        ``rows``[[`[`length`](https://rdrr.io/r/base/length.html)`(``rows``)`` ``+`` ``1L``]``]`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`          matrix ``=`` ``label``,`\
`          row ``=`` ``observed``[``r``]``,`\
`          column ``=`` ``observed``[``c``]``,`\
`          estimate ``=`` ``dm``[[``"estimate"``]``]``,`\
`          se ``=`` ``dm``[[``"se"``]``]``,`\
`          lower_95 ``=`` `[`tanh`](https://rdrr.io/r/base/Hyperbolic.html)`(``fz`` ``-`` ``z_crit`` ``*`` ``fz_se``)``,`\
`          upper_95 ``=`` `[`tanh`](https://rdrr.io/r/base/Hyperbolic.html)`(``fz`` ``+`` ``z_crit`` ``*`` ``fz_se``)``,`\
`          stringsAsFactors ``=`` ``FALSE`\
`        ``)`\
`      ``}`\
`    ``}`\
`    `[`do.call`](https://rdrr.io/r/base/do.call.html)`(``what ``=`` ``rbind``, args ``=`` ``rows``)`\
`  ``}`\
\
`  ``table_covariances`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(`\
`    ``cov_table``(``names_matrix ``=`` ``tau_names``, label ``=`` ``"Sigma_u"``)``,`\
`    ``cov_table``(``names_matrix ``=`` ``psi_names``, label ``=`` ``"Psi"``)`\
`  ``)`\
`  ``table_correlations`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(`\
`    ``cor_table``(``names_matrix ``=`` ``tau_names``, label ``=`` ``"Sigma_u"``)``,`\
`    ``cor_table``(``names_matrix ``=`` ``psi_names``, label ``=`` ``"Psi"``)`\
`  ``)`\
\
`  ``## -- Monte Carlo draws (A3, A4) -------------------------------------------`\
`  ``mc_names`` ``<-`` `[`unique`](https://rdrr.io/r/base/unique.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(`\
`    `[`as.vector`](https://rdrr.io/r/base/vector.html)`(``beta_names``)``, `[`as.vector`](https://rdrr.io/r/base/vector.html)`(``psi_names``)``, `[`as.vector`](https://rdrr.io/r/base/vector.html)`(``tau_names``)``,`\
`    ``delta_i_names``, ``delta_p_names`\
`  ``)``)`\
`  ``mc_mean`` ``<-`` ``coef_phase``[``mc_names``]`\
`  ``mc_v`` ``<-`` ``v_phase``[``mc_names``, ``mc_names``, drop ``=`` ``FALSE``]`\
`  ``mc_v`` ``<-`` ``(``mc_v`` ``+`` `[`t`](https://rdrr.io/r/base/t.html)`(``mc_v``)``)`` ``/`` ``2`\
`  ``mc_root`` ``<-`` `[`chol`](https://rdrr.io/r/base/chol.html)`(``mc_v``)`\
`  `[`set.seed`](https://rdrr.io/r/base/Random.html)`(``seed``)`\
`  ``z_draws`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(``stats``::`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``n_draws`` ``*`` `[`length`](https://rdrr.io/r/base/length.html)`(``mc_names``)``)``, nrow ``=`` ``n_draws``)`\
`  ``draws`` ``<-`` `[`sweep`](https://rdrr.io/r/base/sweep.html)`(``z_draws`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` ``mc_root``, ``2``, ``mc_mean``, ``"+"``)`\
`  `[`colnames`](https://rdrr.io/r/base/colnames.html)`(``draws``)`` ``<-`` ``mc_names`\
\
`  ``## Phase proportions of analyzed person-days, per process.`\
`  ``dat`` ``<-`` ``fit_phase``$``data`\
`  ``phase_share`` ``<-`` `[`vapply`](https://rdrr.io/r/base/lapply.html)`(`\
`    X ``=`` ``observed``,`\
`    FUN ``=`` ``function``(``v``)`` ``{`\
`      ``keep`` ``<-`` ``!`[`is.na`](https://rdrr.io/r/base/NA.html)`(``dat``[[``v``]``]``)`` ``&`` ``!`[`is.na`](https://rdrr.io/r/base/NA.html)`(``dat``$``PHASE``)`\
`      `[`c`](https://rdrr.io/r/base/c.html)`(`\
`        I ``=`` `[`mean`](https://rdrr.io/r/base/mean.html)`(``dat``$``PHASE``[``keep``]`` ``==`` ``"intervention"``)``,`\
`        P ``=`` `[`mean`](https://rdrr.io/r/base/mean.html)`(``dat``$``PHASE``[``keep``]`` ``==`` ``"post"``)`\
`      ``)`\
`    ``}``,`\
`    FUN.VALUE ``=`` `[`numeric`](https://rdrr.io/r/base/numeric.html)`(``2``)`\
`  ``)`\
\
`  ``summarize_draws`` ``<-`` ``function``(``x``)`` ``{`\
`    `[`c`](https://rdrr.io/r/base/c.html)`(`\
`      estimate ``=`` ``NA_real_``,`\
`      lower_95 ``=`` `[`unname`](https://rdrr.io/r/base/unname.html)`(``stats``::`[`quantile`](https://rdrr.io/r/stats/quantile.html)`(``x``, probs ``=`` ``(``1`` ``-`` ``level``)`` ``/`` ``2``, na.rm ``=`` ``TRUE``)``)``,`\
`      upper_95 ``=`` `[`unname`](https://rdrr.io/r/base/unname.html)`(``stats``::`[`quantile`](https://rdrr.io/r/stats/quantile.html)`(``x``, probs ``=`` ``1`` ``-`` ``(``1`` ``-`` ``level``)`` ``/`` ``2``, na.rm ``=`` ``TRUE``)``)`\
`    ``)`\
`  ``}`\
\
`  ``point`` ``<-`` ``function``(``par``)`` ``{`\
`    ``b`` ``<-`` ``build_matrix``(``beta_names``, ``par``)`\
`    ``psi`` ``<-`` ``build_matrix``(``psi_names``, ``par``)`\
`    ``ok`` ``<-`` `[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`Mod`](https://rdrr.io/r/base/complex.html)`(`[`eigen`](https://rdrr.io/r/base/eigen.html)`(``b``, only.values ``=`` ``TRUE``)``$``values``)``)`` ``<`` ``1`` ``&&`` ``is_pd``(``psi``)`\
`    ``if`` ``(``!``ok``)`` ``{`\
`      `[`return`](https://rdrr.io/r/base/function.html)`(``NULL``)`\
`    ``}`\
`    ``sigma_z`` ``<-`` ``stationary_cov``(``b ``=`` ``b``, psi ``=`` ``psi``)`\
`    ``sd_z`` ``<-`` `[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(`[`diag`](https://rdrr.io/r/base/diag.html)`(``sigma_z``)``)`\
`    ``irf`` ``<-`` `[`array`](https://rdrr.io/r/base/array.html)`(`\
`      ``NA_real_``,`\
`      dim ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``horizon`` ``+`` ``1L``, ``k``, ``k``)``,`\
`      dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``h ``=`` ``0``:``horizon``, response ``=`` ``observed``, shock ``=`` ``observed``)`\
`    ``)`\
`    ``irf_unit`` ``<-`` ``irf`\
`    ``power`` ``<-`` `[`diag`](https://rdrr.io/r/base/diag.html)`(``k``)`\
`    ``for`` ``(``h`` ``in`` ``0``:``horizon``)`` ``{`\
`      ``for`` ``(``j`` ``in`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``)`` ``{`\
`        ``irf``[``h`` ``+`` ``1L``, , ``j``]`` ``<-`` ``(``power`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` ``(`[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(``psi``[``j``, ``j``]``)`` ``*`` `[`diag`](https://rdrr.io/r/base/diag.html)`(``k``)``[``, ``j``]``)``)`\
`        ``irf_unit``[``h`` ``+`` ``1L``, , ``j``]`` ``<-`` ``power`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` `[`diag`](https://rdrr.io/r/base/diag.html)`(``k``)``[``, ``j``]`\
`      ``}`\
`      ``power`` ``<-`` ``b`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` ``power`\
`    ``}`\
`    ``cumulative_7`` ``<-`` `[`apply`](https://rdrr.io/r/base/apply.html)`(``irf_unit``[``2``:``8``, , , drop ``=`` ``FALSE``]``, `[`c`](https://rdrr.io/r/base/c.html)`(``2``, ``3``)``, ``sum``)`\
`    ``spectral_radius`` ``<-`` `[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`Mod`](https://rdrr.io/r/base/complex.html)`(`[`eigen`](https://rdrr.io/r/base/eigen.html)`(``b``, only.values ``=`` ``TRUE``)``$``values``)``)`\
`    ``std_cr`` ``<-`` ``b`` ``*`` `[`outer`](https://rdrr.io/r/base/outer.html)`(``1`` ``/`` ``sd_z``, ``sd_z``)`\
`    ``half_life`` ``<-`` `[`log`](https://rdrr.io/r/base/Log.html)`(``0.5``)`` ``/`` `[`log`](https://rdrr.io/r/base/Log.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`diag`](https://rdrr.io/r/base/diag.html)`(``b``)``)``)`\
`    ``half_life``[`[`diag`](https://rdrr.io/r/base/diag.html)`(``b``)`` ``<=`` ``0``]`` ``<-`` ``NA_real_`\
`    ``vd`` ``<-`` `[`vapply`](https://rdrr.io/r/base/lapply.html)`(`\
`      X ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``,`\
`      FUN ``=`` ``function``(``j``)`` ``{`\
`        ``d_i`` ``<-`` ``par``[[``delta_i_names``[``j``]``]``]`\
`        ``d_p`` ``<-`` ``par``[[``delta_p_names``[``j``]``]``]`\
`        ``p_i`` ``<-`` ``phase_share``[``"I"``, ``j``]`\
`        ``p_p`` ``<-`` ``phase_share``[``"P"``, ``j``]`\
`        ``between`` ``<-`` ``par``[[``tau_names``[``j``, ``j``]``]``]`\
`        ``phase`` ``<-`` ``p_i`` ``*`` ``d_i``^``2`` ``+`` ``p_p`` ``*`` ``d_p``^``2`` ``-`` ``(``p_i`` ``*`` ``d_i`` ``+`` ``p_p`` ``*`` ``d_p``)``^``2`\
`        ``daily`` ``<-`` ``sigma_z``[``j``, ``j``]`\
`        `[`c`](https://rdrr.io/r/base/c.html)`(``between ``=`` ``between``, study_phase ``=`` ``phase``, daily ``=`` ``daily``)`\
`      ``}``,`\
`      FUN.VALUE ``=`` `[`numeric`](https://rdrr.io/r/base/numeric.html)`(``3``)`\
`    ``)`\
`    `[`colnames`](https://rdrr.io/r/base/colnames.html)`(``vd``)`` ``<-`` ``observed`\
`    `[`list`](https://rdrr.io/r/base/list.html)`(`\
`      irf ``=`` ``irf``, irf_unit ``=`` ``irf_unit``, cumulative_7 ``=`` ``cumulative_7``,`\
`      spectral_radius ``=`` ``spectral_radius``, std_cr ``=`` ``std_cr``,`\
`      half_life ``=`` ``half_life``, vd ``=`` ``vd``, sd_z ``=`` ``sd_z``, sigma_z ``=`` ``sigma_z`\
`    ``)`\
`  ``}`\
\
`  ``est_point`` ``<-`` ``point``(``par ``=`` ``coef_phase``)`\
`  ``if`` ``(`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``est_point``)``)`` ``{`\
`    `[`stop`](https://rdrr.io/r/base/stop.html)`(``"The point estimate is unstable or Psi is not positive definite."``)`\
`  ``}`\
\
`  ``draw_results`` ``<-`` `[`lapply`](https://rdrr.io/r/base/lapply.html)`(`\
`    X ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``n_draws``)``,`\
`    FUN ``=`` ``function``(``i``)`` ``{`\
`      ``point``(``par ``=`` ``draws``[``i``, ``]``)`\
`    ``}`\
`  ``)`\
`  ``n_ok`` ``<-`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``!`[`vapply`](https://rdrr.io/r/base/lapply.html)`(``X ``=`` ``draw_results``, FUN ``=`` ``is.null``, FUN.VALUE ``=`` `[`logical`](https://rdrr.io/r/base/logical.html)`(``1``)``)``)`\
`  ``draw_results`` ``<-`` ``draw_results``[``!`[`vapply`](https://rdrr.io/r/base/lapply.html)`(``X ``=`` ``draw_results``, FUN ``=`` ``is.null``, FUN.VALUE ``=`` `[`logical`](https://rdrr.io/r/base/logical.html)`(``1``)``)``]`\
\
`  ``stack`` ``<-`` ``function``(``extract``)`` ``{`\
`    `[`simplify2array`](https://rdrr.io/r/base/lapply.html)`(`[`lapply`](https://rdrr.io/r/base/lapply.html)`(``X ``=`` ``draw_results``, FUN ``=`` ``extract``)``)`\
`  ``}`\
`  ``band`` ``<-`` ``function``(``arr``, ``est``)`` ``{`\
`    ``lo`` ``<-`` `[`apply`](https://rdrr.io/r/base/apply.html)`(``arr``, `[`seq_along`](https://rdrr.io/r/base/seq.html)`(`[`dim`](https://rdrr.io/r/base/dim.html)`(``arr``)``)``[``-`[`length`](https://rdrr.io/r/base/length.html)`(`[`dim`](https://rdrr.io/r/base/dim.html)`(``arr``)``)``]``, ``stats``::`[`quantile`](https://rdrr.io/r/stats/quantile.html)`,`\
`      probs ``=`` ``(``1`` ``-`` ``level``)`` ``/`` ``2``, na.rm ``=`` ``TRUE`\
`    ``)`\
`    ``hi`` ``<-`` `[`apply`](https://rdrr.io/r/base/apply.html)`(``arr``, `[`seq_along`](https://rdrr.io/r/base/seq.html)`(`[`dim`](https://rdrr.io/r/base/dim.html)`(``arr``)``)``[``-`[`length`](https://rdrr.io/r/base/length.html)`(`[`dim`](https://rdrr.io/r/base/dim.html)`(``arr``)``)``]``, ``stats``::`[`quantile`](https://rdrr.io/r/stats/quantile.html)`,`\
`      probs ``=`` ``1`` ``-`` ``(``1`` ``-`` ``level``)`` ``/`` ``2``, na.rm ``=`` ``TRUE`\
`    ``)`\
`    `[`list`](https://rdrr.io/r/base/list.html)`(``estimate ``=`` ``est``, lower_95 ``=`` ``lo``, upper_95 ``=`` ``hi``)`\
`  ``}`\
\
`  ``irf_band`` ``<-`` ``band``(``arr ``=`` `[`stack`](https://rdrr.io/r/utils/stack.html)`(``function``(``x``)`` ``x``$``irf``)``, est ``=`` ``est_point``$``irf``)`\
`  ``irf_unit_band`` ``<-`` ``band``(``arr ``=`` `[`stack`](https://rdrr.io/r/utils/stack.html)`(``function``(``x``)`` ``x``$``irf_unit``)``, est ``=`` ``est_point``$``irf_unit``)`\
`  ``cumulative_7_band`` ``<-`` ``band``(``arr ``=`` `[`stack`](https://rdrr.io/r/utils/stack.html)`(``function``(``x``)`` ``x``$``cumulative_7``)``, est ``=`` ``est_point``$``cumulative_7``)`\
`  ``rho_draws`` ``<-`` `[`vapply`](https://rdrr.io/r/base/lapply.html)`(``X ``=`` ``draw_results``, FUN ``=`` ``function``(``x``)`` ``x``$``spectral_radius``, FUN.VALUE ``=`` `[`numeric`](https://rdrr.io/r/base/numeric.html)`(``1``)``)`\
`  ``spectral_radius_band`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(`\
`    estimate ``=`` ``est_point``$``spectral_radius``,`\
`    lower_95 ``=`` `[`unname`](https://rdrr.io/r/base/unname.html)`(``stats``::`[`quantile`](https://rdrr.io/r/stats/quantile.html)`(``rho_draws``, probs ``=`` ``(``1`` ``-`` ``level``)`` ``/`` ``2``)``)``,`\
`    upper_95 ``=`` `[`unname`](https://rdrr.io/r/base/unname.html)`(``stats``::`[`quantile`](https://rdrr.io/r/stats/quantile.html)`(``rho_draws``, probs ``=`` ``1`` ``-`` ``(``1`` ``-`` ``level``)`` ``/`` ``2``)``)`\
`  ``)`\
`  ``std_cr_band`` ``<-`` ``band``(``arr ``=`` `[`stack`](https://rdrr.io/r/utils/stack.html)`(``function``(``x``)`` ``x``$``std_cr``)``, est ``=`` ``est_point``$``std_cr``)`\
`  ``half_life_band`` ``<-`` ``band``(``arr ``=`` `[`stack`](https://rdrr.io/r/utils/stack.html)`(``function``(``x``)`` ``x``$``half_life``)``, est ``=`` ``est_point``$``half_life``)`\
\
`  ``## A4 shares: share = component / (between + study phase + daily).`\
`  ``share`` ``<-`` ``function``(``vd``)`` ``{`\
`    `[`sweep`](https://rdrr.io/r/base/sweep.html)`(``vd``, ``2``, `[`colSums`](https://rdrr.io/r/base/colSums.html)`(``vd``)``, ``"/"``)`\
`  ``}`\
`  ``share_draws`` ``<-`` `[`stack`](https://rdrr.io/r/utils/stack.html)`(``function``(``x``)`` ``share``(``x``$``vd``)``)`\
`  ``share_band`` ``<-`` ``band``(``arr ``=`` ``share_draws``, est ``=`` ``share``(``est_point``$``vd``)``)`\
`  ``variance_band`` ``<-`` ``band``(``arr ``=`` `[`stack`](https://rdrr.io/r/utils/stack.html)`(``function``(``x``)`` ``x``$``vd``)``, est ``=`` ``est_point``$``vd``)`\
\
`  ``## -- A6: exact p values and BH ----------------------------------------------`\
`  ``cross_beta`` ``<-`` `[`setdiff`](https://rdrr.io/r/base/sets.html)`(`[`as.vector`](https://rdrr.io/r/base/vector.html)`(`[`t`](https://rdrr.io/r/base/t.html)`(``beta_names``)``)``, `[`diag`](https://rdrr.io/r/base/diag.html)`(``beta_names``)``)`\
`  ``adjust_family`` ``<-`` ``function``(``par_names``, ``label``)`` ``{`\
`    ``est`` ``<-`` ``coef_phase``[``par_names``]`\
`    ``se`` ``<-`` `[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(`[`diag`](https://rdrr.io/r/base/diag.html)`(``v_phase``[``par_names``, ``par_names``, drop ``=`` ``FALSE``]``)``)`\
`    ``p`` ``<-`` ``2`` ``*`` ``stats``::`[`pnorm`](https://rdrr.io/r/stats/Normal.html)`(``-`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``est`` ``/`` ``se``)``)`\
`    `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`      family ``=`` ``label``,`\
`      parameter ``=`` ``par_names``,`\
`      estimate ``=`` `[`unname`](https://rdrr.io/r/base/unname.html)`(``est``)``,`\
`      se ``=`` `[`unname`](https://rdrr.io/r/base/unname.html)`(``se``)``,`\
`      lower_95 ``=`` `[`unname`](https://rdrr.io/r/base/unname.html)`(``est`` ``-`` ``z_crit`` ``*`` ``se``)``,`\
`      upper_95 ``=`` `[`unname`](https://rdrr.io/r/base/unname.html)`(``est`` ``+`` ``z_crit`` ``*`` ``se``)``,`\
`      z ``=`` `[`unname`](https://rdrr.io/r/base/unname.html)`(``est`` ``/`` ``se``)``,`\
`      p_exact ``=`` `[`unname`](https://rdrr.io/r/base/unname.html)`(``p``)``,`\
`      p_bh ``=`` ``stats``::`[`p.adjust`](https://rdrr.io/r/stats/p.adjust.html)`(``p ``=`` ``p``, method ``=`` ``"BH"``)``,`\
`      stringsAsFactors ``=`` ``FALSE`\
`    ``)`\
`  ``}`\
`  ``table_adjusted`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(`\
`    ``adjust_family``(``par_names ``=`` ``cross_beta``, label ``=`` ``"CR paths (12)"``)``,`\
`    ``adjust_family``(``par_names ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``delta_i_names``, ``delta_p_names``)``, label ``=`` ``"Phase shifts (8)"``)``,`\
`    ``adjust_family``(``par_names ``=`` `[`diag`](https://rdrr.io/r/base/diag.html)`(``beta_names``)``, label ``=`` ``"AR paths (4)"``)`\
`  ``)`\
\
`  ``## -- A1: static versus phase-specific -------------------------------------`\
`  ``table_a1`` ``<-`` ``NULL`\
`  ``table_b_side`` ``<-`` ``NULL`\
`  ``if`` ``(``!`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``fit_static``)``)`` ``{`\
`    ``n_obs`` ``<-`` `[`sum`](https://rdrr.io/r/base/sum.html)`(`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``!`[`is.na`](https://rdrr.io/r/base/NA.html)`(`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``fit_phase``$``data``[``observed``]``)``)``)`` ``>`` ``0L``)`\
`    ``same_rows`` ``<-`` `[`identical`](https://rdrr.io/r/base/identical.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``fit_static``$``data``)``, `[`nrow`](https://rdrr.io/r/base/nrow.html)`(``fit_phase``$``data``)``)`\
`    ``nll_s`` ``<-`` ``fit_static``$``final_neg_log_likelihood`\
`    ``nll_p`` ``<-`` ``fit_phase``$``final_neg_log_likelihood`\
`    ``k_s`` ``<-`` ``fit_static``$``number_free_parameters`\
`    ``k_p`` ``<-`` ``fit_phase``$``number_free_parameters`\
`    ``lrt`` ``<-`` ``2`` ``*`` ``(``nll_s`` ``-`` ``nll_p``)`\
`    ``table_a1`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`      model ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"static"``, ``"phase_specific"``)``,`\
`      neg_log_likelihood ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``nll_s``, ``nll_p``)``,`\
`      n_parameters ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``k_s``, ``k_p``)``,`\
`      AIC ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2`` ``*`` ``nll_s`` ``+`` ``2`` ``*`` ``k_s``, ``2`` ``*`` ``nll_p`` ``+`` ``2`` ``*`` ``k_p``)``,`\
`      BIC ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2`` ``*`` ``nll_s`` ``+`` ``k_s`` ``*`` `[`log`](https://rdrr.io/r/base/Log.html)`(``n_obs``)``, ``2`` ``*`` ``nll_p`` ``+`` ``k_p`` ``*`` `[`log`](https://rdrr.io/r/base/Log.html)`(``n_obs``)``)``,`\
`      same_data_rows ``=`` ``same_rows``,`\
`      lrt_chisq ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``NA_real_``, ``lrt``)``,`\
`      lrt_df ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``NA_real_``, ``k_p`` ``-`` ``k_s``)``,`\
`      lrt_p ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``NA_real_``, ``stats``::`[`pchisq`](https://rdrr.io/r/stats/Chisquare.html)`(``q ``=`` ``lrt``, df ``=`` ``k_p`` ``-`` ``k_s``, lower.tail ``=`` ``FALSE``)``)``,`\
`      stringsAsFactors ``=`` ``FALSE`\
`    ``)`\
`    ``coef_s`` ``<-`` ``fit_static``$``coefficients`\
`    ``v_s`` ``<-`` ``fit_static``$``parameter_diagnostics``$``vcov`\
`    ``b_names`` ``<-`` `[`as.vector`](https://rdrr.io/r/base/vector.html)`(`[`t`](https://rdrr.io/r/base/t.html)`(``beta_names``)``)`\
`    ``table_b_side`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`      parameter ``=`` ``b_names``,`\
`      static ``=`` `[`unname`](https://rdrr.io/r/base/unname.html)`(``coef_s``[``b_names``]``)``,`\
`      static_se ``=`` `[`unname`](https://rdrr.io/r/base/unname.html)`(`[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(`[`diag`](https://rdrr.io/r/base/diag.html)`(``v_s``[``b_names``, ``b_names``]``)``)``)``,`\
`      phase_specific ``=`` `[`unname`](https://rdrr.io/r/base/unname.html)`(``coef_phase``[``b_names``]``)``,`\
`      phase_se ``=`` `[`unname`](https://rdrr.io/r/base/unname.html)`(`[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(`[`diag`](https://rdrr.io/r/base/diag.html)`(``v_phase``[``b_names``, ``b_names``]``)``)``)``,`\
`      stringsAsFactors ``=`` ``FALSE`\
`    ``)`\
`    ``table_b_side``$``difference`` ``<-`` ``table_b_side``$``static`` ``-`` ``table_b_side``$``phase_specific`\
`    ``table_a1_spectral`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(`\
`      static ``=`` ``fit_static``$``spectral_radius_B``,`\
`      phase_specific ``=`` ``fit_phase``$``spectral_radius_B`\
`    ``)`\
`  ``}`` ``else`` ``{`\
`    ``table_a1_spectral`` ``<-`` ``NULL`\
`  ``}`\
\
`  ``results`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(`\
`    created ``=`` `[`Sys.time`](https://rdrr.io/r/base/Sys.time.html)`(``)``,`\
`    settings ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(`\
`      n_draws ``=`` ``n_draws``, n_draws_used ``=`` ``n_ok``, seed ``=`` ``seed``,`\
`      horizon ``=`` ``horizon``, level ``=`` ``level`\
`    ``)``,`\
`    observed ``=`` ``observed``,`\
`    A1_model_comparison ``=`` ``table_a1``,`\
`    A1_spectral_radius ``=`` ``table_a1_spectral``,`\
`    A1_B_side_by_side ``=`` ``table_b_side``,`\
`    A2_covariances ``=`` ``table_covariances``,`\
`    A2_correlations ``=`` ``table_correlations``,`\
`    A3_impulse_response ``=`` ``irf_band``,`\
`    A3_impulse_response_unit ``=`` ``irf_unit_band``,`\
`    A3_cumulative_7day_unit ``=`` ``cumulative_7_band``,`\
`    A3_spectral_radius ``=`` ``spectral_radius_band``,`\
`    A3_standardized_cr ``=`` ``std_cr_band``,`\
`    A3_half_life ``=`` ``half_life_band``,`\
`    A4_variance_components ``=`` ``variance_band``,`\
`    A4_variance_shares ``=`` ``share_band``,`\
`    A6_adjusted_p ``=`` ``table_adjusted`\
`  ``)`\
\
`  ``output`` ``<-`` ``set_point_save_derived``(``results ``=`` ``results``, root ``=`` ``root``)`\
`  `[`message`](https://rdrr.io/r/base/message.html)`(``"Saved: "``, ``output``, ``" ("``, ``n_ok``, ``" of "``, ``n_draws``, ``" Monte Carlo draws usable)"``)`\
\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``table_a1``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``table_adjusted``, digits ``=`` ``3``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``share_band``$``estimate``, digits ``=`` ``3``)`\
\
`  `[`invisible`](https://rdrr.io/r/base/invisible.html)`(``results``)`\
`}`\
\
`data_analysis_revision_derived``(``)`\
[`rm`](https://rdrr.io/r/base/rm.html)`(``data_analysis_revision_derived``)`

## Impulse-Response Figure

`.setup/data-analysis/data-analysis-007-impulse-response-figure.R`

Draws the response over the following days to a deviation of one scale
point in the predictor, with 95% Monte Carlo bands, from the output of
the derived-quantities script.

\
`# Impulse-response figure for the EMO-2026-2640 revision (Reviewer 2, point 9).`\
`# Reads the Monte Carlo bands written by data-analysis-006 and draws the`\
`# next-day-onward response of the focal pairs to a one-unit deviation (one`\
`# response category or scale point) in the predictor, with 95% Monte Carlo bands.`\
`data_analysis_impulse_response_figure`` ``<-`` ``function``(``horizon`` ``=`` ``10L``)`` ``{`\
`  ``root`` ``<-`` ``rprojroot``::`[`is_rstudio_project`](https://rprojroot.r-lib.org/reference/criteria.html)\
`  `[`source`](https://rdrr.io/r/base/source.html)`(``root``$``find_file``(``".setup"``, ``"data-analysis"``, ``"data-analysis-results-io.R"``)``)`\
`  ``results`` ``<-`` ``set_point_read_derived``(``root ``=`` ``root``)`\
`  ``unit`` ``<-`` ``results``$``A3_impulse_response_unit`\
`  ``if`` ``(`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``unit``)``)`` ``{`\
`    `[`message`](https://rdrr.io/r/base/message.html)`(``"Skipped: no derived results (script 006)."``)`\
`    `[`return`](https://rdrr.io/r/base/function.html)`(`[`invisible`](https://rdrr.io/r/base/invisible.html)`(``NULL``)``)`\
`  ``}`\
`  ``panels`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(`\
`    `[`list`](https://rdrr.io/r/base/list.html)`(`\
`      response ``=`` ``"PE10"``, shock ``=`` ``"DAILYMED_INF"``,`\
`      title ``=`` ``"(a) Practice to positive emotions"``, ylab ``=`` ``"Positive emotions"`\
`    ``)``,`\
`    `[`list`](https://rdrr.io/r/base/list.html)`(`\
`      response ``=`` ``"NE10"``, shock ``=`` ``"DAILYMED_INF"``,`\
`      title ``=`` ``"(b) Practice to negative emotions"``, ylab ``=`` ``"Negative emotions"`\
`    ``)``,`\
`    `[`list`](https://rdrr.io/r/base/list.html)`(`\
`      response ``=`` ``"DAILYMED_INF"``, shock ``=`` ``"PE10"``,`\
`      title ``=`` ``"(c) Positive emotions to practice"``, ylab ``=`` ``"Informal practice"`\
`    ``)``,`\
`    `[`list`](https://rdrr.io/r/base/list.html)`(`\
`      response ``=`` ``"PE10"``, shock ``=`` ``"NE10"``,`\
`      title ``=`` ``"(d) Negative emotions to positive emotions"``, ylab ``=`` ``"Positive emotions"`\
`    ``)``,`\
`    `[`list`](https://rdrr.io/r/base/list.html)`(`\
`      response ``=`` ``"DAILYINT"``, shock ``=`` ``"NE10"``,`\
`      title ``=`` ``"(e) Negative emotions to social integration"``, ylab ``=`` ``"Social integration"`\
`    ``)`\
`  ``)`\
`  ``output`` ``<-`` ``root``$``find_file``(``".setup"``, ``"latex"``, ``"figures"``, ``"pdf"``)`\
`  ``grDevices``::`[`pdf`](https://rdrr.io/r/grDevices/pdf.html)`(`\
`    file ``=`` `[`file.path`](https://rdrr.io/r/base/file.path.html)`(``output``, ``"emotion-impulse-response.pdf"``)``,`\
`    width ``=`` ``7.5``,`\
`    height ``=`` ``4.6`\
`  ``)`\
`  ``graphics``::`[`par`](https://rdrr.io/r/graphics/par.html)`(``mfrow ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2``, ``3``)``, mar ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``3.6``, ``5.0``, ``2.6``, ``0.8``)``, mgp ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2.3``, ``0.7``, ``0``)``)`\
`  ``days`` ``<-`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``horizon``)`\
`  ``for`` ``(``panel`` ``in`` ``panels``)`` ``{`\
`    ``est`` ``<-`` ``unit``$``estimate``[``days`` ``+`` ``1L``, ``panel``$``response``, ``panel``$``shock``]`\
`    ``lo`` ``<-`` ``unit``$``lower_95``[``days`` ``+`` ``1L``, ``panel``$``response``, ``panel``$``shock``]`\
`    ``hi`` ``<-`` ``unit``$``upper_95``[``days`` ``+`` ``1L``, ``panel``$``response``, ``panel``$``shock``]`\
`    ``graphics``::`[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(`\
`      x ``=`` ``days``, y ``=`` ``est``, type ``=`` ``"n"``, ylim ``=`` `[`range`](https://rdrr.io/r/base/range.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``lo``, ``hi``, ``0``)``)``,`\
`      xlab ``=`` ``"Days after the deviation"``, ylab ``=`` ``"Response (outcome units)"``,`\
`      main ``=`` ``panel``$``title``, cex.main ``=`` ``0.75``, las ``=`` ``1`\
`    ``)`\
`    ``graphics``::`[`polygon`](https://rdrr.io/r/graphics/polygon.html)`(`\
`      x ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``days``, `[`rev`](https://rdrr.io/r/base/rev.html)`(``days``)``)``, y ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``lo``, `[`rev`](https://rdrr.io/r/base/rev.html)`(``hi``)``)``,`\
`      col ``=`` ``grDevices``::`[`grey`](https://rdrr.io/r/grDevices/gray.html)`(``0.85``)``, border ``=`` ``NA`\
`    ``)`\
`    ``graphics``::`[`abline`](https://rdrr.io/r/graphics/abline.html)`(``h ``=`` ``0``, lty ``=`` ``2``, col ``=`` ``"grey40"``)`\
`    ``graphics``::`[`lines`](https://rdrr.io/r/graphics/lines.html)`(``x ``=`` ``days``, y ``=`` ``est``, lwd ``=`` ``2``)`\
`  ``}`\
`  ``graphics``::`[`plot.new`](https://rdrr.io/r/graphics/frame.html)`(``)`\
`  ``graphics``::`[`text`](https://rdrr.io/r/graphics/text.html)`(`\
`    x ``=`` ``0.5``, y ``=`` ``0.5``, cex ``=`` ``0.8``,`\
`    labels ``=`` `[`paste`](https://rdrr.io/r/base/paste.html)`(`\
`      ``"Lines: estimated response to a one-unit\ndeviation at day 0 in the predictor."``,`\
`      ``"Gray bands: 95% Monte Carlo\nintervals (10,000 draws)."``,`\
`      sep ``=`` ``"\n"`\
`    ``)`\
`  ``)`\
`  ``grDevices``::`[`dev.off`](https://rdrr.io/r/grDevices/dev.html)`(``)`\
`  `[`invisible`](https://rdrr.io/r/base/invisible.html)`(``NULL``)`\
`}`\
`data_analysis_impulse_response_figure``(``)`\
[`rm`](https://rdrr.io/r/base/rm.html)`(``data_analysis_impulse_response_figure``)`

## Supplemental Tables

`.setup/data-analysis/data-analysis-008-supplement-tables.R`

Writes the tables of the supplement as a LaTeX fragment from the derived
quantities.

\
`# LaTeX table fragments for the supplement of the EMO-2026-2640 revision.`\
`# Reads the derived quantities (script 006; skips without them) and writes`\
`# .setup/data-analysis/results/derived/supplement-tables.tex,`\
`# a fragment outside .setup/latex/ (make latex compiles every .tex there).`\
`data_analysis_supplement_tables`` ``<-`` ``function``(``)`` ``{`\
`  ``root`` ``<-`` ``rprojroot``::`[`is_rstudio_project`](https://rprojroot.r-lib.org/reference/criteria.html)\
`  `[`source`](https://rdrr.io/r/base/source.html)`(``root``$``find_file``(``".setup"``, ``"data-analysis"``, ``"data-analysis-results-io.R"``)``)`\
`  ``r`` ``<-`` ``set_point_read_derived``(``root ``=`` ``root``)`\
`  ``if`` ``(`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``r``$``A6_adjusted_p``)``)`` ``{`\
`    `[`message`](https://rdrr.io/r/base/message.html)`(``"Skipped: no derived results (script 006)."``)`\
`    `[`return`](https://rdrr.io/r/base/function.html)`(`[`invisible`](https://rdrr.io/r/base/invisible.html)`(``NULL``)``)`\
`  ``}`\
`  ``labels`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``PE10 ``=`` ``"PE"``, NE10 ``=`` ``"NE"``, DAILYMED_INF ``=`` ``"IMP"``, DAILYINT ``=`` ``"SI"``)`\
`  ``f3`` ``<-`` ``function``(``x``)`` ``{`\
`    ``out`` ``<-`` `[`sprintf`](https://rdrr.io/r/base/sprintf.html)`(``"%.3f"``, ``x``)`\
`    ``out`` ``<-`` `[`sub`](https://rdrr.io/r/base/grep.html)`(``"^(-?)0\\."``, ``"\\1."``, ``out``)`\
`    `[`sub`](https://rdrr.io/r/base/grep.html)`(``"^-"``, ``"$-$"``, ``out``)`\
`  ``}`\
`  ``s3`` ``<-`` ``function``(``x``)`` ``{`\
`    `[`sub`](https://rdrr.io/r/base/grep.html)`(``"^0\\."``, ``"."``, `[`sprintf`](https://rdrr.io/r/base/sprintf.html)`(``"%.3f"``, ``x``)``)`\
`  ``}`\
`  ``f2`` ``<-`` ``function``(``x``)`` ``{`\
`    `[`sub`](https://rdrr.io/r/base/grep.html)`(``"^-"``, ``"$-$"``, `[`sprintf`](https://rdrr.io/r/base/sprintf.html)`(``"%.2f"``, ``x``)``)`\
`  ``}`\
`  ``f1`` ``<-`` ``function``(``x``)`` ``{`\
`    `[`sprintf`](https://rdrr.io/r/base/sprintf.html)`(``"%.1f"``, ``x``)`\
`  ``}`\
`  ``fp`` ``<-`` ``function``(``p``)`` ``{`\
`    `[`vapply`](https://rdrr.io/r/base/lapply.html)`(`\
`      X ``=`` ``p``,`\
`      FUN ``=`` ``function``(``x``)`` ``{`\
`        ``if`` ``(``x`` ``<`` ``1e-300``)`` ``{`\
`          ``"$< 10^{-300}$"`\
`        ``}`` ``else`` ``if`` ``(``x`` ``>=`` ``.001``)`` ``{`\
`          `[`sub`](https://rdrr.io/r/base/grep.html)`(``"^0"``, ``""``, `[`sprintf`](https://rdrr.io/r/base/sprintf.html)`(``"%.3f"``, ``x``)``)`\
`        ``}`` ``else`` ``{`\
`          ``e`` ``<-`` `[`floor`](https://rdrr.io/r/base/Round.html)`(`[`log10`](https://rdrr.io/r/base/Log.html)`(``x``)``)`\
`          `[`sprintf`](https://rdrr.io/r/base/sprintf.html)`(``"$%.1f \\times 10^{%d}$"``, ``x`` ``/`` ``10``^``e``, `[`as.integer`](https://rdrr.io/r/base/integer.html)`(``e``)``)`\
`        ``}`\
`      ``}``,`\
`      FUN.VALUE ``=`` `[`character`](https://rdrr.io/r/base/character.html)`(``1``)`\
`    ``)`\
`  ``}`\
`  ``ci`` ``<-`` ``function``(``lo``, ``hi``, ``fmt`` ``=`` ``f3``)`` ``{`\
`    `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"["``, ``fmt``(``lo``)``, ``", "``, ``fmt``(``hi``)``, ``"]"``)`\
`  ``}`\
`  ``out`` ``<-`` `[`character`](https://rdrr.io/r/base/character.html)`(``0``)`\
`  ``add`` ``<-`` ``function``(``...``)`` ``{`\
`    ``out`` ``<<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``out``, `[`paste0`](https://rdrr.io/r/base/paste.html)`(``...``)``)`\
`  ``}`\
`  ``header`` ``<-`` ``function``(``label``, ``caption``, ``spec``, ``columns``, ``note``)`` ``{`\
`    ``add``(``"\\begin{table}[htbp]"``)`\
`    ``add``(``"\\centering"``)`\
`    ``add``(``"\\caption{"``, ``caption``, ``"}"``)`\
`    ``add``(``"\\label{"``, ``label``, ``"}"``)`\
`    ``add``(``"\\begin{threeparttable}"``)`\
`    ``add``(``"\\begin{tabular}{"``, ``spec``, ``"}"``)`\
`    ``add``(``"\\toprule"``)`\
`    ``add``(``columns``, ``" \\\\"``)`\
`    ``add``(``"\\midrule"``)`\
`    ``note_text`` ``<<-`` ``note`\
`  ``}`\
`  ``footer`` ``<-`` ``function``(``)`` ``{`\
`    ``add``(``"\\bottomrule"``)`\
`    ``add``(``"\\end{tabular}"``)`\
`    ``add``(``"\\begin{tablenotes}[para,flushleft]"``)`\
`    ``add``(``"\\item \\textit{Note.} "``, ``note_text``)`\
`    ``add``(``"\\end{tablenotes}"``)`\
`    ``add``(``"\\end{threeparttable}"``)`\
`    ``add``(``"\\end{table}"``)`\
`    ``add``(``""``)`\
`  ``}`\
\
`  ``## S1: static versus study-phase`\
`  ``a1`` ``<-`` ``r``$``A1_model_comparison`\
`  ``# person-days behind the BIC of script 006: BIC = 2 * nll + k * log(n)`\
`  ``n_obs`` ``<-`` `[`round`](https://rdrr.io/r/base/Round.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(``(``a1``$``BIC``[``2``]`` ``-`` ``2`` ``*`` ``a1``$``neg_log_likelihood``[``2``]``)`` ``/`` ``a1``$``n_parameters``[``2``]``)``)`\
`  ``lrt_p`` ``<-`` ``if`` ``(``a1``$``lrt_p``[``2``]`` ``<`` ``.001``)`` ``"$<.001$"`` ``else`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"$"``, ``s3``(``a1``$``lrt_p``[``2``]``)``, ``"$"``)`\
`  ``header``(`\
`    ``"tab:manEmotionMultipleTimescales-s-comparison"``, ``"Static Versus Study-Phase Set-Point Model"``, ``"lrrrrr"``,`\
`    `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"Model & Parameters & $-\\log L$ & AIC & BIC & $\\chi^2("``, ``a1``$``lrt_df``[``2``]``, ``")$, $p$"``)``,`\
`    `[`paste0`](https://rdrr.io/r/base/paste.html)`(`\
`      ``"BIC uses the "``, `[`format`](https://rdrr.io/r/base/format.html)`(``n_obs``, big.mark ``=`` ``","``)``,`\
`      ``" person-days with at least one observed variable. The static model constrains all study-phase shifts to zero. Spectral radius of $\\boldsymbol{B}$: "``,`\
`      ``f3``(``r``$``A1_spectral_radius``[``"static"``]``)``, ``" (static), "``, ``f3``(``r``$``A1_spectral_radius``[``"phase_specific"``]``)``, ``" (study phase)."`\
`    ``)`\
`  ``)`\
`  ``add``(`\
`    ``"Static & "``, ``a1``$``n_parameters``[``1``]``, ``" & "``, `[`format`](https://rdrr.io/r/base/format.html)`(`[`round`](https://rdrr.io/r/base/Round.html)`(``a1``$``neg_log_likelihood``[``1``]``, ``1``)``, big.mark ``=`` ``","``)``, ``" & "``,`\
`    `[`format`](https://rdrr.io/r/base/format.html)`(`[`round`](https://rdrr.io/r/base/Round.html)`(``a1``$``AIC``[``1``]``)``, big.mark ``=`` ``","``)``, ``" & "``, `[`format`](https://rdrr.io/r/base/format.html)`(`[`round`](https://rdrr.io/r/base/Round.html)`(``a1``$``BIC``[``1``]``)``, big.mark ``=`` ``","``)``, ``" & \\\\"`\
`  ``)`\
`  ``add``(`\
`    ``"Study phase & "``, ``a1``$``n_parameters``[``2``]``, ``" & "``, `[`format`](https://rdrr.io/r/base/format.html)`(`[`round`](https://rdrr.io/r/base/Round.html)`(``a1``$``neg_log_likelihood``[``2``]``, ``1``)``, big.mark ``=`` ``","``)``, ``" & "``,`\
`    `[`format`](https://rdrr.io/r/base/format.html)`(`[`round`](https://rdrr.io/r/base/Round.html)`(``a1``$``AIC``[``2``]``)``, big.mark ``=`` ``","``)``, ``" & "``, `[`format`](https://rdrr.io/r/base/format.html)`(`[`round`](https://rdrr.io/r/base/Round.html)`(``a1``$``BIC``[``2``]``)``, big.mark ``=`` ``","``)``,`\
`    ``" & "``, `[`format`](https://rdrr.io/r/base/format.html)`(`[`round`](https://rdrr.io/r/base/Round.html)`(``a1``$``lrt_chisq``[``2``]``, ``1``)``, big.mark ``=`` ``","``)``, ``", "``, ``lrt_p``, ``" \\\\"`\
`  ``)`\
`  ``footer``(``)`\
\
`  ``## S2: B side by side`\
`  ``b`` ``<-`` ``r``$``A1_B_side_by_side`\
`  ``header``(`\
`    ``"tab:manEmotionMultipleTimescales-s-b-side"``, ``"Autoregressive and Cross-Regressive Coefficients Under the Static and Study-Phase Models"``,`\
`    ``"lrrr"``, ``"Coefficient (outcome $\\leftarrow$ predictor) & Static (\\textit{SE}) & Study phase (\\textit{SE}) & Difference"``,`\
`    ``"PE = positive emotions; NE = negative emotions; IMP = informal meditation practice; SI = social integration. Difference = static minus study phase."`\
`  ``)`\
`  ``nm`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"PE"``, ``"NE"``, ``"IMP"``, ``"SI"``)`\
`  ``for`` ``(``i`` ``in`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``b``)``)``)`` ``{`\
`    ``idx`` ``<-`` `[`as.integer`](https://rdrr.io/r/base/integer.html)`(`[`strsplit`](https://rdrr.io/r/base/strsplit.html)`(`[`sub`](https://rdrr.io/r/base/grep.html)`(``"beta_"``, ``""``, ``b``$``parameter``[``i``]``)``, ``"_"``)``[[``1``]``]``)`\
`    ``lab`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``nm``[``idx``[``1``]``]``, ``" $\\leftarrow$ "``, ``nm``[``idx``[``2``]``]``, ``if`` ``(``idx``[``1``]`` ``==`` ``idx``[``2``]``)`` ``" (AR)"`` ``else`` ``""``)`\
`    ``add``(`\
`      ``lab``, ``" & "``, ``f3``(``b``$``static``[``i``]``)``, ``" ("``, ``s3``(``b``$``static_se``[``i``]``)``, ``") & "``,`\
`      ``f3``(``b``$``phase_specific``[``i``]``)``, ``" ("``, ``s3``(``b``$``phase_se``[``i``]``)``, ``") & "``, ``f3``(``b``$``difference``[``i``]``)``, ``" \\\\"`\
`    ``)`\
`  ``}`\
`  ``footer``(``)`\
\
`  ``## S3: variance components and shares`\
`  ``vc`` ``<-`` ``r``$``A4_variance_components``$``estimate`\
`  ``sh`` ``<-`` ``r``$``A4_variance_shares`\
`  ``header``(`\
`    ``"tab:manEmotionMultipleTimescales-s-variance"``, ``"Variance by Timescale"``, ``"llrrr"``,`\
`    ``"Process & Component & Variance & Share (\\%) & 95\\% CI"``,`\
`    ``"Between person = variance of the random set points; study phase = variance of the study-phase set point over observed person-days; daily = stationary variance of the daily deviations. The fixed measurement-error variance (.0001) is excluded. Intervals are Monte Carlo percentile intervals (10,000 draws)."`\
`  ``)`\
`  ``comp`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``between ``=`` ``"Between person"``, study_phase ``=`` ``"Study phase"``, daily ``=`` ``"Daily"``)`\
`  ``for`` ``(``v`` ``in`` `[`names`](https://rdrr.io/r/base/names.html)`(``labels``)``)`` ``{`\
`    ``for`` ``(``cn`` ``in`` `[`names`](https://rdrr.io/r/base/names.html)`(``comp``)``)`` ``{`\
`      ``add``(`\
`        ``if`` ``(``cn`` ``==`` ``"between"``)`` ``labels``[[``v``]``]`` ``else`` ``""``, ``" & "``, ``comp``[[``cn``]``]``, ``" & "``, ``f3``(``vc``[``cn``, ``v``]``)``, ``" & "``,`\
`        ``f1``(``100`` ``*`` ``sh``$``estimate``[``cn``, ``v``]``)``, ``" & "``, ``ci``(``100`` ``*`` ``sh``$``lower_95``[``cn``, ``v``]``, ``100`` ``*`` ``sh``$``upper_95``[``cn``, ``v``]``, ``f1``)``, ``" \\\\"`\
`      ``)`\
`    ``}`\
`  ``}`\
`  ``footer``(``)`\
\
`  ``## S4: Sigma_u and Psi`\
`  ``cv`` ``<-`` ``r``$``A2_covariances`\
`  ``cr`` ``<-`` ``r``$``A2_correlations`\
`  ``header``(`\
`    ``"tab:manEmotionMultipleTimescales-s-covariances"``, ``"Between-Person and Innovation Covariance Matrices"``, ``"llrrrr"``,`\
`    ``"Matrix & Entry & Estimate & \\textit{SE} & 95\\% CI & Correlation [95\\% CI]"``,`\
`    ``"$\\boldsymbol{\\Sigma}_{u}$ = covariance of the random pre-intervention set points; $\\boldsymbol{\\Psi}_{\\eta}$ = covariance of the daily innovations. Intervals for covariances are Wald intervals; intervals for correlations use the delta method with a Fisher $z$ transformation. PE = positive emotions; NE = negative emotions; IMP = informal meditation practice; SI = social integration."`\
`  ``)`\
`  ``for`` ``(``i`` ``in`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``cv``)``)``)`` ``{`\
`    ``mat`` ``<-`` ``if`` ``(``cv``$``matrix``[``i``]`` ``==`` ``"Sigma_u"``)`` ``"$\\boldsymbol{\\Sigma}_{u}$"`` ``else`` ``"$\\boldsymbol{\\Psi}_{\\eta}$"`\
`    ``entry`` ``<-`` ``if`` ``(``cv``$``row``[``i``]`` ``==`` ``cv``$``column``[``i``]``)`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"Var("``, ``labels``[[``cv``$``row``[``i``]``]``]``, ``")"``)`` ``else`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"Cov("``, ``labels``[[``cv``$``row``[``i``]``]``]``, ``", "``, ``labels``[[``cv``$``column``[``i``]``]``]``, ``")"``)`\
`    ``k`` ``<-`` `[`which`](https://rdrr.io/r/base/which.html)`(``cr``$``matrix`` ``==`` ``cv``$``matrix``[``i``]`` ``&`` ``cr``$``row`` ``==`` ``cv``$``row``[``i``]`` ``&`` ``cr``$``column`` ``==`` ``cv``$``column``[``i``]``)`\
`    ``corr`` ``<-`` ``if`` ``(`[`length`](https://rdrr.io/r/base/length.html)`(``k``)`` ``==`` ``1L``)`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``f3``(``cr``$``estimate``[``k``]``)``, ``" "``, ``ci``(``cr``$``lower_95``[``k``]``, ``cr``$``upper_95``[``k``]``)``)`` ``else`` ``""`\
`    ``add``(`\
`      ``if`` ``(``cv``$``row``[``i``]`` ``==`` ``cv``$``column``[``i``]`` ``&&`` ``cv``$``row``[``i``]`` ``==`` ``"PE10"``)`` ``mat`` ``else`` ``""``, ``" & "``, ``entry``, ``" & "``, ``f3``(``cv``$``estimate``[``i``]``)``, ``" & "``,`\
`      ``s3``(``cv``$``se``[``i``]``)``, ``" & "``, ``ci``(``cv``$``lower_95``[``i``]``, ``cv``$``upper_95``[``i``]``)``, ``" & "``, ``corr``, ``" \\\\"`\
`    ``)`\
`  ``}`\
`  ``footer``(``)`\
\
`  ``## S5: adjusted p values`\
`  ``ap`` ``<-`` ``r``$``A6_adjusted_p`\
`  ``header``(`\
`    ``"tab:manEmotionMultipleTimescales-s-adjusted"``, ``"Wald $p$ Values With Benjamini--Hochberg Adjustment"``, ``"llrrrr"``,`\
`    ``"Family & Parameter & Estimate [95\\% CI] & $z$ & $p$ & BH"``,`\
`    ``"Wald tests. The Benjamini--Hochberg (BH) adjustment is applied within each family. Parameter labels: AR/CR coefficients are outcome $\\leftarrow$ predictor; $\\delta_{jI}$ and $\\delta_{jP}$ are the intervention-minus-pre-intervention and post-minus-pre-intervention shifts for process $j$. PE = 1, NE = 2, IMP = 3, SI = 4."`\
`  ``)`\
`  ``prev`` ``<-`` ``""`\
`  ``for`` ``(``i`` ``in`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``ap``)``)``)`` ``{`\
`    ``p`` ``<-`` ``ap``$``parameter``[``i``]`\
`    ``lab`` ``<-`` ``if`` ``(`[`grepl`](https://rdrr.io/r/base/grep.html)`(``"^beta_"``, ``p``)``)`` ``{`\
`      ``idx`` ``<-`` `[`as.integer`](https://rdrr.io/r/base/integer.html)`(`[`strsplit`](https://rdrr.io/r/base/strsplit.html)`(`[`sub`](https://rdrr.io/r/base/grep.html)`(``"beta_"``, ``""``, ``p``)``, ``"_"``)``[[``1``]``]``)`\
`      `[`paste0`](https://rdrr.io/r/base/paste.html)`(``nm``[``idx``[``1``]``]``, ``" $\\leftarrow$ "``, ``nm``[``idx``[``2``]``]``)`\
`    ``}`` ``else`` ``{`\
`      ``pp`` ``<-`` `[`strsplit`](https://rdrr.io/r/base/strsplit.html)`(`[`sub`](https://rdrr.io/r/base/grep.html)`(``"delta_"``, ``""``, ``p``)``, ``"_"``)``[[``1``]``]`\
`      `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"$\\delta_{"``, ``nm``[`[`as.integer`](https://rdrr.io/r/base/integer.html)`(``pp``[``1``]``)``]``, ``","``, ``pp``[``2``]``, ``"}$"``)`\
`    ``}`\
`    ``add``(`\
`      ``if`` ``(``ap``$``family``[``i``]`` ``!=`` ``prev``)`` `[`sub`](https://rdrr.io/r/base/grep.html)`(``"^Phase shifts"``, ``"Study-phase shifts"``, ``ap``$``family``[``i``]``)`` ``else`` ``""``, ``" & "``, ``lab``, ``" & "``, ``f3``(``ap``$``estimate``[``i``]``)``, ``" "``,`\
`      ``ci``(``ap``$``lower_95``[``i``]``, ``ap``$``upper_95``[``i``]``)``, ``" & "``, ``f2``(``ap``$``z``[``i``]``)``, ``" & "``, ``fp``(``ap``$``p_exact``[``i``]``)``, ``" & "``,`\
`      ``fp``(``ap``$``p_bh``[``i``]``)``, ``" \\\\"`\
`    ``)`\
`    ``prev`` ``<-`` ``ap``$``family``[``i``]`\
`  ``}`\
`  ``footer``(``)`\
\
`  `[`writeLines`](https://rdrr.io/r/base/writeLines.html)`(`\
`    text ``=`` ``out``,`\
`    con ``=`` `[`file.path`](https://rdrr.io/r/base/file.path.html)`(`\
`      ``root``$``find_file``(``".setup"``)``, ``"data-analysis"``, ``"results"``, ``"derived"``,`\
`      ``"supplement-tables.tex"`\
`    ``)`\
`  ``)`\
`  `[`invisible`](https://rdrr.io/r/base/invisible.html)`(``out``)`\
`}`\
`data_analysis_supplement_tables``(``)`\
[`rm`](https://rdrr.io/r/base/rm.html)`(``data_analysis_supplement_tables``)`

## Shared Implementation

`.setup/data-analysis/data-analysis-000-set-point-family-manuscript-aligned.R`

Defines everything the fitting scripts call: data preparation, the two
model specifications in `dynr`, estimation from five starting values,
the Hessian and diagnostics, and the result files.

\
`## ---------------------------------------------------------------------------`\
`## Manuscript-aligned set-point model family`\
`##`\
`## This file implements two models that differ ONLY in the slow set-point`\
`## function while sharing the same latent-state parameterization, initial`\
`## condition, fast VAR(1), innovation covariance, between-person set-point`\
`## covariance, measurement-error variance, optimization strategy, and`\
`## diagnostics.`\
`##`\
`## Latent states:`\
`##   z_i,t : within-person deviation from the current person-/time-specific`\
`##           set point`\
`##   u_i   : participant-specific, time-invariant set-point deviation`\
`##`\
`## Common fast process:`\
`##   z_i,t = B z_i,t-1 + epsilon_i,t`\
`##   u_i,t = u_i,t-1`\
`##`\
`## Common measurement representation:`\
`##   y_i,t = mu_i,t + z_i,t + e_i,t`\
`##`\
`## where mu_i,t differs by slow model:`\
`##   static: mu_i,t = kappa + u_i`\
`##   phase : mu_i,t = kappa + u_i + delta_I I_i,t + delta_P P_i,t`\
`##`\
`## This z-state parameterization is algebraically equivalent to`\
`##   eta_i,t = mu_i,t + B [eta_i,t-1 - mu_i,t-1] + epsilon_i,t`\
`## with eta_i,t = mu_i,t + z_i,t.`\
`##`\
`## Initial condition (matching the manuscript):`\
`##   E(z_i,1) = 0`\
`##   Var(z_i,1) = initial_deviation_variance * I`\
`##   E(u_i) = 0`\
`##   Var(u_i) = Sigma_u (freely estimated)`\
`##`\
`## Run from the project root so rprojroot can locate .setup/data-private/daily.Rds.`\
`##`\
`## Results are saved in small files by kind under .setup/data-analysis/results/<model>/`\
`## (see data-analysis-results-io.R and .setup/ai/specs/2026-11-13-modular-results.md).`\
`## ---------------------------------------------------------------------------`\
\
[`source`](https://rdrr.io/r/base/source.html)`(`\
`  ``rprojroot``::`[`is_rstudio_project`](https://rprojroot.r-lib.org/reference/criteria.html)`$``find_file``(`\
`    ``".setup"``, ``"data-analysis"``, ``"data-analysis-results-io.R"`\
`  ``)`\
`)`\
\
`## ---------------------------------------------------------------------------`\
`## Preprocessing`\
`## ---------------------------------------------------------------------------`\
\
`data_analysis_daily`` ``<-`` ``function``(``overwrite`` ``=`` ``FALSE``,`\
`                                ``support_min_fraction`` ``=`` ``0.20``)`` ``{`\
`  ``root`` ``<-`` ``rprojroot``::`[`is_rstudio_project`](https://rprojroot.r-lib.org/reference/criteria.html)\
\
`  ``raw_data`` ``<-`` ``root``$``find_file``(`\
`    ``".setup"``,`\
`    ``"data-private"``,`\
`    ``"daily.Rds"`\
`  ``)`\
\
`  ``if`` ``(``!`[`file.exists`](https://rdrr.io/r/base/files.html)`(``raw_data``)``)`` ``{`\
`    `[`message`](https://rdrr.io/r/base/message.html)`(``"Raw data file does not exist: "``, ``raw_data``)`\
`    `[`return`](https://rdrr.io/r/base/function.html)`(`[`invisible`](https://rdrr.io/r/base/invisible.html)`(``NULL``)``)`\
`  ``}`\
\
`  ``output`` ``<-`` ``root``$``find_file``(`\
`    ``".setup"``,`\
`    ``"data-private"``,`\
`    ``"emotion-data.Rds"`\
`  ``)`\
\
`  ``required_derived_variables`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(`\
`    ``"ACTIVE_START_DAY"``,`\
`    ``"ACTIVE_END_DAY"``,`\
`    ``"PHASE"``,`\
`    ``"PHASE_INTERVENTION"``,`\
`    ``"PHASE_POST"``,`\
`    ``"INTERVENTION_RELATIVE_DAY"``,`\
`    ``"INTERVENTION_END_RELATIVE_DAY"``,`\
`    ``"ANALYSIS_ANY_OBS"``,`\
`    ``"RELATIVE_DAY_N_SCHEDULED"``,`\
`    ``"RELATIVE_DAY_N_OBSERVED"``,`\
`    ``"RELATIVE_DAY_OBSERVED_FRACTION"``,`\
`    ``"RELATIVE_DAY_SUPPORTED"`\
`  ``)`\
\
`  ``if`` ``(`\
`    `[`length`](https://rdrr.io/r/base/length.html)`(``support_min_fraction``)`` ``!=`` ``1L`` ``||`\
`      ``!`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``support_min_fraction``)`` ``||`\
`      ``support_min_fraction`` ``<=`` ``0`` ``||`\
`      ``support_min_fraction`` ``>`` ``1`\
`  ``)`` ``{`\
`    `[`stop`](https://rdrr.io/r/base/stop.html)`(``"support_min_fraction must be in (0, 1]."``)`\
`  ``}`\
\
`  ``write`` ``<-`` ``!`[`file.exists`](https://rdrr.io/r/base/files.html)`(``output``)`` ``||`` ``overwrite`\
\
`  ``if`` ``(``!``write`` ``&&`` `[`file.exists`](https://rdrr.io/r/base/files.html)`(``output``)``)`` ``{`\
`    ``cached_data`` ``<-`` `[`readRDS`](https://rdrr.io/r/base/readRDS.html)`(``output``)`\
`    ``cached_version`` ``<-`` `[`attr`](https://rdrr.io/r/base/attr.html)`(``cached_data``, ``"emotion_data_version"``)`\
`    ``cached_fraction`` ``<-`` `[`attr`](https://rdrr.io/r/base/attr.html)`(``cached_data``, ``"support_min_fraction"``)`\
\
`    ``write`` ``<-`\
`      ``!`[`all`](https://rdrr.io/r/base/all.html)`(``required_derived_variables`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`names`](https://rdrr.io/r/base/names.html)`(``cached_data``)``)`` ``||`\
`        ``!`[`identical`](https://rdrr.io/r/base/identical.html)`(``cached_version``, ``"set_points_supported_range_v2"``)`` ``||`\
`        ``!`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(``cached_fraction``, ``support_min_fraction``)``)`\
`  ``}`\
\
`  ``if`` ``(``!``write``)`` ``{`\
`    `[`return`](https://rdrr.io/r/base/function.html)`(`[`invisible`](https://rdrr.io/r/base/invisible.html)`(`[`readRDS`](https://rdrr.io/r/base/readRDS.html)`(``output``)``)``)`\
`  ``}`\
\
`  `[`cat`](https://rdrr.io/r/base/cat.html)`(``"\ndata_analysis_daily\n"``)`\
\
`  `[`Sys.setenv`](https://rdrr.io/r/base/Sys.setenv.html)`(`\
`    OMP_NUM_THREADS ``=`` ``"1"``,`\
`    MKL_NUM_THREADS ``=`` ``"1"``,`\
`    OPENBLAS_NUM_THREADS ``=`` ``"1"`\
`  ``)`\
\
`  ``data`` ``<-`` `[`readRDS`](https://rdrr.io/r/base/readRDS.html)`(``raw_data``)`\
\
`  ``data``[``]`` ``<-`` `[`lapply`](https://rdrr.io/r/base/lapply.html)`(`\
`    X ``=`` ``data``,`\
`    FUN ``=`` ``function``(``x``)`` ``{`\
`      ``if`` ``(`[`is.numeric`](https://rdrr.io/r/base/numeric.html)`(``x``)``)`` ``{`\
`        ``x``[`[`is.nan`](https://rdrr.io/r/base/is.finite.html)`(``x``)``]`` ``<-`` ``NA`\
`      ``}`\
`      ``x`\
`    ``}`\
`  ``)`\
\
`  ``daily_columns`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(`\
`    ``"PE10"``, ``"NE10"``, ``"PE10_7DAY_BASE"``, ``"PE10_FULL_BASE"``,`\
`    ``"DAILYDES_AMUSE"``, ``"DAILYDES_ANGRY"``, ``"DAILYDES_ASHM"``,`\
`    ``"DAILYDES_AWE"``, ``"DAILYDES_SCORN"``, ``"DAILYDES_DISG"``,`\
`    ``"DAILYDES_EMB"``, ``"DAILYDES_GRATE"``, ``"DAILYDES_GUILT"``,`\
`    ``"DAILYDES_HATE"``, ``"DAILYDES_HOPE"``, ``"DAILYDES_INSP"``,`\
`    ``"DAILYDES_INTER"``, ``"DAILYDES_GLAD"``, ``"DAILYDES_LOVE"``,`\
`    ``"DAILYDES_PROUD"``, ``"DAILYDES_SAD"``, ``"DAILYDES_SCARE"``,`\
`    ``"DAILYDES_SERE"``, ``"DAILYDES_STRE"``, ``"DAILYDIET_FRUIT"``,`\
`    ``"DAILYDIET_VEG"``, ``"DAILYDIET_POS"``, ``"DAILYDIET_NEG"``,`\
`    ``"DAILYPA_VIG"``, ``"DAILYPA_VIGTIME"``, ``"DAILYPA_VIGPOS"``,`\
`    ``"DAILYPA_VIGNEG"``, ``"DAILYPA_MOD"``, ``"DAILYPA_MODTIME"``,`\
`    ``"DAILYPA_MODPOS"``, ``"DAILYPA_MODNEG"``, ``"DAILYPA_STR"``,`\
`    ``"DAILYPA_STRPOS"``, ``"DAILYPA_STRNEG"``, ``"DAILYTOB"``,`\
`    ``"DAILYTOB_TIME"``, ``"DAILYTOB_POS"``, ``"DAILYTOB_NEG"``,`\
`    ``"DAILYALC"``, ``"DAILYALC_NUM"``, ``"DAILYALC_POS"``, ``"DAILYALC_NEG"``,`\
`    ``"DAILYMED"``, ``"DAILYMED_TIME"``, ``"DAILYMED_POS"``, ``"DAILYMED_NEG"``,`\
`    ``"DAILYMED_INF"``, ``"DAILYSPI_1"``, ``"DAILYSPI_2"``, ``"DAILYSPI_3"``,`\
`    ``"DAILYSPI_4"``, ``"DAILYINT"`\
`  ``)`\
\
`  ``missing_daily_columns`` ``<-`` `[`setdiff`](https://rdrr.io/r/base/sets.html)`(``daily_columns``, `[`names`](https://rdrr.io/r/base/names.html)`(``data``)``)`\
\
`  ``if`` ``(`[`length`](https://rdrr.io/r/base/length.html)`(``missing_daily_columns``)`` ``>`` ``0L``)`` ``{`\
`    `[`stop`](https://rdrr.io/r/base/stop.html)`(`\
`      ``"The raw data are missing expected daily columns: "``,`\
`      `[`paste`](https://rdrr.io/r/base/paste.html)`(``missing_daily_columns``, collapse ``=`` ``", "``)`\
`    ``)`\
`  ``}`\
\
`  ``data``[``data``$``BIWEEKLY`` ``==`` ``1``, ``daily_columns``]`` ``<-`` ``NA`\
\
`  ``active_idx`` ``<-`` ``!`[`is.na`](https://rdrr.io/r/base/NA.html)`(``data``$``ACTIVE_WORK``)`` ``&`` ``data``$``ACTIVE_WORK`` ``==`` ``1`\
\
`  ``active_start`` ``<-`` `[`tapply`](https://rdrr.io/r/base/tapply.html)`(`\
`    ``data``$``DAY_IN_STUDY``[``active_idx``]``,`\
`    ``data``$``PID``[``active_idx``]``,`\
`    ``min``,`\
`    na.rm ``=`` ``TRUE`\
`  ``)`\
\
`  ``active_end`` ``<-`` `[`tapply`](https://rdrr.io/r/base/tapply.html)`(`\
`    ``data``$``DAY_IN_STUDY``[``active_idx``]``,`\
`    ``data``$``PID``[``active_idx``]``,`\
`    ``max``,`\
`    na.rm ``=`` ``TRUE`\
`  ``)`\
\
`  ``pid_chr`` ``<-`` `[`as.character`](https://rdrr.io/r/base/character.html)`(``data``$``PID``)`\
\
`  ``data``$``ACTIVE_START_DAY`` ``<-`` `[`unname`](https://rdrr.io/r/base/unname.html)`(``active_start``[``pid_chr``]``)`\
`  ``data``$``ACTIVE_END_DAY`` ``<-`` `[`unname`](https://rdrr.io/r/base/unname.html)`(``active_end``[``pid_chr``]``)`\
\
`  ``data``$``ACTIVE_WORK_FILL`` ``<-`` `[`ifelse`](https://rdrr.io/r/base/ifelse.html)`(`\
`    ``!`[`is.na`](https://rdrr.io/r/base/NA.html)`(``data``$``ACTIVE_START_DAY``)`` ``&`\
`      ``data``$``DAY_IN_STUDY`` ``>=`` ``data``$``ACTIVE_START_DAY`` ``&`\
`      ``data``$``DAY_IN_STUDY`` ``<=`` ``data``$``ACTIVE_END_DAY``,`\
`    ``1L``,`\
`    `[`ifelse`](https://rdrr.io/r/base/ifelse.html)`(``!`[`is.na`](https://rdrr.io/r/base/NA.html)`(``data``$``ACTIVE_START_DAY``)``, ``0L``, ``NA_integer_``)`\
`  ``)`\
\
`  ``data``$``ACTIVE_ALL_FILL`` ``<-`` `[`ifelse`](https://rdrr.io/r/base/ifelse.html)`(`\
`    ``!`[`is.na`](https://rdrr.io/r/base/NA.html)`(``data``$``ACTIVE_START_DAY``)`` ``&`\
`      ``data``$``DAY_IN_STUDY`` ``>=`` ``data``$``ACTIVE_START_DAY``,`\
`    ``1L``,`\
`    `[`ifelse`](https://rdrr.io/r/base/ifelse.html)`(``!`[`is.na`](https://rdrr.io/r/base/NA.html)`(``data``$``ACTIVE_START_DAY``)``, ``0L``, ``NA_integer_``)`\
`  ``)`\
\
`  ``idx_work`` ``<-`` `[`is.na`](https://rdrr.io/r/base/NA.html)`(``data``$``ACTIVE_WORK``)`\
`  ``data``$``ACTIVE_WORK``[``idx_work``]`` ``<-`` ``data``$``ACTIVE_WORK_FILL``[``idx_work``]`\
\
`  ``idx_all`` ``<-`` `[`is.na`](https://rdrr.io/r/base/NA.html)`(``data``$``ACTIVE_ALL``)`\
`  ``data``$``ACTIVE_ALL``[``idx_all``]`` ``<-`` ``data``$``ACTIVE_ALL_FILL``[``idx_all``]`\
\
`  ``data``$``PHASE`` ``<-`` ``NA_character_`\
`  ``data``$``PHASE``[``data``$``ACTIVE_ALL`` ``==`` ``0``]`` ``<-`` ``"initial"`\
`  ``data``$``PHASE``[``data``$``ACTIVE_WORK`` ``==`` ``1``]`` ``<-`` ``"intervention"`\
`  ``data``$``PHASE``[``data``$``ACTIVE_ALL`` ``==`` ``1`` ``&`` ``data``$``ACTIVE_WORK`` ``==`` ``0``]`` ``<-`` ``"post"`\
\
`  ``data``$``PHASE`` ``<-`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`\
`    ``data``$``PHASE``,`\
`    levels ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"initial"``, ``"intervention"``, ``"post"``)`\
`  ``)`\
\
`  ``data``$``PHASE_INTERVENTION`` ``<-`` `[`as.integer`](https://rdrr.io/r/base/integer.html)`(``data``$``PHASE`` ``==`` ``"intervention"``)`\
`  ``data``$``PHASE_POST`` ``<-`` `[`as.integer`](https://rdrr.io/r/base/integer.html)`(``data``$``PHASE`` ``==`` ``"post"``)`\
\
`  ``data``$``INTERVENTION_RELATIVE_DAY`` ``<-`\
`    ``data``$``DAY_IN_STUDY`` ``-`` ``data``$``ACTIVE_START_DAY`\
\
`  ``data``$``INTERVENTION_END_RELATIVE_DAY`` ``<-`\
`    ``data``$``DAY_IN_STUDY`` ``-`` ``data``$``ACTIVE_END_DAY`\
\
`  ``missing_intervention_start`` ``<-`` `[`unique`](https://rdrr.io/r/base/unique.html)`(`\
`    ``data``$``PID``[`[`is.na`](https://rdrr.io/r/base/NA.html)`(``data``$``ACTIVE_START_DAY``)``]`\
`  ``)`\
\
`  ``if`` ``(`[`length`](https://rdrr.io/r/base/length.html)`(``missing_intervention_start``)`` ``>`` ``0L``)`` ``{`\
`    `[`warning`](https://rdrr.io/r/base/warning.html)`(`\
`      ``"Could not recover ACTIVE_START_DAY for "``,`\
`      `[`length`](https://rdrr.io/r/base/length.html)`(``missing_intervention_start``)``,`\
`      ``" participant(s). Their intervention-relative day is missing."`\
`    ``)`\
`  ``}`\
\
`  ``analysis_variables`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(`\
`    ``"PE10"``,`\
`    ``"NE10"``,`\
`    ``"DAILYMED_INF"``,`\
`    ``"DAILYINT"`\
`  ``)`\
\
`  ``data``$``ANALYSIS_ANY_OBS`` ``<-`\
`    `[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``!`[`is.na`](https://rdrr.io/r/base/NA.html)`(``data``[``, ``analysis_variables``, drop ``=`` ``FALSE``]``)``)`` ``>`` ``0L`\
\
`  ``valid_relative_day`` ``<-`` `[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``data``$``INTERVENTION_RELATIVE_DAY``)`\
`  ``eligible_pid`` ``<-`` `[`unique`](https://rdrr.io/r/base/unique.html)`(``data``$``PID``[``valid_relative_day``]``)`\
`  ``total_eligible_participants`` ``<-`` `[`length`](https://rdrr.io/r/base/length.html)`(``eligible_pid``)`\
\
`  ``if`` ``(``total_eligible_participants`` ``<`` ``1L``)`` ``{`\
`    `[`stop`](https://rdrr.io/r/base/stop.html)`(``"No participant has a finite intervention-relative day."``)`\
`  ``}`\
\
`  ``support_days`` ``<-`` `[`sort`](https://rdrr.io/r/base/sort.html)`(`[`unique`](https://rdrr.io/r/base/unique.html)`(`\
`    ``data``$``INTERVENTION_RELATIVE_DAY``[``valid_relative_day``]`\
`  ``)``)`\
\
`  ``support_table`` ``<-`` `[`do.call`](https://rdrr.io/r/base/do.call.html)`(`\
`    ``rbind``,`\
`    `[`lapply`](https://rdrr.io/r/base/lapply.html)`(`\
`      ``support_days``,`\
`      ``function``(``day``)`` ``{`\
`        ``day_rows`` ``<-`` ``valid_relative_day`` ``&`\
`          ``data``$``INTERVENTION_RELATIVE_DAY`` ``==`` ``day`\
`        ``observed_rows`` ``<-`` ``day_rows`` ``&`` ``data``$``ANALYSIS_ANY_OBS`\
\
`        ``n_scheduled`` ``<-`` `[`length`](https://rdrr.io/r/base/length.html)`(`[`unique`](https://rdrr.io/r/base/unique.html)`(``data``$``PID``[``day_rows``]``)``)`\
`        ``n_observed`` ``<-`` `[`length`](https://rdrr.io/r/base/length.html)`(`[`unique`](https://rdrr.io/r/base/unique.html)`(``data``$``PID``[``observed_rows``]``)``)`\
\
`        `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`          INTERVENTION_RELATIVE_DAY ``=`` ``day``,`\
`          N_SCHEDULED ``=`` ``n_scheduled``,`\
`          N_OBSERVED ``=`` ``n_observed``,`\
`          OBSERVED_FRACTION ``=`` ``n_observed`` ``/`` ``total_eligible_participants``,`\
`          stringsAsFactors ``=`` ``FALSE`\
`        ``)`\
`      ``}`\
`    ``)`\
`  ``)`\
\
`  ``support_table``$``MEETS_FRACTION_THRESHOLD`` ``<-`\
`    ``support_table``$``OBSERVED_FRACTION`` ``>=`` ``support_min_fraction`\
\
`  ``eligible_rows`` ``<-`` `[`which`](https://rdrr.io/r/base/which.html)`(``support_table``$``MEETS_FRACTION_THRESHOLD``)`\
\
`  ``if`` ``(`[`length`](https://rdrr.io/r/base/length.html)`(``eligible_rows``)`` ``==`` ``0L``)`` ``{`\
`    `[`stop`](https://rdrr.io/r/base/stop.html)`(`\
`      ``"No intervention-relative day meets support_min_fraction = "``,`\
`      ``support_min_fraction``,`\
`      ``"."`\
`    ``)`\
`  ``}`\
\
`  ``eligible_days`` ``<-`` ``support_table``$``INTERVENTION_RELATIVE_DAY``[``eligible_rows``]`\
`  ``run_id`` ``<-`` `[`cumsum`](https://rdrr.io/r/base/cumsum.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``TRUE``, `[`diff`](https://rdrr.io/r/base/diff.html)`(``eligible_days``)`` ``!=`` ``1``)``)`\
`  ``zero_run`` ``<-`` `[`unique`](https://rdrr.io/r/base/unique.html)`(``run_id``[``eligible_days`` ``==`` ``0``]``)`\
\
`  ``if`` ``(`[`length`](https://rdrr.io/r/base/length.html)`(``zero_run``)`` ``!=`` ``1L``)`` ``{`\
`    `[`stop`](https://rdrr.io/r/base/stop.html)`(`\
`      ``"Intervention day zero does not belong to a contiguous range meeting "``,`\
`      ``"the empirical-support threshold."`\
`    ``)`\
`  ``}`\
\
`  ``supported_days`` ``<-`` ``eligible_days``[``run_id`` ``==`` ``zero_run``]`\
`  ``supported_range`` ``<-`` `[`range`](https://rdrr.io/r/base/range.html)`(``supported_days``)`\
\
`  ``support_table``$``SUPPORTED_CONTIGUOUS_RANGE`` ``<-`\
`    ``support_table``$``INTERVENTION_RELATIVE_DAY`` ``>=`` ``supported_range``[``1``]`` ``&`\
`      ``support_table``$``INTERVENTION_RELATIVE_DAY`` ``<=`` ``supported_range``[``2``]`\
\
`  ``support_match`` ``<-`` `[`match`](https://rdrr.io/r/base/match.html)`(`\
`    ``data``$``INTERVENTION_RELATIVE_DAY``,`\
`    ``support_table``$``INTERVENTION_RELATIVE_DAY`\
`  ``)`\
\
`  ``data``$``RELATIVE_DAY_N_SCHEDULED`` ``<-`\
`    ``support_table``$``N_SCHEDULED``[``support_match``]`\
`  ``data``$``RELATIVE_DAY_N_OBSERVED`` ``<-`\
`    ``support_table``$``N_OBSERVED``[``support_match``]`\
`  ``data``$``RELATIVE_DAY_OBSERVED_FRACTION`` ``<-`\
`    ``support_table``$``OBSERVED_FRACTION``[``support_match``]`\
`  ``data``$``RELATIVE_DAY_SUPPORTED`` ``<-`\
`    ``support_table``$``SUPPORTED_CONTIGUOUS_RANGE``[``support_match``]`\
\
`  `[`attr`](https://rdrr.io/r/base/attr.html)`(``data``, ``"emotion_data_version"``)`` ``<-`\
`    ``"set_points_supported_range_v2"`\
`  `[`attr`](https://rdrr.io/r/base/attr.html)`(``data``, ``"analysis_variables"``)`` ``<-`` ``analysis_variables`\
`  `[`attr`](https://rdrr.io/r/base/attr.html)`(``data``, ``"support_min_fraction"``)`` ``<-`` ``support_min_fraction`\
`  `[`attr`](https://rdrr.io/r/base/attr.html)`(``data``, ``"relative_day_support_table"``)`` ``<-`` ``support_table`\
`  `[`attr`](https://rdrr.io/r/base/attr.html)`(``data``, ``"supported_relative_day_range"``)`` ``<-`` ``supported_range`\
`  `[`attr`](https://rdrr.io/r/base/attr.html)`(``data``, ``"number_eligible_participants"``)`` ``<-`\
`    ``total_eligible_participants`\
\
`  `[`saveRDS`](https://rdrr.io/r/base/readRDS.html)`(``data``, ``output``, compress ``=`` ``"xz"``)`\
`  `[`invisible`](https://rdrr.io/r/base/invisible.html)`(``data``)`\
`}`\
\
`## ---------------------------------------------------------------------------`\
`## Shared numerical helpers`\
`## ---------------------------------------------------------------------------`\
\
`set_point_get_neg_log_likelihood`` ``<-`` ``function``(``object``)`` ``{`\
`  ``value`` ``<-`` `[`tryCatch`](https://rdrr.io/r/base/conditions.html)`(`\
`    `[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(``object``@``neg.log.likelihood``)``,`\
`    error ``=`` ``function``(``e``)`` ``NA_real_`\
`  ``)`\
\
`  ``if`` ``(`[`length`](https://rdrr.io/r/base/length.html)`(``value``)`` ``!=`` ``1L`` ``||`` ``!`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``value``)``)`` ``{`\
`    `[`return`](https://rdrr.io/r/base/function.html)`(``NA_real_``)`\
`  ``}`\
\
`  ``value`\
`}`\
\
`set_point_make_positive_definite`` ``<-`` ``function``(``x``, ``ridge`` ``=`` ``1e-6``)`` ``{`\
`  ``x`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``x``)`\
`  ``x`` ``<-`` ``(``x`` ``+`` `[`t`](https://rdrr.io/r/base/t.html)`(``x``)``)`` ``/`` ``2`\
`  ``eigen_x`` ``<-`` `[`eigen`](https://rdrr.io/r/base/eigen.html)`(``x``, symmetric ``=`` ``TRUE``)`\
`  ``eigen_x``$``values`` ``<-`` `[`pmax`](https://rdrr.io/r/base/Extremes.html)`(``eigen_x``$``values``, ``ridge``)`\
\
`  ``answer`` ``<-`` ``eigen_x``$``vectors`` `[`%*%`](https://rdrr.io/r/base/matmult.html)\
`    `[`diag`](https://rdrr.io/pkg/dynr/man/diag-character-method.html)`(``eigen_x``$``values``, nrow ``=`` `[`length`](https://rdrr.io/r/base/length.html)`(``eigen_x``$``values``)``)`` `[`%*%`](https://rdrr.io/r/base/matmult.html)\
`    `[`t`](https://rdrr.io/r/base/t.html)`(``eigen_x``$``vectors``)`\
\
`  ``answer`` ``<-`` ``(``answer`` ``+`` `[`t`](https://rdrr.io/r/base/t.html)`(``answer``)``)`` ``/`` ``2`\
`  `[`dimnames`](https://rdrr.io/r/base/dimnames.html)`(``answer``)`` ``<-`` `[`dimnames`](https://rdrr.io/r/base/dimnames.html)`(``x``)`\
`  ``answer`\
`}`\
\
`set_point_reconstruct_covariance`` ``<-`` ``function``(``parameter_matrix``, ``estimates``)`` ``{`\
`  ``answer`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`\
`    ``NA_real_``,`\
`    nrow ``=`` `[`nrow`](https://rdrr.io/r/base/nrow.html)`(``parameter_matrix``)``,`\
`    ncol ``=`` `[`ncol`](https://rdrr.io/r/base/nrow.html)`(``parameter_matrix``)``,`\
`    dimnames ``=`` `[`dimnames`](https://rdrr.io/r/base/dimnames.html)`(``parameter_matrix``)`\
`  ``)`\
\
`  ``for`` ``(``row`` ``in`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``parameter_matrix``)``)``)`` ``{`\
`    ``for`` ``(``column`` ``in`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``parameter_matrix``)``)``)`` ``{`\
`      ``parameter_name`` ``<-`` ``parameter_matrix``[``row``, ``column``]`\
\
`      ``if`` ``(`\
`        ``!`[`identical`](https://rdrr.io/r/base/identical.html)`(``parameter_name``, ``"fixed"``)`` ``&&`\
`          ``parameter_name`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`names`](https://rdrr.io/r/base/names.html)`(``estimates``)`\
`      ``)`` ``{`\
`        ``answer``[``row``, ``column``]`` ``<-`` ``estimates``[[``parameter_name``]``]`\
`      ``}`\
`    ``}`\
`  ``}`\
\
`  ``answer`\
`}`\
\
`set_point_extract_vcov`` ``<-`` ``function``(``object``)`` ``{`\
`  ``answer`` ``<-`` `[`tryCatch`](https://rdrr.io/r/base/conditions.html)`(`\
`    `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``stats``::`[`vcov`](https://rdrr.io/r/stats/vcov.html)`(``object``)``)``,`\
`    error ``=`` ``function``(``e``)`` ``NULL`\
`  ``)`\
\
`  ``if`` ``(``!`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``answer``)`` ``&&`` `[`length`](https://rdrr.io/r/base/length.html)`(``answer``)`` ``>`` ``0L``)`` ``{`\
`    `[`return`](https://rdrr.io/r/base/function.html)`(``answer``)`\
`  ``}`\
\
`  ``if`` ``(`[`isS4`](https://rdrr.io/r/base/isS4.html)`(``object``)``)`` ``{`\
`    ``candidate_slots`` ``<-`` `[`intersect`](https://rdrr.io/r/base/sets.html)`(`\
`      `[`c`](https://rdrr.io/r/base/c.html)`(``"vcov"``, ``"covariance"``, ``"parameter.covariance"``)``,`\
`      ``methods``::`[`slotNames`](https://rdrr.io/r/methods/slot.html)`(``object``)`\
`    ``)`\
\
`    ``for`` ``(``candidate`` ``in`` ``candidate_slots``)`` ``{`\
`      ``answer`` ``<-`` `[`tryCatch`](https://rdrr.io/r/base/conditions.html)`(`\
`        `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``methods``::`[`slot`](https://rdrr.io/r/methods/slot.html)`(``object``, ``candidate``)``)``,`\
`        error ``=`` ``function``(``e``)`` ``NULL`\
`      ``)`\
\
`      ``if`` ``(``!`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``answer``)`` ``&&`` `[`length`](https://rdrr.io/r/base/length.html)`(``answer``)`` ``>`` ``0L``)`` ``{`\
`        `[`return`](https://rdrr.io/r/base/function.html)`(``answer``)`\
`      ``}`\
`    ``}`\
`  ``}`\
\
`  ``NULL`\
`}`\
\
`set_point_extract_hessian`` ``<-`` ``function``(``object``, ``vcov_matrix`` ``=`` ``NULL``)`` ``{`\
`  ``if`` ``(`[`isS4`](https://rdrr.io/r/base/isS4.html)`(``object``)``)`` ``{`\
`    ``candidate_slots`` ``<-`` `[`intersect`](https://rdrr.io/r/base/sets.html)`(`\
`      `[`c`](https://rdrr.io/r/base/c.html)`(``"hessian"``, ``"Hessian"``, ``"hess"``)``,`\
`      ``methods``::`[`slotNames`](https://rdrr.io/r/methods/slot.html)`(``object``)`\
`    ``)`\
\
`    ``for`` ``(``candidate`` ``in`` ``candidate_slots``)`` ``{`\
`      ``answer`` ``<-`` `[`tryCatch`](https://rdrr.io/r/base/conditions.html)`(`\
`        `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``methods``::`[`slot`](https://rdrr.io/r/methods/slot.html)`(``object``, ``candidate``)``)``,`\
`        error ``=`` ``function``(``e``)`` ``NULL`\
`      ``)`\
\
`      ``if`` ``(``!`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``answer``)`` ``&&`` `[`length`](https://rdrr.io/r/base/length.html)`(``answer``)`` ``>`` ``0L``)`` ``{`\
`        `[`return`](https://rdrr.io/r/base/function.html)`(`[`list`](https://rdrr.io/r/base/list.html)`(``value ``=`` ``answer``, source ``=`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"slot:"``, ``candidate``)``)``)`\
`      ``}`\
`    ``}`\
`  ``}`\
\
`  ``if`` ``(`\
`    ``!`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``vcov_matrix``)`` ``&&`\
`      `[`nrow`](https://rdrr.io/r/base/nrow.html)`(``vcov_matrix``)`` ``==`` `[`ncol`](https://rdrr.io/r/base/nrow.html)`(``vcov_matrix``)`` ``&&`\
`      `[`all`](https://rdrr.io/r/base/all.html)`(`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``vcov_matrix``)``)`\
`  ``)`` ``{`\
`    ``answer`` ``<-`` `[`tryCatch`](https://rdrr.io/r/base/conditions.html)`(`[`solve`](https://rdrr.io/r/base/solve.html)`(``vcov_matrix``)``, error ``=`` ``function``(``e``)`` ``NULL``)`\
\
`    ``if`` ``(``!`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``answer``)``)`` ``{`\
`      `[`return`](https://rdrr.io/r/base/function.html)`(`[`list`](https://rdrr.io/r/base/list.html)`(``value ``=`` ``answer``, source ``=`` ``"inverse_vcov"``)``)`\
`    ``}`\
`  ``}`\
\
`  `[`list`](https://rdrr.io/r/base/list.html)`(``value ``=`` ``NULL``, source ``=`` ``NA_character_``)`\
`}`\
\
`set_point_get_internal_parameters`` ``<-`` ``function``(``fit``, ``parameter_names``)`` ``{`\
`  ``answer`` ``<-`` `[`tryCatch`](https://rdrr.io/r/base/conditions.html)`(`\
`    ``fit``@``fitted.parameters``,`\
`    error ``=`` ``function``(``e``)`` ``NULL`\
`  ``)`\
\
`  ``if`` ``(`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``answer``)`` ``||`` `[`length`](https://rdrr.io/r/base/length.html)`(``answer``)`` ``!=`` `[`length`](https://rdrr.io/r/base/length.html)`(``parameter_names``)``)`` ``{`\
`    `[`return`](https://rdrr.io/r/base/function.html)`(``NULL``)`\
`  ``}`\
\
`  ``if`` ``(`[`is.null`](https://rdrr.io/r/base/NULL.html)`(`[`names`](https://rdrr.io/r/base/names.html)`(``answer``)``)``)`` ``{`\
`    `[`names`](https://rdrr.io/r/base/names.html)`(``answer``)`` ``<-`` ``parameter_names`\
`  ``}`\
\
`  ``answer`\
`}`\
\
`set_point_parameter_diagnostics`` ``<-`` ``function``(``fit``,`\
`                                            ``estimates``,`\
`                                            ``lower_bounds`` ``=`` ``NULL``,`\
`                                            ``upper_bounds`` ``=`` ``NULL``,`\
`                                            ``parameter_names`` ``=`` `[`names`](https://rdrr.io/r/base/names.html)`(``estimates``)``,`\
`                                            ``bound_tolerance`` ``=`` ``1e-5``,`\
`                                            ``eigen_tolerance`` ``=`` ``1e-8``)`` ``{`\
`  ``vcov_matrix`` ``<-`` ``set_point_extract_vcov``(``fit``)`\
`  ``hessian_info`` ``<-`` ``set_point_extract_hessian``(``fit``, ``vcov_matrix``)`\
`  ``hessian`` ``<-`` ``hessian_info``$``value`\
\
`  ``standard_errors`` ``<-`` `[`setNames`](https://rdrr.io/r/stats/setNames.html)`(`\
`    `[`rep`](https://rdrr.io/r/base/rep.html)`(``NA_real_``, `[`length`](https://rdrr.io/r/base/length.html)`(``estimates``)``)``,`\
`    `[`names`](https://rdrr.io/r/base/names.html)`(``estimates``)`\
`  ``)`\
\
`  ``if`` ``(`\
`    ``!`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``vcov_matrix``)`` ``&&`\
`      `[`nrow`](https://rdrr.io/r/base/nrow.html)`(``vcov_matrix``)`` ``==`` `[`length`](https://rdrr.io/r/base/length.html)`(``estimates``)`` ``&&`\
`      `[`ncol`](https://rdrr.io/r/base/nrow.html)`(``vcov_matrix``)`` ``==`` `[`length`](https://rdrr.io/r/base/length.html)`(``estimates``)`\
`  ``)`` ``{`\
`    ``if`` ``(`[`is.null`](https://rdrr.io/r/base/NULL.html)`(`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``vcov_matrix``)``)``)`` ``{`\
`      `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``vcov_matrix``)`` ``<-`` `[`names`](https://rdrr.io/r/base/names.html)`(``estimates``)`\
`      `[`colnames`](https://rdrr.io/r/base/colnames.html)`(``vcov_matrix``)`` ``<-`` `[`names`](https://rdrr.io/r/base/names.html)`(``estimates``)`\
`    ``}`\
\
`    ``common`` ``<-`` `[`intersect`](https://rdrr.io/r/base/sets.html)`(`[`names`](https://rdrr.io/r/base/names.html)`(``estimates``)``, `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``vcov_matrix``)``)`\
`    ``variance_values`` ``<-`` `[`diag`](https://rdrr.io/pkg/dynr/man/diag-character-method.html)`(``vcov_matrix``[``common``, ``common``, drop ``=`` ``FALSE``]``)`\
`    ``valid_variance`` ``<-`` `[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``variance_values``)`` ``&`` ``variance_values`` ``>=`` ``0`\
`    ``standard_errors``[``common``[``valid_variance``]``]`` ``<-`` `[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(`\
`      ``variance_values``[``valid_variance``]`\
`    ``)`\
`  ``}`\
\
`  ``invalid_standard_error`` ``<-`` ``!`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``standard_errors``)`\
\
`  ``hessian_eigenvalues`` ``<-`` `[`numeric`](https://rdrr.io/r/base/numeric.html)`(``0``)`\
`  ``hessian_positive_definite`` ``<-`` ``NA`\
`  ``hessian_condition_number`` ``<-`` ``NA_real_`\
\
`  ``if`` ``(`\
`    ``!`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``hessian``)`` ``&&`\
`      `[`nrow`](https://rdrr.io/r/base/nrow.html)`(``hessian``)`` ``==`` `[`ncol`](https://rdrr.io/r/base/nrow.html)`(``hessian``)`` ``&&`\
`      `[`all`](https://rdrr.io/r/base/all.html)`(`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``hessian``)``)`\
`  ``)`` ``{`\
`    ``hessian`` ``<-`` ``(``hessian`` ``+`` `[`t`](https://rdrr.io/r/base/t.html)`(``hessian``)``)`` ``/`` ``2`\
`    ``hessian_eigenvalues`` ``<-`` `[`eigen`](https://rdrr.io/r/base/eigen.html)`(`\
`      ``hessian``,`\
`      symmetric ``=`` ``TRUE``,`\
`      only.values ``=`` ``TRUE`\
`    ``)``$``values`\
\
`    ``hessian_positive_definite`` ``<-`\
`      `[`min`](https://rdrr.io/r/base/Extremes.html)`(``hessian_eigenvalues``)`` ``>`` ``eigen_tolerance`\
\
`    ``if`` ``(`[`all`](https://rdrr.io/r/base/all.html)`(``hessian_eigenvalues`` ``>`` ``0``)``)`` ``{`\
`      ``hessian_condition_number`` ``<-`\
`        `[`max`](https://rdrr.io/r/base/Extremes.html)`(``hessian_eigenvalues``)`` ``/`` `[`min`](https://rdrr.io/r/base/Extremes.html)`(``hessian_eigenvalues``)`\
`    ``}`` ``else`` ``{`\
`      ``hessian_condition_number`` ``<-`` ``Inf`\
`    ``}`\
`  ``}`\
\
`  ``## IMPORTANT: dynr covariance parameters are optimized on an internal LDL`\
`  ``## scale. Bounds therefore must be checked against fit@fitted.parameters,`\
`  ``## not against coef(fit), which is on the reported covariance scale.`\
`  ``internal_estimates`` ``<-`` ``set_point_get_internal_parameters``(`\
`    fit ``=`` ``fit``,`\
`    parameter_names ``=`` ``parameter_names`\
`  ``)`\
\
`  ``at_lower_bound`` ``<-`` `[`setNames`](https://rdrr.io/r/stats/setNames.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(``FALSE``, `[`length`](https://rdrr.io/r/base/length.html)`(``parameter_names``)``)``, ``parameter_names``)`\
`  ``at_upper_bound`` ``<-`` ``at_lower_bound`\
\
`  ``if`` ``(``!`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``internal_estimates``)``)`` ``{`\
`    ``if`` ``(``!`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``lower_bounds``)``)`` ``{`\
`      ``common`` ``<-`` `[`intersect`](https://rdrr.io/r/base/sets.html)`(`[`names`](https://rdrr.io/r/base/names.html)`(``internal_estimates``)``, `[`names`](https://rdrr.io/r/base/names.html)`(``lower_bounds``)``)`\
`      ``finite_lower`` ``<-`` `[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``lower_bounds``[``common``]``)`\
`      ``at_lower_bound``[``common``[``finite_lower``]``]`` ``<-`\
`        ``internal_estimates``[``common``[``finite_lower``]``]`` ``<=`\
`          ``lower_bounds``[``common``[``finite_lower``]``]`` ``+`` ``bound_tolerance`\
`    ``}`\
\
`    ``if`` ``(``!`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``upper_bounds``)``)`` ``{`\
`      ``common`` ``<-`` `[`intersect`](https://rdrr.io/r/base/sets.html)`(`[`names`](https://rdrr.io/r/base/names.html)`(``internal_estimates``)``, `[`names`](https://rdrr.io/r/base/names.html)`(``upper_bounds``)``)`\
`      ``finite_upper`` ``<-`` `[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``upper_bounds``[``common``]``)`\
`      ``at_upper_bound``[``common``[``finite_upper``]``]`` ``<-`\
`        ``internal_estimates``[``common``[``finite_upper``]``]`` ``>=`\
`          ``upper_bounds``[``common``[``finite_upper``]``]`` ``-`` ``bound_tolerance`\
`    ``}`\
`  ``}`\
\
`  `[`list`](https://rdrr.io/r/base/list.html)`(`\
`    vcov ``=`` ``vcov_matrix``,`\
`    hessian ``=`` ``hessian``,`\
`    hessian_source ``=`` ``hessian_info``$``source``,`\
`    standard_errors ``=`` ``standard_errors``,`\
`    invalid_standard_error ``=`` ``invalid_standard_error``,`\
`    invalid_standard_error_names ``=`\
`      `[`names`](https://rdrr.io/r/base/names.html)`(``standard_errors``)``[``invalid_standard_error``]``,`\
`    number_invalid_standard_errors ``=`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``invalid_standard_error``)``,`\
`    hessian_eigenvalues ``=`` ``hessian_eigenvalues``,`\
`    hessian_minimum_eigenvalue ``=`` ``if`` ``(`[`length`](https://rdrr.io/r/base/length.html)`(``hessian_eigenvalues``)`` ``>`` ``0L``)`` ``{`\
`      `[`min`](https://rdrr.io/r/base/Extremes.html)`(``hessian_eigenvalues``)`\
`    ``}`` ``else`` ``{`\
`      ``NA_real_`\
`    ``}``,`\
`    hessian_positive_definite ``=`` ``hessian_positive_definite``,`\
`    hessian_condition_number ``=`` ``hessian_condition_number``,`\
`    internal_estimates ``=`` ``internal_estimates``,`\
`    at_lower_bound ``=`` ``at_lower_bound``,`\
`    at_upper_bound ``=`` ``at_upper_bound``,`\
`    parameters_at_bounds ``=`` ``parameter_names``[`\
`      ``at_lower_bound`` ``|`` ``at_upper_bound`\
`    ``]``,`\
`    number_parameters_at_bounds ``=`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``at_lower_bound`` ``|`` ``at_upper_bound``)`\
`  ``)`\
`}`\
\
`set_point_run_multistart`` ``<-`` ``function``(``dynr_model``,`\
`                                     ``n_starts`` ``=`` ``5L``,`\
`                                     ``start_seed`` ``=`` ``42L``,`\
`                                     ``start_jitter`` ``=`` ``0.10``,`\
`                                     ``replication_tolerance`` ``=`` ``1e-4``,`\
`                                     ``verbose`` ``=`` ``TRUE``,`\
`                                     ``debug_flag`` ``=`` ``TRUE``)`` ``{`\
`  ``n_starts`` ``<-`` `[`as.integer`](https://rdrr.io/r/base/integer.html)`(``n_starts``)`\
\
`  ``if`` ``(`[`length`](https://rdrr.io/r/base/length.html)`(``n_starts``)`` ``!=`` ``1L`` ``||`` `[`is.na`](https://rdrr.io/r/base/NA.html)`(``n_starts``)`` ``||`` ``n_starts`` ``<`` ``1L``)`` ``{`\
`    `[`stop`](https://rdrr.io/r/base/stop.html)`(``"n_starts must be a positive integer."``)`\
`  ``}`\
\
`  ``if`` ``(`\
`    `[`length`](https://rdrr.io/r/base/length.html)`(``start_jitter``)`` ``!=`` ``1L`` ``||`\
`      ``!`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``start_jitter``)`` ``||`\
`      ``start_jitter`` ``<`` ``0`\
`  ``)`` ``{`\
`    `[`stop`](https://rdrr.io/r/base/stop.html)`(``"start_jitter must be a nonnegative finite number."``)`\
`  ``}`\
\
`  ``base_start`` ``<-`` ``dynr_model``@``xstart`\
\
`  ``if`` ``(`[`is.null`](https://rdrr.io/r/base/NULL.html)`(`[`names`](https://rdrr.io/r/base/names.html)`(``base_start``)``)``)`` ``{`\
`    `[`names`](https://rdrr.io/r/base/names.html)`(``base_start``)`` ``<-`` ``dynr_model``$``param.names`\
`  ``}`\
\
`  ``lower_bounds`` ``<-`` ``dynr_model``@``lb`\
`  ``upper_bounds`` ``<-`` ``dynr_model``@``ub`\
\
`  ``if`` ``(`[`is.null`](https://rdrr.io/r/base/NULL.html)`(`[`names`](https://rdrr.io/r/base/names.html)`(``lower_bounds``)``)``)`` ``{`\
`    `[`names`](https://rdrr.io/r/base/names.html)`(``lower_bounds``)`` ``<-`` ``dynr_model``$``param.names`\
`  ``}`\
`  ``if`` ``(`[`is.null`](https://rdrr.io/r/base/NULL.html)`(`[`names`](https://rdrr.io/r/base/names.html)`(``upper_bounds``)``)``)`` ``{`\
`    `[`names`](https://rdrr.io/r/base/names.html)`(``upper_bounds``)`` ``<-`` ``dynr_model``$``param.names`\
`  ``}`\
\
`  ``lower_bounds`` ``<-`` ``lower_bounds``[`[`names`](https://rdrr.io/r/base/names.html)`(``base_start``)``]`\
`  ``upper_bounds`` ``<-`` ``upper_bounds``[`[`names`](https://rdrr.io/r/base/names.html)`(``base_start``)``]`\
\
`  `[`set.seed`](https://rdrr.io/r/base/Random.html)`(``start_seed``)`\
\
`  ``start_table`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`    start ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``n_starts``)``,`\
`    finite_solution ``=`` ``FALSE``,`\
`    neg_log_likelihood ``=`` ``NA_real_``,`\
`    error ``=`` ``NA_character_``,`\
`    stringsAsFactors ``=`` ``FALSE`\
`  ``)`\
\
`  ``best_nll`` ``<-`` ``Inf`\
`  ``best_fit`` ``<-`` ``NULL`\
`  ``best_internal_start`` ``<-`` ``NULL`\
\
`  ``for`` ``(``start_index`` ``in`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``n_starts``)``)`` ``{`\
`    ``model_start`` ``<-`` ``dynr_model`\
`    ``start_values`` ``<-`` ``base_start`\
\
`    ``if`` ``(``start_index`` ``>`` ``1L`` ``&&`` ``start_jitter`` ``>`` ``0``)`` ``{`\
`      ``jitter_scale`` ``<-`` ``start_jitter`` ``*`` `[`pmax`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``base_start``)``, ``1``)`\
`      ``start_values`` ``<-`` ``base_start`` ``+`\
`        ``stats``::`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(`[`length`](https://rdrr.io/r/base/length.html)`(``base_start``)``, sd ``=`` ``jitter_scale``)`\
`      `[`names`](https://rdrr.io/r/base/names.html)`(``start_values``)`` ``<-`` `[`names`](https://rdrr.io/r/base/names.html)`(``base_start``)`\
\
`      ``finite_lower`` ``<-`` `[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``lower_bounds``)`\
`      ``finite_upper`` ``<-`` `[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``upper_bounds``)`\
\
`      ``start_values``[``finite_lower``]`` ``<-`` `[`pmax`](https://rdrr.io/r/base/Extremes.html)`(`\
`        ``start_values``[``finite_lower``]``,`\
`        ``lower_bounds``[``finite_lower``]`\
`      ``)`\
`      ``start_values``[``finite_upper``]`` ``<-`` `[`pmin`](https://rdrr.io/r/base/Extremes.html)`(`\
`        ``start_values``[``finite_upper``]``,`\
`        ``upper_bounds``[``finite_upper``]`\
`      ``)`\
`    ``}`\
\
`    ``model_start``@``xstart`` ``<-`` ``start_values`\
\
`    ``optimization_fit`` ``<-`` `[`tryCatch`](https://rdrr.io/r/base/conditions.html)`(`\
`      ``dynr``::`[`dynr.cook`](https://rdrr.io/pkg/dynr/man/dynr.cook.html)`(`\
`        ``model_start``,`\
`        optimization_flag ``=`` ``TRUE``,`\
`        hessian_flag ``=`` ``FALSE``,`\
`        verbose ``=`` ``verbose``,`\
`        debug_flag ``=`` ``debug_flag`\
`      ``)``,`\
`      error ``=`` ``function``(``e``)`` ``e`\
`    ``)`\
\
`    ``if`` ``(`[`inherits`](https://rdrr.io/r/base/class.html)`(``optimization_fit``, ``"error"``)``)`` ``{`\
`      ``start_table``$``error``[``start_index``]`` ``<-`` `[`conditionMessage`](https://rdrr.io/r/base/conditions.html)`(``optimization_fit``)`\
`      ``next`\
`    ``}`\
\
`    ``current_nll`` ``<-`` ``set_point_get_neg_log_likelihood``(``optimization_fit``)`\
`    ``start_table``$``neg_log_likelihood``[``start_index``]`` ``<-`` ``current_nll`\
`    ``start_table``$``finite_solution``[``start_index``]`` ``<-`` `[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``current_nll``)`\
\
`    ``if`` ``(`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``current_nll``)`` ``&&`` ``current_nll`` ``<`` ``best_nll``)`` ``{`\
`      ``best_nll`` ``<-`` ``current_nll`\
`      ``best_fit`` ``<-`` ``optimization_fit`\
`      ``best_internal_start`` ``<-`` ``optimization_fit``@``fitted.parameters`\
\
`      ``if`` ``(`[`is.null`](https://rdrr.io/r/base/NULL.html)`(`[`names`](https://rdrr.io/r/base/names.html)`(``best_internal_start``)``)``)`` ``{`\
`        `[`names`](https://rdrr.io/r/base/names.html)`(``best_internal_start``)`` ``<-`` `[`names`](https://rdrr.io/r/base/names.html)`(``base_start``)`\
`      ``}`\
`    ``}`\
`  ``}`\
\
`  ``if`` ``(`\
`    `[`is.null`](https://rdrr.io/r/base/NULL.html)`(``best_fit``)`` ``||`\
`      `[`is.null`](https://rdrr.io/r/base/NULL.html)`(``best_internal_start``)`` ``||`\
`      ``!`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``best_nll``)`\
`  ``)`` ``{`\
`    `[`stop`](https://rdrr.io/r/base/stop.html)`(``"None of the multistart optimizations returned a finite likelihood."``)`\
`  ``}`\
\
`  ``replicated`` ``<-`\
`    `[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``start_table``$``neg_log_likelihood``)`` ``&`\
`      `[`abs`](https://rdrr.io/r/base/MathFun.html)`(``start_table``$``neg_log_likelihood`` ``-`` ``best_nll``)`` ``<=`` ``replication_tolerance`\
\
`  ``start_table``$``replicates_best`` ``<-`` ``replicated`\
\
`  `[`list`](https://rdrr.io/r/base/list.html)`(`\
`    best_fit ``=`` ``best_fit``,`\
`    best_internal_start ``=`` ``best_internal_start``,`\
`    best_neg_log_likelihood ``=`` ``best_nll``,`\
`    start_table ``=`` ``start_table``,`\
`    replicated_optimum_count ``=`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``replicated``)``,`\
`    optimum_replicated ``=`` ``if`` ``(``n_starts`` ``>`` ``1L``)`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``replicated``)`` ``>=`` ``2L`` ``else`` ``NA``,`\
`    n_starts ``=`` ``n_starts``,`\
`    start_seed ``=`` ``start_seed``,`\
`    start_jitter ``=`` ``start_jitter``,`\
`    jitter_scale ``=`` ``"dynr_internal_xstart_ldl"``,`\
`    replication_tolerance ``=`` ``replication_tolerance`\
`  ``)`\
`}`\
\
`set_point_linear_combination`` ``<-`` ``function``(``estimates``,`\
`                                         ``vcov_matrix``,`\
`                                         ``weights``,`\
`                                         ``level`` ``=`` ``0.95``)`` ``{`\
`  ``weights`` ``<-`` ``weights``[``weights`` ``!=`` ``0``]`\
`  ``missing`` ``<-`` `[`setdiff`](https://rdrr.io/r/base/sets.html)`(`[`names`](https://rdrr.io/r/base/names.html)`(``weights``)``, `[`names`](https://rdrr.io/r/base/names.html)`(``estimates``)``)`\
\
`  ``if`` ``(`[`length`](https://rdrr.io/r/base/length.html)`(``missing``)`` ``>`` ``0L``)`` ``{`\
`    `[`stop`](https://rdrr.io/r/base/stop.html)`(``"Missing parameters for linear combination: "``, `[`paste`](https://rdrr.io/r/base/paste.html)`(``missing``, collapse ``=`` ``", "``)``)`\
`  ``}`\
\
`  ``estimate`` ``<-`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``weights`` ``*`` ``estimates``[`[`names`](https://rdrr.io/r/base/names.html)`(``weights``)``]``)`\
`  ``standard_error`` ``<-`` ``NA_real_`\
\
`  ``if`` ``(`\
`    ``!`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``vcov_matrix``)`` ``&&`\
`      `[`all`](https://rdrr.io/r/base/all.html)`(`[`names`](https://rdrr.io/r/base/names.html)`(``weights``)`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``vcov_matrix``)``)`\
`  ``)`` ``{`\
`    ``V`` ``<-`` ``vcov_matrix``[`[`names`](https://rdrr.io/r/base/names.html)`(``weights``)``, `[`names`](https://rdrr.io/r/base/names.html)`(``weights``)``, drop ``=`` ``FALSE``]`\
`    ``variance`` ``<-`` `[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(`[`t`](https://rdrr.io/r/base/t.html)`(``weights``)`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` ``V`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` ``weights``)`\
`    ``if`` ``(`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``variance``)`` ``&&`` ``variance`` ``>=`` ``0``)`` ``{`\
`      ``standard_error`` ``<-`` `[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(``variance``)`\
`    ``}`\
`  ``}`\
\
`  ``z`` ``<-`` ``stats``::`[`qnorm`](https://rdrr.io/r/stats/Normal.html)`(``1`` ``-`` ``(``1`` ``-`` ``level``)`` ``/`` ``2``)`\
\
`  `[`c`](https://rdrr.io/r/base/c.html)`(`\
`    estimate ``=`` ``estimate``,`\
`    standard_error ``=`` ``standard_error``,`\
`    lower ``=`` ``if`` ``(`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``standard_error``)``)`` ``estimate`` ``-`` ``z`` ``*`` ``standard_error`` ``else`` ``NA_real_``,`\
`    upper ``=`` ``if`` ``(`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``standard_error``)``)`` ``estimate`` ``+`` ``z`` ``*`` ``standard_error`` ``else`` ``NA_real_`\
`  ``)`\
`}`\
\
`## ---------------------------------------------------------------------------`\
`## Shared model-fitting function`\
`## ---------------------------------------------------------------------------`\
\
`data_analysis_set_points_var_4`` ``<-`` ``function``(`\
`  ``slow_model`` ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"phase"``, ``"static"``)``,`\
`  ``overwrite`` ``=`` ``FALSE``,`\
`  ``initial_deviation_variance`` ``=`` ``1e-6``,`\
`  ``measurement_error_variance`` ``=`` ``1e-4``,`\
`  ``result_tag`` ``=`` ``NULL``,`\
`  ``beta_ar_start`` ``=`` ``0.20``,`\
`  ``beta_cr_start`` ``=`` ``0.00``,`\
`  ``process_var_start`` ``=`` ``0.20``,`\
`  ``random_intercept_ridge`` ``=`` ``1e-4``,`\
`  ``center_observed`` ``=`` ``FALSE``,`\
`  ``hessian_flag`` ``=`` ``TRUE``,`\
`  ``maxeval`` ``=`` ``100000``,`\
`  ``final_likelihood_tolerance`` ``=`` ``1e-6``,`\
`  ``n_starts`` ``=`` ``5L``,`\
`  ``start_seed`` ``=`` ``42L``,`\
`  ``start_jitter`` ``=`` ``0.10``,`\
`  ``replication_tolerance`` ``=`` ``1e-4``,`\
`  ``verbose`` ``=`` ``TRUE``,`\
`  ``debug_flag`` ``=`` ``TRUE`\
`)`` ``{`\
`  ``slow_model`` ``<-`` `[`match.arg`](https://rdrr.io/r/base/match.arg.html)`(``slow_model``)`\
\
`  ``if`` ``(`\
`    `[`length`](https://rdrr.io/r/base/length.html)`(``initial_deviation_variance``)`` ``!=`` ``1L`` ``||`\
`      ``!`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``initial_deviation_variance``)`` ``||`\
`      ``initial_deviation_variance`` ``<=`` ``0`\
`  ``)`` ``{`\
`    `[`stop`](https://rdrr.io/r/base/stop.html)`(``"initial_deviation_variance must be one positive finite number."``)`\
`  ``}`\
\
`  ``if`` ``(`\
`    `[`length`](https://rdrr.io/r/base/length.html)`(``measurement_error_variance``)`` ``!=`` ``1L`` ``||`\
`      ``!`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``measurement_error_variance``)`` ``||`\
`      ``measurement_error_variance`` ``<=`` ``0`\
`  ``)`` ``{`\
`    `[`stop`](https://rdrr.io/r/base/stop.html)`(``"measurement_error_variance must be one positive finite number."``)`\
`  ``}`\
\
`  ``root`` ``<-`` ``rprojroot``::`[`is_rstudio_project`](https://rprojroot.r-lib.org/reference/criteria.html)\
`  ``raw_data`` ``<-`` ``root``$``find_file``(``".setup"``, ``"data-private"``, ``"daily.Rds"``)`\
\
`  ``if`` ``(``!`[`file.exists`](https://rdrr.io/r/base/files.html)`(``raw_data``)``)`` ``{`\
`    `[`message`](https://rdrr.io/r/base/message.html)`(``"Raw data file does not exist: "``, ``raw_data``)`\
`    `[`return`](https://rdrr.io/r/base/function.html)`(`[`invisible`](https://rdrr.io/r/base/invisible.html)`(``NULL``)``)`\
`  ``}`\
\
`  ``data_analysis_daily``(``overwrite ``=`` ``FALSE``)`\
\
`  ``emotion_daily`` ``<-`` ``root``$``find_file``(``".setup"``, ``"data-private"``, ``"emotion-data.Rds"``)`\
\
`  ``if`` ``(``!`[`file.exists`](https://rdrr.io/r/base/files.html)`(``emotion_daily``)``)`` ``{`\
`    `[`stop`](https://rdrr.io/r/base/stop.html)`(``"Processed data file not found: "``, ``emotion_daily``)`\
`  ``}`\
\
`  ``tag`` ``<-`` ``set_point_result_tag``(``slow_model ``=`` ``slow_model``)`\
`  ``## A sensitivity fit (for example another initial condition) is saved under its`\
`  ``## own folder so that it never replaces the primary results.`\
`  ``if`` ``(``!`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``result_tag``)``)`` ``{`\
`    ``tag`` ``<-`` ``result_tag`\
`  ``}`\
\
`  ``if`` ``(``!``overwrite``)`` ``{`\
`    ``cached`` ``<-`` ``set_point_read_results``(``tag ``=`` ``tag``, root ``=`` ``root``)`\
`    ``if`` ``(`\
`      ``!`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``cached``)`` ``&&`\
`        `[`identical`](https://rdrr.io/r/base/identical.html)`(``cached``$``analysis_version``, ``"manuscript_aligned_z_state_v1"``)`` ``&&`\
`        `[`identical`](https://rdrr.io/r/base/identical.html)`(``cached``$``slow_model``, ``slow_model``)`\
`    ``)`` ``{`\
`      `[`return`](https://rdrr.io/r/base/function.html)`(`[`invisible`](https://rdrr.io/r/base/invisible.html)`(``cached``)``)`\
`    ``}`\
`  ``}`\
\
`  `[`cat`](https://rdrr.io/r/base/cat.html)`(``"\ndata_analysis_set_points_var_4: slow_model = "``, ``slow_model``, ``"\n"``, sep ``=`` ``""``)`\
\
`  `[`Sys.setenv`](https://rdrr.io/r/base/Sys.setenv.html)`(`\
`    OMP_NUM_THREADS ``=`` ``"1"``,`\
`    MKL_NUM_THREADS ``=`` ``"1"``,`\
`    OPENBLAS_NUM_THREADS ``=`` ``"1"`\
`  ``)`\
\
`  ``data`` ``<-`` `[`readRDS`](https://rdrr.io/r/base/readRDS.html)`(``emotion_daily``)`\
\
`  ``required_vars`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(`\
`    ``"PID"``, ``"DAY_IN_STUDY"``, ``"PHASE"``, ``"PHASE_INTERVENTION"``, ``"PHASE_POST"``,`\
`    ``"PE10"``, ``"NE10"``, ``"DAILYMED_INF"``, ``"DAILYINT"`\
`  ``)`\
\
`  ``missing_vars`` ``<-`` `[`setdiff`](https://rdrr.io/r/base/sets.html)`(``required_vars``, `[`names`](https://rdrr.io/r/base/names.html)`(``data``)``)`\
`  ``if`` ``(`[`length`](https://rdrr.io/r/base/length.html)`(``missing_vars``)`` ``>`` ``0L``)`` ``{`\
`    `[`stop`](https://rdrr.io/r/base/stop.html)`(``"Missing required variables: "``, `[`paste`](https://rdrr.io/r/base/paste.html)`(``missing_vars``, collapse ``=`` ``", "``)``)`\
`  ``}`\
\
`  ``data`` ``<-`` ``data``[`[`order`](https://rdrr.io/r/base/order.html)`(``data``$``PID``, ``data``$``DAY_IN_STUDY``)``, , drop ``=`` ``FALSE``]`\
\
`  ``if`` ``(`[`any`](https://rdrr.io/r/base/any.html)`(`[`duplicated`](https://rdrr.io/r/base/duplicated.html)`(``data``[``, `[`c`](https://rdrr.io/r/base/c.html)`(``"PID"``, ``"DAY_IN_STUDY"``)``]``)``)``)`` ``{`\
`    `[`stop`](https://rdrr.io/r/base/stop.html)`(``"There are duplicated PID-DAY_IN_STUDY rows."``)`\
`  ``}`\
\
`  ``day_difference`` ``<-`` `[`ave`](https://rdrr.io/r/stats/ave.html)`(`\
`    ``data``$``DAY_IN_STUDY``,`\
`    ``data``$``PID``,`\
`    FUN ``=`` ``function``(``x``)`` `[`c`](https://rdrr.io/r/base/c.html)`(``NA_real_``, `[`diff`](https://rdrr.io/r/base/diff.html)`(``x``)``)`\
`  ``)`\
\
`  ``if`` ``(`[`any`](https://rdrr.io/r/base/any.html)`(``day_difference``[``!`[`is.na`](https://rdrr.io/r/base/NA.html)`(``day_difference``)``]`` ``!=`` ``1``)``)`` ``{`\
`    `[`stop`](https://rdrr.io/r/base/stop.html)`(`\
`      ``"The model assumes a complete one-day schedule within participant. "``,`\
`      ``"At least one adjacent DAY_IN_STUDY difference is not one."`\
`    ``)`\
`  ``}`\
\
`  ``if`` ``(`[`any`](https://rdrr.io/r/base/any.html)`(`[`is.na`](https://rdrr.io/r/base/NA.html)`(``data``$``PHASE``)``)``)`` ``{`\
`    `[`stop`](https://rdrr.io/r/base/stop.html)`(``"PHASE is missing for at least one scheduled row."``)`\
`  ``}`\
\
`  `[`library`](https://rdrr.io/r/base/library.html)`(`[`dynr`](https://dynrr.github.io/)`)`\
\
`  ``observed`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"PE10"``, ``"NE10"``, ``"DAILYMED_INF"``, ``"DAILYINT"``)`\
`  ``k`` ``<-`` `[`length`](https://rdrr.io/r/base/length.html)`(``observed``)`\
\
`  ``z_names`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"z_"``, ``observed``)`\
`  ``set_point_deviation_names`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"u_"``, ``observed``)`\
`  ``latent`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``z_names``, ``set_point_deviation_names``)`\
`  ``p`` ``<-`` `[`length`](https://rdrr.io/r/base/length.html)`(``latent``)`\
`  ``z_index`` ``<-`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)`\
`  ``set_point_index`` ``<-`` ``k`` ``+`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)`\
\
`  ``grand_means`` ``<-`` `[`setNames`](https://rdrr.io/r/stats/setNames.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(``0``, ``k``)``, ``observed``)`\
\
`  ``if`` ``(``center_observed``)`` ``{`\
`    ``grand_means`` ``<-`` `[`vapply`](https://rdrr.io/r/base/lapply.html)`(`\
`      ``data``[``, ``observed``, drop ``=`` ``FALSE``]``,`\
`      ``mean``,`\
`      `[`numeric`](https://rdrr.io/r/base/numeric.html)`(``1``)``,`\
`      na.rm ``=`` ``TRUE`\
`    ``)`\
`    ``data``[``, ``observed``]`` ``<-`` `[`sweep`](https://rdrr.io/r/base/sweep.html)`(`\
`      ``data``[``, ``observed``, drop ``=`` ``FALSE``]``,`\
`      ``2``,`\
`      ``grand_means``,`\
`      ``"-"`\
`    ``)`\
`  ``}`\
\
`  ``## -------------------------------------------------------------------------`\
`  ``## Slow-model covariates`\
`  ``## -------------------------------------------------------------------------`\
`  ``exo_names`` ``<-`` `[`character`](https://rdrr.io/r/base/character.html)`(``0``)`\
\
`  ``if`` ``(``slow_model`` ``==`` ``"phase"``)`` ``{`\
`    ``exo_names`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"PHASE_INTERVENTION"``, ``"PHASE_POST"``)`\
`  ``}`\
\
`  ``dynr_data_args`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(`\
`    dataframe ``=`` ``data``,`\
`    id ``=`` ``"PID"``,`\
`    time ``=`` ``"DAY_IN_STUDY"``,`\
`    observed ``=`` ``observed`\
`  ``)`\
\
`  ``if`` ``(`[`length`](https://rdrr.io/r/base/length.html)`(``exo_names``)`` ``>`` ``0L``)`` ``{`\
`    ``dynr_data_args``$``covariates`` ``<-`` ``exo_names`\
`  ``}`\
\
`  ``dynr_data`` ``<-`` `[`do.call`](https://rdrr.io/r/base/do.call.html)`(``dynr.data``, ``dynr_data_args``)`\
\
`  ``## -------------------------------------------------------------------------`\
`  ``## Starts for kappa, phase effects, and between-person set-point covariance`\
`  ``## -------------------------------------------------------------------------`\
`  ``phase_means`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`\
`    ``NA_real_``,`\
`    nrow ``=`` ``k``,`\
`    ncol ``=`` ``3L``,`\
`    dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``observed``, `[`c`](https://rdrr.io/r/base/c.html)`(``"initial"``, ``"intervention"``, ``"post"``)``)`\
`  ``)`\
\
`  ``for`` ``(``j`` ``in`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``)`` ``{`\
`    ``for`` ``(``phase_name`` ``in`` `[`colnames`](https://rdrr.io/r/base/colnames.html)`(``phase_means``)``)`` ``{`\
`      ``value`` ``<-`` `[`mean`](https://rdrr.io/r/base/mean.html)`(`\
`        ``data``[[``observed``[``j``]``]``]``[``data``$``PHASE`` ``==`` ``phase_name``]``,`\
`        na.rm ``=`` ``TRUE`\
`      ``)`\
`      ``phase_means``[``j``, ``phase_name``]`` ``<-`` ``if`` ``(`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``value``)``)`` ``value`` ``else`` ``NA_real_`\
`    ``}`\
`  ``}`\
\
`  ``kappa_start`` ``<-`` `[`setNames`](https://rdrr.io/r/stats/setNames.html)`(``phase_means``[``, ``"initial"``]``, ``observed``)`\
`  ``overall_means`` ``<-`` `[`vapply`](https://rdrr.io/r/base/lapply.html)`(`\
`    ``data``[``, ``observed``, drop ``=`` ``FALSE``]``,`\
`    ``mean``,`\
`    `[`numeric`](https://rdrr.io/r/base/numeric.html)`(``1``)``,`\
`    na.rm ``=`` ``TRUE`\
`  ``)`\
`  ``kappa_start``[``!`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``kappa_start``)``]`` ``<-`\
`    ``overall_means``[``!`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``kappa_start``)``]`\
\
`  ``delta_intervention_start`` ``<-`\
`    ``phase_means``[``, ``"intervention"``]`` ``-`` ``phase_means``[``, ``"initial"``]`\
`  ``delta_post_start`` ``<-`` ``phase_means``[``, ``"post"``]`` ``-`` ``phase_means``[``, ``"initial"``]`\
`  ``delta_intervention_start``[``!`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``delta_intervention_start``)``]`` ``<-`` ``0`\
`  ``delta_post_start``[``!`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``delta_post_start``)``]`` ``<-`` ``0`\
\
`  ``pid_levels`` ``<-`` `[`unique`](https://rdrr.io/r/base/unique.html)`(``data``$``PID``)`\
`  ``pid_character`` ``<-`` `[`as.character`](https://rdrr.io/r/base/character.html)`(``data``$``PID``)`\
\
`  ``participant_initial_means`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`\
`    ``NA_real_``,`\
`    nrow ``=`` `[`length`](https://rdrr.io/r/base/length.html)`(``pid_levels``)``,`\
`    ncol ``=`` ``k``,`\
`    dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(`[`as.character`](https://rdrr.io/r/base/character.html)`(``pid_levels``)``, ``observed``)`\
`  ``)`\
\
`  ``participant_wide_means`` ``<-`` ``participant_initial_means`\
\
`  ``for`` ``(``j`` ``in`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``)`` ``{`\
`    ``y`` ``<-`` ``data``[[``observed``[``j``]``]``]`\
\
`    ``initial_by_pid`` ``<-`` `[`tapply`](https://rdrr.io/r/base/tapply.html)`(`\
`      ``y``[``data``$``PHASE`` ``==`` ``"initial"``]``,`\
`      ``pid_character``[``data``$``PHASE`` ``==`` ``"initial"``]``,`\
`      ``mean``,`\
`      na.rm ``=`` ``TRUE`\
`    ``)`\
\
`    ``wide_by_pid`` ``<-`` `[`tapply`](https://rdrr.io/r/base/tapply.html)`(``y``, ``pid_character``, ``mean``, na.rm ``=`` ``TRUE``)`\
\
`    ``initial_values`` ``<-`` `[`unname`](https://rdrr.io/r/base/unname.html)`(``initial_by_pid``[`[`as.character`](https://rdrr.io/r/base/character.html)`(``pid_levels``)``]``)`\
`    ``wide_values`` ``<-`` `[`unname`](https://rdrr.io/r/base/unname.html)`(``wide_by_pid``[`[`as.character`](https://rdrr.io/r/base/character.html)`(``pid_levels``)``]``)`\
\
`    ``initial_values``[``!`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``initial_values``)``]`` ``<-`\
`      ``wide_values``[``!`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``initial_values``)``]`\
`    ``initial_values``[``!`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``initial_values``)``]`` ``<-`` ``kappa_start``[``j``]`\
`    ``wide_values``[``!`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``wide_values``)``]`` ``<-`` ``kappa_start``[``j``]`\
\
`    ``participant_initial_means``[``, ``j``]`` ``<-`` ``initial_values`\
`    ``participant_wide_means``[``, ``j``]`` ``<-`` ``wide_values`\
`  ``}`\
\
`  ``random_intercept_cov_start`` ``<-`` `[`cov`](https://rdrr.io/r/stats/cor.html)`(`\
`    ``participant_initial_means``,`\
`    use ``=`` ``"pairwise.complete.obs"`\
`  ``)`\
\
`  ``random_intercept_cov_start`` ``<-`` ``set_point_make_positive_definite``(`\
`    ``random_intercept_cov_start``,`\
`    ridge ``=`` ``random_intercept_ridge`\
`  ``)`\
\
`  ``## -------------------------------------------------------------------------`\
`  ``## Initial condition: z_1 approximately zero; u random and time invariant`\
`  ``## -------------------------------------------------------------------------`\
`  ``values.inistate`` ``<-`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``0``, ``p``)`\
`  ``params.inistate`` ``<-`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``"fixed"``, ``p``)`\
\
`  ``values.inicov`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(``0``, nrow ``=`` ``p``, ncol ``=`` ``p``)`\
`  ``values.inicov``[``z_index``, ``z_index``]`` ``<-`\
`    `[`diag`](https://rdrr.io/pkg/dynr/man/diag-character-method.html)`(``initial_deviation_variance``, nrow ``=`` ``k``)`\
`  ``values.inicov``[``set_point_index``, ``set_point_index``]`` ``<-`\
`    ``random_intercept_cov_start`\
\
`  ``params.inicov`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(``"fixed"``, nrow ``=`` ``p``, ncol ``=`` ``p``)`\
`  ``random_intercept_cov_names`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`\
`    ``"fixed"``,`\
`    nrow ``=`` ``k``,`\
`    ncol ``=`` ``k``,`\
`    dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``observed``, ``observed``)`\
`  ``)`\
\
`  ``for`` ``(``row`` ``in`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``)`` ``{`\
`    ``for`` ``(``column`` ``in`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``row``)``)`` ``{`\
`      ``parameter_name`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"tau_kappa_"``, ``row``, ``"_"``, ``column``)`\
`      ``random_intercept_cov_names``[``row``, ``column``]`` ``<-`` ``parameter_name`\
`      ``random_intercept_cov_names``[``column``, ``row``]`` ``<-`` ``parameter_name`\
`      ``params.inicov``[``set_point_index``[``row``]``, ``set_point_index``[``column``]``]`` ``<-`\
`        ``parameter_name`\
`      ``params.inicov``[``set_point_index``[``column``]``, ``set_point_index``[``row``]``]`` ``<-`\
`        ``parameter_name`\
`    ``}`\
`  ``}`\
\
`  ``dynr_initial`` ``<-`` `[`prep.initial`](https://rdrr.io/pkg/dynr/man/prep.initial.html)`(`\
`    values.inistate ``=`` ``values.inistate``,`\
`    params.inistate ``=`` ``params.inistate``,`\
`    values.inicov ``=`` ``values.inicov``,`\
`    params.inicov ``=`` ``params.inicov`\
`  ``)`\
\
`  ``## -------------------------------------------------------------------------`\
`  ``## Measurement model: y = kappa + z + u + slow covariates + e`\
`  ``## -------------------------------------------------------------------------`\
`  ``values.load`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(``0``, nrow ``=`` ``k``, ncol ``=`` ``p``)`\
`  ``values.load``[``, ``z_index``]`` ``<-`` `[`diag`](https://rdrr.io/pkg/dynr/man/diag-character-method.html)`(``k``)`\
`  ``values.load``[``, ``set_point_index``]`` ``<-`` `[`diag`](https://rdrr.io/pkg/dynr/man/diag-character-method.html)`(``k``)`\
`  ``params.load`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(``"fixed"``, nrow ``=`` ``k``, ncol ``=`` ``p``)`\
\
`  ``kappa_names`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"kappa_"``, `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``)`\
`  ``values.int`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`\
`    `[`unname`](https://rdrr.io/r/base/unname.html)`(``kappa_start``)``,`\
`    nrow ``=`` ``k``,`\
`    ncol ``=`` ``1``,`\
`    dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``observed``, ``"intercept"``)`\
`  ``)`\
`  ``params.int`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`\
`    ``kappa_names``,`\
`    nrow ``=`` ``k``,`\
`    ncol ``=`` ``1``,`\
`    dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``observed``, ``"intercept"``)`\
`  ``)`\
\
`  ``exo_parameter_names`` ``<-`` `[`character`](https://rdrr.io/r/base/character.html)`(``0``)`\
`  ``values.exo`` ``<-`` ``NULL`\
`  ``params.exo`` ``<-`` ``NULL`\
\
`  ``if`` ``(``slow_model`` ``==`` ``"phase"``)`` ``{`\
`    ``values.exo`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(`\
`      intervention ``=`` `[`unname`](https://rdrr.io/r/base/unname.html)`(``delta_intervention_start``)``,`\
`      post ``=`` `[`unname`](https://rdrr.io/r/base/unname.html)`(``delta_post_start``)`\
`    ``)`\
`    ``params.exo`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(``"fixed"``, nrow ``=`` ``k``, ncol ``=`` ``2L``)`\
\
`    ``delta_intervention_names`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"delta_"``, `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``, ``"_I"``)`\
`    ``delta_post_names`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"delta_"``, `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``, ``"_P"``)`\
`    ``params.exo``[``, ``1``]`` ``<-`` ``delta_intervention_names`\
`    ``params.exo``[``, ``2``]`` ``<-`` ``delta_post_names`\
`    `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``values.exo``)`` ``<-`` `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``params.exo``)`` ``<-`` ``observed`\
`    `[`colnames`](https://rdrr.io/r/base/colnames.html)`(``values.exo``)`` ``<-`` `[`colnames`](https://rdrr.io/r/base/colnames.html)`(``params.exo``)`` ``<-`` ``exo_names`\
`    ``exo_parameter_names`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``delta_intervention_names``, ``delta_post_names``)`\
`  ``}`\
\
`  ``measurement_args`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(`\
`    values.load ``=`` ``values.load``,`\
`    params.load ``=`` ``params.load``,`\
`    values.int ``=`` ``values.int``,`\
`    params.int ``=`` ``params.int``,`\
`    obs.names ``=`` ``observed``,`\
`    state.names ``=`` ``latent`\
`  ``)`\
\
`  ``if`` ``(`[`length`](https://rdrr.io/r/base/length.html)`(``exo_names``)`` ``>`` ``0L``)`` ``{`\
`    ``measurement_args``$``values.exo`` ``<-`` ``values.exo`\
`    ``measurement_args``$``params.exo`` ``<-`` ``params.exo`\
`    ``measurement_args``$``exo.names`` ``<-`` ``exo_names`\
`  ``}`\
\
`  ``dynr_measurement`` ``<-`` `[`do.call`](https://rdrr.io/r/base/do.call.html)`(``prep.measurement``, ``measurement_args``)`\
\
`  ``## -------------------------------------------------------------------------`\
`  ``## Fast dynamics: z_t = B z_t-1 + epsilon_t; u_t = u_t-1`\
`  ``## -------------------------------------------------------------------------`\
`  ``all_beta`` ``<-`` `[`unlist`](https://rdrr.io/r/base/unlist.html)`(`\
`    `[`lapply`](https://rdrr.io/r/base/lapply.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``, ``function``(``row``)`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"beta_"``, ``row``, ``"_"``, `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``)``)``,`\
`    use.names ``=`` ``FALSE`\
`  ``)`\
`  ``diagonal_beta`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"beta_"``, `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``, ``"_"``, `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``)`\
`  ``cross_beta`` ``<-`` `[`setdiff`](https://rdrr.io/r/base/sets.html)`(``all_beta``, ``diagonal_beta``)`\
\
`  ``z_formula`` ``<-`` `[`lapply`](https://rdrr.io/r/base/lapply.html)`(`\
`    `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``,`\
`    ``function``(``row``)`` ``{`\
`      ``terms`` ``<-`` `[`vapply`](https://rdrr.io/r/base/lapply.html)`(`\
`        `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``,`\
`        ``function``(``column``)`` ``{`\
`          `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"beta_"``, ``row``, ``"_"``, ``column``, ``" * "``, ``z_names``[``column``]``)`\
`        ``}``,`\
`        `[`character`](https://rdrr.io/r/base/character.html)`(``1``)`\
`      ``)`\
`      `[`as.formula`](https://rdrr.io/r/stats/formula.html)`(`[`paste0`](https://rdrr.io/r/base/paste.html)`(``z_names``[``row``]``, ``" ~ "``, `[`paste`](https://rdrr.io/r/base/paste.html)`(``terms``, collapse ``=`` ``" + "``)``)``)`\
`    ``}`\
`  ``)`\
\
`  ``set_point_state_formula`` ``<-`` `[`lapply`](https://rdrr.io/r/base/lapply.html)`(`\
`    ``set_point_deviation_names``,`\
`    ``function``(``x``)`` `[`as.formula`](https://rdrr.io/r/stats/formula.html)`(`[`paste0`](https://rdrr.io/r/base/paste.html)`(``x``, ``" ~ "``, ``x``)``)`\
`  ``)`\
\
`  ``beta_start`` ``<-`` `[`setNames`](https://rdrr.io/r/stats/setNames.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(``beta_cr_start``, `[`length`](https://rdrr.io/r/base/length.html)`(``all_beta``)``)``, ``all_beta``)`\
`  ``beta_start``[``diagonal_beta``]`` ``<-`` ``beta_ar_start`\
\
`  ``dynr_dynamics`` ``<-`` `[`prep.formulaDynamics`](https://rdrr.io/pkg/dynr/man/prep.formulaDynamics.html)`(`\
`    formula ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``z_formula``, ``set_point_state_formula``)``,`\
`    startval ``=`` ``beta_start``,`\
`    isContinuousTime ``=`` ``FALSE`\
`  ``)`\
\
`  ``## -------------------------------------------------------------------------`\
`  ``## Noise: full innovation covariance for z; exactly zero process noise for u`\
`  ``## -------------------------------------------------------------------------`\
`  ``values.latent`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(``0``, nrow ``=`` ``p``, ncol ``=`` ``p``)`\
`  `[`diag`](https://rdrr.io/pkg/dynr/man/diag-character-method.html)`(``values.latent``)``[``z_index``]`` ``<-`` ``process_var_start`\
`  ``params.latent`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(``"fixed"``, nrow ``=`` ``p``, ncol ``=`` ``p``)`\
\
`  ``fast_cov_names`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`\
`    ``"fixed"``,`\
`    nrow ``=`` ``k``,`\
`    ncol ``=`` ``k``,`\
`    dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``observed``, ``observed``)`\
`  ``)`\
\
`  ``for`` ``(``row`` ``in`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``)`` ``{`\
`    ``for`` ``(``column`` ``in`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``row``)``)`` ``{`\
`      ``parameter_name`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"psi_"``, ``row``, ``"_"``, ``column``)`\
`      ``fast_cov_names``[``row``, ``column``]`` ``<-`` ``parameter_name`\
`      ``fast_cov_names``[``column``, ``row``]`` ``<-`` ``parameter_name`\
`      ``params.latent``[``z_index``[``row``]``, ``z_index``[``column``]``]`` ``<-`` ``parameter_name`\
`      ``params.latent``[``z_index``[``column``]``, ``z_index``[``row``]``]`` ``<-`` ``parameter_name`\
`    ``}`\
`  ``}`\
\
`  ``values.observed`` ``<-`` `[`diag`](https://rdrr.io/pkg/dynr/man/diag-character-method.html)`(``measurement_error_variance``, nrow ``=`` ``k``)`\
`  ``params.observed`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(``"fixed"``, nrow ``=`` ``k``, ncol ``=`` ``k``)`\
\
`  ``dynr_noise`` ``<-`` `[`prep.noise`](https://rdrr.io/pkg/dynr/man/prep.noise.html)`(`\
`    values.latent ``=`` ``values.latent``,`\
`    params.latent ``=`` ``params.latent``,`\
`    values.observed ``=`` ``values.observed``,`\
`    params.observed ``=`` ``params.observed`\
`  ``)`\
\
`  ``compiled_stem`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"fit-manuscript-aligned-"``, ``slow_model``, ``"-var-4"``)`\
`  ``compiled_files`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``compiled_stem``, `[`c`](https://rdrr.io/r/base/c.html)`(``".c"``, ``".s"``, ``".so"``, ``".o"``)``)`\
\
`  ``dynr_model`` ``<-`` `[`dynr.model`](https://rdrr.io/pkg/dynr/man/dynr.model.html)`(`\
`    data ``=`` ``dynr_data``,`\
`    initial ``=`` ``dynr_initial``,`\
`    measurement ``=`` ``dynr_measurement``,`\
`    dynamics ``=`` ``dynr_dynamics``,`\
`    noise ``=`` ``dynr_noise``,`\
`    outfile ``=`` ``compiled_files``[``1``]`\
`  ``)`\
\
`  ``lb`` ``<-`` ``ub`` ``<-`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``NA_real_``, `[`length`](https://rdrr.io/r/base/length.html)`(``dynr_model``$``param.names``)``)`\
`  `[`names`](https://rdrr.io/r/base/names.html)`(``lb``)`` ``<-`` `[`names`](https://rdrr.io/r/base/names.html)`(``ub``)`` ``<-`` ``dynr_model``$``param.names`\
\
`  ``ar_lower_bound`` ``<-`` ``-``1.50`\
`  ``ar_upper_bound`` ``<-`` ``1.50`\
`  ``bounded_diagonal_beta`` ``<-`` `[`intersect`](https://rdrr.io/r/base/sets.html)`(``diagonal_beta``, `[`names`](https://rdrr.io/r/base/names.html)`(``lb``)``)`\
`  ``lb``[``bounded_diagonal_beta``]`` ``<-`` ``ar_lower_bound`\
`  ``ub``[``bounded_diagonal_beta``]`` ``<-`` ``ar_upper_bound`\
\
`  ``variance_parameters`` ``<-`` `[`intersect`](https://rdrr.io/r/base/sets.html)`(`\
`    `[`c`](https://rdrr.io/r/base/c.html)`(`[`diag`](https://rdrr.io/pkg/dynr/man/diag-character-method.html)`(``fast_cov_names``)``, `[`diag`](https://rdrr.io/pkg/dynr/man/diag-character-method.html)`(``random_intercept_cov_names``)``)``,`\
`    `[`names`](https://rdrr.io/r/base/names.html)`(``lb``)`\
`  ``)`\
`  ``lb``[``variance_parameters``]`` ``<-`` ``-``10`\
\
`  ``dynr_model``@``lb`` ``<-`` ``lb`\
`  ``dynr_model``@``ub`` ``<-`` ``ub`\
`  ``dynr_model``@``options``$``maxeval`` ``<-`` ``maxeval`\
\
`  `[`on.exit`](https://rdrr.io/r/base/on.exit.html)`(`[`unlink`](https://rdrr.io/r/base/unlink.html)`(``compiled_files``)``, add ``=`` ``TRUE``)`\
\
`  ``multistart`` ``<-`` ``set_point_run_multistart``(`\
`    dynr_model ``=`` ``dynr_model``,`\
`    n_starts ``=`` ``n_starts``,`\
`    start_seed ``=`` ``start_seed``,`\
`    start_jitter ``=`` ``start_jitter``,`\
`    replication_tolerance ``=`` ``replication_tolerance``,`\
`    verbose ``=`` ``verbose``,`\
`    debug_flag ``=`` ``debug_flag`\
`  ``)`\
\
`  ``optimized_nll`` ``<-`` ``multistart``$``best_neg_log_likelihood`\
`  ``optimization_fit`` ``<-`` ``multistart``$``best_fit`\
`  ``dynr_model``@``xstart`` ``<-`` ``multistart``$``best_internal_start`\
\
`  ``if`` ``(``hessian_flag``)`` ``{`\
`    ``fit`` ``<-`` `[`dynr.cook`](https://rdrr.io/pkg/dynr/man/dynr.cook.html)`(`\
`      ``dynr_model``,`\
`      optimization_flag ``=`` ``FALSE``,`\
`      hessian_flag ``=`` ``TRUE``,`\
`      verbose ``=`` ``verbose``,`\
`      debug_flag ``=`` ``debug_flag`\
`    ``)`\
`  ``}`` ``else`` ``{`\
`    ``fit`` ``<-`` ``optimization_fit`\
`  ``}`\
\
`  ``final_nll`` ``<-`` ``set_point_get_neg_log_likelihood``(``fit``)`\
\
`  ``if`` ``(`\
`    ``!`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``final_nll``)`` ``||`\
`      `[`abs`](https://rdrr.io/r/base/MathFun.html)`(``final_nll`` ``-`` ``optimized_nll``)`` ``>`` ``final_likelihood_tolerance`\
`  ``)`` ``{`\
`    `[`stop`](https://rdrr.io/r/base/stop.html)`(`\
`      ``"The final Hessian evaluation did not reproduce the optimized negative "``,`\
`      ``"log likelihood within tolerance. Optimized NLL = "``, ``optimized_nll``,`\
`      ``"; final NLL = "``, ``final_nll``,`\
`      ``"; tolerance = "``, ``final_likelihood_tolerance``, ``"."`\
`    ``)`\
`  ``}`\
\
`  ``coef_fit`` ``<-`` `[`coef`](https://rdrr.io/r/stats/coef.html)`(``fit``)`\
\
`  ``parameter_diagnostics`` ``<-`` ``set_point_parameter_diagnostics``(`\
`    fit ``=`` ``fit``,`\
`    estimates ``=`` ``coef_fit``,`\
`    lower_bounds ``=`` ``lb``,`\
`    upper_bounds ``=`` ``ub``,`\
`    parameter_names ``=`` ``dynr_model``$``param.names`\
`  ``)`\
\
`  ``required_parameter_names`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``all_beta``, ``kappa_names``, ``exo_parameter_names``)`\
`  ``missing_parameters`` ``<-`` `[`setdiff`](https://rdrr.io/r/base/sets.html)`(``required_parameter_names``, `[`names`](https://rdrr.io/r/base/names.html)`(``coef_fit``)``)`\
`  ``if`` ``(`[`length`](https://rdrr.io/r/base/length.html)`(``missing_parameters``)`` ``>`` ``0L``)`` ``{`\
`    `[`stop`](https://rdrr.io/r/base/stop.html)`(``"Could not find fitted parameters: "``, `[`paste`](https://rdrr.io/r/base/paste.html)`(``missing_parameters``, collapse ``=`` ``", "``)``)`\
`  ``}`\
\
`  ``B_hat`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`\
`    ``coef_fit``[``all_beta``]``,`\
`    nrow ``=`` ``k``,`\
`    ncol ``=`` ``k``,`\
`    byrow ``=`` ``TRUE``,`\
`    dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``outcome ``=`` ``observed``, predictor ``=`` ``observed``)`\
`  ``)`\
\
`  ``kappa_hat`` ``<-`` `[`setNames`](https://rdrr.io/r/stats/setNames.html)`(`[`unname`](https://rdrr.io/r/base/unname.html)`(``coef_fit``[``kappa_names``]``)``, ``observed``)`\
`  ``centering_shift`` ``<-`` ``if`` ``(``center_observed``)`` ``grand_means`` ``else`` `[`setNames`](https://rdrr.io/r/stats/setNames.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(``0``, ``k``)``, ``observed``)`\
`  ``kappa_original_scale`` ``<-`` ``kappa_hat`` ``+`` ``centering_shift`\
\
`  ``eigen_B`` ``<-`` `[`eigen`](https://rdrr.io/r/base/eigen.html)`(``B_hat``, only.values ``=`` ``TRUE``)``$``values`\
`  ``spectral_radius_B`` ``<-`` `[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`Mod`](https://rdrr.io/r/base/complex.html)`(``eigen_B``)``)`\
`  ``stable_B`` ``<-`` ``spectral_radius_B`` ``<`` ``1`\
\
`  ``fast_innovation_cov_hat`` ``<-`` ``set_point_reconstruct_covariance``(`\
`    ``fast_cov_names``,`\
`    ``coef_fit`\
`  ``)`\
`  ``random_intercept_cov_hat`` ``<-`` ``set_point_reconstruct_covariance``(`\
`    ``random_intercept_cov_names``,`\
`    ``coef_fit`\
`  ``)`\
`  ``random_intercept_cor_hat`` ``<-`` ``stats``::`[`cov2cor`](https://rdrr.io/r/stats/cor.html)`(``random_intercept_cov_hat``)`\
\
`  ``number_free_parameters`` ``<-`` `[`length`](https://rdrr.io/r/base/length.html)`(``coef_fit``)`\
`  ``expected_number_free_parameters`` ``<-`` `[`switch`](https://rdrr.io/r/base/switch.html)`(``slow_model``,`\
`    static ``=`` ``40L``,`\
`    phase ``=`` ``48L`\
`  ``)`\
\
`  ``if`` ``(``number_free_parameters`` ``!=`` ``expected_number_free_parameters``)`` ``{`\
`    `[`stop`](https://rdrr.io/r/base/stop.html)`(`\
`      ``"Unexpected number of free parameters for "``, ``slow_model``,`\
`      ``" model: found "``, ``number_free_parameters``,`\
`      ``"; expected "``, ``expected_number_free_parameters``, ``"."`\
`    ``)`\
`  ``}`\
\
`  ``aic`` ``<-`` ``2`` ``*`` ``final_nll`` ``+`` ``2`` ``*`` ``number_free_parameters`\
\
`  ``phase_results`` ``<-`` ``NULL`\
\
`  ``if`` ``(``slow_model`` ``==`` ``"phase"``)`` ``{`\
`    ``delta_I_hat`` ``<-`` `[`setNames`](https://rdrr.io/r/stats/setNames.html)`(`\
`      `[`unname`](https://rdrr.io/r/base/unname.html)`(``coef_fit``[``delta_intervention_names``]``)``,`\
`      ``observed`\
`    ``)`\
`    ``delta_P_hat`` ``<-`` `[`setNames`](https://rdrr.io/r/stats/setNames.html)`(`\
`      `[`unname`](https://rdrr.io/r/base/unname.html)`(``coef_fit``[``delta_post_names``]``)``,`\
`      ``observed`\
`    ``)`\
\
`    ``phase_rows`` ``<-`` `[`vector`](https://rdrr.io/r/base/vector.html)`(``"list"``, ``k`` ``*`` ``6L``)`\
`    ``idx`` ``<-`` ``0L`\
`    ``V`` ``<-`` ``parameter_diagnostics``$``vcov`\
\
`    ``for`` ``(``j`` ``in`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``)`` ``{`\
`      ``definitions`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(`\
`        initial ``=`` `[`setNames`](https://rdrr.io/r/stats/setNames.html)`(``1``, ``kappa_names``[``j``]``)``,`\
`        intervention ``=`` `[`setNames`](https://rdrr.io/r/stats/setNames.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``1``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``kappa_names``[``j``]``, ``delta_intervention_names``[``j``]``)``)``,`\
`        post ``=`` `[`setNames`](https://rdrr.io/r/stats/setNames.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``1``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``kappa_names``[``j``]``, ``delta_post_names``[``j``]``)``)``,`\
`        intervention_minus_initial ``=`` `[`setNames`](https://rdrr.io/r/stats/setNames.html)`(``1``, ``delta_intervention_names``[``j``]``)``,`\
`        post_minus_initial ``=`` `[`setNames`](https://rdrr.io/r/stats/setNames.html)`(``1``, ``delta_post_names``[``j``]``)``,`\
`        post_minus_intervention ``=`` `[`setNames`](https://rdrr.io/r/stats/setNames.html)`(`\
`          `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``-``1``)``,`\
`          `[`c`](https://rdrr.io/r/base/c.html)`(``delta_post_names``[``j``]``, ``delta_intervention_names``[``j``]``)`\
`        ``)`\
`      ``)`\
\
`      ``for`` ``(``contrast_name`` ``in`` `[`names`](https://rdrr.io/r/base/names.html)`(``definitions``)``)`` ``{`\
`        ``idx`` ``<-`` ``idx`` ``+`` ``1L`\
`        ``value`` ``<-`` ``set_point_linear_combination``(`\
`          estimates ``=`` ``coef_fit``,`\
`          vcov_matrix ``=`` ``V``,`\
`          weights ``=`` ``definitions``[[``contrast_name``]``]`\
`        ``)`\
\
`        ``if`` ``(``contrast_name`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`c`](https://rdrr.io/r/base/c.html)`(``"initial"``, ``"intervention"``, ``"post"``)``)`` ``{`\
`          ``value``[`[`c`](https://rdrr.io/r/base/c.html)`(``"estimate"``, ``"lower"``, ``"upper"``)``]`` ``<-`\
`            ``value``[`[`c`](https://rdrr.io/r/base/c.html)`(``"estimate"``, ``"lower"``, ``"upper"``)``]`` ``+`` ``centering_shift``[``j``]`\
`        ``}`\
\
`        ``phase_rows``[[``idx``]``]`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`          variable ``=`` ``observed``[``j``]``,`\
`          quantity ``=`` ``contrast_name``,`\
`          estimate ``=`` ``value``[``"estimate"``]``,`\
`          standard_error ``=`` ``value``[``"standard_error"``]``,`\
`          lower_95 ``=`` ``value``[``"lower"``]``,`\
`          upper_95 ``=`` ``value``[``"upper"``]``,`\
`          stringsAsFactors ``=`` ``FALSE`\
`        ``)`\
`      ``}`\
`    ``}`\
\
`    ``phase_set_point_table`` ``<-`` `[`do.call`](https://rdrr.io/r/base/do.call.html)`(``rbind``, ``phase_rows``)`\
`    `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``phase_set_point_table``)`` ``<-`` ``NULL`\
\
`    ``joint_wald_rows`` ``<-`` `[`lapply`](https://rdrr.io/r/base/lapply.html)`(`\
`      `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``k``)``,`\
`      ``function``(``j``)`` ``{`\
`        ``names_j`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``delta_intervention_names``[``j``]``, ``delta_post_names``[``j``]``)`\
`        ``estimate_j`` ``<-`` ``coef_fit``[``names_j``]`\
`        ``statistic`` ``<-`` ``NA_real_`\
\
`        ``if`` ``(`\
`          ``!`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``V``)`` ``&&`\
`            `[`all`](https://rdrr.io/r/base/all.html)`(``names_j`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``V``)``)`\
`        ``)`` ``{`\
`          ``V_j`` ``<-`` ``V``[``names_j``, ``names_j``, drop ``=`` ``FALSE``]`\
`          ``statistic`` ``<-`` `[`tryCatch`](https://rdrr.io/r/base/conditions.html)`(`\
`            `[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(`[`t`](https://rdrr.io/r/base/t.html)`(``estimate_j``)`` `[`%*%`](https://rdrr.io/r/base/matmult.html)` `[`solve`](https://rdrr.io/r/base/solve.html)`(``V_j``, ``estimate_j``)``)``,`\
`            error ``=`` ``function``(``e``)`` ``NA_real_`\
`          ``)`\
`        ``}`\
`        `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`          variable ``=`` ``observed``[``j``]``,`\
`          chi_square ``=`` ``statistic``,`\
`          df ``=`` ``2L``,`\
`          p_value ``=`` ``if`` ``(`[`is.finite`](https://rdrr.io/r/base/is.finite.html)`(``statistic``)``)`` ``{`\
`            ``stats``::`[`pchisq`](https://rdrr.io/r/stats/Chisquare.html)`(``statistic``, df ``=`` ``2``, lower.tail ``=`` ``FALSE``)`\
`          ``}`` ``else`` ``{`\
`            ``NA_real_`\
`          ``}``,`\
`          stringsAsFactors ``=`` ``FALSE`\
`        ``)`\
`      ``}`\
`    ``)`\
\
`    ``phase_results`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(`\
`      delta_intervention_hat ``=`` ``delta_I_hat``,`\
`      delta_post_hat ``=`` ``delta_P_hat``,`\
`      phase_set_point_table ``=`` ``phase_set_point_table``,`\
`      joint_phase_wald ``=`` `[`do.call`](https://rdrr.io/r/base/do.call.html)`(``rbind``, ``joint_wald_rows``)`\
`    ``)`\
`  ``}`\
\
`  ``set_point_equation`` ``<-`` `[`switch`](https://rdrr.io/r/base/switch.html)`(``slow_model``,`\
`    static ``=`` ``"mu_i,t = kappa + u_i"``,`\
`    phase ``=`` `[`paste`](https://rdrr.io/r/base/paste.html)`(`\
`      ``"mu_i,t = kappa + u_i + delta_I * PHASE_INTERVENTION_i,t +"``,`\
`      ``"delta_P * PHASE_POST_i,t"`\
`    ``)`\
`  ``)`\
\
`  ``results`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(`\
`    model ``=`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``slow_model``, ``"_set_points_var_4_manuscript_aligned"``)``,`\
`    slow_model ``=`` ``slow_model``,`\
`    analysis_version ``=`` ``"manuscript_aligned_z_state_v1"``,`\
`    state_parameterization ``=`` ``"deviation_state_z_plus_constant_person_set_point_u"``,`\
`    set_point_equation ``=`` ``set_point_equation``,`\
`    deviation_equation ``=`` ``"z_i,t = B z_i,t-1 + epsilon_i,t"``,`\
`    equivalent_true_score_equation ``=`\
`      ``"eta_i,t = mu_i,t + B [eta_i,t-1 - mu_i,t-1] + epsilon_i,t"``,`\
`    measurement_equation ``=`` ``"y_i,t = mu_i,t + z_i,t + e_i,t"``,`\
`    initial_condition_equation ``=`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(`\
`      ``"E(z_i,1)=0; Var(z_i,1)="``, ``initial_deviation_variance``,`\
`      ``" I; E(u_i)=0; Var(u_i)=Sigma_u"`\
`    ``)``,`\
`    initial_deviation_variance ``=`` ``initial_deviation_variance``,`\
`    measurement_error_variance ``=`` ``measurement_error_variance``,`\
`    no_set_point_process_noise ``=`` ``TRUE``,`\
`    optimization_strategy ``=`` ``"multistart_internal_xstart_then_hessian"``,`\
`    n_starts ``=`` ``multistart``$``n_starts``,`\
`    start_seed ``=`` ``multistart``$``start_seed``,`\
`    start_jitter ``=`` ``multistart``$``start_jitter``,`\
`    multistart_jitter_scale ``=`` ``multistart``$``jitter_scale``,`\
`    replication_tolerance ``=`` ``multistart``$``replication_tolerance``,`\
`    start_table ``=`` ``multistart``$``start_table``,`\
`    replicated_optimum_count ``=`` ``multistart``$``replicated_optimum_count``,`\
`    optimum_replicated ``=`` ``multistart``$``optimum_replicated``,`\
`    optimized_neg_log_likelihood ``=`` ``optimized_nll``,`\
`    final_neg_log_likelihood ``=`` ``final_nll``,`\
`    final_likelihood_tolerance ``=`` ``final_likelihood_tolerance``,`\
`    number_free_parameters ``=`` ``number_free_parameters``,`\
`    expected_number_free_parameters ``=`` ``expected_number_free_parameters``,`\
`    AIC ``=`` ``aic``,`\
`    parameter_diagnostics ``=`` ``parameter_diagnostics``,`\
`    hessian_positive_definite ``=`` ``parameter_diagnostics``$``hessian_positive_definite``,`\
`    hessian_minimum_eigenvalue ``=`` ``parameter_diagnostics``$``hessian_minimum_eigenvalue``,`\
`    hessian_condition_number ``=`` ``parameter_diagnostics``$``hessian_condition_number``,`\
`    hessian_source ``=`` ``parameter_diagnostics``$``hessian_source``,`\
`    number_invalid_standard_errors ``=`` ``parameter_diagnostics``$``number_invalid_standard_errors``,`\
`    invalid_standard_error_names ``=`` ``parameter_diagnostics``$``invalid_standard_error_names``,`\
`    number_parameters_at_bounds ``=`` ``parameter_diagnostics``$``number_parameters_at_bounds``,`\
`    parameters_at_bounds ``=`` ``parameter_diagnostics``$``parameters_at_bounds``,`\
`    fit ``=`` ``fit``,`\
`    optimization_fit ``=`` ``optimization_fit``,`\
`    dynr_model ``=`` ``dynr_model``,`\
`    data ``=`` ``data``,`\
`    observed ``=`` ``observed``,`\
`    latent ``=`` ``latent``,`\
`    z_names ``=`` ``z_names``,`\
`    set_point_deviation_names ``=`` ``set_point_deviation_names``,`\
`    values_inistate ``=`` ``values.inistate``,`\
`    params.inistate ``=`` ``params.inistate``,`\
`    values.inicov ``=`` ``values.inicov``,`\
`    params.inicov ``=`` ``params.inicov``,`\
`    values_latent ``=`` ``values.latent``,`\
`    params.latent ``=`` ``params.latent``,`\
`    values_observed ``=`` ``values.observed``,`\
`    params.observed ``=`` ``params.observed``,`\
`    beta_ar_start ``=`` ``beta_ar_start``,`\
`    beta_cr_start ``=`` ``beta_cr_start``,`\
`    process_var_start ``=`` ``process_var_start``,`\
`    ar_lower_bound ``=`` ``ar_lower_bound``,`\
`    ar_upper_bound ``=`` ``ar_upper_bound``,`\
`    center_observed ``=`` ``center_observed``,`\
`    grand_means ``=`` ``grand_means``,`\
`    phase_means_start ``=`` ``phase_means``,`\
`    participant_initial_means ``=`` ``participant_initial_means``,`\
`    participant_wide_means ``=`` ``participant_wide_means``,`\
`    random_intercept_cov_start ``=`` ``random_intercept_cov_start``,`\
`    all_beta ``=`` ``all_beta``,`\
`    diagonal_beta ``=`` ``diagonal_beta``,`\
`    cross_beta ``=`` ``cross_beta``,`\
`    kappa_names ``=`` ``kappa_names``,`\
`    exo_names ``=`` ``exo_names``,`\
`    exo_parameter_names ``=`` ``exo_parameter_names``,`\
`    dynamics_formula ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``z_formula``, ``set_point_state_formula``)``,`\
`    fast_cov_names ``=`` ``fast_cov_names``,`\
`    random_intercept_cov_names ``=`` ``random_intercept_cov_names``,`\
`    B_hat ``=`` ``B_hat``,`\
`    kappa_hat ``=`` ``kappa_hat``,`\
`    kappa_original_scale ``=`` ``kappa_original_scale``,`\
`    eigen_B ``=`` ``eigen_B``,`\
`    spectral_radius_B ``=`` ``spectral_radius_B``,`\
`    stable_B ``=`` ``stable_B``,`\
`    fast_innovation_cov_hat ``=`` ``fast_innovation_cov_hat``,`\
`    random_intercept_cov_hat ``=`` ``random_intercept_cov_hat``,`\
`    random_intercept_cor_hat ``=`` ``random_intercept_cor_hat``,`\
`    phase_results ``=`` ``phase_results`\
`  ``)`\
\
`  ``set_point_save_results``(``results ``=`` ``results``, tag ``=`` ``tag``, root ``=`` ``root``)`\
`  `[`invisible`](https://rdrr.io/r/base/invisible.html)`(``results``)`\
`}`\
\
`## ---------------------------------------------------------------------------`\
`## Convenience wrappers`\
`## ---------------------------------------------------------------------------`\
\
`data_analysis_static_set_points_var_4`` ``<-`` ``function``(``...``)`` ``{`\
`  ``data_analysis_set_points_var_4``(``slow_model ``=`` ``"static"``, ``...``)`\
`}`\
\
`data_analysis_phase_specific_set_points_var_4`` ``<-`` ``function``(``...``)`` ``{`\
`  ``data_analysis_set_points_var_4``(``slow_model ``=`` ``"phase"``, ``...``)`\
`}`

## Result Files

`.setup/data-analysis/data-analysis-results-io.R`

Defines the functions that write and read the small result files, one
folder per model.

\
`## Modular storage for the set-point model results (EMO-2026-2640 revision).`\
`## Spec: .setup/ai/specs/2026-11-13-modular-results.md`\
`##`\
`## Each model has a folder .setup/data-analysis/results/<tag>/ with small files by kind`\
`## instead of one large list. The functions here write and read that layout.`\
\
`set_point_results_parts`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(`\
`  meta ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(`\
`    ``"model"``, ``"slow_model"``, ``"analysis_version"``, ``"state_parameterization"``,`\
`    ``"set_point_equation"``, ``"deviation_equation"``,`\
`    ``"equivalent_true_score_equation"``, ``"measurement_equation"``,`\
`    ``"initial_condition_equation"``, ``"initial_deviation_variance"``,`\
`    ``"measurement_error_variance"``, ``"no_set_point_process_noise"``,`\
`    ``"optimization_strategy"``, ``"n_starts"``, ``"start_seed"``, ``"start_jitter"``,`\
`    ``"multistart_jitter_scale"``, ``"replication_tolerance"``,`\
`    ``"final_likelihood_tolerance"``, ``"expected_number_free_parameters"``,`\
`    ``"observed"``, ``"latent"``, ``"z_names"``, ``"set_point_deviation_names"``,`\
`    ``"beta_ar_start"``, ``"beta_cr_start"``, ``"process_var_start"``, ``"ar_lower_bound"``,`\
`    ``"ar_upper_bound"``, ``"center_observed"``, ``"all_beta"``, ``"diagonal_beta"``,`\
`    ``"cross_beta"``, ``"kappa_names"``, ``"exo_names"``, ``"exo_parameter_names"``,`\
`    ``"dynamics_formula"``, ``"fast_cov_names"``, ``"random_intercept_cov_names"`\
`  ``)``,`\
`  estimates ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(`\
`    ``"coefficients"``, ``"n_person_days_any_observed"``,`\
`    ``"optimized_neg_log_likelihood"``, ``"final_neg_log_likelihood"``,`\
`    ``"number_free_parameters"``, ``"AIC"``, ``"grand_means"``, ``"B_hat"``, ``"kappa_hat"``,`\
`    ``"kappa_original_scale"``, ``"eigen_B"``, ``"spectral_radius_B"``, ``"stable_B"``,`\
`    ``"fast_innovation_cov_hat"``, ``"random_intercept_cov_hat"``,`\
`    ``"random_intercept_cor_hat"``, ``"phase_results"`\
`  ``)``,`\
`  inference ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(`\
`    ``"parameter_diagnostics"``, ``"hessian_positive_definite"``,`\
`    ``"hessian_minimum_eigenvalue"``, ``"hessian_condition_number"``,`\
`    ``"hessian_source"``, ``"number_invalid_standard_errors"``,`\
`    ``"invalid_standard_error_names"``, ``"number_parameters_at_bounds"``,`\
`    ``"parameters_at_bounds"`\
`  ``)``,`\
`  multistart ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"start_table"``, ``"replicated_optimum_count"``, ``"optimum_replicated"``)``,`\
`  specification ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(`\
`    ``"values_inistate"``, ``"params.inistate"``, ``"values.inicov"``, ``"params.inicov"``,`\
`    ``"values_latent"``, ``"params.latent"``, ``"values_observed"``, ``"params.observed"``,`\
`    ``"phase_means_start"``, ``"random_intercept_cov_start"`\
`  ``)``,`\
``   `participant-means`  ```=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"participant_initial_means"``, ``"participant_wide_means"``)``,`\
``   `analysis-data`  ```=`` ``"data"``,`\
``   `dynr-model`  ```=`` ``"dynr_model"``,`\
``   `fit-object`  ```=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"fit"``, ``"optimization_fit"``)`\
`)`\
\
`set_point_results_dynr_parts`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"analysis-data"``, ``"dynr-model"``, ``"fit-object"``)`\
\
`## Private parts hold participant-level data or objects that contain it; they are`\
`## gitignored (see .setup/data-analysis/results/.gitignore) and not uploaded.`\
`set_point_results_private_parts`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"analysis-data"``, ``"participant-means"``, ``"dynr-model"``, ``"fit-object"``)`\
\
`set_point_result_tag`` ``<-`` ``function``(``slow_model``)`` ``{`\
`  ``slow_model`\
`}`\
\
`set_point_results_dir`` ``<-`` ``function``(``tag``, ``root`` ``=`` ``rprojroot``::`[`is_rstudio_project`](https://rprojroot.r-lib.org/reference/criteria.html)`)`` ``{`\
`  `[`file.path`](https://rdrr.io/r/base/file.path.html)`(``root``$``find_file``(``".setup"``)``, ``"data-analysis"``, ``"results"``, ``tag``)`\
`}`\
\
`## Formulas and functions carry their enclosing environment, which can drag a`\
`## whole fit into a saved file. Store them as text.`\
`set_point_strip_environments`` ``<-`` ``function``(``x``)`` ``{`\
`  ``if`` ``(`[`inherits`](https://rdrr.io/r/base/class.html)`(``x``, ``"formula"``)``)`` ``{`\
`    `[`return`](https://rdrr.io/r/base/function.html)`(`[`paste`](https://rdrr.io/r/base/paste.html)`(`[`deparse`](https://rdrr.io/r/base/deparse.html)`(``x``)``, collapse ``=`` ``" "``)``)`\
`  ``}`\
`  ``if`` ``(`[`is.function`](https://rdrr.io/r/base/is.function.html)`(``x``)``)`` ``{`\
`    `[`return`](https://rdrr.io/r/base/function.html)`(`[`paste`](https://rdrr.io/r/base/paste.html)`(`[`deparse`](https://rdrr.io/r/base/deparse.html)`(``x``)``, collapse ``=`` ``"\n"``)``)`\
`  ``}`\
`  ``if`` ``(`[`is.list`](https://rdrr.io/r/base/list.html)`(``x``)`` ``&&`` ``!`[`is.data.frame`](https://rdrr.io/r/base/as.data.frame.html)`(``x``)``)`` ``{`\
`    `[`return`](https://rdrr.io/r/base/function.html)`(`[`lapply`](https://rdrr.io/r/base/lapply.html)`(``X ``=`` ``x``, FUN ``=`` ``set_point_strip_environments``)``)`\
`  ``}`\
`  ``x`\
`}`\
\
`set_point_save_results`` ``<-`` ``function``(``results``,`\
`                                   ``tag``,`\
`                                   ``root`` ``=`` ``rprojroot``::`[`is_rstudio_project`](https://rprojroot.r-lib.org/reference/criteria.html)`,`\
`                                   ``parts`` ``=`` `[`setdiff`](https://rdrr.io/r/base/sets.html)`(`[`names`](https://rdrr.io/r/base/names.html)`(``set_point_results_parts``)``, ``"dynr-model"``)``)`` ``{`\
`  ``## The compiled dynr model (dynr-model) is not saved by default: serialized it is`\
`  ``## about 70 MB (it holds references to its creation environment) and it can be`\
`  ``` ## rebuilt from specification.Rds and analysis-data.Rds. Pass it in `parts` to keep it. ``\
`  ``out_dir`` ``<-`` ``set_point_results_dir``(``tag ``=`` ``tag``, root ``=`` ``root``)`\
`  `[`dir.create`](https://rdrr.io/r/base/files2.html)`(``path ``=`` ``out_dir``, recursive ``=`` ``TRUE``, showWarnings ``=`` ``FALSE``)`\
\
`  ``if`` ``(`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``results``$``coefficients``)`` ``&&`` ``!`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``results``$``fit``)``)`` ``{`\
`    ``results``$``coefficients`` ``<-`` ``stats``::`[`coef`](https://rdrr.io/r/stats/coef.html)`(``results``$``fit``)`\
`  ``}`\
`  ``if`` ``(`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``results``$``n_person_days_any_observed``)`` ``&&`` ``!`[`is.null`](https://rdrr.io/r/base/NULL.html)`(``results``$``data``)``)`` ``{`\
`    ``results``$``n_person_days_any_observed`` ``<-`` `[`sum`](https://rdrr.io/r/base/sum.html)`(`\
`      `[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``!`[`is.na`](https://rdrr.io/r/base/NA.html)`(`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``results``$``data``[``results``$``observed``]``)``)``)`` ``>`` ``0L`\
`    ``)`\
`  ``}`\
\
`  ``assigned`` ``<-`` `[`unlist`](https://rdrr.io/r/base/unlist.html)`(``set_point_results_parts``, use.names ``=`` ``FALSE``)`\
`  ``unassigned`` ``<-`` `[`setdiff`](https://rdrr.io/r/base/sets.html)`(`[`names`](https://rdrr.io/r/base/names.html)`(``results``)``, ``assigned``)`\
`  ``if`` ``(`[`length`](https://rdrr.io/r/base/length.html)`(``unassigned``)`` ``>`` ``0L``)`` ``{`\
`    `[`message`](https://rdrr.io/r/base/message.html)`(`\
`      ``"Unassigned result names stored with 'estimates': "``,`\
`      `[`paste`](https://rdrr.io/r/base/paste.html)`(``unassigned``, collapse ``=`` ``", "``)`\
`    ``)`\
`  ``}`\
\
`  ``for`` ``(``part`` ``in`` ``parts``)`` ``{`\
`    ``names_part`` ``<-`` ``set_point_results_parts``[[``part``]``]`\
`    ``if`` ``(`[`identical`](https://rdrr.io/r/base/identical.html)`(``part``, ``"estimates"``)``)`` ``{`\
`      ``names_part`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``names_part``, ``unassigned``)`\
`    ``}`\
`    ``names_part`` ``<-`` `[`intersect`](https://rdrr.io/r/base/sets.html)`(``names_part``, `[`names`](https://rdrr.io/r/base/names.html)`(``results``)``)`\
`    ``content`` ``<-`` ``results``[``names_part``]`\
`    ``if`` ``(``part`` ``==`` ``"fit-object"`` ``&&`\
`      `[`all`](https://rdrr.io/r/base/all.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"fit"``, ``"optimization_fit"``)`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`names`](https://rdrr.io/r/base/names.html)`(``content``)``)`` ``&&`\
`      `[`identical`](https://rdrr.io/r/base/identical.html)`(``content``$``fit``, ``content``$``optimization_fit``)``)`` ``{`\
`      ``content``$``optimization_fit`` ``<-`` ``"identical to fit"`\
`    ``}`\
`    ``if`` ``(``!``part`` `[`%in%`](https://rdrr.io/r/base/match.html)` ``set_point_results_dynr_parts``)`` ``{`\
`      ``content`` ``<-`` ``set_point_strip_environments``(``content``)`\
`    ``}`\
`    ``if`` ``(`[`identical`](https://rdrr.io/r/base/identical.html)`(``part``, ``"meta"``)``)`` ``{`\
`      ``content``$``saved_at`` ``<-`` `[`format`](https://rdrr.io/r/base/format.html)`(`[`Sys.time`](https://rdrr.io/r/base/Sys.time.html)`(``)``, ``"%Y-%m-%d %H:%M:%S"``)`\
`    ``}`\
`    ``target`` ``<-`` `[`file.path`](https://rdrr.io/r/base/file.path.html)`(``out_dir``, `[`paste0`](https://rdrr.io/r/base/paste.html)`(``part``, ``".Rds"``)``)`\
`    `[`saveRDS`](https://rdrr.io/r/base/readRDS.html)`(``object ``=`` ``content``, file ``=`` ``target``, compress ``=`` ``"xz"``)`\
`  ``}`\
`  `[`invisible`](https://rdrr.io/r/base/invisible.html)`(``out_dir``)`\
`}`\
\
`set_point_read_results`` ``<-`` ``function``(``tag``,`\
`                                   ``parts`` ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"meta"``, ``"estimates"``, ``"inference"``, ``"multistart"``)``,`\
`                                   ``root`` ``=`` ``rprojroot``::`[`is_rstudio_project`](https://rprojroot.r-lib.org/reference/criteria.html)`)`` ``{`\
`  ``out_dir`` ``<-`` ``set_point_results_dir``(``tag ``=`` ``tag``, root ``=`` ``root``)`\
`  ``answer`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``)`\
`  ``for`` ``(``part`` ``in`` ``parts``)`` ``{`\
`    ``target`` ``<-`` `[`file.path`](https://rdrr.io/r/base/file.path.html)`(``out_dir``, `[`paste0`](https://rdrr.io/r/base/paste.html)`(``part``, ``".Rds"``)``)`\
`    ``if`` ``(``!`[`file.exists`](https://rdrr.io/r/base/files.html)`(``target``)``)`` ``{`\
`      `[`return`](https://rdrr.io/r/base/function.html)`(``NULL``)`\
`    ``}`\
`    ``content`` ``<-`` `[`readRDS`](https://rdrr.io/r/base/readRDS.html)`(``file ``=`` ``target``)`\
`    ``if`` ``(`[`identical`](https://rdrr.io/r/base/identical.html)`(``part``, ``"fit-object"``)`` ``&&`\
`      `[`identical`](https://rdrr.io/r/base/identical.html)`(``content``$``optimization_fit``, ``"identical to fit"``)``)`` ``{`\
`      ``content``$``optimization_fit`` ``<-`` ``content``$``fit`\
`    ``}`\
`    ``answer`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``answer``, ``content``)`\
`  ``}`\
`  ``answer`\
`}`\
\
`## Derived quantities (data-analysis-006): one small file per analysis under`\
`## .setup/data-analysis/results/derived/, instead of one list.`\
`set_point_save_derived`` ``<-`` ``function``(``results``, ``root`` ``=`` ``rprojroot``::`[`is_rstudio_project`](https://rprojroot.r-lib.org/reference/criteria.html)`)`` ``{`\
`  ``out_dir`` ``<-`` `[`file.path`](https://rdrr.io/r/base/file.path.html)`(``root``$``find_file``(``".setup"``)``, ``"data-analysis"``, ``"results"``, ``"derived"``)`\
`  `[`dir.create`](https://rdrr.io/r/base/files2.html)`(``path ``=`` ``out_dir``, recursive ``=`` ``TRUE``, showWarnings ``=`` ``FALSE``)`\
`  ``for`` ``(``name`` ``in`` `[`names`](https://rdrr.io/r/base/names.html)`(``results``)``)`` ``{`\
`    `[`saveRDS`](https://rdrr.io/r/base/readRDS.html)`(`\
`      object ``=`` ``set_point_strip_environments``(``results``[[``name``]``]``)``,`\
`      file ``=`` `[`file.path`](https://rdrr.io/r/base/file.path.html)`(``out_dir``, `[`paste0`](https://rdrr.io/r/base/paste.html)`(``name``, ``".Rds"``)``)``,`\
`      compress ``=`` ``"xz"`\
`    ``)`\
`  ``}`\
`  `[`invisible`](https://rdrr.io/r/base/invisible.html)`(``out_dir``)`\
`}`\
\
`set_point_read_derived`` ``<-`` ``function``(``root`` ``=`` ``rprojroot``::`[`is_rstudio_project`](https://rprojroot.r-lib.org/reference/criteria.html)`)`` ``{`\
`  ``out_dir`` ``<-`` `[`file.path`](https://rdrr.io/r/base/file.path.html)`(``root``$``find_file``(``".setup"``)``, ``"data-analysis"``, ``"results"``, ``"derived"``)`\
`  ``files`` ``<-`` `[`list.files`](https://rdrr.io/r/base/list.files.html)`(``path ``=`` ``out_dir``, pattern ``=`` ``"\\.Rds$"``, full.names ``=`` ``TRUE``)`\
`  ``answer`` ``<-`` `[`lapply`](https://rdrr.io/r/base/lapply.html)`(``X ``=`` ``files``, FUN ``=`` ``readRDS``)`\
`  `[`names`](https://rdrr.io/r/base/names.html)`(``answer``)`` ``<-`` `[`sub`](https://rdrr.io/r/base/grep.html)`(``"\\.Rds$"``, ``""``, `[`basename`](https://rdrr.io/r/base/basename.html)`(``files``)``)`\
`  ``answer`\
`}`
