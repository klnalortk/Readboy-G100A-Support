# 读书郎 G100A 支持

> 为读书郎 G100A（高通 msm8952 平台）提供第三方系统移植支持、Root 方案与刷机教程，并归档一些网上没有的原厂系统克隆镜像及本人调整过的系统。

**⚠️ 禁止商用！本仓库仅供个人学习、研究、维修自用设备使用，严禁任何形式的商业使用。**

---

## 一、项目简介

本仓库的主要目的：

- 为读书郎 G100A 刷入第三方系统（LineageOS 18.1 / Android 11）提供可复现的刷机方案
- 为读书郎 G100A 刷取 Root 权限提供支持
- 归档并释放读书郎 G100A 的原厂固件、原厂系统克隆（如原厂 `boot`、`aboot`、`system` 等分区备份）
- 归档本人刷机后调整过、可正常使用的系统镜像

**关于本仓库的几点说明：**

- 本仓库**没有源代码**，刷机方案也**不是我们的独创**，所有技术均来自开源社区（lk2nd、LineageOS、edl / qdl 等）与前辈们的经验
- 因此本仓库**只提供刷取方案**，以及放一些网上没有的读书郎 G100A 原厂系统克隆
- 固件与镜像文件体积较大，后续将通过 **Releases** 发布，仓库内以文档和刷机方案为主

---

## 二、禁止商用声明与免责声明

1. **禁止商用**：未经许可，严禁将本仓库内的任何教程、备份镜像、固件、工具打包用于任何商业用途，包括但不限于：倒卖固件、提供付费刷机服务、引流收费、打包进商业产品等。
2. **版权归属**：本仓库中出现的读书郎 G100A 原厂固件、系统镜像及相关备份，其版权归读书郎（Readboy）及原权利人所有，本仓库仅作设备维修、恢复与个人研究的备份收录之用，不主张任何权利；lk2nd、LineageOS、ADB/Fastboot、QFIL/qdl、Magisk 等第三方组件版权归各自作者所有。
3. **风险自担**：刷机有风险，可能导致数据丢失、设备变砖、失去保修。请在操作前完整备份 `boot`、`aboot` 等关键分区。根据本仓库内容操作所造成的一切后果由操作者自行承担。
4. **合法使用**：请确保你刷机的设备为自己所有，仅用于个人学习研究，不得用于任何违法用途。

---

## 三、前置条件

- 首先，请确保你的原厂系统是正常的（这一阶段通常不需要 USB 调试）。
- 如果你觉得在平板上操作太麻烦，可以直接输入命令让设备重启到 EDL（需要 ADB，可以用**搞机工具箱**，里面已有相对完整的支持）：

```bash
adb reboot edl
```

- 如果你的平板处于卡 Logo、无法进入正常系统的情况，可以尝试直接通过按键（组合键）进入 9008 模式。**读书郎进入 9008 时屏幕会关闭，这是正常现象。**

---

## 四、工具与文件清单

| 序号 | 文件 / 工具 | 说明 |
| --- | --- | --- |
| 1 | 适配 G100A（msm8952）的 LineageOS 18.1 刷写文件 | 镜像集 / 卡刷包 + 配套内核、设备树 |
| 2 | 适配 msm8952 的 `lk2nd.img` | 第三方二级引导（提供第三方 fastboot） |
| 3 | 原厂 firehose（`prog_emmc_firehose`） | 9008 底层烧录引导，优先使用原厂 |
| 4 | 备份文件 | 原厂 `boot`、`aboot` 备份（回滚保底） |
| 5 | 刷机工具 | adb、fastboot、qdl / QFIL |
| 6 | 驱动 | 高通 9008 驱动 |

---

## 五、刷机流程

> 核心思路：**先进入 9008 → 备份原厂分区 → 临时测试 lk2nd → 固化 lk2nd 获得第三方 fastboot → 解锁 BL 并刷入 LineageOS 18.1**。

### 1. 准备

- **文件**：G100A 原厂 firehose（优先）、适配 msm8952 的 `lk2nd.img`、LineageOS 18.1 镜像
- **环境**：电脑后置 USB 2.0 接口、高通 9008 驱动；Windows 使用 QFIL，Linux 使用 qdl / edl
- **检查**：电量充足；提前确认 EDL 短接点位置；准备好备份存放目录

### 2. 进入 EDL（9008）

- **优先方案**：
  - 可进 fastboot → `fastboot oem edl`
  - 可进系统 → `adb reboot edl`
