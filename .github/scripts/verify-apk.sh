#!/usr/bin/env bash
# Verify a release APK and copy it into dist/.
#   verify-apk.sh <apk> <expected versionCode or ""> <name label or "">
# Checks the signer (fails on the debug certificate when signing secrets are set,
# and when no secrets are available outside pull requests), optionally checks the
# versionCode, writes a job-summary entry and copies the APK to
# dist/Unreal-<versionName>[-<label>].apk. Prints the versionName.
set -euo pipefail

APK="$1"
EXPECTED_CODE="${2:-}"
LABEL="${3:-}"

APKSIGNER=$(ls "$ANDROID_SDK_ROOT"/build-tools/*/apksigner | sort -V | tail -n 1)
AAPT2=$(ls "$ANDROID_SDK_ROOT"/build-tools/*/aapt2 | sort -V | tail -n 1)

"$APKSIGNER" verify --verbose --print-certs "$APK" > apksigner.txt
cat apksigner.txt >&2
DN=$(grep -m1 'certificate DN' apksigner.txt | sed 's/.*certificate DN: //')
SHA=$(grep -m1 'certificate SHA-256 digest' apksigner.txt | sed 's/.*digest: //')

if [ "${HAS_KEYSTORE:-false}" = "true" ] && echo "$DN" | grep -q 'CN=Android Debug'; then
  echo "::error title=APK signature::Signing secrets are set but $(basename "$APK") is signed with the debug certificate." >&2
  exit 1
fi
if [ "${HAS_KEYSTORE:-false}" != "true" ]; then
  if [ "${GITHUB_EVENT_NAME:-}" = "pull_request" ]; then
    echo "::warning title=APK signature::No signing secrets (fork PR); APK is signed with a throwaway debug certificate and will not install as an update." >&2
  else
    echo "::error title=APK signature::ANDROID_KEYSTORE_BASE64 is not available; refusing to publish an APK that cannot update existing installs." >&2
    exit 1
  fi
fi

"$AAPT2" dump badging "$APK" | head -n 1 > badging.txt
cat badging.txt >&2
VCODE=$(sed -n "s/.*versionCode='\([0-9]*\)'.*/\1/p" badging.txt)
VNAME=$(sed -n "s/.*versionName='\([^']*\)'.*/\1/p" badging.txt)
if [ -n "$EXPECTED_CODE" ] && [ "$VCODE" != "$EXPECTED_CODE" ]; then
  echo "::error title=versionCode::$(basename "$APK") has versionCode $VCODE, expected $EXPECTED_CODE." >&2
  exit 1
fi

NAME="Unreal-${VNAME//+/-}"
[ -n "$LABEL" ] && NAME="$NAME-$LABEL"
mkdir -p dist
cp "$APK" "dist/$NAME.apk"

{
  echo "### $NAME.apk"
  echo "- Version: $VNAME (versionCode $VCODE)"
  echo "- Signer: $DN"
  echo "- SHA-256: \`$SHA\`"
} >> "$GITHUB_STEP_SUMMARY"

echo "$VNAME"
