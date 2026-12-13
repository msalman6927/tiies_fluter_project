import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/validators.dart';
import '../widgets/auth_widgets.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _contactCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _acceptedTerms = false;
  bool _showTermsError = false;
  bool _isLoading = false;

  List<TextEditingController> get _controllers =>
      [_contactCtrl, _nameCtrl, _usernameCtrl, _passwordCtrl, _confirmCtrl];

  bool get _canSubmit =>
      _controllers.every((c) => c.text.trim().isNotEmpty) && _acceptedTerms;

  @override
  void initState() {
    super.initState();
    for (final c in _controllers) {
      c.addListener(_refresh);
    }
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final formOk = _formKey.currentState?.validate() ?? false;
    setState(() => _showTermsError = !_acceptedTerms);
    if (!formOk || !_acceptedTerms) {
      showAppSnackBar(context, 'Please fix the highlighted fields.',
          isError: true);
      return;
    }

    setState(() => _isLoading = true);
    // Front-end only: simulate account creation.
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    setState(() => _isLoading = false);
    showAppSnackBar(
        context, 'Welcome, @${_usernameCtrl.text.trim()}! Account created.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final secondary = Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final small = TextStyle(fontSize: 12, color: secondary, height: 1.4);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(32, 0, 32, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Form(
                key: _formKey,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: AppLogo(size: 60)),
                      const SizedBox(height: 12),
                      Text(
                        'Sign up to see photos and videos from your friends.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: secondary),
                      ),
                      const SizedBox(height: 24),
                      AuthTextField(
                        controller: _contactCtrl,
                        label: 'Mobile number or email',
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        validator: Validators.emailOrPhone,
                      ),
                      const SizedBox(height: 10),
                      AuthTextField(
                        controller: _nameCtrl,
                        label: 'Full name',
                        keyboardType: TextInputType.name,
                        autofillHints: const [AutofillHints.name],
                        validator: Validators.fullName,
                      ),
                      const SizedBox(height: 10),
                      AuthTextField(
                        controller: _usernameCtrl,
                        label: 'Username',
                        autofillHints: const [AutofillHints.newUsername],
                        inputFormatters: [
                          FilteringTextInputFormatter.deny(RegExp(r'\s')),
                          LengthLimitingTextInputFormatter(30),
                        ],
                        validator: Validators.username,
                      ),
                      const SizedBox(height: 10),
                      AuthTextField(
                        controller: _passwordCtrl,
                        label: 'Password',
                        isPassword: true,
                        autofillHints: const [AutofillHints.newPassword],
                        validator: Validators.newPassword,
                      ),
                      PasswordStrengthBar(password: _passwordCtrl.text),
                      const SizedBox(height: 10),
                      AuthTextField(
                        controller: _confirmCtrl,
                        label: 'Confirm password',
                        isPassword: true,
                        textInputAction: TextInputAction.done,
                        validator: (v) =>
                            Validators.confirmPassword(v, _passwordCtrl.text),
                      ),
                      const SizedBox(height: 16),
                      _TermsCheckbox(
                        value: _acceptedTerms,
                        showError: _showTermsError,
                        style: small,
                        onChanged: (v) => setState(() {
                          _acceptedTerms = v;
                          if (v) _showTermsError = false;
                        }),
                      ),
                      const SizedBox(height: 16),
                      PrimaryButton(
                        label: 'Sign up',
                        isLoading: _isLoading,
                        onPressed: _canSubmit ? _submit : null,
                      ),
                      const OrDivider(),
                      Center(
                        child: SocialLoginButton(
                          onPressed: () => showAppSnackBar(
                              context, 'Social sign up is not connected yet.'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: AuthFooter(
        prompt: 'Have an account? ',
        action: 'Log in',
        onTap: () => Navigator.of(context).pop(),
      ),
    );
  }
}

class _TermsCheckbox extends StatelessWidget {
  const _TermsCheckbox({
    required this.value,
    required this.showError,
    required this.style,
    required this.onChanged,
  });

  final bool value;
  final bool showError;
  final TextStyle style;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final link = style.copyWith(
        color: AppColors.link, fontWeight: FontWeight.w600);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: value,
                activeColor: AppColors.primaryBlue,
                side: BorderSide(
                    color: showError ? AppColors.error : Colors.grey,
                    width: 1.5),
                onChanged: (v) => onChanged(v ?? false),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text.rich(
                TextSpan(
                  style: style,
                  children: [
                    const TextSpan(text: 'I agree to the '),
                    TextSpan(
                      text: 'Terms',
                      style: link,
                      recognizer: TapGestureRecognizer()
                        ..onTap = () => showAppSnackBar(context, 'Terms'),
                    ),
                    const TextSpan(text: ', '),
                    TextSpan(
                      text: 'Privacy Policy',
                      style: link,
                      recognizer: TapGestureRecognizer()
                        ..onTap =
                            () => showAppSnackBar(context, 'Privacy Policy'),
                    ),
                    const TextSpan(text: ' and '),
                    TextSpan(text: 'Cookies Policy', style: link),
                    const TextSpan(text: '.'),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (showError)
          const Padding(
            padding: EdgeInsets.only(top: 6, left: 34),
            child: Text('You must accept the terms to continue.',
                style: TextStyle(color: AppColors.error, fontSize: 12)),
          ),
      ],
    );
  }
}
