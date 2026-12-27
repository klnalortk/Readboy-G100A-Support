# 读书郎 G100A 备份档案（3_固件与备份）

> 本目录存放读书郎 G100A 的**两份完整机子备份**：一份是原厂系统的 EDL 克隆，一份是刷好并调整后的 LineageOS 18.1 全系统备份。
> **禁止商用！** 所有固件与镜像版权归原权利人（读书郎 / LineageOS / lk2nd 等）所有，仅用于设备维修、恢复与个人研究。

## 一、两份备份一览

| 项目 | ① 原厂系统 EDL 克隆 | ② LineageOS 18.1 全系统备份 |
| --- | --- | --- |
| 文件夹 | [`edl_dump_20261226/`](edl_dump_20261226/README.md) | [`linos/`](linos/README.md) |
| 备份日期 | 2026-12-26 | 2026-12-27 |
| 系统 | 读书郎原厂系统（内核 3.18.31-perf，#36，2021-01-08） | LineageOS 18.1 / Android 11（`18.1-20261205-UNOFFICIAL-Mi8937_4_19`） |
| 读取方式 | **9008（EDL）** + qdl v2.9.1 + firehose，按 GPT 分区只读回读 | 系统内 `adb root` + `dd` 从 `/dev/block/by-name/` 直接读出 |
| 是否含用户数据 | 否（userdata 未导出） | 否（只含系统本身） |
| 核心文件 | 48 个分区镜像 + `system_full.img` + 3 个 boot 镜像 + GPT | `boot.img`（lk2nd + 内核）、`super.img`（动态分区容器）、`一键刷回.bat`、`校验值.txt`、`.tar.gz` 压缩包 |
| 目录大小 | 约 10.3 GB | 约 6.6 GB（含 1.99 GB 的 .tar.gz） |
| 恢复方式 | 9008 下用 qdl / QFIL 写回分区 | lk2nd fastboot 下 `fastboot flash`（或双击 `一键刷回.bat`） |
| 主要用途 | 回滚原厂系统、救砖、制作/研究第三方 ROM | 恢复「刷好、可用、调整过」的 LineageOS 状态 |
| 详细说明 | [`edl_dump_20261226/README.md`](edl_dump_20261226/README.md) | [`linos/README.md`](linos/README.md) |

## 二、我该用哪一份？

| 我想要… | 用这份 | 怎么刷 |
| --- | --- | --- |
| 回到读书郎原厂系统 / 救砖 / 去掉 lk2nd | `edl_dump_20261226` | 进 9008 → qdl 或 QFIL 写回 `boot`（`boot_stock_v2.img`）与 `system`（`system_full.img`）等分区 |
| 回到刚才那套可用的 LineageOS 18.1 | `linos` | 进 lk2nd fastboot（关机按住音量下插 USB）→ 双击 `一键刷回.bat`，或手动 `fastboot flash boot/super` |
| 只要 Root 的原厂 boot | `edl_dump_20261226/boot_CURRENT.bin` | 9008 下写回 `boot`（原厂内核 + Magisk v23.0 修补过的 ramdisk） |
| 只要干净的原厂 boot | `edl_dump_20261226/boot_stock_v2.img` | 9008 下写回 `boot`（原厂内核 + 无 Magisk 原厂 ramdisk） |

> ⚠️ 两个方向不要混：**刷回原厂 boot 会覆盖 lk2nd**，之后第三方 fastboot 就没了；为了继续用第三方系统，只刷 `linos/` 的镜像，不要动 `edl_dump_20261226/` 里的 boot。

## 三、目录结构

