# df_funnel

Cohesive onboarding, paywall, and auth funnel with unified premium state for Flutter apps.

`df_funnel` coordinates the user journey from first launch to conversion:
- **Launch gate (`DfLaunchGate`)**: Sequences onboarding carousel, paywall presentation, and sign-in gates before reaching the app home.
- **Unified premium state (`dfEffectivePremiumProvider`)**: Unifies RevenueCat Pro and backend subscriptions into a single source of truth.
- **Auth & RevenueCat sync (`dfAuthRevenueCatSyncProvider`)**: Automatically identifies users, restores purchases on sign-in, and resets state on sign-out.
- **Lock UI & Upsell components**: `DfPremiumGate`, `requirePremium()`, `DfProPill`, `DfProHeroCard`, and `DfUpsellSheet` (with cooldown support).
- **Prompt interruption chain (`DfPromptChain`)**: Priority-ordered in-app interruptions spaced by event counts and cooldowns.

Supersedes `df_paywall`.

---

## Installation

```yaml
dependencies:
  df_funnel:
    git:
      url: https://github.com/JustinGuese/df_flutter_shared.git
      path: df_funnel
      ref: main
```

```dart
import 'package:df_funnel/df_funnel.dart';
```

---

## 1. Launch Gate (`DfLaunchGate`)

Wrap your main application or home route with `DfLaunchGate` to handle first-run onboarding, paywall, and login before displaying the home content.

```dart
DfLaunchGate(
  config: const DfFunnelConfig(
    steps: [
      DfFunnelStep.onboarding,
      DfFunnelStep.paywall,
      DfFunnelStep.login,
    ],
    loginMode: DfLoginMode.deferred,
    paywallPlacement: 'launch_gate',
  ),
  onboardingBuilder: (context, onComplete) => OnboardingScreen(onComplete: onComplete),
  homeBuilder: (context) => const HomeScreen(),
)
```

### Steps & Login Modes

