# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses
[Semantic Versioning](https://semver.org/spec/v2.0.0.html). Tags are v and the version, for example `v1.2.3`.

## [Unreleased]

### Added

- rmConverter is a repository of its own. The library `rmconvert` and the program `rm-convert` come from
  rmfakecloud-rs with their history; the program, its unit and its paths on the tablet keep their names, so a tablet
  that runs the converter from rmfakecloud-rs is updated in place.
- Releases publish `rm-convert` for the Paper Pro family (`rm-convert-aarch64`) and reMarkable 1 and 2
  (`rm-convert-armv7`), xovi's start hook and the menu patch, with `SHA256SUMS` and a build provenance attestation.
- The build is reproducible: the same commit gives the same bytes on any x86_64 build machine, so rmfakecloud-rs
  can build a pinned commit itself and check it against its pin. An arm64 build machine gives other bytes.

### Changed

- The tablet's messages and the start hook's unit description name rmConverter, and rmObsidian is spelled as its
  repository is.
- The tablet's messages call the tablet's interface reMarkable UI.
