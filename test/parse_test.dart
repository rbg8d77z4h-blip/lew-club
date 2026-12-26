import 'package:flutter_test/flutter_test.dart';
import 'package:lew_club/services/stock/eastmoney_api.dart';

void main() {
  test('parse A-share quote', () {
    final q = EastmoneyApi.parseQuote('1.600000', {
      'f43': 1090,
      'f44': 1100,
      'f45': 1081,
      'f46': 1083,
      'f57': '600000',
      'f58': '浦发银行',
      'f59': 2,
      'f60': 1081,
      'f169': 9,
      'f170': 83,
    });
    expect(q, isNotNull);
    expect(q!.price, closeTo(10.90, 0.0001));
    expect(q.changePct, closeTo(0.83, 0.0001));
    expect(q.name, '浦发银行');
    expect(q.isUp, isTrue);
  });

  test('parse HK index quote', () {
    final q = EastmoneyApi.parseQuote('100.HSI', {
      'f43': 2269741,
      'f57': 'HSI',
      'f58': '恒生指数',
      'f59': 2,
      'f60': 2259349,
      'f170': 46,
    });
    expect(q, isNotNull);
    expect(q!.price, closeTo(22697.41, 0.0001));
    expect(q.changePct, closeTo(0.46, 0.0001));
  });

  test('parse kline bar', () {
    final bar = EastmoneyApi.parseKline(
        '2026-12-23,10.60,10.86,10.88,10.55,738854,794952675.00');
    expect(bar.date, '2026-12-23');
    expect(bar.open, closeTo(10.60, 0.0001));
    expect(bar.close, closeTo(10.86, 0.0001));
    expect(bar.high, closeTo(10.88, 0.0001));
    expect(bar.low, closeTo(10.55, 0.0001));
    expect(bar.volume, closeTo(738854, 0.001));
  });
}
