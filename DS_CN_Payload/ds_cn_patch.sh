#!/bin/sh
# =====================================================================
#  DraStic 中文补丁 · 引擎 0.8.1.3（BananaOS 0.7.0 / 0.8.0 / 0.8.1 版）
#  适用系统：Anbernic RG DS / RG DS Plus + BananaOS 0.7.0、0.8.0 或 0.8.1
#  目标程序：/data/drastic/drastic   （运行副本，可被补丁替换）
#  出厂副本：/usr/share/drastic/drastic（只读根文件系统，仅作还原参考）
#
#  这一版包含（V53_R2 中文构建，在 V53 基础上加了 R2 真 1x 轻量开关与加速值 OSD）：
#    · 菜单 / 选项 / 按键页全中文
#    · 菜单画布 800×480（与 SuperDrastic 管线的原版画布一致）
#    · 「快速前进」六档倍速：none / 1.1x / 1.3x / 1.5x / 2.0x / 2.5x / 3.0x
#    · R2 轻量开关：游戏中按一下临时切回 1x（实际运行等效 none），再按一下恢复菜单里选的档位
#    · 加速值 OSD：游戏运行时在上屏右上角显示当前倍速（1x / 1.1x … 3.0x），与「显示速度」同字号
#
#  相对 0.6.x 版汉化包，这一版改的是「怎么装、怎么防闪退、怎么还原」：
#    · 识别 BananaOS 0.7.0 / 0.8.0 / 0.8.1，并在报告里写明系统版本与 SuperDrastic 版本
#    · 安装前把现有的即时存档另存一份到 savestates.pre_v070cn/
#    · 报告里列出「记住了上下屏互换」的游戏（可能导致启动即闪退）
#    · 入口脚本改用英文文件名，避免中文文件名在终端里变成问号而无法运行
#
#  0.8.0.1 相对 0.7.0.1 只改文案与体检，一个字节的载荷都没动：
#    · 版本识别加上 BananaOS 0.8.0（官方 0.8.0 的 DraStic 引擎与 0.7.0 逐字节相同，
#      SuperDrastic 也是同一个 commit，所以本包两个版本通用）
#    · 体检报告新增「引擎对账」：系统自带 /usr/share/drastic/drastic 的大小 / sha256 /
#      版本串，与随包基线比对，一眼看出系统是不是换过引擎
#    · 界面文案从「BananaOS 0.7.0」统一改为「BananaOS 0.7.0 / 0.8.0」
#
#  0.8.0.2 相对 0.8.0.1 只改文案，脚本逻辑与载荷都没动：
#    · 安装 / 还原后的提示从「完全退出再重开」改成「重启掌机一次」——真机实测
#      只重开程序时，旧进程与已加载的 libsuperdrastic.so 会把菜单卡住，表现为
#      菜单里点「DraStic 菜单」没反应、点「保存」提示「DraStic 未写入存档状态」
#    · 注意事项新增第 4 条说明这件事
#
#  0.8.0.3 修「装完后一个游戏都打不开」，其余沿用 0.8.0.2 的文案：
#    · 原因：BananaOS 的 run-drastic 只在 /data/drastic/drastic 不存在时，才把
#      /usr/share/drastic 下的 system/ 等文件播种过去。本补丁在首次运行前就放了
#      drastic 进去，播种被整段跳过，system/ 一直是空的 —— DraStic 报
#      FATAL: Could not load system files，任何游戏都是启动即退回
#    · install / force / restore 现在都会先补齐缺失的数据文件（已有的一个都不动），
#      check 会报告数据目录完整性
#
#  0.8.1.0 适配 BananaOS 0.8.1，仍只改版本识别与文案，载荷一个字节都没动：
#    · 版本名单加上 0.8.1（官方 0.8.1 相对 0.8.0 只动了 GPT 引导修复相关 7 个文件，
#      drastic.mk / superdrastic.mk / run-drastic / run-nds 都没改，引擎与随包基线相同）
#    · run-drastic 的首次数据播种仍以 /data/drastic/drastic 存在为前提，本包的
#      seed_data 继续负责补齐 system/ 等文件
#
#  0.8.1.1 修 R2 热键：载荷升级为 V53_R2（2,027,520 字节，sha256 404d19b1…630a）：
#    · V53 的六档倍速直接存在 fast_forward 里，原版 R2 热键会把非零值清成 0，
#      设置里选的 3.0x 被 R2 一下打成 none；再按一下还会被改写成 1（1.1x）
#    · V53_R2 保留菜单里选的档位（fast_forward 不再被 R2 修改），另在 BSS 放一个
#      4 字节标志做临时 1x 开关：按一下 R2 → 1x；再按一下 → 恢复菜单里选的档位。
#      菜单与配置文件里的档位始终不变，重启程序后也还是原来选的档位
#    · 二进制改动：update_input 的快进热键分支跳代码洞切换标志；system_frame_sync 在
#      0xed5c 处先看标志、置位时跳过 fast_forward 加速分支，倍速入口也按 none/1x 处理；
#      PT_LOAD#2 的 p_memsz +0x1000 给标志一个清零 BSS 页；其余字节与旧 V53 完全相同
#    · ident() 仍认得旧 V53（8aae5a76…8e5f）并可直接升级到 V53_R2；载荷自检改为新指纹

