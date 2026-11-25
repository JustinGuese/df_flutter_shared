import 'package:df_theme/df_theme.dart';
import 'package:df_ui_widgets/df_ui_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('dfInitialsOf', () {
    test('extracts initials from full name', () {
      expect(dfInitialsOf('Mara Lindqvist'), 'ML');
    });

    test('extracts single initial for single character or word', () {
      expect(dfInitialsOf('x'), 'X');
      expect(dfInitialsOf('Single'), 'S');
    });

    test('returns ? for empty or blank name', () {
      expect(dfInitialsOf(''), '?');
      expect(dfInitialsOf('   '), '?');
    });

    test('splits on dots, hyphens, and underscores', () {
      expect(dfInitialsOf('john.doe'), 'JD');
      expect(dfInitialsOf('anne_marie'), 'AM');
      expect(dfInitialsOf('jean-luc'), 'JL');
    });

    test('takes only first two initials when multiple words exist', () {
      expect(dfInitialsOf('John Paul Jones'), 'JP');
    });
  });

  group('DfAvatar widget', () {
    testWidgets('renders initials text', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DfAvatar(name: 'Mara Lindqvist', seed: 'mara@example.com'),
          ),
        ),
      );

      expect(find.text('ML'), findsOneWidget);
    });

    testWidgets('same seed produces identical tint', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                DfAvatar(name: 'Alice A', seed: 'stable-seed-123'),
                DfAvatar(name: 'Alice B', seed: 'stable-seed-123'),
              ],
            ),
          ),
        ),
      );

      final containers = tester
          .widgetList<Container>(find.descendant(
            of: find.byType(DfAvatar),
            matching: find.byType(Container),
          ))
          .toList();

      expect(containers.length, 2);
      final deco1 = containers[0].decoration as BoxDecoration;
      final deco2 = containers[1].decoration as BoxDecoration;
      expect(deco1.color, equals(deco2.color));
    });

    testWidgets('different seeds can produce different tints', (tester) async {
      // Find two seeds that hash to different buckets modulo 5
      String? seedA;
      String? seedB;
      for (var i = 0; i < 50; i++) {
        final s = 'seed_$i';
        if (seedA == null) {
          seedA = s;
        } else if (s.hashCode.abs() % 5 != seedA.hashCode.abs() % 5) {
          seedB = s;
          break;
        }
      }
      expect(seedA, isNotNull);
      expect(seedB, isNotNull);

      await tester.pumpWidget(
        MaterialApp(
          theme: DfTheme.light(DfBrandPresets.dataFortress()),
          home: Scaffold(
            body: Column(
              children: [
                DfAvatar(name: 'User A', seed: seedA!),
                DfAvatar(name: 'User B', seed: seedB!),
              ],
            ),
          ),
        ),
      );

      final containers = tester
          .widgetList<Container>(find.descendant(
            of: find.byType(DfAvatar),
            matching: find.byType(Container),
          ))
          .toList();

      final decoA = containers[0].decoration as BoxDecoration;
      final decoB = containers[1].decoration as BoxDecoration;
      expect(decoA.color, isNot(equals(decoB.color)));
    });

    testWidgets('respects default and custom size', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                DfAvatar(name: 'Default', seed: 'def'),
                DfAvatar(name: 'Custom', seed: 'custom', size: 56),
              ],
            ),
          ),
        ),
      );

      final defaultContainer = tester.widget<Container>(
        find.descendant(
          of: find.widgetWithText(DfAvatar, 'D'),
          matching: find.byType(Container),
        ),
      );
      expect(defaultContainer.constraints?.tighten(width: 40, height: 40), isNotNull);
      final customContainer = tester.widget<Container>(
        find.descendant(
          of: find.widgetWithText(DfAvatar, 'C'),
          matching: find.byType(Container),
        ),
      );
      expect(customContainer.constraints?.tighten(width: 56, height: 56), isNotNull);
    });
  });
}
