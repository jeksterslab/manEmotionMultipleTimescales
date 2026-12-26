#!/usr/bin/env Rscript

args <- commandArgs(trailingOnly = TRUE)
path <- as.character(x = args[1])
source(
  file = file.path(
    path,
    ".setup",
    "scripts",
    "project.R"
  )
)
# Secrets are read from the local machine, never from the project.
# The first file that defines `tokens` wins:
#   1. Sys.getenv("RPROJECT_SECRETS")
#   2. ~/.config/rproject/<project>.R
#   3. ~/.config/rproject/secrets.R
#   4. .setup/scripts/secrets.R (legacy; prints a warning)
secrets_legacy <- file.path(
  path,
  ".setup",
  "scripts",
  "secrets.R"
)
secrets_candidates <- c(
  Sys.getenv(x = "RPROJECT_SECRETS"),
  file.path(
    "~",
    ".config",
    "rproject",
    paste0(project, ".R")
  ),
  file.path(
    "~",
    ".config",
    "rproject",
    "secrets.R"
  ),
  secrets_legacy
)
secrets_candidates <- secrets_candidates[
  nzchar(x = secrets_candidates) & file.exists(secrets_candidates)
]
tokens <- NULL
secrets_path <- NULL
for (secrets_candidate in secrets_candidates) {
  secrets_env <- new.env(parent = globalenv())
  sys.source(
    file = secrets_candidate,
    envir = secrets_env
  )
  tokens <- get0(
    x = "tokens",
    envir = secrets_env,
    inherits = FALSE
  )
  if (length(x = tokens) > 0) {
    secrets_path <- secrets_candidate
    break
  }
}
rm(list = ls(pattern = "^secrets_(env|candidate|candidates)$"))
if (!is.null(x = secrets_path)) {
  if (secrets_path == secrets_legacy) {
    warning(
      paste0(
        "\n\nSecrets were read from ",
        secrets_legacy,
        ".\nMove them to ~/.config/rproject/secrets.R (chmod 600)",
        " and remove the tokens from Overleaf.\n\n"
      ),
      call. = FALSE
    )
  } else {
    secrets_mode <- file.info(secrets_path)$mode
    if (
      bitwAnd(
        a = as.integer(x = secrets_mode),
        b = strtoi(x = "077", base = 8L)
      ) != 0L
    ) {
      Sys.chmod(
        paths = secrets_path,
        mode = "600"
      )
      message(
        paste0(
          "\n\nPermissions of ",
          secrets_path,
          " changed from ",
          format(x = secrets_mode),
          " to 600.\n\n"
        )
      )
    }
  }
  message(
    paste0(
      "\n\nSecrets read from ",
      secrets_path,
      ": ",
      paste(names(x = tokens), collapse = ", "),
      "\n\n"
    )
  )
  keys <- names(x = tokens)
  env <- rep(x = "", times = length(x = keys))
  for (i in seq_along(along.with = tokens)) {
    env[i] <- paste0(
      "export",
      " ",
      keys[i],
      "=",
      tokens[i]
    )
  }
  writeLines(text = env, con = "~/.bash-secrets")
  Sys.setenv(
    GITHUB_PAT = tokens["GITHUB_PAT"]
  )
} else {
  message(
    paste0(
      "\n\n",
      "No secrets found.",
      " Put tokens in ~/.config/rproject/secrets.R",
      " (not needed in GitHub Actions).",
      "\n\n"
    )
  )
  tokens <- NULL
}
dot_library_folder <- file.path(
  path,
  ".library"
)
dir.create(
  path = dot_library_folder,
  showWarnings = FALSE,
  recursive = TRUE
)
dot_gitignore_file <- file.path(
  dot_library_folder,
  ".gitignore"
)
if (!file.exists(dot_gitignore_file)) {
  dot_gitignore <- c(
    "*",
    "*/"
  )
  con <- file(description = dot_gitignore_file)
  writeLines(
    text = dot_gitignore,
    con = con,
    sep = "\n"
  )
  close(con = con)
}
.libPaths(
  new = dot_library_folder
)
Sys.setenv(
  R_LIBS_USER = dot_library_folder
)
installed <- utils::installed.packages()
pkg_installed <- installed[, "Package"]
if (!("pak" %in% pkg_installed)) {
  utils::install.packages(
    pkgs = "pak",
    repos = c(REPO_NAME = "https://packagemanager.posit.co/cran/latest"),
    lib = dot_library_folder,
    quiet = TRUE
  )
}
# install rProject alone into .library: pak looks only in `lib` for what is
# installed, so with dependencies it would rebuild from source every package
# the image already has (spec 2026-10-13-make-project-pak); the dependencies
# come from the image, which .libPaths() keeps after .library, locally and in
# GitHub Actions (rProject 0.0.57: make cleanpkg removes .library only)
rproject_install <- function(ref) {
  message(
    paste0(
      "\n\nInstalling rProject ",
      ref,
      " into .library (dependencies from the image).\n\n"
    )
  )
  rproject_missing <- paste0(
    "\n\nIf a dependency is missing, add it to the image",
    " (docker-docs or the project's .sif);",
    " make project does not install dependencies into .library.\n\n"
  )
  tryCatch(
    expr = pak::pkg_install(
      pkg = ref,
      lib = dot_library_folder,
      dependencies = FALSE,
      upgrade = FALSE
    ),
    error = function(e) {
      stop(
        paste0(
          "\n\nrProject could not be installed in .library:\n",
          conditionMessage(c = e),
          rproject_missing
        ),
        call. = FALSE
      )
    }
  )
  # load it in a fresh R process; a missing dependency belongs in the image
  rproject_load <- suppressWarnings(
    expr = system2(
      command = file.path(R.home(component = "bin"), "Rscript"),
      args = c(
        "--vanilla",
        "-e",
        shQuote(
          string = paste0(
            ".libPaths(c(\"",
            dot_library_folder,
            "\", .libPaths())); loadNamespace(\"rProject\")"
          )
        )
      ),
      stdout = TRUE,
      stderr = TRUE
    )
  )
  if (!is.null(x = attr(x = rproject_load, which = "status"))) {
    stop(
      paste0(
        "\n\nrProject was installed in .library but does not load:\n",
        paste(rproject_load, collapse = "\n"),
        rproject_missing
      ),
      call. = FALSE
    )
  }
}
# the rProject to install (rProject 0.0.57: lock by default): the one in
# .setup/scripts/rproject.lock (written by make auto), locally and in GitHub
# Actions, so that a rebuild uses the rProject that built the release;
# make upgrade (or make project LOCK=FALSE) follows the current commit on
# GitHub; a project without a lock keeps the rProject in its .library (a
# build does not change its tools without a request) and says when a newer
# one exists. make upgrade also writes the new commit and version to the
# lock, so that the next make project keeps them
rproject_mode <- toupper(x = c(args[2], "")[1])
# docker-* follow the latest rProject at every build (no lock)
# the project's type (project.R)
rproject_type <- get0(
  x = "type",
  envir = globalenv(),
  inherits = FALSE,
  ifnotfound = ""
)
rproject_upgrade <- rproject_mode %in% c("UPGRADE", "FALSE") ||
  identical(x = rproject_type, y = "docker")
