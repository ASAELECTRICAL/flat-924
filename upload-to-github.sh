#!/bin/bash
# ── ASA Electrical — Flat 924 GitHub Upload Script ──────────────────────────
# Usage: bash upload-to-github.sh
# Requires: a GitHub Personal Access Token with repo write permissions
# Generate one at: https://github.com/settings/tokens → New token → repo scope

GITHUB_TOKEN="PASTE_YOUR_TOKEN_HERE"
REPO_OWNER="asaelectrical"
REPO_NAME="flat-924"
BRANCH="main"

upload_file() {
  local filepath="$1"
  local filename="$2"
  local message="$3"

  # Encode file to base64
  local content=$(base64 -i "$filepath")

  # Check if file already exists (to get its SHA for updates)
  local sha=$(curl -s \
    -H "Authorization: token $GITHUB_TOKEN" \
    -H "Accept: application/vnd.github.v3+json" \
    "https://api.github.com/repos/$REPO_OWNER/$REPO_NAME/contents/$filename" \
    | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('sha',''))" 2>/dev/null)

  if [ -n "$sha" ]; then
    echo "Updating $filename (SHA: ${sha:0:7}...)..."
    curl -s -X PUT \
      -H "Authorization: token $GITHUB_TOKEN" \
      -H "Accept: application/vnd.github.v3+json" \
      "https://api.github.com/repos/$REPO_OWNER/$REPO_NAME/contents/$filename" \
      -d "{\"message\":\"$message\",\"content\":\"$content\",\"sha\":\"$sha\",\"branch\":\"$BRANCH\"}" \
      | python3 -c "import sys,json; d=json.load(sys.stdin); print('✓ Updated:', d.get('content',{}).get('name','error'))"
  else
    echo "Creating $filename..."
    curl -s -X PUT \
      -H "Authorization: token $GITHUB_TOKEN" \
      -H "Accept: application/vnd.github.v3+json" \
      "https://api.github.com/repos/$REPO_OWNER/$REPO_NAME/contents/$filename" \
      -d "{\"message\":\"$message\",\"content\":\"$content\",\"branch\":\"$BRANCH\"}" \
      | python3 -c "import sys,json; d=json.load(sys.stdin); print('✓ Created:', d.get('content',{}).get('name','error'))"
  fi
}

echo "── Uploading Flat 924 portal to asaelectrical/flat-924 ──"
upload_file "flat-924-index.html" "index.html" "Update index.html - remove financials, add OG preview"
upload_file "flat-924-specs.html" "specs.html" "Update specs.html - add OG preview"
echo "── Done. Visit: https://asaelectrical.github.io/flat-924/ ──"
