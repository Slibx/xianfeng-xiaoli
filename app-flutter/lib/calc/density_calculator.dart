/// 玉米种植密度计算器 —— 纯计算引擎（无 UI 依赖）
///
/// 公式：亩株数 = 亩面积 ÷ (平均行距 × 株距)
/// 面积口径：小亩 666.67 m²（与大亩 ×1.5、晌 ×15 联动）
library;

enum DensityMode { equal, wideNarrow, wideRidge }

enum CalcDirection { forward, reverse }

enum ReverseTarget { plant, row }

enum PlantUnit { cm, cun }

/// 1 寸 ≈ 3.3333 厘米
const double kCun = 3.3333;

/// 小亩面积 666.67 m² × 10000 cm²/m² = 6666700
const double kMuCm2 = 6666700.0;

/// 一带两行系数 = 2 × kMuCm2
const double kMuCm2X2 = 13333400.0;

double plantToCm(double value, PlantUnit unit) =>
    unit == PlantUnit.cun ? value * kCun : value;

class DensityResult {
  const DensityResult({
    required this.kind,
    this.density,
    this.avgRow,
    this.solvedCm,
    this.split = 40,
  });

  /// 'forward' 正算株数 / 'revPlant' 反算求株距 / 'revRow' 反算求行距（带距）
  final String kind;

  /// 正算：每小亩株数
  final double? density;

  /// 正算：平均行距 cm
  final double? avgRow;

  /// 反算：结果 cm（求株距=株距 cm；求行距=行距/带距 cm）
  final double? solvedCm;

  /// 反算求行距时的窄行距/垄上（拆宽窄用），默认 40
  final double split;
}

/// 密度计算入口。
///
/// 参数（单位：行距/株距均以 cm 或寸，见 [plantUnit]）：
/// - [row]：等行距=行距；大垄双行=大垄距（ridge）
/// - [wide]/[narrow]：宽窄行的宽行/窄行
/// - [plant]：株距（原单位，cm 或寸）
/// - [target]：目标密度（株/小亩），仅反算用
/// - [split]：反算求行距时拆宽窄的窄行距（宽窄行）/垄上双行距（大垄双行），默认 40
DensityResult densityCalc({
  required DensityMode mode,
  required CalcDirection direction,
  required ReverseTarget reverseTarget,
  required PlantUnit plantUnit,
  required double row,
  required double wide,
  required double narrow,
  required double plant,
  required double target,
  required double split,
}) {
  if (direction == CalcDirection.forward) {
    final s = plantToCm(plant, plantUnit);
    switch (mode) {
      case DensityMode.equal:
        final d = kMuCm2 / (row * s);
        return DensityResult(kind: 'forward', density: d, avgRow: row);
      case DensityMode.wideNarrow:
        final d = kMuCm2X2 / ((wide + narrow) * s);
        return DensityResult(kind: 'forward', density: d, avgRow: (wide + narrow) / 2);
      case DensityMode.wideRidge:
        final d = kMuCm2X2 / (row * s);
        return DensityResult(kind: 'forward', density: d, avgRow: row / 2);
    }
  }

  if (reverseTarget == ReverseTarget.plant) {
    double s;
    switch (mode) {
      case DensityMode.equal:
        s = kMuCm2 / (target * row);
        break;
      case DensityMode.wideNarrow:
        s = kMuCm2X2 / (target * (wide + narrow));
        break;
      case DensityMode.wideRidge:
        s = kMuCm2X2 / (target * row);
        break;
    }
    return DensityResult(kind: 'revPlant', solvedCm: s);
  }

  // reverseTarget == ReverseTarget.row（求行距 / 带距）
  final s = plantToCm(plant, plantUnit);
  double solved;
  switch (mode) {
    case DensityMode.equal:
      solved = kMuCm2 / (target * s);
      break;
    case DensityMode.wideNarrow:
    case DensityMode.wideRidge:
      solved = kMuCm2X2 / (target * s);
      break;
  }
  return DensityResult(kind: 'revRow', solvedCm: solved, split: split);
}
