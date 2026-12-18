import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/validators.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../widgets/auth_widgets.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.authService});

  /// Injectable for tests; defaults to the real DummyJSON service.
  final AuthService? authService;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _passwordFocus = FocusNode();
  late final AuthService _auth = widget.authService ?? AuthService();

  /// True while a login request is in flight. Checked and set synchronously
  /// (before any `await`), so double taps / keyboard "Done" spam can never
  /// send a second request.
  bool _isLoading = false;

  bool get _canSubmit =>
      _identifierCtrl.text.trim().isNotEmpty && _passwordCtrl.text.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _identifierCtrl.addListener(_refresh);
    _passwordCtrl.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _identifierCtrl.dispose();
    _passwordCtrl.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    // 1) Lock: ignore every press while a request is already running.
    if (_isLoading) {
      debugPrint('[LOGIN] ⛔ Ignored extra press — request already in progress');
      return;
    }
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      showAppSnackBar(
        context,
        'Please fix the highlighted fields.',
        type: SnackType.error,
      );
      return;
    }

    setState(() => _isLoading = true);
    debugPrint('[LOGIN] 🔒 Locked — sending request…');
    try {
      final user = await _auth.login(
        username: _identifierCtrl.text.trim(),
        password: _passwordCtrl.text,
      );
      if (!mounted) return;
      showAppSnackBar(
        context,
        'Welcome, ${user.displayName}!',
        type: SnackType.success,
      );
    } on ApiException catch (e) {
      debugPrint('[LOGIN] ❌ ${e.message}');
      if (!mounted) return;
      showAppSnackBar(context, e.message, type: SnackType.error);
    } catch (e) {
      debugPrint('[LOGIN] ❌ Unexpected error: $e');
      if (!mounted) return;
      showAppSnackBar(
        context,
        'Something went wrong. Please try again.',
        type: SnackType.error,
      );
    } finally {
      // 2) Always unlock, even if the request failed.
      if (mounted) setState(() => _isLoading = false);
      debugPrint('[LOGIN] 🔓 Unlocked');
    }
  }

  @override
  Widget build(BuildContext context) {
    final secondary = Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return PopScope(
      // Block the Android back button while the request is running.
      canPop: !_isLoading,
      child: Scaffold(
        body: SafeArea(
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 380),
                  child: Form(
                    key: _formKey,
                    child: AutofillGroup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Center(child: AppLogo()),
                          const SizedBox(height: 40),
                          AuthTextField(
                            controller: _identifierCtrl,
                            enabled: !_isLoading,
                            label: 'Phone number, username or email',
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [
                              AutofillHints.username,
                              AutofillHints.email,
                            ],
                            validator: Validators.loginIdentifier,
                            showValidIcon: false,
                            onFieldSubmitted: (_) =>
                                _passwordFocus.requestFocus(),
                          ),
                          const SizedBox(height: 10),
                          AuthTextField(
                            controller: _passwordCtrl,
                            focusNode: _passwordFocus,
                            enabled: !_isLoading,
                            label: 'Password',
                            isPassword: true,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.password],
                            validator: Validators.loginPassword,
                            onFieldSubmitted: (_) {
                              if (_canSubmit) _submit();
                            },
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: _isLoading
                                  ? null
                                  : () => showAppSnackBar(
                                      context,
                                      'Password reset link coming soon.',
                                    ),
                              child: const Text(
                                'Forgot password?',
                                style: TextStyle(
                                  color: AppColors.primaryBlue,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          PrimaryButton(
                            label: 'Log in',
                            isLoading: _isLoading,
                            onPressed: _canSubmit ? _submit : null,
                          ),
                          const OrDivider(),
                          Center(
                            child: SocialLoginButton(
                              onPressed: () => showAppSnackBar(
                                context,
                                'Social login is not connected yet.',
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Test account → msalman@gmail.com · Demo1234',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12, color: secondary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        bottomNavigationBar: AuthFooter(
          prompt: "Don't have an account? ",
          action: 'Sign up',
          onTap: () {
            if (_isLoading) return;
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SignupScreen()),
            );
          },
        ),
      ),
    );
  }
}
