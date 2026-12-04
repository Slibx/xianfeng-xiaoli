import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets.dart';
import '../calc/npk_formula_calculator.dart';

class NpkFormulaPage extends StatefulWidget {
  const NpkFormulaPage({super.key});

  @override
  State<NpkFormulaPage> createState() => _NpkFormulaPageState();
}

class _NpkFormulaPageState extends State<NpkFormulaPage> {
  UreaType _ureaType = UreaType.big;
  PhosphateType _pfType = PhosphateType.dap;

  final _ureaBigC = TextEditingController(text: '2200');
  final _ureaMidC = TextEditingController(text: '2150');
  final _ureaCoatedC = TextEditingController(text: '2600');
  final _mapAC = TextEditingController(text: '4000');
  final _mapBC = TextEditingController(text: '4200');
  final _dapC = TextEditingController(text: '4200');
  final _mopC = TextEditingController(text: '3200');

  NpkFormulaResult? _result;

  @override
  void dispose() {
    _ureaBigC.dispose();
    _ureaMidC.dispose();
    _ureaCoatedC.dispose();
    _mapAC.dispose();
    _mapBC.dispose();
    _dapC.dispose();
    _mopC.dispose();
    super.dispose();
  }

  double _num(TextEditingController c, {double fallback = 0}) =>
      double.tryParse(c.text.trim()) ?? fallback;

  String get _ureaLabel => switch (_ureaType) {
        UreaType.big => '大颗粒尿素',
        UreaType.mid => '中颗粒尿素',
        UreaType.coated => '包膜控氮尿素',
      };

  double get _ureaPrice => switch (_ureaType) {
        UreaType.big => _num(_ureaBigC),
        UreaType.mid => _num(_ureaMidC),
        UreaType.coated => _num(_ureaCoatedC),
      };

  String get _pfLabel => switch (_pfType) {
        PhosphateType.mapA => '磷酸一铵 15-42',
        PhosphateType.mapB => '磷酸一铵 11-52',
        PhosphateType.dap => '磷酸二铵 18-46',
      };

  double get _pfPrice => switch (_pfType) {
        PhosphateType.mapA => _num(_mapAC),
        PhosphateType.mapB => _num(_mapBC),
        PhosphateType.dap => _num(_dapC),
      };

  void _calc() {
    final r = npkFormulaCalc(
      ureaPrice: _ureaPrice,
      pfType: _pfType,
      pfPrice: _pfPrice,
      mopPrice: _num(_mopC),
    );
    setState(() => _result = r);
  }

  Widget _priceField(TextEditingController c, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: FieldLabel(label),
          ),
          TextField(
            controller: c,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(suffixText: '元/吨'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const FieldLabel('尿素类型（含量均 46%）'),
        const SizedBox(height: 6),
        Segmented<UreaType>(
          value: _ureaType,
          labels: const ['大颗粒', '中颗粒', '包膜控氮'],
          values: UreaType.values,
          onChanged: (u) => setState(() {
            _ureaType = u;
            _result = null;
          }),
        ),
        const SizedBox(height: 16),
        _priceField(_ureaBigC, '大颗粒尿素价'),
        _priceField(_ureaMidC, '中颗粒尿素价'),
        _priceField(_ureaCoatedC, '包膜控氮尿素价'),
        const SizedBox(height: 8),
        const FieldLabel('磷肥类型'),
        const SizedBox(height: 6),
        Segmented<PhosphateType>(
          value: _pfType,
          labels: const ['一铵 15-42', '一铵 11-52', '二铵 18-46'],
          values: PhosphateType.values,
          onChanged: (p) => setState(() {
            _pfType = p;
            _result = null;
          }),
        ),
        const SizedBox(height: 16),
        _priceField(_mapAC, '磷酸一铵 15-42 价'),
        _priceField(_mapBC, '磷酸一铵 11-52 价'),
        _priceField(_dapC, '磷酸二铵 18-46 价'),
        _priceField(_mopC, '氯化钾价（含 K₂O 60%）'),
        const SizedBox(height: 8),
        ElevatedButton(onPressed: _calc, child: const Text('计算')),
        if (_result != null) ...[
          const SizedBox(height: 16),
          _buildResult(),
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildResult() {
    final r = _result!;
    return Column(
      children: [
        ResultBanner(
          title: '每小亩肥料成本',
          value: fmtNum(r.totalCost, digits: 2),
          unit: '元',
          subtitle: '${_ureaLabel} + ${_pfLabel} + 氯化钾',
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            children: [
              ResultRow(
                label: '${_ureaLabel}',
                value: fmtNum(r.ureaAmount, digits: 1),
                unit: '斤/小亩',
              ),
              ResultRow(
                label: _pfLabel,
                value: fmtNum(r.pfAmount, digits: 1),
                unit: '斤/小亩',
              ),
              ResultRow(
                label: '氯化钾',
                value: fmtNum(r.mopAmount, digits: 1),
                unit: '斤/小亩',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            children: [
              ResultRow(
                label: '${_ureaLabel} / 公顷',
                value: fmtNum(r.ureaAmount * 15, digits: 1),
                unit: '斤（约 ${fmtNum(r.ureaAmount * 15 / 2, digits: 1)} 公斤）',
              ),
              ResultRow(
                label: '${_pfLabel} / 公顷',
                value: fmtNum(r.pfAmount * 15, digits: 1),
                unit: '斤（约 ${fmtNum(r.pfAmount * 15 / 2, digits: 1)} 公斤）',
              ),
              ResultRow(
                label: '氯化钾 / 公顷',
                value: fmtNum(r.mopAmount * 15, digits: 1),
                unit: '斤（约 ${fmtNum(r.mopAmount * 15 / 2, digits: 1)} 公斤）',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            children: [
              ResultRow(
                label: '${_ureaLabel} 报价',
                value: fmtNum(r.ureaPerJin, digits: 2),
                unit: '元/斤',
              ),
              ResultRow(
                label: '${_pfLabel} 报价',
                value: fmtNum(r.pfPerJin, digits: 2),
                unit: '元/斤',
              ),
              ResultRow(
                label: '氯化钾 报价',
                value: fmtNum(r.mopPerJin, digits: 2),
                unit: '元/斤',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            children: [
              ResultRow(
                label: '${_ureaLabel} 小计',
                value: fmtNum(r.ureaCost * 15, digits: 2),
                unit: '元/公顷',
              ),
              ResultRow(
                label: '${_pfLabel} 小计',
                value: fmtNum(r.pfCost * 15, digits: 2),
                unit: '元/公顷',
              ),
              ResultRow(
                label: '氯化钾 小计',
                value: fmtNum(r.mopCost * 15, digits: 2),
                unit: '元/公顷',
              ),
              const Divider(),
              ResultRow(
                label: '每公顷合计',
                value: fmtNum(r.totalCost * 15, digits: 2),
                unit: '元',
                valueColor: AppColors.green,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            children: [
              ResultRow(
                label: '含氮（尿素氮 + 磷肥氮）',
                value: fmtNum(r.actualN, digits: 1),
                unit: '斤/小亩',
              ),
              ResultRow(
                label: '含磷 P₂O₅',
                value: fmtNum(r.actualP, digits: 1),
                unit: '斤/小亩',
              ),
              ResultRow(
                label: '含钾 K₂O',
                value: fmtNum(r.actualK, digits: 1),
                unit: '斤/小亩',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
