#!/data/data/com.termux/files/usr/bin/sh
set -eu

REPOSITORY='jkHXQ/codex-termux-zh'
RELEASE_TAG='v0.177.4-zh.1'
ARCHIVE='codex-termux-0.177.4-zh.1.tar.gz'
EXPECTED_ARCHIVE_SHA256='79ea1766d6888c3ca0157fcbec4ab262eb89854933fc5ae36aa647b7d0a89787'
EXPECTED_CODEX_SHA256='1100d2fdebfba03f3b4298f54bdd6224c5687d0f4bb242472222c1b40a7dd736'
EXPECTED_HOST_SHA256='72c5e27fab1aad34d17176e1239fee8d965545671d57f4fa75d39c2fe950d99c'
OFFICIAL_HOST_SHA256='0d9f5c2df3dbad301ea2165c7bff1ac739927dfb95a4dd5db0e4c931f4316ba8'
EXPECTED_EXEC_SHA256='3f217bf7dfb00d5f1bdf6f5c93033cc9b5897bbee3ce61af3dc0a47490f56db7'

fail() {
    printf '安装未执行：%s\n' "$1" >&2
    exit 1
}

target_prefix=${CODEX_ZH_PREFIX:-${PREFIX:-/data/data/com.termux/files/usr}}
target_home=${CODEX_ZH_HOME:-$HOME}
temp_root=${CODEX_ZH_TMP_ROOT:-${TMPDIR:-$target_home/tmp}}
release_base=${CODEX_ZH_RELEASE_BASE_URL:-"https://github.com/$REPOSITORY/releases/download/$RELEASE_TAG"}
bundle_name='codex-termux-0.177.4-zh.1'
bundle_dir="$target_home/$bundle_name"
custom_prefix=0
while [ "$#" -gt 0 ]; do
    case "$1" in
        --prefix)
            [ "$#" -ge 2 ] || fail '--prefix 需要目录参数。'
            target_prefix=$2
            custom_prefix=1
            shift 2
            ;;
        -h|--help)
            printf '用法：sh install.sh [--prefix TERMUX_PREFIX]\n默认适用于 $PREFIX=/data/data/com.termux/files/usr。\n'
            exit 0
            ;;
        *) fail "不认识的参数：$1" ;;
    esac
done

[ "$(uname -m)" = 'aarch64' ] || fail '此包只支持 Android ARM64（aarch64）。'
if [ "$custom_prefix" -ne 1 ] && [ "$target_prefix" != '/data/data/com.termux/files/usr' ]; then
    fail '当前版本只支持包名为 com.termux 的 Termux / Termux Ultra。'
fi

for command_name in curl sha256sum tar python3 awk df mktemp; do
    command -v "$command_name" >/dev/null 2>&1 || fail "缺少 $command_name。先运行：pkg install curl coreutils tar python"
done

current_cli="$target_prefix/bin/codex"
host_bin="$target_prefix/bin/codex-code-mode-host"
exec_bin="$target_prefix/bin/codex-exec"
[ -f "$current_cli" ] && [ ! -L "$current_cli" ] || fail '没有找到兼容的 Termux Codex 基础安装；请先安装受支持的 0.177.3 / 0.177.4 版本和配套文件。'
[ -f "$host_bin" ] && [ ! -L "$host_bin" ] || fail '缺少 codex-code-mode-host；为避免破坏安装，已停止。'
if [ -e "$exec_bin" ] || [ -L "$exec_bin" ]; then
    [ -f "$exec_bin" ] && [ ! -L "$exec_bin" ] || fail 'codex-exec 不是受支持的普通文件，已停止。'
    [ "$(sha256sum "$exec_bin" | awk '{print $1}')" = "$EXPECTED_EXEC_SHA256" ] || fail 'codex-exec 哈希不匹配；未更改文件。'
fi

current_sha=$(sha256sum "$current_cli" | awk '{print $1}')
case "$current_sha" in
    43f70c84048cce54fb2e984972bdc996f98ad324054c93ec4d37ddd53180cb34|\
    1bf0824c8e9962a6cd84aa70c3c4f3519624ff77f4ba7166f3ad44c62f360b5d|\
    a226685aaf430b26bc9f6d1544c776db1998517050ec6315a83db54af340c3e3|\
    af3fedce771a560f8499d4b38c273682fcff86092e3966962aab3e99c2314345|\
    "$EXPECTED_CODEX_SHA256") ;;
    *) fail "当前 codex SHA256 未列入支持版本，文件未更改（当前：$current_sha）。" ;;
esac

