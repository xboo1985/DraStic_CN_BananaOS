# DraStic 中文补丁包 · BananaOS 版

给 Anbernic **RG DS / RG DS Plus** 上的 **DraStic** 换上完整中文界面：菜单、选项、按键页全中文，金手指列表与「启用 / 禁用」状态也显示中文。

**从 v1.0.0 起，本仓库改用基于原版 DraStic r2.5.2.2 的注入式汉化方案**：只接管文本绘制与菜单布局，不改模拟器的加速、跳帧等执行路径。加速走原版 `clock_speed`（Speed override），保留原版行为，不再使用旧的六档倍速补丁。设置页字体整体靠左对齐。

> 本仓库分发补丁脚本、源码与汉化后的程序载荷，不含任何 ROM、BIOS 或商业游戏数据。DraStic 本体版权归原作者 Exophase 所有。

---

## 特性

| 项目 | 说明 |
| --- | --- |
| 界面语言 | 简体中文（主菜单 / 更改选项 / 视频选项 / 配置固件 / 配置按键 / 金手指列表） |
| 金手指 | 列表条目与启用状态中文显示；`usrcheat.dat` 原样沿用，中文条目可正常显示 |
| 加速 | 走原版 `clock_speed`（Speed override），无六档补丁、无叠加加速导致的掉帧 |
| 设置页布局 | 字体整体左对齐，标签与数值列按 16px 网格重新锚定 |
| 字体 | GNU Unifont 点阵（16/15/10/8 px），GB2312 字符集 |
| 安装方式 | 纯 shell 脚本，自动备份原版、原子替换、可一键还原 |
| 可逆 | `uninstall.sh` 还原安装前的原版与配置，存档和金手指不动 |
| 兼容性 | AArch64 Linux，BananaOS / ROCKNIX，菜单画布 800×480 |

---

## 界面截图

中文菜单（主菜单 / 更改选项，含金手指入口）：

![DraStic 中文菜单](screenshots/menu.png)

汉化金手指列表（中文条目与「启用 / 禁用」状态）：

![汉化金手指列表](screenshots/cheats.png)

---

## 快速安装

到 [Releases](https://github.com/xboo1985/DraStic_CN_BananaOS/releases) 下载最新的
`drastic-cjk-bananaos-v*.zip`，解压后把整个文件夹拷到设备。

**设备上有终端（推荐）：**

```sh
cd /banana/drastic-cjk
sh install.sh
```

脚本会校验二进制、找到 `/banana/drastic` 或 `/storage/.config/drastic`、备份原版为
`drastic.orig.bak`、原子替换，并把 `threaded_3d` 改为 `0`。

**只有（RG DS 掌机）：** 先把原版 `drastic` 下载到本地留底，上传新 `drastic` 为临时名再重命名覆盖，
然后把 `config/drastic.cfg` 里的 `threaded_3d` 改成 `0`。详见包内 `README.md`。

**卸载还原：** `sh uninstall.sh`，会把原版和原配置放回去，游戏存档与 `usrcheat.dat` 不改动。

> 安装前请先退出所有游戏和 DraStic，否则替换会失败（Text file busy）。

---

## 重要：`threaded_3d` 必须为 0

注入层 hook 了文本绘制，与 DraStic 的「多线程 3D」同时开启时，部分游戏（如二之国）会闪退。
安装脚本会自动把它改成 `0`。真机验证过的配置组合见包内 `drastic.cfg.recommended`：

```ini
fast_forward=0
clock_speed=3        # 原版 Speed override，约 200%
frameskip_type=2
threaded_3d=0
```

---

## 从源码构建

```sh
pip install ziglang capstone
export DRASTIC_SRC=/path/to/drastic     # 你自己的、未经修改的原版
./build.sh                              # -> build/drastic.cjk
python3 tools/verify.py build/drastic.cjk
python3 dist/package.py                 # -> dist/drastic-cjk-bananaos-v1.0.zip
```

构建针对特定原版硬编码地址。当前参考构建：

| 项 | 值 |
| --- | --- |
| 原版 md5 | `e1140dd6f7220d7a9949270119155664`（1 411 424 字节） |
| 产物 md5 | `cc3c4a447f7c956940c2ed3c8d784d9c`（2 403 166 字节） |

`tools/verify.py` 的 `REFERENCE_MD5` 指向上述产物。详见 [docs/BUILD.md](docs/BUILD.md) 与
[docs/INTERNALS.md](docs/INTERNALS.md)。

---

## 仓库结构

```
src/          注入层源码（C + ARM64 汇编 + 链接脚本）
tools/        打补丁、校验、生成资源工具（Python）
harness/      Unicorn 模拟验证与菜单预览
assets/       字库与菜单资源（可复现生成）
docs/         构建教程、注入原理、真机截图
dist/packet/  安装包内文本文件（安装/卸载脚本、配置参考、校验清单）
dist/package.py  打包脚本
build.sh / gen-assets.sh / Makefile
```

**注意**：本仓库不含原版 `drastic` 可执行文件；`build/drastic.cjk` 与安装包 ZIP 由构建产生，
只在 Releases 中分发。

---

## 历史方案（v0.8.x）

v0.8.1.3 及更早版本基于 **SuperDrastic 的 V53_R2 汉化载荷**，带六档倍速、R2 临时 1x、右上角倍速 OSD。
那套方案因加速路径与原版差异较大、部分游戏掉帧/闪退，自 v1.0.0 起不再维护。旧版本文件仍保留在 git 历史中，
可按需 `git checkout v0.8.1.3` 取回。

---

## 许可

- 源码：MIT（`LICENSE`）
- 中文字模：GNU Unifont，SIL OFL 1.1（`assets/OFL-1.1.txt`）
- DraStic 原版版权归 Exophase；本项目与原作者无关