```text
3_固件与备份/
├── README.md                        ← 本文件（备份总说明）
├── edl_dump_20261226/               ← ① 原厂系统 EDL 克隆备份（2026-12-26，约 10.3 GB）
│   ├── README.md                    ← 原厂备份详细说明（文件说明 / 分区表 / 校验值 / 恢复方法）
│   ├── partitions/                  ← 48 个分区镜像（46 个分区 + system 的 4 个后续分段）
│   ├── system_full.img              ← system 完整镜像（4,831,838,208 B，5 段拼接校验一致）
│   ├── boot_CURRENT.bin             ← 当时 boot 分区原样（原厂内核 + Magisk v23.0 补丁 ramdisk）
│   ├── boot_CURRENT.kernel          ← 拆出的内核（22,332,416 B）
│   ├── boot_CURRENT.ramdisk.cpio    ← 解压出的 ramdisk（4,694,700 B）
│   ├── boot_ramdisk_list.txt        ← ramdisk 文件清单
│   ├── boot_stock_v2.img            ← 纯原厂 boot（无 Magisk）★回滚首选
│   ├── boot_stock_rebuilt.img       ← 重打包原厂 boot（备用）
│   ├── gpt_raw.bin                  ← GPT 原始数据（4 MB）
│   ├── gpt_partitions.csv           ← 47 个分区起止 LBA 与大小
│   ├── misc.bin                     ← misc 分区（1 MB）
│   ├── extracted/                   ← 提取出的 boot/recovery init 可执行文件
│   ├── recovery_res_keys.txt        ← recovery res 公钥
│   └── qdl_*.log                    ← qdl 读取/写回全过程日志
└── linos/                           ← ② LineageOS 18.1 全系统备份（2026-12-27，约 6.6 GB）
    ├── README.md                    ← LOS 备份详细说明（文件说明 / 恢复方法 / 注意事项）
    ├── boot.img                     ← 64 MB：lk2nd（前 512 KB）+ LineageOS 内核与 ramdisk
    ├── super.img                    ← 4.5 GB：动态分区容器（system/vendor/product/odm/system_ext）
    ├── 一键刷回.bat                  ← 一键恢复脚本（Windows）
    ├── 校验值.txt                    ← 两个镜像的大小与 SHA-256
    ├── 使用说明.txt                  ← 原始使用说明
    └── G100A-LOS18.1-backup-20261227.tar.gz  ← 上述文件的压缩包（1.99 GB）
```

> 配套的刷机工具在同级目录：`1_工具/`（platform-tools、Magisk v23.0、qdl zip）、`2_驱动/`（高通驱动）、`4_9008底层工具/`（firehose 与 qdl）、`5_scrcpy/`（投屏）。

## 四、校验（防止文件损坏）

Windows 上可用任意一种方式复核 SHA-256：

```powershell
Get-FileHash -Algorithm SHA256 .\linos\boot.img
certutil -hashfile .\edl_dump_20261226\boot_stock_v2.img SHA256
```

关键校验值（完整表见各目录 README 与 `linos/校验值.txt`）：

| 文件 | 字节数 | SHA-256 |
| --- | ---: | --- |
| `linos/boot.img` | 67,108,864 | `e0568d146d3ad34030bcde3011b96e7020968c69ce7f79b747306f2cb6c78c46` |
| `linos/super.img` | 4,831,838,208 | `c1801a0641eb5d77a7b264db19421e657ececa4a1343ef1a02f1ed7fd6c0478f` |
| `linos/G100A-LOS18.1-backup-20261227.tar.gz` | 1,990,706,877 | `8fec8227329791eff2d5d3f373552ddfdb20362538e93aa8aef05d3737cc54a0` |
| `edl_dump_20261226/boot_stock_v2.img` | 67,108,864 | `4dab740cc907f701938a05eddb8610dca3b9a0f052006fc56ce8803f4841bdf1` |
| `edl_dump_20261226/boot_CURRENT.bin` | 67,108,864 | `ce52c71e8774d0ddd67e15d127baa1c034858092b822f61a3ff8732ac9f747b5` |
| `edl_dump_20261226/system_full.img` | 4,831,838,208 | `ab28d2989fb5cc42cd88bc21b2782403ac3dd9db80af0c2f1811a78dd2888b17` |
| `edl_dump_20261226/partitions/aboot.img` | 1,048,576 | `69473aeb7ebdf798a640864dbcec1247b0b3b7e35bff788a982b8d55bb24b41e` |

> 更多文件（`boot_stock_rebuilt.img`、`gpt_raw.bin`、`recovery.img`、`modem.img`、`oem.img`、`persist.img` 等）的 SHA-256 见 `edl_dump_20261226/README.md` 第六节。

## 五、归档与 Releases 下载

