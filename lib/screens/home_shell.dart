import 'package:material_ui/material_ui.dart';

import '../services/app_settings.dart';
import '../services/membership_store.dart';
import '../services/notification_service.dart';
import '../services/stock/watchlist_store.dart';
import '../theme/app_theme.dart';
import '../widgets/glass.dart';
import 'membership/membership_screen.dart';
import 'news/news_screen.dart';
import 'settings/settings_screen.dart';
import 'stocks/stocks_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  final WatchlistStore _watchlist = WatchlistStore();
  final MembershipStore _memberships = MembershipStore();
  final AppSettings _settings = AppSettings();

  @override
  void initState() {
    super.initState();
    NotificationService.init();
    _watchlist.load();
    _memberships.load();
    _settings.load();
  }

  List<Widget> get _pages => [
        NewsScreen(settings: _settings),
        StocksScreen(watchlist: _watchlist),
        MembershipScreen(store: _memberships),
        SettingsScreen(
          settings: _settings,
          watchlist: _watchlist,
          memberships: _memberships,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          const Positioned.fill(child: GlassBackground()),
          SafeArea(
            bottom: false,
            child: IndexedStack(index: _index, children: _pages),
          ),
        ],
      ),
      bottomNavigationBar: _buildNavBar(),
    );
  }

  Widget _buildNavBar() {
    const items = [
      (Icons.newspaper_outlined, Icons.newspaper, '新闻'),
      (Icons.candlestick_chart_outlined, Icons.candlestick_chart, '股票'),
      (Icons.workspace_premium_outlined, Icons.workspace_premium, '会员'),
      (Icons.settings_outlined, Icons.settings, '设置'),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: GlassPanel(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        borderRadius: 26,
        child: Row(
          children: List.generate(items.length, (i) {
            final (iconOutlined, iconFilled, label) = items[i];
            final active = i == _index;
            final color = active ? AppColors.accent : AppColors.textMid;
            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _index = i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(active ? iconFilled : iconOutlined,
                          size: 24, color: color),
                      const SizedBox(height: 2),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              active ? FontWeight.w600 : FontWeight.w400,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
