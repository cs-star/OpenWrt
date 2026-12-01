# 配置说明

本目录仅保留 **lede-master** 一套配置，供 X86_64 云编译使用。

## 文件

| 文件 | 作用 |
|------|------|
| [`lede-master/config`](lede-master/config) | 传给 `make defconfig` 的 `.config`（目标、软件包） |
| [`lede-master/diy-part1.sh`](lede-master/diy-part1.sh) | feeds 更新**前**：拉取 Argon，删除其它主题 |
| [`lede-master/diy-part2.sh`](lede-master/diy-part2.sh) | feeds 安装**后**：默认 IP、根分区 1G、仅 Argon、时区 |

## 构建时强制生效的默认值

在 [`diy-part2.sh`](lede-master/diy-part2.sh) 中定义：

```bash
DEFAULT_IP="192.168.100.253"
ROOTFS_PARTSIZE="1024"   # 根分区 1G
```

| 项 | 值 |
|----|-----|
| LAN IP | `192.168.100.253` |
| 根分区 | 1024 MB |
| 主题 | 仅 Argon |
| 时区 | Asia/Shanghai |
| 登录 | `root` / `password`（lean default-settings） |

## 常用修改

1. **增减软件包**  
   编辑 [`lede-master/config`](lede-master/config)，或本地 `make menuconfig` 后覆盖该文件。

2. **默认 IP / 根分区**  
   修改 `diy-part2.sh` 顶部的 `DEFAULT_IP`、`ROOTFS_PARTSIZE`。

3. **额外 feed / 第三方包**  
   在 `diy-part1.sh` 中 `git clone` 到 `package/`，再在 config 中启用对应选项。

更完整步骤见仓库根目录 [README.md](../README.md)。
