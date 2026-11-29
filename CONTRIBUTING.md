# Contributing to RoBustack-DL

## Funding
This project is part of the CodeBush Collective. Funds support cybersecurity awareness and Repair Cafés NI.
Please support us via our [Open Collective](https://opencollective.com/codebush-collective), hosted by The Social Change Nest.

## Succession Policy
**Bus Factor**: If the primary maintainer is inactive for **180 days**, ownership transfers to the **Designated Successor** (Placeholder) or will be decided by a community vote by the CodeBush Collective.

---

## How to Contribute

### Reporting bugs and requesting features
Use [GitHub Issues](https://github.com/code-bush/robustack-dl/issues/new/choose) and pick the
bug report or feature request template. Search the
[existing issues](https://github.com/code-bush/robustack-dl/issues?q=is%3Aissue) first; open and
closed reports stay publicly searchable there.

Do **not** open a public issue for a security vulnerability. Follow [SECURITY.md](SECURITY.md).

### Submitting a change
1. Fork the repository and create a branch from `main`.
2. Make the change, with tests (see [Testing Policy](#testing-policy)).
3. Run the format, lint and test commands listed under [Local Development Setup](#local-development-setup).
4. Open a pull request against `main` and fill in the pull request template.
5. The CI jobs (build, security, compliance) must pass before a maintainer merges.

Commit messages follow Conventional Commits (see [Commit Message Format](#commit-message-format)).

### Testing Policy
- New functionality **must** come with automated tests in the same pull request.
- A bug fix **should** add a regression test that fails without the fix.
- `cargo test` must pass in CI before a pull request is merged.

Unit tests live next to the code in `src/`; end-to-end and non-functional tests live in `tests/`.

---

## Architecture

RoBustack-DL follows **clean architecture** with strict unidirectional dependencies:

```
┌─────────────────────────────────────────────────────┐
│                  Presentation Layer                  │
│  cli/mod.rs — Clap argument parsing, no logic       │
└──────────────────────────┬──────────────────────────┘
                           │ Cli → AppConfig
┌──────────────────────────▼──────────────────────────┐
│                  Application Layer                   │
│  main.rs — Thin composition root (parse → wire)     │
│  config/mod.rs — Typed AppConfig (single source)    │
│  handlers/download.rs — Download pipeline           │
│  handlers/audit.rs — Integrity verification         │
└──────────────────────────┬──────────────────────────┘
                           │ &AppConfig + &dyn HttpClient
┌──────────────────────────▼──────────────────────────┐
│                    Domain Layer                      │
│  integrity/mod.rs — Manifest, SHA-256, idempotency  │
│  processor/mod.rs — Pure transforms (no I/O)        │
└──────────────────────────┬──────────────────────────┘
                           │ trait HttpClient
┌──────────────────────────▼──────────────────────────┐
│                 Infrastructure Layer                 │
│  client/mod.rs — HttpClient trait + ReqwestClient   │
└─────────────────────────────────────────────────────┘
```

### Key rules
- **No upward dependencies**: domain never imports from handlers; handlers never import from CLI.
- **Handlers receive `&AppConfig` + `&dyn HttpClient`**, never raw `Cli` types.
- **`main.rs` is a composition root only** — zero business logic.
- **Processor functions are pure** — no I/O, referentially transparent.
- **All downloads are idempotent** — SHA-256 manifest prevents redundant writes.

---

## Local Development Setup

### Prerequisites
| Tool | Purpose | Install |
|------|---------|---------
| Rust 1.88+ | Compiler | `rustup update stable` |
| `pre-commit` | Git hook manager | `pip install pre-commit` |
| `gitleaks` | Secret scanning | `brew install gitleaks` or [GitHub releases](https://github.com/gitleaks/gitleaks/releases) |
| `cargo-deny` | License/advisory audit | `cargo install cargo-deny` |
| GPG key | Commit signing | `gpg --full-generate-key` |

### Initialize the Defensive Layer
```bash
# Clone and enter the repo
git clone https://github.com/code-bush/robustack-dl.git
cd robustack-dl

# Install pre-commit hooks
pre-commit install

# Commit with your GitHub noreply address (Settings -> Emails); CI rejects other addresses
git config --local user.email <ID+USERNAME@users.noreply.github.com>

# Enable GPG signing
git config --local commit.gpgsign true
git config --local user.signingkey <YOUR-GPG-KEY-ID>
```

### Running Tests
```bash
# All tests (unit + integration + non-functional)
cargo test

# With verbose output
cargo test -- --nocapture

# Only a specific module's tests
cargo test config::tests
cargo test integrity::tests
cargo test handlers::download::tests
```

### Lint Checks
```bash
# Format
cargo fmt --check

# Clippy (pedantic — matches CI)
cargo clippy -- -D warnings -W clippy::pedantic
```

---

## Commit Message Format
Commits follow [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/):

```
<type>: <summary in the imperative, lower case, no trailing full stop>
```

| Type | Use for |
|------|---------|
| `feat` | New functionality |
| `fix` | Bug fix |
| `security` | Security-relevant change (hardening, dependency advisory fix, CI gate) |
| `docs` | Documentation only |
| `test` | Tests only |
| `ci` | CI workflow change |
| `chore` | Maintenance, dependency bumps, releases |
| `refactor` | Code change that neither fixes a bug nor adds a feature |

**Examples:**
```
feat: add rate limiter with 20% jitter
fix: correct SHA-256 manifest generation for large archives
security: pin actions to commit SHAs
```

Pull requests are squash-merged, so the pull request title becomes the commit subject on
`main` and should follow the same format.

---

## What the Hooks Enforce

| Hook | Stage | What It Checks |
|------|-------|---------------|
| `cargo-fmt` | `pre-commit` | Code formatting (`cargo fmt --check`) |
| `cargo-clippy` | `pre-commit` | Lints: pedantic, deny warnings (same command as CI) |
| `gitleaks` | `pre-commit` | High-entropy tokens, private keys |
| `cargo-deny` | `pre-commit` | Unauthorized licenses, vulnerable deps |
| `ai-provenance-header` | `pre-commit` | AI Provenance & HITL metadata block in `.rs` files under `src/` |
| `gpg-signing-check` | `pre-commit` | Warns if `commit.gpgsign` is not `true` |
| `commit-email-check` | `pre-commit` | Author and committer email is a GitHub noreply or `cod.ebu.sh` address |

---

## Coding Standards

We adhere to "Boring Rust" with clean architecture principles:

### Architecture
- **No business logic in `main.rs`** — it is a composition root only.
- **Handlers depend on traits, not concrete types** — use `&dyn HttpClient`, not `&ReqwestClient`.
- **`AppConfig` is the single source of truth** — handlers never access `Cli` directly.
- **Processor functions must be pure** — no I/O, no side effects.
- **All writes are idempotent** — SHA-256 manifest guards all file operations.

### Code Quality
- **No `unsafe`**.
- **No `unwrap()` or `expect()`** in production code. Use explicit error handling.
- **Explicit Error Handling**: Use `thiserror` for library code and `anyhow` for applications.
- **Type-Driven Design**: Leverage the type system to make invalid states unrepresentable.
- **Clippy is Mandatory**: All code must pass `cargo clippy -- -D warnings -W clippy::pedantic`.
- **Observability**: Use `tracing` for logging, NO `println!`.
- **Secrets**: No unmasked secrets in memory. Use `secrecy` crate.
- **AI Provenance**: Every `.rs` file must include the AI Provenance header (see `.github/file_header.txt`).

## Code Review Policy

The code-bush organisation currently operates as a single-maintainer project. Pull requests
are required by branch protection rulesets but approving reviews are not enforced
(`required_approving_review_count: 0`).

**Accepted risk**: changes can merge without independent review. This is a deliberate
trade-off for development velocity in a sole-maintainer context. Mitigations in place:

- CI gates (build, security scan, compliance) must pass before merge.
- Branch protection prevents direct pushes and force-pushes to `main`.
- Signed commits are required on `main` (organisation ruleset).
- Tag safety ruleset prevents tag creation, update and deletion. The maintainer lifts it
  only for the moment a signed release tag is pushed.
- CI rejects any pull request containing a commit whose author or committer email is not a
  GitHub noreply or `cod.ebu.sh` address (`compliance` job, `scripts/check_commit_emails.sh`).
- Publishing to crates.io happens only from CI, through Trusted Publishing with no stored
  API token. The `crates-io` environment requires an explicit approval for each publish,
  accepts release tags (`v*.*.*`) only, and cannot be bypassed by administrators.
- Release binaries carry signed build provenance (see "Verify provenance" in the README).
- Dependabot alerts enabled for dependency vulnerabilities.

When a second contributor joins, update the rulesets to require at least one approving
review (`required_approving_review_count: 1`) and add them as a second reviewer on the
`crates-io` environment, so a release does not depend on one person.
