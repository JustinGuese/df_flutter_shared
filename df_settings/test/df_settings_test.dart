import 'package:df_settings/df_settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _buildTestApp(Widget child) {
  return MaterialApp(
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

enum _TestMode { off, instant, digest }

void main() {
  group('DfLegalLinksSection', () {
    testWidgets('legal links open through injectable launcher', (tester) async {
      const strings = DfSettingsStrings();
      Uri? launchedUri;

      Future<bool> fakeLauncher(Uri uri) async {
        launchedUri = uri;
        return true;
      }

      await tester.pumpWidget(
        _buildTestApp(
          DfLegalLinksSection(
            privacyPolicyUrl: 'https://example.com/privacy',
            termsOfServiceUrl: 'https://example.com/terms',
            launcher: fakeLauncher,
            showLicenses: false,
          ),
        ),
      );

      // Tap Privacy Policy
      await tester.tap(find.text(strings.privacyPolicy));
      await tester.pumpAndSettle();

      expect(launchedUri, Uri.parse('https://example.com/privacy'));

      // Tap Terms of Service
      await tester.tap(find.text(strings.termsOfService));
      await tester.pumpAndSettle();

      expect(launchedUri, Uri.parse('https://example.com/terms'));
    });

    testWidgets('shows snackbar error when launcher fails', (tester) async {
      const strings = DfSettingsStrings();

      await tester.pumpWidget(
        _buildTestApp(
          DfLegalLinksSection(
            privacyPolicyUrl: 'https://example.com/privacy',
            launcher: (_) async => false,
            showLicenses: false,
          ),
        ),
      );

      await tester.tap(find.text(strings.privacyPolicy));
      await tester.pumpAndSettle();

      expect(find.text(strings.couldNotOpenLink), findsOneWidget);
    });
  });

  group('DfDeleteAccountTile', () {
    testWidgets('delete-account requires confirmation before executing', (
      tester,
    ) async {
      const strings = DfSettingsStrings();
      var deleteCallCount = 0;

      await tester.pumpWidget(
        _buildTestApp(
          DfDeleteAccountTile(
            onDeleteAccount: () async {
              deleteCallCount++;
            },
          ),
        ),
      );

      // Tap the tile to trigger confirmation dialog
      await tester.tap(find.text(strings.deleteAccount));
      await tester.pumpAndSettle();

      // Verify confirmation dialog is visible
      expect(find.text(strings.deleteConfirmTitle), findsOneWidget);
      expect(find.text(strings.deleteConfirmBody), findsOneWidget);

      // Dismiss / Cancel deletion
      await tester.tap(find.text(strings.keepAccount));
      await tester.pumpAndSettle();

      // Verify onDeleteAccount was NOT called
      expect(deleteCallCount, 0);

      // Tap the tile again
      await tester.tap(find.text(strings.deleteAccount));
      await tester.pumpAndSettle();

      // Find all buttons with "Delete account" (tile and dialog button)
      final deleteButtons = find.text(strings.deleteAccount);
      expect(deleteButtons, findsNWidgets(2));

      // Tap the dialog confirmation button (the last one)
      await tester.tap(deleteButtons.last);
      await tester.pumpAndSettle();

      // Verify onDeleteAccount WAS called exactly once
      expect(deleteCallCount, 1);
    });
  });

  group('DfThemeModeTile', () {
    testWidgets('opens selection dialog and triggers onModeChanged', (
      tester,
    ) async {
      const strings = DfSettingsStrings();
      ThemeMode? updatedMode;

      await tester.pumpWidget(
        _buildTestApp(
          DfThemeModeTile(
            currentMode: ThemeMode.system,
            onModeChanged: (mode) {
              updatedMode = mode;
            },
          ),
        ),
      );

      // Verify current mode label is shown
      expect(find.text(strings.themeSystem), findsOneWidget);

      // Tap the tile to open dialog
      await tester.tap(find.text(strings.themeTitle));
      await tester.pumpAndSettle();

      // Verify dialog is open
      expect(find.text(strings.themeDialogTitle), findsOneWidget);

      // Select Dark mode
      await tester.tap(find.text(strings.themeDark));
      await tester.pumpAndSettle();

      // Verify callback was invoked with Dark mode
      expect(updatedMode, ThemeMode.dark);
    });
  });

  group('DfSettingsChoiceTile', () {
    final testOptions = [
      const DfSettingsChoiceOption(
        value: _TestMode.off,
        title: Text('Off'),
        subtitle: Text('Never notify'),
      ),
      const DfSettingsChoiceOption(
        value: _TestMode.instant,
        title: Text('Instant'),
        subtitle: Text('Notify on every email'),
      ),
      const DfSettingsChoiceOption(
        value: _TestMode.digest,
        title: Text('Daily digest'),
        subtitle: Text('One notification daily'),
      ),
    ];

    testWidgets('displays current choice title as subtitle by default', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildTestApp(
          DfSettingsChoiceTile<_TestMode>(
            title: const Text('Notifications'),
            selected: _TestMode.instant,
            options: testOptions,
            onSelected: (_) {},
          ),
        ),
      );

      expect(find.text('Notifications'), findsOneWidget);
      // The selected option's title is displayed as the tile subtitle
      expect(find.text('Instant'), findsOneWidget);
    });

    testWidgets('opens bottom sheet and selects a new option', (tester) async {
      _TestMode? selectedMode;

      await tester.pumpWidget(
        _buildTestApp(
          DfSettingsChoiceTile<_TestMode>(
            title: const Text('Notification mode'),
            selected: _TestMode.off,
            options: testOptions,
            onSelected: (mode) {
              selectedMode = mode;
            },
          ),
        ),
      );

      // Tap tile to open bottom sheet
      await tester.tap(find.text('Notification mode'));
      await tester.pumpAndSettle();

      // Bottom sheet header title and options with subtitles are visible
      expect(find.text('Never notify'), findsOneWidget);
      expect(find.text('Notify on every email'), findsOneWidget);
      expect(find.text('Daily digest'), findsOneWidget);

      // Tap "Instant" option
      await tester.tap(find.text('Notify on every email'));
      await tester.pumpAndSettle();

      // Sheet is dismissed and callback received new value
      expect(selectedMode, _TestMode.instant);
      expect(find.text('Never notify'), findsNothing);
    });

    testWidgets('selecting same option dismisses sheet without callback', (
      tester,
    ) async {
      var callCount = 0;

      await tester.pumpWidget(
        _buildTestApp(
          DfSettingsChoiceTile<_TestMode>(
            title: const Text('Notification mode'),
            selected: _TestMode.instant,
            options: testOptions,
            onSelected: (_) {
              callCount++;
            },
          ),
        ),
      );

      // Open sheet
      await tester.tap(find.text('Notification mode'));
      await tester.pumpAndSettle();

      // Tap already selected option
      await tester.tap(find.text('Notify on every email'));
      await tester.pumpAndSettle();

      expect(callCount, 0);
      expect(find.text('Never notify'), findsNothing);
    });

    testWidgets('disabled tile does not open bottom sheet', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          DfSettingsChoiceTile<_TestMode>(
            title: const Text('Notification mode'),
            selected: _TestMode.off,
            options: testOptions,
            enabled: false,
            onSelected: (_) {},
          ),
        ),
      );

      await tester.tap(find.text('Notification mode'));
      await tester.pumpAndSettle();

      expect(find.text('Never notify'), findsNothing);
    });

    testWidgets('supports DfSettingsChoiceTile.text and DfSettingsChoiceOption.text', (
      tester,
    ) async {
      String? chosen;

      await tester.pumpWidget(
        _buildTestApp(
          DfSettingsChoiceTile<String>.text(
            title: 'Frequency',
            selected: 'daily',
            options: [
              DfSettingsChoiceOption.text(
                value: 'hourly',
                label: 'Hourly',
                description: 'Every 60 minutes',
              ),
              DfSettingsChoiceOption.text(
                value: 'daily',
                label: 'Daily',
                description: 'Once a day',
              ),
            ],
            onSelected: (val) => chosen = val,
          ),
        ),
      );

      expect(find.text('Frequency'), findsOneWidget);
      expect(find.text('Daily'), findsOneWidget);

      await tester.tap(find.text('Frequency'));
      await tester.pumpAndSettle();

      expect(find.text('Every 60 minutes'), findsOneWidget);

      await tester.tap(find.text('Hourly'));
      await tester.pumpAndSettle();

      expect(chosen, 'hourly');
    });

    testWidgets('respects selectedLabelBuilder when provided', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          DfSettingsChoiceTile<_TestMode>(
            title: const Text('Mode'),
            selected: _TestMode.digest,
            options: testOptions,
            selectedLabelBuilder: (mode) => Text('Custom: ${mode.name}'),
            onSelected: (_) {},
          ),
        ),
      );

      expect(find.text('Custom: digest'), findsOneWidget);
    });

    test('DfSettingsChoiceStrings defaults and German localization', () {
      const en = DfSettingsChoiceStrings();
      expect(en.close, 'Close');
      expect(en.chooseOption, 'Choose option');

      const de = DfSettingsChoiceStrings.de();
      expect(de.close, 'Schließen');
      expect(de.chooseOption, 'Option auswählen');

      final fromSettings = DfSettingsChoiceStrings.from(
        const DfSettingsStrings.de(),
      );
      expect(fromSettings.cancel, 'Abbrechen');
      expect(fromSettings.close, 'Schließen');
    });
  });
}
