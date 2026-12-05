import 'package:cashbook/widgets/scallop_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ScallopBadge renders clipped icon with expected size', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: ScallopBadge(
              icon: Icons.savings_outlined,
              color: Colors.teal,
              size: 48,
              iconSize: 22,
            ),
          ),
        ),
      ),
    );

    expect(find.byType(ScallopBadge), findsOneWidget);
    expect(find.byIcon(Icons.savings_outlined), findsOneWidget);
    expect(find.byType(ClipPath), findsOneWidget);
    expect(tester.getSize(find.byType(ScallopBadge)), const Size(48, 48));
  });
}
