#!/usr/bin/env bash

# Clone or pull the private repository into .verify (local only; never
# uploaded), so that Verify() can compare it with this project.
#
# Commits that the pull brings in (the user's pushes from Overleaf, or sends
# from another machine) are picked up, with no "O2G" keyword: a file the project
# has not changed since the last pull is copied into the project; a file changed
# on both sides is left alone and named (the next send that lists it overwrites
# it, and Send() says so). One line is printed ("O2G: 2 commits, 3 files"), and
# a commit that is not a send gets a row in .setup/logs/index.md.
# A file that an earlier pull left behind is copied too, pull or no pull: its
# copy here differs from the pushed one and is an earlier version of it (one of
# its last 200 commits), so it was not changed here
# ("O2G: 0 commits, 1 file (1 behind an earlier push)"). Never by this rule: a
# file Verify() skips or make writes, a file deleted here, and a file that the
# log of a pending push names (it is named as changed here).
# A file that a send from another machine added, and that is missing here, is
# restored ("O2G: 0 commits, 1 file (1 restored)"): the last commit of the
# file and the one that added it are sends (a "Log: .setup/logs/" line) that
# index.md here does not know (no row with the commit, none with its log and
# summary), so the folder never had the file. Never: a file Verify() skips or
# make writes, or one that the log of a pending push here names.
# The user's to-do list: when .setup/todo/todo.txt here is still the placeholder
# that AI() writes (the one line "TODO") and the pushed one is not, the pushed
# one is copied ("1 to-do list"). Agents never edit .setup/todo/; the pull may.
# The rows of the pushed index.md that index.md here lacks are merged into it
# ("3 rows of index.md"): no row here is dropped or changed (a pending row
# stays), and the file is not named as changed on both sides.
# <work>/tmp/verify/<project>.base keeps the commit before the session's first
# pull (VERIFY_BASE=new, which rp start sets, starts a session).
#
# Git only: no R and no Apptainer. Usually called by
#   apptainer exec -B ~/work:$(readlink -f ~/work) -B /scratch/ibp5092 ~/work/sif/docs.sif make verify RECORD=TRUE
# Where SSH keys are not visible in the container (e.g., Roar), run it on the
# host first:
#   bash .setup/scripts/verify.sh

set -Eeuo pipefail

path="$(pwd)"
project="$(sed -n 's/^project <- "\(.*\)"$/\1/p' .setup/scripts/project.R | head -n 1)"
if [[ -z "${project}" ]]; then
  echo "Cannot find project in .setup/scripts/project.R" >&2
  exit 1
fi

# a review is confidential: it has no repository
if grep -q '^type <- "review"' .setup/scripts/project.R; then
  echo "verify.sh: a review is local only" >&2
  exit 1
fi

# the private repository: .setup/repo/private-github.md (owner/repo), else
# jeksterslab-psu/<project>
repo="jeksterslab-psu/${project}"
if [[ -f .setup/repo/private-github.md ]]; then
  recorded="$(tr -d '[:space:]' < .setup/repo/private-github.md)"
  if [[ "${recorded}" == "none" ]]; then
    echo "verify.sh: local only (.setup/repo/private-github.md is none)" >&2
    exit 1
  fi
  if [[ "${recorded}" =~ ^[A-Za-z0-9._-]+/[A-Za-z0-9._-]+$ ]]; then
    repo="${recorded}"
  fi
fi

private="${VERIFY_DIR:-${path}/.verify}"
before=""
# quiet: the git output goes to <work>/tmp, and one line is printed
work="$(dirname "${path}")"
mkdir -p "${work}/tmp"
log_file="${work}/tmp/$(date +%Y-%m-%d)-verify.log"
{
  echo "[$(date '+%F %T')] ${project}: ${repo}"
  if [[ -d "${private}/.git" ]]; then
    before="$(git -C "${private}" rev-parse -q --verify HEAD || true)"
    # the clone may be on no branch, and send.sh needs one to push: put it on
    # the default branch of the repository, at the pushed commit
    git -C "${private}" fetch -q origin &&
      git -C "${private}" remote set-head origin --auto &&
      git -C "${private}" reset -q --hard &&
      branch="$(git -C "${private}" symbolic-ref --short refs/remotes/origin/HEAD)" &&
      branch="${branch#origin/}" &&
      git -C "${private}" checkout -q -f -B "${branch}" --track "origin/${branch}"
  else
    git clone -q "git@github.com:${repo}.git" "${private}"
  fi
} >> "${log_file}" 2>&1 || {
  echo "verify.sh: FAILED to pull ${repo}; log: ${log_file}" >&2
  exit 1
}

