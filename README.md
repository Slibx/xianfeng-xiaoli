# 先丰小李计算器（Flutter 原生 App）

玉米种植密度计算器 + 肥料比例换算器，底部导航三栏：**① 密度计算 ② 肥料计算 ③ 联系方式**。

技术栈：Flutter（一套 Dart 代码，打包 iOS / Android 双端原生 App）。纯本地计算，无需联网、无需后端。

---

## 一、目录结构

```
app-flutter/
├── pubspec.yaml            # 项目配置（依赖、名称）
├── README.md               # 本文档
└── lib/
    ├── main.dart           # 入口 + 底部导航（三栏）+ 顶栏
    ├── theme.dart          # 极简商务主题（白底/浅灰卡片/绿色 #16a34a）+ AppCard/ResultBanner 控件
    ├── widgets.dart        # Segmented 分段选择、FieldLabel、ResultRow、fmtNum
    ├── calc/
    │   ├── density_calculator.dart     # 密度计算引擎（纯函数，无 UI）
    │   └── fertilizer_calculator.dart  # 肥料计算引擎（纯函数，无 UI）
    └── pages/
        ├── density_page.dart           # 密度计算器页
        ├── fertilizer_page.dart        # 肥料换算器页
        └── contact_page.dart           # 联系方式页（占位，待填内容）
```

计算逻辑全部在 `lib/calc/` 下，与 UI 解耦，方便单独测试和以后改参数。

---

## 二、打包成 APK（在你自己电脑上，3 步）

> 需要一台装了 **Flutter SDK** 的电脑（Windows / macOS / Linux 均可）。本目录只有 Dart 源码，
> 缺少 Android 平台脚手架（gradle 等），所以先让 Flutter 生成脚手架，再覆盖进源码。

### 第 1 步：安装 Flutter

- 官网（国际）：https://docs.flutter.dev/get-started/install
- 中国镜像（快）：https://flutter.cn/docs/get-started/install

装完后验证：

```bash
flutter doctor
```

看到 `Flutter` 打勾即可。如果提示缺 Android SDK，按提示装 Android Studio 或 SDK 命令行工具。

### 第 2 步：生成项目脚手架

在任意目录执行：

```bash
flutter create --org com.xianfeng --project-name xianfeng_xiaoli_calculator xianfeng_xiaoli
```

这会生成一个带 `android/`、`ios/` 平台的完整空项目。

### 第 3 步：把本目录源码覆盖进去

把 `app-flutter/lib` 整个文件夹，覆盖到刚生成的 `xianfeng_xiaoli/lib`（删除原 `lib/` 里的 `main.dart`，用本目录的替换）；把 `app-flutter/pubspec.yaml` 覆盖到 `xianfeng_xiaoli/pubspec.yaml`。

Windows 下可以这样（假设本目录在 `D:\deepseek\玉米技术助手`）：

```powershell
xcopy /E /Y "D:\deepseek\玉米技术助手\app-flutter\lib" "xianfeng_xiaoli\lib\"
copy /Y "D:\deepseek\玉米技术助手\app-flutter\pubspec.yaml" "xianfeng_xiaoli\pubspec.yaml"
```

### 第 4 步：改 App 显示名（可选但建议）

编辑 `xianfeng_xiaoli/android/app/src/main/AndroidManifest.xml`，把 `android:label` 改成：

```xml
<application
    android:label="先丰小李计算器"
    ...>
```

### 第 5 步：打包

```bash
cd xianfeng_xiaoli
flutter build apk --release
```

生成的 APK 在：

```
build/app/outputs/flutter-apk/app-release.apk
```

把这个文件传到手机安装即可。

---

## 三、给 iOS 打包（如需）

```bash
flutter build ios --release
```

需要一台 macOS + Xcode。

---

## 四、改图标

1. 装图标生成插件：在 `pubspec.yaml` 的 `dev_dependencies` 里加：

```yaml
  flutter_launcher_icons: ^0.13.1
```

2. 在 `pubspec.yaml` 末尾加：

```yaml
flutter_launcher_icons:
  android: true
  ios: true
  image_path: "icon.png"
```

3. 准备一张 1024×1024 的 PNG 图标（可复用 `app/` 目录里已生成的 `icon-512.png`），执行：

```bash
flutter pub get
dart run flutter_launcher_icons
```

---

## 五、两个计算器的算法口径（速查）

**密度计算器**：`亩株数 = 亩面积 ÷ (平均行距 × 株距)`，面积默认小亩 666.67㎡（大亩 ×1.5、晌 ×15）。
- 等行距：平均行距 = 行距
- 宽窄行：平均行距 = (宽行 + 窄行) ÷ 2
- 大垄双行：平均行距 = 大垄距 ÷ 2（一带两行）
- 反算：输入总密度 + 行距（或株距）反推另一项；1 寸 ≈ 3.33 cm。

**肥料换算器**：标准需求每小亩 N:P₂O₅:K₂O = 40:15:16（斤）。
- 现有纯养分 = 底肥 + 已追肥 → 差额 = 标准 − 现有 → 缺则补肥、超则提示。
- 补肥：尿素补氮(46%)、磷酸二铵补磷(46%，带入氮 18% 从尿素扣)、氯化钾补钾(60%)。

---

## 六、常见问题

| 问题 | 解决 |
|------|------|
| `flutter` 命令找不到 | PATH 没配好，重开终端或参考官网「添加到环境变量」 |
| 下载依赖慢 / 超时 | 设镜像：`export PUB_HOSTED_URL=https://pub.flutter-io.cn`、`export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn`（Windows 用 `set`） |
| `flutter doctor` 提示缺 Android SDK | 装 Android Studio，或 `flutter doctor --android-licenses` 接受协议 |
| gradle 下载慢 | 给 `android/gradle/wrapper/gradle-wrapper.properties` 换国内镜像，或挂代理 |

---

## 七、备注

- 联系方式页当前是占位（二维码虚线框），内容由用户后续补充。
- 计算参数（40:15:16、46%/46%/60% 养分含量、666.67㎡/小亩等）均来自东北春玉米区公开农技资料，详见工作区 `knowledge/` 条目 28、29。
