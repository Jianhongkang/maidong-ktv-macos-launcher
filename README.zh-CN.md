<p align="center">
  <img src="docs/screenshots/07-final-app.png" alt="Luna KTV 最终 Mac App" width="280">
</p>

<h1 align="center">Luna KTV</h1>
<p align="center">Mac 一键启动麦动 KTV · Android TV · iPhone 无线点歌</p>
<p align="center"><a href="README.md">English</a> · <a href="docs/installation.md">安装指南</a> · <a href="docs/troubleshooting.md">常见问题</a> · <a href="docs/macos-app-setup.md">Mac App 封装</a></p>

这是一个独立的 macOS 自动化启动器，不是麦动 KTV 官方客户端。起初只是想在 MacBook 上唱歌，后来解决了模拟器无声音、手机点歌网络隔离及 HTTP 403 问题，并把启动流程封装成自己的 Mac App。

原项目：[maidong-ktv](https://github.com/ktv668899/maidong-ktv)。

## 实现功能

- 自动启动 Android TV 模拟器和已安装的麦动应用。
- 检测 Android 启动及网页服务状态。
- 通过 ADB 与 socat 实现局域网转发。
- 自动打开 Mac 点歌网页，生成手机点歌二维码（可选）。
- Ctrl+C 停止转发服务并关闭本次脚本启动的模拟器。

## 01｜创建 Android TV 模拟器

安装 [Android Studio](https://developer.android.com/studio)，在 Device Manager 中创建模拟器，建议名称为 `Luna_KTV`。以下为个人原型实测配置：

| 配置 | 选择 |
| --- | --- |
| Mac | Apple Silicon |
| Device | Television (1080p) |
| Android | Android 14 / API 34 |
| Services | Google APIs |
| System Image | Android TV ARM 64 v8a |

<img src="docs/screenshots/01-emulator-setup.png" alt="Android TV 模拟器配置截图" width="760">

## 02｜安装麦动 KTV

前往[原项目 Releases](https://github.com/ktv668899/maidong-ktv/releases)，自行获取并核实 APK 来源。启动模拟器，安装 APK，打开应用并完成首次曲库初始化。遇到安全提示时不要盲目跳过，也无需关闭 Play Protect。

<img src="docs/screenshots/02-library-initialization.png" alt="麦动 KTV 首次曲库初始化" width="760">

先确认 MV 和音频可以正常播放，再继续。

### 避坑：有画面但没有声音

个人测试中，在 AVD 的 config.ini 里明确设置 `hw.audioOutput = yes` 并 Cold Boot 后恢复声音，但未单独确定根因。完整命令见[音频问题排查](docs/troubleshooting.md#video-plays-but-audio-is-silent)。不要使用 Wipe Data。

### 避坑：蓝牙话筒已连接，但伴奏仍从 MacBook 播放

如果 Mac 浏览器播放音乐时蓝牙话筒有声音，而 KTV 仍从电脑扬声器播放，请先关闭模拟器，将 AVD 配置中的 `hw.audioInput = no`、`hw.audioOutput = yes` 设置好，在 macOS 系统设置 > 声音 > 输出中选择蓝牙话筒，再重新启动 Luna KTV。个人原型已实测解决该问题，但具体底层音频路由机制尚未通过日志验证。不需要修改启动脚本或 Automator。完整命令见[蓝牙音频排查](docs/troubleshooting.md#bluetooth-microphone-connected-but-music-plays-through-mac-speakers)。

## 03｜解决 iPhone 扫码点歌

通过 Homebrew 安装转发工具及可选的二维码工具：

```sh
brew install socat qrencode
```

Android 模拟器内部 IP 通常无法直接从手机访问，需要通过 ADB 和 socat 将网页点歌服务转发到 Mac 的私有局域网地址。

实测外部端口使用 8766 时，网页能够加载，但点歌接口返回 HTTP 403 BAD_ORIGIN。将内外端口统一为 **8765** 后，Mac 和 iPhone 都可正常点歌。

<img src="docs/screenshots/03-origin-debug-redacted.png" alt="浏览器开发者工具定位 403 错误，已脱敏" width="640">

手机与 Mac 需要连接同一可信局域网。使用启动器生成的新二维码，而不是模拟器原始二维码。不要将点歌端口暴露到公网。

## 04｜一键启动与自动生成二维码

下载或克隆仓库，在仓库根目录执行：

```sh
chmod +x scripts/Start_KTV.command
./scripts/Start_KTV.command
```

模拟器名称不同时：

```sh
KTV_AVD=Your_AVD ./scripts/Start_KTV.command
```

脚本会显示电脑及手机访问地址，自动打开电脑点歌网页。安装 qrencode 后，还会生成手机点歌二维码。唱歌期间保持 Terminal 打开，结束时按 Ctrl+C。

<img src="docs/screenshots/04-launcher-success-redacted.png" alt="个人原型一键启动成功，已脱敏" width="680">

<img src="docs/screenshots/05-qr-and-browser-script.png" alt="个人原型二维码和浏览器自动化代码" width="680">

以上截图来自已实测的个人原型，并非对当前公开版脚本重新执行的结果。其他配置及排查步骤见[安装指南](docs/installation.md)和[常见问题](docs/troubleshooting.md)。

## 05｜封装成专属 Mac App

打开 Mac 自带的 Automator，创建 Application，添加 Run AppleScript，调用启动脚本。保存到 Applications，再换上专属图标，即可从应用程序列表或 Dock 启动。

<img src="docs/screenshots/06-automator-app-save.png" alt="Automator 保存 Luna KTV 应用程序" width="680">

完整 AppleScript、图标替换及清理桌面的步骤见 [Mac App 封装教程](docs/macos-app-setup.md)。

## 06｜更换专属 App 图标

1. 准备一张正方形、透明背景的 PNG 图片。
2. 使用 Mac 自带的 Preview（预览）打开图片，按 **Command+A** 全选，再按 **Command+C** 复制。
3. 打开 Finder，进入 Applications（应用程序），选中 **Luna KTV.app**。
4. 按 **Command+I** 打开 Get Info（显示简介）。
5. 点击简介窗口左上角的小应用图标，注意不是下方的大预览图。
6. 按 **Command+V** 粘贴，完成图标替换。
7. 关闭简介窗口，可将 App 拖入 Dock。如果 Dock 仍显示旧图标，可移除快捷方式后重新添加。

如果想恢复默认图标，选中简介窗口左上角的小图标，再按 Delete 即可。

<img src="docs/screenshots/07-final-app.png" alt="更换专属图标后的 Luna KTV 成品" width="260">

这张截图展示的是最终 App 效果，并非独立的透明背景图标文件。也可以使用自己喜欢的图片作为图标。

## 测试状态

个人原型已在 Apple Silicon Mac 和 Android 14 上验证音视频播放、蓝牙K歌话筒输出、电脑网页点歌及 iPhone 无线点歌。公开版新增设备识别、启动超时、路径配置和退出清理逻辑，尚需 macOS 实机完整回归。Intel Mac、其他 Android 版本及其他网络环境尚未验证。

## 安全、版权及许可

本仓库只包含独立启动代码和文档，不包含 APK、歌曲、MV 或曲库。感谢[麦动 KTV 原项目](https://github.com/ktv668899/maidong-ktv)作者。请自行获取 APK，遵守原项目条款，并仅使用有权访问的内容。

本仓库 MIT 许可仅适用于独立启动代码和文档，不涉及原项目及第三方音乐版权。

仅在可信私有局域网使用，局域网内其他设备可能可以访问点歌服务；绑定私有 IP 不等于身份认证。不要暴露端口至公网。

教程截图均来自个人实际搭建过程，相关图片经过裁剪或隐私脱敏处理。
