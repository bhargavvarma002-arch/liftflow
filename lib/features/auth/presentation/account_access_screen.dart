import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:liftflow/app/router/app_route_paths.dart';
import 'package:liftflow/app/config/app_config.dart';
import 'package:liftflow/app/theme/app_colors.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/auth/domain/auth_repository.dart';
import 'package:liftflow/shared/design_system/liftflow_brand_mark.dart';
import 'package:liftflow/shared/design_system/liftflow_scaffold.dart';
import 'package:url_launcher/url_launcher.dart';

/// The same provider flow creates a new account or opens an existing account.
/// The legacy constructor argument keeps old deep links compatible; it never
/// selects a password form.
class AccountAccessScreen extends ConsumerStatefulWidget {
  const AccountAccessScreen({super.key, this.createAccount = false});
  final bool createAccount;

  @override
  ConsumerState<AccountAccessScreen> createState() => _AccountAccessScreenState();
}

class _AccountAccessScreenState extends ConsumerState<AccountAccessScreen>
    with WidgetsBindingObserver {
  bool _launching = false;
  bool _waiting = false;
  bool _leftApp = false;
  String? _notice;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_waiting && state != AppLifecycleState.resumed) _leftApp = true;
    if (state == AppLifecycleState.resumed && _waiting && _leftApp && mounted) {
      // A provider callback can arrive after app resume. We never manufacture
      // an authenticated user or treat browser cancellation as login success.
      setState(() {
        _waiting = false;
        _leftApp = false;
        _notice = ref.read(authRepositoryProvider).currentUser == null
            ? 'If you closed sign-in, try again when you are ready.'
            : null;
      });
    }
  }

  Future<void> _signIn({required bool apple}) async {
    if (_launching || _waiting) return;
    final auth = ref.read(authRepositoryProvider);
    if (!auth.isConfigured || auth.isPasswordRecovery) return;
    ref.read(authCallbackErrorProvider.notifier).clear();
    setState(() {
      _launching = true;
      _waiting = true;
      _leftApp = false;
      _notice = null;
      _error = null;
    });
    try {
      if (apple) {
        await auth.signInWithApple();
      } else if (auth is SocialAuthRepository) {
        await auth.signInWithGoogle();
      } else {
        throw const AuthFailure('Google sign-in is not available in this build.');
      }
      if (mounted) {
        setState(() => _notice =
            'Complete ${apple ? 'Apple' : 'Google'} sign-in in your browser. Your account opens after confirmation.');
      }
    } on AuthFailure catch (error) {
      if (mounted) setState(() { _error = error.message; _waiting = false; });
    } catch (_) {
      if (mounted) setState(() { _error = 'Could not open sign-in. Check your connection and try again.'; _waiting = false; });
    } finally {
      if (mounted) setState(() => _launching = false);
    }
  }

  Future<void> _openLegal(String value) async {
    final uri = Uri.tryParse(value);
    try {
      if (uri == null || uri.scheme != 'https' ||
          !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        throw const AuthFailure('This document could not be opened.');
      }
    } catch (_) {
      if (mounted) setState(() => _error = 'This document could not be opened. Please try again.');
    }
  }

  void _help() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Help with sign-in'),
      content: const SingleChildScrollView(child: Text(
        'Use the same Google or Apple account each time. The first sign-in needs an internet connection. After signing in, saved workouts remain available offline.\n\n'
        'Account recovery is managed by Google or Apple. LiftFlow does not ask for a separate password.\n\n'
        'If you previously used a password account or a different provider, contact support before changing providers. Separate accounts are never combined by matching an email address in this app.',
      )),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Got it'))],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authRepositoryProvider);
    final config = ref.watch(appConfigProvider);
    final callbackError = ref.watch(authCallbackErrorProvider);
    ref.listen(authCallbackErrorProvider, (_, next) {
      if (next != null && mounted) setState(() { _waiting = false; _launching = false; });
    });
    final busy = _launching || _waiting;
    final configured = auth.isConfigured && auth is SocialAuthRepository;
    final ios = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
    final appleEnabled = ref.watch(authAppleEnabledProvider);
    final error = _error ?? callbackError;
    return LiftFlowScaffold(
      appBar: AppBar(leading: IconButton(
        tooltip: 'Back', onPressed: () {
          final router = GoRouter.maybeOf(context);
          if (router != null) { router.go(AppRoutePaths.welcome); }
          else { Navigator.of(context).maybePop(); }
        },
        icon: const Icon(Icons.arrow_back_rounded),
      )),
      body: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Center(child: LiftFlowBrandMark(size: 80)),
            const SizedBox(height: 30),
            Text('YOUR STRONGER STARTS HERE', textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            const Text('One account for your workouts, progress and training preferences.', textAlign: TextAlign.center),
            const SizedBox(height: 30),
            if (!configured) ...[
              _message(ref.watch(authSetupMessageProvider)),
              const SizedBox(height: 18),
            ],
            if (auth.isPasswordRecovery) ...[
              _message('This older password link is no longer used by this release. Return to provider sign-in to continue.'),
              TextButton(onPressed: busy ? null : () async {
                try { await auth.signOut(); ref.invalidate(authUserProvider); if (mounted) setState(() {}); }
                catch (_) { if (mounted) setState(() => _error = 'Could not close that session. Please retry.'); }
              }, child: const Text('Return to provider sign-in')),
            ],
            FilledButton.icon(
              key: const Key('google-sign-in'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56), backgroundColor: Colors.white, foregroundColor: const Color(0xff1f1f1f)),
              onPressed: !configured || busy || auth.isPasswordRecovery ? null : () => _signIn(apple: false),
              icon: _launching ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Image.asset('assets/images/google_g.png', width: 20, height: 20, excludeFromSemantics: true),
              label: const Text('Continue with Google'),
            ),
            if (ios) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                key: const Key('apple-sign-in'),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                onPressed: !auth.isConfigured || !appleEnabled || busy || auth.isPasswordRecovery ? null : () => _signIn(apple: true),
                icon: const Icon(Icons.apple), label: const Text('Continue with Apple'),
              ),
              if (!appleEnabled) const Padding(padding: EdgeInsets.only(top: 8), child: Text('Apple sign-in is awaiting account setup.', textAlign: TextAlign.center)),
            ],
            if (_notice != null) Padding(padding: const EdgeInsets.only(top: 20), child: Semantics(liveRegion: true, child: Text(_notice!))),
            if (error != null) Padding(padding: const EdgeInsets.only(top: 16), child: Semantics(liveRegion: true, child: Text(error, style: const TextStyle(color: AppColors.danger)))),
            if (_waiting && !_launching) TextButton(onPressed: () => setState(() {
              _waiting = false; _notice = 'No new sign-in has been confirmed. You can try again.';
            }), child: const Text('I closed the sign-in browser')),
            const SizedBox(height: 16),
            TextButton(onPressed: _help, child: const Text('Help with sign-in')),
            const SizedBox(height: 20),
            const Text('New here? Your first successful sign-in creates your account. Returning? Use the same provider to continue.', textAlign: TextAlign.center),
            const SizedBox(height: 18),
            Wrap(alignment: WrapAlignment.center, spacing: 12, children: [
              TextButton(onPressed: config.hasLegalConfiguration ? () => _openLegal(config.privacyUrl) : null, child: const Text('Privacy Policy')),
              TextButton(onPressed: config.hasLegalConfiguration ? () => _openLegal(config.termsUrl) : null, child: const Text('Terms of Use')),
            ]),
          ]),
        ),
      )),
    );
  }

  Widget _message(String message) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
    child: Text(message),
  );
}
