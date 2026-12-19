================================================================
  DraStic 中文补丁包 · BananaOS 0.7.0 / 0.8.0 / 0.8.1 版  （程序包版本 0.8.1.3）
  适用：Anbernic RG DS / RG DS Plus + BananaOS 0.7.0、0.8.0 或 0.8.1
================================================================

一、这一版是什么

  这是「RG DS plus· DraStic 补丁包 0.6.1」在 BananaOS 0.7.0 / 0.8.0 / 0.8.1
  上的适配版。中文程序本身与 0.6.x 版汉化包里的完全相同（菜单、选项、按键页全中文，
  六档倍速，菜单画布 800×480），因为作者没有公开中文程序的源码，
  无法重新编译，只能沿用成品程序。

  这一版改的是「怎么装、怎么防闪退、怎么还原」：
    1) 识别 BananaOS 0.7.0 / 0.8.0 / 0.8.1，报告里写明系统版本和 SuperDrastic 版本。
    2) 安装前把现有即时存档另存一份到 /data/drastic/savestates.pre_v070cn/。
    3) 体检报告里列出「记住了上下屏互换」的游戏。
    4) 入口脚本改用英文文件名，避免中文文件名在终端里变成问号无法运行。

  0.8.1.3 改了什么（修 R2 显示 1x 但游戏实际没降到 1x）：
    现象：按 R2 后右上角 OSD 变成 1x，但游戏运行速度没有真正降到原速。
    原因：0.8.1.2 的临时 1x 标志只接了 system_frame_sync 与倍速限速器，
          主循环 0x1e04c 仍直接读 fast_forward != 0 跳过音频背压等待 0x88640，
          导致显示 1x 时游戏仍按加速状态跑。
    修法：在 0x1e04c 改跳代码洞 0x3f9e200；临时 1x 标志置位时把 fast_forward
          当作 0 再走原判断，使 R2 临时 1x 与菜单快速前进选 none 完全一致。
          菜单和配置文件里的 fast_forward 仍保持所选档位不变，再按一次 R2 恢复。
    载荷指纹：2,027,520 字节，sha256 5d693cf2…dd4f；
              0.8.1.1（404d19b1…630a）与 0.8.1.2（f5b00600…63e1）旧载荷
              运行 install.sh 会自动升级。

  0.8.1.2 改了什么（加加速值 OSD，游戏运行时上屏右上角显示当前倍速）：
    现象需求：菜单选了 2.0x / 3.0x 后，游戏里看不到当前到底是多少倍速。
    显示方式：游戏运行时在上屏右上角显示 1x / 1.1x / 1.3x / 1.5x / 2.0x /
              2.5x / 3.0x，字体和左上角「显示速度」统计行相同（6×10 小字、
              白字黑底），右对齐到上屏最右侧；跟随「显示速度」开关显示/隐藏。
    联动：实时读取菜单的「快速前进」档位；按 R2 临时 1x 时显示 1x，
          再按一下 R2 恢复菜单档位，显示同步恢复（如 3.0x）。
    实现：只在 update_frame 的 OSD 收尾处加一个跳转（0x31108 -> 0x3f9e100），
          读取 fast_forward 与 R2 临时 1x 标志，用原有小字号字体画一行字后
          跳回 0x30e60；其余字节与 0.8.1.1 的 V53_R2 完全一致。
    载荷指纹：2,027,520 字节，sha256 f5b00600…63e1；
              0.8.1.1 的旧 V53_R2（404d19b1…630a）运行 install.sh 会自动升级。

  0.8.1.1 改了什么（换载荷 V53_R2，修 R2 把加速档位打成 none 的问题）：
    现象：菜单里选了 3.0x 加速，按一下 R2 就掉回 1x，菜单里显示 none。
    原因：V53 的六档倍速直接存在 fast_forward 里，原版 R2 热键把它当 0/1 开关：
          第一次按把非零值清成 0（none），再按一次写成 1（1.1x），档位丢失。
    修法：新载荷 V53_R2 不再改 fast_forward，另用 BSS 里一个临时 1x 标志：
          按一下 R2 -> 临时 1x；再按一下 -> 恢复菜单里选的档位；
          菜单和配置文件里的档位保持不变，重启后仍是所选档位。
          二进制改动：update_input 热键分支、system_frame_sync 0xed5c 跳过加速分支、
          倍速入口判定、PT_LOAD#2 p_memsz +0x1000 提供清零 BSS 页；其余与 V53 相同。
    载荷指纹：2,027,520 字节，sha256 404d19b1…630a；
              旧 V53（8aae5a76…8e5f）运行 install.sh 会自动升级到 V53_R2。

  0.8.1.0 改了什么（适配 BananaOS 0.8.1，载荷一个字节没动）：
    官方 v0.8.0 -> v0.8.1 只有 7 个文件改动（ci.yml、VERSION、post-image.sh、
    docs/0.8.1.md、firstboot、gpt-test.py、banana-gpt.py），全是 SD 卡分区表
    启动修复；drastic.mk、superdrastic.mk、run-drastic、run-nds 都没改，
    所以 DraStic 引擎与随包基线仍是同一份，不需要新的程序载荷。
    这一版只做两件事：
      · 版本识别名单从「0.7.0 / 0.8.0」扩为「0.7.0 / 0.8.0 / 0.8.1」，
        在 0.8.1 上体检直接判「适配 = 在适配名单内」，不再出现「不在适配名单内」提示；
      · 界面文案、入口脚本注释、注意事项统一改为「BananaOS 0.7.0 / 0.8.0 / 0.8.1」。
    安装 / force / restore 补齐数据目录（0.8.0.3 起的行为）保持不变。

  0.8.0.3 修了什么（载荷一个字节没动，改的是脚本行为）：
    现象：装完汉化后，点开任意 NDS 游戏，一两秒就退回菜单，
          /data/banana/logs/banana-ui.log 里是
              ***Failed to load system file drastic_bios_arm9.bin.
              FATAL: Could not load system files.
    原因：BananaOS 的 run-drastic 只在 /data/drastic/drastic 「不存在」时，才把
          /usr/share/drastic 下的 system/、game_database.xml、usrcheat.dat 复制到
          /data/drastic（首次运行播种）。本补丁在那之前就把 drastic 放了进去，
          播种那一段被整段跳过，/data/drastic/system/ 一直是空的 —— DraStic 找不到
          BIOS，任何游戏都是启动即退回。重刷系统、清空 /data 后重装补丁最容易踩到。
    改法：install.sh / force-install.sh / restore.sh 现在都会先补齐缺失的数据文件
          （只补缺的，已有的一个字节都不动）；体检报告新增「数据目录完整性」；
          安装完成提示新增第 5 条。
    已经装好并在正常玩的机器不用重装；重刷过系统的、或遇到上面症状的，跑一次
    install.sh 即可。

  0.8.0.2 改了什么（只改文字，脚本逻辑和载荷都没动）：
    真机上踩到的一件事：装完只重开 DraStic 程序是不够的。安装替换的是
    /data/drastic/drastic，但当时正在跑的旧进程和它已经加载的 libsuperdrastic.so
    还留在内存里，会把菜单状态卡住 —— 表现为菜单里点「DraStic 菜单」没反应、
    点「保存」提示「DraStic 未写入存档状态」。重启掌机一次即恢复正常。
    所以这一版把安装 / 还原后的提示统一改成「请重启掌机一次」，
    并在第三节注意事项里加了第 4 条说明。

  0.8.0.1 改了什么（只改文字和体检，载荷一个字节都没动）：
    BananaOS 0.8.0 的 DraStic 引擎与 0.7.0 是同一份 —— 官方 0.8.0 的
    buildroot/package/drastic/drastic.mk 与 v0.7.0 逐行相同（同一个 ROCKNIX
    归档、同样的安装命令），SuperDrastic 也是同一个 commit，所以本包两个
    系统版本通用，不需要为 0.8.0 单独出程序。
    因此这一版只做三件事：
      · 版本识别加上 0.8.0，界面文案统一改成「0.7.0 / 0.8.0」；
      · 体检报告新增「引擎对账」：打印系统自带 /usr/share/drastic/drastic 的
        大小、sha256、版本串，与随包基线比对。一致 = 本包适用于当前系统；
        不一致 = 系统换过引擎，install 会以「未知版本」拒绝，报告会提示先用
        force-install.sh 并联系作者出适配版；
      · 安装完成的注意事项里补了一条：系统升级不会覆盖已装的汉化。

  0.7.0.1 修了什么：
    中文程序载荷由 drastic_v53.bin 改名为 drastic.bin；
    引擎同时认这两个名字，旧包（还是 drastic_v53.bin）照样能用。
    已在 RG DS Plus 上验证（BananaOS 0.7.0 / SuperDrastic 0.5.0-beta.1-banana.2）：
    check / 全新安装 / 已是中文版时重复安装 / restore 还原，四项全部通过。

  0.8.1.2 的完整补丁包目录名是 DraStic_CN_BananaOS_v0.8.1.3，
  和 0.7.0、0.7.0.1 可以并存，互不覆盖。


