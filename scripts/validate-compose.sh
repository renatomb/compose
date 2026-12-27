#!/usr/bin/env bash
# Validate tracked base Compose examples and known overrides using sample-only environment files.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
if [[ "${CI:-}" != true ]]; then
  echo 'Run in a clean disposable checkout with CI=true; sample .env files will be created if missing.' >&2
  exit 1
fi
# Never replace a real env file.
fail=0
while IFS= read -r -d '' file; do
  dir=$(dirname "$file")
  echo "Checking $dir"
  (
    cd "$dir" || exit 1
    if [[ -f .env ]]; then
      echo "Refusing to use existing .env in $dir" >&2
      exit 1
    fi
    if [[ -f .env.example ]]; then
      # Required interpolation needs nonempty dummy values even though nothing is deployed.
      sed -E 's/^([A-Z_][A-Z_0-9]*)=$/\1=CI_ONLY_NOT_A_SECRET/' .env.example > .env || exit 1
      trap 'rm -f .env' EXIT
    fi
    docker compose -f docker-compose.yml config --quiet || exit 1
    for override in docker-compose.gpu.yml docker-compose.proxy.yml; do
      if [[ -f "$override" ]]; then
        docker compose -f docker-compose.yml -f "$override" config --quiet || exit 1
      fi
    done
  ) || fail=1
done < <(git ls-files -z '*/docker-compose.yml')
exit "$fail"
