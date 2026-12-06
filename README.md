# mac 版奶龙桌宠

这个文件夹包含构建 macOS 版奶龙桌宠所需的源码、脚本和角色图片。适用于 macOS 12 或更新版本；构建出的 App 同时支持 Apple 芯片和 Intel Mac。

## 在 Mac 上直接构建

1. 安装 Xcode Command Line Tools。在 Mac 的「终端」运行：

   ```sh
   xcode-select --install
   ```

   按弹出的提示完成安装。无需安装完整 Xcode。

2. 将整个「mac版奶龙桌宠」文件夹复制到 Mac。

3. 在「终端」进入这个文件夹，运行：

   ```sh
   bash build.sh
   open Nailong-macOS.app
   ```

## 通过 GitHub 云端构建

把本文件夹中的**所有内容**上传到一个 GitHub 仓库的根目录（包括隐藏的 `.github` 文件夹），然后在仓库的 Actions 页面运行「Build macOS app」。构建成功后，从该次运行的 Artifacts 下载 `Nailong-macOS.zip`。下载产物保留 14 天。

## 使用方式

左键点击奶龙播放大笑，按住并拖动可移动；右键打开菜单，可切换动作、自由散步、睡觉、尺寸和文字气泡。首次打开未签名 App 时，若 macOS 提示无法验证开发者，请在 Finder 中对 App 点按右键并选择「打开」。

`assets` 只包含 Mac 版本需要的图像资源；Windows 原版程序和开发文件不在此文件夹中。
