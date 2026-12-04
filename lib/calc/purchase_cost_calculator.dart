/// 实际采购花费计算器 · 计算引擎
/// 输入各肥料实际购买的斤数 × 单价，算小计与总花费
library;

import 'npk_formula_calculator.dart' show PriceUnit, toJin;

class PurchaseCostResult {
  final double pfCost;     // 磷肥小计 元
  final double ureaCost;   // 尿素小计 元
  final double coatedCost; // 包膜尿素小计 元
  final double mopCost;    // 氯化钾小计 元
  final double totalCost;  // 总花费 元

  const PurchaseCostResult({
    required this.pfCost,
    required this.ureaCost,
    required this.coatedCost,
    required this.mopCost,
    required this.totalCost,
  });
}

PurchaseCostResult purchaseCostCalc({
  required PriceUnit priceUnit,
  required double pfJin,
  required double pfPrice,
  required double ureaJin,
  required double ureaPrice,
  required double coatedJin,
  required double coatedPrice,
  required double mopJin,
  required double mopPrice,
}) {
  final pfCost = pfJin * toJin(pfPrice, priceUnit);
  final ureaCost = ureaJin * toJin(ureaPrice, priceUnit);
  final coatedCost = coatedJin * toJin(coatedPrice, priceUnit);
  final mopCost = mopJin * toJin(mopPrice, priceUnit);
  return PurchaseCostResult(
    pfCost: pfCost,
    ureaCost: ureaCost,
    coatedCost: coatedCost,
    mopCost: mopCost,
    totalCost: pfCost + ureaCost + coatedCost + mopCost,
  );
}
