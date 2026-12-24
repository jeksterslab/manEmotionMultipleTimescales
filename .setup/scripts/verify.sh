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

# the blob of a file of the project, as git would store it ("" when missing)
blob_here() {
  if [[ -f "${path}/$1" && ! -L "${path}/$1" ]]; then
    git -C "${private}" hash-object --no-filters -- "${path}/$1"
  fi
}

# the commits the pull brought in: copy what the project did not change
incoming() {
  local status f old new mine sha subject index row
  local copied=0 commits=0 kept=()
  while IFS=$'\t' read -r status f; do
    old="$(git -C "${private}" rev-parse -q --verify "${before}:${f}" || true)"
    new="$(git -C "${private}" rev-parse -q --verify "${after}:${f}" || true)"
    mine="$(blob_here "${f}")"
    if [[ "${mine}" == "${new}" ]]; then
      continue
    elif [[ "${mine}" != "${old}" || -L "${path}/${f}" || -d "${path}/${f}" ]]; then
      kept+=("${f}")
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
  # a row for each commit that is not a send (no "Log: .setup/logs/" line)
  index="${path}/.setup/logs/index.md"
  while read -r sha; do
    commits=$((commits + 1))
    if grep -q '^Log: \.setup/logs/' \
      < <(git -C "${private}" log -1 --format=%B "${sha}"); then
      continue
    fi
    subject="$(git -C "${private}" log -1 --format=%s "${sha}" | tr '|' '/')"
    row="| $(date +%F) | ${sha:0:7} | - | ${subject} | pulled (not a send) |"
    if [[ -f "${index}" ]] && ! grep -qF "| ${sha:0:7} |" "${index}" &&
      grep -q '^|---' "${index}"; then
      awk -v row="${row}" '{ print } /^\|---/ && !done { print row; done = 1 }' \
        "${index}" > "${index}.tmp" && mv "${index}.tmp" "${index}"
    fi
  done < <(git -C "${private}" rev-list --reverse "${before}..${after}")
  row="O2G: ${commits} commits, ${copied} files"
  [[ ${commits} -ne 1 ]] || row="${row/commits/commit}"
  [[ ${copied} -ne 1 ]] || row="${row/files/file}"
  echo "${row}"
  if [[ ${#kept[@]} -gt 0 ]]; then
    echo "O2G: not copied, changed here too (a send overwrites): ${kept[*]:0:5}$(
      [[ ${#kept[@]} -le 5 ]] || echo " ... ${#kept[@]} files: ${log_file}"
    )"
    printf 'kept %s\n' "${kept[@]}" >> "${log_file}"
  fi
}

if [[ -n "${before}" && "${before}" != "${after}" ]] &&
  git -C "${private}" merge-base --is-ancestor "${before}" "${after}"; then
  incoming
fi

echo ".verify is at $(git -C "${private}" log --oneline -1)"
