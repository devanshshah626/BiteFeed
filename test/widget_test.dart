import 'package:bite_feed/main.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final platform = TargetPlatformVariant({TargetPlatform.linux});
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> enterDemo(WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Try local demo'));
    await tester.pumpAndSettle();
  }

  testWidgets('validates and publishes a review, then restores its bookmark', (
    tester,
  ) async {
    await enterDemo(tester);
    expect(find.text('Golden Noodle'), findsOneWidget);
    await tester.tap(find.byTooltip('Write review'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Publish'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a restaurant'), findsOneWidget);
    expect(find.text('Enter a review'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Test restaurant');
    await tester.enterText(fields.at(1), 'A very good lunch.');
    await tester.ensureVisible(find.byTooltip('4 stars'));
    await tester.tap(find.byTooltip('4 stars'));
    await tester.tap(find.text('Publish'));
    await tester.pumpAndSettle();
    expect(find.text('A very good lunch.'), findsOneWidget);

    await tester.tap(find.byTooltip('Bookmark review').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Try local demo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bookmarks'));
    await tester.pumpAndSettle();
    expect(find.text('Test restaurant'), findsOneWidget);
  }, variant: platform);

  testWidgets('filters reviews to followed diners', (tester) async {
    await enterDemo(tester);
    await tester.tap(find.byTooltip('Follow Alex Chen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Following'));
    await tester.pumpAndSettle();
    expect(find.text('Golden Noodle'), findsOneWidget);
    expect(find.text('Petit Bistro'), findsNothing);
  }, variant: platform);
}