#
#  0.8.1.2 加加速值 OSD（载荷升级为 V53_R2，2,027,520 字节，sha256 f5b00600…63e1）：
#    · 游戏运行时在上屏右上角显示当前加速档位（1x / 1.1x / 1.3x / 1.5x / 2.0x / 2.5x / 3.0x），
#      字体与「显示速度」那一行相同（6×10 像素，白色字黑色底），坐标右对齐到上屏最右侧
#    · 显示的档位实时读取菜单的 fast_forward；按 R2 临时 1x 时显示 1x，再按一下恢复所选档位
#    · 跟随「显示速度」开关（show_frame_counter=1 时一起显示），实现只在 update_frame 的
#      OSD 收尾处加一个跳转，把原画面绘制流程完整保留；其余字节与 0.8.1.1 的 V53_R2 一致
#    · ident() 保留对 0.8.1.1 旧 V53_R2（404d19b1…630a）的识别，install 会直接升级到新版
#
#  0.8.1.3 修「R2 显示 1x 但游戏实际没降到 1x」（载荷 f5b00600…63e1 → 5d693cf2…dd4f）：
#    · 0.8.1.2 的临时 1x 标志只改了 system_frame_sync 与倍速限速器两处，主循环 0x1e04c
#      仍然直接读 fast_forward != 0 去跳过音频背压等待 0x88640，导致显示 1x 时游戏仍按
#      加速状态跑（甚至比菜单档位更快），没有真正等效 none
#    · 0.8.1.3 在 0x1e04c 改写跳代码洞 0x3f9e200：临时 1x 标志置位时把 fast_forward 当作 0
#      再走原判断，使 R2 临时 1x 与菜单快速前进选 none 的所有代码路径一致
#    · 菜单 / 配置文件里的 fast_forward 仍保持所选档位不变；再按一次 R2 清标志即恢复
#    · ident() 仍认得 0.8.1.1（404d19b1…630a）与 0.8.1.2（f5b00600…63e1）旧 V53_R2，可一键升级
#
#  用法：
#      sh ds_cn_patch.sh {install|check|restore|force}
#
#  安全设计：
#    · install / restore 只认已知 sha 的程序，未知一律拒绝
#    · force 用于 install 被拒绝时：先备份，再强制写入，仍会读回校验
#    · 写入走「临时文件 -> cmp 校验 -> mv 原子替换」
#    · 写入后重新读回校验；不符立即用备份回滚
#
#  退出码：
#      0  成功 / 幂等
#      1  致命错误：载荷缺失/校验不符、写入或回读失败、未知模式
#      2  拒绝执行 —— 目标身份不明
#      3  环境不满足：目录不存在、分区只读、缺少必要命令
# =====================================================================

MODE="$1"
[ -n "$MODE" ] || MODE="check"

HERE=$(cd "$(dirname "$0")" 2>/dev/null && pwd)
APPS=$(dirname "$HERE")

# ---- 目标与载荷 ----
TARGET=${DS_CN_T_MAIN:-/data/drastic/drastic}
DRDIR=$(dirname "$TARGET")
CFGDIR=${DS_CN_CFGDIR:-/data/drastic/config}
SAVESTATES="$DRDIR/savestates"
SWAPFILE="$CFGDIR/superdrastic-swapped.txt"
FIRMWARE_STOCK=${DS_CN_FIRMWARE_STOCK:-/usr/share/drastic/drastic}
# 载荷文件名：0.7.0.1 起主载荷改名为 drastic.bin，同时兼容旧名 drastic_v53.bin
pick_payload() {
	for n in "$@"; do
		[ -f "$HERE/$n" ] && { echo "$HERE/$n"; return; }
	done
	echo "$HERE/$1"
}
PAY_V53=$(pick_payload "drastic.bin" "drastic_v53.bin")
PAY_STOCK=$(pick_payload "drastic_stock.bin" "drastic_stock_v53.bin")

