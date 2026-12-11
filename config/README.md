# 配置说明

本目录仅保留 **lede-master** 一套配置，供 X86_64 云编译使用。

## 文件

| 文件 | 作用 |
|------|------|
| [`lede-master/config`](lede-master/config) | `.config`（目标、软件包） |
| [`lede-master/diy-part1.sh`](lede-master/diy-part1.sh) | feeds 前：拉取 Argon，删其它主题 |
| [`lede-master/diy-part2.sh`](lede-master/diy-part2.sh) | feeds 后：IP、根分区 1G、仅 Argon、时区 |

## 强制默认值（diy-part2.sh）

```bash
DEFAULT_IP="192.168.100.253"
ROOTFS_PARTSIZE="1024"   # 1G
```

| 项 | 值 |
|----|-----|
| LAN IP | `192.168.100.253` |
| 根分区 | 1024 MB |
| 主题 | 仅 Argon |
| 时区 | Asia/Shanghai |
| 登录 | `root` / `password` |

## 常用修改

1. **增减软件包** — 编辑 `lede-master/config`，或本地 `make menuconfig` 后覆盖。
2. **默认 IP / 根分区** — 改 `diy-part2.sh` 顶部变量。
3. **第三方包** — 在 `diy-part1.sh` 中 `git clone` 到 `package/`，再在 config 启用。

详见根目录 [README.md](../README.md)。
