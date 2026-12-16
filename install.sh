#!/data/data/com.termux/files/usr/bin/sh
set -eu

REPOSITORY='jkHXQ/codex-termux-zh'
RELEASE_TAG='v0.178.0-zh.1'
ARCHIVE='codex-termux-0.178.0-zh.1.tar.gz'
EXPECTED_ARCHIVE_SHA256='4cd71a87563a1719f434c6259f8e6197e99383bd497358a5eb0a784cb504e4cb'
EXPECTED_ARCHIVE_SIZE=133612297
EXPECTED_CODEX_SHA256='d5ea9f60fce5fa60be75c86ec4322c8f5939147c71b2d8fb8d50e280cbd7dbfc'
EXPECTED_HOST_SHA256='72c5e27fab1aad34d17176e1239fee8d965545671d57f4fa75d39c2fe950d99c'
OFFICIAL_HOST_SHA256='0d9f5c2df3dbad301ea2165c7bff1ac739927dfb95a4dd5db0e4c931f4316ba8'
OFFICIAL_HOST_SHA256_178='547dd14dc94d8996bcd2731d8233a247d99d4c4011284e3c5e105aacd2e9d0ad'
EXPECTED_EXEC_SHA256='3f217bf7dfb00d5f1bdf6f5c93033cc9b5897bbee3ce61af3dc0a47490f56db7'

fail() {
    printf '安装未执行：%s\n' "$1" >&2
    exit 1
}

target_prefix=${CODEX_ZH_PREFIX:-${PREFIX:-/data/data/com.termux/files/usr}}
target_home=${CODEX_ZH_HOME:-$HOME}
temp_root=${CODEX_ZH_TMP_ROOT:-${TMPDIR:-$target_home/tmp}}
release_base=${CODEX_ZH_RELEASE_BASE_URL:-"https://github.com/$REPOSITORY/releases/download/$RELEASE_TAG"}
bundle_name='codex-termux-0.178.0-zh.1'
bundle_dir="$target_home/$bundle_name"
custom_prefix=0
if [ -n "${CODEX_ZH_PREFIX:-}" ]; then
    custom_prefix=1
fi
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

for command_name in curl sha256sum tar df mktemp awk wc cat; do
    command -v "$command_name" >/dev/null 2>&1 || fail "缺少 $command_name。只需运行：pkg install -y curl"
done

current_cli="$target_prefix/bin/codex"
host_bin="$target_prefix/bin/codex-code-mode-host"
exec_bin="$target_prefix/bin/codex-exec"

bootstrap_official() {
    if [ "$custom_prefix" -ne 0 ] && [ "${CODEX_ZH_ALLOW_CUSTOM_BOOTSTRAP:-0}" != 1 ]; then
        return 1
    fi
    printf '没有找到 Codex 基础安装，正在通过 Termux 官方软件源安装官方 codex（含 codex-code-mode-host）……\n' >&2
    if command -v pkg >/dev/null 2>&1; then
        DEBIAN_FRONTEND=noninteractive pkg update -y >/dev/null 2>&1 || true
        DEBIAN_FRONTEND=noninteractive pkg install -y codex >&2 || return 1
    elif command -v apt-get >/dev/null 2>&1; then
        DEBIAN_FRONTEND=noninteractive apt-get update >&2 || return 1
        DEBIAN_FRONTEND=noninteractive apt-get install -y codex >&2 || return 1
    else
        printf '系统没有 pkg / apt-get，无法自动安装官方 codex 基础包。\n' >&2
        return 1
    fi
    [ -f "$current_cli" ] && [ ! -L "$current_cli" ] && [ -f "$host_bin" ] && [ ! -L "$host_bin" ]
}

if ! [ -f "$current_cli" ] || [ -L "$current_cli" ] || ! [ -f "$host_bin" ] || [ -L "$host_bin" ]; then
    if ! bootstrap_official; then
        fail '没有找到兼容的 Termux Codex 基础安装；请先运行 pkg install -y codex，再重新运行本安装命令。'
    fi
