import 'package:flutter_test/flutter_test.dart';
import 'package:lew_club/models/membership.dart';
import 'package:lew_club/services/membership_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('daysLeft and expired', () {
    final tomorrow =
        Membership(id: '1', name: 'x', expiry: DateTime.now().add(const Duration(days: 1)));
    expect(tomorrow.daysLeft, 1);
    expect(tomorrow.expired, isFalse);

    final past =
        Membership(id: '2', name: 'y', expiry: DateTime.now().subtract(const Duration(days: 2)));
    expect(past.daysLeft, -2);
    expect(past.expired, isTrue);
  });

  test('store save and remove', () async {
    SharedPreferences.setMockInitialValues({});
    final store = MembershipStore();
    await store.save(Membership(
        id: '1',
        name: '音乐会员',
        expiry: DateTime.now().add(const Duration(days: 10))));
    expect(store.items.length, 1);
    expect(store.items.first.name, '音乐会员');

    await store.remove('1');
    expect(store.items, isEmpty);
  });
}
