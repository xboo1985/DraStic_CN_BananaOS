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
| R2 轻量开关 | 游戏中按一下 R2 临时切回 1x（实际运行等效 none 原速），再按一下恢复菜单里选的档位；菜单里的加速档位不会被改写成 none |
| 加速值 OSD | 游戏运行时在上屏右上角显示当前倍速（`1x` / `1.1x` / `1.3x` / `1.5x` / `2.0x` / `2.5x` / `3.0x`），与「显示速度」同字号，跟随「显示速度」开关一起显示 |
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

脚本会先读系统版本与引擎指纹再决定是否继续。**版本识别**：v0.8.1.3（自 v0.8.1.0 起）适配名单为 `0.7.0 / 0.8.0 / 0.8.1`，三个版本都在名单内；更早的 v0.8.0.3 包在 0.8.1 上会先打一行「[提示] 系统版本 0.8.1 不在适配名单内」，只是提示、不拦截。

RG DS 上未实测；0.7.0 / 0.8.0 / 0.8.1 以外的系统版本也未做验证。

## 兼容性验证

真机记录（Anbernic RG DS Plus），各系统版本上的系统自带引擎指纹完全相同，说明升级没换引擎：

| 系统 | 现场 `VERSION_ID` | `/usr/share/drastic/drastic` | 结论 |
| --- | --- | --- | --- |
| BananaOS 0.7.0 | `0.7.0` | `1a08d96a…5ef2`，1,411,424 字节 | 引擎与随包基线一致；check / 全新安装 / 重复安装 / 还原 / 拒绝未知身份五项通过 |
| BananaOS 0.8.0 | `0.8.0` | `1a08d96a…5ef2`，1,411,424 字节 | 引擎与随包基线一致；真机完成安装，装后复检判「身份 = V53」 |
| BananaOS 0.8.1 | `0.8.1` | `1a08d96a…5ef2`，1,411,424 字节 | 引擎与随包基线一致（SuperDrastic 0.5.0-beta.1-banana.2）；`check` / `install`（补齐 11 个缺失文件并写入 V53_R2）/ 复检 / 重复 `install` 幂等全部通过；实测启动 NDS 游戏正常（见下） |

0.8.0 上的完整流程（2026-12-17 实测）：`sh -n` 语法检查 → `check.sh` 体检（报告 3/3 处写出，判定「适配 = 在适配名单内」、引擎对账「与随包基线一致」）→ `install.sh` 安装（写入 `8aae5a76…8e5f`，留下 `drastic.pre_cn.bak`，5 份即时存档另存到 `savestates.pre_v070cn/`）→ 装后复检判「身份 = V53」。全部通过。

