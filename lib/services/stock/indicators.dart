import 'dart:math' as math;

import '../../models/stock.dart';

class KdjResult {
  const KdjResult({
    this.k = const [],
    this.d = const [],
    this.j = const [],
    this.latestK,
    this.latestD,
    this.latestJ,
    this.goldenCross = false,
    this.deathCross = false,
    this.overbought = false,
    this.oversold = false,
  });

  final List<double> k;
  final List<double> d;
  final List<double> j;
  final double? latestK;
  final double? latestD;
  final double? latestJ;
  final bool goldenCross;
  final bool deathCross;
  final bool overbought;
  final bool oversold;

  bool get isEmpty => k.isEmpty;
}

class Indicators {
  Indicators._();

  static const overboughtThreshold = 80.0;
  static const oversoldThreshold = 20.0;

  static bool isGoldenCross(double prevK, double prevD, double k, double d) =>
      prevK <= prevD && k > d;

  static bool isDeathCross(double prevK, double prevD, double k, double d) =>
      prevK >= prevD && k < d;

  static KdjResult kdj(List<KlineBar> bars, {int period = 9}) {
    if (bars.isEmpty) return const KdjResult();

    final k = <double>[];
    final d = <double>[];
    final j = <double>[];
    var prevK = 50.0;
    var prevD = 50.0;

    for (var i = 0; i < bars.length; i++) {
      var high = bars[i].high;
      var low = bars[i].low;
      final start = math.max(0, i - period + 1);
      for (var t = start; t <= i; t++) {
        if (bars[t].high > high) high = bars[t].high;
        if (bars[t].low < low) low = bars[t].low;
      }
      final rsv = high == low
          ? 50.0
          : (bars[i].close - low) / (high - low) * 100;
      final curK = 2 / 3 * prevK + 1 / 3 * rsv;
      final curD = 2 / 3 * prevD + 1 / 3 * curK;
      final curJ = 3 * curK - 2 * curD;
      k.add(curK);
      d.add(curD);
      j.add(curJ);
      prevK = curK;
      prevD = curD;
    }

    final n = k.length;
    final latestK = k[n - 1];
    final latestD = d[n - 1];
    final latestJ = j[n - 1];

    return KdjResult(
      k: k,
      d: d,
      j: j,
      latestK: latestK,
      latestD: latestD,
      latestJ: latestJ,
      goldenCross: n >= 2 && isGoldenCross(k[n - 2], d[n - 2], latestK, latestD),
      deathCross: n >= 2 && isDeathCross(k[n - 2], d[n - 2], latestK, latestD),
      overbought: latestK >= overboughtThreshold,
      oversold: latestK <= oversoldThreshold,
    );
  }
}
