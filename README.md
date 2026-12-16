# Codex CLI Termux 简体中文 0.178.0-zh.1

基于 OpenAI Codex `rust-v0.178.0`，面向 Android ARM64 的 Termux 和 Termux Ultra。Release 包含简体中文 CLI、构建适配、许可证、shell 安装器和回退器；上游源码与补丁作为独立附件。

## 一条命令安装

在 Termux 或 Termux Ultra 终端运行（全新 Termux 也可以，不需要事先安装 Codex）：

```sh
pkg install -y curl && curl -fsSL https://raw.githubusercontent.com/jkHXQ/codex-termux-zh/main/install.sh | sh
```

安装器采用 POSIX shell，不下载 Python/LLVM。若检测不到 Codex，会先通过 `pkg install -y codex` 安装 Termux 官方 0.177.3 / 0.177.4 / 0.178.0 基础包（内含官方 `codex-code-mode-host`，约 88 MiB），再把 CLI 替换为汉化版；已有受支持版本则直接升级。Codex 归档约 127 MiB，默认用官方 GitHub Release 的 8 路 HTTP Range 并行下载，最终仍以固定 SHA256 验证。若代理对并发限流，可以 `export CODEX_ZH_CONNECTIONS=4` 后再运行上述命令。

官方 Termux 包没有 `codex-exec` 时也可安装。不需 root，建议预留约 1 GiB（含官方基础包与解压空间）。

## 如果 Termux 软件源下载慢

一条命令测速并切换到本机最快的 Termux 官方大陆镜像：

```sh
curl -fsSL https://raw.githubusercontent.com/jkHXQ/codex-termux-zh/main/mirror-speed-test.sh | sh -s -- --apply
```

脚本对 Termux 官方大陆镜像的同一个依赖包各抽测 256 KiB，备份原软件源配置后切换到测速第一的官方镜像并运行 `apt-get update`；失败会自动恢复原配置，成功后打印恢复命令。APT 签名校验保持开启。只想测速不切换，可去掉 `-s -- --apply`；也可用 `termux-change-repo` 手动选择。更多说明见 [大陆下载加速指南](DOWNLOAD_SPEED_zh-CN.md)。

## 回退

```sh
sh "$HOME/codex-termux-0.178.0-zh.1/rollback.sh"
```

回退使用本设备安装前保存的 CLI 副本（全新安装时即官方 `codex` 0.177.3 / 0.177.4 / 0.178.0）。个人 `~/.codex` 配置、认证、历史会话和技能不进入 Release 包。

## 发布

- [v0.178.0-zh.1 Release](https://github.com/jkHXQ/codex-termux-zh/releases/tag/v0.178.0-zh.1)
- [安装教程](INSTALL_zh-CN.md)
- [大陆 APT 镜像和下载加速指南](DOWNLOAD_SPEED_zh-CN.md)
- [第三方来源和许可](THIRD_PARTY_NOTICES.md)
- [验证记录](VALIDATION.md)