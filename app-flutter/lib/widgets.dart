import 'package:flutter/material.dart';
import 'theme.dart';

/// 分段选择控件（浅灰底 + 选中块，选中绿字），深色自动适配
class Segmented<T> extends StatelessWidget {
  const Segmented({
    super.key,
    required this.value,
    required this.labels,
    required this.values,
    required this.onChanged,
  });

  final T value;
  final List<String> labels;
  final List<T> values;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = pal(context);
    final selectedBg = Theme.of(context).colorScheme.surface;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: p.line,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(values[i]),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: values[i] == value ? selectedBg : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    labels[i],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: values[i] == value ? AppColors.green : p.muted,
                      fontSize: 13,
                      fontWeight: values[i] == value ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 字段标签（小灰字）
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: TextStyle(color: pal(context).muted, fontSize: 13, fontWeight: FontWeight.w500),
      );
}

/// 数字格式化：整数不显示小数，否则保留 1 位
String fmtNum(double v, {int digits = 1}) {
  if (v.isFinite && v == v.roundToDouble()) return v.round().toString();
  return v.toStringAsFixed(digits);
}

/// 结果明细行（标签 + 右对齐值）
class ResultRow extends StatelessWidget {
  const ResultRow({super.key, required this.label, required this.value, this.valueColor, this.unit});

  final String label;
  final String value;
  final Color? valueColor;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final p = pal(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Text(label, style: TextStyle(color: p.muted, fontSize: 14)),
          const Spacer(),
          Text(
            unit == null ? value : '$value $unit',
            style: TextStyle(
              color: valueColor ?? p.ink,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
