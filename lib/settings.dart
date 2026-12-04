import 'package:flutter/material.dart';

/// 全局设置：字号缩放 + 主题模式（ValueNotifier 全局生效，无第三方依赖）
class AppSettings {
  AppSettings._();

  /// 字号缩放：1.0 标准，滑条范围 0.8 ~ 1.5
  static final ValueNotifier<double> textScale = ValueNotifier(1.0);

  /// 主题模式：默认浅色
  static final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.light);

  /// 恢复默认：字号 1.0、浅色
  static void reset() {
    textScale.value = 1.0;
    themeMode.value = ThemeMode.light;
  }
}
