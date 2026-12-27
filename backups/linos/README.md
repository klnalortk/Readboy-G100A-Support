# 读书郎 G100A LineageOS 18.1 全系统备份（linos）

> 备份日期：2026-12-27　｜　来源设备：读书郎 G100A（msm8917 / msm8952，eMMC）　｜　源设备序列号：`7d18f49f8829`

## 一、这份备份是什么

- 从平板里**直接读出来的、当时正在运行的那套系统**（已刷好并调整过、可正常使用的 LineageOS 18.1），**不是网络下载的包**。
- 恢复它，就等于恢复「平板现在这个状态」。
- 这是**第三方系统**的备份，不是原厂系统；要回原厂请用另一份 `../edl_dump_20261226/`。

### 系统信息（备份时）

| 项目 | 内容 |
| --- | --- |
| ROM | LineageOS 18.1（Android 11） |
| 版本号 | `18.1-20261205-UNOFFICIAL-Mi8937_4_19` |
| 设备名 | `rolex`（Lineage 对 Mi8937 平台的代号） |
| 架构 | arm64-v8a |
| 构建类型 | userdebug |
| 设备 | 读书郎 G100A（msm8917 / msm8952，eMMC） |
| 源设备序列号 | `7d18f49f8829` |

## 二、文件说明

| 文件 | 大小 | 说明 |
| --- | ---: | --- |
| `boot.img` | 67,108,864 B（64 MB） | **lk2nd 引导（前 512 KB）+ LineageOS 内核与 ramdisk（512 KB 之后）**，一个文件就包含了整个引导链。SHA-256：`e0568d146d3ad34030bcde3011b96e7020968c69ce7f79b747306f2cb6c78c46` |
| `super.img` | 4,831,838,208 B（4.5 GB） | **动态分区容器**，里面装着 `system` / `vendor` / `product` / `odm` / `system_ext` 五个系统分区。SHA-256：`c1801a0641eb5d77a7b264db19421e657ececa4a1343ef1a02f1ed7fd6c0478f` |
| `一键刷回.bat` | 1,324 B | 傻瓜式恢复脚本，双击就能刷（Windows） |
| `校验值.txt` | 522 B | 两个镜像的大小与 SHA-256，用来确认文件没损坏 |
| `使用说明.txt` | 3,475 B | 原始使用说明（本 README 即基于它整理） |
| `G100A-LOS18.1-backup-20261227.tar.gz` | 1,990,706,877 B（约 1.85 GB） | 上面这些文件的压缩包（长期保存/分享用，省空间）。包内：`boot.img`、`super.img`、`readme.txt`、`flash-back.bat`、`checksums.txt`。SHA-256：`8fec8227329791eff2d5d3f373552ddfdb20362538e93aa8aef05d3737cc54a0` |
| `README.md` | — | 本文件 |

> 两份校验值均已实测复核：`boot.img` 的 SHA-256 与 `校验值.txt` 完全一致；`super.img` 的 SHA-256 也与 `校验值.txt` 完全一致。

## 三、怎么恢复（平板已经刷坏 / 想回到这个状态时）

### 方法 A：一键脚本（推荐，Windows）

1. 关机。按住「音量下」再插 USB，进入 **lk2nd 的 Fastboot 界面**。
2. 双击本文件夹里的 `一键刷回.bat`（或压缩包里的 `flash-back.bat`）。
3. 按提示按任意键，等出现两个 `OKAY` 和最后的 `Finished` 即可。
4. 脚本最后会自动重启平板。

> ⚠️ `一键刷回.bat` 里写死了 fastboot 路径：`C:\Users\klnalortk\Desktop\G100A刷机\1_工具\platform-tools\fastboot.exe`。
> 如果你的工具不放在这个位置，请用记事本打开 bat，把 `set "PT=..."` 那一行改成你自己的 platform-tools 路径，或者直接把 `fastboot.exe` 所在目录加进 PATH / 改用手动命令。

### 方法 B：手动命令（在 CMD 里进到本文件夹后执行）

```bash
fastboot flash boot  boot.img
fastboot flash system super.img
fastboot continue
```

说明：

- 刷 `super.img` 要几分钟到十分钟，中途不要拔线、不要断电。
- 不要先执行 `fastboot format`，会白做一遍，没必要。
- 刷完第一次开机会比较慢（要重建缓存），耐心等。

## 四、注意事项

1. `boot.img` 里已经含有 lk2nd，**不要另外单独刷 lk2nd**，否则这套引导会乱。
2. 本机没有 `vbmeta` / `dtbo` 分区，不用管校验，也不要去找这些文件。
3. `super.img` 必须整份刷到 `system` 分区（`fastboot flash system super.img`），不要在分区管理器里只刷某个逻辑分区。
4. 恢复后如果卡在读书郎 Logo：
   - 先看是不是没等够时间（第一次开机 3~5 分钟正常）；
   - 再确认 `super.img` 是不是完整（核对 SHA-256）；
   - 仍不行就用 9008（qdl + firehose）把这套镜像按分区写回去。
5. 这套备份**不含用户数据**（照片、应用、账号），只含系统本身。换机 / 重刷后需要重新登录、重新装应用。
6. 刷机前请确认设备当前处于 **lk2nd fastboot**（不是 9008、也不是原厂 fastboot）；如果当前卡在 Logo 进不去 lk2nd fastboot，需要先从 9008 刷回 `boot.img`。

## 五、以后想再备份一次

平板开机、USB 调试打开，电脑上执行：

```bash
adb shell setprop service.adb.root 1
adb root
adb shell dd if=/dev/block/by-name/boot   of=/sdcard/boot.img  bs=1M
adb shell dd if=/dev/block/by-name/system of=/sdcard/super.img bs=4M
adb pull /sdcard/boot.img
adb pull /sdcard/super.img
```

> 注意 super 有 4.5 GB，平板存储要留够空间。

## 六、与另一份备份怎么区分

| | 本目录（`linos`） | 原厂备份（`../edl_dump_20261226`） |
| --- | --- | --- |
| 系统 | LineageOS 18.1（Android 11，第三方） | 读书郎原厂系统 |
| 读法 | 系统内 `adb root` + `dd` 读取 | 9008（EDL）+ qdl + firehose 读取 |
| 引导 | `boot.img` 含 lk2nd + Lineage 内核 | 原厂 boot（内核 3.18.31） |
| 刷回方式 | lk2nd fastboot：`fastboot flash` / 一键刷回.bat | 9008：qdl / QFIL 按分区写回 |
| 用途 | 恢复刷好可用的 LineageOS 状态 | 回滚原厂、救砖 |

## 七、版权与免责声明

- 本备份内包含的 LineageOS / lk2nd 等第三方组件版权归各自作者所有；读书郎原厂相关部分版权归读书郎（Readboy）所有。仅供个人设备维修、恢复与学习研究使用，**禁止商用**。
- 刷机有风险，操作前请核对 SHA-256 并理解每一步；因误操作造成的后果由操作者自行承担。

---

*返回：[上一级：备份总说明](../README.md)　｜　[仓库主 README](../../README.md)*