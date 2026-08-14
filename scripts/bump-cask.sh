#!/usr/bin/env bash
#
# Sync a cask's version + sha256 to the latest GitHub release of its upstream repo.
#
#   bump-cask.sh <cask-file> <owner/repo> <asset-name>
#
# The asset name may contain $VERSION (the tag with any leading "v" stripped) or
# $TAG, e.g. 'Foo-$VERSION.dmg'. Exits 0 with no changes when already current.
# Writes "changed=true|false" and "version=<v>" to $GITHUB_OUTPUT when set.
#
# Every edit is verified by reading the file back — an unverified in-place edit
# that silently no-ops is the failure mode this whole script exists to avoid.

set -euo pipefail

cask="${1:?usage: bump-cask.sh <cask-file> <owner/repo> <asset-name>}"
repo="${2:?missing owner/repo}"
asset_tmpl="${3:?missing asset name}"

emit() {
  [[ -n "${GITHUB_OUTPUT:-}" ]] && echo "$1" >>"${GITHUB_OUTPUT}"
  return 0
}

[[ -f "${cask}" ]] || {
  echo "::error::no such cask file: ${cask}"
  exit 1
}

# releases/latest excludes drafts and pre-releases, which is exactly what a
# stable tap wants; an unauthenticated call is fine but CI passes a token to
# stay clear of the 60/hr anonymous rate limit.
api=(curl -fsSL -H "Accept: application/vnd.github+json")
[[ -n "${GITHUB_TOKEN:-}" ]] && api+=(-H "Authorization: Bearer ${GITHUB_TOKEN}")

tag="$("${api[@]}" "https://api.github.com/repos/${repo}/releases/latest" |
  sed -n 's/.*"tag_name" *: *"\([^"]*\)".*/\1/p' | head -1)"
[[ -n "${tag}" ]] || {
  echo "::error::could not read latest release tag for ${repo}"
  exit 1
}

version="${tag#v}"
current="$(sed -n 's/^  version "\(.*\)"$/\1/p' "${cask}" | head -1)"
[[ -n "${current}" ]] || {
  echo "::error::no 'version \"…\"' line found in ${cask}"
  exit 1
}

echo "latest upstream tag: ${tag} (version ${version}) — cask currently at ${current}"
if [[ "${version}" = "${current}" ]]
then
  emit "changed=false"
  emit "version=${current}"
  echo "already up to date"
  exit 0
fi

asset="${asset_tmpl//\$VERSION/${version}}"
asset="${asset//\$TAG/${tag}}"
url="https://github.com/${repo}/releases/download/${tag}/${asset}"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
echo "downloading ${url}"
curl -fsSL -o "${tmp}/asset" "${url}" ||
  {
    echo "::error::release ${tag} has no asset named ${asset}"
    exit 1
  }

if command -v sha256sum >/dev/null
then
  sha="$(sha256sum "${tmp}/asset" | cut -d' ' -f1)"
else
  sha="$(shasum -a 256 "${tmp}/asset" | cut -d' ' -f1)"
fi
[[ "${#sha}" -eq 64 ]] || {
  echo "::error::bad sha256: ${sha}"
  exit 1
}

perl -0pi -e "s/^  version \".*\"\$/  version \"${version}\"/m;
              s/^  sha256 \".*\"\$/  sha256 \"${sha}\"/m" "${cask}"

# Verify the edit actually landed rather than trusting the editor's exit status.
grep -qF "  version \"${version}\"" "${cask}" || {
  echo "::error::version edit did not land"
  exit 1
}
grep -qF "  sha256 \"${sha}\"" "${cask}" || {
  echo "::error::sha256 edit did not land"
  exit 1
}
ruby -c "${cask}" >/dev/null || {
  echo "::error::cask is no longer valid Ruby"
  exit 1
}

echo "bumped ${cask}: ${current} -> ${version} (${sha})"
emit "changed=true"
emit "version=${version}"