host_sha=$(sha256sum "$host_bin" | awk '{print $1}')
case "$host_sha" in
    "$EXPECTED_HOST_SHA256"|"$OFFICIAL_HOST_SHA256") ;;
    *) fail 'codex-code-mode-host 与本包要求不匹配，文件未更改。' ;;
esac
if [ "$current_sha" = "$EXPECTED_CODEX_SHA256" ]; then
    version=$(LD_LIBRARY_PATH="$target_prefix/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" "$current_cli" --version 2>/dev/null || true)
    [ "$version" = 'codex-cli 0.177.4' ] || fail '当前程序哈希通过，但版本输出不符；没有改动文件。'
    printf '已安装：%s（SHA256 已核对）。\n' "$version"
    if [ -f "$bundle_dir/rollback.sh" ]; then
        printf '回退命令：sh "%s/rollback.sh"\n' "$bundle_dir"
    else
        printf '当前版本未更改。若要使用本包的回退器，请先确认已有安装备份。\n'
    fi
    exit 0
fi

if [ -d "$bundle_dir" ]; then
    [ -f "$bundle_dir/bin/codex" ] && [ -f "$bundle_dir/SHA256SUMS" ] || fail "目标目录已存在且内容不完整：$bundle_dir。请先改名保留，再重试。"
    (cd "$bundle_dir" && sha256sum -c SHA256SUMS >/dev/null) || fail '已有解压目录校验失败；没有更改 Codex。'
else
    mkdir -p "$temp_root"
    available_kib=$(df -Pk "$temp_root" | awk 'NR == 2 {print $4}')
    case "$available_kib" in *[!0-9]*|'') fail '无法检查内部存储空间。' ;; esac
    [ "$available_kib" -ge 1310720 ] || fail '内部存储可用空间不足；请至少留出约 1.3 GiB。'

    work_dir=$(mktemp -d "$temp_root/codex-zh.XXXXXX") || fail '无法创建临时目录。'
    trap 'rm -rf -- "$work_dir"' EXIT HUP INT TERM
    archive_path="$work_dir/$ARCHIVE"
    checksum_path="$archive_path.sha256"
    printf '正在下载 Codex 简体中文包（约 262 MiB）……\n'
    curl -fL --retry 3 "$release_base/$ARCHIVE" -o "$archive_path" || fail '下载归档失败。'
    curl -fL --retry 3 "$release_base/$ARCHIVE.sha256" -o "$checksum_path" || fail '下载校验文件失败。'
    printf '%s  %s\n' "$EXPECTED_ARCHIVE_SHA256" "$ARCHIVE" > "$checksum_path.expected"
    sidecar_contents=$(cat "$checksum_path")
    expected_sidecar=$(cat "$checksum_path.expected")
    [ "$sidecar_contents" = "$expected_sidecar" ] || fail 'Release 校验文件与仓库固定值不一致。'
    (cd "$work_dir" && sha256sum -c "$checksum_path.expected") || fail '归档 SHA256 校验失败。'

    mkdir "$work_dir/unpack"
    tar -xzf "$archive_path" -C "$work_dir/unpack" || fail '解压失败。'
    extracted="$work_dir/unpack/$bundle_name"
    [ -f "$extracted/SHA256SUMS" ] || fail '归档目录结构不符。'
    (cd "$extracted" && sha256sum -c SHA256SUMS >/dev/null) || fail '包内文件校验失败。'
    [ "$(sha256sum "$extracted/bin/codex" | awk '{print $1}')" = "$EXPECTED_CODEX_SHA256" ] || fail '包内 Codex 二进制哈希不符。'
    mv "$extracted" "$bundle_dir" || fail '无法保存安装器与回退文件。'
    trap - EXIT HUP INT TERM
    rm -rf -- "$work_dir"
fi

printf '正在备份旧 Codex 并安装……\n'
sh "$bundle_dir/install.sh" --prefix "$target_prefix" || fail '包内安装器拒绝安装或验证失败；请保留屏幕上的错误信息。'

installed_sha=$(sha256sum "$current_cli" | awk '{print $1}')
[ "$installed_sha" = "$EXPECTED_CODEX_SHA256" ] || fail '安装后 SHA256 不符。'
version=$(LD_LIBRARY_PATH="$target_prefix/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" "$current_cli" --version 2>/dev/null || true)
[ "$version" = 'codex-cli 0.177.4' ] || fail "安装后版本校验失败（$version）。"
printf '安装成功：%s\n' "$version"
printf '配置、登录、会话和技能保留在本机，没有从仓库下载。\n'
printf '回退命令：sh "%s/rollback.sh"\n' "$bundle_dir"
