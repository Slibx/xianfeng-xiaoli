import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets.dart';
import '../calc/grain_calculator.dart';

class GrainPage extends StatefulWidget {
  const GrainPage({super.key});

  @override
  State<GrainPage> createState() => _GrainPageState();
}

class _GrainPageState extends State<GrainPage> {
  WeightUnit _weightUnit = WeightUnit.jin;
  PricingBase _base = PricingBase.dry;
  CalcMode _mode = CalcMode.forward;
  PriceUnit _priceUnit = PriceUnit.perTon;

  final _weightC = TextEditingController(text: '20000');
  final _actualMoistureC = TextEditingController(text: '20');
  final _targetMoistureC = TextEditingController(text: '14');
  final _priceC = TextEditingController(text: '2000');

  GrainResult? _result;

  @override
  void dispose() {
    _weightC.dispose();
    _actualMoistureC.dispose();
    _targetMoistureC.dispose();
    _priceC.dispose();
    super.dispose();
  }

  double _num(String s) => double.tryParse(s.trim()) ?? 0;

  void _calc() {
    final r = grainCalc(
      weight: _num(_weightC.text),
      weightUnit: _weightUnit,
      actualMoisture: _num(_actualMoistureC.text),
      targetMoisture: _num(_targetMoistureC.text),
      base: _base,
      mode: _mode,
      price: _num(_priceC.text),
      priceUnit: _priceUnit,
    );
    setState(() => _result = r);
  }

  Widget _field(TextEditingController c, String label, String unit) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.only(bottom: 6), child: FieldLabel(label)),
          TextField(
            controller: c,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(suffixText: unit),
          ),
        ],
      ),
    );
  }

  Widget _buildResult() {
    final r = _result!;
    final isForward = _mode == CalcMode.forward;
    final baseLabel = _base == PricingBase.dry ? '折合后' : '实际';
    final targetMoisture = _num(_targetMoistureC.text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ResultBanner(
          title: isForward ? '这批粮总价' : '折合单价',
          value: isForward ? fmtNum(r.totalPrice, digits: 2) : fmtNum(r.pricePerTon, digits: 2),
          unit: isForward ? '元' : '元/吨',
          subtitle: '按$baseLabel重量计价',
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FieldLabel('重量明细'),
              const SizedBox(height: 8),
              ResultRow(label: '实际重量', value: '${fmtNum(r.actualJin)} 斤（约 ${fmtNum(r.actualTon)} 吨）'),
              ResultRow(label: '折合到 ${fmtNum(targetMoisture)}% 水分', value: '${fmtNum(r.dryJin)} 斤（约 ${fmtNum(r.dryTon)} 吨）'),
              const Divider(height: 16),
              ResultRow(label: '计价重量（$baseLabel）', value: '${fmtNum(r.pricingJin)} 斤（约 ${fmtNum(r.pricingTon)} 吨）', valueColor: pal(context).greenDark),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FieldLabel('价格'),
              const SizedBox(height: 8),
              ResultRow(label: '每斤价', value: fmtNum(r.pricePerJin, digits: 4), unit: '元/斤'),
              ResultRow(label: '每吨价', value: fmtNum(r.pricePerTon, digits: 2), unit: '元/吨'),
              const Divider(height: 16),
              ResultRow(label: '总价', value: fmtNum(r.totalPrice, digits: 2), unit: '元', valueColor: pal(context).greenDark),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FieldLabel('粮食重量'),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _weightC,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(hintText: '重量'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: Segmented<WeightUnit>(
                      value: _weightUnit,
                      labels: const ['斤', '吨'],
                      values: WeightUnit.values,
                      onChanged: (u) => setState(() {
                        _weightUnit = u;
                        _result = null;
                      }),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FieldLabel('水分'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _field(_actualMoistureC, '实际水分', '%')),
                  const SizedBox(width: 12),
                  Expanded(child: _field(_targetMoistureC, '标准水分', '%')),
                ],
              ),
              const SizedBox(height: 10),
              Text('提示：实际水分请以粮站检测仪为准',
                  style: TextStyle(color: pal(context).muted, fontSize: 12)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FieldLabel('计价方式'),
              const SizedBox(height: 6),
              Segmented<PricingBase>(
                value: _base,
                labels: const ['按折合重算', '按实际重算'],
                values: PricingBase.values,
                onChanged: (b) => setState(() {
                  _base = b;
                  _result = null;
                }),
              ),
              const SizedBox(height: 12),
              const FieldLabel('计算方向'),
              const SizedBox(height: 6),
              Segmented<CalcMode>(
                value: _mode,
                labels: const ['输入单价算总价', '输入总价算单价'],
                values: CalcMode.values,
                onChanged: (m) => setState(() {
                  _mode = m;
                  _result = null;
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_mode == CalcMode.forward) ...[
                const FieldLabel('粮价（单价）'),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _priceC,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(hintText: '单价'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: Segmented<PriceUnit>(
                        value: _priceUnit,
                        labels: const ['元/吨', '元/斤'],
                        values: PriceUnit.values,
                        onChanged: (p) => setState(() {
                          _priceUnit = p;
                          _result = null;
                        }),
                      ),
                    ),
                  ],
                ),
              ] else ...[
                _field(_priceC, '总价', '元'),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: _calc, child: const Text('开始计算')),
        if (_result != null) ...[
          const SizedBox(height: 16),
          _buildResult(),
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}
