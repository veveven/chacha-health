#!/usr/bin/env bash
set -euo pipefail
: "${UPLOAD_STORE:?Set UPLOAD_STORE to the absolute path of your private upload keystore}"
: "${UPLOAD_ALIAS:?Set UPLOAD_ALIAS to your upload alias}"
input="${1:?Provide a verified unsigned AAB}"
output="${input%.aab}-signed.aab"
test -f "$input" && test ! -e "$output" || exit 1
jarsigner -keystore "$UPLOAD_STORE" -signedjar "$output" "$input" "$UPLOAD_ALIAS"
jarsigner -verify "$output"
keytool -printcert -jarfile "$output"
