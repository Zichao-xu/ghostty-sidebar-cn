# Ghostty · 侧边栏 + 液态玻璃 + 全中文

> 基于 [tomreinert/ghostty](https://github.com/tomreinert/ghostty)（侧边栏 fork）二次定制的 macOS 终端，上游为官方 [Ghostty](https://ghostty.org)。
>
> A macOS-only fork of Ghostty: left workspace **sidebar** + unified **Liquid Glass** (terminal / sidebar / titlebar) + full **Simplified-Chinese** UI. Built for macOS 26 (Tahoe) on Apple Silicon.

> [!WARNING]
> 实验性个人构建。追求官方稳定体验请用 [ghostty.org](https://ghostty.org)。

## ✨ 这个 fork 加了什么

在官方 Ghostty + tomreinert 侧边栏的基础上，本 fork 额外做了三件事：

- **🪟 三处统一的液态玻璃（Liquid Glass）** — 不只终端区，**侧边栏**和**标题栏**也用上了原生 `NSGlassEffectView`，style/tint 跟随 `background-blur` 与 `background-opacity` 配置自动一致，整窗一块通透玻璃。
  - 侧边栏背景：原 fork 是不透明实色 → 改为玻璃（`SidebarView.swift`）
  - 标题栏：原 fork 在玻璃模式下是「纯透明见桌面」→ 改为自带玻璃层，clear 风格不被高 tint 染厚（`TransparentTitlebarTerminalWindow.swift`）
- **🀄 全简体中文 UI** — 菜单栏、右键菜单、侧边栏菜单、设置、关于、命令面板、更新、各类对话框、App Intents 全部汉化（ghostty 的 macOS app 字符串是硬编码英文、不走 gettext，故直接改源码）。
- **🛠 macOS 26 / Xcode 26 可构建** — 修复了在最新工具链下的一系列构建失败（详见下方「从源码构建」），让这个 fork 能在 Tahoe + Apple Silicon 上真正编出来。

侧边栏本身（workspace 标签卡片、git 分支、拖拽排序、`ghosttyctl` CLI 等）来自上游 tomreinert fork。

## 📦 安装

到 [Releases](../../releases) 下载 `Ghostty.app`，解压后拖进「应用程序」。

> 本地无签名构建，首次打开若被 Gatekeeper 拦：右键 → 打开，或
> `xattr -dr com.apple.quarantine /Applications/Ghostty.app`。

仅 **Apple Silicon + macOS 26**。

## ⚙️ 推荐玻璃配置

配置文件：`~/.config/ghostty/config`

```ini
# 主题
theme = TokyoNight Night
background = 000000
foreground = ffffff

# 字体（JetBrains Mono 内置，无需安装）
font-family = JetBrains Mono
font-size = 14

# 液态玻璃：regular 柔和易读 + 低 opacity 增强通透感
# （clear 更通透但会拉高背景饱和、影响读字）
background-opacity = 0.2
background-blur = macos-glass-regular

window-padding-x = 14
window-padding-y = 12
window-padding-balance = true
macos-option-as-alt = true

# 全局热键唤出下拉终端
keybind = global:cmd+grave_accent=toggle_quick_terminal
quick-terminal-position = top
```

玻璃要明显，让窗口身后有内容可透（壁纸/网页），全屏对着纯色桌面会显得弱。

## 🔨 从源码构建（macOS 26 / Xcode 26）

最新工具链下踩了一串坑，记录解法供同环境者参考：

1. **patched Zig 0.15.2** — 官方 0.15.2 在 macOS 26 SDK 上链接失败（`undefined symbol _sysctlbyname`，[ziglang #31658](https://codeberg.org/ziglang/zig/issues/31658)）。用含 backport 修复的版本：
   ```sh
   HOMEBREW_NO_INSTALL_FROM_API=1 brew extract --version=0.15.2 zig local/tap
   brew install --build-from-source local/tap/zig@0.15.2
   ```
2. **Metal 工具链**（Xcode 16+ 按需下载）：`xcodebuild -downloadComponent MetalToolchain`
3. **只编 arm64**：`ARCHS=arm64 ONLY_ACTIVE_ARCH=YES`（Apple Silicon 不需要 Intel slice）
4. **依赖库合并修复** — zig 产出的依赖 `.a` 未对齐 + 权限位为 0，系统 `libtool` 会静默漏掉 freetype/imgui/harfbuzz。本 fork 已改 `src/build/LibtoolStep.zig`：解包→`chmod`→重新打包。
5. **用 ReleaseFast**：debug 构建会「terminal failed to initialize」。

```sh
zig build -Doptimize=ReleaseFast            # 产出 GhosttyKit.xcframework
cd macos
xcodebuild -scheme Ghostty -configuration ReleaseLocal \
  -derivedDataPath ./build ARCHS=arm64 ONLY_ACTIVE_ARCH=YES build
```

## 🙏 致谢

- [Ghostty](https://github.com/ghostty-org/ghostty) — Mitchell Hashimoto 等，上游终端本体（MIT）
- [tomreinert/ghostty](https://github.com/tomreinert/ghostty) — 侧边栏标签系统

## 📄 许可

沿用上游 [MIT License](./LICENSE)。
