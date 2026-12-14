# Codex CLI Termux 简体中文 0.177.4-zh.1

基于 OpenAI Codex `rust-v0.177.4`，面向 Android ARM64 的 Termux 和 Termux Ultra。中文界面补丁及 Termux/Android 构建适配见 Release 包。

## 一条命令安装

在 Termux 或 Termux Ultra 的终端中粘贴：

```sh
pkg install -y curl coreutils tar python && curl -fsSL https://raw.githubusercontent.com/jkHXQ/codex-termux-zh/main/install.sh | sh
```

安装器会检查 ARM64、基础 Codex 版本及配套程序；下载固定版本的 Release 包；先校验归档 SHA256 和包内文件清单，然后备份当前 Codex、原子替换 CLI，并验证安装后版本和哈希。全程不需要 root。

首次安装会先补齐下载、校验和解压工具，随后下载并校验约 262 MiB 的 Release 包。也可以只下载脚本而不自动安装前置包：

```sh
curl -fsSL -o "$HOME/codex-termux-zh-install.sh" https://raw.githubusercontent.com/jkHXQ/codex-termux-zh/main/install.sh && sh "$HOME/codex-termux-zh-install.sh"
```

## 适用范围

- Android ARM64（`aarch64`）Termux 或 Termux Ultra。
- 需要已有本包认可的官方 Codex CLI 0.177.4 和 `codex-code-mode-host`；也兼容已验证的 0.177.3／汉化版 0.177.4。官方 Termux 包没有 `codex-exec` 时可以缺省；若已安装则会校验并原样保留。这是更新包，不是空白环境的首次安装包。
- 当前 CLI 或配套 `codex-code-mode-host` 哈希必须属于受支持版本；`codex-exec` 可缺省，有的话也必须匹配，否则安装器停止，不会强行覆盖。
- 下载与解压期间建议预留至少 1.3 GiB 内部存储。

Termux Ultra 主线配置仍使用 Android application ID `com.termux`，因此其 `$PREFIX` 与本包默认路径相同。其他改过包名或安装目录的分支会被安装器拒绝。

## 安装后检查与回退

```sh
codex --version
sha256sum "$PREFIX/bin/codex"
```

应显示 `codex-cli 0.177.4`，SHA256 为 `1100d2fdebfba03f3b4298f54bdd6224c5687d0f4bb242472222c1b40a7dd736`。

回退到本设备安装前保存的可执行文件：

```sh
sh "$HOME/codex-termux-0.177.4-zh.1/rollback.sh"
```

请保留 `$HOME/codex-termux-0.177.4-zh.1/` 目录，以便回退。升级只替换 Codex CLI；配套文件、`~/.codex` 配置、认证、历史会话和技能不会上传或迁移。

## 发布文件

- [0.177.4-zh.1 Release](https://github.com/jkHXQ/codex-termux-zh/releases/tag/v0.177.4-zh.1)
- 交付包 SHA256：`79ea1766d6888c3ca0157fcbec4ab262eb89854933fc5ae36aa647b7d0a89787`
- [安装教程](INSTALL_zh-CN.md)
- [第三方来源与许可](THIRD_PARTY_NOTICES.md)
- [动态验证和隐私审计](VALIDATION.md)

首次发布以 Release 中的固定校验值为准；仅通过独立可信渠道取得仓库 URL 和哈希后再运行远程安装命令。
