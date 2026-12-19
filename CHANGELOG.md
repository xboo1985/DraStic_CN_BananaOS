# 变更记录

## v0.8.1.3 — 2026-12-19

修真机反馈的 **按 R2 后右上角显示 1x，但游戏实际没有降到 1x** 的问题。系统适配范围仍是 BananaOS **0.7.0 / 0.8.0 / 0.8.1**。

**原因**：0.8.1.2 的临时 1x 标志只接进了 `system_frame_sync` 的加速分支（`0xed5c`）和六档倍速限速器（`0x3f9d940`），主循环 `0x1e04c` 仍直接读 `fast_forward != 0` 并据此跳过音频背压等待 `0x88640`，导致显示 1x 时游戏仍按加速态运行，没有真正等效 `none`。

**改动（V53_R2 载荷升级为 `5d693cf2…dd4f`）**：

- 新载荷 `drastic.bin`：2,027,520 字节，sha256 `5d693cf2ef39b915dd0b68f9066f718d5b56d267dcb80d243b8f9821abaddd4f`
- 在 `0x1e04c`（原 `ldr w0, [x22, #0x1a04]`）改跳代码洞 `0x3f9e200`：读取 `fast_forward` 后再查临时 1x 标志 `0x3f33100`，标志置位时把该值视作 0 再走原判断；其余与 0.8.1.2 载荷逐字节一致
- 菜单与配置里的 `fast_forward` 仍保持所选档位不变；按第二次 R2 清标志恢复所选加速档位
- `ds_cn_patch.sh`：`SHA_V53` 改为新指纹，新增 `SHA_V53_R2_OSD=f5b00600…63e1` 并继续识别 0.8.1.1 的 `SHA_V53_R2_OLD=404d19b1…630a`；两者都归入 `V53_R2_OLD` 并在 `install` 时升级到新版 V53_R2
- 入口脚本、README / README.txt / CHANGELOG 同步到 0.8.1.3；打包目录 `DraStic_CN_BananaOS_v0.8.1.3/`

**验证**：

- 反汇编核对：`0x1e04c` 跳 `0x3f9e200`，代码洞检查 `fast_forward` 与 `0x3f33100` 标志，标志置位时 `w0=0`，分支回 `0x1e05c` / `0x1de3c` 与原逻辑一致
- `bash -n` 5 个入口/引擎脚本通过；Git Bash 沙箱完成全新安装 / 幂等 / 检查 / 0.8.1.1 与 0.8.1.2 旧载荷升级 / 还原，全部通过
- 真机（RG DS Plus / BananaOS `0.8.1-cn2`）：新载荷已原子部署到 `/data/drastic/drastic`（sha256 回读一致，旧 V53_R2 备份为 `drastic.v53r2osd.bak`）；待完全退出重开游戏确认 R2 实际速度与 OSD 同步

## v0.8.1.2 — 2026-12-19

加 **加速值 OSD**：游戏运行时在**上屏右上角**显示当前实际加速倍率（`1x` / `1.1x` / `1.3x` / `1.5x` / `2.0x` / `2.5x` / `3.0x`），字号与左上角「显示速度」统计行完全相同（6×10 像素、白字黑底），右对齐到上屏最右侧。系统适配范围仍是 BananaOS **0.7.0 / 0.8.0 / 0.8.1**。

**改动（载荷升级为 V53_R2 + 加速值 OSD）**：

- 新载荷 `drastic.bin`：2,027,520 字节，sha256 `f5b0060069d13376d57e94f2c16ac0ea96976aaa48e10b4e3b31e52be27e63e1`
- 定位到原版「显示速度」OSD 的实际绘制路径：`update_frame` 在 `show_frame_counter != 0` 时拼出左上角速度统计行（6×10 ASCII 小字，白字黑底）并调用原版小字号字体包装 `0x3f9db00` 画到上屏；上屏缓冲为 512×384，文本按 6 像素字宽右对齐到 x=512
- 在 OSD 收尾 `0x31108`（原 `b 0x30e60`）改跳附加段代码洞 `0x3f9e100`：读取 `fast_forward` 与 R2 临时 1x 标志 `0x3f33100`，从 7 个固定字符串里选出当前档位，按字符数算右对齐 x（4 字符 x=488，2 字符 `1x` x=500），y=0 与左上角统计行同高，调用 `0x3f9db00` 绘制后跳回 `0x30e60`
- 显示实时联动菜单档位与 R2 临时 1x 开关；跟随「显示速度」开关一起显示/隐藏
- 除 `0x31108` 的 4 字节跳转与代码洞/字符串外，其余字节与 0.8.1.1 的 V53_R2（`404d19b1…630a`）逐字节一致
- `ds_cn_patch.sh`：`SHA_V53` 改为新指纹，新增 `SHA_V53_R2_OLD=404d19b1…630a`；`ident()` 保留旧 V53_R2 身份并在 `install` 时升级到新版；版本/文案同步到 0.8.1.2
- 入口脚本注释、README / README.txt / CHANGELOG 同步更新到 0.8.1.2；打包目录 `DraStic_CN_BananaOS_v0.8.1.2/`

