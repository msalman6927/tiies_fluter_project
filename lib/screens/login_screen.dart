import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/validators.dart';
import '../widgets/auth_widgets.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _passwordFocus = FocusNode();
  bool _isLoading = false;

  /// Button stays disabled until both fields have content.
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
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);
    // Front-end only: simulate a network call.
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    setState(() => _isLoading = false);
    showAppSnackBar(context, 'Logged in as ${_identifierCtrl.text.trim()}');
  }

  @override
  Widget build(BuildContext context) {
    final secondary = Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Scaffold(
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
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
                          label: 'Phone number, username or email',
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [
                            AutofillHints.username,
                            AutofillHints.email,
                          ],
                          validator: Validators.loginIdentifier,
                          showValidIcon: false,
                          onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                        ),
                        const SizedBox(height: 10),
                        AuthTextField(
                          controller: _passwordCtrl,
                          focusNode: _passwordFocus,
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
                            onPressed: () => showAppSnackBar(
                                context, 'Password reset link coming soon.'),
                            child: const Text(
                              'Forgot password?',
                              style: TextStyle(
                                  color: AppColors.primaryBlue,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13),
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
                                context, 'Social login is not connected yet.'),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Front-end demo — no data leaves this device.',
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
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const SignupScreen()),
        ),
      ),
    );
  }
}
