import 'package:df_theme/df_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'models.dart';
import 'rest_auth_providers.dart';
import 'rest_sign_in_strings.dart';

/// Modal bottom sheet for email and password authentication via Firebase REST.
///
/// Supports sign in and account creation. Styled with [DfTokens] from `context.df`.
class DfRestSignInSheet extends ConsumerStatefulWidget {
  const DfRestSignInSheet({
    super.key,
    this.strings = const DfRestSignInStrings(),
    this.onSignedIn,
    this.initialIsCreateAccount = false,
  });

  final DfRestSignInStrings strings;
  final VoidCallback? onSignedIn;
  final bool initialIsCreateAccount;

  static Future<FirebaseRestUser?> show(
    BuildContext context, {
    DfRestSignInStrings strings = const DfRestSignInStrings(),
    VoidCallback? onSignedIn,
    bool initialIsCreateAccount = false,
  }) =>
      showModalBottomSheet<FirebaseRestUser>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => DfRestSignInSheet(
          strings: strings, onSignedIn: onSignedIn, initialIsCreateAccount: initialIsCreateAccount,
        ),
      );

  @override
  ConsumerState<DfRestSignInSheet> createState() => _DfRestSignInSheetState();
}

class _DfRestSignInSheetState extends ConsumerState<DfRestSignInSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;

  late bool _isCreateAccount;
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _isCreateAccount = widget.initialIsCreateAccount;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return widget.strings.emailRequiredError;
    return (!t.contains('@') || !t.contains('.')) ? widget.strings.emailInvalidError : null;
  }

  String? _validatePassword(String? v) {
    final t = v ?? '';
    if (t.isEmpty) return widget.strings.passwordRequiredError;
    return t.length < 6 ? widget.strings.passwordTooShortError : null;
  }

  Future<void> _handleSubmit() async {
    if (_isLoading || !_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final auth = ref.read(dfFirebaseRestAuthProvider);
      final email = _emailController.text.trim();
      final password = _passwordController.text;
      final user = _isCreateAccount
          ? await auth.createUserWithEmailAndPassword(email, password)
          : await auth.signInWithEmailAndPassword(email, password);

      widget.onSignedIn?.call();
      if (mounted) Navigator.of(context).pop(user);
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = widget.strings.errorMessage(e);
        });
      }
    }
  }

  void _toggleMode() => setState(() {
        _isCreateAccount = !_isCreateAccount;
        _errorMessage = null;
      });

  @override
  Widget build(BuildContext context) {
    final df = context.df;
    final theme = Theme.of(context);
    final s = widget.strings;

    return Container(
      decoration: BoxDecoration(
        color: df.colors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(df.shape.xl)),
      ),
      padding: EdgeInsets.only(
        left: df.spacing.lg,
        right: df.spacing.lg,
        top: df.spacing.lg,
        bottom: df.spacing.lg + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: df.spacing.xlPlus,
                    height: df.spacing.xxs,
                    decoration: BoxDecoration(
                      color: df.colors.hairline,
                      borderRadius: df.shape.radiusPill,
                    ),
                  ),
                ),
                SizedBox(height: df.spacing.mdPlus),
                Text(
                  _isCreateAccount ? s.createAccountTitle : s.title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: df.colors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: df.spacing.sm),
                Text(
                  _isCreateAccount ? s.createAccountSubtitle : s.subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: df.colors.textSecondary,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (_errorMessage != null) ...[
                  SizedBox(height: df.spacing.md),
                  Container(
                    padding: EdgeInsets.all(df.spacing.sm),
                    decoration: BoxDecoration(
                      color: df.colors.error.bg,
                      borderRadius: BorderRadius.circular(df.shape.sm),
                      border: Border.all(color: df.colors.error.soft),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: df.colors.error.deep),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
                SizedBox(height: df.spacing.lg),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  enabled: !_isLoading,
                  decoration: InputDecoration(
                    labelText: s.emailLabel,
                    hintText: s.emailHint,
                    prefixIcon: const Icon(Icons.email_outlined),
                  ),
                  validator: _validateEmail,
                ),
                SizedBox(height: df.spacing.md),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  enabled: !_isLoading,
                  decoration: InputDecoration(
                    labelText: s.passwordLabel,
                    hintText: s.passwordHint,
                    prefixIcon: const Icon(Icons.lock_outlined),
                    suffixIcon: IconButton(
                      icon: Icon(_obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  validator: _validatePassword,
                ),
                SizedBox(height: df.spacing.lg),
                ElevatedButton(
                  onPressed: _isLoading ? null : _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: df.colors.brand.base,
                    foregroundColor: df.colors.surface,
                    padding: EdgeInsets.symmetric(vertical: df.shape.md),
                    shape: RoundedRectangleBorder(borderRadius: df.shape.radiusButton),
                  ),
                  child: _isLoading
                      ? SizedBox(
                          width: df.spacing.lg,
                          height: df.spacing.lg,
                          child: CircularProgressIndicator(strokeWidth: 2, color: df.colors.surface),
                        )
                      : Text(_isCreateAccount ? s.createAccountButton : s.signInButton),
                ),
                SizedBox(height: df.spacing.sm),
                TextButton(
                  onPressed: _isLoading ? null : _toggleMode,
                  child: Text(_isCreateAccount ? s.switchToSignInButton : s.switchToCreateAccountButton),
                ),
                TextButton(
                  onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                  child: Text(s.cancelButton),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
