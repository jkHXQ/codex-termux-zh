# Termux / Codex 下载慢：大陆镜像与分段加速

## 先识别慢的是哪一段

- 安装 `curl` / 首次自动安装 `codex` 时等待 `libllvm`、`openssl`：这是 Termux APT 软件源下载。
- Codex 汉化包下载：这是 GitHub 发行附件下载。

这两条链路需要分别加速。代理软件也不一定代理 APT；如果分流设置把大陆镜像走代理，反而可能变慢。

## APT：用 Termux 官方大陆镜像

先确保有 curl（全新 Termux 首次使用）：

```sh
pkg install -y curl
```

然后一条命令测速并自动切换：

```sh
curl -fsSL https://raw.githubusercontent.com/jkHXQ/codex-termux-zh/main/mirror-speed-test.sh | sh -s -- --apply
```

脚本对 APT 索引对应的同一个 `libllvm` 包，每个 Termux 官方大陆镜像只抽取 256 KiB 测速；`--apply` 先备份原软件源配置（`sources.list`、可选的 `root.list`/`x11.list` 和 `chosen_mirrors`），然后切换到本机测速第一的官方镜像并运行 `apt-get update` 验证 APT 签名。切换失败会自动恢复原配置；成功后输出手动恢复命令。

- 只想先看看排名、不改配置：去掉 `-s -- --apply`，脚本只测速。
- 想手动选择：运行 `termux-change-repo`，选 **Single mirror** 里的镜像，或选 **Mirrors in Chinese Mainland** 镜像组，然后 `pkg update`。
- 全新 Termux 首次安装需要约 88 MiB 的官方 `codex` 基础包及其依赖（`git`、`openssl` 等），这些都走 APT 镜像，先测速切换会明显更快。

这些条目来自 Termux 自带的官方镜像列表。脚本和 `termux-change-repo` 都保持 Termux 仓库结构和 APT 签名验证，不要手工关闭签名校验或安装来源不明的 `.deb`。

## Codex Release：并行请求官方附件

zh.2 起运行包从约 262 MiB 缩到约 110 MiB：移除了随包重复的旧版 CLI 和不参与安装的源码附件；源码补丁改为单独 Release 附件。安装器自身改用 shell，免下载 Python/LLVM。zh.3 增加了全新 Termux 自动引导：缺基础安装时先 `pkg install -y codex`。

GitHub 附件支持字节范围请求。安装器默认从官方 Release 以 8 路并发分段下载，每段都核对 HTTP Range 和长度，最后核对整个归档固定 SHA256。当前 CDN 不支持 Range 或返回不完整段时自动退回普通下载。代理限制并发时可调低：

```sh
export CODEX_ZH_CONNECTIONS=4
curl -fsSL https://raw.githubusercontent.com/jkHXQ/codex-termux-zh/main/install.sh | sh
```

不必切换到第三方 Release 代理。此前探测的公开代理有超时、429/500 响应；没有可靠通过测速。官方附件如慢，先试本地 APT 镜像及不同并发数，再根据自己的运营商选择合适路径。

## 本次网络抽测（参考，不代表你设备的速度保证）

对同一份 `libllvm` 包，本环境从大陆镜像的 256 KiB Range 短测一次约为：阿里云 1,420 KiB/s、PKU 696 KiB/s、USTC 631 KiB/s、BFSU 435 KiB/s、TUNA 335 KiB/s。之前另一次测试的排序不同，说明排名会抖动。请在自己的设备上运行测速脚本并选择，不要把此处数字当作实际保证。

同一份 GitHub Release 归档单次 256 KiB 短测约 20 KiB/s；8 个并发 Range 同时下载 2 MiB，实测汇总约 465 KiB/s，收到的 8 段都逐字节匹配本地归档。这个结果只说明当前测试链路多连接有效，不保证在限并发的代理下也同比提速；所以并行数可调，完整归档 SHA256 始终不变。