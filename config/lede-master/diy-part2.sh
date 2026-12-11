#!/bin/bash
# feeds 安装后：默认 IP、根分区 1G、仅 Argon、时区
set -eu

log() { printf '[diy-part2] %s\n' "$*"; }
die() { printf '[diy-part2] ERROR: %s\n' "$*" >&2; exit 1; }

[ -f "include/toplevel.mk" ] || die "请在 OpenWrt 源码根目录执行此脚本。"

settings_file="package/lean/default-settings/files/zzz-default-settings"
cfg_gen="package/base-files/files/bin/config_generate"
DEFAULT_IP="192.168.100.253"
ROOTFS_PARTSIZE="1024"   # 1G

THEMES="bootstrap design material openwrt openwrt-2020 netgear pink purple"

# 1. 默认主题依赖统一指向 Argon
if [ -d "feeds/luci/collections" ]; then
  find feeds/luci/collections -type f -name 'Makefile' 2>/dev/null | while read -r mf; do
    [ -f "$mf" ] || continue
    if grep -qE 'luci-theme-(bootstrap|design|material)' "$mf"; then
      sed -i \
        -e 's/luci-theme-bootstrap/luci-theme-argon/g' \
        -e 's/luci-theme-design/luci-theme-argon/g' \
        -e 's/luci-theme-material/luci-theme-argon/g' "$mf"
      log "主题依赖 → Argon: $mf"
    fi
  done
fi

[ -f "include/target.mk" ] && sed -i \
  -e 's/luci-theme-bootstrap/luci-theme-argon/g' \
  -e 's/luci-theme-design/luci-theme-argon/g' include/target.mk 2>/dev/null || true

if [ -f "$settings_file" ]; then
  sed -i \
    -e 's/luci-theme-bootstrap/luci-theme-argon/g' \
    -e 's/luci-theme-design/luci-theme-argon/g' \
    -e 's|/luci-static/bootstrap|/luci-static/argon|g' \
    -e 's|/luci-static/design|/luci-static/argon|g' "$settings_file" 2>/dev/null || true
  grep -q "luci.main.mediaurlbase" "$settings_file" || \
    printf "\nuci set luci.main.mediaurlbase='/luci-static/argon'\nuci commit luci\n" >> "$settings_file"
fi

# 2. .config：仅启用 Argon + 根分区 1G
if [ -f .config ]; then
  if grep -q 'CONFIG_PACKAGE_luci-theme-argon' .config; then
    sed -i 's/.*CONFIG_PACKAGE_luci-theme-argon.*/CONFIG_PACKAGE_luci-theme-argon=y/' .config
  else
    echo 'CONFIG_PACKAGE_luci-theme-argon=y' >> .config
  fi

  if [ -d "package/luci-app-argon-config" ] || [ -d "feeds/luci/applications/luci-app-argon-config" ]; then
    if grep -q 'CONFIG_PACKAGE_luci-app-argon-config' .config; then
      sed -i 's/.*CONFIG_PACKAGE_luci-app-argon-config.*/CONFIG_PACKAGE_luci-app-argon-config=y/' .config
    else
      echo 'CONFIG_PACKAGE_luci-app-argon-config=y' >> .config
    fi
  fi

  for t in $THEMES; do
    if grep -q "CONFIG_PACKAGE_luci-theme-${t}" .config; then
      sed -i "s/^CONFIG_PACKAGE_luci-theme-${t}=[ym]/# CONFIG_PACKAGE_luci-theme-${t} is not set/" .config
    else
      echo "# CONFIG_PACKAGE_luci-theme-${t} is not set" >> .config
    fi
  done

  if grep -q '^CONFIG_TARGET_ROOTFS_PARTSIZE=' .config; then
    sed -i "s/^CONFIG_TARGET_ROOTFS_PARTSIZE=.*/CONFIG_TARGET_ROOTFS_PARTSIZE=${ROOTFS_PARTSIZE}/" .config
  else
    echo "CONFIG_TARGET_ROOTFS_PARTSIZE=${ROOTFS_PARTSIZE}" >> .config
  fi
  log "仅 Argon + 根分区 ${ROOTFS_PARTSIZE}MB"
fi

# 3. 删除其它主题目录
for t in luci-theme-bootstrap luci-theme-design luci-theme-material \
         luci-theme-openwrt luci-theme-openwrt-2020 luci-theme-netgear \
         luci-theme-pink luci-theme-purple; do
  find package feeds -type d -name "$t" 2>/dev/null | while read -r d; do
    case "$d" in *luci-theme-argon*) continue ;; esac
    [ -n "$d" ] && rm -rf "$d" && log "已删除主题: $d"
  done
done

# 4. 构建日期
if [ -f "$settings_file" ] && grep -q '@BUILD_DATE@' "$settings_file"; then
  sed -i "s/@BUILD_DATE@/$(date +%Y.%m.%d)/g" "$settings_file"
fi

# 5. 源码标识
release_file="package/base-files/files/etc/openwrt_release"
if [ -f "$release_file" ]; then
  if grep -q '^DISTRIB_SOURCECODE=' "$release_file"; then
    sed -i "s|^DISTRIB_SOURCECODE=.*|DISTRIB_SOURCECODE='lede'|" "$release_file"
  else
    printf "DISTRIB_SOURCECODE='lede'\n" >> "$release_file"
  fi
fi

# 6. 默认 LAN IP
[ -f "$cfg_gen" ] && sed -i "s/192\.168\.[0-9]\+\.1/${DEFAULT_IP}/g" "$cfg_gen" && log "IP → ${DEFAULT_IP}"
[ -f "$settings_file" ] && sed -i "s/192\.168\.[0-9]\+\.1/${DEFAULT_IP}/g" "$settings_file" 2>/dev/null || true

# 7. 时区 Asia/Shanghai
if [ -f "$cfg_gen" ]; then
  sed -i "s/timezone='UTC'/timezone='CST-8'/g" "$cfg_gen" 2>/dev/null || true
  sed -i "s/zonename='UTC'/zonename='Asia\/Shanghai'/g" "$cfg_gen" 2>/dev/null || true
fi
if [ -f "$settings_file" ]; then
  sed -i "s/timezone='UTC'/timezone='CST-8'/g" "$settings_file" 2>/dev/null || true
  sed -i "s/zonename='UTC'/zonename='Asia\/Shanghai'/g" "$settings_file" 2>/dev/null || true
fi

log "diy-part2 完成"
