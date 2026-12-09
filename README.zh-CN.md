<p align="center"><img src="docs/icon.png" width="128" alt="DropPath 图标"></p>
<h1 align="center">DropPath</h1>
<p align="center">把文件拖到菜单栏，路径就复制好了。</p>
<p align="center"><a href="https://charlesyoyo.github.io/DropPath/">官网</a> · <a href="README.md">English</a> · <b>简体中文</b></p>

原生 macOS 菜单栏工具。把 Finder 中的文件或文件夹拖到菜单栏图标上，即可复制绝对路径。

- 支持文件、文件夹、多个项目，多个路径按行分隔。
- 保留中文和空格，输出普通路径文本，不添加 shell 引号。
- 拖入时高亮，复制后短暂显示勾号；点击图标可查看状态、使用说明或退出。
- 默认开启浮动接收区：拖着文件进入屏幕上方约 340 点范围时出现，位于菜单栏下方 64 点处，可提前松手复制，避开顶部边缘的调度中心触发区。菜单「拖拽时显示接收区」可关闭，偏好会保存。
- 菜单提供「开机自动启动」开关，使用 macOS 登录项服务，登录 Mac 后自动运行。
- 不占用 Dock，不读取文件内容，不联网，不保存路径历史。
- 界面支持简体中文和英文，跟随系统语言。

## 安装

需要 macOS 13 或更高版本，支持 Apple 芯片和 Intel。

1. 从[最新发布](https://github.com/CharlesYoyo/DropPath/releases/latest)下载 `DropPath.zip`。
2. 解压后把 `DropPath.app` 拖到「应用程序」。
3. 首次打开时，macOS 会提示无法验证开发者。这是因为 DropPath 是免费的开源软件，没有付费申请 Apple 的认证，不代表应用有问题。放行一次即可：
   1. 双击打开 DropPath，在弹出的提示里点「完成」。
   2. 打开「系统设置 → 隐私与安全性」，向下滚动，点 DropPath 旁边的「仍要打开」。
   3. 再确认一次，之后就可以正常打开了。

<details>
<summary>习惯用终端？一条命令就能完成</summary>

```sh
xattr -dr com.apple.quarantine /Applications/DropPath.app
```

</details>

安装后点击菜单栏图标，勾选「开机自动启动」即可随登录运行，取消勾选即可关闭。若菜单显示横线，表示仍需在系统设置中批准，可点击「在系统设置中允许自动启动…」。每次打开菜单都会读取系统的实际状态，在系统设置中做的更改也会同步显示。菜单栏空间不足时，可按住 ⌘ 拖动其他图标腾出空间。

## 构建和运行

需要 Xcode Command Line Tools（Swift 5.9 或更高版本）。

```sh
bash scripts/build.sh
open dist/DropPath.app
```

本机构建采用临时签名，默认使用当前 Mac 的处理器架构。可用环境变量调整：`UNIVERSAL=1` 同时构建 Apple 芯片和 Intel 版本（需要完整的 Xcode），`VERSION=1.2.3` 写入版本号，`ZIP=1` 额外生成 `dist/DropPath.zip`。`swift scripts/make-icon.swift` 可重新生成应用图标。

## 验证

```sh
bash scripts/test.sh
```

测试真实的 macOS 独立剪贴板，覆盖中文、空格、目录、多选、URL 解码，以及拒绝网页链接和普通文本。不会修改系统剪贴板。

手动验收：从 Finder 拖入一个文件、一个文件夹和多个项目，观察高亮与勾号，在文本编辑器中粘贴核对路径；拖入普通文字或网页链接应不触发复制。点击图标检查菜单和退出功能。

自动启动验收：在完整的 `.app` 中勾选「开机自动启动」，重新打开菜单确认勾号，并核对系统「登录项」中的状态；取消勾选确认关闭。在系统设置中关闭或批准后，重新打开应用菜单检查状态同步。启用后下次注销并登录 Mac 时应自动出现菜单栏图标。

浮动接收区验收：从 Finder 拖文件向屏幕上方移动，在接收区内松手并核对粘贴结果；取消拖拽或在其他位置松手后应自动收起；随后普通点击或拖选文字不能弹出旧文件的接收区。检查多屏时接收区位于鼠标所在屏幕，并测试菜单关闭和重新开启。该功能不更改 macOS 调度中心设置。

接收区使用 AppKit 的拖拽剪贴板与非激活浮动面板，不申请辅助功能权限。自动化检查覆盖拖拽结束后的旧数据、普通点击、非文件拖拽和多屏坐标；Finder 实际拖入和全屏空间行为需人工验收。

Finder 自带快捷键：选中项目后按 **⌥⌘C** 同样可以复制路径。

## 许可证

[MIT](LICENSE)
