# Changelog

All notable changes to RoBuStack-DL are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

Security fixes are listed under a **Security** heading with their advisory identifiers.

## [Unreleased]

## [1.2.2] - 2026-11-28

No source code changes from 1.2.1. This is the first release published to crates.io by CI,
and it carries the 1.2.1 changes to crates.io, where 1.2.1 was not published.

### Changed
- Tagged releases are published to crates.io by CI through Trusted Publishing (no stored
  API token), in a `crates-io` environment that can require approval, instead of a manual
  `cargo publish`.

## [1.2.1] - 2026-11-28

Released on GitHub only. On crates.io these changes first appear in 1.2.2.

### Security
Dependency updates that fix advisories published after 1.2.0 was built. The 1.2.0
pre-built binary contains the affected versions; this release does not.

- `cookie` 0.18.2 to 0.18.3: RUSTSEC-2026-0594 (medium), private cookie nonces can repeat
  in processes that fork.
- `url` 2.5.8 to 2.5.9: RUSTSEC-2026-0592, stack overflow in `Url::origin()` on nested
  `blob:` URLs.
- `chrono` removed: RUSTSEC-2026-0543 flags it as unmaintained.

### Changed
- Manifest timestamps are generated with the `time` crate; the `chrono` dependency is
  removed (#68). The `downloaded_at` value in `manifest.json` now ends in `Z` where it
  previously ended in `+00:00`. Both are valid RFC 3339 for the same instant.
- Release binaries are built in a dedicated reusable workflow and carry a signed SLSA v1.0
  Build Level 3 provenance attestation in GitHub's attestation store. Releases no longer
  attach `robustack-dl.intoto.jsonl`; see "Verify provenance" in the README (#68).
- Every GitHub Action used in CI is pinned to a full commit SHA (#60, #68).
- Routine dependency updates, including `clap`, `clap_complete` and `regex` (#69).

### Fixed
- Snyk scans in CI were silently skipped; they now run when the Snyk token is configured (#68).
- A flaky integration test that shared `manifest.json` between parallel test processes (#65).

## [1.2.0] - 2026-11-04

Version-number-only release. Version 1.1.0 already existed on crates.io from an earlier
publish, so the changes listed under 1.1.0 below were published to crates.io as 1.2.0 (#59).

## [1.1.0] - 2026-11-04

### Security
Dependency updates that fix ten published advisories in the TLS, QUIC and random-number
crates pulled in through `reqwest` (#58):

- `quinn-proto`: CVE-2026-31812 / GHSA-6xvm-j4wr-6v98 (high), remote denial of service via panic.
- `quinn-proto`: GHSA-4w2j-m93h-cj5j (high), remote memory exhaustion.
- `rustls-webpki`: GHSA-82j2-j2ch-gfr8 (high), denial of service on a malformed CRL.
- `rustls-webpki`: GHSA-pwjx-qhcg-rvj4 (medium), CRLs not treated as authoritative.
- `rustls-webpki`: GHSA-965h-392x-2mh5 and GHSA-xgp8-3hg3-c2mh (low), name-constraint handling.
- `rustls`: GHSA-c8m5-c952-6cm4 (medium), TLS secrets exposed through `Debug` formatting.
- `rustls`: GHSA-h2v8-394m-p7vv and GHSA-w44r-93j7-qv28 (low).
- `rand`: GHSA-cq8v-f236-94qc (low), unsoundness with a custom logger.

### Changed
- Direct dependencies updated: `tokio` 1.52, `clap` 4.6, `sha2` 0.11, `html2text` 0.17, `tempfile` 3.27.
- CI actions updated (`upload-artifact`, `download-artifact`, `action-gh-release`), which
  restores the monthly fuzzing workflow.

### Added
- Unit tests for archive index generation, including HTML escaping of post titles.

## [1.0.0] - 2026-02-15

Initial public release.

### Added
- `list`: list the posts of a Substack publication.
- `download`: archive posts as HTML, Markdown or plain text, with optional image and
  attachment download, source-URL footers and an archive index page.
- `audit`: verify every archived file against its SHA-256 hash in `manifest.json`.
- `completions`: shell completion scripts for Bash, Zsh and Fish.
- Idempotent, content-addressed downloads tracked in a manifest.
- Rate limiting with jitter, proxy support, date filters and cookie-based authentication
  for paid content.

[Unreleased]: https://github.com/code-bush/robustack-dl/compare/v1.2.2...HEAD
[1.2.2]: https://github.com/code-bush/robustack-dl/compare/v1.2.1...v1.2.2
[1.2.1]: https://github.com/code-bush/robustack-dl/compare/v1.2.0...v1.2.1
[1.2.0]: https://github.com/code-bush/robustack-dl/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/code-bush/robustack-dl/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/code-bush/robustack-dl/releases/tag/v1.0.0
