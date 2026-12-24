# Manuscript-Aligned Set-Point Models

This directory contains the R scripts of the analyses the manuscript reports: two four-variable multiscale state-space models and the quantities derived from them. The models share the same fast within-person dynamics and between-person set-point structure; they differ only in whether the population-average set point changes across study phases.

The **study-phase model** (three set points, one for each study phase) is the model the manuscript reports ("phase-specific" in the file names and in the code). The **static model** (one set point over the study) is its comparison.

## Building the analysis results

The analysis code is included in this repository, but the PQ daily data are not distributed publicly.

To run the analyses, a local copy of the PQ daily data must be available at:

```text
.setup/data-private/daily.Rds
```

With the data file in place, source the analysis scripts from the project root inside the container
(see below), or build the whole project with `make all` (the Slurm script `.sim/make.sh` runs it; with `PUSH=0` it builds without publishing).
Each script writes its results under `.setup/data-analysis/results/` (one folder per model; see its `README.md`).

Individual analyses can also be run directly when needed. To fit only the study-phase model:

```r
source(".setup/data-analysis/data-analysis-003-phase-specific-set-points-var-4-manuscript-aligned.R")
```

The analysis requires the R packages `dynr` and `rprojroot`.

## Model overview

For participant `i` on day `t`, the observed vector is modeled as

```text
y_i,t = mu_i,t + z_i,t + e_i,t
```

where:

- `mu_i,t` is the person- and time-specific set point;
- `z_i,t` is the fast deviation from the current set point; and
- `e_i,t` is measurement error.

The fast deviations follow a four-variable VAR(1):

```text
z_i,t = B z_i,t-1 + epsilon_i,t
```

Participant-specific differences in set points are represented by a time-invariant latent deviation `u_i`:

```text
u_i,t = u_i,t-1
Var(u_i) = Sigma_u
```

`Sigma_u` is a freely estimated full symmetric covariance matrix, and the process noise of `u_i` is fixed to zero.

The four observed variables are:

- `PE10`
- `NE10`
- `DAILYMED_INF`
- `DAILYINT`

## Slow set-point specifications

Both models use the same latent-state, innovation, covariance, initial-condition, measurement-error, optimization, and diagnostic specifications. Only `mu_i,t` changes.

### Study-phase set points — the model the manuscript reports

```text
mu_i,t = kappa + u_i + delta_I I_i,t + delta_P P_i,t
```

`kappa` is the population-average set point during the pre-intervention study phase. `delta_I` and `delta_P` represent population-average shifts during the intervention and post-intervention study phases, respectively.

Expected number of free parameters: **48**.

To fit this model directly:

```r
source(".setup/data-analysis/data-analysis-003-phase-specific-set-points-var-4-manuscript-aligned.R")
```

### Static set points

```text
mu_i,t = kappa + u_i
```

The population-average set point is constant across the study, while participants retain stable between-person differences through `u_i`.

Expected number of free parameters: **40**.

To fit this model directly:

```r
source(".setup/data-analysis/data-analysis-001-static-set-points-var-4-manuscript-aligned.R")
```

## Shared state-space specification

### Initial condition

The fast deviation state begins near the current set point:

```text
E(z_i,1)   = 0
Var(z_i,1) = 1e-6 I
E(u_i)     = 0
Var(u_i)   = Sigma_u
```

The small initial variance of `z_i,1` is fixed. `Sigma_u` is estimated.

### Innovation and measurement error

The fast process has a freely estimated full symmetric innovation covariance matrix:

```text
Var(epsilon_i,t) = Psi
```

Measurement-error variance is fixed to a small diagonal value:

```text
Var(e_i,t) = 1e-4 I
```

### Equivalent manuscript equation

Defining the latent true score as

```text
eta_i,t = mu_i,t + z_i,t
```

gives

```text
eta_i,t = mu_i,t + B [eta_i,t-1 - mu_i,t-1] + epsilon_i,t
```

Thus the fitted `z`-state model directly implements the manuscript's interpretation of short-term deviations around a slower-moving set point.

## Data preparation

The shared implementation expects a local copy of the restricted PQ daily data at

```text
.setup/data-private/daily.Rds
```

