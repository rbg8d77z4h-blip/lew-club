import 'package:flutter_test/flutter_test.dart';
import 'package:lew_club/app.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App renders main navigation', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const LewClubApp());

    expect(find.text('新闻'), findsWidgets);
    expect(find.text('股票'), findsWidgets);
    expect(find.text('会员'), findsWidgets);
    expect(find.text('设置'), findsWidgets);
  });
}