**验证**：

- 反汇编核对：`0x31108` 跳 `0x3f9e100`，代码洞读取配置链 `*x19+0xf8000 -> +0x3a68 -> +0x85a04`（即 `fast_forward`）与 `0x3f33100` 标志，字符串表 7 项各 8 字节对齐；回跳 `0x30e60` 正确
- `bash -n` 5 个入口/引擎脚本通过；全新安装 / 幂等 / 旧 V53_R2 升级 / 检查 / 还原在 Git Bash 沙箱通过
- 真机（RG DS Plus / BananaOS `0.8.1-cn2`）：新载荷已原子部署到 `/data/drastic/drastic`（sha256 回读一致，旧 V53_R2 备份为 `drastic.v53r2.bak`）；待重进游戏确认右上角显示

## v0.8.1.1 — 2026-12-19

修真机反馈的 **R2 按键把加速档位打成 none** 的问题。系统适配范围仍是 BananaOS **0.7.0 / 0.8.0 / 0.8.1**。

**现象**：DraStic 菜单选了 3.0x 加速，游戏中按 R2 立刻掉回 1x，回菜单看「快速前进」已变成 `none`。

**原因**：中文 V53 的六档倍速直接复用原版的 `fast_forward` 配置项（0=none，1..6=1.1x..3.0x）；原版 `update_input` 的 FAST_FORWARD 热键（BananaOS 默认 `nds_btn_r2 = ff`）把它当 0/1 开关：第一次按清成 0，再按写成 1，多档位设置被破坏。无源码，脚本层改不了，因此直接对载荷打二进制补丁。

**改动（载荷升级为 V53_R2）**：

- 新增载荷 `drastic.bin`：2,027,520 字节，sha256 `404d19b129f566bc2d6162da7ea73f60531bdbcaafd22878c7ec67bd4edc630a`
- 新增独立的「临时 1x」标志（附加段 BSS `0x3f33100`，`PT_LOAD#2` 的 `p_memsz` 增加 `0x1000` 提供清零页）；`fast_forward` 不再被 R2 改写，菜单与配置始终保留所选档位
- 按 R2：翻转标志；标志置位时 `system_frame_sync` 的倍速入口直接走 `none`/1x 路径；再次按下清标志并触发与原版一致的计时基准重置，恢复菜单所选档位
- `update_input` 的快进热键分支改写跳附加段代码洞（`0x3f9db50`），切换标志时同时置 `0x9a3` 计时基准重置位（两个方向都重置，避免切档卡一帧）；`system_frame_sync` 在 `0xed5c` 改写跳 `0x3f9dbb0`，标志置位时跳过 `fast_forward != 0` 分支（`w21/w26` 状态不会进入加速模式），保证 1x 与菜单选 `none` 走同一条路径；`system_frame_sync` 倍速入口改写跳 `0x3f9db90`；其余字节与 V53（`8aae5a76…8e5f`）逐字节一致
- `ds_cn_patch.sh`：`SHA_V53` 改为新指纹，新增 `SHA_V53_PREV=8aae5a76…8e5f`；`ident()` 新增 `V53_R2`，旧 V53 在 `install` 时自动升级为 V53_R2；`force` 与载荷自检改用新指纹；体检与安装提示补充 R2 轻量开关说明
- 入口脚本注释、README / README.txt / CHANGELOG 同步更新到 0.8.1.1；打包目录 `DraStic_CN_BananaOS_v0.8.1.1/`

**验证（2026-12-19）**：

