/// 粮食水分折重 + 价格计算 —— 纯计算引擎（无 UI 依赖）
///
/// 核心：干物质重量不变。
///   折合重 = 实际重 × (100 − 实际水分) ÷ (100 − 目标水分)
/// 计价基准可切换：按「折合重」或「实际重」。
/// 价格：正向（输入单价算总价）/ 反向（输入总价反推单价）。
library;

enum WeightUnit { jin, ton } // 斤 / 吨
enum PriceUnit { perTon, perJin } // 每吨 / 每斤
enum PricingBase { dry, raw } // 按折合重 / 按实际重
enum CalcMode { forward, reverse } // 算总价 / 算单价

class GrainResult {
  const GrainResult({
    required this.actualJin,
    required this.actualTon,
    required this.dryJin,
    required this.dryTon,
    required this.pricingJin,
    required this.pricingTon,
    required this.totalPrice,
    required this.pricePerJin,
    required this.pricePerTon,
  });

  final double actualJin, actualTon; // 实际重量
  final double dryJin, dryTon; // 折合到目标水分的重量
  final double pricingJin, pricingTon; // 计价重量
  final double totalPrice; // 总价（元）
  final double pricePerJin; // 每斤价（元）
  final double pricePerTon; // 每吨价（元）
}

/// 粮食水分/价格计算入口。
///
/// - [weight] + [weightUnit]：实际重量（斤 或 吨）
/// - [actualMoisture]：实际水分 %（如 20 表示 20%）
/// - [targetMoisture]：目标/标准水分 %（默认 14）
/// - [base]：计价基准（dry=折合重 / raw=实际重）
/// - [mode]：正向（输入单价算总价）/ 反向（输入总价算单价）
/// - [price]：正向=单价数值；反向=总价数值
/// - [priceUnit]：单价单位（每吨/每斤），仅正向用
GrainResult grainCalc({
  required double weight,
  required WeightUnit weightUnit,
  required double actualMoisture,
  required double targetMoisture,
  required PricingBase base,
  required CalcMode mode,
  required double price,
  required PriceUnit priceUnit,
}) {
  const tonToJin = 2000.0;

  // 实际重量统一转斤
  final actualJin = weightUnit == WeightUnit.ton ? weight * tonToJin : weight;
  final actualTon = actualJin / tonToJin;

  // 折合重（干物质不变）；目标水分接近 100 会除零，做保护
  final safeTarget = targetMoisture >= 99.99 ? 99.99 : targetMoisture;
  final dryJin = actualJin * (100 - actualMoisture) / (100 - safeTarget);
  final dryTon = dryJin / tonToJin;

  // 计价重量
  final pricingJin = base == PricingBase.dry ? dryJin : actualJin;
  final pricingTon = pricingJin / tonToJin;

  // 价格
  double totalPrice;
  double pricePerJin;
  if (mode == CalcMode.forward) {
    // 输入单价 → 先转成每斤价，再乘计价重量
    pricePerJin = priceUnit == PriceUnit.perTon ? price / tonToJin : price;
    totalPrice = pricingJin * pricePerJin;
  } else {
    // 输入总价 → 反推单价
    totalPrice = price;
    pricePerJin = pricingJin > 0 ? totalPrice / pricingJin : 0;
  }
  final pricePerTon = pricePerJin * tonToJin;

  return GrainResult(
    actualJin: actualJin,
    actualTon: actualTon,
    dryJin: dryJin,
    dryTon: dryTon,
    pricingJin: pricingJin,
    pricingTon: pricingTon,
    totalPrice: totalPrice,
    pricePerJin: pricePerJin,
    pricePerTon: pricePerTon,
  );
}
