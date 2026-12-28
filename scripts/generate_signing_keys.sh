#!/usr/bin/env bash
# Make the signing keys the release workflow reads from GitHub secrets, and
# print the `gh secret set` commands that upload them.
#
# Everything goes into one private directory OUTSIDE the repository
# (default ~/.waffle-signing, mode 700). Back it up to a password manager:
# the Android upload key can be reset through Play support, but losing it
# stalls releases, and the Apple private key cannot be recovered at all.
#
#   scripts/generate_signing_keys.sh android        # upload keystore + passwords
#   scripts/generate_signing_keys.sh apple-csr      # private key + CSR for Apple
#   scripts/generate_signing_keys.sh apple-p12 ~/Downloads/distribution.cer
#   scripts/generate_signing_keys.sh secrets        # print the gh commands
#
# The Google Play service account key (JSON) comes from Google Cloud; save it
# as play-service-account.json in the same directory so `secrets` finds it.
#
# Set WAFFLE_SIGNING_DIR to use another directory. Nothing here talks to
# Apple, Google or GitHub; secrets are never printed, only file paths.
set -euo pipefail

DIR="${WAFFLE_SIGNING_DIR:-$HOME/.waffle-signing}"
BUNDLE_ID="com.luenwarneke.waffle"

die() { echo "error: $*" >&2; exit 1; }
password() { openssl rand -base64 33 | tr -d '/+=\n' | cut -c1-32; }
need_absent() { [ ! -e "$1" ] || die "$1 already exists; refusing to overwrite a key"; }

prepare_dir() {
  case "$DIR" in
    "$(git rev-parse --show-toplevel 2>/dev/null || echo /nonexistent)"*)
      die "$DIR is inside the repository; keep keys outside it" ;;
  esac
  mkdir -p "$DIR"
  chmod 700 "$DIR"
  umask 077
}

android() {
  prepare_dir
  local jks="$DIR/android-upload.jks"
  need_absent "$jks"
  command -v keytool >/dev/null || die "keytool not found (install a JDK, e.g. brew install openjdk@17)"
  local pw
  pw=$(password)
  # PKCS12 keystores use one password for the store and the key.
  printf '%s' "$pw" > "$DIR/android-keystore-password.txt"
  printf '%s' "upload" > "$DIR/android-key-alias.txt"
  keytool -genkeypair -v -storetype PKCS12 -keystore "$jks" \
    -alias upload -keyalg RSA -keysize 4096 -validity 10000 \
    -storepass:file "$DIR/android-keystore-password.txt" \
    -dname "CN=Waffle, O=Waffle" >/dev/null 2>&1
  echo "Android upload key: $jks (alias 'upload')"
  keytool -list -v -keystore "$jks" -storepass:file "$DIR/android-keystore-password.txt" \
    | grep -E 'SHA256:|Valid from' | sed 's/^/  /'
}

apple_csr() {
  prepare_dir
  local key="$DIR/apple-distribution.key" csr="$DIR/apple-distribution.csr"
  need_absent "$key"
  openssl genrsa -out "$key" 2048 2>/dev/null
  openssl req -new -key "$key" -out "$csr" -subj "/CN=Waffle Apple Distribution"
  cat <<EOF
Private key: $key
CSR:         $csr

Next, in the Apple Developer portal (developer.apple.com/account/resources):
  1. Certificates > + > "Apple Distribution", upload the CSR, download the .cer.
  2. Identifiers > + > App IDs > App, Bundle ID (explicit) $BUNDLE_ID.
  3. Profiles > + > "App Store Connect", app id $BUNDLE_ID, the certificate
     from step 1; download it as $DIR/waffle-appstore.mobileprovision.
  4. App Store Connect > Apps > + > New App for $BUNDLE_ID (the upload
     fails until this app record exists).
  5. App Store Connect > Users and Access > Integrations > App Store Connect
     API > + with the "App Manager" role; download AuthKey_<KEY ID>.p8 into
     $DIR and note the Issuer ID.
Then run: $0 apple-p12 <path to the downloaded .cer>
EOF
}

