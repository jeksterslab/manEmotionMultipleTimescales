#!/usr/bin/env bash

# Send a change set to the private repository (GitHub is primary): pull
# .verify, commit the files the change-set log lists (make send), push, and
# verify and record the push (make verify RECORD=TRUE). Run it on the host,
# in the project, where SSH keys work:
#   bash .setup/scripts/send.sh <image> <topic> [--fixup]
# <image>: the .sif to run make in (for example ~/work/sif/docs.sif).
# It stops, before anything else, when the topic's log still has a line that
# ends with TODO (a placeholder of make log).
# A project with an Overleaf mirror: then click "Pull GitHub changes into
# Overleaf" in its Overleaf project.
# A project with a mirror (.setup/repo/private-mirror.md: the address of a
# second private repository, or none): the same commit is pushed there after
# a passing verify. A failed mirror push does not fail the send.

set -Eeuo pipefail

if [[ $# -lt 2 ]]; then
  sed -n '3,15p' "$0" >&2
  exit 2
fi
image="$1"
topic="$2"
fixup=FALSE
if [[ "${3:-}" == "--fixup" ]]; then
  fixup=TRUE
fi
if [[ ! -f "${image}" ]]; then
  echo "send.sh: no image ${image}" >&2
  exit 2
fi
# a log that still has a placeholder of make log (a line that ends with
# TODO) is not finished: nothing is sent
log=""
for f in .setup/logs/????-??-??-"${topic}".md; do
  [[ ! -f "${f}" ]] || log="${f}"
done
if [[ -n "${log}" ]] && grep -nE '(^|[ :-])TODO$' "${log}" >&2; then
  echo "send.sh: ${log} has a TODO: fill it in; nothing was sent" >&2
  exit 1
fi
binds=(-B "${HOME}/work:$(readlink -f "${HOME}/work")")
if [[ -d /scratch/ibp5092 ]]; then
  binds+=(-B /scratch/ibp5092)
fi
run() {
  apptainer exec "${binds[@]}" "${image}" "$@"
}

bash .setup/scripts/verify.sh
run make send TOPIC="${topic}" FIXUP="${fixup}"
if [[ -z "$(git -C .verify log --oneline '@{upstream}..HEAD')" ]]; then
  echo "send.sh: nothing to push."
  exit 0
fi
git -C .verify push -q
echo "send.sh: pushed $(git -C .verify log --oneline -1)"
bash .setup/scripts/verify.sh
run make verify RECORD=TRUE
mirror=""
if [[ -f .setup/repo/private-mirror.md ]]; then
  mirror="$(head -n 1 .setup/repo/private-mirror.md | tr -d '[:space:]')"
fi
if [[ -n "${mirror}" && "${mirror}" != "none" ]]; then
  branch="$(git -C .verify symbolic-ref --short HEAD)"
  if git -C .verify push -q "${mirror}" "HEAD:refs/heads/${branch}" \
    > /dev/null 2>&1; then
    echo "send.sh: mirror at $(git -C .verify rev-parse --short=7 HEAD) (${mirror})"
  else
    echo "send.sh: mirror NOT pushed (${mirror}): rp mirror, later"
  fi
fi
