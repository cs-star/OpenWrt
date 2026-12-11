# 云编译 OpenWrt（仅 X86 / lede）

[![Build](https://github.com/cs-star/OpenWrt/actions/workflows/build-x86.yml/badge.svg)](https://github.com/cs-star/OpenWrt/actions/workflows/build-x86.yml)
[![License](https://img.shields.io/github/license/cs-star/OpenWrt)](LICENSE)

利用 **GitHub Actions** 在线编译固件，无需本地搭建编译环境。

> **原作者仓库**：[xinlingduyu/build-openwrt](https://github.com/xinlingduyu/build-openwrt)  
> 本仓库在原作者基础上精简为 **lede + X86_64** 专用版本。

## 视频使用教程

**推荐观看**（原作者推荐）：

- 标题：省时省力！OpenWrt固件全自动编译方法
- 作者：实用技能（@shiyongjineng）
- 链接：https://www.youtube.com/watch?v=6j4ofS0GT38

## 当前默认配置

| 项目 | 说明 |
|------|------|
| 源码 | [coolsnowwolf/lede](https://github.com/coolsnowwolf/lede) `master`（每次自动拉取最新） |
| 架构 | **X86_64** |
| 默认 IP | `192.168.100.253` |
| 根分区 | **1G** |
| 主题 | **仅 Argon** |
| 时区 | Asia/Shanghai |
| 账号 / 密码 | `root` / `password` |
| 自动编译 | 每周一（也可手动触发） |

## 使用方法

### 1. 权限设置（仅首次）

Repository → **Settings** → **Actions** → **General** → Workflow permissions → 勾选 **Read and write permissions** → Save。

### 2. 修改配置（可选）

| 文件 | 作用 |
|------|------|
| [`config/lede-master/config`](config/lede-master/config) | 软件包与目标（`.config`） |
| [`config/lede-master/diy-part1.sh`](config/lede-master/diy-part1.sh) | 拉取 Argon，删除其它主题 |
| [`config/lede-master/diy-part2.sh`](config/lede-master/diy-part2.sh) | 默认 IP、根分区、主题、时区 |

常用变量（`diy-part2.sh` 顶部）：

```bash
DEFAULT_IP="192.168.100.253"
ROOTFS_PARTSIZE="1024"   # 1G
```

### 3. 开始编译

**手动触发：** Actions → **X86设备编译固件 (lede-master)** → **Run workflow**

**自动触发：** 每周一 UTC 02:17（北京时间约 10:17）  
> GitHub 定时任务可能延迟或跳过，重要构建请手动触发。

### 4. 下载与刷机

编译成功后（约 2~5 小时）：

- **Actions** Artifact（保留 7 天）
- **Releases** 自动发布（标签 `x86-YYYYMMDD_HHMM`）

| 推荐文件 | 适用 |
|----------|------|
| `*-combined-efi.img.gz` | UEFI（多数现代机器） |
| `*-combined.img.gz` | 传统 BIOS |

刷写后访问 **http://192.168.100.253**  
登录：`root` / `password`（请尽快修改）

## 目录结构

```
.
├── .github/workflows/build-x86.yml
├── config/
│   ├── README.md
│   └── lede-master/
│       ├── config
│       ├── diy-part1.sh
│       └── diy-part2.sh
└── README.md
```

## 说明

- 每次构建重新拉取最新 lede `master`
- 仅保留 Argon 主题
- 根分区强制 1024 MB
- 启用 ccache，失败自动降级单线程
- 默认密码来自 lean default-settings（非空）

## 常见问题

**Q: 密码是什么？**  
A: `root` / `password`

**Q: 定时没跑？**  
A: GitHub schedule 可能延迟。到 Actions 手动 Run workflow。

**Q: 如何改 IP / 根分区？**  
A: 编辑 `config/lede-master/diy-part2.sh` 中的 `DEFAULT_IP` 或 `ROOTFS_PARTSIZE`。

**Q: 如何加插件？**  
A: 在 `diy-part1.sh` 中 `git clone` 到 `package/`，再在 `config` 中启用对应选项。

## 致谢

- 原作者：[xinlingduyu/build-openwrt](https://github.com/xinlingduyu/build-openwrt)
- 教程：实用技能（@shiyongjineng）
- 源码：[coolsnowwolf/lede](https://github.com/coolsnowwolf/lede)
- 主题：[jerrykuku/luci-theme-argon](https://github.com/jerrykuku/luci-theme-argon)

## License

GPL-2.0