apple_p12() {
  local cer="${1:-}"
  [ -f "$cer" ] || die "give the path to the downloaded distribution .cer"
  prepare_dir
  local key="$DIR/apple-distribution.key" p12="$DIR/apple-distribution.p12"
  [ -f "$key" ] || die "$key not found; run '$0 apple-csr' first"
  need_absent "$p12"
  local pem="$DIR/apple-distribution.pem.new"
  openssl x509 -inform der -in "$cer" -out "$pem" 2>/dev/null || cp "$cer" "$pem"
  # The certificate must belong to this private key.
  if [ "$(openssl x509 -noout -pubkey -in "$pem" | openssl sha256)" != \
       "$(openssl pkey -pubout -in "$key" | openssl sha256)" ]; then
    rm -f "$pem"
    die "$cer was not issued for $key (did you upload a different CSR?)"
  fi
  mv "$pem" "$DIR/apple-distribution.pem"
  local pw
  pw=$(password)
  printf '%s' "$pw" > "$DIR/apple-p12-password.txt"
  # OpenSSL 3 defaults to AES-256 PKCS#12, which macOS `security import`
  # cannot read; -legacy keeps 3DES. LibreSSL has no -legacy and uses 3DES.
  local legacy=()
  openssl pkcs12 -help 2>&1 | grep -q -- '-legacy' && legacy=(-legacy)
  # ${legacy[@]+...}: an empty array is "unbound" under set -u in bash 3.2.
  openssl pkcs12 -export ${legacy[@]+"${legacy[@]}"} -inkey "$key" -in "$DIR/apple-distribution.pem" \
    -name "Waffle Apple Distribution" -out "$p12" \
    -passout file:"$DIR/apple-p12-password.txt"
  echo "Apple distribution identity: $p12"
  openssl x509 -noout -subject -enddate -in "$DIR/apple-distribution.pem" | sed 's/^/  /'
}

secrets() {
  [ -d "$DIR" ] || die "$DIR does not exist; generate the keys first"
  local profile p8 key_id missing=0
  profile=$(ls "$DIR"/*.mobileprovision 2>/dev/null | head -1 || true)
  p8=$(ls "$DIR"/AuthKey_*.p8 2>/dev/null | head -1 || true)
  key_id=$(basename "${p8:-AuthKey_KEYID.p8}" .p8); key_id=${key_id#AuthKey_}
  echo "# Run these from the repository root. Values come from files, so they"
  echo "# never appear on screen or in your shell history."
  echo
  if [ -f "$DIR/android-upload.jks" ]; then
    echo "base64 -i '$DIR/android-upload.jks' | gh secret set ANDROID_KEYSTORE_BASE64"
    echo "gh secret set ANDROID_KEYSTORE_PASSWORD < '$DIR/android-keystore-password.txt'"
    echo "gh secret set ANDROID_KEY_PASSWORD < '$DIR/android-keystore-password.txt'"
    echo "gh secret set ANDROID_KEY_ALIAS < '$DIR/android-key-alias.txt'"
  else
    echo "# Android: run '$0 android' first."; missing=1
  fi
  echo
  if [ -f "$DIR/apple-distribution.p12" ]; then
    echo "base64 -i '$DIR/apple-distribution.p12' | gh secret set APPLE_CERTIFICATE_P12_BASE64"
    echo "gh secret set APPLE_CERTIFICATE_PASSWORD < '$DIR/apple-p12-password.txt'"
  else
    echo "# Apple certificate: run '$0 apple-csr', then '$0 apple-p12 <file.cer>'."; missing=1
  fi
  if [ -n "$profile" ]; then
    echo "base64 -i '$profile' | gh secret set APPLE_PROVISIONING_PROFILE_BASE64"
    local team
    team=$(security cms -D -i "$profile" 2>/dev/null \
      | plutil -extract TeamIdentifier.0 raw -o - - 2>/dev/null || true)
    echo "gh secret set APPLE_TEAM_ID --body '${team:-YOUR10CHARTEAMID}'"
  else
    echo "# Apple profile: download the App Store profile into $DIR."; missing=1
    echo "gh secret set APPLE_TEAM_ID --body 'YOUR10CHARTEAMID'"
  fi
  if [ -n "$p8" ]; then
    echo "base64 -i '$p8' | gh secret set ASC_KEY_P8_BASE64"
    echo "gh secret set ASC_KEY_ID --body '$key_id'"
  else
    echo "# App Store Connect API key: download AuthKey_<KEY ID>.p8 into $DIR."; missing=1
  fi
  echo "gh secret set ASC_ISSUER_ID --body 'ISSUER-ID-FROM-APP-STORE-CONNECT'"
  echo
  if [ -f "$DIR/play-service-account.json" ]; then
    echo "gh secret set PLAY_SERVICE_ACCOUNT_JSON < '$DIR/play-service-account.json'"
  else
    echo "# Google Play: save the service account key as $DIR/play-service-account.json."; missing=1
  fi
  [ "$missing" = 0 ] || echo -e "\n# Some files are still missing; see the comments above."
}

case "${1:-}" in
  android) android ;;
  apple-csr) apple_csr ;;
  apple-p12) shift; apple_p12 "$@" ;;
  secrets) secrets ;;
  *) sed -n '2,19p' "$0" | sed 's/^# \{0,1\}//'; exit 1 ;;
esac
