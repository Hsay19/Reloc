#!/usr/bin/env bash
# 本机构建未签名 IPA（需要 Xcode + xcodegen）
#   ./build-ipa.sh            # 只打包
#   ./build-ipa.sh --sign "Apple Development: xxx (TEAMID)" TEAMID   # 顺便签名
set -euo pipefail
cd "$(dirname "$0")"

command -v xcodebuild >/dev/null || { echo "缺 Xcode：xcode-select --install 不够，需装完整 Xcode"; exit 1; }
command -v xcodegen  >/dev/null || brew install xcodegen

echo "==> 生成工程"
xcodegen generate

echo "==> 编译（Release / iphoneos / 不签名）"
xcodebuild build \
  -project Reloc.xcodeproj \
  -scheme Reloc \
  -configuration Release \
  -sdk iphoneos \
  -destination 'generic/platform=iOS' \
  -derivedDataPath build/DerivedData \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  CODE_SIGN_ENTITLEMENTS=""

APP=build/DerivedData/Build/Products/Release-iphoneos/Reloc.app
[ -d "$APP" ] || { echo "构建产物不存在：$APP"; exit 1; }

echo "==> 打包 IPA"
rm -rf build/Payload
mkdir -p build/Payload
cp -R "$APP" build/Payload/
(cd build && rm -f Reloc-unsigned.ipa && zip -qry Reloc-unsigned.ipa Payload)
echo "IPA: $(pwd)/build/Reloc-unsigned.ipa  ($(du -h build/Reloc-unsigned.ipa | cut -f1))"

if [ "${1:-}" = "--sign" ] && [ -d build/Payload ]; then
  ID="${2:?用法: --sign \"证书名\" TEAMID}"
  TEAM="${3:?用法: --sign \"证书名\" TEAMID}"
  echo "==> 签名"
  rm -rf build/Reloc.app
  cp -R "$APP" build/Reloc.app
  codesign -f -s "$ID" --entitlements /dev/null --timestamp=none build/Reloc.app
  rm -rf build/Payload && mkdir -p build/Payload && mv build/Reloc.app build/Payload/
  (cd build && rm -f Reloc-signed.ipa && zip -qry Reloc-signed.ipa Payload)
  echo "已签名 IPA: build/Reloc-signed.ipa（Team: $TEAM）"
fi
