import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/app_session.dart';
import '../../../core/theme/finmate_tokens.dart';
import 'auth_controller.dart';

const _logoWhite = 'assets/images/finmate_logo_white.svg';
const _logoBlue = 'assets/images/finmate_logo_blue.svg';
const _google = 'assets/images/google.svg';
const _facebook = 'assets/images/facebook.svg';
const _eye = 'assets/images/eye.svg';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      context.go(
        ref.read(appSessionProvider).isAuthenticated ? '/home' : '/welcome',
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const _BlueSystemChrome(
    child: Scaffold(
      backgroundColor: FinMateColors.babyBlue,
      body: Center(child: FinMateLogo(light: true)),
    ),
  );
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.dark.copyWith(
      statusBarColor: FinMateColors.surfaceMint,
      systemNavigationBarColor: FinMateColors.surfaceMint,
    ),
    child: Scaffold(
      backgroundColor: FinMateColors.surfaceMint,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: SizedBox(
              width: constraints.maxWidth,
              height: constraints.maxHeight,
              child: Column(
                children: [
                  SizedBox(height: constraints.maxHeight * .255),
                  const FinMateLogo(),
                  SizedBox(height: constraints.maxHeight * .052),
                  const Text(
                    'Your finance partner',
                    style: TextStyle(
                      fontFamily: 'League Spartan',
                      fontSize: 14,
                      color: Color(0xFF4B4544),
                    ),
                  ),
                  SizedBox(height: constraints.maxHeight * .055),
                  _FigmaButton(
                    label: 'Log In',
                    onPressed: () => context.push('/login'),
                  ),
                  const SizedBox(height: 12),
                  _FigmaButton(
                    label: 'Sign Up',
                    secondary: true,
                    onPressed: () => context.push('/register'),
                  ),
                  const SizedBox(height: 8),
                  _UnsupportedText(
                    label: 'Forgot Password?',
                    message: 'Backend hiện chưa hỗ trợ quên mật khẩu.',
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await ref
        .read(authControllerProvider.notifier)
        .login(_email.text, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authControllerProvider);
    return _BlueSystemChrome(
      child: Scaffold(
        backgroundColor: FinMateColors.babyBlue,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              const SizedBox(
                height: 139,
                child: Center(
                  child: Text(
                    'Welcome',
                    style: TextStyle(
                      color: FinMateColors.textPrimary,
                      fontFamily: 'Poppins',
                      fontSize: 30,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: _CurvedAuthBody(
                  asset: 'assets/images/login_base_shape.svg',
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _AuthField(
                          label: 'Username Or Email',
                          hint: 'example@example.com',
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          errorText: _firstError(state, 'email'),
                          validator: (value) =>
                              value == null || !value.contains('@')
                              ? 'Please enter a valid email'
                              : null,
                        ),
                        const SizedBox(height: 25),
                        _AuthField(
                          label: 'Password',
                          hint: '●●●●●●●●',
                          controller: _password,
                          obscureText: _obscure,
                          errorText: _firstError(state, 'password'),
                          suffix: _EyeButton(
                            onTap: () => setState(() => _obscure = !_obscure),
                          ),
                          validator: (value) => value == null || value.isEmpty
                              ? 'Password is required'
                              : null,
                        ),
                        const SizedBox(height: 57),
                        _FigmaButton(
                          label: 'Log In',
                          isLoading: state.isLoading,
                          onPressed: state.isLoading ? null : _submit,
                        ),
                        const SizedBox(height: 7),
                        const _UnsupportedText(
                          label: 'Forgot Password?',
                          message: 'Backend hiện chưa hỗ trợ quên mật khẩu.',
                        ),
                        const SizedBox(height: 22),
                        _FigmaButton(
                          label: 'Sign Up',
                          secondary: true,
                          onPressed: () => context.push('/register'),
                        ),
                        const SizedBox(height: 18),
                        const _UnsupportedText(
                          label: 'Use Fingerprint To Access',
                          message: 'Đăng nhập bằng vân tay chưa được tích hợp.',
                          accentWord: 'Fingerprint',
                        ),
                        if (state.message != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            state.message!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: FinMateColors.error,
                              fontSize: 12,
                            ),
                          ),
                        ],
                        const SizedBox(height: 42),
                        const Text(
                          'or sign up with',
                          style: TextStyle(
                            fontFamily: 'League Spartan',
                            fontSize: 13,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                        const SizedBox(height: 9),
                        const _SocialRow(),
                        const Spacer(),
                        InkWell(
                          onTap: () => context.push('/register'),
                          child: const Padding(
                            padding: EdgeInsets.all(12),
                            child: Text.rich(
                              TextSpan(
                                text: 'Don’t have an account? ',
                                children: [
                                  TextSpan(
                                    text: 'Sign Up',
                                    style: TextStyle(
                                      color: FinMateColors.primaryBlue,
                                    ),
                                  ),
                                ],
                              ),
                              style: TextStyle(
                                fontFamily: 'League Spartan',
                                fontSize: 13,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RegistrationScreen extends ConsumerStatefulWidget {
  const RegistrationScreen({super.key});

  @override
  ConsumerState<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends ConsumerState<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await ref
        .read(authControllerProvider.notifier)
        .register(
          fullName: _name.text,
          email: _email.text,
          password: _password.text,
          passwordConfirmation: _confirmation.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authControllerProvider);
    return _BlueSystemChrome(
      child: Scaffold(
        backgroundColor: FinMateColors.babyBlue,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              const SizedBox(
                height: 147,
                child: Center(
                  child: Text(
                    'Create Account',
                    style: TextStyle(
                      color: FinMateColors.textPrimary,
                      fontFamily: 'Poppins',
                      fontSize: 30,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: _CurvedAuthBody(
                  asset: 'assets/images/signup_base_shape.svg',
                  minHeight: 745,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _AuthField(
                          label: 'Full Name',
                          hint: 'example name',
                          controller: _name,
                          errorText: _firstError(state, 'full_name'),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? 'Full name is required'
                              : null,
                        ),
                        const SizedBox(height: 13),
                        _AuthField(
                          label: 'Email',
                          hint: 'example@example.com',
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          errorText: _firstError(state, 'email'),
                          validator: (value) =>
                              value == null || !value.contains('@')
                              ? 'Please enter a valid email'
                              : null,
                        ),
                        const SizedBox(height: 24),
                        _AuthField(
                          label: 'Password',
                          hint: '●●●●●●●●',
                          controller: _password,
                          obscureText: _obscurePassword,
                          errorText: _firstError(state, 'password'),
                          suffix: _EyeButton(
                            onTap: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                          validator: (value) =>
                              value == null || value.length < 8
                              ? 'Password must be at least 8 characters'
                              : null,
                        ),
                        const SizedBox(height: 13),
                        _AuthField(
                          label: 'Confirm Password',
                          hint: '●●●●●●●●',
                          controller: _confirmation,
                          obscureText: _obscureConfirmation,
                          suffix: _EyeButton(
                            onTap: () => setState(
                              () =>
                                  _obscureConfirmation = !_obscureConfirmation,
                            ),
                          ),
                          validator: (value) => value != _password.text
                              ? 'Passwords do not match'
                              : null,
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'By continuing, you agree to\nTerms of Use and Privacy Policy.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'League Spartan',
                            fontSize: 14,
                            color: Color(0xFF4B4544),
                          ),
                        ),
                        const SizedBox(height: 5),
                        _FigmaButton(
                          label: 'Sign Up',
                          isLoading: state.isLoading,
                          onPressed: state.isLoading ? null : _submit,
                        ),
                        if (state.message != null) ...[
                          const SizedBox(height: 5),
                          Text(
                            state.message!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: FinMateColors.error,
                              fontSize: 12,
                            ),
                          ),
                        ],
                        const SizedBox(height: 5),
                        InkWell(
                          onTap: () => context.pop(),
                          child: const Padding(
                            padding: EdgeInsets.all(8),
                            child: Text.rich(
                              TextSpan(
                                text: 'Already have an account?  ',
                                children: [
                                  TextSpan(
                                    text: 'Log In',
                                    style: TextStyle(
                                      color: FinMateColors.primaryBlue,
                                    ),
                                  ),
                                ],
                              ),
                              style: TextStyle(
                                fontFamily: 'League Spartan',
                                fontSize: 13,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 9),
                        const _SocialRow(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FinMateLogo extends StatelessWidget {
  const FinMateLogo({this.light = false, super.key});
  final bool light;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'FinMate',
    image: true,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(
          light ? _logoWhite : _logoBlue,
          width: 109,
          height: 115,
        ),
        const SizedBox(height: 12),
        Text(
          'FinMate',
          style: TextStyle(
            color: light ? Colors.white : FinMateColors.babyBlue,
            fontFamily: 'Poppins',
            fontSize: 52.143,
            height: 1.1,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

class _CurvedAuthBody extends StatelessWidget {
  const _CurvedAuthBody({
    required this.asset,
    required this.child,
    this.minHeight = 745,
  });
  final String asset;
  final Widget child;
  final double minHeight;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final contentHeight = constraints.maxHeight > minHeight
          ? constraints.maxHeight
          : minHeight;
      return SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: SizedBox(
          width: constraints.maxWidth,
          height: contentHeight,
          child: Stack(
            children: [
              Positioned.fill(
                child: SvgPicture.asset(
                  asset,
                  fit: BoxFit.fill,
                  alignment: Alignment.topCenter,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(44, 62, 44, 0),
                child: child,
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _AuthField extends StatelessWidget {
  const _AuthField({
    required this.label,
    required this.hint,
    required this.controller,
    this.keyboardType,
    this.obscureText = false,
    this.suffix,
    this.validator,
    this.errorText,
  });
  final String label;
  final String hint;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffix;
  final String? Function(String?)? validator;
  final String? errorText;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 7, bottom: 9),
        child: Text(
          label,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: FinMateColors.textPrimary,
          ),
        ),
      ),
      SizedBox(
        height: errorText == null ? 41 : 62,
        child: TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          validator: validator,
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 16),
          decoration: InputDecoration(
            hintText: hint,
            errorText: errorText,
            suffixIcon: suffix,
            contentPadding: const EdgeInsets.symmetric(horizontal: 15),
            hintStyle: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              color: Color(0x730E3E3E),
            ),
          ),
        ),
      ),
    ],
  );
}

class _EyeButton extends StatelessWidget {
  const _EyeButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onTap,
    icon: SvgPicture.asset(_eye, width: 25, height: 10),
  );
}

class _FigmaButton extends StatelessWidget {
  const _FigmaButton({
    required this.label,
    required this.onPressed,
    this.secondary = false,
    this.isLoading = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool secondary;
  final bool isLoading;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 207,
    height: 45,
    child: FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        padding: EdgeInsets.zero,
        backgroundColor: secondary
            ? FinMateColors.lighterBlue
            : FinMateColors.babyBlue,
        disabledBackgroundColor: FinMateColors.babyBlue.withValues(alpha: .65),
        shape: const StadiumBorder(),
      ),
      child: isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(
              label,
              style: const TextStyle(
                color: FinMateColors.textPrimary,
                fontFamily: 'Poppins',
                fontSize: 20,
                height: 1.1,
                fontWeight: FontWeight.w600,
              ),
            ),
    ),
  );
}

class _UnsupportedText extends StatelessWidget {
  const _UnsupportedText({
    required this.label,
    required this.message,
    this.accentWord,
  });
  final String label;
  final String message;
  final String? accentWord;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => _info(context, message),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Text(
        label,
        style: const TextStyle(
          color: FinMateColors.textPrimary,
          fontFamily: 'League Spartan',
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}

class _SocialRow extends ConsumerWidget {
  const _SocialRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(authControllerProvider).isLoading;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _SocialButton(asset: _facebook, label: 'Facebook'),
        const SizedBox(width: 17),
        _SocialButton(
          asset: _google,
          label: 'Google',
          onTap: isLoading
              ? null
              : () =>
                    ref.read(authControllerProvider.notifier).loginWithGoogle(),
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.asset, required this.label, this.onTap});
  final String asset;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap:
        onTap ??
        (label == 'Google'
            ? null
            : () => _info(context, '$label Sign-In chưa được cấu hình.')),
    borderRadius: BorderRadius.circular(20),
    child: Padding(
      padding: const EdgeInsets.all(4),
      child: SvgPicture.asset(asset, width: 33, height: 33),
    ),
  );
}

class _BlueSystemChrome extends StatelessWidget {
  const _BlueSystemChrome({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light.copyWith(
      statusBarColor: FinMateColors.babyBlue,
      systemNavigationBarColor: FinMateColors.surfaceMint,
    ),
    child: child,
  );
}

String? _firstError(AuthFormState state, String field) =>
    state.fieldErrors[field]?.firstOrNull;

void _info(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
