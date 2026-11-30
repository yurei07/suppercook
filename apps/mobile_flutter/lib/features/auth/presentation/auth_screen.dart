// Auth screen: email sign-in/registration and code verification sheets.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/app_providers.dart';
import '../../../core/extensions.dart';
import '../../../core/preferences.dart';
import '../../../data/api/auth_repository.dart';
import '../../../data/providers/auth_provider.dart';
import '../../../shared/widgets/app_background.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_cards.dart';

class AuthScreen extends ConsumerWidget {
  const AuthScreen({super.key});

  void _continueAsGuest(BuildContext context, WidgetRef ref) {
    _goNext(context, ref);
  }

  /// After auth: if onboarding is not complete — profile setup, otherwise home.
  void _goNext(BuildContext context, WidgetRef ref) {
    final prefs = ref.read(sharedPreferencesProvider);
    final onboarded = isOnboardingComplete(prefs);
    context.go(onboarded ? '/home' : '/setup');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: context.pagePadding,
                vertical: AppSpacing.xl,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: LogoMark(size: 52)),
                    const SizedBox(height: AppSpacing.xxl),
                    Text(
                      l10n.authTitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      l10n.authSubtitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    _SocialButton(
                      leading: const Icon(Icons.mail_outline_rounded, size: 21),
                      label: l10n.continueWithEmail,
                      onPressed: () => _showEmailSheet(context, ref),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                          ),
                          child: Text(
                            l10n.orLabel,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextButton(
                      onPressed: () => _continueAsGuest(context, ref),
                      child: Text(l10n.continueAsGuest),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      l10n.authTerms,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showEmailSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => _EmailAuthSheet(
        onAuthenticated: () {
          Navigator.of(sheetContext).pop();
          _goNext(context, ref);
        },
      ),
    );
  }
}

class _EmailAuthSheet extends StatefulWidget {
  final VoidCallback onAuthenticated;

  const _EmailAuthSheet({required this.onAuthenticated});

  @override
  State<_EmailAuthSheet> createState() => _EmailAuthSheetState();
}

class _EmailAuthSheetState extends State<_EmailAuthSheet> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  bool get _emailValid {
    final email = _emailController.text.trim();
    return email.contains('@') && email.contains('.') && !email.contains(' ');
  }

  bool get _passwordValid => _passwordController.text.length >= 8;

  String? _validate({required bool createAccount}) {
    final l10n = context.l10n;
    if (!_emailValid) return l10n.authInvalidEmail;
    if (!_passwordValid) return l10n.authShortPassword;
    if (createAccount && _passwordController.text != _confirmController.text) {
      return l10n.passwordsDontMatch;
    }
    return null;
  }

  Future<void> _submit({required bool createAccount}) async {
    final validationError = _validate(createAccount: createAccount);
    if (validationError != null) {
      setState(() => _error = validationError);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });

    final ref = ProviderScope.containerOf(context, listen: false);
    final notifier = ref.read(authProvider.notifier);
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    try {
      if (createAccount) {
        await notifier.register(email: email, password: password);
        if (!mounted) return;
        // Email registered — now the code from the email.
        Navigator.of(context).pop();
        _showVerifySheet(context, email);
      } else {
        await notifier.signIn(email: email, password: password);
        if (!mounted) return;
        widget.onAuthenticated();
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        if (e.kind == AuthError.notVerified) {
          // Registered but email not verified → code from the email.
          Navigator.of(context).pop();
          _showVerifySheet(context, email);
          return;
        }
        _error = switch (e.kind) {
          AuthError.emailTaken => context.l10n.emailTaken,
          AuthError.invalidCredentials => context.l10n.authFailed,
          AuthError.notVerified => context.l10n.accountNotVerified,
          AuthError.network => context.l10n.authNetworkError,
          AuthError.other => context.l10n.authFailed,
        };
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = context.l10n.authNetworkError;
      });
    }
  }

  void _showVerifySheet(BuildContext context, String email) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _VerifySheet(
        email: email,
        onVerified: widget.onAuthenticated,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.sm,
        AppSpacing.xl,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.signIn,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.lg),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: InputDecoration(labelText: l10n.emailLabel),
            onChanged: (_) => setState(() => _error = null),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _passwordController,
            obscureText: true,
            autofillHints: const [AutofillHints.newPassword],
            decoration: InputDecoration(labelText: l10n.passwordLabel),
            onChanged: (_) => setState(() => _error = null),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _confirmController,
            obscureText: true,
            autofillHints: const [AutofillHints.newPassword],
            decoration:
                InputDecoration(labelText: l10n.confirmPasswordLabel),
            onChanged: (_) => setState(() => _error = null),
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              _error!,
              style: const TextStyle(
                color: AppColors.error,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          AppPrimaryButton(
            label: l10n.signIn,
            loading: _busy,
            onPressed: _busy ? null : () => _submit(createAccount: false),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed:
                _busy ? null : () => _submit(createAccount: true),
            child: Text(l10n.createAccount),
          ),
        ],
      ),
    );
  }
}

/// Code from the email: 6 digits → /auth/verify → done.
class _VerifySheet extends StatefulWidget {
  final String email;
  final VoidCallback onVerified;

  const _VerifySheet({required this.email, required this.onVerified});

  @override
  State<_VerifySheet> createState() => _VerifySheetState();
}

class _VerifySheetState extends State<_VerifySheet> {
  final _codeController = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final code = _codeController.text.trim();
    if (code.length != 6) {
      setState(() => _error = context.l10n.verifyFailed);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });

    final ref = ProviderScope.containerOf(context, listen: false);
    try {
      await ref.read(authProvider.notifier).verifyCode(
            email: widget.email,
            code: code,
          );
      if (!mounted) return;
      widget.onVerified();
    } on AuthException {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = context.l10n.verifyFailed;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = context.l10n.authNetworkError;
      });
    }
  }

  Future<void> _resend() async {
    final ref = ProviderScope.containerOf(context, listen: false);
    try {
      await ref.read(authProvider.notifier).resendCode(email: widget.email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.codeResent)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.authNetworkError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.sm,
        AppSpacing.xl,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.verifyTitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.verifySubtitle(widget.email),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          TextField(
            controller: _codeController,
            keyboardType: TextInputType.number,
            maxLength: 6,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              letterSpacing: 12,
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              labelText: l10n.verifyCodeHint,
              counterText: '',
            ),
            onSubmitted: (_) => _submit(),
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.error,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          AppPrimaryButton(
            label: l10n.verifyButton,
            loading: _busy,
            onPressed: _busy ? null : _submit,
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: _busy ? null : _resend,
            child: Text(l10n.resendCode),
          ),
        ],
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final Widget leading;
  final String label;
  final VoidCallback onPressed;

  const _SocialButton({
    required this.leading,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceElevated,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: AppColors.borderSoft),
          ),
          child: Row(
            children: [
              SizedBox(width: 26, child: Center(child: leading)),
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: AppTypography.sans,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 26),
            ],
          ),
        ),
      ),
    );
  }
}
