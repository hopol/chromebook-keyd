#!/bin/bash
# ============================================================================
# chromebook-keyd —— 一键卸载 Chromebook 键盘映射
# ============================================================================
# 用法: sudo ./uninstall.sh
#
# 项目: https://github.com/hopol/chromebook-keyd
# ============================================================================

set -e

GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

info()  { echo -e "${GREEN}[✓]${NC} $1"; }
error() { echo -e "${RED}[✗]${NC} $1"; exit 1; }

if [ "$EUID" -ne 0 ]; then
    error "请使用 sudo 运行此脚本: sudo ./uninstall.sh"
fi

echo ""
echo "=========================================="
echo "  chromebook-keyd 键盘映射卸载"
echo "=========================================="
echo ""

# 删除配置文件
CONF_NAME="chromebook-keymap.conf"
if [ -f "/etc/keyd/$CONF_NAME" ]; then
    rm -f "/etc/keyd/$CONF_NAME"
    info "已删除 /etc/keyd/$CONF_NAME"
else
    info "配置文件不存在，跳过"
fi

# 检查 /etc/keyd/ 是否还有其他配置
if [ -d /etc/keyd ] && [ -z "$(ls -A /etc/keyd 2>/dev/null)" ]; then
    rmdir /etc/keyd
    info "已删除空目录 /etc/keyd"
fi

# 停止并禁用 keyd 服务
if command -v systemctl &>/dev/null; then
    systemctl stop keyd 2>/dev/null || true
    systemctl disable keyd 2>/dev/null || true
    info "已停止 keyd 服务 (systemd)"
elif [ -f /etc/init.d/keyd ]; then
    service keyd stop 2>/dev/null || true
    update-rc.d keyd disable 2>/dev/null || true
    info "已停止 keyd 服务 (SysVinit)"
fi

# 询问是否卸载 keyd 本身
echo ""
read -p "是否卸载 keyd 程序本身？(y/N): " remove_keyd
if [[ "$remove_keyd" =~ ^[Yy]$ ]]; then
    if [ -f /usr/bin/apt ]; then
        # 从源码编译安装的，需要手动删除
        rm -f /usr/local/bin/keyd
        rm -f /usr/local/bin/keyd-load-keys
        rm -rf /usr/local/share/man/man1/keyd*
        info "已卸载 keyd (源码编译版本)"
    elif [ -f /usr/bin/pacman ]; then
        pacman -Rns --noconfirm keyd 2>/dev/null || true
        info "已卸载 keyd"
    elif [ -f /usr/bin/dnf4 ]; then
        dnf4 remove -y keyd 2>/dev/null || true
        info "已卸载 keyd"
    elif [ -f /usr/bin/dnf ]; then
        dnf remove -y keyd 2>/dev/null || true
        info "已卸载 keyd"
    fi
else
    info "保留 keyd 程序"
fi

echo ""
info "卸载完成！键盘已恢复默认行为"
echo ""
