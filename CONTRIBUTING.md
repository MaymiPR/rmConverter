# Contributing

Thank you for helping. This repository follows MaymiPR's standard for repositories; this page says how to work here
and where it differs.

## Working on a change

1. Branch from an up-to-date `main`: `feat/`, `fix/`, `docs/`, `chore/` or `ci/` and a short name.
2. Run the local check: `scripts/check.sh`. It prints one `CHECK` line and exits 0 only when nothing failed.
3. Open a pull request. It merges as one squashed commit once Lint and CI pass; branches must be up to date with
   `main`.

Tests run on a computer without a tablet. A change to what the program or the patch does on the tablet is tried on a
tablet before a release.

## Who uses this code

- rmfakecloud-rs depends on the library `rmconvert` (`crates/convert`) by commit, and installs the release files on
  linked tablets, each pinned by its sha256. A change to the library's public items is named in the pull request; a
  change to a file on the tablet reaches users only through a release and a new pin in rmfakecloud-rs.
- Both crates pin [rmapi-rs](https://github.com/MaymiPR/rmapi-rs) by commit. rmfakecloud-rs pins it too, at the same
  commit, so Cargo builds one `rmapi`: move both pins together.
- The program's name, its unit and its paths on the tablet (`rm-convert`, `/home/root/rm-convert`, the hook and the
  patch names) stay as they are: tablets that run it now are updated in place. Renaming one is a migration of its own.

## Security fixes

A fix for a reported weakness follows the project's
[security fix flow](https://github.com/MaymiPR/rmfakecloud-rs/blob/main/CONTRIBUTING.md#security-fixes):
a draft advisory, neutral branch and pull request titles, the release, then the advisory. Never describe an unfixed
weakness in a public issue, pull request, commit message or CHANGELOG entry.

## Building for the tablet

`scripts/build.sh` builds `rm-convert` as static binaries (`aarch64-unknown-linux-musl`,
`armv7-unknown-linux-musleabihf`) into `dist/`, copies the hook and the patch there, and writes `SHA256SUMS`. The
bytes depend only on the commit: the script pins the toolchain, links with the rust-lld Rust ships and replaces the
build machine's paths. rmfakecloud-rs relies on that: it builds a pinned commit again and refuses the files unless
their sums match its pin, and CI here builds every change twice in two folders to prove it. Raising the pinned
toolchain changes the sums, so it is a pull request of its own. The pin is in the script, not in
`rust-toolchain.toml`, because rustup would install a toolchain that file names on every computer that runs any cargo
command in the checkout.

## Fuzzing

`scripts/fuzz.sh [seconds]` runs every target in `fuzz/fuzz_targets` in turn; it needs a nightly toolchain and
cargo-fuzz. A crash it finds is fixed with the input added to `fuzz/seeds/<target>`.

## Releases

A release is a pushed tag that is v and the version of both crates, for example `v1.2.3`. Before it, a pull request
sets that version in `crates/convert/Cargo.toml` and `tablet/convert/Cargo.toml` and renames `## [Unreleased]` in
CHANGELOG.md to `## [x.y.z] - YYYY-MM-DD`. The release workflow builds the files and publishes them with
`SHA256SUMS`. Only the maintainer pushes tags.

## Deviations from the standard

- The local check reports the tablet build as `build=ci` instead of incomplete when the pinned toolchain is missing,
  because the maintainer's computer builds the tablet binaries through CI only.
- The local check reports the dependency check as `deny=ci` when `cargo-deny` is not installed, and the fuzz run as
  `fuzz=ci` when cargo-fuzz or a nightly toolchain is missing, because the maintainer's computer gets no tools
  installed for the checks; CI builds them at fixed versions and runs them.
- CI also runs once a week, because an advisory can be published against a dependency without any change here, and
  the weekly run fuzzes each target for ten minutes instead of one.
