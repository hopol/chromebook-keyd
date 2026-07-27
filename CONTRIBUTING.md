# 贡献指南

感谢你对 chromebook-keyd 项目的关注！

## 如何贡献

### 报告问题

如果你遇到 bug 或有功能建议，请 [提交 Issue](https://github.com/hopol/chromebook-keyd/issues)。

请包含以下信息：
- 你的 Chromebook 型号
- 你使用的 Linux 发行版和版本
- 问题的详细描述
- 相关的日志输出（`journalctl -u keyd -e`）

### 提交代码

1. Fork 本仓库
2. 创建你的特性分支：`git checkout -b feature/my-feature`
3. 提交你的修改：`git commit -m 'Add my feature'`
4. 推送到分支：`git push origin feature/my-feature`
5. 创建 Pull Request

### 添加设备支持

如果你的 Chromebook 型号不在支持列表中，欢迎提交 PR：

1. 运行 `keyd list` 获取你的键盘设备 ID
2. 将 ID 添加到 `chromebook-keymap.conf` 的 `[ids]` section
3. 测试映射是否正常工作
4. 提交 PR 并说明你的设备型号

## 行为准则

- 尊重他人
- 保持友善和建设性
- 专注于技术讨论

## 许可证

提交的代码将按照 [MIT License](LICENSE) 发布。
