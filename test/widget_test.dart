import 'package:flutter_test/flutter_test.dart';
import 'package:habot_connect_app/main.dart';

void main() {
  testWidgets('LSA Verification Screen renders successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const HabotConnectApp());
    expect(find.text('LSA Profile Verification'), findsWidgets);
  });
}
