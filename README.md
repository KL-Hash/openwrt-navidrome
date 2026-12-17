# Navidrome — OpenWrt/iStoreOS SDK 标准包（x86_64 / aarch64_generic / armv7 / riscv64_generic）

把 Navidrome（自托管音乐服务器，Subsonic/Airsonic 兼容）官方 Linux 二进制封装成可在 OpenWrt SDK
里复现编译的三个 apk 包：核心服务包 + LuCI 面板包 + 中文翻译包。已在 OpenWrt 25.12.6 SDK（musl,
apk-tools v3）分别为 **x86_64**（x86/64）、**aarch64_generic**（armsr/armv8, ARMv8）、
**arm_cortex-a15_neon-vfpv4**（armsr/armv7, ARMv7）与 **riscv64_generic**（starfive/generic, RISC-V）
编译通过；x86_64 已在 iStoreOS 25.12.6 真机装机实测跑通，其余三架构已在 SDK 内完成架构/资产/依赖静态校验，
待真实对应设备上机。

> 官方 Release 只提供 Linux tar.gz / .deb / .rpm 与 Docker 镜像，**没有 OpenWrt .apk/.ipk**；Alpine edge
> 源里的 `navidrome` 是 Alpine 自己的 apk，与 OpenWrt apk 不兼容，不能直接安装。

## 包结构（标准三件套）

| 包 | 内容 | 架构 | 依赖 |
| --- | --- | --- | --- |
| `navidrome` | 官方静态二进制（按架构取对应资产）、procd 服务、UCI 配置、TOML 配置生成脚本、状态探测脚本 | `x86_64` / `aarch64_generic` / `arm_cortex-a15_neon-vfpv4` / `riscv64_generic` | libc |
| `luci-app-navidrome` | LuCI 面板（Legacy Lua CBI：控制器 + 表单 + 状态页），源码文案为英文 msgid | all（noarch） | `navidrome`、`luci-lua-runtime` |
| `luci-i18n-navidrome-zh-cn` | 简体中文翻译目录（`navidrome.zh-cn.lmo`） | all（noarch） | `luci-app-navidrome` |

## 目录结构

```
openwrt-navidrome/
├── navidrome/                            # 核心包
│   ├── Makefile                          # 按 ARCH 条件选 assets/<arch>；静态二进制直装 /usr/bin/navidrome
│   └── files/
│       ├── assets/
│       │   ├── x86_64/navidrome                    # 官方 amd64 静态二进制（构建时由 scripts/prepare-vendor.sh 拉取，不入库）
│       │   ├── aarch64_generic/navidrome           # 官方 arm64 静态二进制（同上，不入库）
│       │   ├── arm_cortex-a15_neon-vfpv4/navidrome  # 官方 armv7 静态二进制（同上，不入库）
│       │   └── riscv64_generic/navidrome           # 官方 riscv64 静态二进制（同上，不入库）
│       ├── etc/config/navidrome          # UCI 默认配置
│       ├── etc/init.d/navidrome          # procd 启动脚本（不触碰防火墙）
│       ├── etc/uci-defaults/40_navidrome # 初始化 UCI section
│       └── usr/libexec/navidrome/
│           ├── generate-config           # UCI → /etc/navidrome/navidrome.toml
│           └── status                    # JSON 状态探测（running/pid/uptime）
├── luci-app-navidrome/                   # 面板包（luci.mk 自动拆分 i18n）
│   ├── Makefile
│   ├── luasrc/
│   │   ├── controller/navidrome.lua      # 菜单 + status/start/stop/restart 节点
│   │   ├── model/cbi/navidrome/main.lua  # CBI 表单
│   │   └── view/cbi/navidrome_status.htm # 状态页（10 秒轮询，WebUI 跳转链接）
│   └── po/zh_Hans/navidrome.po          # 简体中文翻译（38 条）
├── scripts/prepare-vendor.sh              # 按架构从 Navidrome 官方 Release 拉取静态二进制
├── .github/workflows/build.yml            # 云端矩阵编译（x86_64 / aarch64_generic / armv7 / riscv64）并发布 Release
└── README.md
```