- 这些备份文件单体达 4.8 GB，远超 Git 仓库单文件限制，因此**不直接放进 Git 仓库**；仓库内（`backups/`）只收录两份 README 与小体积的文本清单/脚本。
- 完整镜像已压缩并通过 Release [`backup-2026-12-27`](https://github.com/klnalortk/Readboy-G100A-Support/releases/tag/backup-2026-12-27) 发布：

| Release 资产 | 大小 | 对应备份 | 说明 |
| --- | ---: | --- | --- |
| `G100A-stock-EDL-dump-20261226.7z.001` ~ `.004` | 4 卷共 6,237,020,509 B | ① 原厂 EDL 克隆 | **4 卷全部下载**；每卷 1900 MiB；7z（LZMA2）分卷压缩，用 7-Zip 右键 `.001` → 提取即可自动合并解压，得到整个 `edl_dump_20261226/` 目录（约 10.3 GB，81 个文件，含 `README.md`） |
| `G100A-LOS18.1-backup-20261227.tar.gz` | 1,990,706,877 B | ② LineageOS 18.1 全系统 | 单个文件，与 `linos/` 目录内容一致（包内：`boot.img`、`super.img`、`readme.txt`、`flash-back.bat`、`checksums.txt`），`tar.exe -xzf` 或 7-Zip 解压 |
| `SHA256SUMS.txt` | 585 B | 校验值 | 4 个分卷 + `tar.gz` 的 SHA-256 |
| `G100A-stock-EDL-dump-20261226.7z.filelist.txt` | 8,874 B | 文件清单 | 原厂压缩包内 81 个文件的完整列表（体积 / 时间 / CRC） |

**分卷 SHA-256：**

| 文件 | 字节数 | SHA-256 |
| --- | ---: | --- |
| `G100A-stock-EDL-dump-20261226.7z.001` | 1,992,294,400 | `3f2b8d14e5758c54a29de1654133e076d1de09ab8e2b0ce7c5f3c9730512446f` |
| `G100A-stock-EDL-dump-20261226.7z.002` | 1,992,294,400 | `f279b2380c31381447c23d24d494c420c3a682ce2042740a5b7fa5828663234d` |
| `G100A-stock-EDL-dump-20261226.7z.003` | 1,992,294,400 | `2c6d2aa932b32378a00670a645f9f1b98bfe674b79830fdcdc66d9e071b55c8e` |
| `G100A-stock-EDL-dump-20261226.7z.004` | 260,137,309 | `033588dca7c718e890bfc482a25724f655206fad2181d3db27bd11919d790db8` |
| `G100A-LOS18.1-backup-20261227.tar.gz` | 1,990,706,877 | `8fec8227329791eff2d5d3f373552ddfdb20362538e93aa8aef05d3737cc54a0` |

**解压方式：**

- **原厂 7z 分卷**：4 个分卷放同一目录 → 安装 [7-Zip](https://www.7-zip.org/) → 右键 `G100A-stock-EDL-dump-20261226.7z.001` → 7-Zip → 提取到当前位置（会自动读取 `.002`~`.004`，无需手动合并）；或命令行 `7z x G100A-stock-EDL-dump-20261226.7z.001`。
- 手动合并（可选）：

```bat
copy /b G100A-stock-EDL-dump-20261226.7z.001+G100A-stock-EDL-dump-20261226.7z.002+G100A-stock-EDL-dump-20261226.7z.003+G100A-stock-EDL-dump-20261226.7z.004 G100A-stock-EDL-dump-20261226.7z
```

  合并后的 `.7z` 应为 6,237,020,509 字节，再用 7-Zip 解压。
- **LOS 整包**：`tar.exe -xzf G100A-LOS18.1-backup-20261227.tar.gz`（Windows 10/11 自带）或用 7-Zip 解压，之后按 [`linos/README.md`](linos/README.md) 恢复。

> 解压后原厂备份的完整文件说明、分区清单与镜像 SHA-256 见 [`edl_dump_20261226/README.md`](edl_dump_20261226/README.md)。
- **禁止商用**：严禁倒卖固件、付费刷机、打包售卖等任何商业用途；原厂固件版权归读书郎（Readboy）及原权利人所有。
- 刷机有风险，操作前请核对 SHA-256；因误操作造成的后果由操作者自行承担。

---

*返回：[仓库主 README](../README.md)*