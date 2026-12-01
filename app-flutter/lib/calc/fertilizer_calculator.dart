/// 玉米肥料比例换算器 —— 纯计算引擎（无 UI 依赖）
///
/// 标准需求：每小亩 N : P₂O₅ : K₂O = 40 : 15 : 16（斤）
/// 流程：标准需求 − (底肥 + 已追肥) = 差额 → 差额 >0 补肥 / ≤0 提示超量
library;

import 'dart:math' as math;

enum AreaUnit { shang, daMu, xiaoMu }

class FertilizerResult {
  const FertilizerResult({
    required this.stdN,
    required this.stdP,
    required this.stdK,
    required this.baseN,
    required this.baseP,
    required this.baseK,
    required this.topN,
    required this.topP,
    required this.topK,
    required this.totalN,
    required this.totalP,
    required this.totalK,
    required this.gapN,
    required this.gapP,
    required this.gapK,
    required this.dap,
    required this.urea,
    required this.mop,
    required this.extraBags,
  });

  final double stdN, stdP, stdK; // 标准需求（纯养分，斤）
  final double baseN, baseP, baseK; // 底肥纯养分
  final double topN, topP, topK; // 已追肥纯养分
  final double totalN, totalP, totalK; // 现有合计
  final double gapN, gapP, gapK; // 差额（>0 缺，<0 超）
  final double dap; // 补磷酸二铵（斤）
  final double urea; // 补尿素（斤）
  final double mop; // 补氯化钾（斤）
  final int extraBags; // 不追肥需增加袋数
}

/// 肥料换算入口。
///
/// - [area] + [unit]：种植面积（晌 ×15 / 大亩 ×1.5 / 小亩 ×1 → 小亩数）
/// - [bagCount]/[bagWeight]：底肥袋数 / 每袋重量（斤，80 或 100）
/// - [baseN]/[baseP]/[baseK]：底肥 N/P₂O₅/K₂O 百分含量（如 26 表示 26%）
/// - [topN]/[topP]/[topK]：追肥 N/P₂O₅/K₂O 百分含量
/// - [topWeight]：追肥用量（斤）
FertilizerResult fertilizerCalc({
  required double area,
  required AreaUnit unit,
  required double bagCount,
  required double bagWeight,
  required double baseN,
  required double baseP,
  required double baseK,
  required double topN,
  required double topP,
  required double topK,
  required double topWeight,
}) {
  double mu;
  switch (unit) {
    case AreaUnit.shang:
      mu = area * 15;
      break;
    case AreaUnit.daMu:
      mu = area * 1.5;
      break;
    case AreaUnit.xiaoMu:
      mu = area;
      break;
  }

  final stdN = mu * 40, stdP = mu * 15, stdK = mu * 16;

  final bw = bagCount * bagWeight;
  final bN = bw * baseN / 100, bP = bw * baseP / 100, bK = bw * baseK / 100;
  final tN = topWeight * topN / 100, tP = topWeight * topP / 100, tK = topWeight * topK / 100;

  final totN = bN + tN, totP = bP + tP, totK = bK + tK;
  final gN = stdN - totN, gP = stdP - totP, gK = stdK - totK;

  // 补肥：磷酸二铵含磷 46%（带入氮 18% 从尿素扣）；尿素含氮 46%；氯化钾含钾 60%
  final dap = gP > 0 ? gP / 0.46 : 0.0;
  final urea = gN > 0 ? math.max(0.0, (gN - dap * 0.18) / 0.46) : 0.0;
  final mop = gK > 0 ? gK / 0.60 : 0.0;

  // 不追肥增袋：以最缺元素为基准，需补复合肥量 ÷ 袋重 取整
  final needN = (gN > 0 && baseN > 0) ? gN / (baseN / 100) : 0.0;
  final needP = (gP > 0 && baseP > 0) ? gP / (baseP / 100) : 0.0;
  final needK = (gK > 0 && baseK > 0) ? gK / (baseK / 100) : 0.0;
  final need = math.max(needN, math.max(needP, needK));
  final extraBags = need > 0 ? (need / bagWeight).ceil() : 0;

  return FertilizerResult(
    stdN: stdN,
    stdP: stdP,
    stdK: stdK,
    baseN: bN,
    baseP: bP,
    baseK: bK,
    topN: tN,
    topP: tP,
    topK: tK,
    totalN: totN,
    totalP: totP,
    totalK: totK,
    gapN: gN,
    gapP: gP,
    gapK: gK,
    dap: dap,
    urea: urea,
    mop: mop,
    extraBags: extraBags,
  );
}
