# 发布验证

- Release：`v0.177.4-zh.4`；包 SHA256：`716beb500c9cc922c2cc9ca8f9471fc9b4eac8aa98e046e0da9cdd233b2c2bbc`（约 110 MiB，比 zh.1 的 262 MiB 小约 58%）。
- Codex CLI：`0.177.4`；清理后 SHA256：`1100d2fdebfba03f3b4298f54bdd6224c5687d0f4bb242472222c1b40a7dd736`。ELF 机器码未改，编译路径只在只读区等长清理。
- 上游源码归档 SHA256 与已核实的官方归档一致；完整源码与汉化／构建补丁作为单独 Release 附件 `codex-termux-0.177.4-zh.4-source.tar.gz`。
- 隐私审计对当前可读取的本机凭据及备份执行精确值和常见编码比较；包内未发现密钥、私有端点、本机编译路径、个人认证／配置／历史数据库。
- 清理后的动态验证覆盖 CLI 对照、21 项 doctor 检查、app-server、会话恢复、技能加载、代码模式文件 SHA256 操作、80/44 列 TUI、53 个深层界面及隔离安装／回退。
- 安装器使用 POSIX shell，不依赖 Python/LLVM；默认 8 路 HTTP Range 分段下载并逐段核对 Range 与长度，整包固定 SHA256 校验；在本地分段服务器上验证了正常 8 路分段、不支持 Range 时自动单路回退、错误 Content-Range 时回退，以及损坏数据被 SHA256 拒绝；官方 Termux 0.177.4 Codex 与官方 `codex-code-mode-host`（无 `codex-exec`）的隔离安装、幂等复跑、真实代码模式文件 SHA256 调用和原样回退均通过。
- zh.4 支持全新 Termux：在隔离前缀模拟空白设备（无 codex / 无 codex-code-mode-host），验证安装器会调用 `pkg install -y codex` 引导官方基础包，再安装汉化 CLI；兼容 Termux 官方仓当前 0.177.3 包（Codex SHA256 `229ffdbe47dfa251a94190b35bfc5348f1f555d1b80c41733cf26325e884c01a`，host `72c5e27fab1aad34d17176e1239fee8d965545671d57f4fa75d39c2fe950d99c`）和 0.177.4；`pkg install` 失败时给出明确提示且不改动任何文件；已装支持版本时跳过引导。
- `mirror-speed-test.sh` 的 `--apply` 镜像切换在伪 APT 环境验证了事务性：切换失败时恢复原来不存在的 `sources.list`、已有配置、`x11` 源与 `chosen_mirrors`；成功后手动恢复亦通过；未改动本机真实 APT 源。
- 测试过程中本机原安装 CLI 与认证文件均未被替换；本机 `config.toml` 与较早项目快照存在先前差异，未将其写入发布包。

密钥审计只覆盖本机当时可读取的已知凭据；未运行完整 OpenAI 上游测试套件。