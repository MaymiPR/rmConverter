#!/usr/bin/env bash
# Builds what a release publishes, and what rmfakecloud-rs builds again at a pinned commit, into dist/:
#   rm-convert-aarch64     the program for the Paper Pro family, static, musl
#   rm-convert-armv7       the program for reMarkable 1 and 2, static, musl
#   rm-convert.sh          xovi's start hook, as it is in tablet/convert
#   rm-convert-3.29.qmd    the menu patch, as it is in tablet/convert
#   SHA256SUMS             of the four
# The bytes depend only on the commit and on the build machine being x86_64 (amd64): the toolchain is the one pinned
# below, the linker is the rust-lld Rust ships (.cargo/config.toml), and the paths of this checkout and of Cargo's
# home are replaced by fixed ones. Cargo puts the build machine's target triple into the hash of every build script
# unit, and from there into the metadata of each crate with a build script and of the crates above it, so an arm64
# machine builds other bytes (seen in 20 of 92 crates); stable Cargo has no way around it. RUSTFLAGS is
# set here and the caller's is ignored, since it would change the binaries. Needs rustup and the network: it installs
# the pinned toolchain and its two targets when they are missing, and nothing else.
#
# The pin lives here, not in rust-toolchain.toml: rustup reads that file for every command in the checkout and would
# install the toolchain on a computer that only lints and tests (the maintainer's gets nothing installed). Raising it
# changes the binaries' sums, so it is a pull request of its own.
set -euo pipefail
cd "$(dirname "$0")/.."
export RUSTUP_TOOLCHAIN=1.100.1
rustup toolchain install "$RUSTUP_TOOLCHAIN" --profile minimal \
    --target aarch64-unknown-linux-musl --target armv7-unknown-linux-musleabihf
here=$(pwd -P)
home=$(cd "${CARGO_HOME:-$HOME/.cargo}" && pwd -P)
export RUSTFLAGS="-D warnings --remap-path-prefix=$here=/build/rmConverter --remap-path-prefix=$home=/cargo"
export CARGO_TERM_COLOR=never SOURCE_DATE_EPOCH=0
rm -rf dist
mkdir -p dist
for pair in aarch64-unknown-linux-musl:aarch64 armv7-unknown-linux-musleabihf:armv7; do
    target=${pair%%:*}
    out=dist/rm-convert-${pair#*:}
    cargo build --locked --release -p rm-convert --target "$target"
    cp "target/$target/release/rm-convert" "$out"
    # a static program starts with no loader: its ELF header names no interpreter
    if command -v readelf >/dev/null 2>&1; then
        headers=$(readelf -l "$out")
        if grep -q INTERP <<< "$headers"; then echo "FAIL: $out asks for a dynamic loader"; exit 1; fi
    fi
done
cp tablet/convert/rm-convert.sh tablet/convert/rm-convert-3.29.qmd dist/
(cd dist && sha256sum -- rm-convert-aarch64 rm-convert-armv7 rm-convert.sh rm-convert-3.29.qmd > SHA256SUMS && cat SHA256SUMS)
