import 'package:flutter_test/flutter_test.dart';
import 'package:lew_club/models/stock.dart';
import 'package:lew_club/services/stock/indicators.dart';

List<KlineBar> _trend({required bool up, int n = 30}) {
  return List.generate(n, (i) {
    final close = up ? 10.0 + i * 0.5 : 100.0 - i * 0.5;
    final high = close + 0.5;
    final low = close - 0.5;
    final open = up ? close - 0.2 : close + 0.2;
    return KlineBar(
      date: 'd$i',
      open: open,
      close: close,
      high: high,
      low: low,
      volume: 1000,
    );
  });
}

void main() {
  test('empty bars -> empty result', () {
    final r = Indicators.kdj(const []);
    expect(r.isEmpty, isTrue);
  });

  test('uptrend -> K above D and overbought', () {
    final r = Indicators.kdj(_trend(up: true));
    expect(r.latestK, isNotNull);
    expect(r.latestK, greaterThan(r.latestD!));
    expect(r.overbought, isTrue);
  });

  test('downtrend -> K below D and oversold', () {
    final r = Indicators.kdj(_trend(up: false));
    expect(r.latestK, lessThan(r.latestD!));
    expect(r.oversold, isTrue);
  });

  test('K and D stay within 0..100', () {
    final r = Indicators.kdj(_trend(up: true));
    for (final v in [...r.k, ...r.d]) {
      expect(v, inInclusiveRange(0, 100));
    }
  });

  test('golden/death cross helpers', () {
    expect(Indicators.isGoldenCross(20, 25, 30, 28), isTrue);
    expect(Indicators.isGoldenCross(30, 28, 20, 25), isFalse);
    expect(Indicators.isDeathCross(30, 28, 20, 25), isTrue);
    expect(Indicators.isDeathCross(20, 25, 30, 28), isFalse);
  });
}
