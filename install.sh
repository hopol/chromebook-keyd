#!/bin/bash
# ============================================================================
# chromebook-keyd —— 一键安装 Chromebook 键盘映射
# ============================================================================
# 用法: sudo ./install.sh
#
# 功能:
#   F1-F10 → Chrome 媒体/功能键
#   Alt + Backspace → Delete
#   Alt + Search → Caps Lock
#   Ctrl + 方向键 → Home/End/PageUp/PageDown
#
# 项目: https://github.com/hopol/chromebook-keyd
# 适用: Dell Chromebook 7310 及其他 Chromebook (Linux)
# ============================================================================

set -e

# 颜色
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

info()  { echo -e "${GREEN}[✓]${NC} $1"; }
warn()  { echo -e "${YELLOW}[!]${NC} $1"; }
error() { echo -e "${RED}[✗]${NC} $1"; exit 1; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONF_NAME="chromebook-keymap.conf"

# ====================== 检查 root 权限 ======================
if [ "$EUID" -ne 0 ]; then
    error "请使用 sudo 运行此脚本: sudo ./install.sh"
fi

# ====================== 安装 keyd ======================
install_keyd() {
    if command -v keyd &>/dev/null; then
        info "keyd 已安装，跳过"
        return
    fi

    warn "keyd 未安装，正在安装..."

    if [ -f /usr/bin/apt ]; then
        # Debian / Ubuntu / MX Linux
        apt install -y build-essential git
        cd /tmp
        rm -rf keyd
        git clone https://github.com/rvaiya/keyd
        cd keyd
        make
        make install
        cd "$SCRIPT_DIR"
        rm -rf /tmp/keyd

    elif [ -f /usr/bin/dnf4 ]; then
        dnf4 install -y keyd

    elif [ -f /usr/bin/dnf ]; then
        dnf install -y keyd

    elif [ -f /usr/bin/pacman ]; then
        pacman -S --noconfirm keyd

    elif [ -f /usr/bin/zypper ]; then
        zypper --non-interactive install keyd

    elif [ -f /sbin/apk ]; then
        apk add --no-interactive keyd

    elif [ -f /bin/xbps-install ]; then
        xbps-install -S keyd -y

    else
        error "无法识别你的发行版，请手动安装 keyd: https://github.com/rvaiya/keyd"
    fi

    info "keyd 安装完成"
}

# ====================== 安装配置文件 ======================
install_config() {
    info "安装键盘映射配置..."

    mkdir -p /etc/keyd
    cp -f "$SCRIPT_DIR/$CONF_NAME" "/etc/keyd/$CONF_NAME"

    info "配置已安装到 /etc/keyd/$CONF_NAME"
}

# ====================== 安装 libinput 修复 ======================
install_libinput() {
    info "安装 libinput 配置..."

    mkdir -p /etc/libinput

    if [ -f /etc/libinput/local-overrides.quirks ]; then
        # 检查是否已包含我们的配置
        if ! grep -q "AT Translated Set 2 keyboard" /etc/libinput/local-overrides.quirks 2>/dev/null; then
            echo "" >> /etc/libinput/local-overrides.quirks
            cat "$SCRIPT_DIR/local-overrides.quirks" >> /etc/libinput/local-overrides.quirks
            info "libinput 配置已追加"
        else
            info "libinput 配置已存在，跳过"
        fi
    else
        cp -f "$SCRIPT_DIR/local-overrides.quirks" /etc/libinput/local-overrides.quirks
        info "libinput 配置已安装"
    fi
}

# ====================== 启动 keyd 服务 ======================
start_keyd() {
    info "启动 keyd 服务..."

    # systemd (大多数发行版，包括 MX Linux AHS 版)
    if command -v systemctl &>/dev/null; then
        systemctl enable keyd 2>/dev/null || true
        systemctl restart keyd
        info "keyd 服务已启动 (systemd)"
        return
    fi

    # SysVinit (MX Linux SysVinit 版)
    if [ -f /etc/init.d/keyd ]; then
        update-rc.d keyd defaults 2>/dev/null || true
        service keyd restart 2>/dev/null || /etc/init.d/keyd restart
        info "keyd 服务已启动 (SysVinit)"
        return
    fi

    # OpenRC (Alpine)
    if command -v rc-update &>/dev/null; then
        rc-update add keyd 2>/dev/null || true
        rc-service keyd restart 2>/dev/null || true
        info "keyd 服务已启动 (OpenRC)"
        return
    fi

    # runit (Void Linux)
    if command -v sv &>/dev/null; then
        ln -sf /etc/sv/keyd /var/service 2>/dev/null || true
        sv enable keyd 2>/dev/null || true
        sv restart keyd 2>/dev/null || true
        info "keyd 服务已启动 (runit)"
        return
    fi

    warn "无法自动启动 keyd，请手动启动"
}

# ====================== 执行安装 ======================
echo ""
echo "=========================================="
echo "  chromebook-keyd 键盘映射安装"
echo "  https://github.com/hopol/chromebook-keyd"
echo "=========================================="
echo ""

install_keyd
install_config
install_libinput
start_keyd

echo ""
info "安装完成！"
echo ""
echo "  映射规则:"
echo "    F1→后退 F2→前进 F3→刷新 F4→F11 F5→Super"
echo "    F6→亮度↓ F7→亮度↑ F8→静音 F9→音量↓ F10→音量↑"
echo "    Alt+Backspace → Delete"
echo "    Alt+Search → Caps Lock"
echo "    Ctrl+方向键 → Home/End/PageUp/PageDown"
echo ""
echo "  验证方法: 按 F1，看看是否执行后退操作"
echo ""
echo "  卸载方法: sudo ./uninstall.sh"
echo ""