fi
[ -f "$current_cli" ] && [ ! -L "$current_cli" ] || fail '没有找到兼容的 Termux Codex 基础安装；请先运行 pkg install -y codex 后重试。'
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
    229ffdbe47dfa251a94190b35bfc5348f1f555d1b80c41733cf26325e884c01a|\
    a82017b41171f7b5f256030650818628fb2a5e933d5757004b2ae634ce3b5640|\
    1100d2fdebfba03f3b4298f54bdd6224c5687d0f4bb242472222c1b40a7dd736|\
    "$EXPECTED_CODEX_SHA256") ;;
    *) fail "当前 codex SHA256 未列入支持版本，文件未更改（当前：$current_sha）。" ;;
esac

host_sha=$(sha256sum "$host_bin" | awk '{print $1}')
case "$host_sha" in
    "$EXPECTED_HOST_SHA256"|"$OFFICIAL_HOST_SHA256"|"$OFFICIAL_HOST_SHA256_178") ;;
    *) fail 'codex-code-mode-host 与本包要求不匹配，文件未更改。' ;;
esac
if [ "$current_sha" = "$EXPECTED_CODEX_SHA256" ]; then
    version=$(LD_LIBRARY_PATH="$target_prefix/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" "$current_cli" --version 2>/dev/null || true)
    [ "$version" = 'codex-cli 0.178.0' ] || fail '当前程序哈希通过，但版本输出不符；没有改动文件。'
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
    [ "$available_kib" -ge 786432 ] || fail '内部存储可用空间不足；请至少留出约 127 MiB。'

    work_dir=$(mktemp -d "$temp_root/codex-zh.XXXXXX") || fail '无法创建临时目录。'
    trap 'rm -rf -- "$work_dir"' EXIT HUP INT TERM
    archive_path="$work_dir/$ARCHIVE"
    checksum_path="$archive_path.sha256"
    archive_url="$release_base/$ARCHIVE"
    connections=${CODEX_ZH_CONNECTIONS:-8}
    case "$connections" in
        2|3|4|5|6|7|8|9|10|11|12|13|14|15|16) ;;
        *) fail 'CODEX_ZH_CONNECTIONS 必须是 2 到 16 的整数。' ;;
    esac
    printf '正在下载 Codex 中文包（约 127 MiB）；优先尝试 %s 路并行校验下载。\n' "$connections"
    printf '下载时每完成一段会给出提示；网速慢时可能需要几分钟到几十分钟，请保持终端在前台并耐心等待，不要关闭。\n' >&2

    range_probe="$work_dir/range-probe"
    range_headers="$work_dir/range-probe.headers"
    range_status="$work_dir/range-probe.status"
    parallel_ok=0
    if curl -fLsS --connect-timeout 10 --max-time 30 --range 0-0 --max-filesize 64 --dump-header "$range_headers" \
        -o "$range_probe" -w '%{http_code}' "$archive_url" > "$range_status" 2>/dev/null; then
        probe_code=$(cat "$range_status")
        probe_bytes=$(wc -c < "$range_probe" | awk '{print $1}')
        probe_range=$(awk 'tolower($1)=="content-range:" {value=$2" "$3} END {gsub("\r", "", value); print value}' "$range_headers")
        if [ "$probe_code" = 206 ] && [ "$probe_bytes" = 1 ] \
            && [ "$probe_range" = "bytes 0-0/$EXPECTED_ARCHIVE_SIZE" ]; then
            part_size=$(( (EXPECTED_ARCHIVE_SIZE + connections - 1) / connections ))
            pids=''
            part_index=0
            range_failed=0
            while [ "$part_index" -lt "$connections" ]; do
                start=$((part_index * part_size))
                end=$((start + part_size - 1))
                [ "$end" -lt "$EXPECTED_ARCHIVE_SIZE" ] || end=$((EXPECTED_ARCHIVE_SIZE - 1))
                expected_part_size=$((end - start + 1))
                part_path=$(printf '%s/part.%02d' "$work_dir" "$part_index")
                part_headers="$part_path.headers"
                part_status="$part_path.status"
                part_errors="$part_path.stderr"
                (
                    if curl -fLsS --retry 2 --connect-timeout 20 --max-time 1800 \
                        --speed-limit 1024 --speed-time 30 \
                        --range "$start-$end" --max-filesize "$expected_part_size" \
                        --dump-header "$part_headers" -o "$part_path" -w '%{http_code} %{size_download}' \
                        "$archive_url" > "$part_status" 2> "$part_errors"; then
                        printf '并行分段 %s/%s 下载完成。\n' "$((part_index + 1))" "$connections" >&2
                    else
                        printf '并行分段 %s/%s 下载失败或超时。\n' "$((part_index + 1))" "$connections" >&2
                        exit 1
                    fi
                ) &
                pids="$pids $!"
                part_index=$((part_index + 1))
            done
            for pid in $pids; do
                wait "$pid" || range_failed=1
            done
            if [ "$range_failed" -eq 0 ]; then
                : > "$archive_path"
                part_index=0
                while [ "$part_index" -lt "$connections" ]; do
                    start=$((part_index * part_size))
                    end=$((start + part_size - 1))
                    [ "$end" -lt "$EXPECTED_ARCHIVE_SIZE" ] || end=$((EXPECTED_ARCHIVE_SIZE - 1))
                    expected_part_size=$((end - start + 1))
                    part_path=$(printf '%s/part.%02d' "$work_dir" "$part_index")
                    part_status="$part_path.status"
                    part_headers="$part_path.headers"
                    part_code=$(awk '{print $1}' "$part_status")
                    part_bytes=$(awk '{print $2}' "$part_status")
                    actual_bytes=$(wc -c < "$part_path" | awk '{print $1}')
                    actual_range=$(awk 'tolower($1)=="content-range:" {value=$2" "$3} END {gsub("\r", "", value); print value}' "$part_headers")
                    if [ "$part_code" != 206 ] || [ "$part_bytes" != "$expected_part_size" ] \
                        || [ "$actual_bytes" != "$expected_part_size" ] \
                        || [ "$actual_range" != "bytes $start-$end/$EXPECTED_ARCHIVE_SIZE" ]; then
                        range_failed=1
                        break
                    fi
                    cat "$part_path" >> "$archive_path" || fail '无法合并 Release 分段。'
                    part_index=$((part_index + 1))
                done
                assembled_bytes=$(wc -c < "$archive_path" | awk '{print $1}')
                [ "$assembled_bytes" = "$EXPECTED_ARCHIVE_SIZE" ] || range_failed=1
            fi
            if [ "$range_failed" -eq 0 ]; then
                parallel_ok=1
                printf '并行分段下载完成（%s 路）。\n' "$connections"
            fi
        fi
    fi

    if [ "$parallel_ok" -ne 1 ]; then
        printf '并行分段未完成，改用单连接下载（会显示进度条；如长时间无进展可按 Ctrl+C 后换网络重试）。\n' >&2
        rm -f -- "$archive_path" "$work_dir"/part.* "$work_dir"/range-probe*
        if [ "${CODEX_ZH_USE_ARIA2:-0}" = 1 ] && command -v aria2c >/dev/null 2>&1 \
            && aria2c --allow-overwrite=true --auto-file-renaming=false --file-allocation=none \
                --max-connection-per-server=8 --split=8 --min-split-size=1M --max-tries=3 \
                --retry-wait=2 --connect-timeout=20 --timeout=30 --dir="$work_dir" --out="$ARCHIVE" \
                "$archive_url"; then
            :
        else
            rm -f -- "$archive_path"
            curl -fL --retry 3 --connect-timeout 20 --speed-limit 512 --speed-time 60 "$archive_url" -o "$archive_path" || fail 'Release 包下载失败。'
        fi
    fi
    actual_archive_bytes=$(wc -c < "$archive_path" | awk '{print $1}')
    [ "$actual_archive_bytes" = "$EXPECTED_ARCHIVE_SIZE" ] || fail 'Release 包大小不符。'
    printf '%s  %s\n' "$EXPECTED_ARCHIVE_SHA256" "$ARCHIVE" > "$checksum_path"
    (cd "$work_dir" && sha256sum -c "$checksum_path") || fail '归档 SHA256 校验失败。'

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
[ "$version" = 'codex-cli 0.178.0' ] || fail "安装后版本校验失败（$version）。"
printf '安装成功：%s\n' "$version"
printf '配置、登录、会话和技能保留在本机，没有从仓库下载。\n'
printf '回退命令：sh "%s/rollback.sh"\n' "$bundle_dir"