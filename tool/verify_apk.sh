#!/bin/bash
# 프로젝트 루트에서 실행. 기기 연결이나 설치 없이 최종 전달 파일만 검사한다.
set -eu
apk=${1:-build/app/outputs/flutter-apk/app-release.apk}
sdk=${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Library/Android/sdk}}
tools="$sdk/build-tools/${BUILD_TOOLS_VERSION:-36.0.0}"
if [ -z "${JAVA_HOME:-}" ] && [ -d "/Applications/Android Studio.app/Contents/jbr/Contents/Home" ]; then
  export JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home"
fi
meta=$("$tools/aapt2" dump badging "$apk")
echo "$meta" | grep -E '^(package:|minSdkVersion|targetSdkVersion|native-code|application-label:)'
minimum=$(echo "$meta" | awk -F"'" '/^minSdkVersion:|^sdkVersion:/{print $2}')
test "$minimum" -le 28
for abi in armeabi-v7a arm64-v8a x86_64; do
  for lib in libflutter.so libapp.so; do
    unzip -Z1 "$apk" "lib/$abi/$lib" >/dev/null
  done
done
for perm in VIBRATE POST_NOTIFICATIONS; do
  echo "$meta" | grep -F "uses-permission: name='android.permission.$perm'"
done
for api in 28 29 30 31 32; do
  "$tools/apksigner" verify --min-sdk-version "$api" --max-sdk-version "$api" "$apk"
  echo "API $api 서명 확인"
done
LC_ALL=C shasum -a 256 "$apk"
