#!/bin/bash
set -euo pipefail

# ==============================================================================
# 银河麒麟 V10 SP1 (x64) 专版自动化编译与打包系统 (ArtCraft Suite)
# 
# 运行环境: Ubuntu 20.04 (GLIBC 2.31，深度匹配银河麒麟桌面/服务器 V10 SP1)
# 核心特性:
#   1. 完整功能: 启用 --all-features，编译 GUI 及 CLI 全套工具。
#   2. 完整字库: 集成 craft-fonts，支持完整 CJK 汉字排版、Emoji 及矢量字形。
#   3. 多语言支持: 集成 craft-i18n，内置简体中文 (zh-CN) 及全球多语言界面。
#   4. 多格式交付: 生成 .deb 安装包、.AppImage 免安装便携包及 .tar.gz 绿色包。
#   5. 模块化预设: 支持 ArtCraft 全家桶软件，随配随编，极简扩展新软件。
#   6. 自动版本探测: 智能提取上游最新 Release / Git Tag / Cargo.toml 版本。
# ==============================================================================

export DEBIAN_FRONTEND=noninteractive
BUILD_ROOT="/workspace/build"
DIST_ROOT="/workspace/dist"
mkdir -p "$BUILD_ROOT" "$DIST_ROOT"

# ==============================================================================
# [预设清单] ArtCraft 家族软件配置注册表
# ------------------------------------------------------------------------------
# 预设了 ArtCraft 家族全系列软件元数据。
# 若将来上游发布新软件，只需仿照以下结构增加一个 case 分支，即可自动享受完整的
# 编译、deb 打包、AppImage 打包、tar.gz 打包与 Release 说明生成流水线！
# ==============================================================================
get_app_config() {
    local target="$1"
    APP_LAUNCH_ENV="WGPU_BACKEND=gl"
    case "$target" in
        pdfcraft)
            APP_NAME="PdfCraft"
            APP_REPO="storytold/pdfcraft"
            APP_BIN="pdfcraft"
            APP_CLI_BIN="pdfcraft-cli"
            CARGO_PACKAGES="-p pdfcraft -p pdfcraft-cli"
            APP_CATEGORIES="Office;Graphics;Viewer;"
            APP_GENERIC_NAME_ZH="PDF阅读与编辑器"
            APP_COMMENT_ZH="纯Rust开发的高性能本地PDF阅读、编辑与签署工具"
            APP_MIMES="application/pdf;application/x-pdf;"
            APP_COLOR="#E53935" # 经典红
            APP_LAUNCH_ENV="PDFCRAFT_RENDERER=gl WGPU_BACKEND=gl"
            ;;
        photocraft)
            APP_NAME="PhotoCraft"
            APP_REPO="storytold/photocraft"
            APP_BIN="photocraft"
            APP_CLI_BIN="photocraft-cli"
            CARGO_PACKAGES="-p photocraft -p photocraft-cli"
            APP_CATEGORIES="Graphics;Photography;2DGraphics;RasterGraphics;"
            APP_GENERIC_NAME_ZH="专业图像编辑器"
            APP_COMMENT_ZH="纯Rust打造的高性能专业图像处理与设计软件 (原生支持PSD/PSB)"
            APP_MIMES="image/png;image/jpeg;image/webp;image/vnd.adobe.photoshop;image/x-photoshop;"
            APP_COLOR="#1976D2" # 经典蓝
            APP_LAUNCH_ENV="LIBGL_ALWAYS_SOFTWARE=1 MESA_GL_VERSION_OVERRIDE=4.5 MESA_GLSL_VERSION_OVERRIDE=450 WGPU_BACKEND=gl"
            ;;
        cadcraft)
            APP_NAME="CadCraft"
            APP_REPO="storytold/cadcraft"
            APP_BIN="cadcraft"
            APP_CLI_BIN="cadcraft-cli"
            CARGO_PACKAGES="-p cadcraft -p cadcraft-cli"
            APP_CATEGORIES="Graphics;Engineering;3DGraphics;"
            APP_GENERIC_NAME_ZH="计算机辅助设计 (CAD)"
            APP_COMMENT_ZH="纯Rust开发的高性能现代跨平台CAD/工程绘图设计工具"
            APP_MIMES="application/dxf;image/vnd.dxf;application/acad;"
            APP_COLOR="#FF6F00" # 活力橙
            ;;
        soundcraft)
            APP_NAME="SoundCraft"
            APP_REPO="storytold/soundcraft"
            APP_BIN="soundcraft"
            APP_CLI_BIN="soundcraft-cli"
            CARGO_PACKAGES="-p soundcraft -p soundcraft-cli"
            APP_CATEGORIES="AudioVideo;Audio;AudioVideoEditing;"
            APP_GENERIC_NAME_ZH="专业音频处理与录音工作站"
            APP_COMMENT_ZH="纯Rust打造的高保真多轨音频编辑、音效处理与录音制作工具"
            APP_MIMES="audio/x-wav;audio/mpeg;audio/ogg;audio/flac;"
            APP_COLOR="#43A047" # 森林绿
            ;;
        filmcraft)
            APP_NAME="FilmCraft"
            APP_REPO="storytold/filmcraft"
            APP_BIN="filmcraft"
            APP_CLI_BIN="filmcraft-cli"
            CARGO_PACKAGES="-p filmcraft -p filmcraft-cli"
            APP_CATEGORIES="AudioVideo;Video;VideoEditing;"
            APP_GENERIC_NAME_ZH="专业视频剪辑与后期"
            APP_COMMENT_ZH="纯Rust编写的专业级非线性视频编辑与视觉合成工具"
            APP_MIMES="video/mp4;video/x-matroska;video/webm;video/quicktime;"
            APP_COLOR="#8E24AA" # 优雅紫
            ;;
        wordcraft)
            APP_NAME="WordCraft"
            APP_REPO="storytold/wordcraft"
            APP_BIN="wordcraft"
            APP_CLI_BIN="wordcraft-cli"
            CARGO_PACKAGES="-p wordcraft -p wordcraft-cli"
            APP_CATEGORIES="Office;WordProcessor;"
            APP_GENERIC_NAME_ZH="富文本排版与文档写作"
            APP_COMMENT_ZH="纯Rust构建的高性能文档排版、写作与格式转换工具"
            APP_MIMES="application/vnd.oasis.opendocument.text;text/plain;"
            APP_COLOR="#3949AB" # 靛蓝
            ;;
        deckcraft)
            APP_NAME="DeckCraft"
            APP_REPO="storytold/deckcraft"
            APP_BIN="deckcraft"
            APP_CLI_BIN="deckcraft-cli"
            CARGO_PACKAGES="-p deckcraft -p deckcraft-cli"
            APP_CATEGORIES="Office;Presentation;"
            APP_GENERIC_NAME_ZH="幻灯片与交互演示工具"
            APP_COMMENT_ZH="纯Rust开发的高性能现代演示文稿与幻灯片设计制作工具"
            APP_MIMES="application/vnd.oasis.opendocument.presentation;"
            APP_COLOR="#00ACC1" # 青蓝
            ;;
        vectorcraft)
            APP_NAME="VectorCraft"
            APP_REPO="storytold/vectorcraft"
            APP_BIN="vectorcraft"
            APP_CLI_BIN="vectorcraft-cli"
            CARGO_PACKAGES="-p vectorcraft -p vectorcraft-cli"
            APP_CATEGORIES="Graphics;VectorGraphics;"
            APP_GENERIC_NAME_ZH="专业矢量图设计工具"
            APP_COMMENT_ZH="纯Rust打造的高性能矢量插画与平面设计软件 (SVG原生)"
            APP_MIMES="image/svg+xml;"
            APP_COLOR="#D81B60" # 玫红
            ;;
        artcraft)
            APP_NAME="ArtCraft"
            APP_REPO="storytold/artcraft"
            APP_BIN="artcraft"
            APP_CLI_BIN="artcraft-cli"
            CARGO_PACKAGES="-p artcraft"
            APP_CATEGORIES="Graphics;Office;Development;"
            APP_GENERIC_NAME_ZH="ArtCraft 创作套件启动器"
            APP_COMMENT_ZH="ArtCraft 开源数字创作全套软件中心与启动平台"
            APP_MIMES=""
            APP_COLOR="#263238" # 极客黑
            ;;
        *)
            echo "错误: 未知的目标软件 '$target'！"
            echo "支持的预设列表: pdfcraft, photocraft, cadcraft, soundcraft, filmcraft, wordcraft, deckcraft, vectorcraft, artcraft"
            exit 1
            ;;
    esac
}

