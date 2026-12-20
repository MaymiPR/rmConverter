# CLAUDE.md: instructions for working in rmConverter

rmConverter converts documents on a reMarkable tablet itself, PDF to notebook and back, with no server. It is a
workspace: the library `crates/convert` (`rmconvert`, which rmfakecloud-rs also uses, pinned by commit) and the
program `tablet/convert` (`rm-convert`, with xovi's start hook and the menu patch). It came out of rmfakecloud-rs with
its history. Read [CONTRIBUTING.md](CONTRIBUTING.md) first.

## The check

```text
scripts/check.sh   secrets, markdown, yaml, workflows, shell, dependencies, clippy, tests; fuzz and the tablet build
                   where the tools exist, else CI
scripts/build.sh   rm-convert for aarch64 and armv7, the hook and the patch into dist/, with SHA256SUMS, reproducibly
                   with the toolchain it pins (CI runs it; on the maintainer's computer it would install that toolchain)
scripts/fuzz.sh    every fuzz target in turn (CI runs it)
```

Run it before every push. It prints one `CHECK` line and exits 0 only when no step failed and none is incomplete.

## Rules for a change

- Branch from `main` (`feat/`, `fix/`, `docs/`, `chore/`, `ci/`); merge through a pull request with squash
  auto-merge once Lint and CI pass.
- A change to what the converter does has a test; a crash a fuzz target found keeps its input in `fuzz/seeds`.
- Every public item of the library is used by rmfakecloud-rs: a breaking change to it is named in the pull request.
- The rmapi-rs pin is the same commit in both crates and in rmfakecloud-rs.
- rmfakecloud-rs pins this repository by commit and by the sha256 of each file `scripts/build.sh` makes, and builds
  it again in its image: a change to the build, the toolchain pin or `.cargo/config.toml` changes those sums.
- Never add `rust-toolchain.toml`: rustup would install its toolchain on the maintainer's computer.
- Nothing is installed on the maintainer's computer for the checks: CI builds the tablet binaries, runs cargo-deny
  and fuzzes.
- Before the maintainer tags a release, a pull request sets the version of both crates and renames `## [Unreleased]`
  in CHANGELOG.md; the release workflow takes the release notes from that section.
- Documents: present tense, no em or en dashes.

## Never

- Never write a host name, address, device id, account name or token of a real installation, or a user's document,
  into a tracked file, a commit message, an issue or a log excerpt. Examples use `example.com`.
- Never put a reMarkable font or template into the repository, a test fixture or CI.
- Never push a tag or change the repository's settings: releases and settings are the maintainer's.
- Never rename the program, its unit or a path on the tablet (`rm-convert`, `/home/root/rm-convert`,
  `rm-convert.sh`, `rm-convert-3.29.qmd`): tablets are updated in place, and a rename is a migration of its own.
- Never run anything on the owner's tablet or against his documents unless the lead session says so.
