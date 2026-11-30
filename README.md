# 银河麒麟 V10 SP1 (x64) 专版 ArtCraft 家族全系列自动化构建与发布

本项目专为**国芯电脑 / 银河麒麟桌面与服务器操作系统 V10 SP1 (x64/x86_64)** 定制，通过 GitHub Actions 每天凌晨 02:23 自动拉取上游最新源码，编译并打包发布最新版的 **PdfCraft**、**PhotoCraft** 及整个 **ArtCraft 创作家族软件**。

---

## 🌟 核心特性与兼容性保证

1. **深度适配银河麒麟 V10 SP1 底层 C 库 (GLIBC 2.31 / 2.28 兼容)**:
   - 彻底解决高版本 Linux 系统（如 Ubuntu 22.04/24.04）编译出的二进制在银河麒麟上运行时报 `version 'GLIBC_2.32 / GLIBC_2.34' not found` 的致命兼容性问题。
   - 采用严格对齐麒麟底层 C 库版本的 Ubuntu 20.04 容器进行编译构建。

2. **智能上游最新版本动态获知**:
   - 优先通过 GitHub Releases API 检索上游官方最新语义化版本 Tag（如 `v0.19.0`, `v0.21.0` 等）。
   - 若上游未发布 Release，则自动拉取 Git Tags 提取最新发布版本，或深入解析根目录及 Workspace `Cargo.toml` 版本字段。
   - 记录上游 Git Commit Short SHA，确保交付产物版本精确可溯源。

3. **不得遗漏任何功能 (`--all-features`)**:
   - 包含桌面图形界面应用及全功能命令行/后台自动化工具（如 `pdfcraft-cli`, `photocraft-cli`）。
   - 完整支持 PSD/PSB 无损图层编辑、GPU 加速画布渲染、PDF 编辑/拆分/合并/签名全流程。

4. **完整多语言界面可选 (原生内置简体中文)**:
   - 强制集成上游 `storytold/craft-i18n` 多语言词典体系 (`CRAFT_I18N_REQUIRED=1`)。
   - 原生支持在界面首选项中自由切换**简体中文 (zh-CN)**、繁体中文 (zh-TW)、英语等语言。

5. **完整汉字与 CJK 字库内嵌**:
   - 强制集成上游 `storytold/craft-fonts` 字体库 (`CRAFT_FONTS_REQUIRED=1`)。
   - 完美渲染中文字符、特殊符号排版及 Emoji，无需用户额外配置字体支持。

6. **全格式交付**:
   - **`.deb` 安装包**: 银河麒麟原生格式，支持双击安装，自动配置中文桌面快捷方式与分类。
   - **`.AppImage` 免安装版**: 内置 Type 2 Runtime，规范 `.DirIcon`，赋予执行权限即可直接运行。
   - **`.tar.gz` 绿色解压版**: 包含独立运行脚本 `run.sh`，即解即用。
   - **`SHA256SUMS.txt`**: 完整性校验文件。

---

## 🧩 支持的 ArtCraft 预设软件列表

脚本已全面内置以下 ArtCraft 家族软件预设，无需繁琐配置：

| 标识 (Target) | 软件名称 | 中文通用名 | 核心功能 |
| :--- | :--- | :--- | :--- |
| `pdfcraft` | **PdfCraft** | PDF阅读与编辑器 | 本地极速 PDF 阅读、编辑、拆分、合并与数字签署 |
| `photocraft` | **PhotoCraft** | 专业图像编辑器 | 纯 Rust 打造的 Photoshop 级无损图层修图与设计 |
| `cadcraft` | **CadCraft** | 计算机辅助设计 (CAD) | 跨平台高性能现代三维与工程二维 CAD 制图 |
| `soundcraft` | **SoundCraft** | 专业音频工作站 | 高保真多轨音频编辑、音效滤镜与录音制作 |
| `filmcraft` | **FilmCraft** | 专业视频剪辑与后期 | 非线性视频时间线剪辑、特效合成与调色渲染 |
| `wordcraft` | **WordCraft** | 富文本排版与文档写作 | 现代化富文本排版、结构化写作与多格式转换 |
| `deckcraft` | **DeckCraft** | 幻灯片与交互演示工具 | 现代化演说文稿设计制作工具 |
| `vectorcraft` | **VectorCraft** | 专业矢量图设计工具 | 纯 Rust 打造的高性能矢量插画与平面设计 (SVG原生) |
| `artcraft` | **ArtCraft** | 创作套件启动器 | ArtCraft 开源数字创作套件中心统一平台 |

