import 'package:cashbook/core/theme/app_colors.dart';
import 'package:cashbook/providers/settings_provider.dart';
import 'package:cashbook/services/database_service.dart';
import 'package:cashbook/widgets/personalize_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _FakeDb implements DatabaseService {
  final Map<String, String> store = {};

  @override
  Future<String?> getSetting(String key) async => store[key];

  @override
  Future<void> setSetting(String key, String value) async {
    store[key] = value;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('PersonalizePanel updates mode, swatch, and backdrop', (
    tester,
  ) async {
    final db = _FakeDb();
    final settings = SettingsProvider(db);

    await tester.pumpWidget(
      ChangeNotifierProvider<SettingsProvider>.value(
        value: settings,
        child: const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: PersonalizePanel()),
          ),
        ),
      ),
    );

    expect(find.text('Theme Mode'), findsOneWidget);
    expect(find.text('Theme Color'), findsOneWidget);
    expect(find.text('Backgrounds'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(settings.themeMode, ThemeMode.dark);

    await tester.tap(find.byTooltip('Purple'));
    await tester.pumpAndSettle();
    expect(settings.materialPalette, MaterialPalette.purple);

    await tester.tap(find.text('Lavender'));
    await tester.pumpAndSettle();
    expect(settings.appBackdrop, AppBackdrop.lavender);
  });
}
