#!/usr/bin/env bash
set -euo pipefail

[[ "$VERSION" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]
[[ "$GITHUB_REPOSITORY" == sphr2k/skills && "$GITHUB_REF" == refs/heads/main ]]
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

if [[ "$MODE" == build ]]; then
  source_revision=$GITHUB_SHA
  printf '%s' "$NOTES" | base64 --decode > "$work/notes"
  gh release create "$VERSION" --repo "$GITHUB_REPOSITORY" --target "$source_revision" --draft --title "$VERSION" --notes-file "$work/notes"
else
  [[ "$MODE" == recover && "$RELEASE_ID" =~ ^[0-9]+$ ]]
  source_revision=$(gh api "repos/$GITHUB_REPOSITORY/releases/$RELEASE_ID" --jq '.target_commitish')
fi
[[ "$source_revision" =~ ^[0-9a-f]{40}$ ]]
mkdir "$work/source"
git archive "$source_revision" plugins/sphr2k-skills/skills | tar -xf - -C "$work/source"

jq -n --arg version "$VERSION" --arg source "$source_revision" '{version:$version,sourceRevision:$source,artifacts:{}}' > "$work/release.json"
for path in "$work"/source/plugins/sphr2k-skills/skills/*; do
  [[ -d "$path" && -f "$path/SKILL.md" && ! -L "$path/SKILL.md" ]]
  name=${path##*/}
  [[ "$name" =~ ^[a-z0-9][a-z0-9-]*$ ]]
  repository="ghcr.io/sphr2k/skills/$name"
  # Registry errors other than a confirmed 404 must never turn into a tag overwrite.
  token=$(curl -fsS -u "$GITHUB_ACTOR:$GH_TOKEN" "https://ghcr.io/token?service=ghcr.io&scope=repository:sphr2k/skills/$name:pull" | jq -er .token)
  status=$(curl -sS -o "$work/manifest" -w '%{http_code}' -H "Authorization: Bearer $token" -H 'Accept: application/vnd.oci.image.manifest.v1+json' "https://ghcr.io/v2/sphr2k/skills/$name/manifests/$VERSION")
  case "$status" in
    200) digest=$(oras resolve "$repository:$VERSION") ;;
    404)
      (cd "$path" && oras push --artifact-type application/vnd.sphr2k.skill.v1 --annotation "org.opencontainers.image.source=https://github.com/$GITHUB_REPOSITORY" --annotation "org.opencontainers.image.revision=$source_revision" "$repository:$VERSION" SKILL.md:text/markdown)
      digest=$(oras resolve "$repository:$VERSION") ;;
    *) echo "Registry lookup failed for $name: HTTP $status" >&2; exit 1 ;;
  esac
  [[ "$digest" =~ ^sha256:[0-9a-f]{64}$ ]]
  mkdir "$work/$name"
  oras pull "$repository@$digest" -o "$work/$name"
  cmp "$path/SKILL.md" "$work/$name/SKILL.md"
  cosign sign --yes "$repository@$digest"
  cosign verify --certificate-identity "https://github.com/sphr2k/skills/.github/workflows/release.yml@refs/heads/main" --certificate-oidc-issuer https://token.actions.githubusercontent.com "$repository@$digest" > /dev/null
  jq --arg name "$name" --arg repo "$repository" --arg digest "$digest" '.artifacts[$name]={repository:$repo,digest:$digest}' "$work/release.json" > "$work/next.json"
  mv "$work/next.json" "$work/release.json"
done
gh release upload "$VERSION" "$work/release.json" --repo "$GITHUB_REPOSITORY" --clobber
gh release edit "$VERSION" --repo "$GITHUB_REPOSITORY" --draft=false
