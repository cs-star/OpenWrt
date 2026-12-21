#!/bin/bash
# feeds 前：Argon + 清其它主题
set -eu
log() { printf '[diy1] %s\n' "$*"; }
[ -f include/toplevel.mk ] || { echo "请在源码根目录执行" >&2; exit 1; }

# Argon
if [ ! -d package/luci-theme-argon/.git ]; then
  rm -rf package/luci-theme-argon
  git clone --depth=1 https://github.com/jerrykuku/luci-theme-argon.git package/luci-theme-argon
else
  git -C package/luci-theme-argon pull --ff-only --depth=1 2>/dev/null || true
fi
if [ ! -d package/luci-app-argon-config/.git ]; then
  rm -rf package/luci-app-argon-config
  git clone --depth=1 https://github.com/jerrykuku/luci-app-argon-config.git package/luci-app-argon-config 2>/dev/null || rm -rf package/luci-app-argon-config
else
  git -C package/luci-app-argon-config pull --ff-only --depth=1 2>/dev/null || true
fi

# 删其它主题
for t in luci-theme-bootstrap luci-theme-design luci-theme-material \
         luci-theme-openwrt luci-theme-openwrt-2020 luci-theme-netgear \
         luci-theme-pink luci-theme-purple; do
  find package -type d -name "$t" 2>/dev/null | while read -r d; do rm -rf "$d"; done
done
log "完成"
