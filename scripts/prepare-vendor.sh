#!/bin/sh
# 从 Navidrome 官方 Release 拉取对应架构的静态 Linux 二进制，放入核心包 assets 目录。
# 用法: bash scripts/prepare-vendor.sh <x86_64|aarch64_generic|arm_cortex-a15_neon-vfpv4|riscv64_generic>
set -eu

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ARCH="${1:?usage: prepare-vendor.sh <x86_64|aarch64_generic|arm_cortex-a15_neon-vfpv4|riscv64_generic>}"
VERSION="${NAVIDROME_VERSION:-0.65.0}"

case "$ARCH" in
  x86_64)                    GOARCH=amd64 ;;
  aarch64_generic)           GOARCH=arm64 ;;
  arm_cortex-a15_neon-vfpv4) GOARCH=armv7 ;;
  riscv64_generic)           GOARCH=riscv64 ;;
  *) echo "unsupported arch: $ARCH" >&2; exit 1 ;;
esac

URL="https://github.com/navidrome/navidrome/releases/download/v${VERSION}/navidrome_${VERSION}_linux_${GOARCH}.tar.gz"
DEST="$REPO_ROOT/navidrome/files/assets/$ARCH"
mkdir -p "$DEST"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT INT TERM

echo ">> downloading $URL"
curl -fsSL "$URL" -o "$TMP/navidrome.tar.gz"
tar -xzf "$TMP/navidrome.tar.gz" -C "$TMP"
install -m 0755 "$TMP/navidrome" "$DEST/navidrome"

echo ">> staged $DEST/navidrome"
"$DEST/navidrome" --version 2>/dev/null || true
