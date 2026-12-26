import 'package:flutter_test/flutter_test.dart';
import 'package:lew_club/services/news/news_service.dart';

void main() {
  test('parse netease jsonp', () {
    const body = 'artiList({"BBM54PGAwangning":['
        '{"docid":"x","source":"红星新闻","title":"测试新闻标题",'
        '"digest":"摘要内容","ptime":"2026-12-26 22:30:12","url":"https://example.com"},'
        '{"docid":"y","source":"新华社","title":"","digest":"","ptime":"","url":""}'
        ']})';
    final items = NewsService.parse(body);
    expect(items.length, 1);
    expect(items.first.title, '测试新闻标题');
    expect(items.first.source, '红星新闻');
    expect(items.first.shortTime, '12-26 22:30');
  });

  test('parse invalid body returns empty', () {
    expect(NewsService.parse('not json'), isEmpty);
    expect(NewsService.parse(''), isEmpty);
  });
}