---

## 🚀 如何很方便地编译或添加其他软件？

### 方式 1：在 GitHub Actions 界面直接选择 (最简单)
进入仓库的 **Actions** -> 选择 **Build ArtCraft Suite for Kylin Linux V10 SP1 (x64)** -> 点击 **Run workflow**：
在 **要构建的软件列表** 输入框中，输入你想编译的软件名称（以空格分隔），例如：
```text
pdfcraft photocraft cadcraft soundcraft
```
点击确定，即可一次性编译发布你选定的所有软件！

### 方式 2：修改默认编译列表
打开 `scripts/build-kylin.sh`，在开头的参数解析位置，或者 `.github/workflows/build.yml` 中修改 `default` 值：
```bash
# 默认构建应用列表：
TARGETS=("pdfcraft" "photocraft" "cadcraft")
```

### 方式 3：扩展全新的软件
如果今后想加入任何全新的软件，只需在 `scripts/build-kylin.sh` 的 `get_app_config` 函数中新增一个预设块（约 10 行），例如：
```bash
        mycraft)
            APP_NAME="MyCraft"
            APP_REPO="storytold/mycraft"
            APP_BIN="mycraft"
            APP_CLI_BIN="mycraft-cli"
            CARGO_PACKAGES="-p mycraft -p mycraft-cli"
            APP_CATEGORIES="Office;Graphics;"
            APP_GENERIC_NAME_ZH="我的创作工具"
            APP_COMMENT_ZH="纯Rust开发的新型创作工具"
            APP_MIMES="application/x-mycraft;"
            APP_COLOR="#673AB7" # 自定义主题色
            ;;
```
添加后，通用的流水线将自动负责克隆、拉取字体、解析版本、编译、制作 deb / AppImage / tar.gz 及生成说明文档。

---

## ⏰ 定时与触发机制

- **定时构建**: 每天北京时间 **02:23 (CST)** 自动触发（对应 GitHub Actions UTC 时间 `18:23`，Cron 表达式: `23 18 * * *`）。
- **手动触发**: 在 GitHub Actions 页面随时点击 `Run workflow` 触发。

---

## 💻 银河麒麟电脑安装与运行

### 方式一：`.deb` 安装（推荐）
```bash
# 安装本次发布的 deb 包：
sudo dpkg -i *.deb

# 如遇到缺少的系统运行库，执行自动依赖修复：
sudo apt-get install -f -y
```
安装完成后，可在“开始菜单”相应分类中点击图标直接启动。

### 方式二：`.AppImage` 便携版
```bash
chmod +x *.AppImage
./PdfCraft-*-x86_64.AppImage
./PhotoCraft-*-x86_64.AppImage
```

### 方式三：`.tar.gz` 绿色便携版
```bash
tar -xzf <软件名>-*.tar.gz
cd <软件名>
./run.sh
```

---

## 📜 开源协议与声明

- **上游版权归属**：本项目编译的 PdfCraft、PhotoCraft 及 ArtCraft 家族系列软件均来源于开源社区 [storytold](https://github.com/storytold)，分别遵循其原仓库的 **Apache-2.0 / MIT** 开源许可证（内嵌字体资产 `craft-fonts` 遵循 **OFL-1.1** 开源字体协议）。
- **非官方构建声明**：本仓库为个人/社区维护的**非官方**自动化构建脚本仓库，仅用于提供针对银河麒麟操作系统 V10 SP1 (x64) 及国产显卡环境的兼容性编译打包与分发，与上游官方团队无直接隶属关系。

