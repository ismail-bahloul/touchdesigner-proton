#!/usr/bin/env bash
# Build the archive in Valve's SDK container (podman). Run prepare.sh first.
# Usage: ./build.sh [jobs]
#
# Always starts from an empty build folder: restarting a failed make breaks some
# generated files. ccache makes the next builds faster.
set -euo pipefail
HERE=$(dirname "$(realpath "${BASH_SOURCE[0]}")")
. "$HERE/config.sh"
SRC=$WORK/src; OBJ=$WORK/obj; OUT=$WORK/out; JOBS=${1:-$(nproc)}
[ -d "$SRC" ] || { echo "No sources in $SRC, run ./prepare.sh first" >&2; exit 1; }
[ "$(git -C "$SRC" describe --tags)" = "$NAME" ] || { echo "The sources are not prepared for $NAME, run ./prepare.sh" >&2; exit 1; }

exec 9> "$WORK/build.lock"
flock -n 9 || { echo "Another build is running in $WORK" >&2; exit 1; }

export CCACHE_DIR=$WORK/ccache CARGO_HOME=$WORK/cargo CCACHE_MAXSIZE=20G
mkdir -p "$CCACHE_DIR" "$CARGO_HOME" "$SRC/contrib" "$OUT"
# Get the big downloads now, with retries. The build would do it from inside the
# container, where one network error stops everything.
while read -r url; do
    f=$SRC/contrib/${url##*/}
    [ -s "$f" ] && continue
    curl -fL --retry 5 --retry-all-errors -o "$f.tmp" "$url"
    mv "$f.tmp" "$f"
done <<EOF
https://dl.winehq.org/wine/wine-gecko/2.47.4/wine-gecko-2.47.4-x86.tar.xz
https://dl.winehq.org/wine/wine-gecko/2.47.4/wine-gecko-2.47.4-x86_64.tar.xz
https://github.com/madewokherd/wine-mono/releases/download/wine-mono-11.3.0/wine-mono-11.3.0-x86.tar.xz
https://github.com/madewokherd/xalia/releases/download/xalia-0.5.1/xalia-0.5.1-net48-mono.zip
https://www.x.org/releases/individual/app/xrandr-1.5.4.tar.xz
EOF

rm -rf "${OBJ:?}"; mkdir -p "$OBJ"; cd "$OBJ"
# Host network: the build downloads a few small sources from inside the container
"$SRC/configure.sh" --build-name="$NAME" --container-engine=podman \
    --docker-opts="--network host --dns-option attempts:5 --dns-option timeout:5"
nice -n 15 make -j"$JOBS" redist

cp "$NAME.tar.gz" "$OUT/"
cd "$OUT"
# The same files 40% smaller, for the systems that have zstd
zcat "$NAME.tar.gz" | zstd -19 --long=27 -T0 -q -f -o "$NAME.tar.zst"
sha256sum "$NAME.tar.gz" "$NAME.tar.zst" > "$NAME.sha256"
echo "Done: $OUT/$NAME.tar.gz and .tar.zst"
