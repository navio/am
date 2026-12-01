# Homebrew Release Guide

`navio/homebrew-tap` is the install source for `brew install navio/tap/am`.
`Formula/am.rb` in this repository is the matching formula copy used for review
and local testing. Keep both files identical.

## Release a version

1. Run the application checks:

   ```bash
   go test ./...
   go vet ./...
   ```

2. Update `cmd/root.go`, merge the release commit to `main`, then create and
   push its tag:

   ```bash
   git tag v1.2.2
   git push origin v1.2.2
   gh release create v1.2.2 --generate-notes
   ```

3. After GitHub serves the tag archive, update both checked-out formulae. The
   script downloads that exact archive and writes its SHA-256, so a placeholder
   checksum cannot be published:

   ```bash
   ./scripts/update-homebrew-formula.sh v1.2.2 \
     Formula/am.rb \
     ../homebrew-tap/Formula/am.rb
   ```

4. Test the formula from the app checkout:

   ```bash
   brew install --build-from-source ./Formula/am.rb
   brew test am
   ```

5. Commit and push the formula update in `navio/homebrew-tap`. Commit the
   matching formula update in this repository too.

## Rules

- Do not point a formula at a tag until the tag exists on GitHub.
- Do not hand-copy a checksum. Generate it with the update script.
- Keep `Formula/am.rb` and `homebrew-tap/Formula/am.rb` byte-for-byte equal.
- The formula builds from source. Its `fetch` phase downloads Go modules; its
  `install` phase intentionally has network access disabled.
