# 上架送审清单 · Lovable Little Artist

本文件覆盖 P0 阶段的合规与配置准备情况。**状态含义：** ✅ 已在代码中完成 · ⬜ 需要你手动操作 · ⚠️ 有决策或风险需确认

---

## 一、工程配置（P0 代码改动，已完成）

| 项 | 状态 | 说明 |
|---|---|---|
| Android 正式包名 | ✅ | `com.lovableartist.littleartist`，已同步 `namespace`、`applicationId`、Kotlin 包声明与目录结构 |
| iOS / macOS Bundle ID | ✅ | 同为 `com.lovableartist.littleartist`（原 `com.example.lovableLittleArtist`） |
| Release 签名配置 | ✅ | 从 `android/key.properties` 读取；文件缺失时回退 debug 签名并打印警告 |
| 签名密钥模板 | ✅ | `android/key.properties.example`，含 keytool 命令 |
| 敏感文件忽略 | ✅ | `.gitignore` 已加入 `key.properties`、`*.jks`、`*.keystore`、`*.p12`、`*.mobileprovision` 等 |
| 存储权限清理 | ✅ | `AndroidManifest.xml` 现为**零权限声明**；`minSdk` 提升至 30 |
| 应用显示名统一 | ✅ | Android / iOS / macOS / Windows / Web 统一为 `Lovable Little Artist` |
| 应用描述 | ✅ | `pubspec.yaml`、`web/manifest.json`、`web/index.html` 已替换掉 "A new Flutter project." |
| 静态分析 | ✅ | `dart analyze lib test` → No issues found |
| 单元与 Widget 测试 | ✅ | `flutter test` → 全部通过（以当前测试输出为准） |
| Debug APK 构建 | ✅ | 构建成功；合并后 manifest 确认 `package=com.lovableartist.littleartist`、`minSdkVersion=30`、`android:label="Lovable Little Artist"` |
| 家长门（parental gate） | ✅ | 已重做为**运行时随机两位数进位加法 + 纯数字键盘**，无候选答案；答错即换题，连续 3 次错误触发 30 秒冷却。详见下方"家长门设计说明" |

### ⚠️ 需要你确认的决策

**1. minSdk 30 的取舍**
为了让 manifest 保持零权限，`minSdk` 从 Flutter 默认的 24 提升到 30（Android 11，2020 年发布）。代价是 Android 7–10 设备无法安装，其中包括部分低价儿童平板。若你判断这部分设备市场更重要，需要同时改两处：`android/app/build.gradle.kts` 的 `minSdk`，以及 `AndroidManifest.xml` 中恢复 `WRITE_EXTERNAL_STORAGE`（`maxSdkVersion="29"`）与 `requestLegacyExternalStorage="true"`。两个文件里都写了对应注释。

**2. Debug/Profile 构建含 INTERNET 权限（正常，无需处理）**
`android/app/src/debug/AndroidManifest.xml` 与 `profile` 变体声明了 `INTERNET`，这是 Flutter 脚手架为热重载注入的，**只影响 debug 与 profile 构建，不会进入 release 包**。Release 包保持零权限。上架前可用以下命令自查：

```bash
# 需要 Android SDK build-tools 中的 aapt2
aapt2 dump permissions build/app/outputs/flutter-apk/app-release.apk
```

**3. Release 包当前仍是 debug 签名**
在你执行 keytool 生成 keystore 并填好 `android/key.properties` 之前，release 构建会回退到 debug 签名并打印警告。**这种包绝对不能上传商店。**

---

## 二、你需要手动执行的操作

### 2.1 生成上传签名密钥（必做）

```bash
keytool -genkey -v \
  -keystore C:/Users/EDY/keys/lovable-little-artist-upload.jks \
  -storetype JKS \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias upload
```

然后 `cp android/key.properties.example android/key.properties`，填入四个值（`storeFile` 用绝对路径、正斜杠）。

**密钥丢失 = 永远无法给同一个 Play 商店条目发更新。** 请把 `.jks` 与密码分别备份到两个地方（例如密码管理器 + 加密网盘）。如果启用 Google Play App Signing，密钥丢失可申请重置，建议开启。

验证签名生效：

```bash
flutter build apk --release
# 输出中不应出现 "signed with the debug key" 警告
```

### 2.2 发布隐私政策网页（必做）

1. 把 `docs/compliance/PRIVACY_POLICY_ZH.md` 与 `PRIVACY_POLICY_EN.md` 中的 `[开发者姓名]` / `[Developer Name]` 与 `[privacy@example.com]` 替换为真实信息
2. 发布到稳定的公开 HTTPS 地址。免费可行方案：GitHub Pages、Cloudflare Pages
3. 两个商店后台都要填这个 URL

**要求：** 必须是可直接打开的网页，不能是 PDF 附件，不能需要登录，不能是 IP 地址。

### 2.3 应用图标（必做）

当前各平台已有自定义图标，但源图与启动图右下角带有可见的 “AI生成 WORKBUDDY” 水印，不能作为正式商店素材。上架前必须换成无水印、来源与商用权利清晰的正式图标，并重新生成：

- Android：`mipmap-*` 各密度（48/72/96/144/192 px）
- iOS：`AppIcon.appiconset` 全套（含 1024×1024 App Store 图标）
- Web：`icons/Icon-192.png`、`Icon-512.png` 及 maskable 版本

建议用 `flutter_launcher_icons` 从一张 1024×1024 源图批量生成。

### 2.4 软件著作权登记（国内上架必做，海外可选）

