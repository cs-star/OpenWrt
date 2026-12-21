#!/bin/bash
# feeds 后：IP / 1G 根分区 / 仅 Argon / 时区
set -eu
log() { printf '[diy2] %s\n' "$*"; }
[ -f include/toplevel.mk ] || { echo "请在源码根目录执行" >&2; exit 1; }

settings="package/lean/default-settings/files/zzz-default-settings"
cfg_gen="package/base-files/files/bin/config_generate"
IP="192.168.100.253"
ROOTFS=1024

# 主题依赖 → Argon
[ -d feeds/luci/collections ] && find feeds/luci/collections -name Makefile -type f 2>/dev/null | while read -r f; do
  grep -qE 'luci-theme-(bootstrap|design|material)' "$f" 2>/dev/null || continue
  sed -i -e 's/luci-theme-bootstrap/luci-theme-argon/g' \
         -e 's/luci-theme-design/luci-theme-argon/g' \
         -e 's/luci-theme-material/luci-theme-argon/g' "$f"
done
[ -f include/target.mk ] && sed -i -e 's/luci-theme-bootstrap/luci-theme-argon/g' \
  -e 's/luci-theme-design/luci-theme-argon/g' include/target.mk 2>/dev/null || true
if [ -f "$settings" ]; then
  sed -i -e 's/luci-theme-bootstrap/luci-theme-argon/g' \
         -e 's/luci-theme-design/luci-theme-argon/g' \
         -e 's|/luci-static/bootstrap|/luci-static/argon|g' \
         -e 's|/luci-static/design|/luci-static/argon|g' "$settings" 2>/dev/null || true
  grep -q luci.main.mediaurlbase "$settings" || printf "\nuci set luci.main.mediaurlbase='/luci-static/argon'\nuci commit luci\n" >> "$settings"
fi

# .config
if [ -f .config ]; then
  grep -q CONFIG_PACKAGE_luci-theme-argon .config \
    && sed -i 's/.*CONFIG_PACKAGE_luci-theme-argon.*/CONFIG_PACKAGE_luci-theme-argon=y/' .config \
    || echo 'CONFIG_PACKAGE_luci-theme-argon=y' >> .config
  if [ -d package/luci-app-argon-config ] || [ -d feeds/luci/applications/luci-app-argon-config ]; then
    grep -q CONFIG_PACKAGE_luci-app-argon-config .config \
      && sed -i 's/.*CONFIG_PACKAGE_luci-app-argon-config.*/CONFIG_PACKAGE_luci-app-argon-config=y/' .config \
      || echo 'CONFIG_PACKAGE_luci-app-argon-config=y' >> .config
  fi
  for t in bootstrap design material openwrt openwrt-2020 netgear pink purple; do
    if grep -q "CONFIG_PACKAGE_luci-theme-${t}" .config; then
      sed -i "s/^CONFIG_PACKAGE_luci-theme-${t}=[ym]/# CONFIG_PACKAGE_luci-theme-${t} is not set/" .config
    else
      echo "# CONFIG_PACKAGE_luci-theme-${t} is not set" >> .config
    fi
  done
  grep -q '^CONFIG_TARGET_ROOTFS_PARTSIZE=' .config \
    && sed -i "s/^CONFIG_TARGET_ROOTFS_PARTSIZE=.*/CONFIG_TARGET_ROOTFS_PARTSIZE=${ROOTFS}/" .config \
    || echo "CONFIG_TARGET_ROOTFS_PARTSIZE=${ROOTFS}" >> .config
fi

# 删其它主题目录
for t in luci-theme-bootstrap luci-theme-design luci-theme-material \
         luci-theme-openwrt luci-theme-openwrt-2020 luci-theme-netgear \
         luci-theme-pink luci-theme-purple; do
  find package feeds -type d -name "$t" 2>/dev/null | while read -r d; do
    case "$d" in *luci-theme-argon*) continue ;; esac
    rm -rf "$d"
  done
done

# IP
[ -f "$cfg_gen" ] && sed -i "s/192\.168\.[0-9]\+\.1/${IP}/g" "$cfg_gen"
[ -f "$settings" ] && sed -i "s/192\.168\.[0-9]\+\.1/${IP}/g" "$settings" 2>/dev/null || true

# 时区
for f in "$cfg_gen" "$settings"; do
  [ -f "$f" ] || continue
  sed -i "s/timezone='UTC'/timezone='CST-8'/g; s/zonename='UTC'/zonename='Asia\/Shanghai'/g" "$f" 2>/dev/null || true
done

# 构建日期 / 源码标识
[ -f "$settings" ] && grep -q '@BUILD_DATE@' "$settings" && sed -i "s/@BUILD_DATE@/$(date +%Y.%m.%d)/g" "$settings" || true
rf=package/base-files/files/etc/openwrt_release
if [ -f "$rf" ]; then
  grep -q '^DISTRIB_SOURCECODE=' "$rf" \
    && sed -i "s|^DISTRIB_SOURCECODE=.*|DISTRIB_SOURCECODE='lede'|" "$rf" \
    || echo "DISTRIB_SOURCECODE='lede'" >> "$rf"
fi

log "完成 IP=${IP} ROOTFS=${ROOTFS}MB 仅Argon"