- **黑砖方案**：关机，短接 EDL 测试点后再插入 USB，识别到 9008 设备后松开短接
- **确认**：设备管理器 / `lsusb` 识别为 9008 设备，**屏幕黑屏是正常现象**

### 3. 备份（非常关键）

- 加载 firehose，打开分区表，确认 `boot`、`aboot` 分区存在
- 只读回读这两个分区镜像并保存，作为回滚保底；**不要随便读 userdata**
- 校验：备份完成后对比大小，防止读取出错

### 4. 临时测试 lk2nd（不写入闪存）

- 在 EDL 下把 `lk2nd.img` 加载到内存中运行，**不刷分区**
- **成功标准**：电脑能识别 fastboot，按键正常；导出 lk 日志，查看面板（panel）、PMIC 有没有致命报错
- **失败处理**：直接断电即可，不会破坏原有分区；排查方向为镜像适配、firehose、安全启动拦截

### 5. 固化 lk2nd 到 boot

- G100A 一般没有独立的 lk2nd 分区，目标分区是 `boot`
- **QFIL**：分区管理器中选中 `boot` → Load Image 写入
- **命令行**：

```bash
qdl firehose.mbn "boot:lk2nd.img"
```

- 写完后可选回读 `boot` 比对哈希；断电重插，开机按音量下进入 lk2nd fastboot

### 6. 解锁 BL 并刷入 LineageOS 18.1

在确认第三方修改版二级菜单（lk2nd fastboot）已经成功刷入之后，即可开始准备刷取新系统。首先需要解锁 BL：

1. 下载适配你这台读书郎 G100A 的 LineageOS 18.1，拿到 `system.img`、`vendor.img`，放到电脑 adb / fastboot 工具所在的同一个文件夹里
2. 在电脑上打开命令提示符（Windows），`cd` 进入到放工具和镜像的文件夹；平板插到电脑后置 USB 2.0 接口，确认 `fastboot devices` 能识别到设备
3. 清理分区（只清这两个）：

   ```bash
   fastboot format oem
   fastboot format cache
   ```

   `userdata` 不要手动格式化，留给系统自己处理加密
4. 刷入系统镜像（每一条都跑完、提示成功，再打下一条）：

   ```bash
   fastboot flash system system.img
   fastboot flash vendor vendor.img
   ```

5. 启动平板：

   ```bash
   fastboot continue
   ```

   平板会开始开机
6. 等待进入系统：
   - **正常情况**：走完开机动画，弹出 LineageOS 的初始化引导页面，即刷入成功
   - **卡在 Logo**：说明启动出了问题，需要抓启动日志排查

**重要提醒：**

- **不要刷 `boot.img`**，刷了就会把 lk2nd 覆盖掉
- 镜像一定要是适配这个平板的，拿别的设备的镜像刷会直接开不了机
- 全程不要拔数据线，等命令跑完再操作

### 7. lk2nd fastboot 下部署 ROM 与排错要点

1. **分区**：`oem`（metadata）建 ext4；`cache` 建 ext4 / f2fs；`userdata` 交给 ROM 首次启动时自己完成加密初始化（不要手动硬格式化）
2. 刷入 LineageOS 18.1 对应的 `system`、`vendor` 等镜像，注意 lk2nd 链式引导内核的规则
3. `fastboot continue` 启动，抓取启动日志，排查分区挂载、Zygote 卡住等问题
4. **异常回退**：回到 9008，刷回之前备份的原厂 `boot`

---

## 六、常见问题与排错

### 刷完可能遇到的小问题

- **内核 / 设备树不对**：卡在 Logo、黑屏
- **`/metadata` 格式不对**：init 挂载失败，Zygote 起不来
- **加密机制不匹配**：data 初始化失败
- **缺少固件**：WiFi、触控等直接失效，虽然能进系统但功能坏了

### 个人踩坑：进不去系统 / 黑屏不一定真挂了

以下是我本人在刷取过程中遇到的系统进不去的问题，修复过程非常曲折，只能提醒你：

- **有的时候黑屏不一定是系统挂了**：建议打开手机手电筒照一下屏幕，从各种角度观察有没有画面（极暗的图像）。这种情况一般可以在系统内调整（亮度等）来解决
- 如果刷写进系统后**完全看不清，但已经显示了 Android ADB 设备**，优先考虑修改 `boot` 获取调试权限，再进行显示相关的调整

### 背光问题的真正根因（不是 WLED）

排查后确认，真正的根因不是 WLED，而是**两处 DTB 缺陷叠加**：

