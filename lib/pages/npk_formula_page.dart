import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets.dart';
import '../calc/npk_formula_calculator.dart';
import '../calc/purchase_cost_calculator.dart';

class NpkFormulaPage extends StatefulWidget {
  const NpkFormulaPage({super.key});
  @override
  State<NpkFormulaPage> createState() => _NpkFormulaPageState();
}

enum _Mode { formula, cost }

class _NpkFormulaPageState extends State<NpkFormulaPage> {
  _Mode _mode = _Mode.formula;
  PriceUnit _priceUnit = PriceUnit.perJin;
  PhosphateType _pfType = PhosphateType.dap;

  // 配比模式
  final _mapAC = TextEditingController(text: '1.925');
  final _mapBC = TextEditingController(text: '2.1');
  final _dapC = TextEditingController(text: '2.2');
  final _ureaC = TextEditingController(text: '1.1');
  final _coatedHectareC = TextEditingController(text: '135.6');
  final _coatedPriceC = TextEditingController(text: '1.3');
  final _mopC = TextEditingController(text: '1.45');

  // 花费模式
  final _cPfJin = TextEditingController(text: '500');
  final _cPfPrice = TextEditingController(text: '2.2');
  final _cUreaJin = TextEditingController(text: '1000');
  final _cUreaPrice = TextEditingController(text: '1.1');
  final _cCoatedJin = TextEditingController(text: '140');
  final _cCoatedPrice = TextEditingController(text: '1.3');
  final _cMopJin = TextEditingController(text: '400');
  final _cMopPrice = TextEditingController(text: '1.45');

  NpkFormulaResult? _result;
  PurchaseCostResult? _costResult;

  List<TextEditingController> get _allControllers => [
        _mapAC, _mapBC, _dapC, _ureaC, _coatedHectareC, _coatedPriceC, _mopC,
        _cPfJin, _cPfPrice, _cUreaJin, _cUreaPrice, _cCoatedJin, _cCoatedPrice, _cMopJin, _cMopPrice,
      ];

  List<TextEditingController> get _priceControllers => [
        _mapAC, _mapBC, _dapC, _ureaC, _coatedPriceC, _mopC,
        _cPfPrice, _cUreaPrice, _cCoatedPrice, _cMopPrice,
      ];

  @override
  void dispose() {
    for (final c in _allControllers) {
      c.dispose();
    }
    super.dispose();
  }

  String get _unitLabel => _priceUnit == PriceUnit.perJin ? '元/斤' : '元/吨';

