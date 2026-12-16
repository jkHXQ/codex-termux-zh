# Termux / Termux Ultra 安装教程

全新 Termux 也能直接安装：检测不到 Codex 时，安装器会先通过 `pkg install -y codex` 安装 Termux 官方 0.177.3 / 0.177.4 / 0.178.0 基础包（含 `codex-code-mode-host`），再替换为汉化版；已有受支持版本则直接升级。

## 1. 下载慢时切换软件镜像

如果安装 `curl` / `codex` 时下载很慢（例如 `libllvm` 只有几十 KB/s），可以按 `Ctrl+C` 停止。先装好 curl，再一条命令对 Termux 官方大陆镜像测速并自动切换到本机最快的一个：

```sh
pkg install -y curl
```

```sh
curl -fsSL https://raw.githubusercontent.com/jkHXQ/codex-termux-zh/main/mirror-speed-test.sh | sh -s -- --apply
```

脚本对同一个 `libllvm` 包每个镜像只抽测 256 KiB；`--apply` 会先备份原软件源配置，切换到测速第一的官方镜像并运行 `apt-get update` 验证签名；失败自动恢复原配置，成功后打印手动恢复命令。只想测速不改配置，可去掉 `-s -- --apply`；也可以运行 `termux-change-repo` 手动选 **Single mirror** 或 **Mirrors in Chinese Mainland**。

切换后如未自动刷新索引，再运行 `pkg update`。更详细的镜像选择与测速结果见 [大陆下载加速指南](DOWNLOAD_SPEED_zh-CN.md)。

## 2. 一条命令安装 Codex

```sh
pkg install -y curl && curl -fsSL https://raw.githubusercontent.com/jkHXQ/codex-termux-zh/main/install.sh | sh
```

- 全新 Termux：安装器会自动运行 `pkg install -y codex` 安装官方基础包（约 88 MiB，需要 APT 软件源可用；若 APT 慢，先按上一步切换镜像）。
- 已有受支持的官方／旧版 Codex：跳过官方包安装，直接升级。
- 汉化归档约 127 MiB，脚本默认用 8 路 Range 并行下载、校验每段长度和 HTTP Range，然后对完整文件执行固定 SHA256 校验；服务器不支持分段时会自动单路回退。若你的代理限制并发，可先运行 `export CODEX_ZH_CONNECTIONS=4`，再执行安装命令。
- 该安装包不包含 Python、旧版 Codex 回退二进制或源码包，因此无需等待 `libllvm`。安装后保留 `$HOME/codex-termux-0.178.0-zh.1/` 目录以便回退。安装器只替换 CLI，不修改 `~/.codex` 配置、认证、会话和技能。

使用 `pkg install -y codex` 时可能会顺带更新 curl / openssl 等依赖；非交互模式下遇到配置文件冲突会保留现有配置。

## 3. 适用范围

- Android ARM64（`aarch64`）Termux 或 Termux Ultra。
- 全新 Termux（自动安装官方 `codex` 基础包），或已有本包认可的 Codex 0.177.3 / 0.177.4 / 0.178.0 与 `codex-code-mode-host`。
- 官方 Termux 包没有可选的 `codex-exec` 时仍可安装；如存在，会核对哈希并保持原样。
- 当前 Codex 或配套程序哈希不在兼容列表时，安装器会停止，不会覆盖。
- 内部存储建议至少空出 1 GiB（官方基础包、汉化归档与解压文件）。

Termux Ultra 的主线 Android application ID 为 `com.termux`，符合本包默认前缀。改过包名或 `$PREFIX` 的定制版本不受支持。

## 4. 检查和回退

```sh
codex --version
sha256sum "$PREFIX/bin/codex"
```

预期 `codex-cli 0.178.0`，CLI SHA256：`d5ea9f60fce5fa60be75c86ec4322c8f5939147c71b2d8fb8d50e280cbd7dbfc`。

回退到本设备安装前的原始 Codex：

```sh
sh "$HOME/codex-termux-0.178.0-zh.1/rollback.sh"
```

回退器读取安装时保存的本地副本，并核验哈希。不要删除 `$PREFIX/var/backups/codex-zh/v0.178.0/`。