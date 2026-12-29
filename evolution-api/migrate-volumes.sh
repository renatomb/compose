#!/usr/bin/env bash
# One-time copy of legacy named volumes into relative bind mounts. Never deletes the originals.
set -euo pipefail
cd -- "$(dirname -- "$0")"
project="${1:-evolution-api}"
volumes=(instances postgres_data redis_data)
targets=(instances postgres redis)

# Refuse ambiguous or unsafe migrations before writing anything.
for i in "${!volumes[@]}"; do
  volume="${project}_${volumes[i]}"
  target="${targets[i]}"
  docker volume inspect "$volume" >/dev/null || { echo "Missing volume: $volume" >&2; exit 1; }
  running="$(docker ps -q --filter "volume=$volume")"
  if [[ -n "$running" ]]; then
    echo "Volume $volume is in use. Stop the old stack with docker compose down (without -v)." >&2
    exit 1
  fi
  if [[ -e "$target" || -L "$target" ]]; then
    echo "Refusing to overwrite $target. Move existing directories aside first." >&2
    exit 1
  fi
done

stage="$(mktemp -d "$(pwd -P)/.migration-XXXXXX")"
trap 'echo "Migration interrupted. Originals are intact; staged data (if any): $stage" >&2' ERR
for i in "${!volumes[@]}"; do
  volume="${project}_${volumes[i]}"
  target="${targets[i]}"
  mkdir -- "$stage/$target"
  echo "Copying $volume -> ./$target"
  docker run --rm --network none --user 0:0 \
    --mount "type=volume,source=$volume,target=/from,readonly" \
    -v "$stage/$target:/to:z" \
    alpine:3.23 sh -ec 'if [ "$1" = postgres ]; then test -s /from/PG_VERSION || { echo "Source PostgreSQL volume is not initialized" >&2; exit 1; }; fi; cp -a /from/. /to/' sh "$target"
done

# Publish the copies only after every copy succeeded. Preserve owners and permissions.
for target in "${targets[@]}"; do
  mv -T -- "$stage/$target" "$target"
done
rmdir -- "$stage"
echo "Done. Original named volumes were not removed. Verify the new stack before deleting anything."
