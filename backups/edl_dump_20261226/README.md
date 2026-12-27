# 读书郎 G100A 原厂系统 EDL 克隆备份（edl_dump_20261226）

> 备份日期：2026-12-26　｜　来源设备：读书郎 G100A（msm8917 / msm8952，eMMC）　｜　方式：9008（EDL）只读回读

## 一、这份备份是什么

- 通过 **9008（EDL）模式**，使用 `qdl v2.9.1` + 高通 firehose（`prog_emmc_firehose_8917_ddr.mbn`），按 GPT 分区表**逐个分区只读回读**得到的**原厂系统克隆**。
- 内容就是备份当时平板里的原厂系统本身，**不是网络下载的刷机包**，网上也没有同款公开包。
- 备份时设备处于原厂系统状态；`boot` 分区当时已被 **Magisk v23.0** 修补过用于获取 Root 权限（详见下文「三个 boot 镜像怎么选」）。
- **未导出 `userdata` 分区**（保护个人数据，也不需要）。

## 二、备份时的设备信息

| 项目 | 内容 |
| --- | --- |
| 机型 | 读书郎 G100A |
| 平台 | 高通 msm8917 / msm8952，eMMC 存储 |
| 原厂内核 | `Linux version 3.18.31-perf (lys@lys) (gcc version 4.9 20150123 (prerelease) (GCC) ) #36 SMP PREEMPT Fri Jan 8 17:30:17 CST 2021` |
| 原厂内核（解压后） | 22,332,416 字节（gzip 压缩后约 9.1~9.3 MB） |
| 分区表 | GPT，共 47 个分区（`gpt_partitions.csv` / `gpt_raw.bin`） |
| 备份工具 | qdl-binary-windows-x64 v2.9.1 + firehose `prog_emmc_firehose_8917_ddr.mbn` |
| 目录总大小 | 约 10.3 GB（其中 `partitions/` 约 5.4 GB） |

## 三、目录结构

```text
edl_dump_20261226/
├── README.md                     ← 本文件
├── partitions/                   ← 48 个分区镜像（按 GPT 分区原样回读，未含 boot / misc / userdata）
│   ├── aboot.img  abootbak.img   （1 MB，两者 SHA-256 相同）
│   ├── sbl1.img  rpm.img  tz.img  devcfg.img  dsp.img  modem.img ...
│   ├── recovery.img              （64 MB，原厂 recovery）
│   ├── splash.img                （11 MB，开机第一屏）
│   ├── system.img                （system 分区第一段，3,459,252,224 B）
│   └── system_part2.img ~ system_part5.img   （system 分区后续 4 段）
├── system_full.img               ← system 分区完整镜像 4,831,838,208 B（前 5 段拼接而成，已校验一致）
├── boot_CURRENT.bin              ← 读出的 boot 分区原样镜像（原厂内核 + Magisk v23.0 修补过的 ramdisk）
├── boot_CURRENT.kernel           ← 从 boot_CURRENT.bin 拆出的内核（22,332,416 B）
├── boot_CURRENT.ramdisk.cpio     ← 从 boot_CURRENT.bin 解压出的 ramdisk cpio（4,694,700 B）
├── boot_ramdisk_list.txt         ← boot_CURRENT ramdisk 内的文件清单（可见 .backup/.magisk、magisk32/64.xz 等）
├── boot_stock_v2.img             ← 纯原厂 boot（无 Magisk）：原厂内核 + 原厂 ramdisk，回滚首选
├── boot_stock_rebuilt.img        ← 重打包原厂 boot（原厂内核重新 gzip 压缩，ramdisk 同上）
├── gpt_raw.bin                   ← 主 GPT 原始数据（4 MB，恢复分区表用）
├── gpt_partitions.csv            ← GPT 解析结果：47 个分区的起止 LBA 与大小
├── misc.bin                      ← misc 分区（1 MB，单独存放，不在 partitions/ 内）
├── recovery_res_keys.txt         ← recovery 的 res 公钥文本
├── extracted/
│   ├── boot_ramdisk_init.bin     ← 从 boot ramdisk 提取的 init（686,216 B）
│   └── recovery_ramdisk_init.bin ← 从 recovery ramdisk 提取的 init（1,222,112 B）
└── qdl_*.log                     ← qdl 全过程日志（读 GPT、读 boot、分段读 system、3 次写回 boot 的记录）
```

## 四、几个关键文件的说明

### 1. 三个 boot 镜像怎么选（重要）

三个镜像的内核解压后都是同一份原厂内核（3.18.31-perf，#36，2021-01-08），区别在 **ramdisk 是否带 Magisk** 和 **内核压缩格式**：

