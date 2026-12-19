# 变更记录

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