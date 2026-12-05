# Luna KTV：麦动 KTV macOS 启动器

这是一个独立的 macOS 自动化启动器，不是麦动 KTV 官方客户端，也不包含原项目 APK、歌曲、MV 或曲库。

原项目：[maidong-ktv](https://github.com/ktv668899/maidong-ktv)。

## 功能

- 自动启动 Android TV 模拟器和已安装的麦动应用
- 自动检测 Android 启动及网页服务状态
- ADB 与 socat 局域网转发，统一使用 8765 端口
- 自动打开电脑点歌网页，显示手机访问地址及二维码
- Ctrl+C 停止服务，并关闭本次脚本启动的模拟器（不关闭原本已运行的模拟器）

## 快速开始

1. 安装 [Android Studio](https://developer.android.com/studio)，创建名为 Luna_KTV 的 Android TV ARM64 模拟器。个人原型实测 Android 14 / API 34，Apple Silicon Mac。
2. 从[原项目 Releases](https://github.com/ktv668899/maidong-ktv/releases)获取 APK，核实来源，安装到模拟器，完成首次初始化。
3. 在 Mac 终端执行 `brew install socat qrencode`（二维码工具可选）。
4. 下载本仓库，在仓库目录执行：

```sh
chmod +x scripts/Start_KTV.command
./scripts/Start_KTV.command
```

模拟器名称不同可通过 `KTV_AVD=Your_AVD ./scripts/Start_KTV.command` 指定。手机与 Mac 连接同一可信局域网，扫描终端显示的新二维码，不使用模拟器原始二维码。

详见[安装](docs/installation.md)、[常见问题](docs/troubleshooting.md)、[封装 Mac App](docs/macos-app-setup.md)。

## 安全及版权

只在可信局域网使用，不进行公网端口映射。局域网内的其他设备可能能够访问点歌服务；不应将其视为认证或隔离机制。请核实 APK 来源与原项目使用条款，使用你有权访问的内容。本仓库 MIT 许可仅适用于自己的启动代码和文档，不涉及原项目及第三方音乐版权。

个人原型功能已实测；公开版增加了设备识别、超时及清理逻辑，仍需在 macOS 实机进行完整回归。其他 Mac 和 Android 版本尚未验证。
