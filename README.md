# 云编译 OpenWrt（X86 / lede）

[![Build](https://github.com/cs-star/OpenWrt/actions/workflows/build-x86.yml/badge.svg)](https://github.com/cs-star/OpenWrt/actions/workflows/build-x86.yml)

基于 [xinlingduyu/build-openwrt](https://github.com/xinlingduyu/build-openwrt) 精简为 **lede + X86_64**。

教程：https://www.youtube.com/watch?v=6j4ofS0GT38

## 默认配置

| 项目 | 值 |
|------|-----|
| 源码 | coolsnowwolf/lede `master`（每次最新） |
| 架构 | X86_64 |
| IP | `192.168.100.253` |
| 根分区 | **1G** |
| 主题 | 仅 Argon |
| 时区 | Asia/Shanghai |
| 登录 | `root` / `password` |
| 定时 | 每周一（可手动触发） |

## 使用

1. **权限（首次）** Settings → Actions → General → Workflow permissions → Read and write → Save  
2. **改配置（可选）**
   - `config/lede-master/config` — 软件包
   - `config/lede-master/diy-part2.sh` — `IP` / `ROOTFS`（顶部变量）
3. **编译** Actions → **X86设备编译固件** → Run workflow  
4. **下载** Artifact（7 天）或 Releases  
   - `*-combined-efi.img.gz` → UEFI  
   - `*-combined.img.gz` → BIOS  
   访问 http://192.168.100.253

## 结构

```
.github/workflows/build-x86.yml
config/lede-master/{config,diy-part1.sh,diy-part2.sh}
README.md
```

## 致谢

xinlingduyu/build-openwrt · coolsnowwolf/lede · jerrykuku/luci-theme-argon

GPL-2.0
