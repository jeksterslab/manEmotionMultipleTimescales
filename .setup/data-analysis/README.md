# Manuscript-Aligned Set-Point Model Family

This directory contains the R scripts used to fit and compare a family of four-variable multiscale state-space models. The models share the same fast within-person dynamics and between-person set-point structure; they differ only in how the population-average set point is allowed to change over time.

The **phase-specific model** is the primary manuscript model. The **static** and **smooth** models provide alternative specifications of the slow set-point process.

## Building the analysis results

The analysis code is included in this repository, but the PQ daily data are not distributed publicly.

To run the analyses, a local copy of the PQ daily data must be available at:

```text
.setup/data-raw/daily.Rds
```

With the data file in place, run the analysis workflow from the project root:

```sh
.sim/make.sh
```

This is the preferred way to regenerate the analysis results because it runs the repository's analysis workflow and creates the corresponding derived files and model outputs.

Individual analyses can also be run directly when needed. To fit only the primary phase-specific model:

```r
source(".setup/data-analysis/data-analysis-003-phase-specific-set-points-var-4-manuscript-aligned.R")
```

To fit the full set-point model family and create the model-comparison table:

```r
source(".setup/data-analysis/data-analysis-004-compare-set-point-models-manuscript-aligned.R")
```

The analysis requires the R packages `dynr` and `rprojroot`. The smooth model additionally uses R's recommended `splines` package.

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

All three models use the same latent-state, innovation, covariance, initial-condition, measurement-error, optimization, and diagnostic specifications. Only `mu_i,t` changes.

### Phase-specific set points — primary manuscript model

```text
mu_i,t = kappa + u_i + delta_I I_i,t + delta_P P_i,t
```

`kappa` is the population-average set point during the initial phase. `delta_I` and `delta_P` represent population-average shifts during the intervention and post-intervention phases, respectively.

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

### Smooth set points

```text
mu_i,t = kappa + u_i + Gamma b(r_i,t)
```

Here `b(r_i,t)` is a mean-zero natural-spline basis of intervention-relative day. The default wrapper uses:

- `df = 4`;
- an orthogonalized spline basis;
- quantile-based internal knots, with an equally spaced fallback if needed;
- the empirically supported contiguous range around intervention day 0; and
- a minimum observed-participant support fraction of `0.20`.

Days outside the supported range are clamped to the boundary by default when constructing the spline basis.

Expected number of free parameters:

```text
40 + 4 * df
```

which gives **56** parameters when `df = 4`.

To fit this model directly:

```r
source(".setup/data-analysis/data-analysis-002-smooth-set-points-var-4-manuscript-aligned.R")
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
.setup/data-raw/daily.Rds
```

The raw data are not included in the public repository. When the file is available locally, the preprocessing code creates

```text
.setup/data-raw/emotion-data.Rds
```

when needed.

The preprocessing step:

- replaces numeric `NaN` values with `NA`;
- masks daily variables on biweekly-only rows;
- reconstructs intervention timing from `ACTIVE_WORK` and `ACTIVE_ALL`;
- assigns `initial`, `intervention`, and `post` phases;
- creates intervention-relative day variables; and
- computes empirical support for intervention-relative days used by the smooth model.

The fitting code also verifies that participant-day rows are unique and that each participant has a complete one-day schedule over the modeled period.

If `.setup/data-raw/daily.Rds` does not exist, the analysis exits without fitting a model.

## Data availability

The PQ daily data used in these analyses cannot be shared publicly. Consequently, the repository provides the analysis code and build workflow, but reproducing the numerical results requires authorized access to the original data and placement of the file at:

```text
.setup/data-raw/daily.Rds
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

To fit the full model family and compare the alternatives, run:

```r
source(".setup/data-analysis/data-analysis-004-compare-set-point-models-manuscript-aligned.R")
```

The comparison script fits:

- the static model;
- the phase-specific model; and
- smooth models with `df = 2`, `3`, and `4`.

It reports the negative log likelihood, `-2 log L`, AIC, optimization and Hessian diagnostics, VAR stability information, and likelihood-ratio tests against the static model.

The static model is nested within both the phase-specific model and each smooth model, so likelihood-ratio tests against the static model are reported. The phase-specific and smooth models are **not** treated as nested within one another; comparisons between them should therefore rely on information criteria and substantive interpretation rather than a direct LRT.

## Script guide

| Script | Purpose |
|---|---|
| `data-analysis-000-set-point-family-manuscript-aligned.R` | Shared implementation: preprocessing, numerical helpers, all three model specifications, diagnostics, and model-comparison functions. |
| `data-analysis-001-static-set-points-var-4-manuscript-aligned.R` | Fits the static set-point model. |
| `data-analysis-002-smooth-set-points-var-4-manuscript-aligned.R` | Fits the smooth set-point model; the wrapper defaults to `df = 4` and an orthogonal basis. |
| `data-analysis-003-phase-specific-set-points-var-4-manuscript-aligned.R` | Fits the phase-specific primary manuscript model. |
| `data-analysis-004-compare-set-point-models-manuscript-aligned.R` | Fits the model family and produces the static-versus-alternative comparison table. |

The numbered wrapper scripts source `data-analysis-000-set-point-family-manuscript-aligned.R` and then call the appropriate fitting function. Run the scripts from the project root so `rprojroot` can locate the project files.

## Saved outputs

Individual model fits are saved under `.setup/data-raw/` as:

```text
emotion-static-set-points-var-4-manuscript-aligned.Rds
emotion-phase-specific-set-points-var-4-manuscript-aligned.Rds
emotion-smooth-set-points-var-4-df-<df>-<basis>-manuscript-aligned.Rds
```

The model-comparison script additionally writes:

```text
emotion-set-point-model-comparison-manuscript-aligned.Rds
emotion-set-point-model-comparison-manuscript-aligned.csv
```

Each model RDS contains the fitted `dynr` object together with model matrices, parameter estimates, covariance estimates, optimization information, diagnostics, and model-specific summaries. The phase-specific fit also contains estimated phase set points, phase contrasts, and joint Wald tests; the smooth fit contains the estimated population set-point trajectories over the supported intervention-relative-day range.
