import 'package:material_ui/material_ui.dart';

import '../../models/membership.dart';
import '../../services/membership_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass.dart';
import '../../widgets/section.dart';
import 'edit_membership_screen.dart';

class MembershipScreen extends StatelessWidget {
  const MembershipScreen({super.key, required this.store});

  final MembershipStore store;

  Future<void> _openAdd(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => EditMembershipScreen(store: store)),
    );
  }

  Future<void> _openEdit(BuildContext context, Membership m) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
          builder: (_) => EditMembershipScreen(store: store, membership: m)),
    );
  }

  Future<void> _confirmRemove(BuildContext context, Membership m) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgTop,
        title: Text('删除会员',
            style: const TextStyle(color: AppColors.textHi, fontSize: 17)),
        content: Text('确定删除「${m.name}」的到期提醒？',
            style: const TextStyle(color: AppColors.textMid, fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消', style: TextStyle(color: AppColors.textMid)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('删除', style: TextStyle(color: AppColors.up)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await store.remove(m.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      children: [
        ScreenHeader(
          title: '会员',
          subtitle: '订阅到期提醒',
          trailing: IconButton(
            onPressed: () => _openAdd(context),
            icon: const Icon(Icons.add_circle_outline,
                color: AppColors.accent, size: 28),
          ),
        ),
        const SizedBox(height: 4),
        ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final items = store.items;
            if (items.isEmpty) {
              return GlassPanel(
                onTap: () => _openAdd(context),
                child: const Row(
                  children: [
                    Icon(Icons.add, color: AppColors.textMid),
                    SizedBox(width: 10),
                    Text('还没有订阅，点击添加',
                        style:
                            TextStyle(color: AppColors.textMid, fontSize: 14)),
                  ],
                ),
              );
            }
            return Column(
              children: [
                for (final m in items) _card(context, m),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _card(BuildContext context, Membership m) {
    final days = m.daysLeft;
    final Color color;
    final String label;
    if (m.expired) {
      color = AppColors.up;
      label = '已过期';
    } else if (days <= 7) {
      color = AppColors.warn;
      label = '剩 $days 天';
    } else {
      color = AppColors.accent;
      label = '剩 $days 天';
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassPanel(
        onTap: () => _openEdit(context, m),
        onLongPress: () => _confirmRemove(context, m),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.workspace_premium_outlined, color: color),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.name,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textHi)),
                  const SizedBox(height: 3),
                  Text('到期 ${m.expiryStr}',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textMid)),
                ],
              ),
            ),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(label,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: color)),
            ),
          ],
        ),
      ),
    );
  }
}
