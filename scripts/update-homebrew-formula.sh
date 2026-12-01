#!/usr/bin/env bash
# Update one or more checked-out Homebrew formulae after a release tag exists.
set -euo pipefail

usage() {
  cat >&2 <<'EOF'
Usage: scripts/update-homebrew-formula.sh vX.Y.Z [FORMULA_PATH ...]

The tag must already be available on GitHub. The script downloads GitHub's
release source archive, calculates its SHA-256, and updates the URL and SHA-256
in each formula. If no formula path is supplied, it updates Formula/am.rb.
EOF
  exit 64
}

[[ $# -ge 1 ]] || usage

tag="$1"
shift

if [[ ! "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+([-.][0-9A-Za-z.-]+)?$ ]]; then
  printf 'Expected a release tag such as v1.2.2; got: %s\n' "$tag" >&2
  exit 64
fi

if [[ $# -eq 0 ]]; then
  set -- Formula/am.rb
fi

archive_url="https://github.com/navio/am/archive/refs/tags/${tag}.tar.gz"
sha256="$(curl --fail --location --silent --show-error --retry 3 "$archive_url" | shasum -a 256 | awk '{print $1}')"

if [[ ! "$sha256" =~ ^[0-9a-f]{64}$ ]]; then
  printf 'Could not calculate a SHA-256 for %s\n' "$archive_url" >&2
  exit 1
fi

for formula in "$@"; do
  [[ -f "$formula" ]] || {
    printf 'Formula not found: %s\n' "$formula" >&2
    exit 66
  }

  ruby - "$formula" "$archive_url" "$sha256" <<'RUBY'
path, url, sha256 = ARGV
contents = File.read(path)
unless contents =~ /^\s*url .+$/ && contents =~ /^\s*sha256 .+$/
  abort "Could not find both url and sha256 lines in #{path}"
end
updated = contents.sub(/^\s*url .+$/, %(  url "#{url}"))
updated = updated.sub(/^\s*sha256 .+$/, %(  sha256 "#{sha256}"))
File.write(path, updated)
RUBY

  printf 'Updated %s for %s (%s)\n' "$formula" "$tag" "$sha256"
done
