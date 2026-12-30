## 图片分辨率调整 App

一款使用 Flutter 开发的手机工具App，可随意调整各种格式图片的分辨率、长和宽。

### 功能特性
- 🖼️ **自定义分辨率**：自由输入宽高像素值
- 📐 **按比例缩放**：等比/非等比调整，宽高独立可调
- 🎯 **预设常用尺寸**：微信、微博、淘宝、证件照等一键切换
- 🎚️ **输出质量控制**：JPEG 画质 0-100 滑块调节
- 💾 **导出保存**：保存到相册或分享到其他应用

### 支持的输入格式
JPEG / PNG / WebP / GIF / BMP

### 输出格式
JPEG（体积小、兼容性好）

### 运行环境（本地调试）
需要安装 Flutter SDK (>=3.0.0)。

```bash
# 1. 安装依赖
flutter pub get

# 2. 连接手机或启动模拟器后运行
flutter run
```

### 打包成可安装的 APK（GitHub Actions 云端构建）
本仓库不包含 Android/iOS 平台脚手架，由 GitHub Actions 在云端自动生成并注入相册/相机权限，无需本机安装 Flutter/Android SDK。

1. 将本仓库推送到 GitHub（main 或 master 分支），或在 Actions 页面手动触发。
2. 工作流 `.github/workflows/build-apk.yml` 会自动：
   - 安装 Flutter 3.24 + JDK 17
   - 运行 `flutter create --platforms=android` 补全 Android 脚手架
   - 向 `AndroidManifest.xml` 注入相册读取、相机、存储写入权限
   - `flutter build apk --release` 产出安装包
3. 在 Actions 运行详情页的 **Artifacts** 中下载 `image-resizer-release-apk`（解压得 `app-release.apk`），传到安卓手机点击安装即可。

### 目录结构
```
.github/workflows/build-apk.yml   # 云端自动构建 APK 工作流
lib/
├── main.dart                     # 应用入口
├── screens/
│   └── home_screen.dart          # 主界面：选图、调整、导出、保存到相册、分享
├── widgets/
│   └── resize_controls.dart      # 调整控制面板（宽高/比例/质量/预设）
└── models/
    └── preset_size.dart          # 预设常用尺寸模型
pubspec.yaml                      # 依赖声明（gal / image_picker / image 等）
```