国内安卓渠道（应用宝、华为、小米、OPPO、vivo）普遍要求软著证书。登记周期约 30–60 个工作日（可加急），建议**现在就提交**，不要等到要上架时才办。

材料：源代码前 30 页 + 后 30 页、软件说明书、申请表。

### 2.5 商店主体资质

| 渠道 | 要求 |
|---|---|
| Apple App Store | 个人开发者账号 $99/年；儿童类目需额外通过 Kids Category 审核 |
| Google Play | 开发者账号一次性 $25；个人账号需完成身份验证；新账号有 14 天封闭测试 + 12 名测试者要求 |
| 国内安卓渠道 | 软著 + 营业执照（多数渠道已不接受个人开发者上架应用）；若含付费还需 ICP 备案 |

⚠️ **国内安卓渠道对个人开发者门槛很高。** 建议先走 App Store / Google Play 验证付费意愿，国内渠道等到确定要做时再注册公司主体。

---

## 三、Apple App Store 儿童类目要点

选择 Kids Category（5 岁以下 / 6–8 岁 / 9–11 岁）后，审核标准显著严于普通类目：

| 要求 | 当前状态 |
|---|---|
| 不得含第三方分析或广告 SDK | ✅ 依赖里确认无此类 SDK |
| 不得收集个人信息 | ✅ 全本地存储 |
| 外部链接、购买与系统分享必须在家长门后 | ⚠️ 家长设置已有随机题验证；动画的系统分享入口尚未接入家长门，送审前必须补齐 |
| 隐私政策链接 | ⬜ 需先发布网页 |
| 年龄分级问卷 | ⬜ 在 App Store Connect 填写；本应用应为 4+ |
| 应用内不得有社交功能 | ⚠️ 无社区、评论或用户互动；现有系统分享仅做导出，但仍需先经过家长门 |

**送审素材：** 每种设备尺寸各 3–10 张截图（iPhone 6.7"/6.5"、iPad Pro 12.9" 第 2 和第 6 代）、应用预览视频（可选但强烈建议）、副标题 30 字符、关键词 100 字符、描述 4000 字符。

### 家长门设计说明（送审时可直接引用）

实现位置：`lib/features/parent/parent_page.dart` → `_ParentPageState`（`_rollChallenge` / `_gate` / `_keypad` / `_submitAnswer`）。

| 设计点 | 做法 | 对应的审核要求 |
|---|---|---|
| 题目不可背 | 每次进入页面、每次答错都重新随机生成两个加数（各 11–49） | Apple 1.3：家长门不得可被儿童反复通过 |
| 超出目标年龄能力 | 强制个位进位（如 `27 + 45`），3–8 岁儿童无法心算 | 家长门需具备年龄门槛效果 |
| 无候选答案 | 只提供 0–9 数字键盘 + 退格 + 确定，不出现任何可穷举的选项按钮 | 防止靠记忆按钮位置通过 |
| 答错即换题 | 提交错误后立即重新随机，试错法无法逐步逼近 | 防止暴力试探 |
| 频次限制 | 连续 3 次错误进入 30 秒冷却，期间键盘隐藏 | 防止穷举 22–98 的答案空间 |

回归测试：`test/widget_test.dart` 中
- `parent gate unlocks statistics and sound controls`：读题→算→输入→解锁
- `parent gate randomises the question and blocks brute force`：校验加数范围与进位、无候选按钮、答错换题、三次错误触发冷却

测试用例本身也是**读题后现算**（正则解析题面再求和），而不是硬编码答案——这从测试侧反向保证了题目确实是随机的。

## 四、Google Play Families 要点

| 要求 | 当前状态 |
|---|---|
| Families Policy 声明 | ⬜ 后台填写"应用主要面向儿童" |
| Data safety 表单 | ⬜ 需填写；本应用可全选"不收集、不共享" |
| 目标受众与内容分级 | ⬜ 选择年龄段 + 填写 IARC 分级问卷 |
| 广告 SDK 需在 Families 白名单内 | ✅ 无广告 SDK |
| targetSdk 需符合当年要求 | ✅ 使用 `flutter.targetSdkVersion`，随 Flutter 版本更新 |
| 隐私政策 URL | ⬜ 需先发布网页 |

**Data safety 表单要点：** 由于全本地存储且无网络传输，所有"数据是否收集/共享"均可答"否"。但要留意：如果 P1 阶段接入了崩溃上报或分析 SDK，**必须回来重填此表单**，否则属于虚假申报，可能导致下架。

## 五、送审前最终自检

```bash
# 1. 静态分析与测试
dart analyze lib test
flutter test

# 2. 确认 release 包权限为空
flutter build apk --release
aapt2 dump permissions build/app/outputs/flutter-apk/app-release.apk

# 3. 确认签名不是 debug key
# 构建输出中不应出现 key.properties 缺失警告

# 4. 确认包名
aapt2 dump badging build/app/outputs/flutter-apk/app-release.apk | grep package

# 5. 构建上传用 App Bundle（Play 商店要求 aab 而非 apk）
flutter build appbundle --release
```

清单核对：

- ⬜ `android/key.properties` 已配置且 keystore 已异地备份
- ⬜ 隐私政策已发布到公开 HTTPS 网址，占位符已替换
- ⬜ 应用图标已替换（全平台全尺寸）
- ⬜ 商店截图与文案已准备（中英双语）
- ✅ 家长门已加固（随机进位加法 + 数字键盘 + 频次限制，见第三节）
- ⬜ 软著已提交（若计划国内上架）
- ⬜ 版本号已从 `1.0.0+1` 调整为正式值

---

*最后更新：2026-08-28*