0.8.1 的核对依据（2026-12-19）：[v0.8.1 发布说明](https://github.com/Bananalinux/BananaLinux/blob/v0.8.1/docs/0.8.1.md) 写明 *reuse the verified 0.8.0 kernels, device trees, loaders and system files*；对比两版标签的完整文件树，`drastic.mk`、`superdrastic.mk`、`run-drastic`、`run-nds` 均无改动。另外 0.8.1 完整镜像会重建 `/data`，补丁需重新装一次（`install.sh` 会自动补齐 `system/` 等系统文件）。

0.8.1 真机实测（2026-12-19，RG DS Plus，系统为社区中文增强版 `0.8.1-cn2`，`VERSION_ID=0.8.1`）：刷机后 `/data/drastic/` 只有 `config/drastic.cfg`，补丁未装。`check.sh` 判「适配 = 在适配名单内（0.7.0 0.8.0 0.8.1）」、自带引擎 `1a08d96a…5ef2` r2.5.2.2「与随包基线一致」、数据目录缺 4 项 → `install.sh` 从 `/usr/share/drastic` 补齐 11 个缺失文件（`config/drastic.cfg` 已有、没动）并写入 V53，留下 `drastic.pre_cn.bak` → 复检「身份=V53」「数据目录齐全」「引擎对账一致」→ 重复 `install.sh` 幂等（数据目录完整，无需补齐）→ 启动 `/run/sd2/roms/nds/二之国 漆黑的魔导士.nds`，`superdrastic/run.log` 记录 `SuperDrastic: ready`，`present/s≈60 dropped=0`、无 OOM，游戏稳定运行。

0.8.1.1 真机部署记录（2026-12-19，RG DS Plus，BananaOS `0.8.1-cn2`，SuperDrastic `0.5.0-beta.1-banana.2`）：载荷 `drastic.bin` 换成 V53_R2（`404d19b1…630a`，2,027,520 字节）并写入 `/data/drastic/drastic`，启动多款 NDS 游戏均出现 `SuperDrastic: ready`，`present/s≈60 dropped=0`，无 OOM；补丁代码洞与标志页经 `/proc/<pid>/mem` 回读核对与文件一致。R2 轻量开关设计：`fast_forward` 配置保持菜单所选档位不变，R2 只翻转附加段 BSS 里的临时 1x 标志 —— 按一下 1x、再按一下恢复所选档位。

0.8.1.2 真机确认（2026-12-19，同机）：右上角倍速 OSD 正常显示 `2.0x`，按 R2 后标志从 `0` 翻到 `1` 且 OSD 变为 `1x`；但进一步核对发现 0.8.1.2 的临时 1x 没有覆盖主循环 `0x1e04c` 对 `fast_forward` 的直读，游戏仍跳过音频等待、并未真正按 none 原速运行。

0.8.1.3 修复并部署（2026-12-19，同机）：载荷升级为 `f5b00600…63e1 → 5d693cf2…dd4f` 并原子替换 `/data/drastic/drastic`；主循环补上临时 1x 标志判断，使 R2 临时 1x 与菜单 `none` 走完全相同的路径。待完全退出并重开游戏后做最终手感确认。

RG DS 的核对依据（2026-12-19，上游核对，未上机实测）：[`banana_rgds_defconfig` 与 `banana_rgds_plus_defconfig`](https://github.com/Bananalinux/BananaLinux/tree/v0.8.1/buildroot/configs) 仅差两行，两者都启用 `BR2_PACKAGE_DRASTIC` / `BR2_PACKAGE_SUPERDRASTIC`；`drastic.mk` 用同一个 ROCKNIX 归档、`superdrastic.mk` 同一个 commit，`buildroot/patches/superdrastic` 只有一条不按板型的补丁。屏幕方面 RG DS 为两块 640×480，SuperDrastic 的 `dsflip.c` 注释说明 800×480 的 DraStic 菜单由 VOP2 缩放到 640×480（更宽的 RG DS Plus 则放大），补丁的中文菜单画布与原版同为 800×480，因此显示方式一致、不会裁边。

## 下载

到 [Releases](../../releases) 下载最新 `DraStic_CN_BananaOS_v0.8.1.3.zip`，解压后得到完整补丁包（脚本 + 载荷）。仓库里的源码可以直接看，装机用 Release 里的 zip 更省事。

## 快速开始

**1. 把补丁包放进掌机**

解压后整个 `DraStic_CN_BananaOS_v0.8.1.3` 文件夹复制到掌机的数据分区，例如 `/data/DraStic_CN_BananaOS_v0.8.1.3`。
（SMB 共享下 `\\<掌机IP>\banana` 就是 `/data`，直接拖进去即可。）

**2. 连上掌机**

```sh
ssh root@192.168.1.xx
cd /data/DraStic_CN_BananaOS_v0.8.1.3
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

**R2 轻量开关**：BananaOS 默认把 R2 映射为 DraStic 的「快进」热键。装了 V53_R2 之后，游戏中：

- 按一下 **R2** → 临时切回 **1x** 原速（菜单里的档位保持原样，不会被改成 `none`；0.8.1.3 起实际运行也等效 `none`）
- 再按一下 **R2** → 恢复菜单里选定的档位（如 3.0x）
- 重启 DraStic / 掌机后，标志归零，直接按菜单里保存的档位运行
- 屏幕**上屏右上角**实时显示当前实际倍速：菜单选 `3.0x` 时显示 `3.0x`，按 R2 临时降速时显示 `1x`，再按一下恢复显示所选档位；字号与左上角「显示速度」那行完全相同（随「显示速度」开关一起显示/隐藏）

设置里的 `fast_forward` 不再被 R2 改写，想保留 BananaOS 默认的 R2=快进 直接用即可，不用再改按键设置。

## 本版（v0.8.1.3）改了什么

修掉 **按 R2 后右上角显示 `1x`，但游戏实际没有降到 1x** 的问题。系统兼容范围仍是 BananaOS `0.7.0 / 0.8.0 / 0.8.1`。

**原因**：0.8.1.2 的临时 1x 标志只接进了 `system_frame_sync` 的加速分支和六档倍速限速器，主循环 `0x1e04c` 仍然直接判断 `fast_forward != 0`，据此跳过音频背压等待 `0x88640` —— 结果显示已经变成 `1x`，但主循环仍按加速态跳过等待，没有真正等效 `none`。

**修法（载荷 V53_R2，2,027,520 字节，sha256 `5d693cf2…dd4f`）**：

- 在 `0x1e04c`（原 `ldr w0, [x22, #0x1a04]`）改跳代码洞 `0x3f9e200`：读取 `fast_forward` 后再查临时 1x 标志（`0x3f33100`），标志置位时把值当作 `0` 再走原来的判断，与菜单选 `none` 的代码路径完全一致
- 菜单与配置文件里的 `fast_forward` 仍保持所选档位不变；再按一次 R2 清标志即恢复所选加速档位
- `ident()` 仍认得 0.8.1.1（`404d19b1…630a`）与 0.8.1.2（`f5b00600…63e1`）旧 V53_R2，运行 `install.sh` 可直接升级
- 真机已将新载荷原子替换到 `/data/drastic/drastic`，sha256 回读一致；待完全退出重开游戏后确认 R2 的实际速度与 OSD 同步

## v0.8.1.2 改了什么（历史）

加上 **加速值 OSD**：游戏运行时，在**上屏右上角**显示当前实际加速倍率（`1x` / `1.1x` / `1.3x` / `1.5x` / `2.0x` / `2.5x` / `3.0x`），字体与左上角「显示速度」那一行完全相同（6×10 像素小字、白字黑底，右对齐到屏幕最右侧）。系统兼容范围仍是 BananaOS `0.7.0 / 0.8.0 / 0.8.1`。

**显示规则**：

- 实时读取菜单里「快速前进」的档位：`none` 显示 `1x`，`1.1x` 显示 `1.1x`，…，`3.0x` 显示 `3.0x`
- 按 **R2** 临时切回 1x 时，右上角同步变成 `1x`；再按一下 R2 恢复菜单档位，右上角也恢复（如 `3.0x`）
- 跟着「显示速度」（`show_frame_counter`）开关走：该开关打开时与左上角速度统计行一起出现，关闭时一起隐藏

**实现（载荷 V53_R2，2,027,520 字节，sha256 `f5b00600…63e1`）**：

- 在 `update_frame` 的 OSD 收尾处（`0x31108`，原本是 `b 0x30e60`）改跳附加段代码洞 `0x3f9e100`；代码洞读 `fast_forward` 与 R2 临时 1x 标志（`0x3f33100`），从 7 个固定字符串里挑出当前倍速，用原有 `0x3f9db00` 小字号字体包装调用 `print_string` 画在上屏右上角，再跳回原地址 `0x30e60` —— 原有的速度统计行与后续画面流程一字节不动
- 右对齐坐标按 6 像素字宽计算：`3.0x` 等 4 字符从 x=488 开始（488+24=512，上屏宽度 512），`1x` 2 字符从 x=500 开始；y=0 与左上角 FPS 统计行同高
- 其余字节与 0.8.1.1 的 V53_R2 完全一致；`ident()` 仍认得 0.8.1.1 旧 V53_R2（`404d19b1…630a`），运行 `install.sh` 会直接升级到新版 V53_R2

### v0.8.1.1（历史）修了什么

修掉真机反馈的 **R2 热键把加速档位清成 none** 的问题。脚本层只换载荷与识别/文案，系统兼容范围仍是 BananaOS `0.7.0 / 0.8.0 / 0.8.1`。

**问题**：V53 的六档倍速直接存在配置项 `fast_forward` 里（0=none，1..6=1.1x..3.0x），而原版 DraStic 的 R2「快进」热键把它当 0/1 开关用：第一次按把非零值清成 0（菜单显示 none、速度掉回 1x），再按又写成 1（1.1x），菜单里的 3.0x 就此丢失。

**修法（V53_R2 载荷，2,027,520 字节，`404d19b1…630a`）**：

- **不再改 `fast_forward`**：菜单与配置文件里选的档位保持原值，R2 改去翻转附加段 BSS 里的一个临时 1x 标志（`0x3f33100`，由新增的清零 BSS 页提供）
- 按一下 R2：置位标志，`system_frame_sync` 跳过加速分支、倍速入口直接走 `none` 的 1x 路径；再按一下：清标志并触发与原版一致的计时基准重置，恢复菜单所选档位（两个方向切换都重置计时基准，避免卡一帧）
- 二进制改动：`update_input` 的快进热键分支跳附加段代码洞翻转标志；`system_frame_sync` 在 `0xed5c` 先检查标志、置位时跳过 `fast_forward` 加速分支（保证 1x 走的是与 `none` 完全相同的路径）；倍速入口在标志置位时按 `none`/1x 处理；`PT_LOAD#2` 的 `p_memsz` 增加 `0x1000` 提供标志页。其余字节与 V53 完全一致
- `ident()` 新增 `V53_R2` 身份；旧 V53（`8aae5a76…8e5f`）运行 `install.sh` 会直接升级为 V53_R2；机器原版/旧版中文/还原/强制安装逻辑不变
- 体检报告会注明「V53_R2（含 R2 轻量开关）」或提示旧 V53 可升级；安装完成提示补充 R2 用法

**为什么 0.8.1 不需要再动系统适配**：官方 v0.8.0 → v0.8.1 的 compare 只有 7 个文件改动（`.github/workflows/ci.yml`、`VERSION`、`buildroot/board/rgds/post-image.sh`、`docs/0.8.1.md`、`firstboot`、`gpt-test.py`、`banana-gpt.py`），全是 SD 卡分区表启动修复，`drastic.mk`、`superdrastic.mk`、`run-drastic`、`run-nds` 均未改。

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
10. v0.8.1.1：更换 V53_R2 载荷（`404d19b1…630a`），修 R2 热键把 `fast_forward` 清成 none —— R2 改为临时 1x 开关，菜单选择的加速档位保持不变；`ident()` 识别旧 V53 并支持一键升级
11. v0.8.1.2：加载速值 OSD —— 游戏运行时上屏右上角显示当前倍速（`1x` / `1.1x` … `3.0x`），字号与「显示速度」相同，实时反映菜单档位和 R2 临时 1x 状态；载荷升级为 `f5b00600…63e1`，`ident()` 识别旧 V53_R2 并支持一键升级
12. v0.8.1.3：修「R2 显示 1x 但实际没降速」—— 主循环 `0x1e04c` 增加临时 1x 标志判断，标志置位时把 `fast_forward` 当 0，使 R2 临时 1x 真正等效 `none`；载荷升级为 `5d693cf2…dd4f`，`ident()` 同时识别 0.8.1.1 / 0.8.1.2 旧载荷并一键升级

## 程序指纹

```
中文完整版 V53_R2  2,027,520 字节（v0.8.1.3 起，含 R2 真 1x 开关 + 加速值 OSD）
5d693cf2ef39b915dd0b68f9066f718d5b56d267dcb80d243b8f9821abaddd4f

旧版 V53_R2        2,027,520 字节（v0.8.1.2，有加速值 OSD，但 R2 临时 1x 未覆盖主循环；install 会自动升级）
f5b0060069d13376d57e94f2c16ac0ea96976aaa48e10b4e3b31e52be27e63e1

旧版 V53_R2        2,027,520 字节（v0.8.1.1，含 R2 轻量开关，无加速值 OSD；install 会自动升级）
404d19b129f566bc2d6162da7ea73f60531bdbcaafd22878c7ec67bd4edc630a

旧中文完整版 V53   2,027,520 字节（v0.7.0.1～v0.8.1.0，install 会自动升级）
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

**菜单里选了 3.0x 加速，按一下 R2 就掉回 1x？**
v0.8.1.1 起已修复：V53_R2 把 R2 改成**临时 1x 开关**，不再改写 `fast_forward` —— 按一下 R2 临时 1x，再按一下恢复菜单里选定的档位，菜单始终显示你选的 3.0x 等档位。仍在使用旧包（v0.8.1.0 及更早，V53 载荷 `8aae5a76…8e5f`）的用户，跑一次新版 `install.sh` 会自动把旧 V53 升级为 V53_R2；不升级的旧包可继续用老规避法：`设置 > Nintendo DS > 按键 > R2` 改成「无」等非快进项。还原回出厂英文原版后，原版只认 0/1，请先把「快速前进」改成 none。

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