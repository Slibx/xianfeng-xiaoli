import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets.dart';
import '../calc/density_calculator.dart';

class DensityPage extends StatefulWidget {
  const DensityPage({super.key});

  @override
  State<DensityPage> createState() => _DensityPageState();
}

class _DensityPageState extends State<DensityPage> {
  DensityMode _mode = DensityMode.equal;
  CalcDirection _direction = CalcDirection.forward;
  ReverseTarget _revTarget = ReverseTarget.plant;
  PlantUnit _plantUnit = PlantUnit.cm;

  final _rowC = TextEditingController(text: '60');
  final _wideC = TextEditingController(text: '80');
  final _narrowC = TextEditingController(text: '40');
  final _plantC = TextEditingController(text: '25');
  final _targetC = TextEditingController(text: '4500');

  DensityResult? _result;

  @override
  void dispose() {
    _rowC.dispose();
    _wideC.dispose();
    _narrowC.dispose();
    _plantC.dispose();
    _targetC.dispose();
    super.dispose();
  }

  double _num(String s, {double fallback = 0}) => double.tryParse(s.trim()) ?? fallback;

  void _setMode(DensityMode m) {
    setState(() {
      _mode = m;
      switch (m) {
        case DensityMode.equal:
          _rowC.text = '60';
          break;
        case DensityMode.wideNarrow:
          _wideC.text = '80';
          _narrowC.text = '40';
          break;
        case DensityMode.wideRidge:
          _rowC.text = '130';
          _narrowC.text = '40';
          break;
      }
      _result = null;
    });
  }

  void _togglePlantUnit(PlantUnit u) {
    if (u == _plantUnit) return;
    final v = _num(_plantC.text);
    if (_plantUnit == PlantUnit.cm && u == PlantUnit.cun) {
      _plantC.text = (v / kCun).toStringAsFixed(1);
    } else if (_plantUnit == PlantUnit.cun && u == PlantUnit.cm) {
      _plantC.text = (v * kCun).toStringAsFixed(1);
    }
    setState(() => _plantUnit = u);
  }

