import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/validators.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../widgets/auth_widgets.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key, this.authService});

  final AuthService? authService;

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  late final AuthService _auth = widget.authService ?? AuthService();

  bool _isLoading = false;

  List<TextEditingController> get _controllers => [
    _emailCtrl,
    _nameCtrl,
    _usernameCtrl,
    _passwordCtrl,
    _confirmCtrl,
  ];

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

  Future<void> _showSuccess(AuthUser user) => showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => AlertDialog(
      icon: const Icon(
        Icons.check_circle_rounded,
        color: AppColors.success,
        size: 56,
      ),
      title: const Text('Account created'),
      content: Text(
        'Your account @${user.username} has been created successfully.',
        textAlign: TextAlign.center,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('OK'),
        ),
      ],
    ),
  );

  Future<void> _submit() async {
    // Lock: ignore every press while a request is already running.
    if (_isLoading) {
      debugPrint(
        '[SIGNUP] ⛔ Ignored extra press — request already in progress',
      );
      return;
    }
    FocusScope.of(context).unfocus();
    final formOk = _formKey.currentState?.validate() ?? false;
    if (!formOk) {
      showAppSnackBar(
        context,
        'Please fix the highlighted fields.',
        type: SnackType.error,
      );
      return;
    }

    setState(() => _isLoading = true);
    debugPrint('[SIGNUP] 🔒 Locked — sending request…');
    AuthUser? created;
    try {
      created = await _auth.signup(
        email: _emailCtrl.text.trim(),
        fullName: _nameCtrl.text.trim(),
        username: _usernameCtrl.text.trim(),
        password: _passwordCtrl.text,
      );
    } on ApiException catch (e) {
      debugPrint('[SIGNUP] ❌ ${e.message}');
      if (!mounted) return;
      showAppSnackBar(context, e.message, type: SnackType.error);
    } catch (e) {
      debugPrint('[SIGNUP] ❌ Unexpected error: $e');
      if (!mounted) return;
      showAppSnackBar(
        context,
        'Something went wrong. Please try again.',
        type: SnackType.error,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
      debugPrint('[SIGNUP] 🔓 Unlocked');
    }
    final user = created;
    if (user == null || !mounted) return;
    await _showSuccess(user);
    // Back to the login screen once the user taps OK.
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final secondary = Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final small = TextStyle(fontSize: 12, color: secondary, height: 1.4);

    return PopScope(
      // Block back navigation while the request is running.
      canPop: !_isLoading,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: !_isLoading,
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
                            color: secondary,
                          ),
                        ),
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          onPressed: _isLoading
                              ? null
                              : () => showAppSnackBar(
                                  context,
                                  'Social sign up is not connected yet.',
                                ),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primaryBlue,
                            foregroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(46),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          icon: const Icon(Icons.facebook),
                          label: const Text('Log in with Facebook'),
                        ),
                        const OrDivider(),
                        AuthTextField(
                          controller: _emailCtrl,
                          enabled: !_isLoading,
                          label: 'Email address',
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          validator: Validators.email,
                        ),
                        const SizedBox(height: 10),
                        AuthTextField(
                          controller: _nameCtrl,
                          enabled: !_isLoading,
                          label: 'Full name',
                          keyboardType: TextInputType.name,
                          autofillHints: const [AutofillHints.name],
                          validator: Validators.fullName,
                        ),
                        const SizedBox(height: 10),
                        AuthTextField(
                          controller: _usernameCtrl,
                          enabled: !_isLoading,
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
                          enabled: !_isLoading,
                          label: 'Password',
                          isPassword: true,
                          autofillHints: const [AutofillHints.newPassword],
                          validator: Validators.newPassword,
                        ),
                        PasswordStrengthBar(password: _passwordCtrl.text),
                        const SizedBox(height: 10),
                        AuthTextField(
                          controller: _confirmCtrl,
                          enabled: !_isLoading,
                          label: 'Confirm password',
                          isPassword: true,
                          textInputAction: TextInputAction.done,
                          validator: (v) =>
                              Validators.confirmPassword(v, _passwordCtrl.text),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'By signing up, you agree to our Terms, Privacy Policy '
                          'and Cookies Policy.',
                          textAlign: TextAlign.center,
                          style: small,
                        ),
                        const SizedBox(height: 16),
                        PrimaryButton(
                          label: 'Sign up',
                          isLoading: _isLoading,
                          onPressed: _submit,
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
          onTap: () {
            if (!_isLoading) Navigator.of(context).pop();
          },
        ),
      ),
    );
  }
}
