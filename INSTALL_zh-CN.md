# Codex CLI 简体中文版本安装教程

本教程面向 Android ARM64 上的 Termux 和 Termux Ultra。它会升级已有的受支持 Codex CLI；不能从空白 Termux 环境安装 Codex。

## 一条命令安装

打开 Termux／Termux Ultra 终端，粘贴并运行：

```sh
pkg install -y curl coreutils tar python && curl -fsSL https://raw.githubusercontent.com/jkHXQ/codex-termux-zh/main/install.sh | sh
```

命令先安装下载与校验工具（已安装时不会重复安装），然后下载 v0.177.4-zh.1、校验 SHA256、解压到 `$HOME/codex-termux-0.177.4-zh.1`、备份当前 `codex`，然后只替换 CLI 并验证版本。无需 root，也不会改动个人配置或认证文件。

如希望先保存安装脚本再执行，可用这一条命令：

```sh
curl -fsSL -o "$HOME/codex-termux-zh-install.sh" https://raw.githubusercontent.com/jkHXQ/codex-termux-zh/main/install.sh && sh "$HOME/codex-termux-zh-install.sh"
```

## 安装前条件

- 使用 Termux 或 Termux Ultra 的原生终端环境；设备 ABI 为 ARM64（`aarch64`）。
- 已安装本包认可的官方 Codex CLI 0.177.4 和配套 `codex-code-mode-host`；也支持已验证的 0.177.3 与汉化版 0.177.4。
- Termux 中有 `curl`、`sha256sum`、`tar`、`python3`。缺少时运行：

  ```sh
  pkg install curl coreutils tar python
  ```

- 内部存储至少留出约 1.3 GiB，用于下载、解压及保存回退文件。

Termux Ultra 项目的 Android application ID 为 `com.termux`，与本安装包使用的标准 `$PREFIX` 一致。改过 application ID 或前缀目录的定制版本不受支持。

## 安装过程会检查什么

脚本先检查设备架构、当前 Codex 和官方代码模式主机的 SHA256；可选的 `codex-exec` 如存在也会校验。只有哈希属于已验证范围才继续。随后下载 GitHub Release 归档，用仓库内固定值和 Release 校验文件双重验证，并对归档里的文件清单逐项校验。成功后只替换 `$PREFIX/bin/codex`；安装前原文件会保存在 `$PREFIX/var/backups/codex-zh/v0.177.4/`。

官方 Termux Codex 包可能没有 `codex-exec`；它是可选包装器，缺少时本教程仍可安装。如果已有，安装器会校验并保持原文件不变。本包不会安装、替换或删除 `codex-code-mode-host` 与 `codex-exec`。遇到“不支持的哈希”“配套程序不匹配”或“存储空间不足”时会停止，原有 Codex 不会被覆盖。

## 验证安装

```sh
codex --version
sha256sum "$PREFIX/bin/codex"
```

预期版本为 `codex-cli 0.177.4`，SHA256 为：

```text
1100d2fdebfba03f3b4298f54bdd6224c5687d0f4bb242472222c1b40a7dd736
```

## 回退

保留安装器解压出的目录，然后运行：

```sh
sh "$HOME/codex-termux-0.177.4-zh.1/rollback.sh"
```

回退器优先恢复本设备本次安装时实际保存的原始 Codex 文件，并核对 SHA256。不要为了回退删除整个 `$PREFIX/var/backups/codex-zh/` 目录。

## 隐私说明

交付包不含分发者的 `~/.codex`、API 密钥、认证、聊天记录、技能或私人项目。安装器只访问本机 Codex 可执行文件及配套程序，并会为回退保存 Codex 二进制；不会上传本地认证或会话。

建议通过你信任的独立渠道确认仓库地址与 Release 哈希，再执行远程脚本。发布资产、许可和动态验证记录见 [GitHub Release](https://github.com/jkHXQ/codex-termux-zh/releases/tag/v0.177.4-zh.1)。
