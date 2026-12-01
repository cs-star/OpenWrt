# 云编译 OpenWrt（仅 X86 / lede）

[![Build](https://github.com/cs-star/OpenWrt/actions/workflows/build-x86.yml/badge.svg)](https://github.com/cs-star/OpenWrt/actions/workflows/build-x86.yml)
[![License](https://img.shields.io/github/license/cs-star/OpenWrt)](LICENSE)

利用 **GitHub Actions** 在线编译固件，无需本地搭建编译环境。

> **原作者仓库**：[xinlingduyu/build-openwrt](https://github.com/xinlingduyu/build-openwrt)  
> 本仓库在原作者基础上精简为 **lede + X86_64** 专用版本。

## 视频使用教程

**推荐观看**（原作者推荐的操作教程）：

- 标题：省时省力！OpenWrt固件全自动编译方法
- 作者：实用技能（@shiyongjineng）
- 链接：[https://www.youtube.com/watch?v=6j4ofS0GT38](https://www.youtube.com/watch?v=6j4ofS0GT38)

## 当前默认配置

| 项目 | 说明 |
|------|------|
| 源码 | [coolsnowwolf/lede](https://github.com/coolsnowwolf/lede) `master`（每次构建自动拉取最新） |
| 架构 | **X86_64** 通用设备 |
| 默认 IP | `192.168.100.253` |
| 根分区 | **1G** |
| 主题 | **仅 Argon**（其它主题已移除） |
| 时区 | Asia/Shanghai (CST-8) |
| 账号 / 密码 | `root` / `password`（请尽快修改） |
| 自动编译 | 每周一（也可手动触发） |

## 使用方法

### 1. 权限设置（仅首次）

Repository → **Settings** → **Actions** → **General** → Workflow permissions → 勾选 **Read and write permissions** → Save。

### 2. 修改配置（可选）

| 文件 | 作用 |
|------|------|
| [`config/lede-master/config`](config/lede-master/config) | 软件包与目标（`.config`） |
| [`config/lede-master/diy-part1.sh`](config/lede-master/diy-part1.sh) | 拉取 Argon，删除其它主题 |
| [`config/lede-master/diy-part2.sh`](config/lede-master/diy-part2.sh) | 默认 IP、根分区 1G、仅 Argon、时区 |

本地可用 `make menuconfig` 生成 `.config` 后覆盖 `config/lede-master/config`。

常用变量（在 `diy-part2.sh` 顶部）：

```bash
DEFAULT_IP="192.168.100.253"
ROOTFS_PARTSIZE="1024"   # 根分区 MB，1G=1024
```

### 3. 开始编译

**手动触发：**
1. 打开 **Actions**
2. 左侧选择 **X86设备编译固件 (lede-master)**
3. 点击 **Run workflow** → **Run workflow**

**自动触发：** 每周一 UTC 02:17（北京时间约 10:17）。  
> GitHub 定时任务可能延迟或偶发跳过，重要构建请手动触发。

### 4. 下载与刷机

编译成功后（通常 2~5 小时）：

- **Actions** Artifact（保留 7 天）
- **Releases** 自动发布（标签形如 `x86-YYYYMMDD_HHMM`）

**推荐使用的镜像：**

| 文件 | 适用 |
|------|------|
| `*-combined-efi.img.gz` | UEFI 启动（多数现代机器） |
| `*-combined.img.gz` | 传统 BIOS |

刷写后浏览器访问：**http://192.168.100.253**  
登录：`root` / `password`

## 目录结构

```
.
├── .github/workflows/build-x86.yml   # 编译工作流
├── config/
│   ├── README.md
│   └── lede-master/
│       ├── config                    # .config
│       ├── diy-part1.sh              # 拉取 Argon，删其它主题
│       └── diy-part2.sh              # IP / 1G 根分区 / 仅 Argon / 时区
└── README.md
```

## 说明

- 每次构建重新 `git clone` 最新 lede `master`。
- 只保留 **Argon** 主题；bootstrap / design 等会在构建中删除。
- 根分区由 `diy-part2.sh` 强制为 **1024 MB**。
- 启用 ccache；编译失败自动降级单线程 `V=s`。
- 默认密码来自 lean `default-settings`，不是空密码。

## 常见问题

**Q: 登录密码是什么？**  
A: `root` / `password`。登录后请尽快修改。

**Q: 定时任务没跑？**  
A: GitHub schedule 可能延迟或丢弃。到 Actions 看工作流是否被禁用；需要时请手动 Run workflow。

**Q: 如何改默认 IP / 根分区大小？**  
A: 编辑 `config/lede-master/diy-part2.sh` 中的 `DEFAULT_IP` 或 `ROOTFS_PARTSIZE`。

**Q: 如何添加第三方插件？**  
A: 在 `diy-part1.sh` 中 `git clone` 到 `package/`，再在 `config` 中启用对应 `CONFIG_PACKAGE_xxx=y`。

## 致谢

- 原作者：[xinlingduyu/build-openwrt](https://github.com/xinlingduyu/build-openwrt)
- 教程：实用技能（@shiyongjineng）
- 源码：[coolsnowwolf/lede](https://github.com/coolsnowwolf/lede)
- 主题：[jerrykuku/luci-theme-argon](https://github.com/jerrykuku/luci-theme-argon)

## License

GPL-2.0