| 文件 | 内容 | 什么时候用 |
| --- | --- | --- |
| `boot_stock_v2.img` | 原厂内核 + **不含 Magisk 的原厂 ramdisk**（1,972,436 B） | **回滚原厂 / 救砖首选**，2026-12-26 22:24 已通过 qdl 写回 boot 分区实测 |
| `boot_stock_rebuilt.img` | 原厂内核（gzip 重新压缩为纯 gzip，解压后无多余数据）+ 原厂 ramdisk（同上，MD5 完全一致） | 备用 / 研究；与 `boot_stock_v2.img` 等价的纯原厂 boot |
| `boot_CURRENT.bin` | 原厂内核 + **Magisk v23.0 修补过的 ramdisk**（含 `.backup/.magisk`、`overlay.d/sbin/magisk32.xz`、`magisk64.xz`、`stub.xz`） | 想恢复「带 Root 的原厂状态」时刷它；**它不算纯原厂 boot** |

> 总结：想要干净的官方状态用 `boot_stock_v2.img`；想要带 Magisk 的出厂原状态用 `boot_CURRENT.bin`。

### 2. system 分区为什么有两套

- 原厂 `system` 分区是一个 4608 MB 的普通分区（不是动态分区）。
- 读取时因单次传输限制分成 5 段：`partitions/system.img` + `system_part2.img` ~ `system_part5.img`。
- `system_full.img`（4,831,838,208 B）就是这 5 段顺序拼接的完整镜像，SHA-256 与逐段拼接计算结果完全一致（`ab28d298…8b17`）。
- **写回/使用时请用 `system_full.img`**；`partitions/system.img` 只是第一段，不完整，不能单独当完整 system 刷。

### 3. 与 lk2nd / 第三方系统的关系

- 本目录的 `boot_stock_v2.img` / `boot_stock_rebuilt.img` 刷回 `boot` 分区后，会**覆盖掉 boot 里的 lk2nd**，设备回到原厂引导（第三方 fastboot 消失是正常现象）。
- 如果只是进了第三方 lk2nd fastboot、想回原厂系统：进 9008 → 用 qdl 把 `boot_stock_v2.img` 写回 `boot`、把 `system_full.img` 写回 `system` 即可（其余分区没动过就不用写）。
- 想保留 lk2nd + 第三方系统：不要写入本目录的 boot / system 镜像，改用 `linos/` 的备份恢复。

## 五、分区清单（GPT 47 个分区）

