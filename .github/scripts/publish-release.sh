#!/usr/bin/env bash
# Creates the per-platform GitHub release, or refreshes it when the tag already
# exists (a rebuild of the same upstream version), and attaches everything in
# the dist directory: the archive and its SHA-256 file.
#
# usage: publish-release.sh <platform title> <extra notes> <dist directory>
# env:   RELEASE_TAG RV_VERSION BUILD_SHA RV_NONFREE_DECODERS RV_NONFREE_ENCODERS
#        GITHUB_REPOSITORY GH_TOKEN
set -euo pipefail

platform=$1
extra_notes=$2
dist=$3

title="OpenRV ${RV_VERSION} for ${platform}"
notes=$(cat <<NOTES
Community build of ASWF OpenRV for ${platform}.

- FFmpeg decoders upstream leaves out are enabled: ${RV_NONFREE_DECODERS//;/, }
- FFmpeg encoders upstream leaves out are enabled: ${RV_NONFREE_ENCODERS//;/, }
${extra_notes}
- Built automatically from commit ${BUILD_SHA}
- Archive and SHA-256 checksum are attached below
NOTES
)

if gh release view "$RELEASE_TAG" --repo "$GITHUB_REPOSITORY" >/dev/null 2>&1; then
  gh release upload "$RELEASE_TAG" "$dist"/* \
    --clobber \
    --repo "$GITHUB_REPOSITORY"
  gh release edit "$RELEASE_TAG" \
    --repo "$GITHUB_REPOSITORY" \
    --title "$title" \
    --notes "$notes"
else
  gh release create "$RELEASE_TAG" "$dist"/* \
    --repo "$GITHUB_REPOSITORY" \
    --target "$BUILD_SHA" \
    --title "$title" \
    --notes "$notes"
fi

asset_count=$(gh release view "$RELEASE_TAG" \
  --repo "$GITHUB_REPOSITORY" \
  --json assets \
  --jq '.assets | length')
test "$asset_count" -eq 2
