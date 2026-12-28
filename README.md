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
  - **为什么**：原厂系统能正常开机，说明屏幕、触控、USB、存储等硬件本身没坏，出问题只可能是刷机造成的；同时能进系统就能用最简单的命令进 9008，不用拆机短接。
- 如果你觉得在平板上操作太麻烦，可以直接输入命令让设备重启到 EDL（需要 ADB，可以用**搞机工具箱**，里面已有相对完整的支持）：

  ```bash
  adb reboot edl
  ```

  - **为什么**：`adb reboot edl` 是让 Android 系统自己请求重启进入底层下载模式，省去了按键组合或短接测试点，成功率最高。
- 如果你的平板处于卡 Logo、无法进入正常系统的情况，可以尝试直接通过按键（组合键）进入 9008 模式。**读书郎进入 9008 时屏幕会关闭，这是正常现象。**
  - **为什么（按键进 9008）**：9008 不初始化屏幕，黑屏只代表没进入安卓，不代表没进 9008；以电脑设备管理器 / `lsusb` 出现 9008 端口为准。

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

**为什么每样都缺一不可：** 原厂 firehose 是 9008 模式下唯一能指挥 eMMC 读写的程序；lk2nd 负责提供第三方 fastboot 并链式引导第三方内核；adb / fastboot 是电脑与设备之间的操作入口；qdl / QFIL 是 9008 的通信工具；高通 9008 驱动是电脑识别设备的前提；`boot`、`aboot` 备份则是所有不可逆操作的回滚保底。

---

## 五、刷机流程

> 核心思路：**先进入 9008 → 备份原厂分区 → 临时测试 lk2nd → 固化 lk2nd 获得第三方 fastboot → 解锁 BL 并刷入 LineageOS 18.1**。

### 先弄明白：为什么每一步要这么做？

#### ① 为什么必须先刷第三方 Fastboot（lk2nd）？

- 原厂引导链（`aboot` + 原厂 `boot`）有 BL 锁和镜像签名校验，原厂 fastboot 不允许刷入非原厂签名的 `system`、`vendor` 等分区，也无法引导第三方内核。
- `lk2nd` 是高通 msm8916 / msm8952 平台的开源第三方二级引导。它替换 `boot` 分区里的引导：一方面初始化这块板子的屏幕、按键、PMIC、USB，提供**完整的第三方 fastboot**（`fastboot flash` / `fastboot format` / `fastboot continue` 都能用）；另一方面负责**链式引导** LineageOS 18.1 的内核。
- 可以把它理解成「先换一把能开所有门的钥匙，再拿这把钥匙去装系统」。没有它，后面的 `fastboot flash system` / `fastboot flash vendor` 根本无从谈起。

#### ② 为什么步骤顺序不能乱？

| 步骤 | 为什么必须放在这个位置 |
| --- | --- |
| 1. 准备 | 电量、驱动、后置 USB 2.0 口是 9008 稳定识别的前提；firehose 与镜像版本不对，后面全白费 |
| 2. 进入 EDL（9008） | 只有 9008 绕过了原厂引导和签名校验，能对 eMMC 任意读写；Android / fastboot 都进不去时它仍可用 |
| 3. 备份 `boot`、`aboot` | 唯一的后悔药：后面每一步都是不可逆写入，翻车后只能靠 9008 写回这两个备份 |
| 4. 临时测试 lk2nd | 不写闪存先验证这块板子的屏幕、PMIC、按键、fastboot 是否适配，失败断电即可，零风险 |
| 5. 固化 lk2nd 到 `boot` | 让原厂 `aboot` 每次开机都先加载 lk2nd，第三方 fastboot 才能长期可用 |
| 6. 解锁 BL + 刷 `system`、`vendor` | BL 解锁后才允许刷第三方镜像；只刷系统主体，`boot` 留给 lk2nd，`userdata` 留给系统首次启动初始化 |
| 7. `fastboot continue` 与排错 | fastboot 只是 lk2nd 的菜单，`continue` 才会真正引导内核；卡 Logo 时抓日志定位问题，最坏情况回 9008 写回原厂 `boot` |

#### ③ 为什么不直接用 9008 模式刷完整系统？

直接用 9008 刷整套系统（firehose + qdl / QFIL 直接把 `system`、`boot` 等镜像写进 eMMC，全程不依赖 fastboot）**这条方案确实存在**，但本仓库**不推荐**，原因有三点：

