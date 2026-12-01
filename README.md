# DroidSpaces LKM for PYB110

![Build](https://github.com/coolzyd9107/PYB110_DroidSpaces_LKM/actions/workflows/build.yml/badge.svg)

一加 16（PYB110）专用内核模块包，作者：**coolzyd9107**。目标环境：

- ColorOS 17 / Android 17
- 内核 `6.18.21-4k`
- BakaSU / KernelSU

![WebUI](docs/preview.png)

> 截图为模拟数据；实际颜色跟随 KernelSU 管理器的 Material You 调色板。
> 动态取色示例：[docs/preview-dynamic.png](docs/preview-dynamic.png)。

这是一个**按 PYB110 单独适配**的包，不是通用 LKM。换机型、换 KMI 或大版本
OTA 后不要直接刷，先重新核对内核 ABI。

## 模块

| 模块 | 作用 |
| --- | --- |
| `droid_lkm.ko` | PID / IPC / UTS namespace、SysV IPC、POSIX mqueue |
| `droid_lkm_misc.ko` | 注册 `devtmpfs`、xtables 兼容层、兼容 user namespace |
| `macvlan.ko` | 容器独立 MAC / 局域网 IP |
| `ip6table_nat.ko` | IPv6 NAT |

模块由 `post-fs-data` / `late-load` / `service` 三个开机阶段加载；是否开机
自动加载由 WebUI 里的 **开机自动加载** 开关决定。首次安装默认关闭。

## WebUI

模块页使用 **WebUI** 控制，不再依赖 Shell 操作按钮。界面沿用 DroidSpaces
官方 App 的视觉语言：浅绿灰底、20dp 圆角卡片、绿色分区标题、标准 M3 开关，支持中文 / English：

- 首页显示 4 个模块、devtmpfs、内核和机型状态
- **加载模块**：立即加载四个 KO
- **开机自动加载** / **兼容 user namespace** / **devtmpfs 模式** /
  **设备节点 hook**：直接写入 `/data/adb/droidspaces-lkm/config.toml`
- **运行 Droidspaces 检查**：执行 `droidspaces check` 并显示原始输出
- **查看加载日志**：读取 `/data/adb/droidspaces-lkm/droidspaces_lkm.log`
- **导出诊断**：生成报告并复制到
  `/sdcard/Download/DSH-Go/DroidSpaces-PYB110/`

WebUI 只执行模块自带的 `webui-api.sh`，不访问网络。v1.2.4 起，WebUI
加载模块改为通过 `/system/bin/sh` 显式执行 `loader.sh`，避免 SELinux 拒绝
直接执行脚本导致“点加载没反应”。

界面颜色通过 KernelSU 的 `/internal/colors.css` 跟随管理器的 Material You
调色板；顶部通过 `/internal/insets.css` 做 edge-to-edge，状态栏与页面使用同一
背景色，不再出现单独一条状态栏色带。

## 安装

1. 在 BakaSU / KernelSU 里安装
   `droidspaces_lkm-v1.5.1-PYB110.zip`。
2. 打开模块卡片上的 **WebUI** 按钮。
3. 点 **加载模块**，等待状态变为：

```text
status=ok
loaded=4/4
devtmpfs=yes
```

4. 确认手机正常、`droidspaces check` 无明显报错后，打开
   **开机自动加载**，重启一次验证。

首次安装默认不自动加载，避免在未确认 ABI 的情况下开机加载内核模块。

## 配置

WebUI 会写回 `/data/adb/droidspaces-lkm/config.toml`。这个文件在模块目录之外，
刷入新版模块不会覆盖它。首次安装的模板是模块内的 `config.example.toml`。

| 键 | 默认 | 说明 |
| --- | --- | --- |
| `autoload` | `false` | `true` = 开机自动加载；`false` = 只手动加载 |
| `userns_any` | `true` | 兼容 user namespace；不是真正隔离 |
| `devtmpfs_probe` | `2` | 0 正常、1 探测、2 仅注册文件系统（PYB110 默认） |
| `devtmpfs_hook` | `false` | `device_add` / `device_del` hook |
| `allow_any_kernel` | `false` | 非 6.18.21 内核是否允许加载 |
| `allow_any_device` | `false` | 非 PYB110 机型是否允许加载 |

`devtmpfs_probe = 2` 是 PYB110 的默认值：只注册 `devtmpfs` 文件系统，不改内核
text、不装设备 hook。v1.5.0 还修正了 `/proc/filesystems` 的检测：实际行是
`nodev devtmpfs`，旧版用 `^devtmpfs$` 会误报未注册。

## 仓库与自动构建

源码仓库：

```text
https://github.com/coolzyd9107/PYB110_DroidSpaces_LKM
```

仓库结构：

```text
module/                 KernelSU 模块根目录（脚本、config.example.toml、ko、webroot）
scripts/package.sh      本地/CI 打包脚本
/data/adb/droidspaces-lkm/config.toml  运行时配置（不在仓库内）
.github/workflows/      GitHub Actions
```

`Build KernelSU module` 工作流在 push、PR 和手动触发时执行：

1. 校验所有 shell 脚本和 WebUI JavaScript
2. 校验四个 `.ko` 的 SHA256
3. 用 `scripts/package.sh` 生成模块 zip 和 `SHA256SUMS`
4. 上传 artifact；打 `v*` tag 时自动发布 GitHub Release

四个 `.ko` 是 PYB110 6.18.21-4k 的实机验证产物。重新编译 LKM 需要对应的
厂商 KDIR/DDK，公开 runner 上没有这份内核树，因此工作流只做可复现的校验、
打包和发布，不会用不匹配的内核树重新生成 KO。

## 排障

```sh
su -c 'sh /data/adb/modules/droidspaces_lkm/verify.sh'
su -c 'cp /data/adb/droidspaces-lkm/droidspaces_lkm.verify.txt /sdcard/Download/'
```

日志：

- `/data/adb/droidspaces-lkm/droidspaces_lkm.log`
- `/data/adb/droidspaces-lkm/droidspaces_lkm.status`
- `/data/adb/droidspaces-lkm/droidspaces_lkm.verify.txt`

如果 `insmod` 报 `Unknown symbol` 或 `CFI failure`，不要反复重启尝试。
保留 `dmesg` 和 `verify.txt`，按当前内核重新适配。

## 卸载 / 回滚

加载后 **不要 `rmmod`**：`droid_lkm` 会 pin 自己，devtmpfs 还持有引用，
热卸载可能让内核访问已释放对象。

1. 在管理器里禁用或删除模块；
2. 重启。

无法开机时，用 BakaSU root shell 删除
`/data/adb/modules/droidspaces_lkm/` 或创建同目录的 `disable` 文件，再重启；
也可以进 recovery 删除该目录。本模块不写 boot 分区。

## 已知限制

- user namespace 是兼容 shim，不是真正的 uid 隔离。
- 没有补 `CGROUP_PIDS` / `CFS_BANDWIDTH`，`--pids-limit` / `--cpus` 不可用。
- Docker bridge + nftables 仍受 GKI 配置限制，优先 `--network=host`。
- 模块未签名，加载等同最高权限代码，请保留 fastboot / recovery 兜底。

## 许可

内核模块与配套脚本以 GPL-2.0 发布。详见 `LICENSE` 与 `NOTICE`。
