import 'package:material_ui/material_ui.dart';

import '../../services/app_settings.dart';
import '../../services/membership_store.dart';
import '../../services/notification_service.dart';
import '../../services/stock/watchlist_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass.dart';
import '../../widgets/section.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.settings,
    required this.watchlist,
    required this.memberships,
  });

  final AppSettings settings;
  final WatchlistStore watchlist;
  final MembershipStore memberships;

  Future<bool?> _confirm(
      BuildContext context, String title, String message) async {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgTop,
        title: Text(title,
            style: const TextStyle(color: AppColors.textHi, fontSize: 17)),
        content: Text(message,
            style: const TextStyle(color: AppColors.textMid, fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消', style: TextStyle(color: AppColors.textMid)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('确定', style: TextStyle(color: AppColors.up)),
          ),
        ],
      ),
    );
  }

  Future<void> _clearWatchlist(BuildContext context) async {
    if (await _confirm(context, '清除自选股', '确定清除全部自选股数据？') == true) {
      await watchlist.clearAll();
    }
  }

  Future<void> _clearMemberships(BuildContext context) async {
    if (await _confirm(context, '清除会员数据', '确定清除全部会员与提醒？') == true) {
      await memberships.clearAll();
    }
  }

  void _about(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgTop,
        title: const Text('关于 Lew Club',
            style: TextStyle(color: AppColors.textHi, fontSize: 17)),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('版本 1.0.0',
                style: TextStyle(color: AppColors.accent, fontSize: 14)),
            SizedBox(height: 10),
            Text('新闻 · 股票 · 会员提醒，一站式个人助手。\n玻璃拟态界面，支持 120Hz 高刷新率。',
                style: TextStyle(
                    color: AppColors.textMid, fontSize: 13, height: 1.6)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('关闭',
                style: TextStyle(color: AppColors.accent)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      children: [
        const ScreenHeader(title: '设置', subtitle: '通知 · 数据 · 关于'),
        _Group(children: [
          _switchTile(),
          _Tile(
            icon: Icons.notifications_active_outlined,
            title: '发送测试通知',
            subtitle: '验证通知功能是否正常',
            onTap: () => NotificationService.showTest(),
          ),
        ]),
        const SizedBox(height: 16),
        _Group(children: [
          _Tile(
            icon: Icons.delete_outline,
            title: '清除自选股数据',
            subtitle: '删除全部自选股',
            danger: true,
            onTap: () => _clearWatchlist(context),
          ),
          _Tile(
            icon: Icons.delete_outline,
            title: '清除会员数据',
            subtitle: '删除全部会员与提醒',
            danger: true,
            onTap: () => _clearMemberships(context),
          ),
        ]),
        const SizedBox(height: 16),
        _Group(children: [
          _Tile(
            icon: Icons.info_outline,
            title: '关于 Lew Club',
            subtitle: '版本 1.0.0',
            onTap: () => _about(context),
          ),
        ]),
      ],
    );
  }

  Widget _switchTile() {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => _Tile(
        icon: Icons.notifications_outlined,
        title: '每日 9:00 新闻推送',
        subtitle: settings.newsPushEnabled ? '已开启' : '已关闭',
        trailing: Switch(
          value: settings.newsPushEnabled,
          onChanged: (v) => settings.setNewsPushEnabled(v),
          activeTrackColor: AppColors.accent,
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                color: Colors.white.withValues(alpha: 0.06),
                indent: 16,
                endIndent: 16,
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final tile = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon,
              color: danger ? AppColors.up : AppColors.textMid, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: danger ? AppColors.up : AppColors.textHi,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textMid)),
                ],
              ],
            ),
          ),
          trailing ??
              const Icon(Icons.chevron_right,
                  color: AppColors.textLow, size: 20),
        ],
      ),
    );
    if (onTap == null) return tile;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: tile,
    );
  }
}
