# DraStic 中文补丁包 · BananaOS 版

给 Anbernic **RG DS / RG DS Plus**（双屏掌机）上的 **DraStic / SuperDrastic** 换上完整中文界面的一键补丁包。

菜单、选项、按键页全中文，金手指条目也显示中文，带六档倍速；四个入口脚本负责安装、体检、还原、强制安装，装错了能干净退回出厂英文原版。

> 本仓库只分发**补丁脚本与汉化后的程序载荷**，不含任何 ROM、BIOS 或商业游戏数据。DraStic 本体版权归原作者 Exophase 所有。

---

## 特性

| 项目 | 说明 |
| --- | --- |
| 界面语言 | 简体中文（菜单 / 选项 / 按键映射页） |
| 金手指 | 金手指库条目名称显示中文，`usrcheat.dat` 原样沿用 |
| 菜单画布 | 800×480（与原版一致），由 SuperDrastic 按面板缩放：RG DS Plus 1024×768 放大，RG DS 640×480 缩小 |
| 倍速 | 六档：none / 1.1x / 1.3x / 1.5x / 2.0x / 2.5x / 3.0x，切换即时生效 |
| 安装方式 | 纯 shell 脚本，SSH 或终端一行命令，无需刷机 |
| 可逆 | `restore.sh` 回到出厂英文原版，程序指纹逐字节校验 |
| 兼容性 | 只作用于 `superdrastic` 入口；系统默认的 `bananads`（BananaDS）不受影响 |

## 适用环境