1. **网上没有针对 G100A 的 9008 刷机包**：9008 批量刷写需要与分区表严格匹配的 rawprogram / patch XML 脚本和一整套镜像。G100A 没有现成可用的 9008 包，只能自己按 GPT 手写分区描述，分区号、偏移、大小错一个就可能写错位置。本仓库只归档了按分区读出的备份镜像，它们不是 QFIL 可直接使用的 9008 全量包。
2. **风险大得多**：9008 是底层直写 eMMC，权限最大、也最没有保护。写错 `aboot`、GPT，轻则丢 `modem` / `persist` 里的基带与传感器校准，重则彻底黑砖；而 fastboot 是按分区名刷写，出错影响面小、可以随时重刷。
3. **调试成本高**：走 9008 每改一个文件都要重新进一次 9008（短接 / 按键），刷完才能开机看结果；lk2nd fastboot 可以反复 `fastboot flash`、`fastboot continue`，出问题也能直接回到 fastboot。

所以本仓库把 9008 用在**备份原厂分区、临时验证 lk2nd、翻车后写回原厂 `boot` / `aboot`** 这三件事上，日常装系统交给第三方 fastboot。除非你手里有完整且校验过的 9008 全量刷机包，否则不要用 9008 去写整机。

### 1. 准备

- **文件**：G100A 原厂 firehose（优先）、适配 msm8952 的 `lk2nd.img`、LineageOS 18.1 镜像
- **环境**：电脑后置 USB 2.0 接口、高通 9008 驱动；Windows 使用 QFIL，Linux 使用 qdl / edl
- **检查**：电量充足；提前确认 EDL 短接点位置；准备好备份存放目录

**为什么：** 后置 USB 2.0 口兼容性最好，能避免 USB 3.0 口在 9008 / fastboot 下识别不稳或掉线；电量充足是为了防止刷写中途断电变砖；firehose 决定 9008 能不能正常读写 eMMC，原厂 firehose 匹配度最高；提前找好短接点，变黑砖时不用临时翻资料。

### 2. 进入 EDL（9008）

- **优先方案**：
  - 可进 fastboot → `fastboot oem edl`
  - 可进系统 → `adb reboot edl`
- **黑砖方案**：关机，短接 EDL 测试点后再插入 USB，识别到 9008 设备后松开短接
- **确认**：设备管理器 / `lsusb` 识别为 9008 设备，**屏幕黑屏是正常现象**

**为什么：** EDL 是高通芯片内部的底层下载模式，此时 Android 和原厂引导都还没启动，BL 锁与签名校验都不起作用，所以它是唯一能读写任意分区的入口。9008 模式不初始化显示，屏幕黑着是正常现象，以电脑识别到的 9008 端口为准。

### 3. 备份（非常关键）

- 加载 firehose，打开分区表，确认 `boot`、`aboot` 分区存在
- 只读回读这两个分区镜像并保存，作为回滚保底；**不要随便读 userdata**
- 校验：备份完成后对比大小，防止读取出错

**为什么：** 接下来要覆盖 `boot`（写入 lk2nd）甚至解锁 BL，都是不可逆操作；`boot` 不对会直接开不了机，`aboot` 位于引导链最前端、损坏会彻底黑砖。只读回这两个分区体积小、耗时短，却能保证后面任何一步翻车都能从 9008 写回原状。不读 `userdata` 是因为那里是个人数据，而且新系统首次启动本来就要重新初始化并加密 `userdata`。

### 4. 临时测试 lk2nd（不写入闪存）

- 在 EDL 下把 `lk2nd.img` 加载到内存中运行，**不刷分区**
- **成功标准**：电脑能识别 fastboot，按键正常；导出 lk 日志，查看面板（panel）、PMIC 有没有致命报错
- **失败处理**：直接断电即可，不会破坏原有分区；排查方向为镜像适配、firehose、安全启动拦截

**为什么：** lk2nd 是社区适配 msm8952 的镜像，但每块板子的屏幕面板、PMIC、按键 GPIO 可能有差异，等写进闪存才发现不适配就晚了。先在内存里运行，等于「不改闪存做一次真机验证」：成功说明这版 lk2nd 适配你的机器；失败直接断电，原分区一个字节都没动。

### 5. 固化 lk2nd 到 boot

- G100A 一般没有独立的 lk2nd 分区，目标分区是 `boot`
- **QFIL**：分区管理器中选中 `boot` → Load Image 写入
- **命令行**：

```bash
qdl firehose.mbn "boot:lk2nd.img"
```

- 写完后可选回读 `boot` 比对哈希；断电重插，开机按音量下进入 lk2nd fastboot

