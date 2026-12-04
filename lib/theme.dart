import 'package:flutter/material.dart';

/// 主色（深浅主题通用）
class AppColors {
  static const green = Color(0xFF16A34A);
}

/// 主题感知色板（随浅色/深色切换）
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.card,
    required this.ink,
    required this.muted,
    required this.line,
    required this.greenBg,
    required this.greenDark,
    required this.red,
    required this.redBg,
  });

  final Color card;
  final Color ink;
  final Color muted;
  final Color line;
  final Color greenBg;
  final Color greenDark;
  final Color red;
  final Color redBg;

  static const light = AppPalette(
    card: Color(0xFFFAFAFA),
    ink: Color(0xFF111827),
    muted: Color(0xFF6B7280),
    line: Color(0xFFE5E7EB),
    greenBg: Color(0xFFECFDF5),
    greenDark: Color(0xFF15803D),
    red: Color(0xFFB91C1C),
    redBg: Color(0xFFFEF2F2),
  );

  static const dark = AppPalette(
    card: Color(0xFF1F2937),
    ink: Color(0xFFF9FAFB),
    muted: Color(0xFF9CA3AF),
    line: Color(0xFF374151),
    greenBg: Color(0xFF052E16),
    greenDark: Color(0xFF4ADE80),
    red: Color(0xFFF87171),
    redBg: Color(0xFF450A0A),
  );

  @override
  AppPalette copyWith({
    Color? card,
    Color? ink,
    Color? muted,
    Color? line,
    Color? greenBg,
    Color? greenDark,
    Color? red,
    Color? redBg,
  }) {
    return AppPalette(
      card: card ?? this.card,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      line: line ?? this.line,
      greenBg: greenBg ?? this.greenBg,
      greenDark: greenDark ?? this.greenDark,
      red: red ?? this.red,
      redBg: redBg ?? this.redBg,
    );
  }

  @override
  AppPalette lerp(covariant AppPalette? other, double t) {
    if (other == null) return this;
    return AppPalette(
      card: Color.lerp(card, other.card, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      line: Color.lerp(line, other.line, t)!,
      greenBg: Color.lerp(greenBg, other.greenBg, t)!,
      greenDark: Color.lerp(greenDark, other.greenDark, t)!,
      red: Color.lerp(red, other.red, t)!,
      redBg: Color.lerp(redBg, other.redBg, t)!,
    );
  }
}

/// 取当前主题色板
AppPalette pal(BuildContext c) => Theme.of(c).extension<AppPalette>() ?? AppPalette.light;

class AppTheme {
  static ThemeData get light => _build(Brightness.light, AppPalette.light);
  static ThemeData get dark => _build(Brightness.dark, AppPalette.dark);

  static ThemeData _build(Brightness brightness, AppPalette palette) {
    final isDark = brightness == Brightness.dark;
    final surface = isDark ? const Color(0xFF0F172A) : Colors.white;
    final fieldFill = isDark ? const Color(0xFF1F2937) : Colors.white;
    final navBg = isDark ? const Color(0xFF1F2937) : Colors.white;

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.green, brightness: brightness),
      scaffoldBackgroundColor: surface,
      extensions: [palette],
    );

    return base.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: palette.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(color: palette.ink, fontSize: 18, fontWeight: FontWeight.w600),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: fieldFill,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: palette.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: palette.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.green, width: 1.5),
        ),
        labelStyle: TextStyle(color: palette.muted),
        hintStyle: TextStyle(color: isDark ? const Color(0xFF6B7280) : const Color(0xFF9CA3AF)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.green,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: navBg,
        selectedItemColor: AppColors.green,
        unselectedItemColor: palette.muted,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        selectedLabelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        unselectedLabelStyle: const TextStyle(fontSize: 12),
      ),
      dividerTheme: DividerThemeData(color: palette.line, thickness: 1, space: 1),
    );
  }
}

/// 卡片容器：浅灰底 + 细边框 + 12px 圆角，深色下自动切深灰
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(16)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final p = pal(context);
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.line),
      ),
      child: child,
    );
  }
}

/// 结果横幅：浅绿底 + 深字，深色下自动切深绿底亮绿字
class ResultBanner extends StatelessWidget {
  const ResultBanner({super.key, required this.title, required this.value, this.unit, this.subtitle});

  final String title;
  final String value;
  final String? unit;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final p = pal(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.greenBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.greenDark.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: p.greenDark, fontSize: 13)),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value, style: TextStyle(color: p.greenDark, fontSize: 28, fontWeight: FontWeight.w700)),
              if (unit != null) ...[
                const SizedBox(width: 4),
                Text(unit!, style: TextStyle(color: p.greenDark, fontSize: 14)),
              ],
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle!, style: TextStyle(color: p.greenDark, fontSize: 13)),
          ],
        ],
      ),
    );
  }
}
