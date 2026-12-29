#!/usr/bin/env bash
# Store a read-only R2 token for the specos-update bucket as this repository's
# Actions secrets. The cask updater and CI read the feeds and ZIPs through the R2
# API because updates.specos.design challenges CI runners.
set -euo pipefail

repository="Specos-Design/homebrew-tap"
bucket="specos-update"
probe_key="crate/appcast.xml"

for command_name in gh security curl; do
  if ! command -v "$command_name" >/dev/null 2>&1; then
    echo "$command_name is required." >&2
    exit 1
  fi
done

gh auth status >/dev/null

# The account ID is the one the Sparkle setup already saved; it is not a secret key.
account_id="$(security find-generic-password -s "Specos Sparkle R2" -a account-id -w 2>/dev/null || true)"
if [[ ! "$account_id" =~ ^[0-9a-f]{32}$ ]]; then
  read -r -p "R2 account ID: " account_id
fi
if [[ ! "$account_id" =~ ^[0-9a-f]{32}$ ]]; then
  echo "The R2 account ID must be a 32-character Cloudflare account ID." >&2
  exit 1
fi

echo "Enter the read-only R2 token for the $bucket bucket."
read -r -p "Access key ID: " access_key_id
read -r -s -p "Secret access key: " secret_access_key
echo
if [[ ! "$access_key_id" =~ ^[A-Za-z0-9]+$ || ! "$secret_access_key" =~ ^[A-Za-z0-9]+$ ]]; then
  echo "The access key ID and secret access key must be the alphanumeric values shown when the token was created." >&2
  exit 1
fi

# Check that the token can read the bucket before saving it.
status="$(
  printf 'user = "%s:%s"\n' "$access_key_id" "$secret_access_key" |
    curl --config - --silent --output /dev/null --write-out '%{http_code}' \
      --aws-sigv4 "aws:amz:auto:s3" \
      --header "x-amz-content-sha256: e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855" \
      "https://$account_id.r2.cloudflarestorage.com/$bucket/$probe_key"
)"
if [[ "$status" != "200" ]]; then
  echo "The token could not read $bucket/$probe_key (HTTP $status)." >&2
  exit 1
fi

printf '%s' "$account_id" | gh secret set R2_ACCOUNT_ID --repo "$repository"
printf '%s' "$access_key_id" | gh secret set R2_ACCESS_KEY_ID --repo "$repository"
printf '%s' "$secret_access_key" | gh secret set R2_SECRET_ACCESS_KEY --repo "$repository"

echo "Saved the read-only R2 token as Actions secrets on $repository."
