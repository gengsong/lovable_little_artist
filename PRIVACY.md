# 隐私政策 · Privacy Policy

**应用名称**：可爱小画家（Lovable Little Artist）
**包名 / Bundle ID**：`com.lovableartist.littleartist`
**生效日期**：2026 年 8 月 25 日
**最近更新**：2026 年 8 月 25 日

---

## 中文版

### 一句话结论

可爱小画家不会把任何个人信息上传给开发者。App 不请求开发者服务器，孩子的画作与使用记录默认保存在设备本机；只有用户主动保存到相册或通过系统分享面板分享动画时，所选内容才会交给操作系统处理。

### 我们不做什么

- 不要求注册、登录，不收集姓名、手机号、邮箱、生日、性别。
- 不收集设备标识符（IDFA / IDFV / Android ID / IMEI / MAC）。
- 不采集位置、通讯录、日历、麦克风、摄像头、相册读取内容。
- 不集成任何第三方广告、统计、崩溃上报或推送 SDK。
- 不投放广告，不做用户画像，不做定向推荐，无任何跨 App 跟踪。
- 不含内购、订阅或任何支付环节。

### 设备上保存了什么

以下数据**只写入本机 App 沙盒目录，从不离开设备**：

| 数据 | 用途 | 存储位置 |
| --- | --- | --- |
| 画作笔触与缩略图 | 展示作品集、回放动画 | 系统偏好存储（`saved_artworks_v1`） |
| 使用记录（模块进出、停留时长、保存/完课/导出计数） | 生成家长中心的「成长观察」 | `little_artist/analytics/YYYY-MM-DD.jsonl` |
| 偏好设置（音效、语言、家长中心开关） | 记住上次选择 | 系统偏好存储 |

使用记录中**不含任何坐标、图像内容、设备信息或可识别身份的字段**，只有事件名、时间戳、本次运行的随机会话号与计数。会话号在每次启动时由时间戳生成，不跨启动关联，不可反查设备。

使用记录保留 **180 天**，超期文件在下次启动时自动删除。

### 家长的控制权

在「家长中心 → 隐私与数据」中可以：

- **关闭使用记录**：立即停止写入，开关状态持久保存，重启后仍然生效。
- **清空使用记录**：删除全部本机使用记录文件。
- 卸载 App 会一并删除上述所有数据；我们没有任何服务器副本可供恢复。

### 系统权限说明

| 权限 | 何时请求 | 用途 |
| --- | --- | --- |
| 相册写入（iOS `NSPhotoLibraryAddUsageDescription` / Android `WRITE_EXTERNAL_STORAGE`，仅 API ≤ 29） | 孩子主动点击「导出到相册」时 | 把画作存为图片文件 |

App 从不**读取**相册中已有的照片。

### 面向儿童

本 App 面向 3–8 岁儿童设计，遵循以下原则：不采集儿童个人信息、无内置社区或用户互动、无广告。动画仅能由用户主动调起系统分享面板；应用开发者不会接收分享内容。若按 Apple 儿童类目送审，该入口仍需先接入家长门。

### 变更与联系

若未来版本引入任何联网能力，我们会在版本更新前修改本政策，并在 App 内显著位置告知，且默认保持关闭直至家长明确同意。

隐私相关问询请联系：`privacy@lovablelittleartist.app`

---

## English Version

### In one line

Lovable Little Artist sends no personal information to the developer and calls no developer-operated server. Drawings and usage records stay on the device by default; selected content is handed to the operating system only when a user explicitly saves it to Photos or shares a film through the system share sheet.

### What we do not do

- No account, no sign-in. No name, phone number, email, birthday, or gender.
- No device identifiers (IDFA, IDFV, Android ID, IMEI, MAC).
- No location, contacts, calendar, microphone, camera, or photo-library reads.
- No third-party advertising, analytics, crash-reporting, or push SDKs.
- No ads, no profiling, no targeted content, no cross-app tracking.
- No in-app purchases, subscriptions, or payments of any kind.

### What is stored on the device

The following never leaves the device:

| Data | Purpose | Location |
| --- | --- | --- |
| Drawing strokes and thumbnails | Show the gallery, replay animations | System preference store (`saved_artworks_v1`) |
| Usage records (module enter/exit, dwell time, save/lesson/export counts) | Build the "growth observation" in the parent center | `little_artist/analytics/YYYY-MM-DD.jsonl` |
| Preferences (sound, language, parent-center toggles) | Remember the last choice | System preference store |

Usage records contain **no coordinates, no image content, no device information, and no identifying fields** — only an event name, a timestamp, a random per-launch session number, and counts. The session number is derived from a timestamp at launch, is not linked across launches, and cannot be traced back to a device.

Usage records are kept for **180 days**; older files are deleted automatically at the next launch.

### Parental control

Under Parent Center → Privacy & Data, a parent can:

- **Turn recording off** — writing stops immediately, and the setting persists across restarts.
- **Clear usage records** — deletes every on-device record file.
- Uninstalling the app removes all of the above. We hold no server-side copy to restore.

### Permissions

| Permission | When requested | Why |
| --- | --- | --- |
| Photo library add (iOS `NSPhotoLibraryAddUsageDescription`, Android `WRITE_EXTERNAL_STORAGE` on API ≤ 29) | Only when the child taps "export to photos" | Save the drawing as an image file |

The app never **reads** existing photos.

### Children

Designed for ages 3–8. There is no personal-data collection, built-in community, user interaction, or advertising. A film can be shared only when the user explicitly opens the operating-system share sheet; the developer never receives the shared content. Before a Kids Category submission, that action must also be placed behind the parental gate.

### Changes and contact

If a future version introduces any networking capability, this policy will be updated before that release, disclosed prominently in-app, and kept off by default until a parent explicitly opts in.

Privacy enquiries: `privacy@lovablelittleartist.app`