**为什么：** 内存里运行只是临时验证，断电就消失；只有写进 `boot`，每次开机原厂 `aboot` 才会加载 lk2nd，第三方 fastboot 才能长期使用。G100A 没有独立的 lk2nd 分区，所以只能占用 `boot`。回读比对哈希是为了确认写入完整，避免写了一半导致开机异常；开机按音量下是为了让 lk2nd 停在 fastboot 菜单，而不是继续往下引导。

### 6. 解锁 BL 并刷入 LineageOS 18.1

在确认第三方修改版二级菜单（lk2nd fastboot）已经成功刷入之后，即可开始准备刷取新系统。首先需要解锁 BL：

**为什么先解锁 BL：** 原厂 BL 默认处于锁定状态，会拒绝非原厂签名的镜像；解锁后 fastboot 才会接受第三方 `system`、`vendor`。解锁 BL 通常会清空数据，所以必须放在做完备份之后、装系统之前。具体解锁命令以 lk2nd fastboot 的提示 / 菜单为准（如 `fastboot flashing unlock`）。

1. 下载适配你这台读书郎 G100A 的 LineageOS 18.1，拿到 `system.img`、`vendor.img`，放到电脑 adb / fastboot 工具所在的同一个文件夹里
   - **为什么**：系统镜像必须对应 G100A（msm8952）的内核与设备树；刷别家设备的镜像会卡 Logo 甚至黑屏。和工具放同一目录，是为了后面命令能直接按文件名找到镜像。
2. 在电脑上打开命令提示符（Windows），`cd` 进入到放工具和镜像的文件夹；平板插到电脑后置 USB 2.0 接口，确认 `fastboot devices` 能识别到设备
   - **为什么**：`cd` 进文件夹才能用相对路径调用当前目录的 `fastboot` 和镜像；`fastboot devices` 有回显才说明 lk2nd fastboot、驱动、数据线三者都正常，后面刷写才不会刷到空气里。
3. 清理分区（只清这两个）：

   ```bash
   fastboot format oem
   fastboot format cache
   ```

   `userdata` 不要手动格式化，留给系统自己处理加密
   - **为什么**：`oem` 分区用来承载 `metadata`（ext4），里面若残留原厂旧元数据，新系统 `init` 挂载失败会导致 Zygote 起不来；`cache` 里的旧缓存同样要清掉。`userdata` 留空则是因为 Android 11 首次开机会自己完成文件级加密（FBE）初始化，手动硬格式化反而可能破坏这套流程。
4. 刷入系统镜像（每一条都跑完、提示成功，再打下一条）：

   ```bash
   fastboot flash system system.img
   fastboot flash vendor vendor.img
   ```

   - **为什么**：`system` 是 Android 框架与应用主体，`vendor` 装着这块板子的硬件抽象层（HAL）和固件配置，两者缺一不可；逐条确认成功再打下一条，是为了避免多条写入同时排队，出错时也能立刻知道卡在哪一条。
5. 启动平板：

   ```bash
   fastboot continue
   ```

   平板会开始开机
   - **为什么**：此刻设备停在 lk2nd 的 fastboot 菜单里，并没有系统在跑；`continue` 就是让 lk2nd 去链式引导刚刷好的内核和系统。
6. 等待进入系统：
   - **正常情况**：走完开机动画，弹出 LineageOS 的初始化引导页面，即刷入成功
   - **卡在 Logo**：说明启动出了问题，需要抓启动日志排查
   - **为什么**：首次开机要做应用 dexopt 和 `userdata` 加密初始化，本来就会比平时慢，要给它几分钟；如果长时间卡在 Logo，通常是内核 / 设备树不对或分区挂载失败，不是「再等等就好」，要接 `adb logcat` / `dmesg` 定位。

**重要提醒：**

- **不要刷 `boot.img`**，刷了就会把 lk2nd 覆盖掉
  - **为什么**：`boot` 分区现在住着 lk2nd——它是第三方 fastboot 和链式引导的入口。刷入不含 lk2nd 的普通 `boot.img`（原厂 boot 或普通第三方 boot），下次开机就回到原厂引导，第三方 fastboot 直接失效。**例外**：本仓库 `backups/linos/boot.img` 已经把 lk2nd 与 LineageOS 内核合在一起，恢复那套备份时刷它是正确的。
- 镜像一定要是适配这个平板的，拿别的设备的镜像刷会直接开不了机
  - **为什么**：内核、设备树（DTB）、`vendor` 里的 HAL 都是按板子定制的，换了设备就可能屏幕不亮、触控失效、存储挂载不上。
- 全程不要拔数据线，等命令跑完再操作
  - **为什么**：`fastboot flash` 正在往 eMMC 写数据，中途断连会留下写了一半的分区，轻则开不了机，重则要回 9008 救砖。

