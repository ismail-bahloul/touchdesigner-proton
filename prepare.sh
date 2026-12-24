#!/usr/bin/env bash
# Get the GE-Proton sources and apply GE's patches, then ours.
# Safe to run again: it starts from clean sources every time.
set -euo pipefail
HERE=$(dirname "$(realpath "${BASH_SOURCE[0]}")")
. "$HERE/config.sh"
SRC=$WORK/src
mkdir -p "$WORK"

if [ ! -f "$WORK/cloned" ]; then
    echo "Cloning $GE_TAG (about 4 GB)..."
    git clone -q --depth 1 --branch "$GE_TAG" --recurse-submodules --shallow-submodules --jobs 8 "$GE_REPO" "$SRC"
    echo "$GE_TAG" > "$WORK/cloned"
elif [ "$(cat "$WORK/cloned")" != "$GE_TAG" ]; then
    echo "$SRC holds $(cat "$WORK/cloned"), not $GE_TAG. Use another WORK folder." >&2
    exit 1
fi
cd "$SRC"

echo "Cleaning the sources..."
git reset -q --hard "refs/tags/$GE_TAG"
git submodule foreach -q --recursive 'git reset -q --hard && git clean -qffdx'
git submodule update -q --init --recursive --force --depth 1
git clean -qffdx -e contrib    # contrib holds downloads, keep them

git -C nvidia-libs/nvcuda fetch -q --depth 1 origin "$NVCUDA_COMMIT"
git -C nvidia-libs/nvcuda checkout -q "$NVCUDA_COMMIT"

# GE's script reverts a few Wine commits that a shallow clone does not have
grep -oP 'git revert\b.*\s\K[0-9a-f]{40}' patches/protonprep-valve-staging.sh | while read -r c; do
    git -C wine fetch -q --depth 2 origin "$c"
done

echo "Applying GE's patches..."
# The script does not stop when a patch fails, so check its log
bash patches/protonprep-valve-staging.sh > "$WORK/ge-patches.log" 2>&1 || true
if grep -nE "^(fatal|error):|FAILED|can't find file|malformed patch|No such file" "$WORK/ge-patches.log"; then
    echo "GE's patches did not apply cleanly, see $WORK/ge-patches.log" >&2
    exit 1
fi
patch -s -Np1 -i .github/patches/0001-build-strip-binaries-early.patch

echo "Applying the TouchDesigner patches..."
for entry in proton:. wine:wine dxvk:dxvk dxvk-nvapi:dxvk-nvapi nvcuda:nvidia-libs/nvcuda nvenc:nvidia-libs/nvenc; do
    for p in "$HERE/patches/${entry%%:*}"/*.patch; do
        echo "  ${p#"$HERE/patches/"}"
        # no fuzz: a patch that has to guess needs a rebase
        patch -s -d "${entry#*:}" -Np1 --fuzz=0 -i "$p"
    done
done

# Generated files: Vulkan thunks and spec files
(cd wine && dlls/winevulkan/make_vulkan -x vk.xml -X video.xml && tools/make_specfiles) > "$WORK/generate.log" 2>&1

# The build takes its version from git describe
git -c user.name=build -c user.email=build@localhost tag -f -a "$NAME" -m "$NAME" > /dev/null
echo "Ready: $SRC"