二、怎么用（SSH / 终端）

  在电脑上连接掌机：

      ssh root@192.168.1.**

  进入补丁包所在目录（以放在数据分区为例）：

      cd /data/DraStic_CN_BananaOS_v0.8.1.3
  然后运行其中一个入口：

      sh install.sh         安装中文完整版
      sh check.sh           只看不改，出一份诊断报告
      sh restore.sh         撤销，回到出厂原版（英文）
      sh force-install.sh   目标文件身份不明、install.sh 拒绝时，
                            强制写入中文版（一定先备份）

  屏幕会打印一份中文报告，同时写到这三处（内容相同）：

      <本包目录>/DraStic_CN_Result.txt
      /data/drastic/DraStic_CN_Result.txt
      /data/banana/logs/DraStic_CN_Result.txt

  ★ 装完要【重启掌机一次】才生效（只重开程序不够，见第三节第 4 条）。
    BananaOS 里在 设置 > Nintendo DS > 模拟器 选「superdrastic」才会用到 DraStic；
    默认的 bananads（BananaDS）不受本补丁影响。

三、BananaOS 0.7.0 / 0.8.0 / 0.8.1 下的注意事项

  0) 0.8.0 / 0.8.1 没有换模拟器引擎：官方 0.8.0 的 drastic.mk 与 0.7.0 逐行相同，
     0.8.1 只改了 GPT 启动修复相关的文件；装在本机的引擎不会因为系统升级
     被重置（run-drastic 只在 /data/drastic/drastic 不存在时才从只读分区
     拷一份）。所以升级之后中文版照旧生效，不必重装；重装也只是幂等，
     不会重复备份。若哪天官方换了引擎，体检报告的「引擎对账」会显示哈希不一致。

  1) 中文程序是独立编译的旧版本，官方 SuperDrastic 只对官方原版程序做过适配。
     如果换成中文版后出现闪退，运行  sh restore.sh  即可回到原版。

  2) 不要读取以前（旧系统或旧汉化版下）保存的即时存档，
     进游戏后重新存一份新的。安装前的旧存档已另存到
     /data/drastic/savestates.pre_v070cn/，需要时可以复制回 savestates/。

  3) 如果某个游戏一启动就闪退，先在游戏里按一次 L2（或 F + SELECT）
     取消「上下屏互换」，退出游戏后再重新进入试试。
     体检报告的「记住了上下屏互换的游戏」一栏会列出相关的游戏。

  4) 装完务必重启掌机一次。只重开 DraStic 程序的话，旧进程和它加载过的
     libsuperdrastic.so 会把菜单卡住，表现为菜单里点「DraStic 菜单」没反应、
     点「保存」提示「DraStic 未写入存档状态」；重启后即恢复，与汉化包无关。

  5) 如果所有游戏都是「点开就退回」，看体检报告的「数据目录完整性」：
     system/ 缺文件时 DraStic 会报 Could not load system files 并秒退，
     运行一次 install.sh 会自动补齐（与汉化无关，原版同样会这样）。

  6) V53_R2 的 R2 轻量开关：游戏中按一下 R2 临时切回 1x（实际运行等效 none），
     再按一下恢复菜单里选的加速档位（如 3.0x）。设置里的档位不会被 R2 改成 none。
     上屏右上角会显示当前实际倍速（1x / 1.1x … 3.0x），与左上角 FPS
     统计行同字号；按 R2 临时降速时显示 1x，再按一下恢复显示所选档位。