- `bash -n` 5 个脚本通过；本地载荷 sha256 与脚本期望一致
- 反汇编核对：补丁跳转、代码洞指令、标志地址（`adrp #0x3f33000` + `#0x100`）与扩展后的段表一致
- 真机（RG DS Plus / BananaOS `0.8.1-cn2`）：新载荷已部署 `/data/drastic/drastic` 并稳定运行多款 NDS 游戏（`SuperDrastic: ready`、`present/s≈60 dropped=0`、无 OOM）；`/proc/<pid>/mem` 回读的代码洞字节与标志页均与文件一致

## v0.8.1.0 — 2026-12-19

适配 BananaOS **0.8.1**。**载荷未改动**：`drastic.bin`（2,027,520 字节 / `8aae5a76…8e5f`）与 `drastic_stock.bin`（1,411,424 字节 / `1a08d96a…5ef2`）与 0.7.0.1 起完全一致，本版只改版本名单与文案。

为什么 0.8.1 不需要新载荷（上游核对，2026-12-19）：

- GitHub compare `v0.8.0...v0.8.1` 共 7 个文件改动：`.github/workflows/ci.yml`、`VERSION`、`buildroot/board/rgds/post-image.sh`、`docs/0.8.1.md`、`system/rootfs/usr/libexec/banana/firstboot`、`system/tests/gpt-test.py`、`tools/banana-gpt.py` —— 全是 SD 卡分区表启动修复
- `drastic.mk`、`superdrastic.mk`、`run-drastic`、`run-nds` 均未改动，引擎仍是随包基线
- `run-drastic` 首次播种仍以 `/data/drastic/drastic` 存在为门槛，0.8.0.3 的 `seed_data` 补齐逻辑继续适用

本版改动：

- `SUPPORTED_OS` 从 `0.7.0 0.8.0` 扩为 `0.7.0 0.8.0 0.8.1`，在 0.8.1 上直接判「适配 = 在适配名单内」，不再出现「不在适配名单内」提示
- 引擎 banner、入口脚本头部注释、安装完成注意事项统一为「BananaOS 0.7.0 / 0.8.0 / 0.8.1」
- README / README.txt / CHANGELOG 同步

验证（2026-12-19，PC 沙箱模拟 `VERSION_ID=0.8.1`，Git bash）：

- 5 个脚本 `bash -n` 全部通过
- 空数据目录沙箱（`DS_CN_T_MAIN` / `DS_CN_CFGDIR` / `DS_CN_FIRMWARE_STOCK` 指向临时目录）：`check` 判「适配 = 在适配名单内（0.7.0 0.8.0 0.8.1）」、数据目录提示缺 4 个 → `install` 补齐 8 个缺失文件并写入 V53（`8aae5a76…8e5f`，2,027,520 字节）→ 复检「身份=V53」「数据目录齐全」「引擎对账一致」→ 重复 `install` 幂等 → `restore` 回到 `1a08d96a…5ef2` → `force` 再写入 V53

真机验证（2026-12-19，Anbernic RG DS Plus，BananaOS `0.8.1-cn2`，`VERSION_ID=0.8.1`，SuperDrastic `0.5.0-beta.1-banana.2`）：

- 刷机后 `/data/drastic/` 只有 `config/drastic.cfg`；`/usr/share/drastic/drastic` = 1,411,424 字节 / `1a08d96a…5ef2` / r2.5.2.2 → 「引擎对账 = 与随包基线一致」（社区中文增强版也没改引擎）
- `sh -n` 5 个脚本通过；`check.sh` 判「适配 = 在适配名单内（0.7.0 0.8.0 0.8.1）」、数据目录缺 4 项、报告 3/3 处写出
- `install.sh`：从 `/usr/share/drastic` 补齐 11 个缺失文件（`config/drastic.cfg` 已有、未动），备份并写入 V53（`8aae5a76…8e5f`），留下 `drastic.pre_cn.bak`（`1a08d96a…`）
- 装后 `check.sh`：「身份=V53」「数据目录齐全」「引擎对账一致」；重复 `install.sh` 幂等（数据目录完整，无需补齐）
- 游戏实测：启动 `/run/sd2/roms/nds/二之国 漆黑的魔导士.nds`，`superdrastic/run.log` 记 `SuperDrastic: ready`，`present/s≈60 dropped=0`，进程稳定运行、无 OOM，未发现 bug

已知问题（V53 程序本身的热键行为，非 0.8.1 适配引入）：

