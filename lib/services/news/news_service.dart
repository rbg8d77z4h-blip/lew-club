import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../models/news.dart';

/// 网易新闻公开接口（JSONP，无需 key，国内直连）。
class NewsService {
  NewsService._();

  static const _endpoint =
      'https://3g.163.com/touch/reconstruct/article/list/BBM54PGAwangning/0-30.html';

  static Future<List<NewsItem>> fetchTopNews({int count = 30}) async {
    try {
      final resp = await http
          .get(Uri.parse(_endpoint),
              headers: const {'User-Agent': 'Mozilla/5.0'})
          .timeout(const Duration(seconds: 10));
      if (resp.statusCode != 200) return _fallback();
      final items = parse(utf8.decode(resp.bodyBytes));
      return items.isEmpty ? _fallback() : items.take(count).toList();
    } catch (_) {
      return _fallback();
    }
  }

  static List<NewsItem> parse(String body) {
    final start = body.indexOf('(');
    final end = body.lastIndexOf(')');
    if (start < 0 || end <= start) return const [];
    final decoded = jsonDecode(body.substring(start + 1, end));
    if (decoded is! Map<String, dynamic> || decoded.isEmpty) return const [];
    final first = decoded.values.first;
    if (first is! List) return const [];
    return first
        .whereType<Map>()
        .map((e) => NewsItem.fromJson(Map<String, dynamic>.from(e)))
        .where((n) => n.title.isNotEmpty)
        .toList();
  }

  static List<NewsItem> _fallback() => const [
        NewsItem(
          title: '暂时无法获取新闻',
          source: 'Lew Club',
          digest: '请检查网络连接后下拉刷新重试',
          time: '',
          url: '',
        ),
      ];
}
