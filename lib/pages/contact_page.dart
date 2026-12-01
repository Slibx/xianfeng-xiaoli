import 'package:flutter/material.dart';
import '../theme.dart';

class ContactPage extends StatelessWidget {
  const ContactPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AppCard(
          child: Column(
            children: [
              const SizedBox(height: 8),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.greenBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.person, color: AppColors.green, size: 32),
              ),
              const SizedBox(height: 12),
              const Text(
                '先丰小李',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.ink),
              ),
              const SizedBox(height: 4),
              const Text('玉米种植 · 密度与肥料计算', style: TextStyle(fontSize: 13, color: AppColors.muted)),
              const SizedBox(height: 20),
              // 二维码占位（内容待设置）
              Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.line, width: 1.5),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.qr_code_2, color: Color(0xFFD1D5DB), size: 48),
                    SizedBox(height: 8),
                    Text('二维码待设置', style: TextStyle(fontSize: 13, color: AppColors.muted)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                '联系方式界面已预留，内容暂未填写',
                style: TextStyle(fontSize: 13, color: AppColors.muted),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ],
    );
  }
}
