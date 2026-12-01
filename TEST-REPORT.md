# PYB110 测试记录

- 日期：2026-12-02
- 机型：OnePlus 16 / PYB110
- 系统：ColorOS 17 / Android 17
- 内核：`6.18.21-android17-5-g7fcbffcad3e1-ab16353812-4k`
- 管理器：BakaSU

## 结果

用户确认：安装后手动加载测试通过；发现 `4/4` 但 `devtmpfs=no`，v1.2.3 默认 `devtmpfs_probe = 2` 并修正状态判断；v1.2.4 修复 WebUI 点击加载时直接执行脚本被 SELinux 拒绝的问题；v1.5.0 修复 `/proc/filesystems` 中 `nodev devtmpfs` 被误判为未注册的问题。

- `droid_lkm`、`droid_lkm_misc`、`macvlan`、`ip6table_nat` 四个模块可加载
- `devtmpfs` 注册成功
- Droidspaces 可识别内核能力
- WebUI 已按 DroidSpaces 官方界面风格重做，并在本地 Chromium / jsdom 完成 360/390 宽度、明暗主题、中英文、加载、配置、日志与诊断交互测试；真机 WebView 布局待首次打开复核

## 安装包

- 版本：`v1.5.0-PYB110`
- 目标内核：`6.18.21-4k`
- 首次安装默认 `autoload = false`，确认后再开启开机自动加载

## 说明

本包只针对 PYB110 / 6.18.21-4k 适配。其他机型或其他 KMI 不应直接使用。
