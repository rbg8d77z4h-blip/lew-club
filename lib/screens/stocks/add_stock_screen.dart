import 'package:material_ui/material_ui.dart';

import '../../models/stock.dart';
import '../../services/stock/eastmoney_api.dart';
import '../../services/stock/watchlist_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass.dart';

enum _Market { a, hk, us }

class AddStockScreen extends StatefulWidget {
  const AddStockScreen({super.key, required this.watchlist});

  final WatchlistStore watchlist;

  @override
  State<AddStockScreen> createState() => _AddStockScreenState();
}

class _AddStockScreenState extends State<AddStockScreen> {
  _Market _market = _Market.a;
  final _controller = TextEditingController();
  Quote? _preview;
  bool _searching = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _marketLabel(_Market m) => switch (m) {
        _Market.a => 'A股',
        _Market.hk => '港股',
        _Market.us => '美股',
      };

  String _hint(_Market m) => switch (m) {
        _Market.a => '如 600000 / 000001',
        _Market.hk => '如 00700',
        _Market.us => '如 AAPL',
      };

  Future<void> _search() async {
    final code = _controller.text.trim();
    if (code.isEmpty) return;
    setState(() {
      _searching = true;
      _error = null;
      _preview = null;
    });

    Quote? q;
    switch (_market) {
      case _Market.a:
        q = await EastmoneyApi.quote(EastmoneyApi.secidForA(code));
      case _Market.hk:
        q = await EastmoneyApi.quote(EastmoneyApi.secidForHk(code));
      case _Market.us:
        q = await EastmoneyApi.quoteUs(code);
    }

    if (!mounted) return;
    setState(() {
      _searching = false;
      _preview = q;
      _error = q == null ? '未找到该标的，请检查代码与市场' : null;
    });
  }

  Future<void> _add() async {
    final q = _preview;
    if (q == null) return;
    await widget.watchlist.add(WatchStock(
      secid: q.secid,
      code: q.code,
      name: q.name,
      market: _marketLabel(_market),
    ));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          const Positioned.fill(child: GlassBackground()),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                _topBar(),
                const SizedBox(height: 20),
                _segmented(),
                const SizedBox(height: 16),
                GlassPanel(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: TextField(
                    controller: _controller,
                    cursorColor: AppColors.accent,
                    style: const TextStyle(color: AppColors.textHi),
                    decoration: InputDecoration(
                      hintText: _hint(_market),
                      hintStyle:
                          const TextStyle(color: AppColors.textLow),
                      border: InputBorder.none,
                      suffixIcon: _searching
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.accent),
                              ),
                            )
                          : IconButton(
                              onPressed: _search,
                              icon: const Icon(Icons.search,
                                  color: AppColors.accent),
                            ),
                    ),
                    onSubmitted: (_) => _search(),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!,
                      style: const TextStyle(
                          color: AppColors.warn, fontSize: 13)),
                ],
                if (_preview != null) ...[
                  const SizedBox(height: 16),
                  _previewCard(_preview!),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _topBar() {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_ios_new,
              color: AppColors.textHi, size: 20),
        ),
        const SizedBox(width: 4),
        const Text('添加自选',
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textHi)),
      ],
    );
  }

  Widget _segmented() {
    return GlassPanel(
      padding: const EdgeInsets.all(4),
      borderRadius: 14,
      child: Row(
        children: [
          for (final m in _Market.values)
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _market = m),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _market == m
                        ? AppColors.accent.withValues(alpha: 0.18)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _marketLabel(m),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: _market == m
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: _market == m
                          ? AppColors.accent
                          : AppColors.textMid,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _previewCard(Quote q) {
    final color = q.isUp ? AppColors.up : AppColors.down;
    return GlassPanel(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(q.name,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textHi)),
              ),
              Text(q.code,
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textLow)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(q.priceStr,
                  style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textHi)),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(q.changePctStr,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: color)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _add,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: AppColors.bg,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('加入自选',
                  style: TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}