The raw data are not included in the public repository. When the file is available locally, the preprocessing code creates

```text
.setup/data-private/emotion-data.Rds
```

when needed.

The preprocessing step:

- replaces numeric `NaN` values with `NA`;
- masks daily variables on biweekly-only rows;
- reconstructs intervention timing from `ACTIVE_WORK` and `ACTIVE_ALL`;
- assigns `initial`, `intervention`, and `post` phases;
- creates intervention-relative day variables.

The fitting code also verifies that participant-day rows are unique and that each participant has a complete one-day schedule over the modeled period.

If `.setup/data-private/daily.Rds` does not exist, the analysis exits without fitting a model.

## Data availability

The PQ daily data used in these analyses cannot be shared publicly. Consequently, the repository provides the analysis code and build workflow, but reproducing the numerical results requires authorized access to the original data and placement of the file at:

```text
.setup/data-private/daily.Rds
```

If this file is absent, the analysis functions return without fitting the models.

## Optimization and diagnostics

By default, each model is fit with **five multistart optimizations**. Starting values after the first fit are jittered on `dynr`'s internal parameter scale. The best finite solution is retained and then reevaluated with the Hessian.

The saved results include diagnostics for:

- replication of the best optimum across starts;
- Hessian positive definiteness and conditioning;
- unavailable or invalid standard errors;
- parameters at optimization bounds;
- the estimated fast-process matrix `B`;
- the spectral radius of `B`; and
- whether the fitted VAR(1) is stable (`spectral radius < 1`).

Starting values for `kappa` and `Sigma_u` are based primarily on the initial phase, with participant-wide information used as a fallback when needed.

## Model comparison

The static model is nested within the study-phase model (the eight study-phase shifts are zero), so the two are compared with a likelihood-ratio test and with AIC and BIC. The derived-quantities script computes the comparison from the two saved fits.

## Script guide

| Script | Purpose |
|---|---|
| `data-analysis-000-set-point-family-manuscript-aligned.R` | Shared implementation: preprocessing, numerical helpers, the two model specifications, and diagnostics. |
| `data-analysis-001-static-set-points-var-4-manuscript-aligned.R` | Fits the static set-point model. |
| `data-analysis-003-phase-specific-set-points-var-4-manuscript-aligned.R` | Fits the study-phase model, the model the manuscript reports. |
| `data-analysis-results-io.R` | Functions that write and read the result files. |
| `data-analysis-005-revision-schedule-descriptives.R` | Lengths of the study phases from the study-phase coding. |
| `data-analysis-010-revision-schedule-checks.R` | Person-days by study phase, checks of the study-phase coding, sample and measure descriptives, and the figure of the reporting schedule. |
| `data-analysis-006-revision-derived-quantities.R` | From the saved fits: model comparison, covariances and correlations with intervals, impulse responses and half-lives, variance decomposition, and adjusted *p* values. Fits nothing. |
| `data-analysis-007-impulse-response-figure.R` | Draws the impulse-response figure from the derived quantities. |
| `data-analysis-008-supplement-tables.R` | Writes the tables of the supplement from the derived quantities. |

Every script is shown, without being run, in the article
[Scripts for the Data Analysis](https://jeksterslab.github.io/manEmotionMultipleTimescales/articles/scripts.html).
The article shows the scripts of the analyses the manuscript reports. Of the files, `000` (`...-manuscript-aligned.R`), `001`, `003`, and
`data-analysis-results-io.R` are in this repository; the others are added when the manuscript is published.

The numbered wrapper scripts source `data-analysis-000-set-point-family-manuscript-aligned.R` and then call the appropriate fitting function. Run the scripts from the project root so `rprojroot` can locate the project files.

## Saved outputs

Each model's results are saved in small files by kind under `.setup/data-analysis/results/<model>/`
(`static/`, `phase/`), written and read by `data-analysis-results-io.R`; the derived quantities are in
`results/derived/`. `results/README.md` lists the files. Files that hold participant-level data
(`analysis-data.Rds`, `participant-means.Rds`, `fit-object.Rds`) are never in the public repository. Every script
skips with a message, never an error, when the restricted data or an earlier script's output is missing, so the
public build runs without them.