成品 `.apk` 不入库：按架构归档在本仓库 **Releases** 页面的附件中（核心包 + 面板包 + 中文翻译包三件套）。

## 配置说明

UCI 配置文件 `/etc/config/navidrome`，section `navidrome 'main'`；服务启动时由
`generate-config` 读取并生成 `/etc/navidrome/navidrome.toml`，init 脚本以
`navidrome -c /etc/navidrome/navidrome.toml --nobanner` 启动。

| UCI 字段 | 默认值 | 对应 TOML 键 | 说明 |
| --- | --- | --- | --- |
| `enabled` | `1` | — | 开机自启（procd 开关） |
| `musicfolder` | `/srv/navidrome/music` | `MusicFolder` | 音乐库目录，指向已挂载磁盘或持久存储，可只读 |
| `datafolder` | `/etc/navidrome/data` | `DataFolder` | SQLite 数据库与应用状态，必须放持久存储，不要放 tmpfs |
| `cachefolder` | `/var/cache/navidrome` | `CacheFolder` | 转码/封面缓存，可清，tmpfs 路径即可 |
| `port` | `4533` | `Port` | WebUI 监听端口 |
| `address` | `0.0.0.0` | `Address` | 绑定地址 |
| `baseurl` | 空 | `BaseURL` | 反代子路径，如 `/music`；留空为根路径 |
| `loglevel` | `info` | `LogLevel` | `error` / `warn` / `info` / `debug` / `trace` |
| `ffmpegpath` | 空 | `FFmpegPath` | ffmpeg 可执行路径；留空则在 PATH 查找 |
| `scan_on_startup` | `1` | `Scanner.ScanOnStartup` | 启动时扫描音乐库 |
| `user` / `group` | `root` / `root` | — | procd 运行身份 |

- 首次访问 WebUI 在页面自行创建管理员账号；用户、播放列表、播放都在 Navidrome 原生 WebUI 管理。
- **转码依赖外部 ffmpeg**：OpenWrt feed 有 `multimedia/ffmpeg` 包，需另行安装；未装时直推原生支持的
  格式不受影响，日志会出现 `Unable to find ffmpeg` 警告。本包未把 ffmpeg 列为硬依赖。
- 包内**不写防火墙规则**：局域网访问走 LAN 默认 ACCEPT 输入策略；如需对 WAN 暴露端口，在 LuCI 防火墙
  页手动配置放行/转发。

## 在 SDK 中重新编译

所需 OpenWrt 25.12.6 SDK：

- x86_64：target `x86/64`，SDK 包 `openwrt-sdk-25.12.6-x86-64_gcc-14.3.0_musl.Linux-x86_64.tar.zst`
- aarch64_generic：target `armsr/armv8`，SDK 包 `openwrt-sdk-25.12.6-armsr-armv8_gcc-14.3.0_musl.Linux-x86_64.tar.zst`
- arm_cortex-a15_neon-vfpv4：target `armsr/armv7`，SDK 包 `openwrt-sdk-25.12.6-armsr-armv7_gcc-14.3.0_musl_eabi.Linux-x86_64.tar.zst`
- riscv64_generic：target `starfive/generic`，SDK 包 `openwrt-sdk-25.12.6-starfive-generic_gcc-14.3.0_musl.Linux-x86_64.tar.zst`

核心包 Makefile 按 `ARCH` 条件选型：`ARCH=aarch64` 取 `assets/aarch64_generic/`，`ARCH=arm` 取
`assets/arm_cortex-a15_neon-vfpv4/`，`ARCH=riscv64` 取 `assets/riscv64_generic/`，其余取
`assets/x86_64/`；`DEPENDS:=@(TARGET_x86_64||TARGET_armsr||TARGET_starfive||TARGET_sifiveu||TARGET_d1)`，
x86 SDK 命中 `TARGET_x86_64`，arm SDK 命中 `TARGET_armsr`，RISC-V SDK 命中 `TARGET_starfive`。

