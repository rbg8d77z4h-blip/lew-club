class NewsItem {
  const NewsItem({
    required this.title,
    required this.source,
    required this.digest,
    required this.time,
    required this.url,
  });

  final String title;
  final String source;
  final String digest;
  final String time;
  final String url;

  factory NewsItem.fromJson(Map<String, dynamic> json) => NewsItem(
        title: (json['title'] ?? '').toString(),
        source: (json['source'] ?? '').toString(),
        digest: (json['digest'] ?? '').toString(),
        time: (json['ptime'] ?? '').toString(),
        url: (json['url'] ?? '').toString(),
      );

  String get shortTime {
    if (time.length >= 16) return time.substring(5, 16);
    return time;
  }
}
