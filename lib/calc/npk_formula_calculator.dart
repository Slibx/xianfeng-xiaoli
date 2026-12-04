/// 化肥配比与价格计算器 · 计算引擎
/// 标准需求（斤/小亩）：N 40、P2O5 15、K2O 16
/// 算法：磷肥优先满足磷，磷肥带入的氮从尿素里扣，尿素补剩余氮；钾用氯化钾
library;

/// 尿素类型（含量均为 N 46%）
enum UreaType { big, mid, coated }

/// 磷肥类型（含量不同）
enum PhosphateType { mapA, mapB, dap }

class NpkFormulaResult {
  final double ureaAmount; // 尿素 斤/小亩
  final double pfAmount;   // 磷肥 斤/小亩
  final double mopAmount;  // 氯化钾 斤/小亩
  final double ureaPerJin; // 元/斤
  final double pfPerJin;
  final double mopPerJin;
  final double ureaCost;   // 元/小亩
  final double pfCost;
  final double mopCost;
  final double totalCost;  // 元/小亩
  final double actualN;    // 斤/小亩（应=40）
  final double actualP;    // 斤/小亩（应=15）
  final double actualK;    // 斤/小亩（应=16）

  const NpkFormulaResult({
    required this.ureaAmount,
    required this.pfAmount,
    required this.mopAmount,
    required this.ureaPerJin,
    required this.pfPerJin,
    required this.mopPerJin,
    required this.ureaCost,
    required this.pfCost,
    required this.mopCost,
    required this.totalCost,
    required this.actualN,
    required this.actualP,
    required this.actualK,
  });
}

const double kUreaN = 0.46; // 尿素含 N 46%
const double kMopK = 0.60;  // 氯化钾含 K2O 60%

double phosphateN(PhosphateType t) {
  switch (t) {
    case PhosphateType.mapA:
      return 0.15; // 一铵 A：N15%
    case PhosphateType.mapB:
      return 0.11; // 一铵 B：N11%
    case PhosphateType.dap:
      return 0.18; // 二铵：N18%
  }
}

double phosphateP(PhosphateType t) {
  switch (t) {
    case PhosphateType.mapA:
      return 0.42; // 一铵 A：P2O5 42%
    case PhosphateType.mapB:
      return 0.52; // 一铵 B：P2O5 52%
    case PhosphateType.dap:
      return 0.46; // 二铵：P2O5 46%
  }
}

NpkFormulaResult npkFormulaCalc({
  required double ureaPrice, // 元/吨
  required PhosphateType pfType,
  required double pfPrice, // 元/吨
  required double mopPrice, // 元/吨
}) {
  const stdN = 40.0;
  const stdP = 15.0;
  const stdK = 16.0;

  final pN = phosphateN(pfType);
  final pP = phosphateP(pfType);

  final pfAmount = stdP / pP;               // 磷肥量 斤/小亩
  final pfN = pfAmount * pN;                // 磷肥带入氮
  final ureaAmount = (stdN - pfN) / kUreaN; // 尿素量 斤/小亩
  final mopAmount = stdK / kMopK;           // 氯化钾量 斤/小亩

  final ureaPerJin = ureaPrice / 2000; // 元/斤
  final pfPerJin = pfPrice / 2000;
  final mopPerJin = mopPrice / 2000;

  final ureaCost = ureaAmount * ureaPerJin; // 元/小亩
  final pfCost = pfAmount * pfPerJin;
  final mopCost = mopAmount * mopPerJin;

  return NpkFormulaResult(
    ureaAmount: ureaAmount,
    pfAmount: pfAmount,
    mopAmount: mopAmount,
    ureaPerJin: ureaPerJin,
    pfPerJin: pfPerJin,
    mopPerJin: mopPerJin,
    ureaCost: ureaCost,
    pfCost: pfCost,
    mopCost: mopCost,
    totalCost: ureaCost + pfCost + mopCost,
    actualN: ureaAmount * kUreaN + pfAmount * pN,
    actualP: pfAmount * pP,
    actualK: mopAmount * kMopK,
  );
}