# ---- 已知指纹 ----
SHA_V53=5d693cf2ef39b915dd0b68f9066f718d5b56d267dcb80d243b8f9821abaddd4f
SIZE_V53=2027520
# 0.8.1.2 的 V53_R2（有加速值 OSD，但临时 1x 未覆盖主循环音频等待）；可升级到 0.8.1.3
SHA_V53_R2_OSD=f5b0060069d13376d57e94f2c16ac0ea96976aaa48e10b4e3b31e52be27e63e1
# 0.8.1.1 的 V53_R2（含 R2 轻量开关，但没有加速值 OSD）；install 可识别并升级到新版 V53_R2
SHA_V53_R2_OLD=404d19b129f566bc2d6162da7ea73f60531bdbcaafd22878c7ec67bd4edc630a
# 0.7.0.1～0.8.1.0 的旧 V53（六档倍速，但 R2 会把档位清成 none）；install 可识别并升级到 V53_R2
SHA_V53_PREV=8aae5a762acf0f6891862c30dcf888f190094396af0b20dd6878268a4df48e5f
# v53-banana 的中文版（汉化相同，但菜单画布仍是 1280×480，菜单文字会变形），可直接升级
SHA_V53_1280=20c4d2e3545855da28806cd6069f7db9e74312ee085c08b2803e34ce5156b4b8
# 更早的中文旧版（无金手指中文转换）
SHA_V53_OLD=3eced7948cea9c13fe11a1fca34f92d684daf7a3de31f3bb359f09ccbd49f734
SHA_V53_OLD2=bc9568d43621eaedd3f6189f5343b3225cc6f37681b08c44b090b37e881468e7
SHA_STOCK=1a08d96a099ba9c0c90a099f49ecb5a32a096709db49c28f7a367c12dfc05ef2
SIZE_STOCK=1411424

# ---- 适配的系统版本（只作提示，不阻断安装） ----
# 0.8.0 的 buildroot/package/drastic/drastic.mk 与 v0.7.0 逐行相同（同一个 ROCKNIX 归档、
# 同样的安装命令），SuperDrastic 也是同一个 commit；v0.8.1 相对 v0.8.0 只改了 GPT 引导修复
# 相关的 7 个文件（VERSION / firstboot / post-image.sh / ci.yml / 文档 / 两个 GPT 工具），
# drastic.mk、superdrastic.mk、run-drastic、run-nds 均无改动，所以三个版本共用这一份载荷。
SUPPORTED_OS="0.7.0 0.8.0 0.8.1"

