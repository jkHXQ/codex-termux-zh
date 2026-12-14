# 发布验证

- Release：`v0.177.4-zh.1`；包 SHA256：`79ea1766d6888c3ca0157fcbec4ab262eb89854933fc5ae36aa647b7d0a89787`。
- Codex CLI：`0.177.4`；清理后 SHA256：`1100d2fdebfba03f3b4298f54bdd6224c5687d0f4bb242472222c1b40a7dd736`。
- 上游源码归档 SHA256 与已核实的官方归档一致。
- 隐私审计对当前可读取的本机凭据及备份执行精确值和常见编码比较；包内未发现密钥、私有端点、本机编译路径、个人认证/配置/历史数据库。
- 清理后的真实动态验证覆盖 CLI 对照、21 项 doctor 检查、app-server、会话恢复、技能加载、代码模式文件 SHA256 操作、80/44 列 TUI、53 个深层界面及隔离安装/回退。
- 隔离安装/回退由本机 Termux 实测；一键脚本另用官方 0.177.4 基线、官方代码模式主机且无 `codex-exec` 实测，安装和原样回退均通过。Termux Ultra 当前项目的 application ID 为 `com.termux`，源码配置可在 <https://github.com/TiG-Kira/Termux-Ultra/blob/main/app/build.gradle> 查看；未在独立 Ultra APK/设备上进行实机测试。
- 测试过程中本机原安装 CLI 与认证文件均未被替换；本机 `config.toml` 与较早项目快照存在先前差异，未将其写入发布包。

密钥审计只覆盖本机当时可读取的已知凭据；未运行完整 OpenAI 上游测试套件。