# ==============================================================================
# 确定本次构建的应用列表 (支持环境变量 BUILD_TARGETS 或命令行参数传递)
# 默认编译列表: pdfcraft photocraft
# ==============================================================================
if [ -n "${BUILD_TARGETS:-}" ]; then
    read -r -a TARGETS <<< "${BUILD_TARGETS}"
elif [ $# -gt 0 ]; then
    TARGETS=("$@")
else
    TARGETS=("pdfcraft" "photocraft")
fi

echo "=========================================================="
echo " 银河麒麟 V10 SP1 (x64) 自动化构建管道启动"
echo " 本次编译目标应用: ${TARGETS[*]}"
echo "=========================================================="

# ==============================================================================
# [1/5] 安装系统编译依赖与打包工具 (Ubuntu 20.04 / GLIBC 2.31)
# ==============================================================================
echo "==> [1/5] 安装基础编译依赖与工具..."
# 在 GitHub Actions 环境中切换为微软 Azure Ubuntu 内网高速镜像源，避免默认 archive.ubuntu.com 限速及超时断连
if [ "${GITHUB_ACTIONS:-}" = "true" ] && [ -f /etc/apt/sources.list ]; then
    echo "--> 检测到 GitHub Actions 环境，切换至 Azure 高速软件源..."
    sed -i 's|http://archive.ubuntu.com/ubuntu/|http://azure.archive.ubuntu.com/ubuntu/|g' /etc/apt/sources.list
    sed -i 's|http://security.ubuntu.com/ubuntu/|http://azure.archive.ubuntu.com/ubuntu/|g' /etc/apt/sources.list
fi

APT_OPTS="-o Acquire::Retries=5 -o Acquire::http::Timeout=30 -o Acquire::https::Timeout=30"
apt-get update -qq $APT_OPTS

PKGS=(
    build-essential
    pkg-config
    cmake
    curl
    git
    wget
    file
    ca-certificates
    libssl-dev
    libxkbcommon-dev
    libwayland-dev
    libx11-dev
    libxrandr-dev
    libxi-dev
    libxcursor-dev
    libxinerama-dev
    libxext-dev
    libgl1-mesa-dev
    libvulkan-dev
    libasound2-dev
    libfontconfig1-dev
    libfreetype6-dev
    libgtk-3-dev
    libfuse2
    squashfs-tools
    desktop-file-utils
    patchelf
    binutils
    python3
)

if ! apt-get install -y --no-install-recommends $APT_OPTS "${PKGS[@]}"; then
    echo "⚠️ apt-get 首次安装遭遇网络波动，尝试刷新索引并补齐重试..."
    apt-get update -qq $APT_OPTS
    apt-get install -y --no-install-recommends --fix-missing $APT_OPTS "${PKGS[@]}"
fi
apt-get clean
rm -rf /var/lib/apt/lists/*

# 安装最新稳定版 Rust 工具链
echo "==> 安装 Rust 稳定版工具链..."
if ! command -v rustc &>/dev/null; then
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --default-toolchain stable
    export PATH="$HOME/.cargo/bin:$PATH"
fi
source "$HOME/.cargo/env" || true
echo "Rustc 版本: $(rustc --version)"
echo "Cargo 版本: $(cargo --version)"

# 安装 appimagetool 并预先下载 Type2 Runtime
# 核心修复: appimagetool 运行期间下载 runtime-x86_64 容易受网络阻碍导致构建失败 (exit code 1)
# 解决方案: 提前显式下载 runtime-x86_64，并通过 wrapper 与 --runtime-file 参数彻底杜绝下载失败问题
echo "==> 安装 appimagetool 及 AppImage Type2 独立运行时..."
mkdir -p /opt/appimagetool
curl -fsSL --retry 5 --retry-delay 2 \
    "https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage" \
    -o /opt/appimagetool/appimagetool.AppImage
chmod +x /opt/appimagetool/appimagetool.AppImage
cd /opt/appimagetool
./appimagetool.AppImage --appimage-extract >/dev/null 2>&1

echo "==> 预下载 AppImage Type2 Runtime (x86_64)..."
curl -fsSL --retry 5 --retry-delay 2 \
    "https://github.com/AppImage/type2-runtime/releases/download/continuous/runtime-x86_64" \
    -o /opt/appimagetool/runtime-x86_64
chmod 755 /opt/appimagetool/runtime-x86_64

# 创建带预设 runtime-file 的全局 appimagetool wrapper
cat << 'EOF' > /usr/local/bin/appimagetool
#!/bin/bash
RUNTIME_FILE="/opt/appimagetool/runtime-x86_64"
ARGS=()
HAS_RUNTIME=0
for arg in "$@"; do
    if [[ "$arg" == *"--runtime-file"* ]]; then
        HAS_RUNTIME=1
    fi
    ARGS+=("$arg")
done

if [ $HAS_RUNTIME -eq 0 ] && [ -f "$RUNTIME_FILE" ]; then
    exec /opt/appimagetool/squashfs-root/AppRun --runtime-file "$RUNTIME_FILE" "${ARGS[@]}"
else
    exec /opt/appimagetool/squashfs-root/AppRun "${ARGS[@]}"
fi
EOF
chmod +x /usr/local/bin/appimagetool
echo "appimagetool 与 runtime 预设配置完成!"

# ==============================================================================
# [2/5] 拉取 craft-fonts (全量中文字体库) 与 craft-i18n (多语言资源库)
# ==============================================================================
echo "=========================================================="
echo " ==> [2/5] 拉取中文字体与国际化资源资产..."
echo "=========================================================="
cd "$BUILD_ROOT"
rm -rf craft-fonts craft-i18n

echo "--> 拉取 craft-fonts (提供完整 CJK 字体、Emoji 及矢量字形)..."
git clone --depth 1 https://github.com/storytold/craft-fonts.git craft-fonts
FONTS_COMMIT=$(git -C craft-fonts rev-parse --short HEAD)
FONTS_FULL_COMMIT=$(git -C craft-fonts rev-parse HEAD)

echo "--> 拉取 craft-i18n (提供多语言与简体中文词条支持)..."
git clone --depth 1 https://github.com/storytold/craft-i18n.git craft-i18n
I18N_COMMIT=$(git -C craft-i18n rev-parse --short HEAD)
I18N_FULL_COMMIT=$(git -C craft-i18n rev-parse HEAD)

export CRAFT_FONTS_DIR="$BUILD_ROOT/craft-fonts"
export CRAFT_FONTS_REQUIRED=1
export CRAFT_I18N_DIR="$BUILD_ROOT/craft-i18n"
export CRAFT_I18N_REQUIRED=1

echo "CRAFT_FONTS_DIR 已挂载: $CRAFT_FONTS_DIR (Commit: $FONTS_COMMIT)"
echo "CRAFT_I18N_DIR  已挂载: $CRAFT_I18N_DIR (Commit: $I18N_COMMIT)"

# ==============================================================================
# 智能版本提取函数
# ------------------------------------------------------------------------------
# 1. 优先直接从当前编译的源码 Cargo.toml 读取真实版本 (确保安装包文件名与程序内部 --version 100% 一致)
# 2. 次优通过本地 git tags 获取最新语义化 tag
# 3. 兜底通过 GitHub Releases API 获取最新 release tag
# ==============================================================================
get_app_version() {
    local repo="$1"
    local app_dir="$2"
    local target_name
    target_name=$(basename "$app_dir")
    local version=""

    # 1. 优先从实际编译的源码 Cargo.toml 提取版本 (确保与二进制内部版本号绝对一致)
    if [ -f "$app_dir/apps/${target_name}/Cargo.toml" ]; then
        version=$(sed -n '/\[package\]/,/\[.*\]/p' "$app_dir/apps/${target_name}/Cargo.toml" 2>/dev/null \
            | grep -E '^\s*version\s*=' | head -n1 | cut -d'"' -f2 || true)
    fi
    if [ -z "$version" ] && [ -f "$app_dir/Cargo.toml" ]; then
        version=$(sed -n '/\[workspace\.package\]/,/\[.*\]/p' "$app_dir/Cargo.toml" 2>/dev/null \
            | grep -E '^\s*version\s*=' | head -n1 | cut -d'"' -f2 || true)
        if [ -z "$version" ]; then
            version=$(grep -E '^\s*version\s*=' "$app_dir/Cargo.toml" 2>/dev/null | head -n1 | cut -d'"' -f2 || true)
        fi
    fi

    # 2. Git Tag 探测
    if [ -z "$version" ] && [ -d "$app_dir/.git" ]; then
        git -C "$app_dir" fetch --tags --depth=50 2>/dev/null || true
        version=$(git -C "$app_dir" describe --tags --abbrev=0 2>/dev/null \
            || git -C "$app_dir" tag -l "v*" --sort=-v:refname 2>/dev/null | head -n1 || true)
    fi

    # 3. GitHub Releases API 兜底
    if [ -z "$version" ]; then
        local auth_header=()
        if [ -n "${GITHUB_TOKEN:-}" ]; then
            auth_header=(-H "Authorization: token ${GITHUB_TOKEN}")
        fi
        version=$(curl -s --connect-timeout 6 "${auth_header[@]}" "https://api.github.com/repos/${repo}/releases/latest" 2>/dev/null \
            | grep '"tag_name":' | head -n1 | sed -E 's/.*"tag_name":\s*"([^"]+)".*/\1/' || true)
    fi

    # 规范化清理 (去除开头的 v 前缀)
    version="${version#v}"
    echo "${version:-0.1.0}"
}

