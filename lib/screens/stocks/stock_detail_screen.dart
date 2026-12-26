import 'package:material_ui/material_ui.dart';

import '../../models/stock.dart';
import '../../services/stock/eastmoney_api.dart';
import '../../services/stock/indicators.dart';
import '../../theme/app_theme.dart';
import '../../widgets/charts.dart';
import '../../widgets/glass.dart';

class StockDetailScreen extends StatefulWidget {
  const StockDetailScreen({super.key, required this.stock});

  final WatchStock stock;

  @override
  State<StockDetailScreen> createState() => _StockDetailScreenState();
}

class _StockDetailScreenState extends State<StockDetailScreen> {
  Quote? _quote;
  List<KlineBar> _bars = const [];
  KdjResult? _kdj;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final q = await EastmoneyApi.quote(widget.stock.secid);
    final bars = await EastmoneyApi.kline(widget.stock.secid);
    if (!mounted) return;
    setState(() {
      _quote = q;
      _bars = bars;
      _kdj = Indicators.kdj(bars);
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          const Positioned.fill(child: GlassBackground()),
          SafeArea(
            child: Column(
              children: [
                _topBar(),
                Expanded(
                  child: _loading
                      ? const Center(
                          child: CircularProgressIndicator(
                              color: AppColors.accent),
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          children: [
                            _quoteCard(),
                            const SizedBox(height: 14),
                            _signalCard(),
                            const SizedBox(height: 14),
                            _chartCard(),
                            const SizedBox(height: 14),
                            _kdjCard(),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 16, 4),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back_ios_new,
                color: AppColors.textHi, size: 20),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.stock.name,
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textHi)),
                Text('${widget.stock.code} · ${widget.stock.market}',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textLow)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quoteCard() {
    final q = _quote;
    if (q == null) {
      return const GlassPanel(
        child: Text('行情获取失败',
            style: TextStyle(color: AppColors.textMid, fontSize: 13)),
      );
    }
    final color = q.isUp ? AppColors.up : AppColors.down;
    return GlassPanel(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(q.priceStr,
                  style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textHi)),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text(q.changePctStr,
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: color)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('涨跌 ${q.changeStr}',
              style: TextStyle(fontSize: 12, color: color)),
          const SizedBox(height: 16),
          Row(
            children: [
              _stat('今开', q.open.toStringAsFixed(q.decimal), AppColors.textHi),
              _stat('最高', q.high.toStringAsFixed(q.decimal), AppColors.up),
              _stat('最低', q.low.toStringAsFixed(q.decimal), AppColors.down),
              _stat('昨收', q.prevClose.toStringAsFixed(q.decimal),
                  AppColors.textHi),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value, Color color) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style:
                  const TextStyle(fontSize: 11, color: AppColors.textLow)),
          const SizedBox(height: 3),
          Text(value,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: color)),
        ],
      ),
    );
  }

  Widget _signalCard() {
    final kdj = _kdj;
    return GlassPanel(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('KDJ 信号',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textHi)),
          const SizedBox(height: 10),
          if (kdj == null || kdj.isEmpty)
            const Text('暂无数据',
                style: TextStyle(fontSize: 13, color: AppColors.textMid))
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _chip(kdj.goldenCross, '金叉 K上穿D', AppColors.up),
                _chip(kdj.deathCross, '死叉 K下穿D', AppColors.down),
                _chip(kdj.overbought, '超买 K≥80', AppColors.warn),
                _chip(kdj.oversold, '超卖 K≤20', AppColors.accent),
              ],
            ),
        ],
      ),
    );
  }

  Widget _chip(bool active, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: active ? color.withValues(alpha: 0.16) : Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
            color: active ? color : Colors.white.withValues(alpha: 0.08)),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: active ? color : AppColors.textLow)),
    );
  }

  Widget _chartCard() {
    return GlassPanel(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('日 K 走势',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textHi)),
          const SizedBox(height: 12),
          if (_bars.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                  child: Text('暂无K线数据',
                      style: TextStyle(
                          color: AppColors.textMid, fontSize: 13))),
            )
          else
            CandleChart(bars: _bars),
        ],
      ),
    );
  }

  Widget _kdjCard() {
    final kdj = _kdj;
    return GlassPanel(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('KDJ 指标',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textHi)),
              const Spacer(),
              if (kdj != null && kdj.latestK != null) ...[
                _legend('K', kdj.latestK!, AppColors.accent),
                const SizedBox(width: 10),
                _legend('D', kdj.latestD!, AppColors.accentAlt),
                const SizedBox(width: 10),
                _legend('J', kdj.latestJ!, AppColors.warn),
              ],
            ],
          ),
          const SizedBox(height: 12),
          if (kdj == null || kdj.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                  child: Text('暂无数据',
                      style: TextStyle(
                          color: AppColors.textMid, fontSize: 13))),
            )
          else
            KdjChart(result: kdj),
        ],
      ),
    );
  }

  Widget _legend(String label, double value, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text('$label ${value.toStringAsFixed(2)}',
            style: TextStyle(fontSize: 12, color: color)),
      ],
    );
  }
}
