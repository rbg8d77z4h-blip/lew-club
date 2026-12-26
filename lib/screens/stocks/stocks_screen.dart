import 'package:material_ui/material_ui.dart';

import '../../models/stock.dart';
import '../../services/stock/eastmoney_api.dart';
import '../../services/stock/watchlist_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass.dart';
import '../../widgets/section.dart';
import 'add_stock_screen.dart';
import 'stock_detail_screen.dart';

class StocksScreen extends StatefulWidget {
  const StocksScreen({super.key, required this.watchlist});

  final WatchlistStore watchlist;

  @override
  State<StocksScreen> createState() => _StocksScreenState();
}

class _StocksScreenState extends State<StocksScreen> {
  static const _indexSecids = [
    ('1.000001', '上证指数'),
    ('0.399001', '深证成指'),
    ('0.399006', '创业板指'),
    ('100.HSI', '恒生指数'),
    ('100.DJIA', '道琼斯'),
    ('100.NDX', '纳斯达克'),
    ('100.SPX', '标普500'),
  ];

  List<Quote> _indices = const [];
  Map<String, Quote> _quotes = const {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final indexQuotes = await Future.wait(
        _indexSecids.map((e) => EastmoneyApi.quote(e.$1)));
    final items = widget.watchlist.items;
    final watchQuotes = await Future.wait(
        items.map((s) => EastmoneyApi.quote(s.secid)));
    final quotes = <String, Quote>{};
    for (var i = 0; i < items.length; i++) {
      final q = watchQuotes[i];
      if (q != null) quotes[items[i].secid] = q;
    }

    if (!mounted) return;
    setState(() {
      _indices = indexQuotes.whereType<Quote>().toList();
      _quotes = quotes;
      _loading = false;
    });
  }

  Future<void> _openAdd() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
          builder: (_) => AddStockScreen(watchlist: widget.watchlist)),
    );
    _refresh();
  }

  Future<void> _openDetail(WatchStock stock) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => StockDetailScreen(stock: stock)),
    );
  }

  Future<void> _confirmRemove(WatchStock stock) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgTop,
        title: Text('删除自选',
            style: const TextStyle(color: AppColors.textHi, fontSize: 17)),
        content: Text('确定删除 ${stock.name}（${stock.code}）？',
            style: const TextStyle(color: AppColors.textMid, fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消',
                style: TextStyle(color: AppColors.textMid)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('删除', style: TextStyle(color: AppColors.up)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await widget.watchlist.remove(stock.secid);
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refresh,
      color: AppColors.accent,
      backgroundColor: AppColors.bgTop,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        children: [
          ScreenHeader(
            title: '股票',
            subtitle: '全球市场 · 自选股',
            trailing: IconButton(
              onPressed: _openAdd,
              icon: const Icon(Icons.add_circle_outline,
                  color: AppColors.accent, size: 28),
            ),
          ),
          _buildIndices(),
          const SizedBox(height: 20),
          const Text('自选股',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textHi)),
          const SizedBox(height: 10),
          ..._buildWatchlist(),
        ],
      ),
    );
  }

  Widget _buildIndices() {
    if (_loading && _indices.isEmpty) {
      return const GlassPanel(
        padding: EdgeInsets.symmetric(vertical: 36),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
      );
    }
    if (_indices.isEmpty) {
      return const GlassPanel(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text('行情加载失败，下拉重试',
              style: TextStyle(color: AppColors.textMid, fontSize: 13)),
        ),
      );
    }
    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _indices.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) => _indexCard(_indices[i]),
      ),
    );
  }

  Widget _indexCard(Quote q) {
    final color = q.isUp ? AppColors.up : AppColors.down;
    return SizedBox(
      width: 150,
      child: GlassPanel(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(q.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, color: AppColors.textMid)),
            Text(q.priceStr,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textHi)),
            Text(q.changePctStr,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildWatchlist() {
    if (widget.watchlist.items.isEmpty) {
      return [
        GlassPanel(
          onTap: _openAdd,
          child: const Row(
            children: [
              Icon(Icons.add, color: AppColors.textMid),
              SizedBox(width: 10),
              Text('还没有自选股，点击添加',
                  style: TextStyle(color: AppColors.textMid, fontSize: 14)),
            ],
          ),
        ),
      ];
    }
    return [
      for (final s in widget.watchlist.items)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _watchItem(s),
        ),
    ];
  }

  Widget _watchItem(WatchStock stock) {
    final q = _quotes[stock.secid];
    final color = (q == null || q.isUp) ? AppColors.up : AppColors.down;
    return GlassPanel(
      onTap: () => _openDetail(stock),
      onLongPress: () => _confirmRemove(stock),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(stock.name,
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textHi)),
                    const SizedBox(width: 6),
                    _marketChip(stock.market),
                  ],
                ),
                const SizedBox(height: 3),
                Text(stock.code,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textLow)),
              ],
            ),
          ),
          if (q == null)
            const Text('--',
                style: TextStyle(fontSize: 15, color: AppColors.textLow))
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(q.priceStr,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textHi)),
                const SizedBox(height: 2),
                Text(q.changePctStr,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: color)),
              ],
            ),
        ],
      ),
    );
  }

  Widget _marketChip(String market) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(market,
          style: const TextStyle(fontSize: 10, color: AppColors.accent)),
    );
  }
}
