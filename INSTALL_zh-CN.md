# Termux / Termux Ultra 安装教程

本安装器用于升级已有的受支持 Codex CLI；不能从空白 Termux 安装 Codex。

## 1. 下载慢时切换软件镜像

如果正在安装 `python` 或其它依赖时 `libllvm` 只有几十 KB/s，可以按 `Ctrl+C` 停止。新版 Codex 安装器使用 shell，不需要安装 Python/LLVM。

一条命令对 Termux 官方大陆镜像测速，并自动切换到本机最快的一个：

```sh
curl -fsSL https://raw.githubusercontent.com/jkHXQ/codex-termux-zh/main/mirror-speed-test.sh | sh -s -- --apply
```

脚本对同一个 `libllvm` 包每个镜像只抽测 256 KiB；`--apply` 会先备份原软件源配置，切换到测速第一的官方镜像并运行 `apt-get update` 验证签名；失败自动恢复原配置，成功后打印手动恢复命令。只想测速不改配置，可去掉 `-s -- --apply`；也可以运行 `termux-change-repo` 手动选 **Single mirror** 或 **Mirrors in Chinese Mainland**。

切换后如未自动刷新索引，再运行：

```sh
pkg update
```

然后只安装下载工具（如果已有 curl，跳过此步）：

```sh
pkg install -y curl
```

更详细的镜像选择与测速结果见 [大陆下载加速指南](DOWNLOAD_SPEED_zh-CN.md)。

## 2. 一条命令安装 Codex

```sh
curl -fsSL https://raw.githubusercontent.com/jkHXQ/codex-termux-zh/main/install.sh | sh
```

发布包约 110 MiB。脚本默认用 8 路 Range 并行下载、校验每段长度和 HTTP Range，然后对完整文件执行固定 SHA256 校验；服务器不支持分段时会自动单路回退。若你的代理限制并发，可先运行 `export CODEX_ZH_CONNECTIONS=4`，再执行安装命令。

该安装包不包含 Python、旧版 Codex 回退二进制或源码包，因此无需等待 `libllvm`，且下载量比 zh.1 版本少约 58%。安装后保留 `$HOME/codex-termux-0.177.4-zh.2/` 目录以便回退。安装器只替换 CLI，不修改 `~/.codex` 配置、认证、会话和技能。

## 3. 适用范围

- Android ARM64（`aarch64`）Termux 或 Termux Ultra。
- 已有本包认可的官方 Codex 0.177.4 和官方 `codex-code-mode-host`，或本包已验证的旧版／汉化版 0.177.4。
- 官方 Termux 包没有可选的 `codex-exec` 时仍可安装；如存在，会核对哈希并保持原样。
- 当前 Codex 或配套程序哈希不在兼容列表时，安装器会停止，不会覆盖。
- 内部存储建议至少空出 768 MiB。

Termux Ultra 的主线 Android application ID 为 `com.termux`，符合本包默认前缀。改过包名或 `$PREFIX` 的定制版本不受支持。

## 4. 检查和回退

```sh
codex --version
sha256sum "$PREFIX/bin/codex"
```

预期 `codex-cli 0.177.4`，CLI SHA256：`1100d2fdebfba03f3b4298f54bdd6224c5687d0f4bb242472222c1b40a7dd736`。

回退到本设备安装前的原始 Codex：

```sh
sh "$HOME/codex-termux-0.177.4-zh.2/rollback.sh"
```

回退器读取安装时保存的本地副本，并核验哈希。不要删除 `$PREFIX/var/backups/codex-zh/v0.177.4/`。