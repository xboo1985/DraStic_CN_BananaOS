#!/bin/sh
# DraStic 中文汉化版 —— 设备端安装脚本
# 适用：BananaOS 0.8.1 / ROCKNIX（AArch64 Linux）
#
#   sh install.sh                                  # 自动探测安装目录
#   DRASTIC_DIR=/banana/drastic sh install.sh      # 手动指定目录
#
# 行为：校验包内二进制 -> 备份设备原版 -> 原子替换 -> 修正 threaded_3d
set -eu

PKG_DIR=$(CDPATH= cd -P "$(dirname "$0")" && pwd)
NEW="$PKG_DIR/drastic"
EXPECTED="cc3c4a447f7c956940c2ed3c8d784d9c"
BACKUP_NAME="drastic.orig.bak"

log()  { printf '[install] %s\n' "$*"; }
warn() { printf '[install] WARN: %s\n' "$*" >&2; }
die()  { printf '[install] ERROR: %s\n' "$*" >&2; exit 1; }

md5of() {
    if command -v md5sum >/dev/null 2>&1; then
        # keep only hex digits: some md5sum builds prefix the hash with '\'
        md5sum "$1" | awk '{gsub(/[^0-9a-fA-F]/,"",$1); print tolower($1)}'
    elif command -v md5 >/dev/null 2>&1; then
        md5 -q "$1" 2>/dev/null | awk '{gsub(/[^0-9a-fA-F]/,""); print tolower($0)}' || true
    else
        printf '%s' ""
    fi
}

# ---- 1. 校验包内二进制 --------------------------------------------------
[ -f "$NEW" ] || die "安装包不完整：缺少 drastic 文件。"
GOT=$(md5of "$NEW")
if [ -n "$GOT" ]; then
    [ "$GOT" = "$EXPECTED" ] || die "包内二进制校验失败：$GOT（应为 $EXPECTED）。请重新下载安装包。"
    log "包内二进制校验通过：$GOT"
else
    warn "本设备找不到 md5sum，跳过二进制校验（建议先在电脑上核对 checksums.md5）。"
fi

# ---- 2. 定位安装目录 ----------------------------------------------------
TARGET=""
for d in "${DRASTIC_DIR:-}" \
         /banana/drastic \
         /storage/.config/drastic \
         "$HOME/.config/drastic" \
         /banana/Emulators/drastic \
         /opt/drastic \
         /usr/local/drastic; do
    [ -n "$d" ] || continue
    if [ -d "$d" ] && [ -f "$d/drastic" ]; then
        TARGET="$d"
        break
    fi
done

if [ -z "$TARGET" ]; then
    if [ -n "${DRASTIC_DIR:-}" ] && [ -d "$DRASTIC_DIR" ]; then
        TARGET="$DRASTIC_DIR"
    else
        die "未找到已安装的 DraStic。
请先在系统里安装 DraStic，或显式指定目录：
  DRASTIC_DIR=/your/drastic/dir sh $0"
    fi
fi

DEST="$TARGET/drastic"
BAK="$TARGET/$BACKUP_NAME"
CFG="$TARGET/config/drastic.cfg"
log "目标目录：$TARGET"

# ---- 3. 避免重复安装 ----------------------------------------------------
CUR=$(md5of "$DEST" 2>/dev/null || true)
if [ "$CUR" = "$EXPECTED" ]; then
    log "当前已经是这个汉化版本，无需重复安装。"
    exit 0
fi

# ---- 4. 备份原版 --------------------------------------------------------
if [ -e "$BAK" ]; then
    log "检测到已有备份 $BAK，保留不动。"
else
    [ -f "$DEST" ] || die "$TARGET 下找不到 drastic，无法备份。"
    cp -p "$DEST" "$BAK" || die "备份失败，请检查目录写权限。"
    log "原版已备份到 $BAK"
fi

# ---- 5. 保留原文件权限 --------------------------------------------------
MODE=$(stat -c '%a' "$DEST" 2>/dev/null || true)
case "$MODE" in
    ''|*[!0-9]*) MODE=755 ;;
esac

# ---- 6. 原子替换 --------------------------------------------------------
TMP="$TARGET/.drastic.cjk.install.$$"
cp "$NEW" "$TMP" || die "复制失败，请检查剩余空间。"
chmod "$MODE" "$TMP" || die "设置权限失败。"
chmod a+x "$TMP" 2>/dev/null || true   # 即使原版权限异常也保证可执行
if ! mv -f "$TMP" "$DEST"; then
    rm -f "$TMP" 2>/dev/null || true
    die "替换失败。请先关闭所有正在运行的游戏与 DraStic 后重试。"
fi
log "安装完成：$DEST（权限 $MODE，md5 $EXPECTED）"

# ---- 7. 修正 threaded_3d（汉化渲染层与多线程 3D 冲突会闪退）--------------
if [ -f "$CFG" ]; then
    if grep -q '^threaded_3d' "$CFG" 2>/dev/null; then
        if grep -Eq '^threaded_3d[[:space:]]*=[[:space:]]*1[[:space:]]*$' "$CFG"; then
            cp -p "$CFG" "$CFG.cjk.bak" 2>/dev/null || true
            TMP_CFG="$CFG.cjk.tmp.$$"
            awk '
                /^threaded_3d[[:space:]]*=/ { sub(/=[[:space:]]*1[[:space:]]*$/, "=0") }
                { print }
            ' "$CFG" > "$TMP_CFG" && mv -f "$TMP_CFG" "$CFG"
            log "已将 threaded_3d 改为 0；原配置备份在 $CFG.cjk.bak"
        fi
    fi
fi

log "如需还原原版，请在安装包目录执行：sh uninstall.sh"
