# Homebrew Release Maintenance

This guide prevents a release from breaking `brew install navio/tap/am`.

## Why this exists

On 2026-12-01, the `v1.2.1` formula declared a checksum that did not match
GitHub's tag archive, so Homebrew refused to install it. The updater and
verifier below are the regression controls added after that repair. Do not
remove their checksum verification or source-build safeguards without replacing
them with an equivalent automated check.

## What is published

- **Public install source:** `navio/homebrew-tap/Formula/am.rb`
- **Matching copy in this repository:** `Formula/am.rb`
- **Release version:** the newest GitHub tag, not necessarily the version in
  the current `main` checkout.

`main` may contain unreleased work. Do not point the formula at that work or
change its version until its tag exists on GitHub.

## Formula safeguards

Keep these parts of `Formula/am.rb` unless a Homebrew source-build test proves
that a replacement works:

- `deny_network_access!` and `fetch` keep Go dependency downloads out of the
  sandboxed install phase.
- `std_go_args` and `-X github.com/navio/am/cmd.version=#{version}` make
  `am --version` match Homebrew's formula version.
- The `test` block checks both the version and CLI help.

Never hand-copy a SHA-256. GitHub archive contents must match the formula's
checksum exactly.

## Release checklist

1. **Prepare the application release.** Update `cmd/root.go`, run the tests,
   and merge the release commit to `main`.

   ```bash
   go test ./...
   go vet ./...
   ```

2. **Create the tag and GitHub release.** The tag must be publicly available
   before the formula is changed.

   ```bash
   git tag vX.Y.Z
   git push origin vX.Y.Z
   gh release create vX.Y.Z --generate-notes
   ```

3. **Update both formula copies from the released archive.** Start with clean,
   current checkouts of `am` and `homebrew-tap`.

   ```bash
   git -C ../homebrew-tap switch main
   git -C ../homebrew-tap pull --ff-only

   ./scripts/update-homebrew-formula.sh vX.Y.Z \
     Formula/am.rb \
     ../homebrew-tap/Formula/am.rb
   ```

4. **Verify before publishing.** This checks Ruby syntax, Homebrew safeguards,
   both copies being identical, and the live archive checksum.

   ```bash
   ./scripts/verify-homebrew-formula.sh \
     Formula/am.rb \
     ../homebrew-tap/Formula/am.rb
   ```

5. **Commit, push, and smoke-test the public tap.** Commit the formula update
   in each repository, then run the commands below from any machine with
   Homebrew. Do not use `brew install ./Formula/am.rb`; current Homebrew
   expects a formula to come from a tap.

   ```bash
   brew update
   brew fetch --force --build-from-source navio/tap/am
   brew upgrade --build-from-source navio/tap/am
   brew test navio/tap/am
   am --version
   ```

## When verification fails

Stop before pushing the tap change.

- **Checksum mismatch:** rerun `update-homebrew-formula.sh` only after
  confirming the tag URL is correct and publicly available.
- **Formula copies differ:** regenerate both with the same command; do not fix
  one copy by hand.
- **Source-build failure:** keep the formula unchanged, fix the source or
  formula, then rerun the verification and smoke test.

For user-facing recovery steps, see [Homebrew installation troubleshooting](HOMEBREW_FIX.md).