| 分区 | 起始 LBA | 结束 LBA | 大小 | 已导出文件 |
| --- | ---: | ---: | ---: | --- |
| `modem` | 131072 | 303103 | 84 MB | `partitions/modem.img`（88,080,384 B） |
| `fsc` | 393216 | 393217 | 0 MB | `partitions/fsc.img`（1,024 B） |
| `ssd` | 393218 | 393233 | 0.01 MB | `partitions/ssd.img`（8,192 B） |
| `sbl1` | 393234 | 394257 | 0.5 MB | `partitions/sbl1.img`（524,288 B） |
| `sbl1bak` | 394258 | 395281 | 0.5 MB | `partitions/sbl1bak.img`（524,288 B） |
| `rpm` | 395282 | 396305 | 0.5 MB | `partitions/rpm.img`（524,288 B） |
| `rpmbak` | 396306 | 397329 | 0.5 MB | `partitions/rpmbak.img`（524,288 B） |
| `tz` | 397330 | 401425 | 2 MB | `partitions/tz.img`（2,097,152 B） |
| `tzbak` | 401426 | 405521 | 2 MB | `partitions/tzbak.img`（2,097,152 B） |
| `devcfg` | 405522 | 406033 | 0.25 MB | `partitions/devcfg.img`（262,144 B） |
| `devcfgbak` | 406034 | 406545 | 0.25 MB | `partitions/devcfgbak.img`（262,144 B） |
| `dsp` | 406546 | 439313 | 16 MB | `partitions/dsp.img`（16,777,216 B） |
| `modemst1` | 439314 | 442385 | 1.5 MB | `partitions/modemst1.img`（1,572,864 B） |
| `modemst2` | 442386 | 445457 | 1.5 MB | `partitions/modemst2.img`（1,572,864 B） |
| `DDR` | 524288 | 524351 | 0.03 MB | `partitions/DDR.img`（32,768 B） |
| `fsg` | 524352 | 527423 | 1.5 MB | `partitions/fsg.img`（1,572,864 B） |
| `sec` | 527424 | 527455 | 0.02 MB | `partitions/sec.img`（16,384 B） |
| `splash` | 655360 | 677887 | 11 MB | `partitions/splash.img`（11,534,336 B） |
| `aboot` | 786432 | 788479 | 1 MB | `partitions/aboot.img`（1,048,576 B） |
| `abootbak` | 788480 | 790527 | 1 MB | `partitions/abootbak.img`（1,048,576 B） |
| `boot` | 790528 | 921599 | 64 MB | `boot_CURRENT.bin` / `boot_stock_v2.img` / `boot_stock_rebuilt.img`（单独存放，每个 67,108,864 B） |
| `recovery` | 921600 | 1052671 | 64 MB | `partitions/recovery.img`（67,108,864 B） |
| `devinfo` | 1052672 | 1054719 | 1 MB | `partitions/devinfo.img`（1,048,576 B） |
| `system` | 1054720 | 10491903 | 4608 MB | `partitions/system.img`（第一段 3,459,252,224 B）+ `system_part2~5.img`，完整见 `system_full.img`（4,831,838,208 B） |
| `cache` | 10616832 | 11141119 | 256 MB | `partitions/cache.img`（268,435,456 B） |
| `persist` | 11141120 | 11206655 | 32 MB | `partitions/persist.img`（33,554,432 B） |
| `misc` | 11206656 | 11208703 | 1 MB | `misc.bin`（单独存放，1,048,576 B） |
| `keystore` | 11208704 | 11209727 | 0.5 MB | `partitions/keystore.img`（524,288 B） |
| `config` | 11209728 | 11209791 | 0.03 MB | `partitions/config.img`（32,768 B） |
| `oem` | 11209792 | 11734079 | 256 MB | `partitions/oem.img`（268,435,456 B） |
| `limits` | 11796480 | 11796543 | 0.03 MB | `partitions/limits.img`（32,768 B） |
| `mota` | 11927552 | 11928575 | 0.5 MB | `partitions/mota.img`（524,288 B） |
| `dip` | 11928576 | 11930623 | 1 MB | `partitions/dip.img`（1,048,576 B） |
| `mdtp` | 11930624 | 11996159 | 32 MB | `partitions/mdtp.img`（33,554,432 B） |
| `syscfg` | 11996160 | 11997183 | 0.5 MB | `partitions/syscfg.img`（524,288 B） |
| `mcfg` | 11997184 | 12005375 | 4 MB | `partitions/mcfg.img`（4,194,304 B） |
| `cmnlib` | 12058624 | 12059135 | 0.25 MB | `partitions/cmnlib.img`（262,144 B） |
| `cmnlibbak` | 12059136 | 12059647 | 0.25 MB | `partitions/cmnlibbak.img`（262,144 B） |
| `cmnlib64` | 12059648 | 12060159 | 0.25 MB | `partitions/cmnlib64.img`（262,144 B） |
| `cmnlib64bak` | 12060160 | 12060671 | 0.25 MB | `partitions/cmnlib64bak.img`（262,144 B） |
| `keymaster` | 12060672 | 12061183 | 0.25 MB | `partitions/keymaster.img`（262,144 B） |
| `keymasterbak` | 12061184 | 12061695 | 0.25 MB | `partitions/keymasterbak.img`（262,144 B） |
| `apdp` | 12189696 | 12190207 | 0.25 MB | `partitions/apdp.img`（262,144 B） |
| `msadp` | 12190208 | 12190719 | 0.25 MB | `partitions/msadp.img`（262,144 B） |
| `dpo` | 12190720 | 12190735 | 0.01 MB | `partitions/dpo.img`（8,192 B） |
| `logdump` | 12190736 | 12321807 | 64 MB | `partitions/logdump.img`（67,108,864 B） |
| `userdata` | 12321808 | 120831966 | 52983.48 MB | ❌ 未导出（保护隐私） |

> 说明：`partitions/` 里共 48 个文件 = 44 个 GPT 分区镜像（47 个 GPT 分区去掉 `boot` / `misc` / `userdata`，其中 `system` 分成了 5 段）+ `system_part2~5.img` 4 个后续分段。`boot` 对应顶层 3 个 boot 镜像，`misc` 对应顶层 `misc.bin`。

## 六、校验值（SHA-256）

| 文件 | 字节数 | SHA-256 |
| --- | ---: | --- |
| `partitions/aboot.img` | 1,048,576 | `69473aeb7ebdf798a640864dbcec1247b0b3b7e35bff788a982b8d55bb24b41e` |
| `partitions/abootbak.img` | 1,048,576 | `69473aeb7ebdf798a640864dbcec1247b0b3b7e35bff788a982b8d55bb24b41e`（与 aboot 相同） |
| `boot_CURRENT.bin` | 67,108,864 | `ce52c71e8774d0ddd67e15d127baa1c034858092b822f61a3ff8732ac9f747b5` |
| `boot_stock_rebuilt.img` | 67,108,864 | `9592f257e01d0dee8aedbcba9b9f7cf08b5d51f0e2c99cf43d7a6c5ab9041937` |
| `boot_stock_v2.img` | 67,108,864 | `4dab740cc907f701938a05eddb8610dca3b9a0f052006fc56ce8803f4841bdf1` |
| `system_full.img` | 4,831,838,208 | `ab28d2989fb5cc42cd88bc21b2782403ac3dd9db80af0c2f1811a78dd2888b17` |
| `gpt_raw.bin` | 4,194,304 | `abc5f315a6a3b6bb8eefc47fd10b8338d6e55e72cd177b0b56fbf0eb43f21dbc` |
| `partitions/recovery.img` | 67,108,864 | `d949fca4c21d1c0d95965494a4e77b684a772c679f812545c4afdb1cffcb5d8c` |
| `partitions/modem.img` | 88,080,384 | `54799df58a9072dcdc7637b472921210ba4c2e8d1fcb2305841ffb649f942366` |
| `partitions/oem.img` | 268,435,456 | `a6d72ac7690f53be6ae46ba88506bd97302a093f7108472bd9efc3cefda06484` |
| `partitions/persist.img` | 33,554,432 | `06f1123ebc3c022b80888a98203d1ec88e42ad5f50106701d54cf101682c2592` |