### 7. lk2nd fastboot 下部署 ROM 与排错要点

1. **分区**：`oem`（metadata）建 ext4；`cache` 建 ext4 / f2fs；`userdata` 交给 ROM 首次启动时自己完成加密初始化（不要手动硬格式化）
   - **为什么**：Android 11 的 `init` 和 Zygote 启动前必须能挂上格式正确的 `metadata`，否则直接卡在 Logo；`userdata` 的加密密钥与文件系统由系统首次开机生成，手动格式化会把流程打乱。
2. 刷入 LineageOS 18.1 对应的 `system`、`vendor` 等镜像，注意 lk2nd 链式引导内核的规则
   - **为什么**：lk2nd 只负责「把内核拉起来」，内核之后要能找到匹配的 `system` / `vendor`；镜像版本与内核不匹配，就会出现挂载失败、Zygote 反复崩溃。
3. `fastboot continue` 启动，抓取启动日志，排查分区挂载、Zygote 卡住等问题
   - **为什么**：卡 Logo 只说明「没走到桌面」，具体是内核没起来、分区没挂上还是 Zygote 崩了，只有日志能区分；盲目重刷只会浪费时间。
4. **异常回退**：回到 9008，刷回之前备份的原厂 `boot`
   - **为什么**：写回原厂 `boot` 等于撤掉 lk2nd、恢复原厂引导链。9008 不依赖任何可启动的分区，即使平板已经开不了机也能操作，所以它是最后的兜底。

---

## 六、常见问题与排错

### 刷完可能遇到的小问题（以及为什么会这样）

- **内核 / 设备树不对**：卡在 Logo、黑屏
  - 内核是系统的地基，设备树（DTB）告诉内核屏幕、存储、按键、引脚怎么接；这两样不对，内核连系统都拉不起来。
- **`/metadata` 格式不对**：init 挂载失败，Zygote 起不来
  - Android 11 的 `init` 在启动最早期就要挂载 `metadata`，挂不上就轮不到 Zygote 启动。
- **加密机制不匹配**：data 初始化失败
  - `userdata` 里残留旧系统的加密状态或密钥，与新系统对不上，`/data` 挂载失败就会开机循环。
- **缺少固件**：WiFi、触控等直接失效，虽然能进系统但功能坏了
  - `vendor` 里的 HAL 还要配合 `modem`、`persist` 等分区里的固件与校准数据；缺了它们，硬件驱动加载不了。

### 个人踩坑：进不去系统 / 黑屏不一定真挂了

以下是我本人在刷取过程中遇到的系统进不去的问题，修复过程非常曲折，只能提醒你：

- **有的时候黑屏不一定是系统挂了**：建议打开手机手电筒照一下屏幕，从各种角度观察有没有画面（极暗的图像）。这种情况一般可以在系统内调整（亮度等）来解决
  - **为什么要照手电筒**：背光不亮不等于画面没输出，液晶面板可能仍在显示极暗的图像；能看到画面就能确认「系统其实已经启动，只是背光 / 亮度有问题」，排查方向立刻从重刷系统转到显示驱动。
- 如果刷写进系统后**完全看不清，但已经显示了 Android ADB 设备**，优先考虑修改 `boot` 获取调试权限，再进行显示相关的调整
  - **为什么要先拿调试权限**：能识别到 Android ADB 设备，说明内核、`/system` 和框架已经跑起来了，问题出在显示；只有拿到调试权限，才能进系统查看背光 / 亮度节点并把它调回来，不用反复重刷。

### 背光问题的真正根因（不是 WLED）

排查后确认，真正的根因不是 WLED，而是**两处 DTB 缺陷叠加**：

1. **4.19 DTB 的 VADC `case_therm` pinctrl 占用了 MPP4**：把 BootLoader 已经配置好的 MPP4 digital / LPG 背光路由改成了 analog / sink；同时 4.19 的 MPP 驱动不支持原厂的 `src-sel=5` 源选择，导致 LPG PWM 到不了背光
2. **缺少背光使能脚定义**：原厂 G100A 的 DSI 控制器有 `qcom,platform-enable-gpio = <&tlmm 131 0>`，当前的 DTB 没有这一项，4.19 驱动从未拉高这个背光使能脚

**为什么这两处叠加会黑屏：** 前者在 4.19 内核启动时把原本配好的背光输出通路改成了模拟输入（PWM 信号到不了背光），后者让背光使能脚从头到尾没被拉高——一条通路被改错、一个开关没打开，背光就完全不亮，但系统本身其实已经正常运行。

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