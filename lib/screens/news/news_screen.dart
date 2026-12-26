import 'package:material_ui/material_ui.dart';

import '../../models/news.dart';
import '../../services/app_settings.dart';
import '../../services/news/news_service.dart';
import '../../services/notification_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass.dart';
import '../../widgets/section.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key, required this.settings});

  final AppSettings settings;

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  List<NewsItem> _news = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadNews();
  }

  Future<void> _loadNews() async {
    setState(() => _loading = true);
    final news = await NewsService.fetchTopNews();
    if (!mounted) return;
    setState(() {
      _news = news;
      _loading = false;
    });
  }

  Future<void> _togglePush(bool value) async {
    final ok = await widget.settings.setNewsPushEnabled(value);
    if (!ok && value && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.bgTop,
          content: Text('未获得通知权限，请在系统设置中允许',
              style: TextStyle(color: AppColors.textHi)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadNews,
      color: AppColors.accent,
      backgroundColor: AppColors.bgTop,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        children: [
          const ScreenHeader(title: '新闻', subtitle: '每天上午 9:00 · 全球最新要闻'),
          _pushBanner(),
          const SizedBox(height: 16),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                  child: CircularProgressIndicator(color: AppColors.accent)),
            )
          else
            ..._news.map(_newsCard),
        ],
      ),
    );
  }

  Widget _pushBanner() {
    return GlassPanel(
      padding: const EdgeInsets.all(16),
      child: ListenableBuilder(
        listenable: widget.settings,
        builder: (context, _) {
          final enabled = widget.settings.newsPushEnabled;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.notifications_active_outlined,
                      color: AppColors.accent),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text('每日 9:00 新闻推送',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textHi)),
                  ),
                  Switch(
                    value: enabled,
                    onChanged: _togglePush,
                    activeTrackColor: AppColors.accent,
                  ),
                ],
              ),
              const SizedBox(height: 2),
              const Text('本地通知 · 打开后每天上午 9 点提醒查看全球要闻',
                  style: TextStyle(fontSize: 12, color: AppColors.textMid)),
              if (enabled) ...[
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () => NotificationService.showTest(),
                  child: const Text('发送测试通知',
                      style: TextStyle(
                          fontSize: 13,
                          color: AppColors.accent,
                          fontWeight: FontWeight.w500)),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _newsCard(NewsItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassPanel(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textHi,
                height: 1.35,
              ),
            ),
            if (item.digest.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                item.digest,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textMid, height: 1.4),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Text(item.source,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.accent)),
                const Spacer(),
                if (item.time.isNotEmpty)
                  Text(item.shortTime,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textLow)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