- 在 DraStic 菜单选了 3.0x 等档位后，按 R2（BananaOS 默认 `nds_btn_r2 = ff`，即 DraStic 的 `FAST_FORWARD` 热键）会把 `fast_forward` 打回 0，菜单显示 none、速度回 1x。原版该热键是 0/1 开关，V53 六档倍速复用同一配置项，旧的开关逻辑把多出的档位值清掉了
- 规避：`设置 > Nintendo DS > 按键 > R2` 改为「无」等非快进项（真机验证 `nds-buttons drastic` 会把 `controls_a/b[CONTROL_INDEX_FAST_FORWARD]` 清成 65535），重进游戏后档位不再被重置；或按过 R2 后回菜单重选档位

## v0.8.0.3 — 2026-12-17

修「装完汉化后一个游戏都打不开」。载荷仍与 0.7.0.1 起完全一致，改的是脚本行为。

**现象**：点开任意 NDS 游戏一两秒就退回菜单，`/data/banana/logs/banana-ui.log` 里是

```
***Failed to load system file drastic_bios_arm9.bin.
FATAL: Could not load system files.
```

**原因**：BananaOS 的 `run-drastic` 只在 `/data/drastic/drastic` **不存在**时，才把 `/usr/share/drastic` 下的 `system/`、`game_database.xml`、`usrcheat.dat` 复制到 `/data/drastic`（首次运行播种）。本补丁在那之前就写入了 `drastic`，播种整段被跳过，`/data/drastic/system/` 一直是空的 —— DraStic 找不到 BIOS，任何游戏启动即退回。重刷系统、清空 `/data` 后重装补丁最容易踩到。

**改动**：

- `install.sh` / `force-install.sh` / `restore.sh` 在动引擎前先补齐缺失的数据文件，只补缺的，已有的一个字节都不动
- 体检报告新增「数据目录完整性」，逐项列出 `system/drastic_bios_arm9.bin`、`drastic_bios_arm7.bin`、`game_database.xml`、`usrcheat.dat` 是否在，缺了提示跑一次 `install.sh`
- 安装完成提示新增第 5 条，把「所有游戏点开就退回」指向这一节

**真机验证**（RG DS Plus / BananaOS 0.8.0，TF 卡 NDS ROM 实测）：补齐前 `FATAL: Could not load system files`、游戏 2 秒退回；补齐后同一 ROM 能进入游戏并跑起 recompiler（`Performing recompiler base block translation`），`check.sh` 报「数据目录完整」「引擎对账一致」「身份 V53」。

已装好并在正常玩的机器无需重装。

## v0.8.0.2 — 2026-12-17

**纯文案版本**：脚本逻辑一行没改，载荷 `drastic.bin` / `drastic_stock.bin` 与 0.7.0.1 起完全一致（同一 sha256）。

改的是真机踩到的一个坑：

- 装完汉化后，如果只是「完全退出 DraStic 再重新打开」，会出现**菜单里点「DraStic 菜单」没反应、点「保存」提示「DraStic 未写入存档状态」**。原因是安装只替换了 `/data/drastic/drastic`，正在跑的旧进程与它已加载的 `libsuperdrastic.so` 仍留在内存里，把菜单状态和模拟按键的钩子卡在旧程序上
- **重启掌机一次即恢复**，之后菜单、保存、读档全部正常（已在 RG DS Plus / BananaOS 0.8.0 上复现并确认）
- 因此安装 / 还原后的提示统一改成「请重启掌机一次」，`install.sh` 的注意事项新增第 4 条，README 的快速开始与常见问题同步更新

顺带澄清：掌机上 `drastic exited: 137` 不是崩溃，退出时按设计发 SIGKILL；`fast_forward` 等配置项也不需要手工改。

## v0.8.0.1 — 2026-12-17

适配 BananaOS 0.8.0。**载荷未改动**：`drastic.bin` 与 `drastic_stock.bin` 与 0.7.0.1 完全一致（同一 sha256），本版只改文案与体检。

为什么 0.8.0 不需要新的程序载荷：

- 官方 0.8.0 的 `buildroot/package/drastic/drastic.mk` 与 `v0.7.0` 逐行相同：`DRASTIC_VERSION = 1.0`、同一个 `ROCKNIX/packages` 归档地址、同样的安装命令，所以 `/usr/share/drastic/drastic` 仍是 r2.5.2.2 那一份（1,411,424 字节，`1a08d96a…5ef2`）
- `superdrastic.mk` 两版打的是同一个 commit（`38ddea84c8…`），0.8.0 只把一次性编译改成逐文件编译，钩子行为不变
- `run-drastic` 的播种逻辑没变：只在 `/data/drastic/drastic` 不存在时才从只读分区拷一份，因此系统升级不会覆盖已装好的汉化

