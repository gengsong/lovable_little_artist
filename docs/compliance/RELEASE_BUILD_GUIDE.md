# Release 构建指南 · Lovable Little Artist

## 一次性准备：生成签名密钥

```bash
keytool -genkey -v \
  -keystore C:/Users/EDY/keys/lovable-little-artist-upload.jks \
  -storetype JKS \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias upload
```

keytool 会依次询问 store 密码、key 密码与证书主体信息（姓名、组织、城市、国家代码用 `CN`）。**把两个密码记进密码管理器。**

然后创建凭据文件：

```bash
cp android/key.properties.example android/key.properties
```

编辑 `android/key.properties`，填入四个值：

```properties
storePassword=你设置的store密码
keyPassword=你设置的key密码
keyAlias=upload
storeFile=C:/Users/EDY/keys/lovable-little-artist-upload.jks
```

注意 Windows 路径用**正斜杠**，且必须是绝对路径。

### 备份要求

`.jks` 文件丢失后，你**无法再向同一个 Google Play 条目发布更新**，只能以新包名重新上架，等于丢掉全部用户和评分。

- 把 `.jks` 备份到至少两个独立位置（加密网盘 + 离线硬盘）
- 密码存进密码管理器，不要和 keystore 放在同一处
- 强烈建议在 Play Console 启用 **Play App Signing**，这样密钥丢失可以向 Google 申请重置

`android/key.properties` 和所有 `*.jks` 已经在 `.gitignore` 中，不会被提交。请勿手动强制添加。

---

## 构建命令

### Google Play（提交 App Bundle）

```bash
flutter build appbundle --release
# 产物：build/app/outputs/bundle/release/app-release.aab
```

### 侧载或国内渠道（APK）

```bash
flutter build apk --release --split-per-abi
# 产物：build/app/outputs/flutter-apk/app-{arm64-v8a,armeabi-v7a,x86_64}-release.apk
```

`--split-per-abi` 会按架构拆包，体积显著小于通用包。国内渠道通常接受 arm64 单包。

### iOS

```bash
flutter build ipa --release
```

随后用 Xcode Organizer 或 `xcrun altool` 上传至 App Store Connect。需要有效的 Apple Developer 证书与 Provisioning Profile。

### Web

```bash
flutter build web --release
# 产物：build/web/
```

---

## 签名是否生效的验证

构建 release 时，如果 `android/key.properties` 不存在，Gradle 会打印：

```
WARNING: android/key.properties not found. The release build is signed with
the debug key and CANNOT be published to any store.
```

**看到这条警告说明产物不可上架。** 配置正确时不会出现该警告。

进一步用命令确认签名主体（需要 Android SDK build-tools）：

```bash
# 查看签名证书
apksigner verify --print-certs build/app/outputs/flutter-apk/app-release.apk

# 查看权限列表（应为空，或仅有系统自动添加项）
aapt2 dump permissions build/app/outputs/flutter-apk/app-release.apk

# 查看包名与版本
aapt2 dump badging build/app/outputs/flutter-apk/app-release.apk | grep package
```

debug 签名的证书主体是 `CN=Android Debug, O=Android, C=US`——如果 `apksigner` 输出的是这个，说明签名没生效。

---

## 版本号管理

版本在 `pubspec.yaml` 的 `version:` 字段，格式 `versionName+versionCode`：

```yaml
version: 1.0.0+1
```

- `1.0.0` → Android `versionName` / iOS `CFBundleShortVersionString`，用户可见
- `1` → Android `versionCode` / iOS `CFBundleVersion`，**每次上传必须严格递增**，商店拒绝重复值

也可在构建时覆盖，适合 CI：

```bash
flutter build appbundle --release --build-name=1.0.1 --build-number=3
```

---

## minSdk 说明

`android/app/build.gradle.kts` 中 `minSdk = 30`（Android 11），高于 Flutter 默认的 24。

原因是 API 30 起写入相册走 MediaStore 不需要任何运行时权限，从而让 `AndroidManifest.xml` 保持零权限声明——这对儿童类应用的审核与家长信任都有实际价值。

如需支持 Android 7–10 设备，必须同时修改两处，缺一不可：

1. `android/app/build.gradle.kts` → 把 `minSdk` 降回 `flutter.minSdkVersion`
2. `android/app/src/main/AndroidManifest.xml` → 恢复
   ```xml
   <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"
       android:maxSdkVersion="29" />
   ```
   以及 `<application>` 上的 `android:requestLegacyExternalStorage="true"`

只改 `minSdk` 而不加权限，会导致这些设备上"保存到相册"静默失败。两个文件里都留了对应注释。

---

## Debug/Profile 的 INTERNET 权限

`android/app/src/debug/AndroidManifest.xml` 与 `src/profile/AndroidManifest.xml` 声明了 `android.permission.INTERNET`，用于 Flutter 热重载与 DevTools 连接。这是脚手架默认行为，**不会进入 release 包**，无需处理。可用上面的 `aapt2 dump permissions` 对 release 包自行确认。

---

*最后更新：2026-08-28*