#### `DfFunnelStep`
- `onboarding`: First-launch walkthrough or carousel.
- `paywall`: Subscription offering screen (automatically skipped if user is already premium). Skippable by default; see [Free mode](#free-mode-skippable-paywall).
- `login`: User authentication / account recovery.

#### `DfLoginMode`
- `required`: Blocks navigation until the user successfully logs in.
- `optional`: Shows a sign-in screen with an explicit skip option.
- `deferred`: Skips sign-in during launch; auth is requested on demand when accessing gated features.

---

### Free mode (skippable paywall)

`DfFunnelConfig.paywallSkippable` controls whether users can skip the paywall and use the app for free.

| Value | Behavior |
|-------|----------|
| `true` (default) | The default paywall step shows a "Maybe Later" button. Skipping marks the paywall step complete and the funnel moves on to login/home. |
| `false` | Paywall is forced. The skip button is hidden and `skipStep(DfFunnelStep.paywall)` / `completePaywall(skipped: true)` are ignored. Only a real `completePaywall()` advances. |

```dart
const DfFunnelConfig(
  steps: [DfFunnelStep.onboarding, DfFunnelStep.paywall, DfFunnelStep.login],
  paywallSkippable: false, // force the paywall; omit or true for free mode
)
```

**Custom paywall builders** (`DfLaunchGate.paywallBuilder`) only receive `onComplete`, so they must wire the skip themselves. `DfFunnelScope` wraps the step's content, so read it from a context *below* the builder, e.g. inside a `Builder`:

```dart
paywallBuilder: (context, onComplete) => Builder(
  builder: (scopeContext) {
    final scope = DfFunnelScope.of(scopeContext);
    return MyPaywall(
      onUnlocked: onComplete,
      onSkip: scope.canSkipPaywall ? scope.skipPaywall : null,
    );
  },
),
```

**Your app's own guards must honor the flag too.** The funnel persists the paywall step as done forever once skipped, so any "live guard" that re-checks entitlement (route redirects, entitlement gates around home) should skip the premium requirement when `config.paywallSkippable` is true. Otherwise free users who skipped get bounced back to the paywall.

## 2. Unified Premium State & Auth Sync

### `dfEffectivePremiumProvider`
Combines RevenueCat Pro and backend subscriptions:
- Unlocked if **RevenueCat reports Pro** (anonymous or authenticated)
- OR user is **signed in AND app backend subscription reports premium**
- If signed out, backend subscription status is ignored and returns `false`.

```dart
final isPremium = ref.watch(dfEffectivePremiumProvider);
```

### `dfAuthRevenueCatSyncProvider`
Listens to Firebase Auth state changes:
- **On sign-in**: identifies user via `DfRevenueCat.logIn(uid)`, restores purchases if not pro, invalidates subscription cache, and executes `onSynced`.
- **On sign-out**: calls `DfRevenueCat.logOut()`, clears subscription cache, and resets debug overrides.

```dart
// In your root widget or app initialization:
ref.watch(dfAuthRevenueCatSyncProvider(
  onSynced: () async {
    await ref.read(userSyncProvider).syncUserData();
  },
));
```

---

## 3. Premium Lock UI & Gating

### `DfPremiumGate`
Wraps premium content with a lock overlay when the user is not entitled. Tapping the overlay opens the paywall and automatically unlocks upon successful purchase.

```dart
DfPremiumGate(
  placement: 'ai_analysis',
  child: const AdvancedAnalyticsWidget(),
)
```

### `requirePremium`
Imperative helper for buttons or actions requiring an active subscription. Shows the paywall if the user is not entitled and returns `true` if access is granted.

```dart
final unlocked = await requirePremium(context, ref, 'export_pdf');
if (unlocked) {
  exportPdf();
}
```

### Pro Widgets
- **`DfProPill`**: Compact pill badge indicating premium features.
- **`DfProHeroCard`**: Hero card showcasing Pro features with an upgrade CTA button.
- **`DfUpsellSheet`**: Modal bottom sheet or embedded sheet supporting honest pricing (`equalButton`), plan card (`DfUpsellPlan`), customizable copy, and built-in cooldown (`DfCooldown`).

---

## 4. Prompt Interruption Chain (`DfPromptChain`)

Evaluate priority-ordered interruptions (such as review prompts, upsell sheets, or surveys) triggered by event milestones:

```dart
final chain = DfPromptChain(
  [
    DfPrompt(
      id: 'rating_prompt',
      priority: 100,
      minEvents: 5,
      cooldown: DfCooldown(const Duration(days: 30), key: 'cd_rating'),
      show: (context) => showRatingDialog(context!),
    ),
    DfPrompt(
      id: 'upsell_prompt',
      priority: 50,
      minEvents: 3,
      cooldown: DfCooldown(const Duration(days: 7), key: 'cd_upsell'),
      show: (context) => showUpsellDialog(context!),
    ),
  ],
  minEventsBetween: 3,
);

// Call when an event occurs (e.g. user completes an action):
await chain.run(completedEventsCount, context: context);
```

---

## 5. Subscription Settings (`DfSubscriptionSettingsSection`)

A pre-built settings section providing standard subscription actions:
- **Manage Subscription**: opens the OS store settings page (Apple or Google Play subscriptions) via `DfCheckout.openPortal`.
- **Customer Center**: presents the RevenueCat Customer Center modal sheet via `DfRevenueCat.presentCustomerCenter()`.
- **Restore Purchases**: triggers `DfRevenueCat.restore()` and displays success, empty, or error feedback snackbars.
- **Web Safe**: falls back gracefully with friendly user messaging on web platforms where store management is unavailable.

### Signature
```dart
class DfSubscriptionSettingsSection extends StatelessWidget {
  const DfSubscriptionSettingsSection({
    super.key,
    this.strings = const DfSubscriptionSettingsStrings(),
    this.isWeb = kIsWeb,
    this.platform,
    this.showManageSubscription = true,
    this.showCustomerCenter = true,
    this.showRestorePurchases = true,
    this.onManageSubscription,
    this.onOpenUrl,
    this.onCustomerCenter,
    this.onPresentCustomerCenter,
    this.onRestorePurchases,
    this.onRestore,
    this.onShowSnackBar,
    this.extraRows = const <Widget>[],
    this.header,
  });
}
```

### Usage
```dart
// Basic drop-in inside your app's Settings screen:
DfSubscriptionSettingsSection()

// Fully customized with overrides and custom rows:
DfSubscriptionSettingsSection(
  strings: const DfSubscriptionSettingsStrings(
    sectionHeader: 'Plan & Billing',
    manageSubscriptionSubtitle: 'Modify plan or cancel renewal',
  ),
  showCustomerCenter: true,
  showRestorePurchases: true,
  extraRows: [
    ListTile(
      leading: const Icon(Icons.help_outline),
      title: const Text('Billing FAQ'),
      onTap: () => launchFaq(),
    ),
  ],
)
```
