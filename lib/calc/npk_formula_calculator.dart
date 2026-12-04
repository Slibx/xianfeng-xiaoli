/// 化肥配比与价格计算器 · 计算引擎
/// 标准需求（斤/小亩）：N 40、P2O5 15、K2O 16
/// 算法：磷肥优先满足磷，磷肥带入的氮从尿素里扣；氮肥 = 普通尿素 + 包膜尿素（固定用量，从尿素扣）；钾用氯化钾
library;

/// 价格单位
enum PriceUnit { perJin, perTon }

/// 磷肥类型（含量不同）
enum PhosphateType { mapA, mapB, dap }

class NpkFormulaResult {
  final double pfAmount;      // 磷肥 斤/小亩
  final double ureaAmount;    // 普通尿素 斤/小亩
  final double coatedAmount;  // 包膜尿素 斤/小亩（= coatedHectare / 15）
  final double coatedHectare; // 包膜尿素 斤/公顷（输入值）
  final double mopAmount;     // 氯化钾 斤/小亩
  final double pfPerJin;      // 元/斤
  final double ureaPerJin;
  final double coatedPerJin;
  final double mopPerJin;
  final double pfCost;        // 元/公顷
  final double ureaCost;
  final double coatedCost;
  final double mopCost;
  final double totalCost;     // 元/公顷
  final double actualN;       // 斤/小亩（应=40）
  final double actualP;       // 斤/小亩（应=15）
  final double actualK;       // 斤/小亩（应=16）

  const NpkFormulaResult({
    required this.pfAmount,
    required this.ureaAmount,
    required this.coatedAmount,
    required this.coatedHectare,
    required this.mopAmount,
    required this.pfPerJin,
    required this.ureaPerJin,
    required this.coatedPerJin,
    required this.mopPerJin,
    required this.pfCost,
    required this.ureaCost,
    required this.coatedCost,
    required this.mopCost,
    required this.totalCost,
    required this.actualN,
    required this.actualP,
    required this.actualK,
  });
}

const double kUreaN = 0.46; // 尿素含 N 46%（普通尿素与包膜尿素氮含量一致，1:1 替换）
const double kMopK = 0.60;  // 氯化钾含 K2O 60%
const double kCoatedDefault = 135.6; // 包膜尿素默认用量 斤/公顷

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

/// 把价格统一换算成「元/斤」
double toJin(double price, PriceUnit unit) =>
    unit == PriceUnit.perTon ? price / 2000 : price;

NpkFormulaResult npkFormulaCalc({
  required PriceUnit priceUnit,
  required PhosphateType pfType,
  required double pfPrice,
  required double ureaPrice,
  required double coatedHectare, // 包膜尿素 斤/公顷
  required double coatedPrice,
  required double mopPrice,
}) {
  const stdN = 40.0;
  const stdP = 15.0;
  const stdK = 16.0;

  final pN = phosphateN(pfType);
  final pP = phosphateP(pfType);

  final pfAmount = stdP / pP;              // 磷肥量 斤/小亩
  final pfN = pfAmount * pN;               // 磷肥带入氮
  final ureaTotal = (stdN - pfN) / kUreaN; // 尿素总需求 斤/小亩
  final coatedAmount = coatedHectare / 15; // 包膜尿素 斤/小亩
  final ureaAmount = ureaTotal > coatedAmount ? ureaTotal - coatedAmount : 0.0;
  final mopAmount = stdK / kMopK;          // 氯化钾 斤/小亩

  final pfPerJin = toJin(pfPrice, priceUnit);
  final ureaPerJin = toJin(ureaPrice, priceUnit);
  final coatedPerJin = toJin(coatedPrice, priceUnit);
  final mopPerJin = toJin(mopPrice, priceUnit);

  // 费用（元/公顷）
  final pfCost = pfAmount * 15 * pfPerJin;
  final ureaCost = ureaAmount * 15 * ureaPerJin;
  final coatedCost = coatedHectare * coatedPerJin;
  final mopCost = mopAmount * 15 * mopPerJin;

  return NpkFormulaResult(
    pfAmount: pfAmount,
    ureaAmount: ureaAmount,
    coatedAmount: coatedAmount,
    coatedHectare: coatedHectare,
    mopAmount: mopAmount,
    pfPerJin: pfPerJin,
    ureaPerJin: ureaPerJin,
    coatedPerJin: coatedPerJin,
    mopPerJin: mopPerJin,
    pfCost: pfCost,
    ureaCost: ureaCost,
    coatedCost: coatedCost,
    mopCost: mopCost,
    totalCost: pfCost + ureaCost + coatedCost + mopCost,
    actualN: (ureaAmount + coatedAmount) * kUreaN + pfAmount * pN,
    actualP: pfAmount * pP,
    actualK: mopAmount * kMopK,
  );
}
