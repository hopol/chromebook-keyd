# chromebook-keyd

Chromebook 键盘没有独立的 F1-F12、Delete、Home、End、PageUp、PageDown 键。

这个项目用 [keyd](https://github.com/rvaiya/keyd) 为 Chromebook 提供一套简洁的键盘映射方案。

> 适用设备：**Dell Chromebook 7310** 及其他 Chromebook（Linux 系统）

---

## 映射规则

### F1-F10 → Chrome 媒体/功能键

| 按键 | 功能 | 按键 | 功能 |
|------|------|------|------|
| F1 | 后退 | F6 | 亮度↓ |
| F2 | 前进 | F7 | 亮度↑ |
| F3 | 刷新 | F8 | 静音 |
| F4 | F11（全屏） | F9 | 音量↓ |
| F5 | Super（应用菜单） | F10 | 音量↑ |

### Search + F1-F10 → 原始 F1-F10

按住 `Search` 键时，F1-F10 恢复为标准功能键，方便在需要原生 F 键的场景中使用。

### 组合键

| 组合键 | 功能 |
|--------|------|
| `Alt` + `Backspace` | Delete |
| `Alt` + `Search` | Caps Lock |
| `Ctrl` + `←` | Home（行首） |
| `Ctrl` + `→` | End（行尾） |
| `Ctrl` + `↑` | Page Up（页首） |
| `Ctrl` + `↓` | Page Down（页尾） |

---

## 安装

```bash
git clone https://github.com/hopol/chromebook-keyd.git
cd chromebook-keyd
chmod +x install.sh
sudo ./install.sh
```

安装脚本会自动完成：
1. 检测并安装 [keyd](https://github.com/rvaiya/keyd)（如未安装）
2. 复制配置文件到 `/etc/keyd/`
3. 安装 libinput 键盘集成修复
4. 启动 keyd 服务

安装完成后 **立即生效**，无需重启。

---

## 卸载

```bash
chmod +x uninstall.sh
sudo ./uninstall.sh
```

---

## 支持的发行版

| 发行版 | 安装方式 |
|--------|----------|
| Debian / Ubuntu / MX Linux | 自动从源码编译 keyd |
| Fedora | 自动通过 dnf 安装 |
| Arch Linux | 自动通过 pacman 安装 |
| openSUSE | 自动通过 zypper 安装 |
| Alpine | 自动通过 apk 安装 |
| Void Linux | 自动通过 xbps 安装 |

---

## 工作原理

### 配置文件

`chromebook-keymap.conf`：

```ini
[ids]
k:0000:0000    # cros_ec 键盘
k:0001:0001    # AT 键盘
k:18d1:503c    # Google Hammer

[main]
f1 = back
f2 = forward
f3 = refresh
f4 = f11
f5 = leftmeta
f6 = brightnessdown
f7 = brightnessup
f8 = mute
f9 = volumedown
f10 = volumeup

[meta]
f1 = f1
f2 = f2
f3 = f3
f4 = f4
f5 = f5
f6 = f6
f7 = f7
f8 = f8
f9 = f9
f10 = f10

[alt]
backspace = delete
leftmeta = capslock

[control]
left = home
right = end
up = pageup
down = pagedown
```

- `[ids]`：匹配 Chromebook 键盘设备
- `[main]`：F1-F10 默认映射为 Chrome 媒体/功能键
- `[meta]`：Search + F1-F10 恢复为原始功能键
- `[alt]`：Alt 组合键
- `[control]`：Ctrl 组合键

### 为什么需要 keyd？

Chromebook 的键盘通过 `cros_ec`（Chrome EC）控制器连接，普通的 `xmodmap` 或 `xkb` 方式无法正确拦截底层按键事件。keyd 工作在输入设备层，能可靠地实现键位映射。

---

## 自定义

如果你想修改映射，编辑 `chromebook-keymap.conf` 后重新安装：

```bash
nano chromebook-keymap.conf
sudo ./install.sh
```

键名参考：[keyd 文档](https://github.com/rvaiya/keyd/blob/master/docs/keymap.md)

---

## 验证

安装后，打开任意终端或文本编辑器：

```bash
# 检查 keyd 状态
sudo systemctl status keyd
# 或 (SysVinit)
sudo service keyd status
```

- 按 `F1` → 应执行后退操作
- 按 `Alt + Backspace` → 应删除光标后字符
- 按 `Ctrl + ←` → 光标应跳到行首

---

## 故障排除

### 映射不生效

```bash
# 检查 keyd 是否运行
sudo systemctl status keyd

# 重启 keyd
sudo systemctl restart keyd

# 检查配置文件
cat /etc/keyd/chromebook-keymap.conf

# 查看日志
journalctl -u keyd -e
```

### MX Linux SysVinit 用户

```bash
sudo service keyd status
sudo service keyd restart
tail -f /var/log/syslog | grep keyd
```

### 找不到键盘设备

```bash
# 列出所有输入设备
keyd list
```

如果设备 ID 不在 `[ids]` 中，将输出的 ID 添加到配置文件。

---

## 文件说明

```
chromebook-keyd/
├── install.sh                # 一键安装脚本
├── uninstall.sh              # 一键卸载脚本
├── chromebook-keymap.conf    # keyd 配置文件
├── local-overrides.quirks    # libinput 键盘集成修复
├── README.md                 # 本文件
├── LICENSE                   # MIT 许可证
├── CONTRIBUTING.md           # 贡献指南
└── .gitignore                # Git 忽略规则
```

---

## 致谢

- [keyd](https://github.com/rvaiya/keyd) —— 键盘守护进程
- [cros-keyboard-map](https://github.com/WeirdTreeThing/cros-keyboard-map) —— 灵感来源

---

## 许可证

[MIT License](LICENSE)
