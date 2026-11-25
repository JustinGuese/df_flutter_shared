import 'package:df_funnel/df_funnel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _buildTestApp(Widget child) {
  return ProviderScope(
    child: MaterialApp(home: Scaffold(body: child)),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('DfUpsellSheet invariants', () {
    testWidgets('renders default look with asymmetric text button', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          const DfUpsellSheet(),
        ),
      );

      expect(find.text('PRO'), findsOneWidget);
      expect(find.text('Read more, see fewer ads.'), findsOneWidget);
      expect(find.byType(FilledButton), findsOneWidget);
      expect(find.byType(TextButton), findsOneWidget);
      expect(find.byType(OutlinedButton), findsNothing);
      expect(find.byIcon(Icons.close_rounded), findsNothing);
    });

    testWidgets('renders honest pricing with equalButton, plan card and close icon', (tester) async {
      var dismissed = false;
      var ctaPressed = false;

      await tester.pumpWidget(
        _buildTestApp(
          DfUpsellSheet(
            dismissStyle: DfUpsellDismissStyle.equalButton,
            showCloseButton: true,
            headline: 'Special Headline',
            subtitle: 'Special Subtitle',
            footnote: 'Special Footnote',
            ctaLabel: 'Subscribe Now',
            plan: const DfUpsellPlan(
              name: 'Annual Plan',
              price: '\$29.99 / year',
              renewalNote: 'Renews annually until cancelled',
            ),
            onDismiss: () => dismissed = true,
            onCta: () => ctaPressed = true,
          ),
        ),
      );

      expect(find.text('Special Headline'), findsOneWidget);
      expect(find.text('Special Subtitle'), findsOneWidget);
      expect(find.text('Special Footnote'), findsOneWidget);
      expect(find.text('Annual Plan'), findsOneWidget);
      expect(find.text('\$29.99 / year'), findsOneWidget);
      expect(find.text('Renews annually until cancelled'), findsOneWidget);

      // Buttons
      expect(find.byType(OutlinedButton), findsOneWidget);
      expect(find.byType(FilledButton), findsOneWidget);
      expect(find.text('Subscribe Now'), findsOneWidget);
      expect(find.byIcon(Icons.close_rounded), findsOneWidget);

      // Tap close icon
      await tester.tap(find.byIcon(Icons.close_rounded));
      expect(dismissed, isTrue);

      // Tap cta
      await tester.tap(find.byType(FilledButton));
      expect(ctaPressed, isTrue);
    });

    testWidgets('perk with empty title renders body without leading title or space', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          const DfUpsellSheet(
            perks: [
              DfPerkItem(
                icon: Icons.check,
                title: '',
                body: 'Body only perk text',
              ),
            ],
          ),
        ),
      );

      expect(find.text('Body only perk text'), findsOneWidget);
    });

    testWidgets('DfUpsellSheet.show returns cancelled on dismiss', (tester) async {
      DfPaywallResult? result;

      await tester.pumpWidget(
        _buildTestApp(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await DfUpsellSheet.show(
                  context,
                  dismissStyle: DfUpsellDismissStyle.equalButton,
                  showCloseButton: true,
                );
              },
              child: const Text('Show Sheet'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      expect(find.byType(DfUpsellSheet), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      expect(result, equals(DfPaywallResult.cancelled));
    });

    testWidgets('DfUpsellSheet.show returns onCta result and never purchased unless stated', (tester) async {
      DfPaywallResult? result;

      await tester.pumpWidget(
        _buildTestApp(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await DfUpsellSheet.show(
                  context,
                  onCta: () => DfPaywallResult.purchased,
                );
              },
              child: const Text('Show Sheet'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      expect(result, equals(DfPaywallResult.purchased));
    });

    testWidgets('CTA closes the sheet before the presenter runs; plain void onCta still compiles', (tester) async {
      // Existing callers (e.g. a news app) pass `paywallPresenter` and a void
      // `onCta`: the sheet must be gone when the paywall opens, never stacked.
      var homeCurrentDuringPresenter = false;
      DfPaywallResult? result;

      await tester.pumpWidget(
        _buildTestApp(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await DfUpsellSheet.show(
                  context,
                  paywallPresenter: (ctx, {placement}) async {
                    // Home route is current again => the sheet route was popped
                    // (its exit animation may still be painting).
                    homeCurrentDuringPresenter =
                        ModalRoute.of(context)?.isCurrent ?? false;
                    return DfPaywallResult.restored;
                  },
                );
              },
              child: const Text('Show Sheet'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      expect(homeCurrentDuringPresenter, isTrue);
      expect(result, equals(DfPaywallResult.restored));

      // A `void Function()` onCta (the pre-existing parameter type) must still
      // be accepted by both statics and counts as "cancelled".
      BuildContext? ctx;
      await tester.pumpWidget(
        _buildTestApp(Builder(builder: (c) {
          ctx = c;
          return const SizedBox();
        })),
      );
      var voidCtaRan = false;
      final shown = DfUpsellSheet.show(ctx!, onCta: () => voidCtaRan = true);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(await shown, DfPaywallResult.cancelled);
      expect(voidCtaRan, isTrue);
    });

    testWidgets('DfUpsellSheet.maybeShow respects cooldown', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      const cooldown = DfCooldown(
        key: 'test_upsell_sheet_cooldown',
        duration: Duration(hours: 1),
      );

      BuildContext? testContext;
      await tester.pumpWidget(
        _buildTestApp(
          Builder(
            builder: (context) {
              testContext = context;
              return const SizedBox();
            },
          ),
        ),
      );

      final future1 = DfUpsellSheet.maybeShow(
        testContext!,
        cooldown: cooldown,
        prefs: prefs,
        showCloseButton: true,
      );
      await tester.pumpAndSettle();
      expect(find.byType(DfUpsellSheet), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(await future1, isTrue);

      final shown2 = await DfUpsellSheet.maybeShow(
        testContext!,
        cooldown: cooldown,
        prefs: prefs,
      );
      expect(shown2, isFalse);
    });
  });
}