1. **4.19 DTB 的 VADC `case_therm` pinctrl 占用了 MPP4**：把 BootLoader 已经配置好的 MPP4 digital / LPG 背光路由改成了 analog / sink；同时 4.19 的 MPP 驱动不支持原厂的 `src-sel=5` 源选择，导致 LPG PWM 到不了背光
2. **缺少背光使能脚定义**：原厂 G100A 的 DSI 控制器有 `qcom,platform-enable-gpio = <&tlmm 131 0>`，当前的 DTB 没有这一项，4.19 驱动从未拉高这个背光使能脚

可以沿着以上两个方向排查并调整，来解决屏幕亮度 / 背光问题。

---

## 七、备份档案（两份机子备份）

目前已经完成两份完整备份，详细说明、分区清单与 SHA-256 校验值放在 [`backups/`](backups/README.md)：

| 备份 | 目录 | 内容 | 恢复方式 |
| --- | --- | --- | --- |
| ① **原厂系统 EDL 克隆**（2026-12-26） | [`backups/edl_dump_20261226/`](backups/edl_dump_20261226/README.md) | 9008（EDL）+ qdl v2.9.1 + firehose 按 GPT 只读回读：`partitions/` 44 个 GPT 分区镜像 + system 的 4 个分段、`system_full.img`（4.5 GB 完整 system）、`boot_CURRENT.bin`（原厂内核 + Magisk v23.0 补丁 ramdisk）、`boot_stock_v2.img` / `boot_stock_rebuilt.img`（纯原厂 boot，无 Magisk）、`gpt_raw.bin`、`gpt_partitions.csv`、qdl 日志等；**未导出 userdata**，约 10.3 GB | 9008 下用 qdl / QFIL 写回分区 |
| ② **LineageOS 18.1 全系统备份**（2026-12-27） | [`backups/linos/`](backups/linos/README.md) | 从平板直接 `dd` 读出的、刷好并调整后可用的系统：`boot.img`（64 MB，lk2nd + LineageOS 内核与 ramdisk）、`super.img`（4.5 GB，动态分区容器：system / vendor / product / odm / system_ext）、`一键刷回.bat`、`校验值.txt`，另有 `.tar.gz` 压缩包（1.99 GB）；**不含用户数据**，约 6.6 GB | lk2nd fastboot 下 `fastboot flash` 或双击 `一键刷回.bat` |

**我该用哪一份？**

- 想**回到原厂系统 / 救砖 / 去掉 lk2nd** → 用 `backups/edl_dump_20261226/`：9008 下写回 `boot_stock_v2.img`（纯原厂 boot）与 `system_full.img`（完整 system）等分区
- 想**回到刚才那套可用的 LineageOS 18.1** → 用 `backups/linos/`：进 lk2nd fastboot（关机按住音量下插 USB）→ 双击 `一键刷回.bat`，或手动 `fastboot flash boot boot.img` → `fastboot flash system super.img` → `fastboot continue`
- 只想要**带 Root 的原厂状态** → 写回 `boot_CURRENT.bin`（原厂内核 + Magisk v23.0）
- ⚠️ 刷回原厂 boot 会**覆盖 lk2nd**，第三方 fastboot 会消失；要继续用第三方系统，就不要动 `edl_dump_20261226` 里的 boot
- 各目录 README 里有：47 个分区的完整清单、三个 boot 镜像的区别、全部关键镜像的 SHA-256、qdl 恢复命令与注意事项

**仓库目录结构：**

```text
Readboy-G100A-Support（读书郎 G100A 支持）
├── README.md                                ← 本文件（总览 + 刷机教程 + 备份档案）
├── LICENSE                                  ← 禁止商用许可协议
└── backups/                                 ← 两份机子备份的说明（大镜像不进 Git）
    ├── README.md                            ← 备份总说明与对照表
    ├── edl_dump_20261226/                   ← ① 原厂 EDL 克隆备份
    │   ├── README.md                        ← 文件说明 / 分区表 / 校验值 / 恢复方法
    │   ├── gpt_partitions.csv               ← GPT 分区表（47 个分区）
    │   └── recovery_res_keys.txt            ← recovery res 公钥
    └── linos/                               ← ② LineageOS 18.1 全系统备份
        ├── README.md                        ← 文件说明 / 恢复方法 / 注意事项
        ├── 使用说明.txt                      ← 原始使用说明
        ├── 校验值.txt                        ← boot.img / super.img 的 SHA-256
        └── 一键刷回.bat                      ← Windows 一键恢复脚本
```

### Releases 下载（已发布）

