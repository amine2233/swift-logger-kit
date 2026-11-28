#!/usr/bin/env bash
# Called by semantic-release (releaserc.yml): bumpversion.sh <last version> <next version> <release type>
set -euo pipefail

function log_info() {
  >&2 echo -e "[\\e[1;94mINFO\\e[0m] $*"
}

function log_error() {
  >&2 echo -e "[\\e[1;91mERROR\\e[0m] $*"
}

if [[ "$#" -lt 3 ]]; then
  log_error "Missing arguments"
  log_error "Usage: $0 <current version> <next version> <release type>"
  exit 1
fi

curVer=$1
nextVer=$2
relType=$3
semver='[0-9]+\.[0-9]+\.[0-9]+'

log_info "Bump version from \\e[33;1m${curVer:-none}\\e[0m to \\e[33;1m${nextVer}\\e[0m (release type: $relType)..."

# Rewrites any version, not only the last one, so a README that drifted is corrected too.
sed -E -i.bak "s/(from: *\")${semver}(\")/\\1${nextVer}\\2/" README.md
rm -f README.md.bak

for manifest in .claude-plugin/*.json; do
  sed -E -i.bak "s/(\"version\": *\")${semver}(\")/\\1${nextVer}\\2/" "$manifest"
  rm -f "$manifest.bak"
done