四、六档倍速怎么用

  进游戏 -> 按 M 键开菜单 -> 更改选项 -> 快速前进 -> 左右选档：

      none     原速 60fps     60fps（= 没开加速）
      1.1x     66fps          33fps
      1.3x     78fps          39fps
      1.5x     90fps          45fps
      2.0x     120fps         60fps   推荐
      2.5x     150fps         50fps
      3.0x     180fps         60fps   推荐（最快）

  · 改档位当场生效，退回游戏即可，不用重启程序。
  · R2 轻量开关：按一下 R2 临时 1x（实际运行等效 none），再按一下恢复这里选的档位。
  · 上屏右上角实时显示当前实际倍速（跟随「显示速度」开关）。

五、还原之后必做的一件事

  还原之后，进游戏前先把「快速前进」选成 none。
  原因：还原回去的是出厂原版，它的「快速前进」只有 开/关 两档，
  而中文版的档位在配置文件里存的是 1..6。如果不先调回 none，
  原版会把 1..6 一律当成「开」，变成不限速的高速运行。

六、随包文件清单

  install.sh / check.sh / restore.sh / force-install.sh   四个入口
  README.txt                                              本文件
  DS_CN_Payload/
    drastic.bin            2,027,520 字节   中文完整版（安装时写进去的程序）
                                          旧名 drastic_v53.bin 同样可用
    drastic_stock.bin      1,411,424 字节   出厂原版（还原兜底）
    ds_cn_patch.sh                           引擎

  程序指纹（体检报告里会打印，可以对照）：

    中文完整版 V53_R2（800×480 画布 + R2 真 1x 开关 + 加速值 OSD，文件名 drastic.bin）
        5d693cf2ef39b915dd0b68f9066f718d5b56d267dcb80d243b8f9821abaddd4f
        2,027,520 字节

    旧版 V53_R2（v0.8.1.2；有加速值 OSD 但 R2 临时 1x 未覆盖主循环；install 会自动升级）
        f5b0060069d13376d57e94f2c16ac0ea96976aaa48e10b4e3b31e52be27e63e1
        2,027,520 字节

    旧版 V53_R2（v0.8.1.1；含 R2 轻量开关但无加速值 OSD；install 会自动升级）
        404d19b129f566bc2d6162da7ea73f60531bdbcaafd22878c7ec67bd4edc630a
        2,027,520 字节

    旧中文完整版 V53（v0.7.0.1～v0.8.1.0；install 会自动升级为 V53_R2）
        8aae5a762acf0f6891862c30dcf888f190094396af0b20dd6878268a4df48e5f
        2,027,520 字节

    出厂原版（BananaOS 英文原版）
        1a08d96a099ba9c0c90a099f49ecb5a32a096709db49c28f7a367c12dfc05ef2
        1,411,424 字节

  ★ DS_CN_Payload 里的文件一个都不能少、一个都不能改。
    少了会报「载荷缺失/校验不符」并拒绝执行。
    载荷即使丢了，check.sh 和 restore.sh 照样能用。

七、项目地址

  BananaOS：https://github.com/Bananalinux/BananaLinux
  SuperDrastic：https://github.com/Bananalinux/SuperDrastic