本版改动：

- 版本识别加上 `0.8.0`，适配名单 `0.7.0 / 0.8.0`
- 体检报告新增「引擎对账」：打印 `/usr/share/drastic/drastic` 的大小、sha256、版本串，与随包基线比对；不一致时明确提示「系统换过引擎」，install 会按未知版本拒绝，可先用 `force-install.sh` 并反馈
- 全部界面文案从「BananaOS 0.7.0」改为「BananaOS 0.7.0 / 0.8.0」
- 安装完成的提示补一条：系统升级不会覆盖已装汉化

实机验证（2026-12-17，Anbernic RG DS Plus，系统为 **BananaOS 0.8.0**）：

- 现场 `/etc/os-release` 的 `VERSION_ID=0.8.0`，`/usr/share/drastic/drastic` = 1,411,424 字节 / `1a08d96a…5ef2` / r2.5.2.2，与随包基线**逐字节一致** → 0.8.0 未换引擎，上面三条源码推断得到实测确认
- `sh -n` 对 5 个脚本全部通过
- `check.sh`：判定「适配 = 在适配名单内（0.7.0 0.8.0）」，引擎对账「与随包基线一致」，报告 3/3 处写出
- 在 0.8.0 上真机安装：装前身份 `STOCK` → 写入 `8aae5a76…8e5f`（V53），自动留下 `drastic.pre_cn.bak`（`1a08d96a…`），5 份即时存档另存到 `savestates.pre_v070cn/`
- 装后复检：目标身份判 `V53`，引擎对账仍「与随包基线一致」

## v0.7.0.1 — 2026-12-13

修打包问题：中文程序载荷由 `drastic_v53.bin` 改名为 `drastic.bin`，引擎同步改为按新名查找，并保留旧名回退（`drastic.bin` → `drastic_v53.bin` 依次探测），新旧两种包都能用。

真机验证（BananaOS 0.7.0 / SuperDrastic 0.5.0-beta.1-banana.2）：

- `check.sh` 通过：载荷识别为 `drastic.bin`，2,027,520 字节，sha256 校验通过；目标身份判定 `V53`；报告 3/3 处写出
- 全新安装：对出厂原版目标执行安装，写入后 sha256 = `8aae5a76…8e5f`，与期望一致
- 重复安装：目标已是中文版时正确识别并跳过，不重复写入
- `restore.sh` 还原：回到出厂原版 `1a08d96a…5ef2`，尺寸 1,411,424 字节
- 旧文件名兼容：把载荷改名回 `drastic_v53.bin` 后，`check.sh` 仍判定校验通过

## v0.7.0 — 2026-12

适配 BananaOS 0.7.0。中文程序本体沿用 v53 构建（作者未公开源码，无法为新系统重编译），本版集中在安装、防闪退与还原：

- 新增 BananaOS 版本识别，报告里打印系统版本与 SuperDrastic 版本
- 安装前把现有即时存档备份到 `/data/drastic/savestates.pre_v070cn/`
- 体检报告新增「记住了上下屏互换的游戏」一栏，便于排查启动即闪退
- 入口脚本改用英文文件名，避免中文文件名在终端里乱码导致无法执行
- 引擎新增多版本指纹识别：可识别 v53 / v53-1280 / 两版旧中文 / 出厂原版，未知身份一律拒绝写入
- 写入流程改为「临时文件 → cmp 校验 → mv 原子替换 → 回读校验」，失败自动用备份回滚

## v0.6.1 — 基线

- 菜单 / 选项 / 按键页全中文
- 菜单画布 800×480，与 SuperDrastic 管线一致
- 「快速前进」六档倍速：none / 1.1x / 1.3x / 1.5x / 2.0x / 2.5x / 3.0x
- 三入口脚本：安装 / 体检 / 还原

---

已知问题（非补丁引入，记录备查）：

- 设备总内存约 981 MB 且内核未启用 swap，长时间运行有被内核 oom-kill 强杀的风险（实测记录到 8 次 oom-kill）
- 部分游戏（如《二之国 漆黑的魔导士》）在英文原版下同样会退出，属模拟器与 ROM 的兼容性问题
- 界面字号由 BananaOS 启动器绘制，不在本补丁控制范围内