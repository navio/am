# Homebrew Installation Troubleshooting

## `Formula reports different checksum`

The formula's SHA-256 does not match the GitHub tag archive. Homebrew correctly
refuses to install it.

Maintainers must wait until the release tag exists, then regenerate the checksum
and update both formula copies:

```bash
./scripts/update-homebrew-formula.sh vX.Y.Z \
  Formula/am.rb \
  ../homebrew-tap/Formula/am.rb

./scripts/verify-homebrew-formula.sh \
  Formula/am.rb \
  ../homebrew-tap/Formula/am.rb
```

Users should update the tap after the corrected formula is pushed:

```bash
brew update
brew reinstall navio/tap/am
```

## The installed version is behind the repository

Homebrew installs the version named by the tap formula, not the most recent
commit on `main`. Create and publish a release tag first, then update the
formula with the script above.

## Build failures while fetching Go modules

The formula deliberately downloads Go modules in Homebrew's network-enabled
`fetch` phase and disables network access for `install`. If this fails, verify
that the release archive contains both `go.mod` and `go.sum`, then retry with:

```bash
brew fetch --force --build-from-source navio/tap/am
```
