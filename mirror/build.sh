#!/usr/bin/env bash
# Builds the collections of collections.yaml from their git tags.
#
#   mirror/build.sh <new directory for the archives>
#
# Needs git, yq and ansible-galaxy. Runs no code of the collections.
set -euo pipefail

out=${1:?usage: build.sh <new directory for the archives>}
list=$(dirname "${BASH_SOURCE[0]}")/collections.yaml
mkdir "${out}"
out=$(cd "${out}" && pwd)

work=$(mktemp -d)
trap 'rm -rf "${work}"' EXIT

# An address nothing listens on, so a missing collection cannot come from Galaxy.
galaxy=(ansible-galaxy collection)
export ANSIBLE_GALAXY_SERVER=http://127.0.0.1:9/

fail() {
  echo "::error::$1"
  exit 1
}

while IFS=$'\t' read -r name repository tag commit; do
  src=${work}/${name}
  git -c advice.detachedHead=false clone --quiet --depth 1 --branch "${tag}" \
    "https://github.com/${repository}.git" "${src}" 2>"${work}/log" ||
    { cat "${work}/log"; fail "${name}: cannot clone tag ${tag}"; }

  # A tag can be moved, a commit cannot.
  actual=$(git -C "${src}" rev-parse HEAD)
  [ "${actual}" = "${commit}" ] || fail "${name}: tag ${tag} is commit ${actual}, expected ${commit}"

  "${galaxy[@]}" build "${src}" --output-path "${out}" >/dev/null
  archive=${name/./-}-${tag#v}.tar.gz
  [ -e "${out}/${archive}" ] || fail "${name}: ${archive} was not built, does galaxy.yml have another name or version?"
  (cd "${out}" && sha256sum "${archive}" >"${archive}.sha256")
  echo "built ${archive}"
done < <(yq -r '.collections[] | [.name, .repository, .tag, .commit] | @tsv' "${list}")

# Installing everything together shows that no dependency is missing.
{
  echo "collections:"
  for archive in "${out}"/*.tar.gz; do
    printf '  - name: %s\n    type: file\n' "${archive}"
  done
} >"${work}/requirements.yaml"
"${galaxy[@]}" install --no-cache -r "${work}/requirements.yaml" -p "${work}/installed" >"${work}/log" 2>&1 ||
  { cat "${work}/log"; fail "the collections cannot be installed on their own, is a dependency missing?"; }
echo "all collections install without Galaxy"