```bash
# 1. 准备厂商二进制（按架构从官方 Release 拉取到 assets/）
bash scripts/prepare-vendor.sh x86_64          # 或 aarch64_generic / arm_cortex-a15_neon-vfpv4 / riscv64_generic

# 2. 解压 SDK，把两个包目录拷进 SDK 的 package/（各 SDK 源码树相同，assets 内按架构自选）
cp -r navidrome luci-app-navidrome <SDK>/package/
cd <SDK>

# 3. 首次使用先拉取 feeds（面板包依赖 luci-base/host 提供的 po2lmo 等主机工具）
./scripts/feeds update -a
./scripts/feeds install luci-base luci-lua-runtime

# 4. 编译（先核心；面板包编译时同时产出面板 apk 和中文翻译 apk）
make package/navidrome/compile -j"$(nproc)" V=s
make package/luci-app-navidrome/compile -j"$(nproc)" V=s

# 5. 产物位置
ls bin/packages/x86_64/base/*navidrome*            # x86 SDK
ls bin/packages/aarch64_generic/base/*navidrome*    # arm64 SDK
ls bin/packages/arm_cortex-a15_neon-vfpv4/base/*navidrome* # armv7 SDK
ls bin/packages/riscv64_generic/base/*navidrome*    # RISC-V SDK
```

面板/翻译包为 noarch，四架构可直接共用。云端复编见 `.github/workflows/build.yml`：推送 `v*` 标签或手动
触发 workflow_dispatch，矩阵自动拉取对应 SDK、准备厂商二进制、编译并把三件套 apk 上传到 Release。

## 安装到路由器（apk 系统，25.12/iStoreOS）

按依赖顺序：核心 → 面板 → 翻译包。自打包未签名，命令行需加 `--allow-untrusted`；
请按路由器架构选择 Releases 附件中对应架构目录下的核心包，面板/翻译包四架构通用。

```sh
apk add --allow-untrusted navidrome-0.65.0-r1.apk
apk add --allow-untrusted luci-app-navidrome-0.65.0-r1.apk
apk add --allow-untrusted luci-i18n-navidrome-zh-cn-*.apk
```

安装后：
- LuCI 面板：`http://<路由器IP>/cgi-bin/luci/admin/services/navidrome`
- Navidrome 原生 WebUI：`http://<路由器IP>:4533/`（注意无 `/gui/` 后缀，根路径即 SPA）
- 面板状态接口返回 `running` / `pid` / `uptime` / `webui_port` JSON。

## 卸载

反向顺序：翻译包 → 面板 → 核心（apk-tools v3 卸载命令为 `apk del`）：

```sh
apk del luci-i18n-navidrome-zh-cn luci-app-navidrome navidrome
```

核心包 `prerm` 只停止/禁用服务，不触碰防火墙；UCI 配置与数据库保留在 `/etc/config/navidrome`、
`/etc/navidrome/data`，如需彻底清除手动删除即可。

## 验证记录

### x86_64 真机（iStoreOS 25.12.6，2026-12-17）

- 环境：iStoreOS 25.12.6，x86_64，overlayfs 持久化；安装前无 navidrome/resilio 残留，`luci-lua-runtime` 已预装。
- 核心包安装 rc=0，post-install 自动 enable + start；进程存活、监听 `*:4533`，`status` 脚本返回
  `{"running":true,...}`；启动 1.32s 内 `Navidrome server is ready!`。
- 面板/翻译包安装 rc=0；控制器加载 OK，菜单节点 `start/stop/restart/status` 全部注册；面板页 HTTP 200，
  带 `Accept-Language: zh-CN` 时标签正确渲染为中文（服务状态、开机启动、WebUI 端口、音乐库、缓存目录、
  日志级别等），无残留英文标签。
- 启停循环：restart/stop/start 均正常，stop 后端口释放、start 后重新监听；无 fatal/panic/缺目录错误。
- 重启持久化：重启后服务自启，端口监听、状态 JSON、WebUI 302→`/app/` 均正常，开机自启链接 `S99/K10` 在。
- 已知预期告警：未装 ffmpeg 时转码不可用（直推正常）；首次运行尚无管理员账号，播放列表暂不导入。
- 磁盘占用：overlay 约 78 MiB（核心二进制解压后约 75 MiB，apk 压缩包约 26 MiB）。

### aarch64_generic（arm SDK 静态校验）