REPORT=""
say() { REPORT="$REPORT$1
"; echo "$1"; }

sha_of() { sha256sum "$1" 2>/dev/null | sed 's/[[:space:]].*//'; }
fsize_of() { ls -l "$1" 2>/dev/null | awk '{print $5}'; }

write_report() {
	_ok=0
	for _p in "$APPS/DraStic_CN_Result.txt" \
	          "/data/drastic/DraStic_CN_Result.txt" \
	          "/data/banana/logs/DraStic_CN_Result.txt"; do
		mkdir -p "$(dirname "$_p")" 2>/dev/null
		printf '\357\273\277%s\n' "$REPORT" > "$_p" 2>/dev/null && _ok=$((_ok + 1))
	done
	sync
	echo "  报告已写入 $_ok/3 处（如 $APPS/DraStic_CN_Result.txt）"
	[ "$_ok" = "0" ] && echo "  [警告] 三处都写不进去 —— 请以屏幕输出为准"
	return 0
}

# ---------------------------------------------------------------- 工具自检
need_tools() {
	miss=""
	for t in sha256sum cmp cp mv chmod sync sed awk cut mkdir ls df grep pgrep touch rm date; do
		command -v "$t" >/dev/null 2>&1 || miss="$miss $t"
	done
	[ -z "$miss" ] || { say "[失败] 系统缺少必要命令：$miss"; return 1; }
	return 0
}

# ---------------------------------------------------------------- 系统信息
sys_version() {
	v=$(sed -n 's/^VERSION_ID=//p' /etc/os-release 2>/dev/null | tr -d '"')
	[ -n "$v" ] && echo "$v" || echo "未知"
}
sd_version() {
	[ -f /usr/lib/superdrastic/VERSION ] && head -c 64 /usr/lib/superdrastic/VERSION 2>/dev/null || echo "未知"
}

# ---------------------------------------------------------------- 身份判定
# 输出: V53_R2 / V53_R2_OLD（0.8.1.1/0.8.1.2 载荷）/ V53 / V53_1280 / V53_OLD / V53_OLD2 / STOCK / UNKNOWN / MISSING
ident() {
	f="$1"
	[ -f "$f" ] || { echo "MISSING"; return; }
	s=$(sha_of "$f")
	[ "$s" = "$SHA_V53" ] && { echo "V53_R2"; return; }
	[ "$s" = "$SHA_V53_R2_OSD" ] && { echo "V53_R2_OLD"; return; }
	[ "$s" = "$SHA_V53_R2_OLD" ] && { echo "V53_R2_OLD"; return; }
	[ "$s" = "$SHA_V53_PREV" ] && { echo "V53"; return; }
	[ "$s" = "$SHA_V53_1280" ] && { echo "V53_1280"; return; }
	[ "$s" = "$SHA_V53_OLD" ] && { echo "V53_OLD"; return; }
	[ "$s" = "$SHA_V53_OLD2" ] && { echo "V53_OLD2"; return; }
	[ "$s" = "$SHA_STOCK" ] && { echo "STOCK"; return; }
	echo "UNKNOWN"
}

ver_of() {
	grep -a -m1 -o 'r2\.5\.2\.[0-9]' "$1" 2>/dev/null | head -c 12
}

# ---------------------------------------------------------------- 只读挂载
ensure_rw() {
	d="$1"
	if touch "$d/.rwtest.$$" 2>/dev/null; then
		rm -f "$d/.rwtest.$$"
		return 0
	fi
	say "  分区 $d 是只读，尝试 remount rw …"
	mount -o remount,rw "$d" 2>/dev/null
	if touch "$d/.rwtest.$$" 2>/dev/null; then
		rm -f "$d/.rwtest.$$"
		say "  remount 成功"
		return 0
	fi
	say "  [失败] 仍然不可写：$d"
	return 1
}

# ---------------------------------------------------------------- 数据目录补齐
# BananaOS 的 run-drastic 只在 /data/drastic/drastic 不存在时，才把 /usr/share/drastic 下的
# 文件复制过去（首次运行播种）。本补丁在第一次运行之前就把 drastic 放了进去，那一步就被整段
# 跳过，于是 system/ 一直空着 —— DraStic 启动即 FATAL: Could not load system files，
# 任何游戏都打不开。这里按同样的规则补齐：只补缺失的，已有的一个字节都不动。
FW_DIR=$(dirname "$FIRMWARE_STOCK")
seed_missing() {	# <源> <目标>；补上了返回 0
	[ -e "$1" ] || return 1
	[ -e "$2" ] && return 1
	cp -a "$1" "$2" 2>/dev/null || return 1
	say "  补齐 $(echo "$2" | sed "s|^$DRDIR/||")"
	return 0
}
seed_data() {
	[ -d "$FW_DIR" ] || { say "  $FW_DIR 不存在，跳过数据目录补齐"; return 0; }
	[ -d "$DRDIR" ] || mkdir -p "$DRDIR" 2>/dev/null
	[ -d "$DRDIR" ] || { say "  [失败] 无法创建 $DRDIR"; return 1; }
	n=0
	for f in "$FW_DIR"/*; do
		[ -e "$f" ] || continue
		b=${f##*/}
		if [ -d "$f" ]; then
			mkdir -p "$DRDIR/$b" 2>/dev/null
			for g in "$f"/*; do
				[ -e "$g" ] || continue
				seed_missing "$g" "$DRDIR/$b/${g##*/}" && n=$((n + 1))
			done
		else
			seed_missing "$f" "$DRDIR/$b" && n=$((n + 1))
		fi
	done
	sync
	if [ "$n" = "0" ]; then
		say "  数据目录完整，无需补齐"
	else
		say "  已从 $FW_DIR 补齐 $n 个缺失文件（原有的没动）"
	fi
	return 0
}
# 体检：缺了会「进游戏立刻退回」，但缺的是系统文件，不是汉化
check_data() {
	say "    --- 数据目录完整性（缺 system/ 会一进游戏就退回）---"
	miss=0
	for f in "$FW_DIR"/system/drastic_bios_arm9.bin "$FW_DIR"/system/drastic_bios_arm7.bin "$FW_DIR"/game_database.xml "$FW_DIR"/usrcheat.dat; do
		[ -f "$f" ] || continue
		b=${f##*/}
		case "$f" in
		*/system/*) t="$DRDIR/system/$b" ;;
		*) t="$DRDIR/$b" ;;
		esac
		if [ -e "$t" ]; then
			say "      $t  在"
		else
			say "      $t  [缺失]"
			miss=$((miss + 1))
		fi
	done
	if [ "$miss" = "0" ]; then
		say "      => 齐全"
	else
		say "      => [提示] 缺 $miss 个：这不是汉化的问题。运行一次 install.sh 会自动补齐；"
		say "         也可以在掌机上手工复制：cp -a $FW_DIR/system/. $DRDIR/system/"
	fi
}

# ---------------------------------------------------------------- 即时存档备份
backup_savestates() {
	b="$SAVESTATES.pre_v070cn"
	[ -d "$SAVESTATES" ] || { say "  没有即时存档目录，跳过备份"; return 0; }
	n=$(ls "$SAVESTATES"/*.dss 2>/dev/null | wc -l)
	[ "$n" -gt 0 ] || { say "  没有即时存档，跳过备份"; return 0; }
	if [ -d "$b" ]; then
		say "  即时存档备份已存在，保留不动：$b"
		return 0
	fi
	mkdir -p "$b" 2>/dev/null || { say "  [警告] 无法建立备份目录 $b"; return 0; }
	cp -f "$SAVESTATES"/*.dss "$b/" 2>/dev/null
	m=$(ls "$b"/*.dss 2>/dev/null | wc -l)
	if [ "$m" = "$n" ]; then
		say "  已把 $n 份即时存档另存到：$b"
	else
		say "  [警告] 备份不完整（$m/$n 份），原存档未改动"
	fi
	return 0
}

# ---------------------------------------------------------------- 写入（安装与强制安装共用）
# write_target <源文件> <期望sha> <标签>
write_target() {
	src="$1"; want="$2"; label="$3"; t="$TARGET"
	sh_now=$(sha_of "$t")

	dir=$(dirname "$t")
	if [ ! -d "$dir" ]; then
		mkdir -p "$dir" 2>/dev/null || { say "  [失败] 无法创建目录 $dir"; return 3; }
	fi
	ensure_rw "$dir" || return 3

	if command -v pgrep >/dev/null 2>&1 && { pgrep -x drastic >/dev/null 2>&1 || pgrep -f drastic_oga >/dev/null 2>&1; }; then
		say "  【提示】DraStic 正在运行 —— 装机安全，但装完后请重启掌机一次才会生效。"
	fi

	bak="$t.pre_cn.bak"
	if [ -f "$t" ] && [ -f "$bak" ] && [ "$(sha_of "$bak")" = "$SHA_STOCK" ]; then
		say "  已有出厂原版备份，保留不动：$bak"
	elif [ -f "$t" ]; then
		say "  备份 -> $bak"
		cp -f "$t" "$bak" 2>/dev/null || { say "  [失败] 备份失败，中止"; return 3; }
		if [ "$(sha_of "$bak")" != "$sh_now" ]; then
			say "  [失败] 备份校验不符，中止（未改动原文件）"
			return 3
		fi
		chmod 777 "$bak" 2>/dev/null
	fi

	say "  写入$label …"
	tmp="$t.cn.new"
	rm -f "$tmp" 2>/dev/null
	cp -f "$src" "$tmp" 2>/dev/null || { say "  [失败] 写入临时文件失败"; return 3; }
	chmod 777 "$tmp" 2>/dev/null
	sync

	if ! cmp -s "$src" "$tmp"; then
		rm -f "$tmp"
		say "  [失败] 临时文件校验不符，已丢弃；原文件未动"
		return 3
	fi

	mv -f "$tmp" "$t" 2>/dev/null || { say "  [失败] 替换失败"; rm -f "$tmp"; return 3; }
	sync
	chmod 777 "$t" 2>/dev/null

	now=$(sha_of "$t")
	if [ "$now" = "$want" ]; then
		say "  [成功] 已更新为$label"
		say "    sha256=$now"
		[ -f "$bak" ] && say "    回滚用：cp -f $bak $t"
		return 0
	fi

	say "  [异常] 写入后校验不符，自动回滚 …"
	if [ -f "$bak" ] && [ "$(sha_of "$bak")" = "$sh_now" ]; then
		cp -f "$bak" "$t" 2>/dev/null
		sync
		if [ "$(sha_of "$t")" = "$sh_now" ]; then
			say "  已回滚到原状，未造成损失"
		else
			say "  [严重] 回滚后仍不符！请手工执行：cp -f $bak $t"
		fi
	else
		rm -f "$t"
		say "  已删除未校验通过的文件（原本不存在目标文件）"
	fi
	return 3
}

# ---------------------------------------------------------------- 还原
do_restore() {
	t="$TARGET"
	id=$(ident "$t")

	if [ "$id" = "STOCK" ]; then
		say "  当前已是出厂原版，无需还原"
		return 0
	fi
	if [ "$id" = "MISSING" ]; then
		say "  目标不存在，无需还原"
		return 0
	fi

	src=""
	reason=""
	for c in "$t.pre_cn.bak" "$t.pre_v53.bak"; do
		[ -f "$c" ] || continue
		if [ "$(sha_of "$c")" = "$SHA_STOCK" ]; then
			src="$c"; reason="安装时留下的备份"; break
		fi
	done
	if [ -z "$src" ] && [ -f "$PAY_STOCK" ] && [ "$(sha_of "$PAY_STOCK")" = "$SHA_STOCK" ]; then
		src="$PAY_STOCK"; reason="随包出厂原版"
	fi
	if [ -z "$src" ] && [ -f "$FIRMWARE_STOCK" ] && [ "$(sha_of "$FIRMWARE_STOCK")" = "$SHA_STOCK" ]; then
		src="$FIRMWARE_STOCK"; reason="系统自带出厂副本（/usr/share/drastic/drastic）"
	fi

	if [ -z "$src" ]; then
		say "  [无法还原] 既没有可信备份，也没有可用的出厂原版"
		say "    已查找：$t.pre_cn.bak 、 $t.pre_v53.bak 、 $PAY_STOCK 、 $FIRMWARE_STOCK"
		say "    当前文件身份=$id  sha256=$(sha_of "$t")"
		return 2
	fi

	before=$(sha_of "$t")
	say "  还原源：$src（$reason）"
	ensure_rw "$(dirname "$t")" || return 3
	cp -f "$src" "$t" 2>/dev/null || { say "  [失败] 还原失败"; return 3; }
	sync
	chmod 777 "$t" 2>/dev/null
	now=$(sha_of "$t")
	if [ "$now" = "$SHA_STOCK" ]; then
		say "  [成功] 已还原为出厂原版（英文）"
		say "    sha256=$now"
		return 0
	fi
	say "  [失败] 还原后校验不符（sha256=$now），回写还原前的内容 …"
	if [ -f "$t.pre_repair.bak" ] && [ "$(sha_of "$t.pre_repair.bak")" = "$before" ]; then
		cp -f "$t.pre_repair.bak" "$t" 2>/dev/null
		sync
		say "    已回写，当前 sha256=$(sha_of "$t")"
	fi
	return 3
}

# ---------------------------------------------------------------- 环境体检
check_config() {
	say "    --- 「快速前进」当前设置 ---"
	if [ -d "$CFGDIR" ]; then
		hit=0
		for c in "$CFGDIR"/*.cfg; do
			[ -f "$c" ] || continue
			ln=$(grep -a -m1 -i 'fast_forward' "$c" 2>/dev/null)
			[ -n "$ln" ] || continue
			hit=1
			say "      $(basename "$c"): $ln"
		done
		[ "$hit" = "0" ] && say "      （没找到 fast_forward 行；以菜单里看到的为准）"
	else
		say "      （找不到配置目录 $CFGDIR）"
	fi
	say "    --- 记住了「上下屏互换」的游戏 ---"
	if [ -f "$SWAPFILE" ] && [ -s "$SWAPFILE" ]; then
		say "      $SWAPFILE 里有 $(wc -l < "$SWAPFILE") 行："
		sed 's/^/        /' "$SWAPFILE" 2>/dev/null
		say "      提示：这些游戏启动时上下屏是互换的。若某个游戏一启动就闪退，"
		say "            可在游戏里再按一次 L2（或 F + SELECT）取消互换后再试。"
	else
		say "      （没有）"
	fi
	say "    --- 即时存档备份 ---"
	if [ -d "$SAVESTATES.pre_v070cn" ]; then
		say "      $(ls "$SAVESTATES.pre_v070cn"/*.dss 2>/dev/null | wc -l) 份，在 $SAVESTATES.pre_v070cn"
	else
		say "      （没有）"
	fi
}

# ================================================================= 主流程
say "============================================================"
say "  DraStic 中文补丁 · 引擎 0.8.1.3（BananaOS 0.7.0 / 0.8.0 / 0.8.1 版）"
say "  目标版本 V53_R2（中文菜单 + 六档倍速 + R2 真 1x 开关 + 加速值 OSD + 800x480 画布）"
say "============================================================"
say "  模式 = $MODE"
say "  目标 = $TARGET"
say "  系统 = BananaOS $(sys_version)，SuperDrastic $(sd_version)"
_os=$(sys_version)
case " $SUPPORTED_OS " in
	*" $_os "*)
		say "  适配 = 在适配名单内（$SUPPORTED_OS）"
		;;
	*)
		say "  适配 = [提示] 系统版本 $_os 不在适配名单内（$SUPPORTED_OS）"
		say "         引擎若没换版本通常仍可用，先看下面的「引擎对账」。"
		;;
esac
say ""

if ! need_tools; then
	say ""
	say "  结果：环境不满足，未改动任何文件。"
	write_report
	exit 1
fi

# ---------------------------------------------------------------- 载荷自检
say "[0/3] 随包载荷自检"
fatal_v53=0
if [ ! -f "$PAY_V53" ]; then
	say "  中文版载荷：缺失（$PAY_V53）"
	fatal_v53=1
else
	pay_sha=$(sha_of "$PAY_V53")
	say "  中文版载荷：$(fsize_of "$PAY_V53") 字节  sha256=$pay_sha"
	if [ "$pay_sha" = "$SHA_V53" ]; then
		say "      => 校验通过"
	else
		say "      => [失败] 校验不符（期望 $SHA_V53）"
		fatal_v53=1
	fi
fi

fatal_stock=0
if [ ! -f "$PAY_STOCK" ]; then
	say "  出厂原版载荷：缺失（还原时将依赖系统自带副本或备份）"
else
	st_sha=$(sha_of "$PAY_STOCK")
	say "  出厂原版载荷：$(fsize_of "$PAY_STOCK") 字节  sha256=$st_sha"
	if [ "$st_sha" = "$SHA_STOCK" ]; then
		say "      => 校验通过"
	else
		say "      => [警告] 校验不符（期望 $SHA_STOCK）"
		fatal_stock=1
	fi
fi

if [ "$MODE" != "install" ] && [ "$MODE" != "force" ]; then
	fatal_v53=0
fi
say ""

# ---------------------------------------------------------------- 1) 体检
say "[1/3] 当前状态"
if [ -f "$TARGET" ]; then
	id=$(ident "$TARGET")
	say "  $TARGET"
	say "    $(fsize_of "$TARGET") 字节  sha256=$(sha_of "$TARGET")  版本串=$(ver_of "$TARGET")"
	say "    身份=$id"
	case "$id" in
	V53_R2) say "    => 中文完整版 V53_R2（R2 真 1x + 加速值 OSD）" ;;
	V53_R2_OLD) say "    => 旧版 V53_R2（0.8.1.1 / 0.8.1.2 载荷，可运行 install.sh 升级到新版 V53_R2）" ;;
	V53) say "    => 旧中文版 V53（不含 R2 轻量开关，可运行 install.sh 升级到 V53_R2）" ;;
	esac
else
	say "  $TARGET"
	say "    （不存在）"
fi
say ""
say "    --- 引擎对账（系统自带副本 vs 随包基线）---"
if [ -f "$FIRMWARE_STOCK" ]; then
	fw_sha=$(sha_of "$FIRMWARE_STOCK")
	say "      $FIRMWARE_STOCK"
	say "        $(fsize_of "$FIRMWARE_STOCK") 字节  sha256=$fw_sha  版本串=$(ver_of "$FIRMWARE_STOCK")"
	if [ "$fw_sha" = "$SHA_STOCK" ]; then
		say "        => 与随包基线一致：本包适用于当前系统"
	else
		say "        => [警告] 与随包基线不一致：系统换过引擎"
		say "           期望 $SHA_STOCK"
		say "           install 会判为「未知版本」而拒绝；可先用 force-install.sh，"
		say "           并把这段信息发给作者出一版适配"
	fi
else
	say "      $FIRMWARE_STOCK 不存在（不是 BananaOS 布局？）"
fi
say ""
check_data
say ""

# ---------------------------------------------------------------- 2) 环境
say "[2/3] 环境体检"
say "    --- 磁盘空间 ---"
df -h 2>/dev/null | sed 's/^/    /'
say "    --- 运行中的 DraStic ---"
if command -v pgrep >/dev/null 2>&1; then
	if pgrep -x drastic >/dev/null 2>&1 || pgrep -f drastic_oga >/dev/null 2>&1; then
		say "      【提示】DraStic 正在运行，装完请重启掌机一次才生效。"
	else
		say "      未在运行。"
	fi
fi
say "    --- 现有备份 ---"
found=0
for f in "$TARGET.pre_cn.bak" "$TARGET.pre_800.bak" "$TARGET.pre_repair.bak" "$TARGET.pre_v53.bak"; do
	[ -f "$f" ] || continue
	found=1
	say "      $(fsize_of "$f") 字节  $(sha_of "$f")"
	say "        $f"
done
[ "$found" = "0" ] && say "      （无）"
say ""
check_config
say ""

# ---------------------------------------------------------------- 3) 执行
say "[3/3] 执行 $MODE"
rc=0
case "$MODE" in
check)
	say "    （体检模式：不改动任何文件）"
	;;
install)
	if [ "$fatal_v53" = "1" ]; then
		say "  [跳过] 中文版载荷不可用，一个字节都没有改动。"
		rc=1
	else
		id=$(ident "$TARGET")
		say "  --- 先补齐数据目录（只读补齐，不改配置）---"
		seed_data || rc=$?
		case "$id" in
		V53_R2)
			say "  已是中文完整版（V53_R2，R2 真 1x + 加速值 OSD），无需处理"
			say "    sha256=$(sha_of "$TARGET")"
			;;
		V53_R2_OLD)
			say "  识别为：旧版 V53_R2（0.8.1.1 / 0.8.1.2 载荷），将升级到新版 V53_R2"
			write_target "$PAY_V53" "$SHA_V53" "中文完整版 V53_R2（R2 真 1x + 加速值 OSD）" || rc=$?
			;;
		V53)
			say "  识别为：旧中文版 V53（无 R2 轻量开关），将升级为 V53_R2"
			write_target "$PAY_V53" "$SHA_V53" "中文完整版 V53_R2（R2 真 1x + 加速值 OSD）" || rc=$?
			;;
		STOCK|V53_1280|V53_OLD|V53_OLD2|MISSING)
			backup_savestates
			case "$id" in
			STOCK) say "  识别为：出厂原版（英文，未打补丁）" ;;
			V53_1280) say "  识别为：v53-banana 的中文版（菜单画布 1280×480），将升级为 800×480 画布版 V53_R2" ;;
			V53_OLD|V53_OLD2) say "  识别为：V53 旧版，将升级为 V53_R2" ;;
			MISSING) say "  目标不存在，将新建" ;;
			esac
			write_target "$PAY_V53" "$SHA_V53" "中文完整版 V53_R2" || rc=$?
			;;
		*)
			say "  [拒绝] 未知版本，未做任何修改"
			say "    大小=$(fsize_of "$TARGET")  sha256=$(sha_of "$TARGET")  版本串=$(ver_of "$TARGET")"
			say "    => 这与随包的基线对不上。可运行 force-install.sh 强制安装（会先备份），"
			say "       或把这段信息发给作者，出一版适配。"
			rc=2
			;;
		esac
	fi
	;;
force)
	if [ "$fatal_v53" = "1" ]; then
		say "  [失败] 中文版载荷不可信，拒绝写入。请重新完整复制 DS_CN_Payload 后重试。"
		rc=1
	else
		say "  --- 先补齐数据目录（只读补齐，不改配置）---"
		seed_data || rc=$?
		backup_savestates
		say "  强制安装：即使目标身份不明也写入（已先备份）"
		write_target "$PAY_V53" "$SHA_V53" "中文完整版 V53_R2" || rc=$?
	fi
	;;
restore)
	do_restore || rc=$?
	say "  --- 补齐数据目录（还原后同样需要，否则一进游戏就退回）---"
	[ "$rc" = "0" ] && { seed_data || rc=$?; }
	;;
*)
	say "    [失败] 未知模式 $MODE"
	rc=1
	;;
esac

say ""
say "============================================================"
case "$MODE" in
install|force)
	if [ "$rc" = "0" ]; then
		say "  结果：安装完成。"
		say "  ★ 请重启掌机一次（只重开程序不够，见第 4 条）。"
		say ""
		say "  ★ BananaOS 0.7.0 / 0.8.0 / 0.8.1 下的注意事项："
		say "    0) 0.7.0 / 0.8.0 / 0.8.1 的 DraStic 引擎是同一份，本包三个版本通用；"
		say "       系统升级不会覆盖已装的汉化（引擎放在 /data 就不会被重置）。"
		say "    1) 中文程序是独立编译的旧版本，官方 SuperDrastic 只对官方原版程序"
		say "       做过适配；在 0.7.0 / 0.8.0 / 0.8.1 上如果出现闪退，运行 restore.sh 即可回到原版。"
		say "    2) 不要读取以前（旧系统或旧汉化版下）保存的即时存档；"
		say "       请进游戏后重新存一份新的。安装前的旧存档已另存到 savestates.pre_v070cn/。"
		say "    3) 如果某个游戏一启动就闪退，先在游戏里取消「上下屏互换」再试。"
		say "    4) 装完务必重启掌机一次：只重开程序不够，旧进程和它加载过的"
		say "       libsuperdrastic.so 会把菜单卡住 —— 表现为菜单里点「DraStic 菜单」"
		say "       没反应、点「保存」提示「DraStic 未写入存档状态」。重启即恢复。"
		say "    5) 如果所有游戏都是「点开就退回」，看体检报告的数据目录完整性："
		say "       system/ 缺文件时 DraStic 会报 Could not load system files 并秒退。"
		say "       运行一次 install.sh 会自动补齐（与汉化无关，原版同样会这样）。"
		say ""
		say "  装好之后怎么用倍速："
		say "    进游戏 -> 按 M 键开菜单 -> 更改选项 -> 快速前进"
		say "    可选 none / 1.1x / 1.3x / 1.5x / 2.0x / 2.5x / 3.0x"
		say "    · 2.0x 与 3.0x 渲染帧率约 60fps，最快也最顺（推荐）"
		say "    · none = 关闭加速，行为与旧版完全一致"
		say "    · R2 轻量开关：游戏中按一下 R2 临时切回 1x（实际运行等效 none），再按一下恢复这里选的档位"
		say "      （设置里的档位保持不变，不会再被 R2 改成 none；0.8.1.3 起 1x 真正降到原速）"
		say "    · 加速值 OSD：游戏运行时上屏右上角显示当前倍速（1x / 1.1x … 3.0x）"
		say "      与左上角「显示速度」统计行同字号，随该开关一起显示/隐藏"
		say "    · 改完退回游戏即可生效，不需要重启程序"
	else
		say "  结果：未能安装（见上面 [拒绝]/[失败]/[跳过] 行）。"
		say "  ★ 未完成的项目一律没动原文件，机器是安全的。"
		if [ "$rc" = "1" ]; then
			say "  ★ 提示是「载荷校验不符/缺失」：重新完整复制一次 DS_CN_Payload 文件夹再试。"
		elif [ "$rc" = "2" ]; then
			say "  ★ 提示是「未知版本/拒绝」：可运行 force-install.sh 强制安装，或把报告发回。"
		else
			say "  ★ 提示是「环境不满足」：看上面磁盘空间，多半是分区写满了。"
		fi
	fi
	;;
restore)
	if [ "$rc" = "0" ]; then
		say "  结果：还原完成。记得重启掌机一次。"
		say ""
		say "  ★ 还原之后，请先在菜单里把「快速前进」选成 none，再进游戏。"
		say "    原因：还原回去的是出厂原版，它的「快速前进」只认 开/关 两档，"
		say "    而中文版的档位在配置文件里存的是 1..6。"
	else
		say "  结果：还原未完成，见上面提示。"
	fi
	;;
check) say "  结果：体检完成（未改动任何文件）。" ;;
esac
say "============================================================"

write_report

case "$MODE" in
install|force|restore) [ "$rc" = "0" ] && exit 0 || exit "$rc" ;;
esac
exit 0