复核方法（Windows）：

```powershell
Get-FileHash -Algorithm SHA256 .\boot_stock_v2.img
# 或
certutil -hashfile boot_stock_v2.img SHA256
```

## 七、怎么用这份备份恢复

> 工具：`4_9008底层工具` 里的 firehose（`prog_emmc_firehose_8917_ddr.mbn`）与 `qdl.exe`；Windows 也可用 QFIL / 分区管理器。驱动：`2_驱动` 里的高通 9008 驱动。

### 情况 A：只回滚 boot（平板还能用第三方 fastboot，或只是引导被改）

1. 让平板进入 9008（参考主 README：`adb reboot edl` / `fastboot oem edl` / 按键 / 短接）。
2. 用 qdl 写回 boot：

```bash
qdl prog_emmc_firehose_8917_ddr.mbn "boot:boot_stock_v2.img"
```

   QFIL 用户：分区管理器里选中 `boot` → Load Image → 选 `boot_stock_v2.img` → 写入。

3. 写完断电重插，开机即为原厂引导。

### 情况 B：整机回滚原厂系统（9008 + qdl）

> 本备份只有原厂系统分区，没有 userdata；如设备当前是第三方系统，切回原厂时 data 加密格式可能不兼容，通常需要在 recovery 里清一次 data / 恢复出厂。

1. 设备进 9008，短接/按键方式按主 README。
2. 先确认 firehose 能正常带出分区表（qdl 日志里能看到 GPT 分区名）。
3. 按需写回（按分区表顺序）：

```bash
qdl prog_emmc_firehose_8917_ddr.mbn "system:system_full.img" "boot:boot_stock_v2.img" "recovery:partitions/recovery.img"
```

   需要恢复其他分区时，按 `partitions/<分区名>.img` 同样追加 `"分区名:文件路径"` 即可，例如：

```bash
qdl prog_emmc_firehose_8917_ddr.mbn "aboot:partitions/aboot.img" "modem:partitions/modem.img" "oem:partitions/oem.img"
```

4. 若分区表损坏：先写回 `gpt_raw.bin`，再按新 GPT 逐分区写回。

### ⚠️ 不要做的事

- **不要随意写 `aboot`、`sbl1`、`tz`、`rpm`、`devcfg`、`cmnlib*` 等底层引导分区**；除非你确认要恢复它们，并且 firehose 与镜像来源都正确。写错会变砖。
- 不要拿别的机型的镜像混刷。
- 不要用 `partitions/system.img` 当完整系统刷（它只是第一段），完整的是 `system_full.img`。
- 刷写中途不要拔线、不要断电，写 system 时等 qdl 提示成功再动。

## 八、qdl 日志（qdl_*.log）说明

| 日志 | 内容 |
| --- | --- |
| `qdl_gpt.log` | 读 GPT 与分区表 |
| `qdl_boot.log` / `qdl_dump_small.log` | 读 `boot_CURRENT.bin`、`misc.bin` 等小分区 |
| `qdl_system*.log` | 分 5 段读 system 分区（过程中有重试记录） |
| `qdl_write_boot.log` / `qdl_write_boot2.log` | 写回 `boot_stock_rebuilt.img` 的记录 |
| `qdl_write_boot3.log` | 写回 `boot_stock_v2.img` 的记录（22:24 完成，写回后设备为无 Magisk 的原厂 boot） |

> 日志中旧路径中文显示为乱码是控制台编码（GBK/UTF-8）问题，不影响记录内容。

## 九、版权与免责声明

- 本目录内所有原厂固件、分区镜像及备份的版权均归**读书郎（Readboy）及原权利人**所有，仅用于设备维修、恢复与个人研究，**禁止商用**。
- 刷机有风险，操作前请确认已完整备份并理解每一步；因误操作造成的后果由操作者自行承担。

---

*返回：[上一级：备份总说明](../README.md)　｜　[仓库主 README](../../README.md)*