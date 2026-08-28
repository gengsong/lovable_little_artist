# Lovable Little Artist

儿童绘画 App，面向 Android Pad、Android 手机、iPad、iPhone 和 Web。3–8 岁，无广告，全本地存储。

包名 / Bundle ID：`com.lovableartist.littleartist`

## 功能

八个模块，由 `StudioTab` 路由：

- **首页** — 问候、快捷入口、最近作品，首次进入有三步引导
- **自由画画** — 蜡笔、画笔、闪光笔、橡皮、贴纸；撤销重做、双指缩放、自动保存草稿
- **填色涂鸦** — 预置线稿模板，按区域点击上色
- **每日挑战** — 14 个故事化命题按日轮换，配引导底图与随机"魔法任务"
- **分步课程** — 猫、恐龙、汽车、灯笼四套描线教程，带故事结语
- **作品集** — 全部/最近/收藏筛选、统计、详情、导出 PNG 到系统相册
- **动画小剧场** — 5 种场景 × 5 种动作，三幕式运动轨迹录制与放映
- **家长中心** — 家长门（随机进位加法 + 数字键盘）验证后查看使用时长、作品数、完课数，设置音效/年龄段/难度/语言

技术栈：Flutter · 中英双语 l10n · flutter_tts 语音朗读 · gal 相册导出 · 纯本地 JSON + PNG 持久化

## 开发

```bash
flutter pub get
flutter run
```

## 测试

```bash
dart analyze lib test
flutter test    # 34 项
```

## 发布

发布前请阅读 `docs/compliance/`：

| 文档 | 用途 |
|---|---|
| `RELEASE_BUILD_GUIDE.md` | 签名密钥生成、构建命令、签名验证、版本号管理 |
| `STORE_SUBMISSION_CHECKLIST.md` | 上架送审清单、Apple Kids Category 与 Google Play Families 要点 |
| `PRIVACY_POLICY_ZH.md` / `PRIVACY_POLICY_EN.md` | 中英双语隐私政策，上架前需替换占位符并发布为公开网页 |

⚠️ 未配置 `android/key.properties` 时，release 构建会回退 debug 签名并打印警告，该产物不可上架。

## 注意

`minSdk = 30`（高于 Flutter 默认 24），为的是让 `AndroidManifest.xml` 保持零权限声明。若要支持 Android 7–10，须同时恢复存储权限——详见 `RELEASE_BUILD_GUIDE.md`。