  double _d(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;

  void _switchUnit(PriceUnit unit) {
    if (unit == _priceUnit) return;
    final toTon = unit == PriceUnit.perTon;
    for (final c in _priceControllers) {
      final v = double.tryParse(c.text.trim());
      if (v == null) continue;
      c.text = fmtNum(toTon ? v * 2000 : v / 2000, digits: 4);
    }
    setState(() => _priceUnit = unit);
  }

  double _pfPriceFor(PhosphateType t) => switch (t) {
        PhosphateType.mapA => _d(_mapAC),
        PhosphateType.mapB => _d(_mapBC),
        PhosphateType.dap => _d(_dapC),
      };

  void _calc() {
    setState(() {
      if (_mode == _Mode.formula) {
        _result = npkFormulaCalc(
          priceUnit: _priceUnit,
          pfType: _pfType,
          pfPrice: _pfPriceFor(_pfType),
          ureaPrice: _d(_ureaC),
          coatedHectare: _d(_coatedHectareC),
          coatedPrice: _d(_coatedPriceC),
          mopPrice: _d(_mopC),
        );
      } else {
        _costResult = purchaseCostCalc(
          priceUnit: _priceUnit,
          pfJin: _d(_cPfJin),
          pfPrice: _d(_cPfPrice),
          ureaJin: _d(_cUreaJin),
          ureaPrice: _d(_cUreaPrice),
          coatedJin: _d(_cCoatedJin),
          coatedPrice: _d(_cCoatedPrice),
          mopJin: _d(_cMopJin),
          mopPrice: _d(_cMopPrice),
        );
      }
    });
  }

  String _round10(double v) => '${(v / 10).round() * 10}';

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Segmented<_Mode>(
          value: _mode,
          labels: const ['配比计算', '花费计算'],
          values: const [_Mode.formula, _Mode.cost],
          onChanged: (v) => setState(() => _mode = v),
        ),
        const SizedBox(height: 12),
        Segmented<PriceUnit>(
          value: _priceUnit,
          labels: const ['元/斤', '元/吨'],
          values: const [PriceUnit.perJin, PriceUnit.perTon],
          onChanged: _switchUnit,
        ),
        const SizedBox(height: 12),
        ...(_mode == _Mode.formula ? _buildFormulaInputs() : _buildCostInputs()),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: _calc,
          child: Text(_mode == _Mode.formula ? '开始配比计算' : '计算总花费'),
        ),
        const SizedBox(height: 16),
        ...(_mode == _Mode.formula ? _buildFormulaResults() : _buildCostResults()),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _field(String label, TextEditingController c, String suffix) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label),
        const SizedBox(height: 6),
        TextField(
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(suffixText: suffix),
        ),
      ],
    );
  }

  List<Widget> _buildFormulaInputs() {
    return [
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FieldLabel('磷肥类型'),
            const SizedBox(height: 8),
            Segmented<PhosphateType>(
              value: _pfType,
              labels: const ['一铵 15-42', '一铵 11-52', '二铵 18-46'],
              values: const [PhosphateType.mapA, PhosphateType.mapB, PhosphateType.dap],
              onChanged: (v) => setState(() => _pfType = v),
            ),
            const SizedBox(height: 14),
            _field('磷酸一铵 15-42 价格', _mapAC, _unitLabel),
            const SizedBox(height: 12),
            _field('磷酸一铵 11-52 价格', _mapBC, _unitLabel),
            const SizedBox(height: 12),
            _field('磷酸二铵 18-46 价格', _dapC, _unitLabel),
          ],
        ),
      ),
      const SizedBox(height: 12),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _field('普通尿素 价格（含氮 46%）', _ureaC, _unitLabel),
            const SizedBox(height: 12),
            _field('包膜尿素 用量', _coatedHectareC, '斤/公顷'),
            const SizedBox(height: 12),
            _field('包膜尿素 价格', _coatedPriceC, _unitLabel),
          ],
        ),
      ),
      const SizedBox(height: 12),
      AppCard(child: _field('氯化钾 价格（含 K₂O 60%）', _mopC, _unitLabel)),
    ];
  }

  List<Widget> _buildCostInputs() {
    return [
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _field('磷肥 数量', _cPfJin, '斤'),
            const SizedBox(height: 12),
            _field('磷肥 单价', _cPfPrice, _unitLabel),
            const SizedBox(height: 16),
            _field('尿素 数量', _cUreaJin, '斤'),
            const SizedBox(height: 12),
            _field('尿素 单价', _cUreaPrice, _unitLabel),
            const SizedBox(height: 16),
            _field('包膜尿素 数量', _cCoatedJin, '斤'),
            const SizedBox(height: 12),
            _field('包膜尿素 单价', _cCoatedPrice, _unitLabel),
            const SizedBox(height: 16),
            _field('氯化钾 数量', _cMopJin, '斤'),
            const SizedBox(height: 12),
            _field('氯化钾 单价', _cMopPrice, _unitLabel),
          ],
        ),
      ),
    ];
  }

  List<Widget> _buildFormulaResults() {
    final r = _result;
    if (r == null) return const [];
    final p = pal(context);
    return [
      ResultBanner(
        title: '每公顷总成本',
        value: fmtNum(r.totalCost, digits: 2),
        unit: '元',
        subtitle: '标准 N40 · P₂O₅15 · K₂O16 斤/小亩',
      ),
      const SizedBox(height: 12),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FieldLabel('需求量（斤/小亩）'),
            const SizedBox(height: 6),
            ResultRow(label: '磷肥', value: fmtNum(r.pfAmount, digits: 2)),
            ResultRow(label: '普通尿素', value: fmtNum(r.ureaAmount, digits: 2)),
            ResultRow(label: '包膜尿素', value: fmtNum(r.coatedAmount, digits: 2)),
            ResultRow(label: '氯化钾', value: fmtNum(r.mopAmount, digits: 2)),
          ],
        ),
      ),
      const SizedBox(height: 12),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FieldLabel('需求量（斤/公顷）'),
            const SizedBox(height: 6),
            ResultRow(label: '磷肥', value: fmtNum(r.pfAmount * 15, digits: 1)),
            ResultRow(label: '普通尿素', value: fmtNum(r.ureaAmount * 15, digits: 1)),
            ResultRow(label: '包膜尿素', value: fmtNum(r.coatedHectare, digits: 1)),
            ResultRow(label: '氯化钾', value: fmtNum(r.mopAmount * 15, digits: 1)),
          ],
        ),
      ),
      const SizedBox(height: 12),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FieldLabel('报价（元/斤）'),
            const SizedBox(height: 6),
            ResultRow(label: '磷肥', value: fmtNum(r.pfPerJin, digits: 3)),
            ResultRow(label: '普通尿素', value: fmtNum(r.ureaPerJin, digits: 3)),
            ResultRow(label: '包膜尿素', value: fmtNum(r.coatedPerJin, digits: 3)),
            ResultRow(label: '氯化钾', value: fmtNum(r.mopPerJin, digits: 3)),
          ],
        ),
      ),
      const SizedBox(height: 12),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FieldLabel('费用小计（元/公顷）'),
            const SizedBox(height: 6),
            ResultRow(label: '磷肥', value: fmtNum(r.pfCost, digits: 2)),
            ResultRow(label: '普通尿素', value: fmtNum(r.ureaCost, digits: 2)),
            ResultRow(label: '包膜尿素', value: fmtNum(r.coatedCost, digits: 2)),
            ResultRow(label: '氯化钾', value: fmtNum(r.mopCost, digits: 2)),
            const Divider(),
            ResultRow(label: '合计', value: fmtNum(r.totalCost, digits: 2), valueColor: p.greenDark),
          ],
        ),
      ),
      const SizedBox(height: 12),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FieldLabel('实际养分（斤/小亩）'),
            const SizedBox(height: 6),
            ResultRow(label: '氮 N', value: fmtNum(r.actualN, digits: 2)),
            ResultRow(label: '磷 P₂O₅', value: fmtNum(r.actualP, digits: 2)),
            ResultRow(label: '钾 K₂O', value: fmtNum(r.actualK, digits: 2)),
          ],
        ),
      ),
      const SizedBox(height: 12),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FieldLabel('购买建议（公顷，四舍五入到 10 斤）'),
            const SizedBox(height: 6),
            ResultRow(label: '磷肥', value: '约 ${_round10(r.pfAmount * 15)} 斤'),
            ResultRow(label: '普通尿素', value: '约 ${_round10(r.ureaAmount * 15)} 斤'),
            ResultRow(label: '包膜尿素', value: '约 ${_round10(r.coatedHectare)} 斤'),
            ResultRow(label: '氯化钾', value: '约 ${_round10(r.mopAmount * 15)} 斤'),
          ],
        ),
      ),
    ];
  }

  List<Widget> _buildCostResults() {
    final r = _costResult;
    if (r == null) return const [];
    final p = pal(context);
    return [
      ResultBanner(title: '总花费', value: fmtNum(r.totalCost, digits: 2), unit: '元'),
      const SizedBox(height: 12),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FieldLabel('小计（元）'),
            const SizedBox(height: 6),
            ResultRow(label: '磷肥', value: fmtNum(r.pfCost, digits: 2)),
            ResultRow(label: '尿素', value: fmtNum(r.ureaCost, digits: 2)),
            ResultRow(label: '包膜尿素', value: fmtNum(r.coatedCost, digits: 2)),
            ResultRow(label: '氯化钾', value: fmtNum(r.mopCost, digits: 2)),
            const Divider(),
            ResultRow(label: '合计', value: fmtNum(r.totalCost, digits: 2), valueColor: p.greenDark),
          ],
        ),
      ),
    ];
  }
}
