import 'package:material_ui/material_ui.dart';

import '../../models/membership.dart';
import '../../services/membership_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass.dart';

class EditMembershipScreen extends StatefulWidget {
  const EditMembershipScreen({super.key, required this.store, this.membership});

  final MembershipStore store;
  final Membership? membership;

  @override
  State<EditMembershipScreen> createState() => _EditMembershipScreenState();
}

class _EditMembershipScreenState extends State<EditMembershipScreen> {
  late final TextEditingController _name;
  late DateTime _expiry;
  late int _notifyDays;

  @override
  void initState() {
    super.initState();
    final m = widget.membership;
    _name = TextEditingController(text: m?.name ?? '');
    _expiry = m?.expiry ?? DateTime.now().add(const Duration(days: 30));
    _notifyDays = m?.notifyDays ?? 3;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiry,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked != null) {
      setState(() => _expiry = picked);
    }
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    final id = widget.membership?.id ??
        DateTime.now().millisecondsSinceEpoch.toString();
    await widget.store.save(Membership(
      id: id,
      name: name,
      expiry: _expiry,
      notifyDays: _notifyDays,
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
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_ios_new,
                          color: AppColors.textHi, size: 20),
                    ),
                    const SizedBox(width: 4),
                    Text(widget.membership == null ? '添加会员' : '编辑会员',
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textHi)),
                  ],
                ),
                const SizedBox(height: 20),
                GlassPanel(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: TextField(
                    controller: _name,
                    cursorColor: AppColors.accent,
                    style: const TextStyle(color: AppColors.textHi),
                    decoration: const InputDecoration(
                      hintText: '名称，如 视频会员 / 云存储',
                      hintStyle: TextStyle(color: AppColors.textLow),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                GlassPanel(
                  onTap: _pickDate,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.event_outlined,
                          color: AppColors.textMid),
                      const SizedBox(width: 12),
                      const Text('到期日期',
                          style: TextStyle(
                              fontSize: 15, color: AppColors.textHi)),
                      const Spacer(),
                      Text(
                        '${_expiry.year}-${_expiry.month.toString().padLeft(2, '0')}-${_expiry.day.toString().padLeft(2, '0')}',
                        style: const TextStyle(
                            fontSize: 14, color: AppColors.accent),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right,
                          color: AppColors.textLow, size: 20),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                GlassPanel(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('提前提醒',
                          style: TextStyle(
                              fontSize: 13, color: AppColors.textMid)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          for (final d in const [0, 1, 3, 7])
                            Expanded(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 3),
                                child: GestureDetector(
                                  onTap: () =>
                                      setState(() => _notifyDays = d),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 8),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: _notifyDays == d
                                          ? AppColors.accent
                                              .withValues(alpha: 0.18)
                                          : Colors.white
                                              .withValues(alpha: 0.04),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      d == 0 ? '当天' : '$d 天前',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: _notifyDays == d
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                        color: _notifyDays == d
                                            ? AppColors.accent
                                            : AppColors.textMid,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.bg,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('保存',
                      style: TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
