#!/data/data/com.termux/files/usr/bin/sh
set -eu

PREFIX=${PREFIX:-/data/data/com.termux/files/usr}
MIRROR_DIR="$PREFIX/etc/termux/mirrors/chinese_mainland"
APPLY=0
case "${1:-}" in
    '') ;;
    --apply) APPLY=1 ;;
    -h|--help)
        printf '用法：sh mirror-speed-test.sh [--apply]\n不带参数仅测速；--apply 会备份配置、选择本机测试最快的官方大陆镜像，并执行 APT 更新。\n'
        exit 0
        ;;
    *) printf '未知参数：%s\n' "$1" >&2; exit 1 ;;
esac

for command_name in apt-cache curl mktemp awk sort sed head; do
    command -v "$command_name" >/dev/null 2>&1 || {
        printf '缺少 %s；先运行 pkg install -y curl。\n' "$command_name" >&2
        exit 1
    }
done

PACKAGE_PATH=$(apt-cache show libllvm 2>/dev/null | sed -n 's/^Filename: //p' | head -n 1)
[ -n "$PACKAGE_PATH" ] || {
    printf '本机 APT 索引里找不到 libllvm。先运行 pkg update。\n' >&2
    exit 1
}
[ -d "$MIRROR_DIR" ] || {
    printf '找不到 Termux 官方大陆镜像列表：%s\n' "$MIRROR_DIR" >&2
    exit 1
}
for rel in sources.list sources.list.d/root.list sources.list.d/x11.list; do
    source="$PREFIX/etc/apt/$rel"
    if [ -e "$source" ] || [ -L "$source" ]; then
        [ -f "$source" ] || [ -L "$source" ] || {
            printf '%s 不是普通文件或符号链接，不覆盖软件源配置。\n' "$source" >&2
            exit 1
        }
    fi
done

TMP_BASE=${TMPDIR:-$PREFIX/tmp}
mkdir -p "$TMP_BASE"
WORK=$(mktemp -d "$TMP_BASE/termux-mirror-probe.XXXXXX")
RESULTS="$WORK/results"
: > "$RESULTS"
BACKUP=''
APPLIED=0
RESTORED=0

restore_configuration() {
    [ -n "$BACKUP" ] || return 0
    sh "$BACKUP/restore.sh"
    RESTORED=1
    APPLIED=0
}

cleanup() {
    status=$?
    trap - EXIT HUP INT TERM
    if [ "$status" -ne 0 ] && [ "$APPLIED" -eq 1 ] && [ "$RESTORED" -eq 0 ]; then
        if restore_configuration; then
            printf '失败退出时已恢复原软件源配置。\n' >&2
        else
            printf '自动恢复失败；请运行备份中的恢复脚本：%s/restore.sh\n' "$BACKUP" >&2
        fi
    fi
    rm -rf -- "$WORK"
    exit "$status"
}
trap cleanup EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM

printf '测试本机当前 APT 索引对应的同一个 libllvm 包：%s\n' "${PACKAGE_PATH##*/}"
if [ "$APPLY" -eq 1 ]; then
    printf '每个 Termux 官方大陆镜像仅抽取前 256 KiB 测速；测速阶段不改配置，随后备份并切换到最快镜像。\n\n'
else
    printf '每个 Termux 官方大陆镜像仅抽取前 256 KiB；仅测速，不改 APT 配置。\n\n'
fi

for name in mirrors.ustc.edu.cn mirrors.pku.edu.cn mirrors.bfsu.edu.cn \
            mirrors.tuna.tsinghua.edu.cn mirrors.aliyun.com mirror.iscas.ac.cn \
            mirrors.hust.edu.cn mirrors.zju.edu.cn; do
    entry="$MIRROR_DIR/$name"
    [ -f "$entry" ] || continue
    base=$(sed -n 's/^MAIN="\([^"]*\)"/\1/p' "$entry" | head -n 1)
    [ -n "$base" ] || continue
    url="${base%/}/$PACKAGE_PATH"
    output="$WORK/$name.part"
    result=$(curl -fLsS --connect-timeout 5 --max-time 12 \
        --range 0-262143 --max-filesize 262144 -o "$output" \
        -w '%{http_code} %{size_download} %{speed_download}' "$url" 2>/dev/null) || result='0 0 0'
    set -- $result
    status=${1:-0}
    bytes=${2:-0}
    speed=${3:-0}
    case "$speed" in *[!0-9.]*|'') speed=0 ;; esac
    if [ "$status" = 206 ] && [ "$bytes" = 262144 ]; then
        printf '%s\t%s\t%s\t%s\n' "$speed" "$name" "$bytes" "$status" >> "$RESULTS"
    fi
done

if [ ! -s "$RESULTS" ]; then
    printf '本次没有镜像完成 256 KiB Range 抽测；保留当前软件源。\n'
    exit 1
fi

printf '按本次单连接抽测速度排序（KB/s）；地区与运营商不同，结果可能不同：\n'
sort -rn -k1,1 "$RESULTS" | awk 'BEGIN {printf "%-10s %-30s %s\n", "KB/s", "镜像", "HTTP"} {printf "%-10.1f %-30s %s\n", $1/1024, $2, $4}'
best=$(sort -rn -k1,1 "$RESULTS" | head -n 1 | awk '{print $2}')
if [ "$APPLY" -eq 0 ]; then
    printf '\n如要切换到本次最快的 %s，可运行同一条命令加 --apply（自动备份并切换），或用 termux-change-repo 手动选择该主机。\n' "$best"
    printf '本次只测速，未更改软件源。\n'
    exit 0
fi

