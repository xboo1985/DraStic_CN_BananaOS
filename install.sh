#!/bin/sh
# DraStic 中文补丁（BananaOS 0.7.0 / 0.8.0 / 0.8.1 版 · 0.8.1.3）· 安装中文完整版 V53_R2（含加速值 OSD）
# 用法：sh install.sh
here="$(cd "$(dirname "$0")" || exit; pwd)"
engine="$here/DS_CN_Payload/ds_cn_patch.sh"
if [ ! -f "$engine" ]; then
	echo "[失败] 缺少引擎文件：$engine"
	echo "请把 DS_CN_Payload 整个文件夹一起复制过来。"
	exit 1
fi
/bin/sh "$engine" "install" "$@"
rc=$?
sync
echo ""
echo "  ---- 报告：$here/DraStic_CN_Result.txt ----"
exit $rc
