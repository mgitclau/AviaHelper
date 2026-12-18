# Avia's Helper · Avia's专属小帮手

<img src="docs/icon.png" width="128" align="right">

A tiny macOS menu-bar app that gently nudges your mouse every so often, so chat apps don't flip you to "Away". Doudou, a little mouse hugging a honey pot, keeps your seat.

一个 macOS 菜单栏小工具：每隔一段时间把鼠标轻轻移 1 像素再移回来，让聊天软件不会把你变成“离开”。界面支持简体中文、繁體中文、English，跟随系统语言。

## 功能

| 页签 | 做什么 |
|---|---|
| 一直守着 | 每隔 15–180 秒（随机加减几秒）推一下鼠标，直到按停止 |
| 守几小时 | 守 1–12 小时，到点自动停 |
| 偶尔离开 | 在 X 小时里安排 K 次 15–30 分钟的“离开”，平均分布（每小时最多 2 次），显示时间轴和时间表 |
| 检查 | 检查“辅助功能”权限、一键打开系统设置；“画个方块”测试鼠标是否真的能被控制 |

你自己在用电脑时（10 秒内有键盘/鼠标操作），那一次就不推。

## 安装

1. 到 [Releases](https://github.com/mgitclau/AviaHelper/releases/latest) 下载 `AviaHelper.dmg`，双击打开，把小豆拖到右边的「Applications」文件夹。
2. 第一次打开会被 macOS 拦下（没有 Apple 开发者签名）。到 **系统设置 › 隐私与安全性**，在下方点 **仍要打开**。
   或在终端执行：`xattr -dr com.apple.quarantine /Applications/AviaHelper.app`
3. 打开后会出现小豆的窗口（之后再双击 App 也会叫出来），同时右上角菜单栏会多一只小老鼠。在窗口或菜单栏点 › **检查** › **检查一下** › **去系统设置打开**，在「辅助功能」里打开它。
4. 点 **画个方块试试**，看到鼠标动了就完成。

> 更新到新版本后，如果鼠标不动了：到「辅助功能」列表里用 **−** 删掉旧的，再重新加一次。

需求：macOS 13 以上，Apple Silicon 和 Intel 都可以。

## 自己编译

```sh
./build.sh        # 跑排程测试 → 编译 universal → dist/AviaHelper.app 与 AviaHelper.zip
```
