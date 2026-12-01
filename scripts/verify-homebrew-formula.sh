#!/usr/bin/env bash
# Verify a released am Homebrew formula before it is published to the tap.
set -euo pipefail

usage() {
  cat >&2 <<'EOF'
Usage: scripts/verify-homebrew-formula.sh [FORMULA_PATH ...]

Validates the formula syntax, required Homebrew safeguards, release-tag URL, and
SHA-256 against GitHub's current source archive. With more than one formula
path, it also requires every copy to be byte-for-byte identical.

If no path is supplied, Formula/am.rb is checked.
EOF
  exit 64
}

fail() {
  printf 'error: %s\n' "$*" >&2
  exit 1
}

validate_formula() {
  local formula="$1"
  local url expected_sha256 actual_sha256
  local required

  [[ -f "$formula" ]] || fail "Formula not found: $formula"
  ruby -c "$formula" >/dev/null || fail "Invalid Ruby syntax: $formula"

  url="$(sed -n 's/^[[:space:]]*url "\([^"]*\)".*/\1/p' "$formula")"
  expected_sha256="$(sed -n 's/^[[:space:]]*sha256 "\([^"]*\)".*/\1/p' "$formula")"

  [[ -n "$url" ]] || fail "Missing URL in $formula"
  [[ "$url" =~ ^https://github\.com/navio/am/archive/refs/tags/v[0-9]+\.[0-9]+\.[0-9]+([-.][0-9A-Za-z.-]+)?\.tar\.gz$ ]] || \
    fail "Formula must reference a published navio/am release tag: $url"
  [[ "$expected_sha256" =~ ^[0-9a-f]{64}$ ]] || fail "Invalid SHA-256 in $formula"

  for required in \
    'deny_network_access!' \
    'def fetch' \
    'system "go", "mod", "download"' \
    'std_go_args(' \
    'github.com/navio/am/cmd.version=#{version}' \
    'assert_equal version.to_s' \
    'assert_match "Alias Manager"'; do
    grep -Fq "$required" "$formula" || fail "Missing required formula safeguard in $formula: $required"
  done

  actual_sha256="$(curl --fail --location --silent --show-error --retry 3 "$url" | shasum -a 256 | awk '{print $1}')"
  [[ "$actual_sha256" == "$expected_sha256" ]] || fail "$formula has checksum $expected_sha256, but GitHub serves $actual_sha256"

  printf 'OK: %s (%s)\n' "$formula" "$expected_sha256"
}

if [[ $# -eq 0 ]]; then
  set -- Formula/am.rb
fi

first_formula="$1"
validate_formula "$first_formula"
shift

for formula in "$@"; do
  validate_formula "$formula"
  cmp -s "$first_formula" "$formula" || fail "Formula copies differ: $first_formula and $formula"
done
