================================================================
  DraStic 中文补丁包 · BananaOS 0.7.0 版
  适用：Anbernic RG DS Plus + BananaOS 0.7.0
================================================================

一、这一版是什么

  这是「RG DS plus· DraStic 补丁包 0.6.1」在 BananaOS 0.7.0 上的适配版。
  中文程序本身与 0.6.x 版汉化包里的完全相同（菜单、选项、按键页全中文，
  六档倍速，菜单画布 800×480），因为作者没有公开中文程序的源码，
  无法为 0.7.0 重新编译，只能沿用成品程序。

  这一版改的是「怎么装、怎么防闪退、怎么还原」：
    1) 识别 BananaOS 0.7.0，报告里写明系统版本和 SuperDrastic 版本。
    2) 安装前把现有即时存档另存一份到 /data/drastic/savestates.pre_v070cn/。
    3) 体检报告里列出「记住了上下屏互换」的游戏。
    4) 入口脚本改用英文文件名，避免中文文件名在终端里变成问号无法运行。


二、怎么用（SSH / 终端）

  在电脑上连接掌机：

      ssh root@192.168.1.**

  进入补丁包所在目录（以放在数据分区为例）：

      cd /data/DraStic_CN_BananaOS_v0.7.0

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

  ★ 装完要【完全退出 DraStic 再重新打开】才生效。
    BananaOS 里在 设置 > Nintendo DS > 模拟器 选「superdrastic」才会用到 DraStic；
    默认的 bananads（BananaDS）不受本补丁影响。

三、BananaOS 0.7.0 下的注意事项

  1) 中文程序是独立编译的旧版本，官方 SuperDrastic 只对官方原版程序做过适配。
     如果换成中文版后出现闪退，运行  sh restore.sh  即可回到原版。

  2) 不要读取以前（旧系统或旧汉化版下）保存的即时存档，
     进游戏后重新存一份新的。安装前的旧存档已另存到
     /data/drastic/savestates.pre_v070cn/，需要时可以复制回 savestates/。

  3) 如果某个游戏一启动就闪退，先在游戏里按一次 L2（或 F + SELECT）
     取消「上下屏互换」，退出游戏后再重新进入试试。
     体检报告的「记住了上下屏互换的游戏」一栏会列出相关的游戏。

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

五、还原之后必做的一件事

  还原之后，进游戏前先把「快速前进」选成 none。
  原因：还原回去的是出厂原版，它的「快速前进」只有 开/关 两档，
  而中文版的档位在配置文件里存的是 1..6。如果不先调回 none，
  原版会把 1..6 一律当成「开」，变成不限速的高速运行。

六、随包文件清单

  install.sh / check.sh / restore.sh / force-install.sh   四个入口
  README.txt                                              本文件
  DS_CN_Payload/
    drastic_v53.bin        2,027,520 字节   中文完整版（安装时写进去的程序）
    drastic_stock.bin      1,411,424 字节   出厂原版（还原兜底）
    ds_cn_patch.sh                           引擎

  程序指纹（体检报告里会打印，可以对照）：

    0.6.1 中文完整版（800×480 画布）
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