command -v apt-get >/dev/null 2>&1 || { printf '缺少 apt-get，未更改软件源。\n' >&2; exit 1; }
chosen="$PREFIX/etc/termux/chosen_mirrors"
[ ! -d "$chosen" ] || [ -L "$chosen" ] || {
    printf 'chosen_mirrors 是真实目录，不覆盖；请用 termux-change-repo 手动选择。\n' >&2
    exit 1
}
if [ -e "$chosen" ] && [ ! -f "$chosen" ] && [ ! -L "$chosen" ]; then
    printf 'chosen_mirrors 不是普通文件或符号链接，不覆盖。\n' >&2
    exit 1
fi

# Validate every source definition before writing any APT configuration.
entry="$MIRROR_DIR/$best"
main_url=$(sed -n 's/^MAIN="\([^"]*\)"/\1/p' "$entry" | head -n 1)
case "$main_url" in https://*) ;; *) printf '镜像定义不是 HTTPS，未更改软件源。\n' >&2; exit 1 ;; esac
for kind in root x11; do
    list="$PREFIX/etc/apt/sources.list.d/$kind.list"
    [ -e "$list" ] || [ -L "$list" ] || continue
    [ -f "$list" ] && [ ! -L "$list" ] || {
        printf '%s 不是普通文件，不覆盖软件源配置。\n' "$list" >&2
        exit 1
    }
    case "$kind" in root) field=ROOT ;; x11) field=X11 ;; esac
    url=$(sed -n "s/^$field=\"\\([^\"]*\\)\"/\\1/p" "$entry" | head -n 1)
    case "$url" in https://*) ;; *) printf '%s 镜像定义缺失或不是 HTTPS，未更改软件源。\n' "$kind" >&2; exit 1 ;; esac
done

backup_root="$PREFIX/var/backups/codex-zh-mirrors"
mkdir -p "$backup_root"
BACKUP=$(mktemp -d "$backup_root/change.XXXXXX")
chmod 700 "$BACKUP"
printf '%s\n' "$PREFIX" > "$BACKUP/prefix"
for rel in sources.list sources.list.d/root.list sources.list.d/x11.list; do
    source="$PREFIX/etc/apt/$rel"
    name=$(printf '%s' "$rel" | tr '/' '_')
    if [ -L "$source" ]; then
        readlink "$source" > "$BACKUP/$name.link"
    elif [ -f "$source" ]; then
        cp -p "$source" "$BACKUP/$name"
    elif [ -e "$source" ]; then
        printf '%s 不是普通文件或符号链接，不覆盖软件源配置。\n' "$source" >&2
        exit 1
    fi
done
if [ -L "$chosen" ]; then
    readlink "$chosen" > "$BACKUP/chosen.link"
elif [ -f "$chosen" ]; then
    cp -p "$chosen" "$BACKUP/chosen.file"
fi
cat > "$BACKUP/restore.sh" <<'RESTORE'
#!/data/data/com.termux/files/usr/bin/sh
set -eu
DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
PREFIX=$(cat "$DIR/prefix")
for rel in sources.list sources.list.d/root.list sources.list.d/x11.list; do
    name=$(printf '%s' "$rel" | tr '/' '_')
    target="$PREFIX/etc/apt/$rel"
    if [ -f "$DIR/$name" ]; then
        rm -f -- "$target"
        cp -p "$DIR/$name" "$target"
    elif [ -f "$DIR/$name.link" ]; then
        rm -f -- "$target"
        ln -s "$(cat "$DIR/$name.link")" "$target"
    else
        rm -f -- "$target"
    fi
done
chosen="$PREFIX/etc/termux/chosen_mirrors"
if [ -L "$chosen" ] || [ -f "$chosen" ]; then rm -f -- "$chosen"; fi
if [ -f "$DIR/chosen.link" ]; then
    ln -s "$(cat "$DIR/chosen.link")" "$chosen"
elif [ -f "$DIR/chosen.file" ]; then
    cp -p "$DIR/chosen.file" "$chosen"
fi
printf '已恢复更换前的软件源；按需运行 pkg update 刷新索引。\n'
RESTORE
chmod 700 "$BACKUP/restore.sh"

# Only read URLs from the trusted Termux-installed mirror definitions.
APPLIED=1
write_apt_list() {
    target=$1
    content=$2
    temporary="$target.codex-zh.$$"
    printf '%s\n' "$content" > "$temporary"
    chmod 644 "$temporary"
    mv -f "$temporary" "$target"
}
write_apt_list "$PREFIX/etc/apt/sources.list" "deb $main_url stable main"
for kind in root x11; do
    list="$PREFIX/etc/apt/sources.list.d/$kind.list"
    [ -f "$list" ] || continue
    case "$kind" in root) field=ROOT; suite='root stable' ;; x11) field=X11; suite='x11 main' ;; esac
    url=$(sed -n "s/^$field=\"\\([^\"]*\\)\"/\\1/p" "$entry" | head -n 1)
    write_apt_list "$list" "deb $url $suite"
done
if [ -L "$chosen" ] || [ -f "$chosen" ]; then rm -f -- "$chosen"; fi
ln -s "$entry" "$chosen"
printf '\n已选择本机本次测速最快的 %s；正在通过 APT 验证签名并更新索引。\n' "$best"
if ! apt-get -o APT::Update::Error-Mode=any update; then
    restore_configuration
    printf 'APT 更新失败，原软件源配置已恢复。\n' >&2
    exit 1
fi
APPLIED=0
printf '\n镜像切换完成。恢复命令：sh "%s/restore.sh"\n' "$BACKUP"
