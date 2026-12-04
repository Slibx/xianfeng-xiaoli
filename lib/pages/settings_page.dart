import 'package:flutter/material.dart';
import '../theme.dart';
import '../settings.dart';

/// 设置页：字号滑条 + 深色模式 + 恢复默认 + 联系方式（原 contact_page 并入）
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildFontScale(context),
        const SizedBox(height: 16),
        _buildThemeSwitch(context),
        const SizedBox(height: 16),
        _buildReset(context),
        const SizedBox(height: 16),
        _buildContact(context),
        const SizedBox(height: 16),
        Center(
          child: Text('先丰小李计算器 v1.0.0', style: TextStyle(color: pal(context).muted, fontSize: 12)),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  /// 字号滑条卡片（0.8~1.5 无级调节，全局生效）
  Widget _buildFontScale(BuildContext context) {
    final p = pal(context);
    return AppCard(
      child: ValueListenableBuilder<double>(
        valueListenable: AppSettings.textScale,
        builder: (context, scale, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('字号大小', style: TextStyle(color: p.ink, fontSize: 15, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text('拖动滑条调节全局字体', style: TextStyle(color: p.muted, fontSize: 12)),
              Slider(
                value: scale,
                min: 0.8,
                max: 1.5,
                activeColor: AppColors.green,
                inactiveColor: p.line,
                onChanged: (v) => AppSettings.textScale.value = v,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('小', style: TextStyle(color: p.muted, fontSize: 12)),
                  Text('当前 ${(scale * 100).round()}%',
                      style: const TextStyle(color: AppColors.green, fontSize: 13, fontWeight: FontWeight.w600)),
                  Text('大', style: TextStyle(color: p.muted, fontSize: 12)),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: p.greenBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('预览：种植密度计算器', style: TextStyle(color: p.ink, fontSize: 15)),
              ),
            ],
          );
        },
      ),
    );
  }

  /// 深色模式开关
  Widget _buildThemeSwitch(BuildContext context) {
    final p = pal(context);
    return AppCard(
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: AppSettings.themeMode,
        builder: (context, mode, _) {
          final isDark = mode == ThemeMode.dark;
          return SwitchListTile(
            value: isDark,
            onChanged: (v) => AppSettings.themeMode.value = v ? ThemeMode.dark : ThemeMode.light,
            activeTrackColor: AppColors.green,
            title: Text('深色模式', style: TextStyle(color: p.ink, fontSize: 15, fontWeight: FontWeight.w600)),
            subtitle: Text('夜间护眼', style: TextStyle(color: p.muted, fontSize: 12)),
            secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode, color: AppColors.green),
            contentPadding: EdgeInsets.zero,
          );
        },
      ),
    );
  }

  /// 恢复默认设置
  Widget _buildReset(BuildContext context) {
    final p = pal(context);
    return AppCard(
      child: InkWell(
        onTap: () {
          AppSettings.reset();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('已恢复默认设置'), duration: Duration(seconds: 1)),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Icon(Icons.restart_alt, color: p.muted, size: 22),
              const SizedBox(width: 12),
              Text('恢复默认设置', style: TextStyle(color: p.ink, fontSize: 15, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  /// 联系方式（原 contact_page 内容，二维码占位待设置）
  Widget _buildContact(BuildContext context) {
    final p = pal(context);
    return AppCard(
      child: Column(
        children: [
          const SizedBox(height: 8),
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: p.greenBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.person, color: AppColors.green, size: 32),
          ),
          const SizedBox(height: 12),
          Text('先丰小李', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: p.ink)),
          const SizedBox(height: 4),
          Text('玉米种植 · 密度与肥料计算', style: TextStyle(fontSize: 13, color: p.muted)),
          const SizedBox(height: 20),
          Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.line, width: 1.5),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.qr_code_2, color: p.line, size: 48),
                const SizedBox(height: 8),
                Text('二维码待设置', style: TextStyle(fontSize: 13, color: p.muted)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('联系方式界面已预留，内容暂未填写', style: TextStyle(fontSize: 13, color: p.muted)),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
