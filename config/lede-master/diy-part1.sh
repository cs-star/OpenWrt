#!/bin/bash
# feeds 更新前：拉取 Argon，清理其它主题
set -eu

log() { printf '[diy-part1] %s\n' "$*"; }
die() { printf '[diy-part1] ERROR: %s\n' "$*" >&2; exit 1; }

[ -f "include/toplevel.mk" ] || die "请在 OpenWrt 源码根目录执行此脚本。"

# 1. 拉取 / 更新 Argon（唯一主题）
ARGON_DIR="package/luci-theme-argon"
if [ ! -d "$ARGON_DIR/.git" ]; then
  rm -rf "$ARGON_DIR"
  log "克隆 luci-theme-argon ..."
  git clone --depth=1 https://github.com/jerrykuku/luci-theme-argon.git "$ARGON_DIR"
else
  log "更新 luci-theme-argon ..."
  git -C "$ARGON_DIR" pull --ff-only --depth=1 2>/dev/null || log "Argon 更新跳过"
fi

ARGON_CFG="package/luci-app-argon-config"
if [ ! -d "$ARGON_CFG/.git" ]; then
  rm -rf "$ARGON_CFG"
  if git clone --depth=1 https://github.com/jerrykuku/luci-app-argon-config.git "$ARGON_CFG" 2>/dev/null; then
    log "已添加 luci-app-argon-config"
  else
    rm -rf "$ARGON_CFG"
  fi
else
  git -C "$ARGON_CFG" pull --ff-only --depth=1 2>/dev/null || true
fi

# 2. 清理 package 内其它主题
for t in luci-theme-bootstrap luci-theme-design luci-theme-material \
         luci-theme-openwrt luci-theme-openwrt-2020 luci-theme-netgear \
         luci-theme-pink luci-theme-purple; do
  find package -type d -name "$t" 2>/dev/null | while read -r d; do
    [ -n "$d" ] && rm -rf "$d" && log "已删除: $d"
  done
done

log "diy-part1 完成（仅保留 Argon）"