after="$(git -C "${private}" rev-parse HEAD)"
base_file="${work}/tmp/verify/${project}.base"
mkdir -p "${work}/tmp/verify"
if [[ "${VERIFY_BASE:-}" == "new" || ! -s "${base_file}" ]]; then
  echo "${before:-${after}}" > "${base_file}"
fi

type="$(sed -n 's/^type <- "\(.*\)"$/\1/p' .setup/scripts/project.R | head -n 1)"
index="${path}/.setup/logs/index.md"
index_file=".setup/logs/index.md"
commits=0
copied=0
behind=0
restored=0
merged=0
todo=0
kept=()
# the pushed files that are missing here, the sends that files were restored
# from, and what the row of such a send says
gone=()
sent=""
elsewhere="pulled (a send from elsewhere)"
# index.md as it is before anything is copied: what this folder knows of the
# sends, and its pending pushes (a table is needed to tell)
index_was=""
index_ok=0
if [[ -f "${index}" && ! -L "${index}" ]] && grep -q '^|---' "${index}"; then
  index_was="$(cat "${index}")"
  index_ok=1
fi
# whether a file is already in kept (no associative array: the bash of
# macOS is 3.2)
is_held() {
  local k
  [[ ${#kept[@]} -gt 0 ]] || return 1
  for k in "${kept[@]}"; do
    [[ "${k}" != "$1" ]] || return 0
  done
  return 1
}

# the blob of a file of the project, as git would store it ("" when missing)
blob_here() {
  if [[ -f "${path}/$1" && ! -L "${path}/$1" ]]; then
    git -C "${private}" hash-object --no-filters -- "${path}/$1"
  fi
}

# a row in index.md for a commit that is not a send (no "Log: .setup/logs/"
# line), once
index_row() {
  local sha="$1" subject row
  if grep -q '^Log: \.setup/logs/' \
    < <(git -C "${private}" log -1 --format=%B "${sha}"); then
    return 0
  fi
  subject="$(git -C "${private}" log -1 --format=%s "${sha}" | tr '|' '/')"
  row="| $(date +%F) | ${sha:0:7} | - | ${subject} | pulled (not a send) |"
  if [[ -f "${index}" ]] && ! grep -qF "| ${sha:0:7} |" "${index}" &&
    grep -q '^|---' "${index}"; then
    awk -v row="${row}" '{ print } /^\|---/ && !done { print row; done = 1 }' \
      "${index}" > "${index}.tmp" && mv "${index}.tmp" "${index}"
  fi
}

# what Verify() never compares (.VerifyChanges() of rProject: generated by
# make, local only, or secret), and what make writes whole
skip='^(\.git|\.verify|\.sif|\.library|\.claude|\.Rproj\.user|\.quarto|\.github)/'
skip+='|^(docs|pkgdown|quarto|man|src)/|^detritus|^LICENSE|bib\.bib$|TEMPDIR'
skip+='|^\.setup/(data-external|data-cache|build|quarto/bib|latex/pdf|latex/clean)/'
skip+='|^\.setup/data-analysis/.*\.txt$|^\.sim/[^/]*\.(out|err)$|^data/.*\.rda$'
skip+='|^vignettes/(vignettes\.bib$|fig-vignettes-|.*\.orig$)'
skip+='|^(NAMESPACE|AGENTS\.md|CLAUDE\.md|\.Rbuildignore|README\.md|CITATION\.cff)$'
skip+='|^(R/RcppExports\.R|\.Renviron|\.Rprofile|latexmkrc|project\.Rproj)$'
made=""
made_ready=0

# the files make writes that only a list can name: the library copies in R/,
# the vignettes knitted from .setup/vignettes/*.orig, the files of the data
# manifest, and the template files that are not kept (tier 2 of rProject's
# manifest, where rProject is next to the project or RPROJECT names it).
# A template file is made only in a project whose type takes its set (column
# 1 of the manifest; the sets of a type are .TemplateSets() of rProject, and
# the folders of the common set that infra and docker leave out are
# .TemplateSkip()): .setup/readme/README.Rmd is template output in a docker
# project and the user's own source in a package. A type that is not known
# (or none), or a manifest with other columns, takes every tier 2 row, as
# before the sets were read: a file is then left alone, never copied over.
made_list() {
  local root manifest sets="" leave=""
  manifest="${RPROJECT:-${work}/rProject}/inst/template/manifest.tsv"
  case "${type}" in
    rProject) sets="common package cran rproject" ;;
    cran) sets="common package cran" ;;
    man) sets="common package man" ;;
    lib | talk | cv | organize | grant) sets="common ${type}" ;;
    infra | docker)
      sets="common ${type}"
      leave=".setup/latex/ .setup/load/ .setup/r-miscellaneous/"
      ;;
    *) sets="" ;;
  esac
  for root in "${path}" "${private}"; do
    if [[ -d "${root}/.setup/r-dependencies" ]]; then
      find "${root}/.setup/r-dependencies" -name '*.R' -printf 'R/%f\n'
    fi
    if [[ -d "${root}/.setup/vignettes" ]]; then
      find "${root}/.setup/vignettes" -maxdepth 1 -name '*.orig' \
        -printf 'vignettes/%f\n' | sed 's/\.orig$//'
    fi
    if [[ -f "${root}/.setup/repo/data.tsv" ]]; then
      tail -n +2 "${root}/.setup/repo/data.tsv" | cut -f 1
    fi
  done
  if [[ -f "${manifest}" ]]; then
    if [[ "$(head -n 1 "${manifest}")" != $'set\ttier\tpath' ]]; then
      sets=""
    fi
    awk -F'\t' -v sets="${sets}" -v leave="${leave}" '
      BEGIN { all = (sets == ""); sets = " " sets " "; n = split(leave, out, " ") }
      $2 != "2" || $3 == "Makefile" || $3 ~ /(^|\/)\.gitignore$/ { next }
      !all && index(sets, " " $1 " ") == 0 { next }
      {
        for (i = 1; i <= n; i++) {
          if (!all && index($3, out[i]) == 1) { next }
        }
        print $3
      }' "${manifest}"
  fi
}