  void _calc() {
    final r = densityCalc(
      mode: _mode,
      direction: _direction,
      reverseTarget: _revTarget,
      plantUnit: _plantUnit,
      row: _num(_rowC.text),
      wide: _num(_wideC.text),
      narrow: _num(_narrowC.text),
      plant: _num(_plantC.text),
      target: _num(_targetC.text),
      split: _num(_narrowC.text, fallback: 40),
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

  /// 是否需要株距单位切换（正算 + 反算求行距需要输入株距）
  bool get _needsPlantUnit => _direction == CalcDirection.forward || _revTarget == ReverseTarget.row;

  List<Widget> _buildParams() {
    final children = <Widget>[];

    if (_direction == CalcDirection.forward) {
      switch (_mode) {
        case DensityMode.equal:
          children.add(_field(_rowC, '行距', 'cm'));
          break;
        case DensityMode.wideNarrow:
          children.add(_field(_wideC, '宽行距', 'cm'));
          children.add(_field(_narrowC, '窄行距', 'cm'));
          break;
        case DensityMode.wideRidge:
          children.add(_field(_rowC, '大垄距', 'cm'));
          break;
      }
      children.add(_field(_plantC, '株距', _plantUnit == PlantUnit.cm ? 'cm' : '寸'));
    } else if (_revTarget == ReverseTarget.plant) {
      switch (_mode) {
        case DensityMode.equal:
          children.add(_field(_rowC, '行距', 'cm'));
          break;
        case DensityMode.wideNarrow:
          children.add(_field(_wideC, '宽行距', 'cm'));
          children.add(_field(_narrowC, '窄行距', 'cm'));
          break;
        case DensityMode.wideRidge:
          children.add(_field(_rowC, '大垄距', 'cm'));
          break;
      }
      children.add(_field(_targetC, '目标密度', '株/亩'));
    } else {
      // 反算求行距/带距
      switch (_mode) {
        case DensityMode.equal:
          children.add(_field(_plantC, '株距', _plantUnit == PlantUnit.cm ? 'cm' : '寸'));
          break;
        case DensityMode.wideNarrow:
          children.add(_field(_narrowC, '窄行距', 'cm'));
          children.add(_field(_plantC, '株距', _plantUnit == PlantUnit.cm ? 'cm' : '寸'));
          break;
        case DensityMode.wideRidge:
          children.add(_field(_narrowC, '垄上双行距', 'cm'));
          children.add(_field(_plantC, '株距', _plantUnit == PlantUnit.cm ? 'cm' : '寸'));
          break;
      }
      children.add(_field(_targetC, '目标密度', '株/亩'));
    }

    return children;
  }

  Widget _buildResult() {
    final r = _result!;

    if (r.kind == 'forward') {
      final d = r.density!;
      return Column(
        children: [
          ResultBanner(
            title: '每小亩种植株数',
            value: d.round().toString(),
            unit: '株',
            subtitle: '平均行距 ${fmtNum(r.avgRow!)} cm',
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              children: [
                ResultRow(label: '每小亩（666.67㎡）', value: '${d.round()}', unit: '株'),
                ResultRow(label: '每大亩（1000㎡）', value: '${(d * 1.5).round()}', unit: '株'),
                ResultRow(label: '每公顷（10000㎡，=15小亩）', value: '${(d * 15).round()}', unit: '株'),
              ],
            ),
          ),
        ],
      );
    }

    if (r.kind == 'revPlant') {
      final cm = r.solvedCm!;
      return ResultBanner(
        title: '所需株距',
        value: fmtNum(cm),
        unit: 'cm',
        subtitle: '约 ${fmtNum(cm / kCun)} 寸',
      );
    }

    // revRow：求行距/带距
    final band = r.solvedCm!;
    if (_mode == DensityMode.equal) {
      return ResultBanner(title: '所需行距', value: fmtNum(band), unit: 'cm');
    }
    final wide = band - r.split;
    final isNarrow = _mode == DensityMode.wideNarrow;
    return ResultBanner(
      title: isNarrow ? '所需带距（宽 + 窄）' : '所需大垄距',
      value: fmtNum(band),
      unit: 'cm',
      subtitle: isNarrow
          ? '拆为 宽行 ${fmtNum(wide)} cm + 窄行 ${fmtNum(r.split)} cm'
          : '拆为 垄上 ${fmtNum(r.split)} cm + 垄间 ${fmtNum(wide)} cm',
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const FieldLabel('种植模式'),
        const SizedBox(height: 6),
        Segmented<DensityMode>(
          value: _mode,
          labels: const ['等行距垄作', '宽窄行', '大垄双行'],
          values: DensityMode.values,
          onChanged: _setMode,
        ),
        const SizedBox(height: 16),
        const FieldLabel('计算方式'),
        const SizedBox(height: 6),
        Segmented<CalcDirection>(
          value: _direction,
          labels: const ['正算种植株数', '反算行株距'],
          values: CalcDirection.values,
          onChanged: (d) => setState(() {
            _direction = d;
            _result = null;
          }),
        ),
        if (_direction == CalcDirection.reverse) ...[
          const SizedBox(height: 16),
          const FieldLabel('反算目标'),
          const SizedBox(height: 6),
          Segmented<ReverseTarget>(
            value: _revTarget,
            labels: const ['求株距', '求行距/带距'],
            values: ReverseTarget.values,
            onChanged: (t) => setState(() {
              _revTarget = t;
              _result = null;
            }),
          ),
        ],
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_needsPlantUnit) ...[
                const FieldLabel('株距单位'),
                const SizedBox(height: 6),
                Segmented<PlantUnit>(
                  value: _plantUnit,
                  labels: const ['厘米 cm', '寸'],
                  values: PlantUnit.values,
                  onChanged: _togglePlantUnit,
                ),
                const SizedBox(height: 12),
              ],
              ..._buildParams(),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: _calc, child: const Text('计算')),
        if (_result != null) ...[
          const SizedBox(height: 16),
          _buildResult(),
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}
