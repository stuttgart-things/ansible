#!/usr/bin/env bash
# Publishes the archives of build.sh as releases, one per collection and version.
#
#   mirror/publish.sh missing <directory>   drops the archives already released
#   mirror/publish.sh release <directory>   creates the releases
#
# Needs gh and yq. A release is never replaced.
set -euo pipefail

action=${1:?usage: publish.sh missing|release <directory>}
dir=${2:?usage: publish.sh missing|release <directory>}
list=$(dirname "${BASH_SOURCE[0]}")/collections.yaml

while IFS=$'\t' read -r name repository tag commit; do
  release=${name/./-}-${tag#v}
  archive=${dir}/${release}.tar.gz
  source="Source: https://github.com/${repository}/tree/${commit}"

  case ${action} in
    missing)
      # Only "not found" means that it is missing, every other error stops here.
      if notes=$(gh release view "${release}" --json body --jq .body 2>&1); then
        # The same version from another commit would not be noticed otherwise.
        if [[ "${notes}" != *"${source}"* ]]; then
          echo "::error::${release} is released, but not from commit ${commit}"
          exit 1
        fi
        echo "${release} is already released"
        rm "${archive}" "${archive}.sha256"
      elif [ "${notes}" != "release not found" ]; then
        echo "::error::${release}: ${notes}"
        exit 1
      fi
      ;;
    release)
      [ -e "${archive}" ] || continue
      # Not "latest", that stays with the sthings collections.
      gh release create "${release}" "${archive}" "${archive}.sha256" --latest=false --title "${release}" \
        --notes "${name} ${tag#v}, built unchanged from its git tag \`${tag}\` for installing it without Galaxy.

${source}
SHA-256: \`$(cut -d' ' -f1 "${archive}.sha256")\`"
      ;;
    *)
      echo "unknown action: ${action}"
      exit 1
      ;;
  esac
done < <(yq -r '.collections[] | [.name, .repository, .tag, .commit] | @tsv' "${list}")
