#!/usr/bin/env bash
# Creates the Google Play upload key for Tap Counter.
# - Generates the keystore password inside 1Password (vault "TapCounter").
# - Creates android/upload-keystore.jks with that password.
# - Stores a backup of the keystore file in the same 1Password vault.
# The password is never printed or written to disk.
set -euo pipefail

VAULT="TapCounter"
ITEM="android-upload-key"
ALIAS="upload"
KEYSTORE="upload-keystore.jks"
KEYTOOL="${JAVA_HOME:-/Applications/Android Studio.app/Contents/jbr/Contents/Home}/bin/keytool"

cd "$(dirname "$0")/.."

if [[ -e "$KEYSTORE" ]]; then
  echo "error: android/$KEYSTORE already exists. Aborting to avoid overwriting it." >&2
  exit 1
fi
command -v op >/dev/null || { echo "error: 1Password CLI (op) is not installed." >&2; exit 1; }
[[ -x "$KEYTOOL" ]] || { echo "error: keytool not found at $KEYTOOL (set JAVA_HOME)." >&2; exit 1; }

if ! op vault get "$VAULT" >/dev/null 2>&1; then
  echo "Creating 1Password vault: $VAULT"
  op vault create "$VAULT" --description "Tap Counter app (App Store / Google Play) secrets" >/dev/null
fi

if op item get "$ITEM" --vault "$VAULT" >/dev/null 2>&1; then
  echo "error: item '$ITEM' already exists in vault '$VAULT'. Aborting." >&2
  exit 1
fi

echo "Creating 1Password item: $VAULT/$ITEM (generated password)"
op item create --vault "$VAULT" --category password --title "$ITEM" \
  --generate-password='letters,digits,32' \
  "key alias[text]=$ALIAS" \
  "notesPlain=Google Play upload key for Tap Counter (io.github.rxk8.counter). Keystore file: upload-keystore.jks (stored as a document in this vault)." \
  >/dev/null

echo "Creating android/$KEYSTORE"
UPLOAD_STORE_PASSWORD="$(op read "op://$VAULT/$ITEM/password")"
export UPLOAD_STORE_PASSWORD
"$KEYTOOL" -genkeypair -noprompt \
  -keystore "$KEYSTORE" -storetype PKCS12 \
  -alias "$ALIAS" -keyalg RSA -keysize 2048 -validity 10000 \
  -dname "CN=Tap Counter, C=JP" \
  -storepass:env UPLOAD_STORE_PASSWORD -keypass:env UPLOAD_STORE_PASSWORD
unset UPLOAD_STORE_PASSWORD

echo "Backing up the keystore file to 1Password"
op document create "$KEYSTORE" --vault "$VAULT" --title "$KEYSTORE" >/dev/null

echo "Done. Build a signed bundle with:"
echo "  op run --env-file=signing.env -- ./gradlew bundleRelease"
