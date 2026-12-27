#!/bin/sh
# Fetch exactly the reviewed upstream Docker configuration, without overwriting local data.
set -eu
cd "$(dirname "$0")"
if [ -e upstream ]; then
  echo "upstream already exists; refusing to overwrite it." >&2
  exit 1
fi
ref=$(cat upstream.ref)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
git -C "$tmp" init -q
git -C "$tmp" remote add origin https://github.com/supabase/supabase.git
git -C "$tmp" sparse-checkout init --cone
git -C "$tmp" sparse-checkout set docker
git -C "$tmp" fetch --depth=1 --filter=blob:none origin "$ref"
git -C "$tmp" checkout --detach FETCH_HEAD
test "$(git -C "$tmp" rev-parse HEAD)" = "$ref"
mv "$tmp/docker" upstream
cp upstream/.env.example upstream/.env
echo "Review upstream/.env and generate your own secrets before starting."