完整镜像已压缩并通过 Release [`backup-2026-12-27`](https://github.com/klnalortk/Readboy-G100A-Support/releases/tag/backup-2026-12-27) 发布：

| Release 资产 | 大小 | 对应备份 | 说明 |
| --- | ---: | --- | --- |
| `G100A-stock-EDL-dump-20261226.7z.001` ~ `.004` | 4 卷共 6,237,020,509 B | ① 原厂 EDL 克隆 | **4 个分卷都要下载**，用 7-Zip 右键 `.001` 解压即可（自动识别全部分卷）；解压出 `edl_dump_20261226/`（约 10.3 GB，81 个文件，含 `README.md`） |
| `G100A-LOS18.1-backup-20261227.tar.gz` | 1,990,706,877 B | ② LineageOS 18.1 全系统 | 单文件（内含 `boot.img`、`super.img`、`readme.txt`、`flash-back.bat`、`checksums.txt`），Windows 用 `tar.exe -xzf` 或 7-Zip 解压 |
| `SHA256SUMS.txt` | 585 B | 校验值 | 4 个分卷 + `tar.gz` 的 SHA-256 |
| `G100A-stock-EDL-dump-20261226.7z.filelist.txt` | 8,874 B | 文件清单 | 原厂压缩包内 81 个文件的完整列表（体积 / 时间 / CRC） |

- 分卷大小：每卷 1900 MiB（1,992,294,400 字节），低于 GitHub Release 单文件 2 GiB 上限；请保持文件名 `.001`~`.004` 且放在同一目录，缺一卷都解压不了。
- 校验：下载后先核对 `SHA256SUMS.txt` 或下方「压缩包 SHA-256 速查」；解压后再核对关键镜像（见各备份目录 README）的 SHA-256。
- 手动合并（可选，一般直接用 7-Zip 提取 `.001` 即可）：

```bat
copy /b G100A-stock-EDL-dump-20261226.7z.001+G100A-stock-EDL-dump-20261226.7z.002+G100A-stock-EDL-dump-20261226.7z.003+G100A-stock-EDL-dump-20261226.7z.004 G100A-stock-EDL-dump-20261226.7z
```

> 完整解压与恢复说明见 Release 页面说明与 [`backups/README.md`](backups/README.md)。

### 压缩包 SHA-256 速查

| 文件 | 字节数 | SHA-256 |
| --- | ---: | --- |
| `G100A-stock-EDL-dump-20261226.7z.001` | 1,992,294,400 | `3f2b8d14e5758c54a29de1654133e076d1de09ab8e2b0ce7c5f3c9730512446f` |
| `G100A-stock-EDL-dump-20261226.7z.002` | 1,992,294,400 | `f279b2380c31381447c23d24d494c420c3a682ce2042740a5b7fa5828663234d` |
| `G100A-stock-EDL-dump-20261226.7z.003` | 1,992,294,400 | `2c6d2aa932b32378a00670a645f9f1b98bfe674b79830fdcdc66d9e071b55c8e` |
| `G100A-stock-EDL-dump-20261226.7z.004` | 260,137,309 | `033588dca7c718e890bfc482a25724f655206fad2181d3db27bd11919d790db8` |
| `G100A-LOS18.1-backup-20261227.tar.gz` | 1,990,706,877 | `8fec8227329791eff2d5d3f373552ddfdb20362538e93aa8aef05d3737cc54a0` |

---

## 八、仓库内容与后续计划

- [x] 建立仓库与刷机教程文档
- [x] 整理两份机子备份（原厂 EDL 克隆 + LineageOS 18.1 全系统）的说明文档、分区表与校验值
- [x] 通过 Releases 发布原厂 EDL 克隆备份（`G100A-stock-EDL-dump-20261226.7z.001` ~ `.004`，4 卷分卷）
- [x] 通过 Releases 发布刷机后调整过的系统镜像（`G100A-LOS18.1-backup-20261227.tar.gz`）
- [ ] 后期补充适配 G100A 的 lk2nd 单独发布包与更多排错笔记

> 欢迎通过 Issues 反馈刷机结果、补充排错经验，或提交你的 G100A 原厂分区备份。

---

## 九、参考与致谢

- [lk2nd](https://github.com/msm8916-mainline/lk2nd) — 高通 msm8916 / msm8952 平台的第三方二级引导
- [LineageOS](https://lineageos.org/) — 第三方 Android 系统
- [edl / qdl](https://github.com/bkerler/edl) — 高通 9008 底层刷写工具
- 以及所有在论坛、群聊里分享过 G100A 刷机经验的前辈们

---

**再次声明：本仓库所有内容仅供学习交流与个人设备维修使用，禁止商用！**