import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/app/config/app_config.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:go_router/go_router.dart';
import 'package:liftflow/app/router/app_route_paths.dart';
import 'package:liftflow/app/theme/app_colors.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/auth/domain/auth_repository.dart';
import 'package:liftflow/shared/design_system/liftflow_brand_mark.dart';
import 'package:liftflow/shared/design_system/liftflow_scaffold.dart';
import 'package:liftflow/shared/design_system/primary_lime_button.dart';

enum _AccountMode { signIn, createAccount, resetPassword, updatePassword }

class AccountAccessScreen extends ConsumerStatefulWidget {
  const AccountAccessScreen({super.key, this.createAccount = false});

  final bool createAccount;

  @override
  ConsumerState<AccountAccessScreen> createState() =>
      _AccountAccessScreenState();
}

class _AccountAccessScreenState extends ConsumerState<AccountAccessScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  late _AccountMode _mode;
  bool _busy = false;
  bool _obscurePassword = true;
  String? _error;
  String? _notice;

  @override
  void initState() {
    super.initState();
    _mode = widget.createAccount
        ? _AccountMode.createAccount
        : _AccountMode.signIn;
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  void _changeMode(_AccountMode mode) {
    if (_busy) return;
    setState(() {
      final email = _email.text;
      _mode = mode;
      _error = null;
      _notice = null;
      _password.clear();
      _confirmPassword.clear();
      _formKey.currentState?.reset();
      _email.text = email;
    });
  }

  Future<void> _submit(_AccountMode mode) async {
    if (_busy || !(_formKey.currentState?.validate() ?? false)) return;
    final repository = ref.read(authRepositoryProvider);
    if (!repository.isConfigured) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      switch (mode) {
        case _AccountMode.signIn:
          await repository.signIn(_email.text.trim(), _password.text);
        case _AccountMode.createAccount:
          final signedIn = await repository.signUp(
            _email.text.trim(),
            _password.text,
          );
          if (!signedIn && mounted) {
            setState(() {
              _mode = _AccountMode.signIn;
              _notice =
                  'Check your email to confirm your account, then sign in.';
              _password.clear();
              _confirmPassword.clear();
            });
          }
        case _AccountMode.resetPassword:
          await repository.sendPasswordReset(_email.text.trim());
          if (mounted) {
            setState(() {
              _notice = 'If this address has an account, check your email for a reset link.';
            });
          }
        case _AccountMode.updatePassword:
          await repository.updatePassword(_password.text);
          // Re-read recovery mode after updateUser's event, which can arrive
          // before the adapter has cleared its recovery flag.
          ref.invalidate(authUserProvider);
          if (mounted) {
            setState(() {
              _notice = 'Your password has been updated.';
              _password.clear();
              _confirmPassword.clear();
            });
          }
      }
    } on AuthFailure catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Something went wrong. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _appleSignIn() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      await ref.read(authRepositoryProvider).signInWithApple();
      if (mounted) {
        setState(() {
          _notice = 'Complete Apple sign-in in the browser to continue.';
        });
      }
    } on AuthFailure catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Could not open Apple sign-in. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openLegal(String url) async {
    try {
      if (await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      )) {
        return;
      }
    } catch (_) {
      // Keep browser/plugin failures recoverable without exposing internals.
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open this document. Please try again.'),
        ),
      );
    }
  }

  Future<void> _cancelRecovery() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(authRepositoryProvider).signOut();
    } on AuthFailure catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(appConfigProvider);
    ref.watch(authUserProvider);
    final repository = ref.watch(authRepositoryProvider);
    final mode = repository.isPasswordRecovery
        ? _AccountMode.updatePassword
        : _mode;
    final isReset = mode == _AccountMode.resetPassword;
    final isRecovery = mode == _AccountMode.updatePassword;
    final isCreating = mode == _AccountMode.createAccount;
    final actionLabel = switch (mode) {
      _AccountMode.signIn => 'SIGN IN',
      _AccountMode.createAccount => 'CREATE ACCOUNT',
      _AccountMode.resetPassword => 'SEND RESET LINK',
      _AccountMode.updatePassword => 'SAVE NEW PASSWORD',
    };

    return LiftFlowScaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to Welcome',
          onPressed: _busy ? null : () => context.go(AppRoutePaths.welcome),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: AutofillGroup(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: LiftFlowBrandMark(size: 60)),
                    const SizedBox(height: 24),
                    Text(
                      isRecovery
                          ? 'CHOOSE A NEW PASSWORD'
                          : isReset
                          ? 'LET’S GET YOU BACK IN'
                          : 'YOUR STRONGER STARTS HERE',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      isRecovery
                          ? 'Save a new password for your account.'
                          : isReset
                          ? 'We’ll email a link so you can reset your password.'
                          : isCreating
                          ? 'Create your account to personalize your training.'
                          : 'Sign in to continue your training.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(color: AppColors.textSecondary),
                    ),
                    if (!repository.isConfigured) ...[
                      const SizedBox(height: 24),
                      _AccountMessage(
                        message: ref.watch(authSetupMessageProvider),
                      ),
                    ],
                    const SizedBox(height: 24),
                    if (!isRecovery) ...[
                      TextFormField(
                        key: const Key('auth-email'),
                        controller: _email,
                        enabled: !_busy && repository.isConfigured,
                        decoration: const InputDecoration(labelText: 'Email'),
                        autofillHints: const [AutofillHints.email],
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: isReset
                            ? TextInputAction.done
                            : TextInputAction.next,
                        autocorrect: false,
                        validator: validateAuthEmail,
                        onFieldSubmitted: (_) {
                          if (isReset) _submit(mode);
                        },
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (!isReset) ...[
                      TextFormField(
                        key: const Key('auth-password'),
                        controller: _password,
                        enabled: !_busy && repository.isConfigured,
                        decoration: InputDecoration(
                          labelText: isRecovery ? 'New password' : 'Password',
                          suffixIcon: IconButton(
                            tooltip: _obscurePassword
                                ? 'Show password'
                                : 'Hide password',
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        autofillHints: [
                          isCreating || isRecovery
                              ? AutofillHints.newPassword
                              : AutofillHints.password,
                        ],
                        obscureText: _obscurePassword,
                        enableSuggestions: false,
                        autocorrect: false,
                        validator: isCreating || isRecovery
                            ? validateNewPassword
                            : (value) => (value ?? '').isEmpty
                                  ? 'Enter your password.'
                                  : null,
                        textInputAction: isCreating || isRecovery
                            ? TextInputAction.next
                            : TextInputAction.done,
                        onFieldSubmitted: (_) {
                          if (!isCreating && !isRecovery) _submit(mode);
                        },
                      ),
                      if (isCreating || isRecovery) ...[
                        const SizedBox(height: 16),
                        TextFormField(
                          key: const Key('auth-confirm-password'),
                          controller: _confirmPassword,
                          enabled: !_busy && repository.isConfigured,
                          obscureText: _obscurePassword,
                          autocorrect: false,
                          enableSuggestions: false,
                          decoration: const InputDecoration(
                            labelText: 'Confirm password',
                          ),
                          validator: (value) => value != _password.text
                              ? 'Your passwords do not match.'
                              : null,
                          onFieldSubmitted: (_) => _submit(mode),
                        ),
                      ],
                    ],
                    if (_error != null) ...[
                      const SizedBox(height: 16),
                      _AccountMessage(message: _error!, isError: true),
                    ],
                    if (_notice != null) ...[
                      const SizedBox(height: 16),
                      _AccountMessage(message: _notice!),
                    ],
                    const SizedBox(height: 24),
                    PrimaryLimeButton(
                      label: actionLabel,
                      isLoading: _busy,
                      onPressed: repository.isConfigured
                          ? () => _submit(mode)
                          : null,
                    ),
                    if (!isReset && !isRecovery) ...[
                      if (ref.watch(authAppleEnabledProvider) &&
                          repository.isConfigured) ...[
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _busy ? null : _appleSignIn,
                          icon: const Icon(Icons.apple),
                          label: const Text('Continue with Apple'),
                        ),
                      ],
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => _changeMode(
                                isCreating
                                    ? _AccountMode.signIn
                                    : _AccountMode.createAccount,
                              ),
                        child: Text(
                          isCreating
                              ? 'Already have an account? Sign in'
                              : 'New to LiftFlow? Create an account',
                        ),
                      ),
                      if (!isCreating)
                        TextButton(
                          onPressed: _busy
                              ? null
                              : () => _changeMode(_AccountMode.resetPassword),
                          child: const Text('Forgot password?'),
                        ),
                    ],
                    if (isReset)
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => _changeMode(_AccountMode.signIn),
                        child: const Text('Back to sign in'),
                      ),
                    if (isRecovery)
                      TextButton(
                        onPressed: _busy ? null : _cancelRecovery,
                        child: const Text('Cancel password reset'),
                      ),
                    if (config.hasLegalConfiguration)
                      Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          TextButton(
                            onPressed: () => _openLegal(config.termsUrl),
                            child: const Text('Terms of Use'),
                          ),
                          TextButton(
                            onPressed: () => _openLegal(config.privacyUrl),
                            child: const Text('Privacy Policy'),
                          ),
                        ],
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
}

class _AccountMessage extends StatelessWidget {
  const _AccountMessage({required this.message, this.isError = false});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isError ? AppColors.dangerContainer : AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        message,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: isError ? AppColors.danger : AppColors.textPrimary,
        ),
      ),
    ),
  );
}
