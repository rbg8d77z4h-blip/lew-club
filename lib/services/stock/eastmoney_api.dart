import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import '../../models/stock.dart';

/// 东方财富公开接口（无需 key，UTF-8 JSON，国内直连）。
class EastmoneyApi {
  EastmoneyApi._();

  static const _quoteUrl = 'https://push2.eastmoney.com/api/qt/stock/get';
  static const _klineUrl =
      'https://push2his.eastmoney.com/api/qt/stock/kline/get';
  static const _quoteFields =
      'f43,f44,f45,f46,f57,f58,f59,f60,f169,f170,f171,f86';

  static String secidForA(String code) {
    final c = code.trim();
    return (c.startsWith('6') || c.startsWith('9')) ? '1.$c' : '0.$c';
  }

  static String secidForHk(String code) => '116.${code.trim().padLeft(5, '0')}';

  static String secidForUs(String ticker) => '105.${ticker.trim().toUpperCase()}';

  static Future<Quote?> quote(String secid) async {
    final uri = Uri.parse(_quoteUrl).replace(queryParameters: {
      'secid': secid,
      'fields': _quoteFields,
    });
    final data = await _getJson(uri);
    final d = data?['data'];
    if (d is! Map<String, dynamic>) return null;
    return parseQuote(secid, d);
  }

  static Future<Quote?> quoteUs(String ticker) async {
    final t = ticker.trim().toUpperCase();
    for (final mkt in const ['105', '106', '107']) {
      final q = await quote('$mkt.$t');
      if (q != null && q.price > 0) return q;
    }
    return null;
  }

  static Future<List<KlineBar>> kline(String secid, {int count = 120}) async {
    final uri = Uri.parse(_klineUrl).replace(queryParameters: {
      'secid': secid,
      'klt': '101',
      'fqt': '1',
      'fields1': 'f1,f2,f3,f4,f5,f6',
      'fields2': 'f51,f52,f53,f54,f55,f56,f57',
      'end': '20500101',
      'lmt': '$count',
    });
    final data = await _getJson(uri);
    final d = data?['data'];
    if (d is! Map<String, dynamic>) return const [];
    final klines = d['klines'];
    if (klines is! List) return const [];
    return klines.whereType<String>().map(parseKline).toList();
  }

  static Future<Map<String, dynamic>?> _getJson(Uri uri) async {
    try {
      final resp = await http
          .get(uri, headers: const {'User-Agent': 'Mozilla/5.0'})
          .timeout(const Duration(seconds: 10));
      if (resp.statusCode != 200) return null;
      final decoded = jsonDecode(utf8.decode(resp.bodyBytes));
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  static Quote? parseQuote(String secid, Map<String, dynamic> d) {
    final f59 = _toInt(d['f59']) ?? 2;
    final scale = math.pow(10, f59).toDouble();

    double? scaled(String key) {
      final v = d[key];
      if (v == null || v == '-' || v == '') return null;
      final n = num.tryParse(v.toString());
      return n == null ? null : n.toDouble() / scale;
    }

    final price = scaled('f43');
    final code = d['f57']?.toString() ?? '';
    final name = d['f58']?.toString() ?? '';
    if (price == null || code.isEmpty) return null;

    final prevClose = scaled('f60') ?? price;
    final changePctRaw = d['f170'];
    final changePct =
        changePctRaw is num ? changePctRaw.toDouble() / 100 : 0.0;

    return Quote(
      secid: secid,
      code: code,
      name: name,
      price: price,
      prevClose: prevClose,
      changePct: changePct,
      high: scaled('f44') ?? price,
      low: scaled('f45') ?? price,
      open: scaled('f46') ?? price,
      decimal: f59,
    );
  }

  static int? _toInt(dynamic v) {
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }

  static KlineBar parseKline(String line) {
    final p = line.split(',');
    double at(int i) => double.parse(p[i]);
    return KlineBar(
      date: p[0],
      open: at(1),
      close: at(2),
      high: at(3),
      low: at(4),
      volume: at(5),
    );
  }
}
