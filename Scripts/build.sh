#!/bin/bash
# PixMind 一键构建脚本（仅在 macOS 上运行）
# 用法: ./Scripts/build.sh [--test]
set -euo pipefail
cd "$(dirname "$0")/.."

if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "错误：未检测到 xcodebuild，本脚本必须在安装了 Xcode 的 macOS 上运行。"
  exit 1
fi

if ! command -v xcodegen >/dev/null 2>&1; then
  echo "未检测到 xcodegen，请先执行: brew install xcodegen"
  exit 1
fi

echo "==> 生成 Xcode 工程"
xcodegen generate

echo "==> 编译 (iOS Simulator)"
xcodebuild -project PixMind.xcodeproj \
  -scheme PixMind \
  -destination 'generic/platform=iOS Simulator' \
  -quiet \
  build

echo "==> 编译成功"

if [[ "${1:-}" == "--test" ]]; then
  echo "==> 运行单元测试"
  xcodebuild -project PixMind.xcodeproj \
    -scheme PixMind \
    -destination 'platform=iOS Simulator,name=iPhone 16' \
    -quiet \
    test
  echo "==> 测试通过"
fi
