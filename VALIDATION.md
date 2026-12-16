# 发布验证

- Release：`v0.178.0-zh.1`；Codex CLI：`0.178.0`（`codex-cli 0.178.0`）。
- Codex 二进制 SHA256：`d5ea9f60fce5fa60be75c86ec4322c8f5939147c71b2d8fb8d50e280cbd7dbfc`；大小：339155584 字节（已用 llvm-strip 去除符号）。
- 本项目在电脑 WSL Ubuntu 中用 Rust 1.100.1、Android NDK r27c 与 Termux openssl3 交叉编译（aarch64-linux-android），未依赖手机编译。
- 汉化来源：将 0.177.4 的 152 个 TUI 本地化文件三方合并到 0.178.0 上游源码，解决 9 个文件共 10 处冲突，并翻译冲突处 0.178.0 新增界面文案（启动中、持久模式、每月点数限额等）。
- 真机检查：在 aarch64 Termux 手机上运行 `codex --version` 输出 `codex-cli 0.178.0`（退出码 0）；`codex --help` 正常输出用法；二进制内已确认包含中文界面文案。
- ELF 依赖：`/system/bin/linker64`，RUNPATH `/data/data/com.termux/files/usr/lib`，依赖 `libssl.so.3`、`libcrypto.so.3`、`libdl.so`、`libm.so`、`libc.so`。
- 安装器沿用同一套 POSIX shell 一键安装链路（全新 Termux 先 `pkg install -y codex` 引导官方基础包，再安装汉化 CLI）；归档 sha256 与大小以根目录 `install.sh` 常量为准。
- 隔离前缀真机验证：在测试前缀中从旧汉化 0.177.4（SHA `1bf0824c...`）升级到本包成功，版本输出 `codex-cli 0.178.0`、新 SHA `d5ea9f60...` 一致；随后执行回退脚本，首次即原样恢复旧版 SHA `1bf0824c...`。
- 源码附件：`codex-termux-0.178.0-zh.1-source.tar.gz`，SHA256：`2b5d27f48069b2289aea7a06ffe3477c027d122be06f66b36d2f328b0ce1a8a9`。

未运行完整 OpenAI 上游测试套件；动态验证仅覆盖上述项目。