- arm SDK（armsr/armv8）编译核心/面板/翻译三件套 rc=0；核心包 `arch=aarch64_generic`、depends `libc`，
  内嵌 ELF64 AArch64 EXEC、无 NEEDED（静态链接）、BuildID `77602a2aae2cde140b85bcc4a2c0a86e6f3cd459`。
- 面板/翻译包 `arch=noarch`，depends 分别为 `libc navidrome luci-lua-runtime`、`libc luci-app-navidrome`；
  内嵌 `navidrome.zh-cn.lmo`（1848 字节），与 x86 包逐字节一致（md5 `15c74aff8a35ee9250bb6f053b9fba95`）。
- 核心包文件布局与 x86 一致：UCI 配置、init 脚本、uci-defaults、二进制、generate-config、status 齐备。
- **待真机**：当前两台测试机均为 x86_64，arm64 包尚未在真实 ARMv8 路由器上装机运行；静态 Go 二进制在
  musl arm64 上的实际行为需上机确认。

### arm_cortex-a15_neon-vfpv4（armv7 SDK 静态校验）

- armsr/armv7 SDK（musl eabi）编译核心/面板/翻译三件套 rc=0；核心包 `arch=arm_cortex-a15_neon-vfpv4`、
  depends `libc`，内嵌上游官方 armv7 静态二进制。
- 二进制：ELF32 ARM EABI5 EXEC、静态链接（无 NEEDED、无动态解释器），MD5
  `309973c151436d3419aaf056ede720c3`，与上游 `navidrome_0.65.0_linux_armv7.tar.gz` 内二进制逐字节一致。
- 面板/翻译包 `arch=noarch`；核心包文件布局与 x86 一致：UCI 配置、init 脚本、uci-defaults、二进制、
  generate-config、status 齐备。
- **待真机**：armv7 包尚未在真实 ARMv7 路由器上装机运行。

### riscv64_generic（RISC-V SDK 静态校验）

- starfive/generic SDK（musl）编译核心/面板/翻译三件套 rc=0；核心包 `arch=riscv64_generic`、
  depends `libc`，内嵌上游官方 riscv64 静态二进制。
- 二进制：ELF64 RISC-V RVC、double-float ABI EXEC、静态链接（无 NEEDED、无动态解释器），MD5
  `0cbdb28cb29423e6bf0a74f99eb6ef66`，与上游 `navidrome_0.65.0_linux_riscv64.tar.gz` 内二进制逐字节一致。
- 面板/翻译包 `arch=noarch`；核心包文件布局与 x86 一致。
- **待真机**：riscv64 包尚未在真实 RISC-V 设备上装机运行。
- 备注：上游未提供 MIPS（mipsle/mips64le）二进制，MIPS 架构暂不可适配。

## 限制与注意事项

- **已适配架构**：`x86_64`（x86/64，真机验证通过）、`aarch64_generic`（armsr/armv8，SDK 静态校验通过）、
  `arm_cortex-a15_neon-vfpv4`（armsr/armv7，SDK 静态校验通过）、`riscv64_generic`（starfive/generic，
  SDK 静态校验通过）。除 x86_64 外均待真实对应设备上机；真机验证补全前，不建议在生产设备上直接使用。
  MIPS（mipsle/mips64le）上游无官方二进制，暂不可适配。
- 官方四架构二进制均为静态链接（无 NEEDED、无动态解释器），x86 实测可在 musl OpenWrt 25.12.6 上直接运行，
  无需捆绑私有 glibc 运行库（区别于 Resilio 包的 glibc 隔离方案）。
- 面板为 Legacy Lua CBI 实现，依赖 `luci-lua-runtime`；纯 JS/ucode 的 LuCI 环境若无 Lua 运行时，面板无法加载。
- 翻译只覆盖本面板自身文案；LuCI 框架自带界面文案由 `luci-i18n-base-zh-cn` 等官方翻译包提供。
- 音乐库目录默认为空；使用前在面板/UCI 指向实际挂载的音乐目录，或把音乐放入 `/srv/navidrome/music`。
- 本包为本地自封装，Navidrome 采用 GPL-3.0；公开发布或转分发需遵守其许可协议。
