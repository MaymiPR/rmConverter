#!/usr/bin/env bash
# Builds what a release publishes into dist/: rm-convert as static binaries for the tablets, aarch64 (Paper Pro
# family) and armv7 (reMarkable 1 and 2), both musl and each checked to be statically linked; xovi's start hook
# (rm-convert.sh) and the menu patch (rm-convert-3.29.qmd) as they are in tablet/convert; and SHA256SUMS of all of
# them. CI and the release workflow run it. Needs the two rustup targets and Ubuntu's cross compilers
# gcc-aarch64-linux-gnu and gcc-arm-linux-gnueabihf (for any C code a dependency builds, and as the linker); it
# installs nothing.
set -euo pipefail
cd "$(dirname "$0")/.."
name=rm-convert
version=$(sed -n 's/^version = "\(.*\)"$/\1/p' tablet/convert/Cargo.toml | head -n1)
rm -rf dist
mkdir -p dist
build() { # rust target, gcc prefix, file suffix
    local target="$1" gcc="$2-gcc" suffix="$3" var
    var=$(echo "$target" | tr 'a-z-' 'A-Z_')
    # Ubuntu's cross compilers fortify by default against glibc, which a musl binary does not have
    env "CC_${target//-/_}=$gcc" "CFLAGS_${target//-/_}=-U_FORTIFY_SOURCE" "CARGO_TARGET_${var}_LINKER=$gcc" \
        cargo build --locked --release -p "$name" --target "$target"
    local out="dist/$name-$version-$suffix"
    cp "target/$target/release/$name" "$out"
    local kind
    kind=$(file -b "$out")
    echo "$out: $kind"
    case "$kind" in
        *"statically linked"* | *"static-pie linked"*) ;;
        *) echo "FAIL: $out is not statically linked"; exit 1 ;;
    esac
}
build aarch64-unknown-linux-musl aarch64-linux-gnu aarch64
build armv7-unknown-linux-musleabihf arm-linux-gnueabihf armv7
cp tablet/convert/rm-convert.sh tablet/convert/rm-convert-3.29.qmd dist/
(cd dist && sha256sum -- * > SHA256SUMS && cat SHA256SUMS)
