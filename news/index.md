# Changelog

## manEmotionMultipleTimescales 0.9.2

The revision of the manuscript (*Emotion*, EMO-2026-2640).

- Title: “Fast Fluctuations Around Changing Set Points: A State-Space
  Model of Informal Meditation Practice, Daily Emotions, and Social
  Integration”; the README, `DESCRIPTION`, and the vignette name all
  five authors.
- The scripts article (`scripts`, was `emotion-scripts`) shows, without
  running them, the scripts of the analyses the manuscript reports: the
  static and study-phase set-point models, the schedule descriptives,
  the derived quantities, the figures, and the supplemental tables.
  Results are written as small files, one folder per model, under
  `.setup/data-analysis/results/`.
- Analysis scripts skip with a message, never an error, when the
  restricted data or an earlier script’s output is missing. The
  restricted parent-study data are in `.setup/data-private/` and are
  never public.
- Monte Carlo draws use the Cholesky factor, so the same seed gives the
  same intervals on any machine.
- The multiplicity adjustment across the cross-regressive paths is
  Benjamini–Hochberg.
- The script files, the results, figures, and supplement stay out of the
  public repository until the manuscript is accepted; the scripts
  article shows the code of the reported analyses.
- Built in the project image (`manemotionmultipletimescales`, pinned by
  digest in `.sif/pull.sh`) with the template files of rProject 0.0.128;
  `.sim/make.sh` builds the project (`CLEAN=1`, `CLEAN_DATA=1`).

## manEmotionMultipleTimescales 0.9.1

- Initial setup