rproject_lock <- file.path(path, ".setup", "scripts", "rproject.lock")
rproject_lock_env <- new.env()
if (file.exists(rproject_lock)) {
  sys.source(file = rproject_lock, envir = rproject_lock_env)
}
rproject_locked <- get0(
  x = "rproject_sha",
  envir = rproject_lock_env,
  inherits = FALSE,
  ifnotfound = NA_character_
)
if (rproject_upgrade) {
  message(
    paste0(
      "\n\nmake upgrade: rProject follows GitHub; the next make auto",
      " records the running image in the lock.\n\n"
    )
  )
} else if (!is.na(x = rproject_locked)) {
  message(paste0("\n\nrProject from the lock: ", rproject_locked, "\n\n"))
}
rproject_head <- suppressWarnings(
  expr = system2(
    command = "git",
    args = c(
      "ls-remote",
      "https://github.com/ijapesigan/rProject.git",
      "HEAD"
    ),
    stdout = TRUE,
    stderr = FALSE,
    env = c(
      "GIT_CONFIG_GLOBAL=/dev/null",
      "GIT_TERMINAL_PROMPT=0"
    )
  )
)
rproject_head <- substr(
  x = c(rproject_head, NA_character_)[1],
  start = 1,
  stop = 40
)
rproject_sha <- suppressWarnings(
  expr = utils::packageDescription(
    pkg = "rProject",
    lib.loc = dot_library_folder,
    fields = "RemoteSha"
  )
)
rproject_installed <- function() {
  # the version and the commit of the rProject in .library (NA: none)
  out <- suppressWarnings(
    expr = utils::packageDescription(
      pkg = "rProject",
      lib.loc = dot_library_folder,
      fields = c("Version", "RemoteSha")
    )
  )
  if (is.list(x = out)) {
    c(
      version = as.character(x = out[["Version"]]),
      sha = as.character(x = out[["RemoteSha"]])
    )
  } else {
    c(version = NA_character_, sha = NA_character_)
  }
}
rproject_before <- rproject_installed()
# the rProject to install: one function, so that it can be tested
# (tests/testthat/test-rProject-make-project.R in rProject).
#   upgrade    make upgrade, LOCK=FALSE, or a docker project
#   locked     the commit in the lock (NA: no lock)
#   installed  the commit in .library (NA: none, or from a local source)
#   head       the newest commit on GitHub (NA: not reached)
# target: the commit to have (NA: nothing is known; the caller installs the
# default branch when .library has none). newer: a newer rProject exists
# and is not taken.
rproject_choose <- function(upgrade,
                            locked,
                            installed,
                            head) {
  if (upgrade) {
    target <- ifelse(test = is.na(x = head), yes = installed, no = head)
  } else if (!is.na(x = locked)) {
    target <- locked
  } else if (!is.na(x = installed)) {
    target <- installed
  } else {
    target <- head
  }
  list(
    target = target,
    newer = !is.na(x = head) && !is.na(x = target) &&
      !identical(x = target, y = head)
  )
}
# the image must provide rProject's Imports at their minimum versions;
# make project never installs them into .library
rproject_imports <- function(ref) {
  description <- tempfile()
  ok <- suppressWarnings(
    expr = tryCatch(
      expr = utils::download.file(
        url = paste0(
          "https://raw.githubusercontent.com/ijapesigan/rProject/",
          ref,
          "/DESCRIPTION"
        ),
        destfile = description,
        quiet = TRUE
      ) == 0,
      error = function(e) {
        FALSE
      }
    )
  )
  if (isTRUE(x = ok)) {
    imports <- read.dcf(file = description, fields = "Imports")[1, 1]
    imports <- trimws(
      x = strsplit(
        x = gsub(pattern = "\n", replacement = " ", x = imports),
        split = ","
      )[[1]]
    )
    imports <- imports[nzchar(x = imports)]
    name <- sub(pattern = "\\s*\\(.*$", replacement = "", x = imports)
    minimum <- ifelse(
      test = grepl(pattern = ">=", x = imports),
      yes = sub(
        pattern = "^.*>=\\s*([^) ]+).*$",
        replacement = "\\1",
        x = imports
      ),
      no = NA_character_
    )
    have <- vapply(
      X = name,
      FUN = function(x) {
        out <- suppressWarnings(
          expr = utils::packageDescription(pkg = x, fields = "Version")
        )
        ifelse(
          test = is.null(x = out) || is.na(x = out),
          yes = NA_character_,
          no = out
        )
      },
      FUN.VALUE = character(length = 1)
    )
    bad <- is.na(x = have) | (
      !is.na(x = minimum) &
        !is.na(x = have) &
        mapply(
          FUN = function(a, b) {
            utils::compareVersion(a = a, b = b) < 0
          },
          a = ifelse(test = is.na(x = have), yes = "0", no = have),
          b = ifelse(test = is.na(x = minimum), yes = "0", no = minimum)
        )
    )
    if (any(bad)) {
      stop(
        paste0(
          "\n\nThe image does not provide what rProject ",
          substr(x = ref, start = 1, stop = 7),
          " imports: ",
          paste0(
            name[bad],
            ifelse(
              test = is.na(x = minimum[bad]),
              yes = "",
              no = paste0(" (>= ", minimum[bad], ")")
            ),
            collapse = ", "
          ),
          ".\nRebuild docs.sif (build docs), or use the image that",
          " built the release.\n\n"
        ),
        call. = FALSE
      )
    }
  }
  unlink(x = description)
}
rproject_choice <- rproject_choose(
  upgrade = rproject_upgrade,
  locked = rproject_locked,
  installed = rproject_sha,
  head = rproject_head
)
rproject_target <- rproject_choice$target
# rProject builds itself from source: install the working copy, so that make
# runs this rProject (its GitHub HEAD is the last public release, which may
# not read the current project files)
rproject_self <- identical(x = rproject_type, y = "rProject")
if (rproject_self) {
  message("\n\nInstalling rProject from this folder into .library.\n\n")
  # in a separate R process, so that this one loads the installed rProject
  # (not a namespace left by roxygen); GitHub Actions only installs, with
  # NAMESPACE and man/ as published (make all wrote them)
  rproject_self_code <- paste0(
    ".libPaths(c(\"",
    dot_library_folder,
    "\", .libPaths())); ",
    if (identical(x = Sys.getenv(x = "GITHUB_ACTIONS"), y = "true")) {
      ""
    } else {
      paste0("devtools::document(pkg = \"", path, "\"); ")
    },
    "install.packages(\"",
    path,
    "\", repos = NULL, type = \"source\", ",
    "lib = \"",
    dot_library_folder,
    "\")"
  )
  rproject_self_status <- system2(
    command = file.path(R.home(component = "bin"), "Rscript"),
    args = c("-e", shQuote(string = rproject_self_code))
  )
  if (!identical(x = as.integer(x = rproject_self_status), y = 0L)) {
    stop(
      "\n\nrProject could not be installed from this folder.\n\n",
      call. = FALSE
    )
  }
} else if (is.na(x = rproject_target)) {
  if (is.na(x = rproject_sha)) {
    rproject_install(ref = "ijapesigan/rProject")
  } else {
    message(
      "\n\nCould not reach GitHub; keeping the installed rProject.\n\n"
    )
  }
} else if (!identical(x = rproject_sha, y = rproject_target)) {
  rproject_imports(ref = rproject_target)
  rproject_install(
    ref = paste0(
      "ijapesigan/rProject",
      "@",
      rproject_target
    )
  )
}
if (!rproject_self && rproject_choice$newer) {
  message(
    paste0(
      "\n\nA newer rProject is on GitHub (",
      substr(x = rproject_head, start = 1, stop = 7),
      "); ",
      ifelse(
        test = is.na(x = rproject_locked),
        yes = "this project keeps ",
        no = "the lock keeps "
      ),
      substr(x = rproject_target, start = 1, stop = 7),
      ". make upgrade moves the project forward.\n\n"
    )
  )
}
rproject_after <- rproject_installed()
# make upgrade with a lock: write the new commit and version, so that the
# next make project keeps them (make auto records the image)
if (
  !rproject_self &&
    identical(x = rproject_mode, y = "UPGRADE") &&
    file.exists(rproject_lock) &&
    !is.na(x = rproject_after[["sha"]]) &&
    !identical(x = rproject_after[["sha"]], y = rproject_locked)
) {
  rproject_lock_lines <- readLines(con = rproject_lock, warn = FALSE)
  rproject_lock_lines <- sub(
    pattern = "^rproject_sha <- .*$",
    replacement = paste0(
      "rproject_sha <- \"",
      rproject_after[["sha"]],
      "\""
    ),
    x = rproject_lock_lines
  )
  rproject_lock_lines <- sub(
    pattern = "^rproject_version <- .*$",
    replacement = paste0(
      "rproject_version <- \"",
      rproject_after[["version"]],
      "\""
    ),
    x = rproject_lock_lines
  )
  writeLines(text = rproject_lock_lines, con = rproject_lock)
  message("\n\nmake upgrade: the lock now names this rProject.\n\n")
}
# one line on standard output (.sim/make.sh repeats it at the end of the
# job): the version of rProject, and whether this run changed it
rproject_same <- identical(x = rproject_before, y = rproject_after)
cat(
  paste0(
    "rProject ",
    ifelse(
      test = rproject_same,
      yes = paste0(rproject_after[["version"]], " (unchanged)"),
      no = paste0(
        ifelse(
          test = is.na(x = rproject_before[["version"]]),
          yes = "(none)",
          no = rproject_before[["version"]]
        ),
        " -> ",
        rproject_after[["version"]],
        ifelse(
          test = is.na(x = rproject_after[["sha"]]),
          yes = "",
          no = paste0(
            " (",
            substr(x = rproject_after[["sha"]], start = 1, stop = 7),
            ")"
          )
        )
      )
    ),
    "\n"
  )
)
# a local build in another image than the lock's: say so (an older sif is
# the user's to keep; the next make auto records the running one)
rproject_image <- get0(
  x = "image",
  envir = rproject_lock_env,
  inherits = FALSE,
  ifnotfound = NA_character_
)
if (
  !is.na(x = rproject_image) &&
    grepl(pattern = "@", x = rproject_image) &&
    file.exists("/.singularity.d/labels.json")
) {
  rproject_running <- grep(
    pattern = "org.opencontainers.image.base.digest",
    x = readLines(con = "/.singularity.d/labels.json", warn = FALSE),
    fixed = TRUE,
    value = TRUE
  )[1]
  if (
    !is.na(x = rproject_running) &&
      !grepl(
        pattern = sub(pattern = "^.*@", replacement = "", x = rproject_image),
        x = rproject_running,
        fixed = TRUE
      )
  ) {
    message(
      paste0(
        "\n\nThis sif is not the image in the lock (",
        rproject_image,
        "). The next make auto records the running image.\n\n"
      )
    )
  }
}
rProject::Project(
  path = path
)
rProject::Profile(
  path = path,
  project = project
)
rProject::Environment(
  path = path,
  project = project,
  tokens = tokens
)
rProject::BuildIgnore(
  path = path,
  project = project,
  add = ignore
)
rProject::Binary(
  path = path
)
rProject::License(
  path = path,
  type = license
)
# template files of the project's type (rProject 0.0.53 or later)
if (exists(x = "Template", envir = asNamespace(ns = "rProject"))) {
  rProject::Template(
    path = path
  )
}
# per-project AI instructions (rProject 0.0.34 or later)
if (exists(x = "AI", envir = asNamespace(ns = "rProject"))) {
  rProject::AI(
    path = path
  )
}
warnings()