- 设备：Anbernic **RG DS / RG DS Plus**（RK3568 双屏：RG DS 两块 640×480 面板，RG DS Plus 两块 1024×768 面板）
- 系统：**BananaOS 0.7.0 / 0.8.0 / 0.8.1**（[Bananalinux/BananaLinux](https://github.com/Bananalinux/BananaLinux)）
- 模拟器：**SuperDrastic**（[Bananalinux/SuperDrastic](https://github.com/Bananalinux/SuperDrastic)）
- 系统设置里需把 `设置 > Nintendo DS > 模拟器` 选成 **superdrastic**

三个系统版本共用同一份载荷：官方 0.8.0 的 `buildroot/package/drastic/drastic.mk` 与 `v0.7.0` 逐行相同（同一个 ROCKNIX 归档、同样的安装命令），SuperDrastic 也是同一个 commit；0.8.1 是「SD 卡启动修复」，上游明确写着沿用 0.8.0 的内核、设备树、引导程序与系统文件，没有动 DraStic / SuperDrastic / 启动脚本，所以引擎二进制没有变化。

**RG DS 与 RG DS Plus 共用同一套构建**：两份构建配置（`banana_rgds_defconfig` / `banana_rgds_plus_defconfig`）只差 `POST_SCRIPT_ARGS`（板型名）和 `ROCKNIX_EXTRA_FIRMWARE` 两行，`BR2_PACKAGE_DRASTIC`、`BR2_PACKAGE_SUPERDRASTIC` 相同，模拟器补丁也不分板型 —— 两个机型的 `/usr/share/drastic/drastic` 应当是同一个二进制（同一指纹 `1a08d96a…5ef2`），补丁脚本本身也不判断板型。SuperDrastic 的显示路径是分辨率无关的（DraStic 菜单 800×480 纹理由硬件缩放到面板），所以 RG DS 上不会裁边，只是 800→640 缩 0.8 倍，菜单字比 Plus 上小一些——英文原版同样是 800×480，表现一致。RG DS 机型**未做真机实测**（手头机器是 RG DS Plus）。

脚本会先读系统版本与引擎指纹再决定是否继续。**版本识别**：v0.8.1.0 起适配名单为 `0.7.0 / 0.8.0 / 0.8.1`，三个版本都在名单内；更早的 v0.8.0.3 包在 0.8.1 上会先打一行「[提示] 系统版本 0.8.1 不在适配名单内」，只是提示、不拦截。

RG DS 上未实测；0.7.0 / 0.8.0 / 0.8.1 以外的系统版本也未做验证。

## 兼容性验证

真机记录（Anbernic RG DS Plus），各系统版本上的系统自带引擎指纹完全相同，说明升级没换引擎：

| 系统 | 现场 `VERSION_ID` | `/usr/share/drastic/drastic` | 结论 |
| --- | --- | --- | --- |
| BananaOS 0.7.0 | `0.7.0` | `1a08d96a…5ef2`，1,411,424 字节 | 引擎与随包基线一致；check / 全新安装 / 重复安装 / 还原 / 拒绝未知身份五项通过 |
| BananaOS 0.8.0 | `0.8.0` | `1a08d96a…5ef2`，1,411,424 字节 | 引擎与随包基线一致；真机完成安装，装后复检判「身份 = V53」 |
| BananaOS 0.8.1 | `0.8.1` | `1a08d96a…5ef2`，1,411,424 字节 | 引擎与随包基线一致（SuperDrastic 0.5.0-beta.1-banana.2）；`check` / `install`（补齐 11 个缺失文件并写入 V53）/ 复检 / 重复 `install` 幂等全部通过；实测启动 NDS 游戏正常（见下） |

0.8.0 上的完整流程（2026-12-17 实测）：`sh -n` 语法检查 → `check.sh` 体检（报告 3/3 处写出，判定「适配 = 在适配名单内」、引擎对账「与随包基线一致」）→ `install.sh` 安装（写入 `8aae5a76…8e5f`，留下 `drastic.pre_cn.bak`，5 份即时存档另存到 `savestates.pre_v070cn/`）→ 装后复检判「身份 = V53」。全部通过。

0.8.1 的核对依据（2026-12-19）：[v0.8.1 发布说明](https://github.com/Bananalinux/BananaLinux/blob/v0.8.1/docs/0.8.1.md) 写明 *reuse the verified 0.8.0 kernels, device trees, loaders and system files*；对比两版标签的完整文件树，`drastic.mk`、`superdrastic.mk`、`run-drastic`、`run-nds` 均无改动。另外 0.8.1 完整镜像会重建 `/data`，补丁需重新装一次（`install.sh` 会自动补齐 `system/` 等系统文件）。

0.8.1 真机实测（2026-12-19，RG DS Plus，系统为社区中文增强版 `0.8.1-cn2`，`VERSION_ID=0.8.1`）：刷机后 `/data/drastic/` 只有 `config/drastic.cfg`，补丁未装。`check.sh` 判「适配 = 在适配名单内（0.7.0 0.8.0 0.8.1）」、自带引擎 `1a08d96a…5ef2` r2.5.2.2「与随包基线一致」、数据目录缺 4 项 → `install.sh` 从 `/usr/share/drastic` 补齐 11 个缺失文件（`config/drastic.cfg` 已有、没动）并写入 V53，留下 `drastic.pre_cn.bak` → 复检「身份=V53」「数据目录齐全」「引擎对账一致」→ 重复 `install.sh` 幂等（数据目录完整，无需补齐）→ 启动 `/run/sd2/roms/nds/二之国 漆黑的魔导士.nds`，`superdrastic/run.log` 记录 `SuperDrastic: ready`，`present/s≈60 dropped=0`、无 OOM，游戏稳定运行。

RG DS 的核对依据（2026-12-19，上游核对，未上机实测）：[`banana_rgds_defconfig` 与 `banana_rgds_plus_defconfig`](https://github.com/Bananalinux/BananaLinux/tree/v0.8.1/buildroot/configs) 仅差两行，两者都启用 `BR2_PACKAGE_DRASTIC` / `BR2_PACKAGE_SUPERDRASTIC`；`drastic.mk` 用同一个 ROCKNIX 归档、`superdrastic.mk` 同一个 commit，`buildroot/patches/superdrastic` 只有一条不按板型的补丁。屏幕方面 RG DS 为两块 640×480，SuperDrastic 的 `dsflip.c` 注释说明 800×480 的 DraStic 菜单由 VOP2 缩放到 640×480（更宽的 RG DS Plus 则放大），补丁的中文菜单画布与原版同为 800×480，因此显示方式一致、不会裁边。

## 下载

到 [Releases](../../releases) 下载最新 `DraStic_CN_BananaOS_v0.8.1.0.zip`，解压后得到完整补丁包（脚本 + 载荷）。仓库里的源码可以直接看，装机用 Release 里的 zip 更省事。

## 快速开始

**1. 把补丁包放进掌机**

解压后整个 `DraStic_CN_BananaOS_v0.8.1.0` 文件夹复制到掌机的数据分区，例如 `/data/DraStic_CN_BananaOS_v0.8.1.0`。
（SMB 共享下 `\\<掌机IP>\banana` 就是 `/data`，直接拖进去即可。）

**2. 连上掌机**

```sh
ssh root@192.168.1.xx
cd /data/DraStic_CN_BananaOS_v0.8.1.0
```

**3. 安装**

```sh
sh install.sh
```

屏幕会打印中文报告，同时写到三处：包目录下、`/data/drastic/`、`/data/banana/logs/`，文件名都是 `DraStic_CN_Result.txt`。

**4. 重启掌机一次**，中文界面生效（只重开程序不够，见常见问题）。

## 四个入口

```sh
sh install.sh         # 安装中文完整版（安装前自动备份即时存档）
sh check.sh           # 只看不改，输出诊断报告
sh restore.sh         # 撤销，回到出厂英文原版
sh force-install.sh   # 目标文件身份不明、install.sh 拒绝时强制写入
```

`check.sh` 与 `restore.sh` 不依赖载荷文件，载荷丢失时仍可使用。

## 六档倍速

进游戏 → 按 `M` 开菜单 → 更改选项 → 快速前进 → 左右选档：

| 档位 | 上限 | 实际节奏 |
| --- | --- | --- |
| none | 60 fps | 原速 |
| 1.1x | 66 fps | 33 fps |
| 1.3x | 78 fps | 39 fps |
| 1.5x | 90 fps | 45 fps |
| 2.0x | 120 fps | 60 fps（推荐） |
| 2.5x | 150 fps | 50 fps |
| 3.0x | 180 fps | 60 fps（最快，推荐） |

改档当场生效，退回游戏即可，不用重启程序。

## 本版（v0.8.1.0）改了什么

适配 BananaOS **0.8.1**。**载荷一个字节都没动**（`drastic.bin` / `drastic_stock.bin` 与 0.7.0.1 起完全一致），改的是版本名单与文案：

- 版本识别名单从 `0.7.0 / 0.8.0` 扩为 `0.7.0 / 0.8.0 / 0.8.1`，在 0.8.1 上 `check.sh` / `install.sh` 不再出现「不在适配名单内」的提示，直接判「适配 = 在适配名单内」
- 引擎 banner、`install.sh / check.sh / restore.sh / force-install.sh` 注释、安装完成注意事项统一为「BananaOS 0.7.0 / 0.8.0 / 0.8.1」
- 安装注意事项第 0 / 1 条补上 0.8.1

**为什么 0.8.1 不需要新载荷**：官方 v0.8.0 → v0.8.1 的 compare 只有 7 个文件改动（`.github/workflows/ci.yml`、`VERSION`、`buildroot/board/rgds/post-image.sh`、`docs/0.8.1.md`、`firstboot`、`gpt-test.py`、`banana-gpt.py`），全是 SD 卡分区表启动修复，`drastic.mk`、`superdrastic.mk`、`run-drastic`、`run-nds` 均未改。`run-drastic` 的首次播种仍以 `/data/drastic/drastic` 为门槛，`seed_data` 继续在装 / 还原时补齐 `system/` 等缺失文件。

## v0.8.0.3 修了什么（历史）

修一个真机上「装完汉化后**一个游戏都打不开**」的问题。载荷仍然一个字节没动，改的是脚本行为：

**现象**：点开任意 NDS 游戏，等一两秒就退回菜单，`/data/banana/logs/banana-ui.log` 里是

```
***Failed to load system file drastic_bios_arm9.bin.
FATAL: Could not load system files.
```

**原因**：BananaOS 的 `run-drastic` 只在 `/data/drastic/drastic` **不存在**时，才把 `/usr/share/drastic` 下的 `system/`、`game_database.xml`、`usrcheat.dat` 复制到 `/data/drastic`（首次运行播种）。本补丁在这之前就把 `drastic` 放了进去，播种那一段被整段跳过，`/data/drastic/system/` 一直是空的 —— DraStic 找不到 BIOS，任何游戏都是启动即退回。重刷系统、清空 `/data` 之后重装补丁最容易踩到。

**改法**：

1. `install.sh` / `force-install.sh` / `restore.sh` 现在都会先补齐缺失的数据文件，只补缺的、已有的一律不动
2. 体检报告新增「数据目录完整性」：列出 `system/drastic_bios_arm9.bin`、`drastic_bios_arm7.bin`、`game_database.xml`、`usrcheat.dat` 是否在，缺了直接提示跑一次 `install.sh`
3. 安装完成提示新增第 5 条，把「所有游戏点开就退回」指向这一节

已经装好并在正常玩的机器**不用重装**；重刷过系统、或遇到上述症状的，跑一次 `install.sh` 即可。

## 历史版本改了什么

中文程序本身沿用 0.6.1 版汉化成品（作者未公开源码，无法重新编译），此前的版本改的是**怎么装、怎么防闪退、怎么还原**：

1. 主动识别系统版本，报告里写明系统版本与 SuperDrastic 版本
2. 安装前把现有即时存档备份到 `/data/drastic/savestates.pre_v070cn/`
3. 体检报告列出「记住了上下屏互换」的游戏，便于排查启动闪退
4. 入口脚本改用英文文件名，避免中文名在终端里变成问号无法执行
5. v0.7.0.1：中文载荷改名为 `drastic.bin`，引擎按新名查找并兼容旧名 `drastic_v53.bin`；已在真机跑通 check / 全新安装 / 重复安装 / 还原四项验证
6. v0.8.0.1：版本识别加入 BananaOS 0.8.0（适配名单 `0.7.0 / 0.8.0`），体检新增「引擎对账」——打印 `/usr/share/drastic/drastic` 的大小、sha256、版本串并与随包基线比对，一致才算适用、不一致会提示系统换过引擎；文案统一为「0.7.0 / 0.8.0」。已在 0.8.0 真机上完成安装验证
7. v0.8.0.2：纯文案。安装 / 还原后的提示改为「重启掌机一次」——真机上只重开程序时，旧进程与已加载的 `libsuperdrastic.so` 会把菜单卡住（点「DraStic 菜单」没反应、点「保存」提示「未写入存档状态」），重启即恢复
8. v0.8.0.3：修「装完汉化后所有游戏点开秒退」——`run-drastic` 只在 `/data/drastic/drastic` 不存在时才播种 `system/`，补丁提前放入 `drastic` 导致 `system/` 为空、DraStic 报 `FATAL: Could not load system files`。`install / force / restore` 现在先补齐缺失的数据文件（只补缺），体检新增「数据目录完整性」
9. v0.8.1.0：适配 BananaOS 0.8.1。版本识别名单加入 `0.8.1`（`0.7.0 / 0.8.0 / 0.8.1`），文案统一为「0.7.0 / 0.8.0 / 0.8.1」；载荷未动（0.8.1 相对 0.8.0 只改了 GPT 启动修复相关 7 个文件，引擎与启动脚本未变）

## 程序指纹

```
中文完整版   2,027,520 字节
8aae5a762acf0f6891862c30dcf888f190094396af0b20dd6878268a4df48e5f

出厂英文原版 1,411,424 字节
1a08d96a099ba9c0c90a099f49ecb5a32a096709db49c28f7a367c12dfc05ef2
```

`DS_CN_Payload/` 里的三个文件缺一不可、也不能改，否则脚本会报「载荷缺失 / 校验不符」并拒绝执行。

## 常见问题

**所有游戏点开一两秒就退回菜单，日志里是 `FATAL: Could not load system files`？**
`/data/drastic/system/` 缺 BIOS。BananaOS 只在 `drastic` 不存在时才播种这些文件，补丁提前放了 `drastic`，播种就被跳过。**跑一次 `install.sh`** 会自动补齐（v0.8.0.3 起）；体检报告的「数据目录完整性」一节能直接看出缺哪几个。

**装完进游戏后，菜单里点「DraStic 菜单」没反应，点「保存」提示「DraStic 未写入存档状态」？**
这两个症状是同一件事：安装替换了 `/data/drastic/drastic`，但当时正在运行的旧 DraStic 进程和它加载过的 `libsuperdrastic.so` 还留在内存里，菜单状态和模拟按键的钩子卡在旧程序上。**重启掌机一次**即可恢复，之后菜单、保存、读档都正常。掌机上 `drastic exited: 137` 也不是崩溃——退出时按设计发 SIGKILL。

**升到 BananaOS 0.8.0 / 0.8.1 之后汉化会失效吗？**
不会。0.8.0 的 DraStic 引擎与 0.7.0 是同一份（官方 `drastic.mk` 逐行相同、SuperDrastic 同一个 commit）；0.8.1 是 SD 卡分区表启动修复，上游写明沿用 0.8.0 的系统文件，`drastic.mk` / `superdrastic.mk` / `run-drastic` 都没改。而且 `run-drastic` 只在 `/data/drastic/drastic` 不存在时才从只读分区拷一份，所以系统升级（OTA）不会覆盖已装的汉化。升级后跑一次 `sh check.sh`，看「引擎对账」一栏是否为「与随包基线一致」即可确认。v0.8.1.0 起 `0.8.1` 已在适配名单内，不会再出现「不在适配名单内」的提示（旧包 v0.8.0.3 会打一行提示，但不拦截）。

**刷了 0.8.1 的完整镜像之后，补丁目录和 SSH 密钥都没了？**
0.8.1 的新镜像首次启动会重建 `/data`。补丁需要重新装一次（`install.sh` 会自动补齐 `system/` 等 11–12 个系统文件，已有 `config/drastic.cfg` 时补 11 个）；SSH 需要在设置里重新打开，并把公钥重新放进 `/data/banana/ssh/authorized_keys`（也可以经 SMB 写这个文件时把 `authorized_keys` 的名称换个大小写，SMB 的文件名屏蔽是区分大小写的，写入后重启掌机生效）。

**装完还是英文？**
装完必须**重启掌机一次**（只重开 DraStic 进程不够，见上一条）；另外确认系统里的 DS 模拟器选的是 `superdrastic` 而不是默认的 `bananads`。

**进游戏就闪退？**
按顺序试：① 游戏里按一次 `L2`（或 `F + SELECT`）取消「上下屏互换」，退出重进；② 不要读旧系统或旧汉化版留下的即时存档，进游戏后重新存；③ 仍不行就 `sh restore.sh` 回原版，判断是补丁问题还是游戏本身。

**还原之后速度飞快？**
必须先做一件事：进游戏前把「快速前进」选成 `none`。出厂原版的快速前进只有开/关两档，会把配置里的 1..6 一律当成「开」，变成不限速运行。

**菜单里选了 3.0x 加速，按一下 R2 就掉回 1x、菜单里显示 none？**
BananaOS 默认把 R2 设为「快进」，它对应 DraStic 的 `FAST_FORWARD` 热键。原版 DraStic 这个热键只做 `fast_forward` 的 0/1 开关，而中文 V53 的六档倍速复用了同一个配置项（档位值大于 1）；按 R2 时程序里旧的开关逻辑把档位直接改写成 0，也就是 `none`，速度随之回到 1x。这是 V53 程序本身的热键行为（无源码，脚本层改不了二进制）。**处理办法**：`设置 > Nintendo DS > 按键 > R2` 从「快进」改成「无」（或「菜单」等非快进项），退出设置后重新进入游戏；此后 `run-drastic` 启动时 `nds-buttons` 会把 `controls_a[CONTROL_INDEX_FAST_FORWARD]` 清成 65535，在 DraStic 菜单里选的 3.0x 就不会再被 R2 打回。若坚持保留 R2=快进，就在按过 R2 之后回到 DraStic 菜单重新选档。

**为什么有些游戏即使英文原版也闪退？**
实测这台机器只有 981 MB 内存且**没有 swap**。连续记录到 8 次内核 oom-kill，其中 4 次杀掉的是 `bananads`（BananaDS 启动器自身占 720–805 MB）。内存被打空时前台模拟器会被内核直接强杀，表现就是黑屏后退出。建议：

- 用 DraStic 时不要同时拉起另一个 DS 模拟器
- 关掉 `hires_3d`，非必要不启用金手指库（`usrcheat.dat` 约 32 MB）
- 保证 SD 卡有足够余量写入存档

**菜单字能再大点吗？**
界面文字由 BananaOS 启动器用 `fusion-pixel-12px` 字体绘制，字号写在启动器侧，不在 DraStic 程序里；改程序二进制放大画面会裁掉四边。想要更大字号应替换启动器的中文字体文件，而不是改补丁。

## 源码结构

```
.
├── install.sh            # 入口：安装中文版
├── check.sh              # 入口：只读体检
├── restore.sh            # 入口：还原出厂原版
├── force-install.sh      # 入口：目标身份不明时强制安装
├── DS_CN_Payload/
│   ├── ds_cn_patch.sh    # 引擎，全部逻辑在这一个 shell 文件里（约 560 行，纯 POSIX sh）
│   ├── drastic.bin       # 中文程序载荷（校验后写入 /data/drastic/drastic）
│   └── drastic_stock.bin # 出厂原版兜底
├── README.md
├── CHANGELOG.md
└── LICENSE
```

四个入口只做一件事：定位同目录的引擎、把模式参数传过去。真正的逻辑全在 `ds_cn_patch.sh`：

- `ident()` 用 sha256 + 文件大小判定目标身份，只有已知指纹才继续
- `need_tools()` 先检查 `sha256sum / cmp / mv` 等命令是否齐全，缺一个就退出
- 写入采用「临时文件 → `cmp` 校验 → `mv` 原子替换 → 回读校验」，任一步失败立即用备份回滚
- 退出码：`0` 成功 / `1` 致命错误 / `2` 目标身份不明 / `3` 环境不满足

想自己改汉化以外的行为（换字体、改倍速档、换画布尺寸），改这个文件即可，不需要碰二进制。二进制载荷属于第三方构建，改它请遵守其原始授权。

## 相关项目

- BananaOS：<https://github.com/Bananalinux/BananaLinux>
- SuperDrastic：<https://github.com/Bananalinux/SuperDrastic>

## 免责声明

本项目仅做界面汉化与安装脚本封装，不提供、不分发任何 ROM、BIOS 或游戏资源。请自备合法取得的游戏文件。刷机与替换系统程序存在风险，操作前请备份，自行承担后果。

## 反馈

装完有问题请带上 `DraStic_CN_Result.txt` 的内容开 Issue，里面记录了系统版本、程序指纹和判定结论，比截图好排查。