skipped() {
  local f="$1"
  if [[ "${f}" =~ ${skip} ]]; then
    return 0
  elif [[ "${f}" == .setup/scripts/* && "${f}" != .setup/scripts/project.R &&
    "${f}" != .setup/scripts/rproject.lock ]]; then
    # make writes the scripts; project.R and the lock are compared and sent
    return 0
  elif [[ "${f//secretscan/}" == *secrets* ]]; then
    return 0
  elif [[ "${type}" == "infra" && "${f}" == .setup/notes/claude.txt ]]; then
    return 0
  elif [[ "${type}" != "man" && "${type}" != "talk" &&
    "${f}" == .setup/latex/figures/* && "${f}" != .setup/latex/figures/psu/* ]]; then
    return 0
  fi
  if [[ ${made_ready} -eq 0 ]]; then
    # a list that cannot be read is an empty list
    made="$(made_list 2> /dev/null || true)"
    made_ready=1
  fi
  grep -qxF -- "${f}" <<< "${made}"
}

# is the blob $2 an earlier version of the file $1 (its last 200 commits)?
earlier() {
  git -C "${private}" log -n 200 -m --no-renames --no-abbrev --raw --format= \
    "${after}" -- "$1" |
    awk -v mine="$2" '$3 == mine || $4 == mine { found = 1 } END { exit !found }'
}

# does the log of a pending push name the file? ($2: the text of index.md to
# read the pending pushes from; index.md as it is now when not given)
listed() {
  local log rows
  if [[ $# -ge 2 ]]; then
    rows="$2"
  else
    [[ -f "${index}" ]] || return 1
    rows="$(cat "${index}")"
  fi
  while read -r log; do
    if [[ -n "${log}" && -f "${path}/.setup/logs/${log##*/}" ]] &&
      grep -qF -- "$1" "${path}/.setup/logs/${log##*/}"; then
      return 0
    fi
  done < <(awk -F' *[|] *' '/\(pending\)/ { print $4 }' <<< "${rows}")
  return 1
}

# a file whose copy here ($2, its blob) is an earlier version of the pushed
# one is behind, not changed here: copy it, unless Verify() skips it or the
# log of a pending push names it (then it is held, and named)
take() {
  local f="$1" mine="$2" sha
  if [[ -z "${mine}" ]] || skipped "${f}" || ! earlier "${f}" "${mine}"; then
    return 1
  elif listed "${f}"; then
    if ! is_held "${f}"; then
      kept+=("${f}")
    fi
    return 1
  fi
  sha="$(git -C "${private}" log -1 --format=%H "${after}" -- "${f}")"
  cp -p "${private}/${f}" "${path}/${f}" || return 1
  copied=$((copied + 1))
  behind=$((behind + 1))
  echo "behind ${f} (${sha:0:7})" >> "${log_file}"
  index_row "${sha}"
}

# the commits the pull brought in: copy what the project did not change
incoming() {
  local status f old new mine sha
  while IFS=$'\t' read -r status f; do
    old="$(git -C "${private}" rev-parse -q --verify "${before}:${f}" || true)"
    new="$(git -C "${private}" rev-parse -q --verify "${after}:${f}" || true)"
    mine="$(blob_here "${f}")"
    if [[ "${mine}" == "${new}" ]]; then
      continue
    elif [[ "${mine}" != "${old}" || -L "${path}/${f}" || -d "${path}/${f}" ]]; then
      if [[ -n "${new}" ]] && take "${f}" "${mine}"; then
        continue
      elif [[ -n "${new}" && "${f}" == "${index_file}" && ${index_ok} -eq 1 ]]; then
        # index.md is merged (merge_index), not kept whole
        :
      elif ! is_held "${f}"; then
        kept+=("${f}")
      fi
    elif [[ -z "${new}" ]]; then
      rm -f "${path:?}/${f}"
      copied=$((copied + 1))
    else
      mkdir -p "$(dirname "${path}/${f}")"
      cp -p "${private}/${f}" "${path}/${f}"
      copied=$((copied + 1))
    fi
    echo "${status} ${f}" >> "${log_file}"
  done < <(git -C "${private}" -c core.quotePath=false diff --no-renames \
    --name-status "${before}" "${after}")
  while read -r sha; do
    commits=$((commits + 1))
    index_row "${sha}"
  done < <(git -C "${private}" rev-list --reverse "${before}..${after}")
}

# the files that an earlier pull left behind (a pull by a verify.sh without
# the copy step, or one that this project did not run): every pushed file is
# compared with the project's, and only one that differs is looked up
stale() {
  local meta f mine i=0
  local files=() blobs=()
  while IFS=$'\t' read -r meta f; do
    if [[ "${meta}" != 100???" blob "* ]]; then
      continue
    elif [[ -f "${path}/${f}" && ! -L "${path}/${f}" ]]; then
      files+=("${f}")
      blobs+=("${meta##* }")
    elif [[ ! -e "${path}/${f}" && ! -L "${path}/${f}" ]]; then
      gone+=("${f}")
    fi
  done < <(git -C "${private}" -c core.quotePath=false ls-tree -r "${after}")
  [[ ${#files[@]} -gt 0 ]] || return 0
  while read -r mine; do
    f="${files[${i}]}"
    if [[ "${mine}" != "${blobs[${i}]}" ]] && ! is_held "${f}"; then
      take "${f}" "${mine}" || true
    fi
    i=$((i + 1))
  done < <(printf '%s\n' "${files[@]/#/${path}/}" |
    git -C "${private}" hash-object --no-filters --stdin-paths)
}

# the log of a send (its "Log: .setup/logs/" line; "" for another commit),
# and the subject of a commit as a row of index.md has it
log_of() {
  local log
  log="$(git -C "${private}" log -1 --format=%B "$1" |
    sed -n 's|^Log: \.setup/logs/\([^[:space:]]*\).*$|\1|p')"
  echo "${log%%$'\n'*}"
}
subject_of() {
  git -C "${private}" log -1 --format=%s "$1" | tr '|' '/'
}

# does the text of index.md ($1) have a row with the log $2 and the summary $3?
has_row() {
  L="$2" S="$3" awk -F' *[|] *' '
    $4 == ENVIRON["L"] && $5 == ENVIRON["S"] { found = 1 }
    END { exit !found }' <<< "$1"
}

# the sends (of the last 200) that index.md here did not know before this
# run: no row with the commit, and none with its log and summary (a pending
# row is the row of a send made here whose record was not written)
foreign_sends() {
  local sha
  while read -r sha; do
    if [[ -n "${sha}" ]] &&
      ! has_row "${index_was}" "$(log_of "${sha}")" "$(subject_of "${sha}")"; then
      echo "${sha}"
    fi
  done < <(git -C "${private}" log -n 200 --format=%H \
    --grep='^Log: \.setup/logs/' "${after}" |
    awk -F' *[|] *' '
      NR == FNR { if ($3 ~ /^[0-9a-f]+$/ && length($3) >= 7) { known[substr($3, 1, 7)] = 1 }; next }
      !(substr($0, 1, 7) in known)' <(printf '%s\n' "${index_was}") -)
}

# a row in index.md for a send made elsewhere, when the merge brought none
send_row() {
  local sha="$1" log subject row
  log="$(log_of "${sha}")"
  subject="$(subject_of "${sha}")"
  row="| $(date +%F) | ${sha:0:7} | ${log} | ${subject} | ${elsewhere} |"
  if [[ -f "${index}" ]] && ! grep -qF "| ${sha:0:7} |" "${index}" &&
    ! has_row "$(cat "${index}")" "${log}" "${subject}" && grep -q '^|---' "${index}"; then
    awk -v row="${row}" '{ print } /^\|---/ && !done { print row; done = 1 }' \
      "${index}" > "${index}.tmp" && mv "${index}.tmp" "${index}"
  fi
}

# the files that sends from elsewhere added and this folder never had: a
# pushed file that is missing here is restored when its last commit and the
# commit that added it are sends index.md here did not know (a file deleted
# here came with a commit the folder knows, and stays deleted). Never: a file
# Verify() skips or make writes, or one that the log of a push pending here
# (before this run) names. Without a table in index.md nothing is known of the
# sends, and nothing is restored
restore() {
  local f last added foreign parent
  local stop=()
  [[ ${#gone[@]} -gt 0 && ${index_ok} -eq 1 ]] || return 0
  foreign="$(foreign_sends)"
  [[ -n "${foreign}" ]] || return 0
  # one pass over the history, down to the oldest of these sends: the last
  # commit of each missing file, and the last one that added it
  while read -r parent; do
    [[ -z "${parent}" ]] || stop+=("^${parent}")
  done < <(git -C "${private}" log -1 --format=%P "${foreign##*$'\n'}" | tr ' ' '\n')
  while IFS=$'\t' read -r f last added; do
    if [[ -z "${f}" || -e "${path}/${f}" || -L "${path}/${f}" ]] || skipped "${f}"; then
      continue
    elif listed "${f}" "${index_was}"; then
      echo "not restored ${f} (the log of a pending push names it)" >> "${log_file}"
      continue
    elif ! mkdir -p "$(dirname "${path}/${f}")" 2> /dev/null ||
      ! cp -p "${private}/${f}" "${path}/${f}"; then
      continue
    fi
    copied=$((copied + 1))
    restored=$((restored + 1))
    echo "restored ${f} (${last:0:7}, added by ${added:0:7})" >> "${log_file}"
    if ! grep -qxF -- "${last}" <<< "${sent}"; then
      sent="${sent:+${sent}$'\n'}${last}"
    fi
  done < <(git -C "${private}" -c core.quotePath=false log -m --no-renames --name-status \
    --format='commit %H' "${after}" ${stop[@]+"${stop[@]}"} |
    awk -F'\t' '
      FNR == 1 { part++ }
      part == 1 { foreign[$0] = 1; next }
      part == 2 { gone[$0] = 1; next }
      NF == 1 && /^commit / { sha = substr($0, 8); next }
      NF >= 2 && ($2 in gone) {
        if (!($2 in last)) { last[$2] = sha }
        if ($1 == "A" && !($2 in added)) { added[$2] = sha }
      }
      END {
        for (f in added) {
          if ((last[f] in foreign) && (added[f] in foreign)) {
            print f "\t" last[f] "\t" added[f]
          }
        }
      }' <(printf '%s\n' "${foreign}") <(printf '%s\n' "${gone[@]}") - | sort)
}

# a pending row of the pushed index.md ($1), as a row to merge: nothing when
# index.md here has the row (its date, log, and summary; pending or not);
# else the row with the commit of the send (the newest commit with the log
# and the summary), since a row that is pending elsewhere is not a push
# pending here; nothing when no commit is found (a push that was never made)
pending_row() {
  local day log summary sha
  IFS=$'\t' read -r day log summary < <(
    awk -F' *[|] *' '{ print $2 "\t" $4 "\t" $5 }' <<< "$1"
  )
  if [[ -z "${log}" ]] || D="${day}" L="${log}" S="${summary}" awk -F' *[|] *' '
    $2 == ENVIRON["D"] && $4 == ENVIRON["L"] && $5 == ENVIRON["S"] { found = 1 }
    END { exit !found }' "${index}"; then
    return 0
  fi
  sha="$(git -C "${private}" log --format='%H%x09%s' -F \
    --grep="Log: .setup/logs/${log}" "${after}" |
    S="${summary}" awk '
      {
        s = $0
        sub(/^[^\t]*\t/, "", s)
        gsub(/[|]/, "/", s)
      }
      s == ENVIRON["S"] && sha == "" { sha = substr($0, 1, 7) }
      END { print sha }')"
  if [[ -z "${sha}" ]]; then
    echo "index.md: pending row not merged (no commit): ${log}" >> "${log_file}"
    return 0
  fi
  echo "| ${day} | ${sha} | ${log} | ${summary} | ${elsewhere} |"
}

# the rows of the pushed index.md that index.md here lacks are added to it. A
# row with a commit is the same row when the commits agree (their first 7
# characters), another row when the lines agree. A row to add goes above the
# next pushed row that is here (the order of the pushed file), or below the
# last row. No row here is dropped or reordered (a pending row stays); the
# one row that is replaced is a row this script wrote for a send made
# elsewhere, by the pushed row of the same commit
merge_index() {
  local theirs="${private}/${index_file}" rows line
  [[ ${index_ok} -eq 1 && -f "${index}" && ! -L "${index}" && -f "${theirs}" ]] || return 0
  if cmp -s "${index}" "${theirs}" || ! grep -q '^|---' "${index}" ||
    ! grep -q '^|---' "${theirs}"; then
    return 0
  fi
  rows="$(
    awk 'table && /^\|/ { print } /^\|---/ { table = 1 }' "${theirs}" |
      while IFS= read -r line; do
        if [[ "${line}" == *"| (pending) |"* ]]; then
          pending_row "${line}"
        else
          printf '%s\n' "${line}"
        fi
      done
  )"
  [[ -n "${rows}" ]] || return 0
  awk -F' *[|] *' -v mark="${elsewhere}" '
    function key() {
      if ($3 ~ /^[0-9a-f]+$/ && length($3) >= 7) {
        return "commit " substr($3, 1, 7)
      }
      return "row " $0
    }
    NR == FNR {
      n++
      theirs[n] = $0
      theirs_key[n] = key()
      theirs_mark[n] = ($6 == mark)
      next
    }
    {
      m++
      mine[m] = $0
      if (table && /^\|/) {
        if (!(key() in at)) {
          at[key()] = m
          marked[m] = ($6 == mark)
        }
        last = m
      }
      if (/^\|---/ && !table) {
        table = 1
        last = m
      }
    }
    END {
      anchor = 0
      for (i = n; i >= 1; i--) {
        k = theirs_key[i]
        if (k in at) {
          anchor = at[k]
          if (anchor > 0 && marked[anchor] && !theirs_mark[i]) {
            mine[anchor] = theirs[i]
            marked[anchor] = 0
          }
        } else if (!(k in added)) {
          added[k] = 1
          above[anchor] = theirs[i] "\n" above[anchor]
        }
      }
      for (j = 1; j <= m; j++) {
        printf "%s", above[j]
        print mine[j]
        if (j == last) {
          printf "%s", above[0]
        }
      }
    }' <(printf '%s\n' "${rows}") "${index}" > "${index}.tmp" || {
    rm -f "${index}.tmp"
    return 0
  }
  if cmp -s "${index}.tmp" "${index}"; then
    rm -f "${index}.tmp"
    return 0
  fi
  merged=$(($(wc -l < "${index}.tmp") - $(wc -l < "${index}")))
  echo "index.md: ${merged} rows merged" >> "${log_file}"
  mv "${index}.tmp" "${index}"
}

# the user's to-do list, pushed from GitHub or Overleaf, over the placeholder
# of AI() (the one line "TODO"): the list here was never written
placeholder() {
  local f=".setup/todo/todo.txt"
  [[ -f "${path}/${f}" && ! -L "${path}/${f}" && -f "${private}/${f}" ]] ||
    return 0
  [[ "$(tr -d '[:space:]' < "${path}/${f}")" == "TODO" ]] || return 0
  ! cmp -s "${private}/${f}" "${path}/${f}" || return 0
  cp -p "${private}/${f}" "${path}/${f}" || return 0
  copied=$((copied + 1))
  todo=1
  echo "placeholder ${f}" >> "${log_file}"
  # no longer a file changed on both sides
  local i rest=()
  for i in ${kept[@]+"${kept[@]}"}; do
    [[ "${i}" == "${f}" ]] || rest+=("${i}")
  done
  kept=(${rest[@]+"${rest[@]}"})
}

pulled=0
if [[ -n "${before}" && "${before}" != "${after}" ]] &&
  git -C "${private}" merge-base --is-ancestor "${before}" "${after}"; then
  pulled=1
  incoming
fi
stale
restore
placeholder
merge_index
if [[ -n "${sent}" ]]; then
  while read -r sha; do
    send_row "${sha}"
  done <<< "${sent}"
fi

if [[ ${pulled} -eq 1 || $((behind + restored + merged + todo)) -gt 0 ]]; then
  row="O2G: ${commits} commits, ${copied} files"
  [[ ${commits} -ne 1 ]] || row="${row/commits/commit}"
  [[ ${copied} -ne 1 ]] || row="${row/files/file}"
  note=""
  [[ ${behind} -eq 0 ]] || note="${behind} behind an earlier push"
  [[ ${restored} -eq 0 ]] || note="${note:+${note}, }${restored} restored"
  [[ ${todo} -eq 0 ]] || note="${note:+${note}, }1 to-do list"
  if [[ ${merged} -eq 1 ]]; then
    note="${note:+${note}, }1 row of index.md"
  elif [[ ${merged} -gt 1 ]]; then
    note="${note:+${note}, }${merged} rows of index.md"
  fi
  echo "${row}${note:+ (${note})}"
fi
if [[ ${#kept[@]} -gt 0 ]]; then
  echo "O2G: not copied, changed here too (a send overwrites): ${kept[*]:0:5}$(
    [[ ${#kept[@]} -le 5 ]] || echo " ... ${#kept[@]} files: ${log_file}"
  )"
  printf 'kept %s\n' "${kept[@]}" >> "${log_file}"
fi

echo ".verify is at $(git -C "${private}" log --oneline -1)"
