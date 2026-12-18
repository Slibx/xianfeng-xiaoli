import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets.dart';
import '../calc/fertilizer_calculator.dart';

class FertilizerPage extends StatefulWidget {
  const FertilizerPage({super.key});

  @override
  State<FertilizerPage> createState() => _FertilizerPageState();
}

class _FertilizerPageState extends State<FertilizerPage> {
  AreaUnit _unit = AreaUnit.shang;
  double _bagWeight = 80;
  bool _hasTop = false;

  final _areaC = TextEditingController(text: '1');
  final _bagCountC = TextEditingController(text: '25');
  final _baseNC = TextEditingController(text: '26');
  final _basePC = TextEditingController(text: '10');
  final _baseKC = TextEditingController(text: '12');
  final _topNC = TextEditingController(text: '46');
  final _topPC = TextEditingController(text: '0');
  final _topKC = TextEditingController(text: '0');
  final _topWeightC = TextEditingController(text: '50');

  FertilizerResult? _result;

  @override
  void dispose() {
    _areaC.dispose();
    _bagCountC.dispose();
    _baseNC.dispose();
    _basePC.dispose();
    _baseKC.dispose();
    _topNC.dispose();
    _topPC.dispose();
    _topKC.dispose();
    _topWeightC.dispose();
    super.dispose();
  }

  double _num(String s) => double.tryParse(s.trim()) ?? 0;

  void _calc() {
    final r = fertilizerCalc(
      area: _num(_areaC.text),
      unit: _unit,
      bagCount: _num(_bagCountC.text),
      bagWeight: _bagWeight,
      baseN: _num(_baseNC.text),
      baseP: _num(_basePC.text),
      baseK: _num(_baseKC.text),
      topN: _hasTop ? _num(_topNC.text) : 0,
      topP: _hasTop ? _num(_topPC.text) : 0,
      topK: _hasTop ? _num(_topKC.text) : 0,
      topWeight: _hasTop ? _num(_topWeightC.text) : 0,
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

  /// 差额三行（缺=红 / 超=绿 / 正好=灰）
  Widget _gapRow(String label, double gap) {
    final p = pal(context);
    final Color color;
    final String text;
    if (gap > 0.001) {
      color = p.red;
      text = '还缺 ${fmtNum(gap)} 斤，需补';
    } else if (gap < -0.001) {
      color = p.greenDark;
      text = '多了 ${fmtNum(gap.abs())} 斤，不用补';
    } else {
      color = p.muted;
      text = '正好，不用补';
    }
    return ResultRow(label: label, value: text, valueColor: color);
  }

  Widget _buildResult() {
    final r = _result!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ResultBanner(
          title: '标准需求（纯养分）',
          value: '${fmtNum(r.stdN)} : ${fmtNum(r.stdP)} : ${fmtNum(r.stdK)}',
          unit: '斤 N:P:K',
          subtitle: '每小亩 40:15:16 斤',
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FieldLabel('现有肥料（纯养分）'),
              const SizedBox(height: 8),
              ResultRow(label: '底肥', value: '${fmtNum(r.baseN)} : ${fmtNum(r.baseP)} : ${fmtNum(r.baseK)}', unit: '斤'),
              if (_hasTop)
                ResultRow(label: '已追肥', value: '${fmtNum(r.topN)} : ${fmtNum(r.topP)} : ${fmtNum(r.topK)}', unit: '斤'),
              const Divider(height: 16),
              ResultRow(label: '合计', value: '${fmtNum(r.totalN)} : ${fmtNum(r.totalP)} : ${fmtNum(r.totalK)}', unit: '斤'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FieldLabel('差额（还差 / 已超）'),
              const SizedBox(height: 8),
              _gapRow('氮 N', r.gapN),
              _gapRow('磷 P₂O₅', r.gapP),
              _gapRow('钾 K₂O', r.gapK),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FieldLabel('追肥补充方案'),
              const SizedBox(height: 8),
              ResultRow(label: '尿素（含氮 46%）', value: fmtNum(r.urea), unit: '斤'),
              ResultRow(label: '磷酸二铵（含磷 46%）', value: fmtNum(r.dap), unit: '斤'),
              ResultRow(label: '氯化钾（含钾 60%）', value: fmtNum(r.mop), unit: '斤'),
              const Divider(height: 16),
              ResultRow(label: '不追肥需增复合肥', value: '${r.extraBags}', unit: '袋'),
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
              const FieldLabel('种植面积'),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _areaC,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(hintText: '面积'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: Segmented<AreaUnit>(
                      value: _unit,
                      labels: const ['晌', '大亩', '小亩'],
                      values: AreaUnit.values,
                      onChanged: (u) => setState(() {
                        _unit = u;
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
              const FieldLabel('底肥（复合肥）配比'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _field(_baseNC, '氮 N', '%')),
                  const SizedBox(width: 12),
                  Expanded(child: _field(_basePC, '磷 P₂O₅', '%')),
                  const SizedBox(width: 12),
                  Expanded(child: _field(_baseKC, '钾 K₂O', '%')),
                ],
              ),
              const FieldLabel('每袋重量'),
              const SizedBox(height: 6),
              Segmented<double>(
                value: _bagWeight,
                labels: const ['80 斤/袋', '100 斤/袋'],
                values: const [80.0, 100.0],
                onChanged: (w) => setState(() {
                  _bagWeight = w;
                  _result = null;
                }),
              ),
              const SizedBox(height: 12),
              _field(_bagCountC, '底肥袋数', '袋'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () => setState(() => _hasTop = !_hasTop),
                child: Row(
                  children: [
                    Text('已追肥（可选）',
                        style: TextStyle(color: pal(context).ink, fontSize: 15, fontWeight: FontWeight.w600)),
                    const Spacer(),
                    Icon(_hasTop ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                        color: pal(context).muted),
                  ],
                ),
              ),
              if (_hasTop) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _field(_topNC, '追肥氮 N', '%')),
                    const SizedBox(width: 12),
                    Expanded(child: _field(_topPC, '追肥磷 P₂O₅', '%')),
                    const SizedBox(width: 12),
                    Expanded(child: _field(_topKC, '追肥钾 K₂O', '%')),
                  ],
                ),
                _field(_topWeightC, '追肥用量', '斤'),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: _calc, child: const Text('开始换算')),
        if (_result != null) ...[
          const SizedBox(height: 16),
          _buildResult(),
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}
