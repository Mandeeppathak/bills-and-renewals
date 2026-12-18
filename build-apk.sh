#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}}"
tools="${KEEP_BUILD_TOOLS:-$sdk/build-tools/35.0.0}"
android="${KEEP_ANDROID_JAR:-$sdk/platforms/android-35/android.jar}"
if [[ ! -r "$android" || ! -x "$tools/aapt2" ]]; then
    echo "Install Android platform 35 and build tools 35.0.0, or set KEEP_ANDROID_JAR and KEEP_BUILD_TOOLS." >&2; exit 1
fi
if command -v javac >/dev/null; then compiler=(javac); else compiler=(java -m jdk.compiler/com.sun.tools.javac.Main); fi
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work"/{classes,generated,dex,native} dist
unzip -pq app/libs/tesseract4android-4.9.0.aar classes.jar > "$work/tess.jar"
unzip -q app/libs/tesseract4android-4.9.0.aar "jni/*" -d "$work/native"
mv "$work/native/jni" "$work/native/lib"
"$tools/aapt2" compile --dir app/src/main/res -o "$work/res.zip"
"$tools/aapt2" link -I "$android" --manifest app/src/main/AndroidManifest.xml --java "$work/generated" \
   --rename-manifest-package com.keepsure.local --min-sdk-version 26 --target-sdk-version 35 \
   -A app/src/main/assets --version-code 11 --version-name 0.11.0 -o "$work/unsigned.apk" "$work/res.zip"
mapfile -t sources < <(find app/src/main/java "$work/generated" -name '*.java' -type f)
"${compiler[@]}" -source 17 -target 17 -Xlint:-options -classpath "$android:$work/tess.jar" -d "$work/classes" "${sources[@]}"
mapfile -t classes < <(find "$work/classes" -name '*.class')
"$tools/d8" --debug --min-api 26 --lib "$android" --output "$work/dex" "${classes[@]}" "$work/tess.jar"
(cd "$work/dex" && zip -q -j "$work/unsigned.apk" *.dex)
(cd "$work/native" && zip -q -9 -r "$work/unsigned.apk" lib)
"$tools/zipalign" -f -P 16 4 "$work/unsigned.apk" "$work/aligned.apk"
keystore="${KEEPSURE_DEBUG_KEYSTORE:-$PWD/.signing/keepsure-debug.p12}"
mkdir -p "$(dirname "$keystore")"
if [[ ! -f "$keystore" ]]; then
   keytool -genkeypair -keystore "$keystore" -storetype PKCS12 -storepass android -keypass android \
       -alias keepsure-debug -dname "CN=KeepSure Prototype" -keyalg RSA -keysize 2048 -validity 3650 >/dev/null
fi
"$tools/apksigner" sign --ks "$keystore" --ks-key-alias keepsure-debug --ks-pass pass:android \
    --key-pass pass:android --out dist/Bills-and-Renewals-v0.11.apk "$work/aligned.apk"
"$tools/apksigner" verify --verbose dist/Bills-and-Renewals-v0.11.apk
"$tools/zipalign" -c -P 16 4 dist/Bills-and-Renewals-v0.11.apk
"$tools/aapt2" dump permissions dist/Bills-and-Renewals-v0.11.apk | tee "$work/permissions.txt"
if grep -q 'android.permission.INTERNET' "$work/permissions.txt"; then echo "Unexpected internet permission." >&2; exit 1; fi
