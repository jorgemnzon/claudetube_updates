#!/usr/bin/env bash
# Builds an unsigned Claudetube APK. Usage: ./build.sh <newpipe tag> <extractor tag> <previous version code>
# Writes out/claudetube-unsigned.apk and out/info.env. It never needs the signing key.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
newpipe="$1"
extractor="$2"
previous="$3"
base="$(cat "$here/base.txt")"
work="$here/work"
rm -rf "$work" "$here/out"
mkdir -p "$here/out"

git clone --quiet --depth 1 --branch "$newpipe" https://github.com/TeamNewPipe/NewPipe.git "$work"
cd "$work"
git checkout --quiet -b claudetube
if [ "$base" != "$newpipe" ]; then
    # the files our changes were made on, so that git can merge instead of just patching
    git fetch --quiet --depth 1 origin tag "$base"
fi
git apply --3way --whitespace=nowarn "$here/claudetube.patch"

config=buildSrc/src/main/kotlin/ProjectConfig.kt
newpipe_code="$(sed -n 's/^const val NEWPIPE_VERSION_CODE = \([0-9]*\)$/\1/p' "$config")"
newpipe_name="$(sed -n 's/^const val NEWPIPE_VERSION_NAME = "\(.*\)"$/\1/p' "$config")"
[ -n "$newpipe_code" ] && [ -n "$newpipe_name" ]
# revisions below 10 are for builds made by hand
code=$((newpipe_code * 100 + 10))
if [ "$code" -le "$previous" ]; then
    code=$((previous + 1))
fi
suffix="-r$((code - newpipe_code * 100))"

build() {
    sh ./gradlew --console=plain -DskipFormatKtlint -DversionCodeOverride="$code" \
        -DversionNameSuffix="$suffix" :app:testDebugUnitTest :app:assembleRelease
}

versions=gradle/libs.versions.toml
pinned="$(sed -n 's/^teamnewpipe-newpipe-extractor = "\(.*\)"$/\1/p' "$versions")"
used="$pinned"
newest="$(printf '%s\n' "$pinned" "$extractor" | sort -V | tail -n 1)"
if [[ "$pinned" =~ ^v[0-9.]+$ ]] && [ "$newest" != "$pinned" ]; then
    # YouTube fixes arrive in the extractor first, often weeks before NewPipe includes them
    sed -i "s/^teamnewpipe-newpipe-extractor = .*/teamnewpipe-newpipe-extractor = \"$extractor\"/" "$versions"
    if build; then
        used="$extractor"
    else
        echo "::warning::NewPipe $newpipe does not work with extractor $extractor, using $pinned"
        sed -i "s/^teamnewpipe-newpipe-extractor = .*/teamnewpipe-newpipe-extractor = \"$pinned\"/" "$versions"
        build
    fi
else
    build
fi

cp app/build/outputs/apk/release/app-release-unsigned.apk "$here/out/claudetube-unsigned.apk"
cat > "$here/out/info.env" <<INFO
CODE=$code
NAME=$newpipe_name$suffix
EXTRACTOR=$used
INFO
cat "$here/out/info.env"
