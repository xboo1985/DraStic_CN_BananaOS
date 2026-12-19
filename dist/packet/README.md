# DraStic 中文汉化版 · BananaOS 安装包

基于 **原版 DraStic r2.5.2.2**（BananaOS 0.8.1 自带版本）的注入式汉化：
菜单全中文、金手指列表与「启用 / 禁用」状态中文显示，**保留原版加速逻辑**，
不做六档加速、不改 `clock_speed` 语义。设置页字体已整体左移对齐。

这个包里是**已经打好的完整可执行文件**，目标设备不需要自备原版、也不需要编译工具链。

---

## 包内文件

| 文件 | 用途 |
|---|---|
| `drastic` | 汉化后的完整程序（md5 `cc3c4a447f7c956940c2ed3c8d784d9c`，2 403 166 字节） |
| `install.sh` | 设备端安装：校验 → 备份原版 → 替换 → 修正 `threaded_3d` |
| `uninstall.sh` | 还原安装前的原版与配置 |
| `drastic.cfg.recommended` | 关键配置参考值（**不要直接覆盖**你的 `drastic.cfg`） |
| `checksums.md5` | 校验清单 |
| `VERSION` | 版本与构建信息 |

---

## 兼容性

- **架构**：AArch64 Linux（ARM64），与 RG DS 同代 BananaOS / ROCKNIX 设备
- **屏幕**：菜单网格按 **800×480** 设计；分辨率不同的机型可能出现排版偏移
- **原版版本**：因为整份替换，设备自带 DraStic 的版本/md5 不影响安装
- **不包含**原版 DraStic 本体以外的系统组件；使用前请确保你有权运行 DraStic

---

## 安装方法 A：设备上有终端（推荐）

把整个解压后的文件夹拷到设备（例如 `/banana/drastic-cjk/`），然后：

```sh
cd /banana/drastic-cjk
sh install.sh
```

脚本会依次：

1. 校验包内 `drastic` 的 md5；
2. 自动查找 `/banana/drastic`、`/storage/.config/drastic`、`$HOME/.config/drastic` 等目录，
   也可用 `DRASTIC_DIR=/your/path sh install.sh` 指定；
3. 把设备原版备份为 `drastic.orig.bak`；
4. 用临时文件 + 原子改名替换 `drastic`，并保留原文件权限；
5. 若 `config/drastic.cfg` 中 `threaded_3d=1`，改为 `0` 并备份配置为 `.cjk.bak`。

> **安装前请先退出所有游戏和 DraStic**，否则替换可能失败（Text file busy）。

## 安装方法 B：只有 SFTP（RG DS 掌机）

掌机的 SFTP 不能执行命令，按下面手动替换：

1. 用 SFTP 登录设备（用户 `banana`，密码 `linux`），进入 `/banana/drastic/`；
2. **先把原版下载到本地保存一份**（例如 `drastic.orig.bak`）——这是唯一的还原凭据；
3. 上传包内的 `drastic`，先传成 `drastic.cjk.new`，再在 SFTP 里重命名为 `drastic` 覆盖原文件
   （直接覆盖正在执行的程序会失败）；
4. 编辑 `/banana/drastic/config/drastic.cfg`，把 `threaded_3d=1` 改成 `threaded_3d=0`；
5. 重启设备后进入游戏验证。

SFTP 通常无法 `chmod`。若换上去后无法启动，用文件管理器给 `drastic` 加上执行权限，
或通过能执行命令的终端执行 `chmod 755 /banana/drastic/drastic`。

---

## 卸载 / 还原

```sh
cd /banana/drastic-cjk
sh uninstall.sh
```

会把 `drastic.orig.bak` 放回去，并恢复被改过的 `drastic.cfg`。
**游戏存档和 `usrcheat.dat` 不会被删除。**

---

## 重要：关于 `threaded_3d`

汉化层 hook 了文本绘制，与 DraStic 的「多线程 3D」同时开启时，部分游戏（如二之国）
会在进入游戏后闪退。**务必保持 `threaded_3d=0`。**

真机验证过的配置组合：

```ini
fast_forward=0
clock_speed=3        # 原版 Speed override，约 200%
frameskip_type=2
threaded_3d=0
```

`clock_speed` 走的是原版 Speed override 路径，不再有六档加速叠加导致的掉帧/崩溃。
若某个游戏仍有专属 cfg，也要检查里面的 `threaded_3d`。

## 关于中文金手指

菜单和金手指界面的中文由本包提供；金手指**条目内容**来自你自己的 `usrcheat.dat`
（中文版一般为 UTF-16LE），汉化后能正常显示中文名称。本包不含、也不修改 `usrcheat.dat`。

---

## 校验

在电脑或设备上执行：

```sh
md5sum -c checksums.md5
```

正确结果应为 `drastic: OK`。

---

## 来源与许可

- 汉化工具链源码：MIT（见上游项目 `LICENSE`）
- 中文点阵字模：GNU Unifont，SIL OFL 1.1
- DraStic 原版版权归原作者所有；本包只做个人使用/备份替换，不授予 DraStic 的使用权

版本 `1.0`，构建 md5 `cc3c4a447f7c956940c2ed3c8d784d9c`。
