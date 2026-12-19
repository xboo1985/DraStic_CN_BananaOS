#!/bin/sh
# DraStic 中文汉化版 —— 设备端卸载 / 还原脚本
# 把安装前备份的原版 drastic 放回去，并恢复被修改的配置。
set -eu

BACKUP_NAME="drastic.orig.bak"

log()  { printf '[uninstall] %s\n' "$*"; }
die()  { printf '[uninstall] ERROR: %s\n' "$*" >&2; exit 1; }

# ---- 定位安装目录 -------------------------------------------------------
TARGET=""
for d in "${DRASTIC_DIR:-}" \
         /banana/drastic \
         /storage/.config/drastic \
         "$HOME/.config/drastic" \
         /banana/Emulators/drastic \
         /opt/drastic \
         /usr/local/drastic; do
    [ -n "$d" ] || continue
    if [ -d "$d" ] && [ -f "$d/$BACKUP_NAME" ]; then
        TARGET="$d"
        break
    fi
done
[ -n "$TARGET" ] || die "没有找到带 $BACKUP_NAME 备份的 DraStic 目录，无法自动还原。
可手动删除汉化版，再用系统包管理器重新安装 DraStic。"

DEST="$TARGET/drastic"
BAK="$TARGET/$BACKUP_NAME"
CFG="$TARGET/config/drastic.cfg"
log "目标目录：$TARGET"

[ -f "$BAK" ] || die "备份文件 $BAK 不存在，无法还原。"

MODE=$(stat -c '%a' "$BAK" 2>/dev/null || true)
case "$MODE" in
    ''|*[!0-9]*) MODE=755 ;;
esac

TMP="$TARGET/.drastic.cjk.uninstall.$$"
cp -p "$BAK" "$TMP" || die "复制备份失败。"
chmod "$MODE" "$TMP" || die "设置权限失败。"
chmod a+x "$TMP" 2>/dev/null || true
if ! mv -f "$TMP" "$DEST"; then
    rm -f "$TMP" 2>/dev/null || true
    die "还原失败。请先关闭所有游戏与 DraStic 后重试。"
fi
rm -f "$BAK"
log "原版已还原：$DEST（权限 $MODE）"

if [ -f "$CFG.cjk.bak" ]; then
    mv -f "$CFG.cjk.bak" "$CFG" 2>/dev/null || true
    log "已恢复原配置文件 $CFG"
fi

log "卸载完成。游戏存档与金手指文件未做任何改动。"
