#!/bin/sh
# DraStic 中文补丁（BananaOS 0.7.0 / 0.8.0 / 0.8.1 版 · 0.8.1.3）· 还原为出厂原版
# 用法：sh restore.sh
here="$(cd "$(dirname "$0")" || exit; pwd)"
engine="$here/DS_CN_Payload/ds_cn_patch.sh"
if [ ! -f "$engine" ]; then
	echo "[失败] 缺少引擎文件：$engine"
	echo "请把 DS_CN_Payload 整个文件夹一起复制过来。"
	exit 1
fi
/bin/sh "$engine" "restore" "$@"
rc=$?
sync
echo ""
echo "  ---- 报告：$here/DraStic_CN_Result.txt ----"
exit $rc
