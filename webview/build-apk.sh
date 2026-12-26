#!/bin/bash
# Build NeonHeroesSaga.apk (WebView shell around ../www/index.html).
# Requires: JDK (javac/keytool) + Android SDK platform 35 + build-tools 35.
# SDK location: $ANDROID_SDK_ROOT or /tmp/android-sdk. Signing key: ./neon.keystore
# (create once with keytool; keep the SAME key for all updates or Android refuses upgrades).
set -e
cd "$(dirname "$0")"
SDK="${ANDROID_SDK_ROOT:-/tmp/android-sdk}"
BT="$SDK/build-tools/35.0.0"; AJ="$SDK/platforms/android-35/android.jar"
KS="${KS:-./neon.keystore}"; KS_PASS="${KS_PASS:-neonhero}"
mkdir -p res/drawable assets/www src/com/neonheroes/saga classes dex-out
cp ../www/index.html assets/www/index.html
cp ../assets/icon-512.png res/drawable/icon.png
javac --release 8 -cp "$AJ" -d classes src/com/neonheroes/saga/MainActivity.java
"$BT/d8" --lib "$AJ" --output dex-out classes/com/neonheroes/saga/MainActivity.class
"$BT/aapt2" compile --dir res -o compiled.zip
"$BT/aapt2" link -o app-unsigned.apk -I "$AJ" --manifest AndroidManifest.xml --min-sdk-version 21 --target-sdk-version 35 -A assets compiled.zip
cp dex-out/classes.dex . && zip -q app-unsigned.apk classes.dex
"$BT/zipalign" -f 4 app-unsigned.apk app-aligned.apk
if [ ! -f "$KS" ]; then
  keytool -genkeypair -keystore "$KS" -alias neon -keyalg RSA -keysize 2048 -validity 10000 -storepass "$KS_PASS" -keypass "$KS_PASS" -dname "CN=Ahmed Kamal ElGendy, O=Neon Heroes Saga, C=EG"
fi
"$BT/apksigner" sign --ks "$KS" --ks-pass pass:$KS_PASS --key-pass pass:$KS_PASS --out NeonHeroesSaga.apk app-aligned.apk
"$BT/apksigner" verify NeonHeroesSaga.apk
echo "OK: $(ls -lh NeonHeroesSaga.apk)"
