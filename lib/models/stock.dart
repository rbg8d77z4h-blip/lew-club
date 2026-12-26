class Quote {
  const Quote({
    required this.secid,
    required this.code,
    required this.name,
    required this.price,
    required this.prevClose,
    required this.changePct,
    required this.high,
    required this.low,
    required this.open,
    required this.decimal,
  });

  final String secid;
  final String code;
  final String name;
  final double price;
  final double prevClose;
  final double changePct;
  final double high;
  final double low;
  final double open;
  final int decimal;

  bool get isUp => changePct >= 0;
  double get change => price - prevClose;

  String get priceStr => price.toStringAsFixed(decimal);
  String get changeStr => change.toStringAsFixed(decimal);
  String get changePctStr =>
      '${changePct >= 0 ? '+' : ''}${changePct.toStringAsFixed(2)}%';
}

class KlineBar {
  const KlineBar({
    required this.date,
    required this.open,
    required this.close,
    required this.high,
    required this.low,
    required this.volume,
  });

  final String date;
  final double open;
  final double close;
  final double high;
  final double low;
  final double volume;
}

class WatchStock {
  const WatchStock({
    required this.secid,
    required this.code,
    required this.name,
    required this.market,
  });

  final String secid;
  final String code;
  final String name;
  final String market;

  Map<String, dynamic> toJson() => {
        'secid': secid,
        'code': code,
        'name': name,
        'market': market,
      };

  static WatchStock fromJson(Map<String, dynamic> json) => WatchStock(
        secid: json['secid'] as String,
        code: json['code'] as String,
        name: json['name'] as String,
        market: json['market'] as String,
      );
}
