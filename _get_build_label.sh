#!/usr/bin/env bash

set -e

cd "$(dirname "$0")"

GODOT_COMMIT=$(jq -r '.godot_commit' config.json)
EMSCRIPTEN_VERSION=$(jq -r '.emscripten_version' config.json)


PATCHES=()

while read -r pr; do
  PATCHES+=("pr${pr}")
done < <(jq -r '.pulls[]' config.json)

while read -r patchfile; do
  PATCH_NAME="${patchfile##*/}"
  PATCHES+=("${PATCH_NAME%.*}")
done < <(jq -r '.patches[]' config.json)

NUM_PATCHES=${#PATCHES[@]}

if [ "$NUM_PATCHES" -eq 0 ]; then
  PATCHES="nopatches"
elif [ "$NUM_PATCHES" -le 3 ]; then
  PATCHES=$(IFS=+; echo "${PATCHES[*]}")
else
	# if there's more than 3 patches,
	#   just hash them so the filename doesn't get too long
  PATCH_HASH=$(printf '%s\n' "${PATCHES[@]}" | sha256sum | cut -c1-8)
  PATCHES="phash${PATCH_HASH}"
fi

ZIP_NAME="godot-custom-${GODOT_COMMIT}+${PATCHES}-emsdk${EMSCRIPTEN_VERSION}"

echo "$ZIP_NAME"