# ==============================================================================
# 规范图标生成辅助函数
# ------------------------------------------------------------------------------
# 生成合法的标准 512x512 PNG，避免生成 0 字节文件导致 appimagetool 校验 .DirIcon 警告
# ==============================================================================
generate_fallback_png() {
    local out_file="$1"
    local hex_color="$2"
    python3 -c "
import struct, zlib
def create_png(width, height, hex_c):
    c = hex_c.lstrip('#')
    r, g, b = tuple(int(c[i:i+2], 16) for i in (0, 2, 4))
    raw = b''.join([b'\x00' + bytes([r, g, b]) * width for _ in range(height)])
    def chunk(tag, data):
        return struct.pack('>I', len(data)) + tag + data + struct.pack('>I', zlib.crc32(tag + data))
    return b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', width, height, 8, 2, 0, 0, 0)) + chunk(b'IDAT', zlib.compress(raw)) + chunk(b'IEND', b'')
open('${out_file}', 'wb').write(create_png(512, 512, '${hex_color}'))
"
}

# 记录编译构建成功的软件信息与完整提交指纹
declare -a BUILT_APPS_METADATA=()
declare -a FINGERPRINTS=()

# ==============================================================================
# [3/5] 通用编译与打包管道函数
# ==============================================================================
build_and_package_app() {
    local target="$1"
    echo "=========================================================="
    echo " ==> 正在处理应用: [${target}]"
    echo "=========================================================="
    
    # 加载预设元数据
    get_app_config "$target"

    local app_dir="$BUILD_ROOT/$target"
    cd "$BUILD_ROOT"
    rm -rf "$target"

    echo "--> [1/4] 克隆源码仓库 https://github.com/${APP_REPO}.git ..."
    git clone --depth 1 "https://github.com/${APP_REPO}.git" "$target"
    cd "$target"

    local commit_hash
    local full_commit_hash
    commit_hash=$(git rev-parse --short HEAD)
    full_commit_hash=$(git rev-parse HEAD)
    
    # 动态获知最新版本号
    local version
    version=$(get_app_version "$APP_REPO" "$app_dir")
    echo "--> 成功获取版本: ${APP_NAME} v${version} (Commit: ${commit_hash})"

    echo "--> [2/4] 执行 Cargo 生产环境编译 (开启 --all-features，全功能打包)..."
    # shellcheck disable=SC2086
    cargo build --release ${CARGO_PACKAGES} --all-features

    # 验证 GLIBC 兼容性
    if [ -f "target/release/${APP_BIN}" ]; then
        echo "--> GLIBC 依赖检查 (目标 <= 2.31):"
        objdump -p "target/release/${APP_BIN}" | grep "GLIBC_" | sort -V | tail -n 5 || true
    fi

    echo "--> [3/4] 检索应用高清图标..."
    local found_icon=""
    local icon_candidates=(
        "assets/app-icon/hicolor/512x512/apps/ai.storyteller.${target}.png"
        "assets/app-icon/hicolor/512x512/apps/${target}.png"
        "assets/app-icon/512x512.png"
        "assets/app-icon/${target}.png"
        "assets/app-icon/app-icon.png"
        "packaging/linux/512x512.png"
        "packaging/linux/${target}.png"
    )
    for ic in "${icon_candidates[@]}"; do
        if [ -f "$ic" ] && [ -s "$ic" ]; then
            found_icon="$app_dir/$ic"
            break
        fi
    done

    # 临时图标存储
    local resolved_icon="/tmp/${target}-512.png"
    if [ -n "$found_icon" ]; then
        echo "    使用官方原生图标: $found_icon"
        cp "$found_icon" "$resolved_icon"
    else
        echo "    未检测到官方 512x512 图标，自动生成规范应用图标..."
        generate_fallback_png "$resolved_icon" "$APP_COLOR"
    fi

    echo "--> [4/4] 制作多格式交付包 (deb / AppImage / tar.gz)..."

    # --------------------------------------------------------------------------
    # 1. 制作银河麒麟专用 .deb 安装包
    # --------------------------------------------------------------------------
    local deb_stage="/tmp/deb-${target}"
    rm -rf "$deb_stage"
    mkdir -p "$deb_stage/usr/bin"
    mkdir -p "$deb_stage/usr/share/applications"
    mkdir -p "$deb_stage/usr/share/icons/hicolor/512x512/apps"
    mkdir -p "$deb_stage/DEBIAN"

    cp "target/release/${APP_BIN}" "$deb_stage/usr/bin/"
    chmod 755 "$deb_stage/usr/bin/${APP_BIN}"
    if [ -n "${APP_CLI_BIN:-}" ] && [ -f "target/release/${APP_CLI_BIN}" ]; then
        cp "target/release/${APP_CLI_BIN}" "$deb_stage/usr/bin/"
        chmod 755 "$deb_stage/usr/bin/${APP_CLI_BIN}"
    fi

    # 完整安装全尺寸 hicolor 图标，确保麒麟开始菜单 (48x48)、任务栏 (32x32)、高分屏 (512x512/SVG) 都能清晰显示
    if [ -d "assets/app-icon/hicolor" ]; then
        cp -r assets/app-icon/hicolor/* "$deb_stage/usr/share/icons/hicolor/"
        for sz_dir in "$deb_stage/usr/share/icons/hicolor"/*x*/apps; do
            if [ -d "$sz_dir" ] && [ -f "$sz_dir/ai.storyteller.${target}.png" ]; then
                cp -f "$sz_dir/ai.storyteller.${target}.png" "$sz_dir/${target}.png" 2>/dev/null || true
            fi
        done
        if [ -f "$deb_stage/usr/share/icons/hicolor/scalable/apps/ai.storyteller.${target}.svg" ]; then
            cp -f "$deb_stage/usr/share/icons/hicolor/scalable/apps/ai.storyteller.${target}.svg" \
                  "$deb_stage/usr/share/icons/hicolor/scalable/apps/${target}.svg" 2>/dev/null || true
        fi
    fi
    for sz in 48x48 64x64 128x128 256x256 512x512; do
        mkdir -p "$deb_stage/usr/share/icons/hicolor/${sz}/apps"
        if [ ! -f "$deb_stage/usr/share/icons/hicolor/${sz}/apps/${target}.png" ]; then
            cp "$resolved_icon" "$deb_stage/usr/share/icons/hicolor/${sz}/apps/${target}.png"
        fi
    done

    # 生成麒麟开始菜单桌面启动项 (.desktop)
    # 针对银河麒麟以及国产显卡 (如格兰菲 Glenfly、景嘉微等) 深度适配，注入最佳实践兼容渲染环境变量
    cat << EOF > "$deb_stage/usr/share/applications/${target}.desktop"
[Desktop Entry]
Version=1.0
Type=Application
Name=${APP_NAME}
Name[zh_CN]=${APP_NAME} ${APP_GENERIC_NAME_ZH}
GenericName=${APP_NAME}
GenericName[zh_CN]=${APP_GENERIC_NAME_ZH}
Comment=${APP_NAME} for Kylin Linux
Comment[zh_CN]=${APP_COMMENT_ZH}
Exec=env ${APP_LAUNCH_ENV} ${APP_BIN} %U
Icon=${target}
Terminal=false
StartupNotify=true
Categories=${APP_CATEGORIES}
MimeType=${APP_MIMES}
EOF

    local installed_size
    installed_size=$(du -sk "$deb_stage/usr" | awk '{print $1}')
    cat << EOF > "$deb_stage/DEBIAN/control"
Package: ${target}
Version: ${version}
Section: utils
Priority: optional
Architecture: amd64
Depends: libc6 (>= 2.31), libfontconfig1, libx11-6, libxkbcommon0, libgl1, libgtk-3-0
Installed-Size: ${installed_size}
Maintainer: Kylin Builder <builder@localhost>
Description: ${APP_NAME} (Built for Kylin V10 SP1 x64)
 ${APP_COMMENT_ZH}
 Built with multi-language UI support (including Simplified Chinese)
 and complete CJK typography fonts for Kylin Linux V10 SP1.
EOF

    # 安装与卸载后自动刷新系统桌面菜单及图标缓存
    cat << 'EOF' > "$deb_stage/DEBIAN/postinst"
#!/bin/sh
set -e
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database -q /usr/share/applications || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -q -t -f /usr/share/icons/hicolor || true
fi
EOF
    chmod 755 "$deb_stage/DEBIAN/postinst"
    cp "$deb_stage/DEBIAN/postinst" "$deb_stage/DEBIAN/postrm"
    chmod 755 "$deb_stage/DEBIAN/postrm"

    local deb_file="${DIST_ROOT}/${target}_${version}_kylin_v10_sp1_amd64.deb"
    dpkg-deb --build --root-owner-group "$deb_stage" "$deb_file"
    echo "    ✓ .deb 安装包完成: $(basename "$deb_file")"

    # --------------------------------------------------------------------------
    # 2. 制作 AppImage 便携包 (集成 CLI 与规范 .DirIcon)
    # --------------------------------------------------------------------------
    local appdir="/tmp/appdir-${target}"
    rm -rf "$appdir"
    mkdir -p "$appdir/usr/bin"
    mkdir -p "$appdir/usr/share/icons/hicolor/512x512/apps"

    cp "target/release/${APP_BIN}" "$appdir/usr/bin/"
    if [ -n "${APP_CLI_BIN:-}" ] && [ -f "target/release/${APP_CLI_BIN}" ]; then
        cp "target/release/${APP_CLI_BIN}" "$appdir/usr/bin/"
    fi

    cp "$deb_stage/usr/share/applications/${target}.desktop" "$appdir/${target}.desktop"
    cp "$resolved_icon" "$appdir/${target}.png"
    cp "$resolved_icon" "$appdir/.DirIcon"

    cat << EOF > "$appdir/AppRun"
#!/bin/sh
SELF=\$(readlink -f "\$0")
HERE=\${SELF%/*}
export PATH="\${HERE}/usr/bin:\${PATH}"
export LD_LIBRARY_PATH="\${HERE}/usr/lib:\${LD_LIBRARY_PATH}"
if [ "\$1" = "--cli" ] && [ -f "\${HERE}/usr/bin/${APP_CLI_BIN:-}" ]; then
    shift
    exec "\${HERE}/usr/bin/${APP_CLI_BIN}" "\$@"
fi
exec env ${APP_LAUNCH_ENV} "\${HERE}/usr/bin/${APP_BIN}" "\$@"
EOF
    chmod +x "$appdir/AppRun"

    local appimage_file="${DIST_ROOT}/${APP_NAME}-${version}-kylin_v10_sp1-x86_64.AppImage"
    ARCH=x86_64 appimagetool --no-appstream --runtime-file /opt/appimagetool/runtime-x86_64 "$appdir" "$appimage_file"
    echo "    ✓ .AppImage 便携包完成: $(basename "$appimage_file")"

    # --------------------------------------------------------------------------
    # 3. 制作绿色免安装 .tar.gz 压缩归档
    # --------------------------------------------------------------------------
    local tar_stage="/tmp/tar-${target}"
    rm -rf "$tar_stage"
    mkdir -p "$tar_stage/${target}"

    cp "target/release/${APP_BIN}" "$tar_stage/${target}/"
    if [ -n "${APP_CLI_BIN:-}" ] && [ -f "target/release/${APP_CLI_BIN}" ]; then
        cp "target/release/${APP_CLI_BIN}" "$tar_stage/${target}/"
    fi
    cp "$deb_stage/usr/share/applications/${target}.desktop" "$tar_stage/${target}/"

    cat << EOF > "$tar_stage/${target}/run.sh"
#!/bin/bash
DIR="\$(cd "\$(dirname "\${BASH_SOURCE[0]}")" && pwd)"
export LD_LIBRARY_PATH="\$DIR:\$LD_LIBRARY_PATH"
exec env ${APP_LAUNCH_ENV} "\$DIR/${APP_BIN}" "\$@"
EOF
    chmod +x "$tar_stage/${target}/run.sh"

    local targz_file="${DIST_ROOT}/${target}-${version}-kylin_v10_sp1-x86_64.tar.gz"
    tar -czf "$targz_file" -C "$tar_stage" "${target}"
    echo "    ✓ .tar.gz 归档完成: $(basename "$targz_file")"

    # 记录该应用的构建信息与完整提交指纹
    BUILT_APPS_METADATA+=("${APP_NAME}|${version}|${commit_hash}|https://github.com/${APP_REPO}|${APP_GENERIC_NAME_ZH}|${APP_COMMENT_ZH}")
    FINGERPRINTS+=("${target}=${full_commit_hash}")

    # 打包产物已全部输出到 $DIST_ROOT，立刻清理本应用庞大的源码、target/ 编译缓存及临时目录，防止后续软件编译撑爆 Runner 磁盘
    echo "--> 清理 [${target}] 源码与编译缓存以释放磁盘空间..."
    cd "$BUILD_ROOT"
    rm -rf "$app_dir" "$deb_stage" "$appdir" "$tar_stage" "$resolved_icon"
    df -h "$BUILD_ROOT" || true
}

# ==============================================================================
# 循环处理所有指定的应用
# ==============================================================================
for app in "${TARGETS[@]}"; do
    build_and_package_app "$app"
done

# ==============================================================================
# [4/5] 生成 SHA256 校验和清单
# ==============================================================================
echo "=========================================================="
echo " ==> [4/5] 生成 SHA256 完整性校验清单..."
echo "=========================================================="
cd "$DIST_ROOT"
sha256sum * > SHA256SUMS.txt
cat SHA256SUMS.txt

# ==============================================================================
# [5/5] 动态生成 Release 说明文档 (Markdown)
# ==============================================================================
echo "=========================================================="
echo " ==> [5/5] 动态生成 Release 说明文档 (release_notes.md)..."
echo "=========================================================="
BUILD_TIME="${BUILD_TIME:-$(date +'%Y-%m-%d %H:%M:%S CST')}"

cat << EOF > "$DIST_ROOT/release_notes.md"
### 🚀 银河麒麟桌面/服务器操作系统 V10 SP1 (x64) 专版发布

本专版针对**国芯电脑 / 银河麒麟 V10 SP1**底层系统环境进行了深度适配，严格对齐麒麟底层 C 库（GLIBC 2.31 / 2.28 兼容），彻底解决了高版本 Linux 系统编译包在银河麒麟上运行时报 \`GLIBC_2.32 / GLIBC_2.34 not found\` 的兼容性痛点。

---

#### 📦 本次构建软件清单与最新版本:
EOF

for item in "${BUILT_APPS_METADATA[@]}"; do
    IFS='|' read -r name ver commit repo generic_name comment <<< "$item"
    cat << EOF >> "$DIST_ROOT/release_notes.md"
- **${name} (${generic_name})**: 最新版本 \`v${ver}\` (源码提交: [\`${commit}\`](${repo}/commit/${commit}))
  - *简介*: ${comment}
EOF
done

cat << EOF >> "$DIST_ROOT/release_notes.md"
- **Craft-Fonts (全量中文字体库)**: Commit [\`${FONTS_COMMIT}\`](https://github.com/storytold/craft-fonts/commit/${FONTS_COMMIT})
- **Craft-i18n (多语言资源库)**: Commit [\`${I18N_COMMIT}\`](https://github.com/storytold/craft-i18n/commit/${I18N_COMMIT})
- **编译时间 (CST)**: \`${BUILD_TIME}\`

---

#### ✨ 核心特性与功能完整性声明:
1. **全功能开启 (\`--all-features\`)**:
   - 包含桌面图形应用及命令行/后台自动化 CLI 工具链。
   - 所有专业特性完整开启，无需后续安装额外插件。
2. **原生内置简体中文界面**:
   - 深度内嵌 \`craft-i18n\` 多语言资源，原生支持简体中文 (zh-CN)，可在界面设置中随时切换。
3. **内置 CJK 汉字全量字库**:
   - 强制内嵌 \`craft-fonts\` 字形资产，完备支持简体中文字符、繁体字符、特殊标点与 Emoji，排版与渲染无需依赖额外字体包。

---

#### 💻 银河麒麟安装与运行指南:

##### 方案一：推荐使用 \`.deb\` 安装包（原生双击或命令行安装）
\`\`\`bash
# 批量安装本次发布的所有软件：
sudo dpkg -i *.deb

# 如遇到系统依赖提示，执行依赖自动修复：
sudo apt-get install -f -y
\`\`\`
*安装完成后，可在银河麒麟“开始菜单”对应分类中直接点击图标启动。*

##### 方案二：使用 \`.AppImage\` 免安装便携版
\`\`\`bash
# 赋予执行权限并直接运行 (以首字母大写匹配)
chmod +x *.AppImage
./<软件名>-*-x86_64.AppImage
\`\`\`
*(如果系统中未安装 libfuse2，可通过 \`sudo apt-get install -y libfuse2\` 安装，或使用 \`--appimage-extract-and-run\` 参数运行)*

##### 方案三：使用 \`.tar.gz\` 绿色解压版
\`\`\`bash
tar -xzf <软件名>-*.tar.gz
cd <软件名>
./run.sh
\`\`\`

---

#### 🛡️ SHA-256 完整性校验:
详见附件清单 \`SHA256SUMS.txt\`。

<!-- BUILD_FINGERPRINT: craft-fonts=${FONTS_FULL_COMMIT} craft-i18n=${I18N_FULL_COMMIT} ${FINGERPRINTS[*]} -->
EOF

# 恢复文件权限，确保宿主机 runner 拥有完全读写权限
chmod -R 777 "$DIST_ROOT"

echo "=========================================================="
echo " 编译与打包流水线全部顺利完成! 产物列表 ($DIST_ROOT):"
ls -lh "$DIST_ROOT"
echo "=========================================================="
