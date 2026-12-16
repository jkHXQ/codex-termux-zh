# 第三方来源与许可

本仓库发布的是基于 OpenAI Codex v0.178.0 的 Termux ARM64 构建，包含简体中文界面修改和 Android/Termux 构建适配。

- OpenAI Codex 上游源码：<https://github.com/openai/codex/tree/rust-v0.178.0>。上游源码使用 Apache License 2.0；归档内保留上游 `LICENSE`、`NOTICE` 和 `CLA.md`。
- 上游源码归档 SHA256：`d1e67f0f56911a1760bb3364e0e9b290cde570f2381974200a58d15c41656549`。
- 中文界面词条部分参考 AaTempSpoof/codex-cli-termux-zh 的早期中文补丁；其原始来源说明和 `Community-LICENSE` 一并放在发行包 `licenses/` 目录。
- 上游依赖的许可声明继续随 Codex 的 `NOTICE` 与各上游文件保留。

本仓库的安装 bootstrap 和说明文件不包含或要求任何 API 密钥。发行包二进制的完整修改清单、来源哈希和验证记录见 Release 附件。
