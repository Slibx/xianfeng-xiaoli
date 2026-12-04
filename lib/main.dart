import 'package:flutter/material.dart';
import 'theme.dart';
import 'settings.dart';
import 'pages/density_page.dart';
import 'pages/fertilizer_page.dart';
import 'pages/grain_page.dart';
import 'pages/npk_formula_page.dart';
import 'pages/settings_page.dart';

void main() {
  runApp(const XianfengXiaoliApp());
}

class XianfengXiaoliApp extends StatelessWidget {
  const XianfengXiaoliApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: AppSettings.themeMode,
      builder: (context, mode, _) {
        return ValueListenableBuilder<double>(
          valueListenable: AppSettings.textScale,
          builder: (context, scale, _) {
            return MaterialApp(
              title: '先丰小李计算器',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: mode,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: const HomeShell(),
            );
          },
        );
      },
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _titles = ['种植密度计算器', '肥料比例换算器', '粮食水分与价格', '化肥配比与花费', '设置'];

  final _pages = const [DensityPage(), FertilizerPage(), GrainPage(), NpkFormulaPage(), SettingsPage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text(
              '先丰小李 · ',
              style: TextStyle(color: AppColors.green, fontSize: 16, fontWeight: FontWeight.w700),
            ),
            Text(_titles[_index], style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.grass), label: '密度计算'),
          BottomNavigationBarItem(icon: Icon(Icons.science_outlined), label: '肥料计算'),
          BottomNavigationBarItem(icon: Icon(Icons.attach_money), label: '粮价计算'),
          BottomNavigationBarItem(icon: Icon(Icons.calculate_outlined), label: '化肥配比'),
          BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), label: '设置'),
        ],
      ),
    );
  }
}
