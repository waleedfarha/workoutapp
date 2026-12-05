import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'auth_service.dart';
import 'calorie_calculator.dart';
import 'firebase_options.dart';

const _lime = Color(0xFFB7F000);
const _background = Color(0xFF050505);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.auth});

  final AuthService? auth;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Omifit',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _lime,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: AuthStart(auth: auth ?? FirebaseAuthService()),
    );
  }
}

class AuthStart extends StatefulWidget {
  const AuthStart({super.key, required this.auth});

  final AuthService auth;

  @override
  State<AuthStart> createState() => _AuthStartState();
}

class _AuthStartState extends State<AuthStart> {
  late Future<AuthSession> _session;

  @override
  void initState() {
    super.initState();
    _session = widget.auth.restoreSession();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AuthSession>(
      future: _session,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(authErrorMessage(snapshot.error!)),
                  TextButton(
                    onPressed: () => setState(
                      () => _session = widget.auth.restoreSession(),
                    ),
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return switch (snapshot.data!) {
          AuthSession.signedOut => WelcomePage(auth: widget.auth),
          AuthSession.unverified => VerificationPage(auth: widget.auth),
          AuthSession.verified => HomePage(auth: widget.auth),
        };
      },
    );
  }
}

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key, required this.auth});

  final AuthService auth;

  void _openAuth(BuildContext context, {required bool signUp}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => AuthPage(signUp: signUp, auth: auth),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            const _HeroBackground(),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(28, 12, 28, 20),
                          child: Column(
                            children: [
                              const Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    _OmniFitMark(),
                                    SizedBox(height: 34),
                                  ],
                                ),
                              ),
                              const Text(
                                'Train Your Body,\nElevate Your Spirit',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 32,
                                  height: 1.12,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.8,
                                ),
                              ),
                              const SizedBox(height: 22),
                              Text(
                                'Your Virtual Coach For Health & Fitness',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.78),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 46),
                              SizedBox(
                                width: 270,
                                height: 66,
                                child: FilledButton(
                                  onPressed: () =>
                                      _openAuth(context, signUp: false),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: _lime,
                                    foregroundColor: _background,
                                    shape: const StadiumBorder(),
                                    textStyle: const TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                  child: const Text('Get Started'),
                                ),
                              ),
                              const SizedBox(height: 34),
                              Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    "Don't have an account? ",
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.72,
                                      ),
                                      fontSize: 13,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        _openAuth(context, signUp: true),
                                    style: TextButton.styleFrom(
                                      foregroundColor: _lime,
                                      padding: EdgeInsets.zero,
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      textStyle: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    child: const Text('Sign Up'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key, required this.signUp, required this.auth, this.message});

  final bool signUp;
  final AuthService auth;
  final String? message;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _error = widget.message;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (widget.signUp) {
        await widget.auth.signUp(
          _emailController.text.trim(),
          _passwordController.text,
        );
      } else {
        final verified = await widget.auth.signIn(
          _emailController.text.trim(),
          _passwordController.text,
        );
        if (verified) {
          if (!mounted) return;
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute<void>(builder: (_) => HomePage(auth: widget.auth)),
            (route) => false,
          );
          return;
        }
      }

      String? sendError;
      if (widget.signUp) {
        try {
          await widget.auth.sendVerificationEmail();
        } catch (error) {
          sendError = 'Could not send verification email: ${authErrorMessage(error)}';
        }
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => VerificationPage(auth: widget.auth, message: sendError),
        ),
      );
    } catch (error) {
      if (mounted) setState(() => _error = authErrorMessage(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _switchPage() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (context) => AuthPage(signUp: !widget.signUp, auth: widget.auth),
      ),
    );
  }

  InputDecoration _inputDecoration(
    String label,
    IconData icon, {
    Widget? suffixIcon,
  }) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xFF393939)),
    );
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.white70),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFF161616),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: _lime, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isSignUp = widget.signUp;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: _background,
          foregroundColor: Colors.white,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 16, 28, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 450),
                child: Form(
                  key: _formKey,
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Center(child: _OmniFitMark()),
                        const SizedBox(height: 32),
                        Text(
                          isSignUp ? 'Create account' : 'Welcome back',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 32,
                            height: 1.12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.8,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          isSignUp
                              ? 'Start your journey to a stronger you.'
                              : 'Sign in to continue your fitness journey.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.72),
                            fontSize: 15,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 36),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          autocorrect: false,
                          enableSuggestions: false,
                          decoration: _inputDecoration(
                            'Email',
                            Icons.email_outlined,
                          ),
                          validator: (value) {
                            final email = value?.trim() ?? '';
                            if (email.isEmpty) return 'Enter your email.';
                            if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                .hasMatch(email)) {
                              return 'Enter a valid email address.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          autofillHints: [
                            isSignUp
                                ? AutofillHints.newPassword
                                : AutofillHints.password,
                          ],
                          textInputAction: isSignUp
                              ? TextInputAction.next
                              : TextInputAction.done,
                          onFieldSubmitted: isSignUp ? null : (_) => _submit(),
                          decoration: _inputDecoration(
                            'Password',
                            Icons.lock_outline,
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
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Enter your password.';
                            }
                            return null;
                          },
                        ),
                        if (isSignUp) ...[
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _confirmPasswordController,
                            obscureText: _obscureConfirmPassword,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _submit(),
                            decoration: _inputDecoration(
                              'Confirm password',
                              Icons.lock_outline,
                              suffixIcon: IconButton(
                                tooltip: _obscureConfirmPassword
                                    ? 'Show confirm password'
                                    : 'Hide confirm password',
                                onPressed: () => setState(
                                  () => _obscureConfirmPassword =
                                      !_obscureConfirmPassword,
                                ),
                                icon: Icon(
                                  _obscureConfirmPassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Confirm your password.';
                              }
                              if (value != _passwordController.text) {
                                return 'Passwords do not match.';
                              }
                              return null;
                            },
                          ),
                        ],
                        if (_error != null) ...[
                          const SizedBox(height: 16),
                          Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Theme.of(context).colorScheme.error),
                          ),
                        ],
                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          height: 64,
                          child: FilledButton(
                            onPressed: _loading ? null : _submit,
                            style: FilledButton.styleFrom(
                              backgroundColor: _lime,
                              foregroundColor: _background,
                              shape: const StadiumBorder(),
                              textStyle: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.2,
                              ),
                            ),
                            child: _loading
                                ? const CircularProgressIndicator()
                                : Text(isSignUp ? 'Sign Up' : 'Sign In'),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Center(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                isSignUp
                                    ? 'Already have an account? '
                                    : "Don't have an account? ",
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.72),
                                  fontSize: 14,
                                ),
                              ),
                              TextButton(
                                onPressed: _loading ? null : _switchPage,
                                style: TextButton.styleFrom(
                                  foregroundColor: _lime,
                                  textStyle: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                child: Text(isSignUp ? 'Sign In' : 'Sign Up'),
                              ),
                            ],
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
      ),
    );
  }
}

class VerificationPage extends StatefulWidget {
  const VerificationPage({super.key, required this.auth, this.message});

  final AuthService auth;
  final String? message;

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  bool _loading = false;
  String? _error;
  String? _notice;

  @override
  void initState() {
    super.initState();
    _error = widget.message;
  }

  Future<void> _perform(Future<void> Function() action, {String? success}) async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
      _notice = null;
    });
    try {
      await action();
      if (mounted && success != null) setState(() => _notice = success);
    } catch (error) {
      if (mounted) setState(() => _error = authErrorMessage(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showSignIn({String? notice}) {
    final navigator = Navigator.of(context);
    navigator.pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => WelcomePage(auth: widget.auth)),
      (route) => false,
    );
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => AuthPage(signUp: false, auth: widget.auth),
      ),
    );
    if (notice != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(notice)));
    }
  }

  Future<void> _verify() async {
    await _perform(() async {
      final verified = await widget.auth.checkEmailVerified();
      if (!mounted) return;
      if (verified) {
        _showSignIn(notice: 'Email verified. You can now sign in.');
      } else {
        setState(() => _error = 'Your email is not verified yet. Open the link in your email, then try again.');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(automaticallyImplyLeading: false),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 16, 28, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 450),
                child: Column(
                  children: [
                    const _OmniFitMark(),
                    const SizedBox(height: 32),
                    const Text(
                      'Verify your email',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Check ${widget.auth.email ?? 'your email'} for a verification link, open it, then return here. You can resend it if needed.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.72)),
                    ),
                    const SizedBox(height: 36),
                    if (_error != null) ...[
                      const SizedBox(height: 16),
                      Text(_error!, textAlign: TextAlign.center,
                          style: TextStyle(color: Theme.of(context).colorScheme.error)),
                    ],
                    if (_notice != null) ...[
                      const SizedBox(height: 16),
                      Text(_notice!, textAlign: TextAlign.center),
                    ],
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 64,
                      child: FilledButton(
                        onPressed: _loading ? null : _verify,
                        style: FilledButton.styleFrom(
                          backgroundColor: _lime,
                          foregroundColor: _background,
                          shape: const StadiumBorder(),
                          textStyle: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                        ),
                        child: _loading
                            ? const CircularProgressIndicator()
                            : const Text("I've verified my email"),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: _loading
                          ? null
                          : () => _perform(widget.auth.sendVerificationEmail,
                              success: 'A verification email has been sent.'),
                      child: const Text('Resend verification email'),
                    ),
                    TextButton(
                      onPressed: _loading
                          ? null
                          : () => _perform(() async {
                              await widget.auth.signOut();
                              if (mounted) _showSignIn();
                            }),
                      child: const Text('Back to sign in'),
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

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.auth});
  final AuthService auth;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _loading = false;
  String? _error;

  Future<void> _signOut() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await widget.auth.signOut();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => WelcomePage(auth: widget.auth)),
        (route) => false,
      );
    } catch (error) {
      if (mounted) setState(() => _error = authErrorMessage(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Omifit'),
        actions: [
          TextButton(
            onPressed: _loading ? null : _signOut,
            child: const Text('Sign out'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Welcome to Omifit',
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Discover your daily calorie needs.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 16,
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      _error!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ],
                  const SizedBox(height: 28),
                  SizedBox(
                    height: 64,
                    child: FilledButton(
                      onPressed: _loading
                          ? null
                          : () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const CalorieCalculatorPage(),
                              ),
                            ),
                      style: FilledButton.styleFrom(
                        backgroundColor: _lime,
                        foregroundColor: _background,
                        shape: const StadiumBorder(),
                        textStyle: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      child: const Text('Calorie calculator'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CalorieCalculatorPage extends StatefulWidget {
  const CalorieCalculatorPage({super.key});

  @override
  State<CalorieCalculatorPage> createState() => _CalorieCalculatorPageState();
}

class _CalorieCalculatorPageState extends State<CalorieCalculatorPage> {
  final _calculatorKey = GlobalKey<FormState>();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  final _age = TextEditingController();
  final _scrollController = ScrollController();
  FormulaSex? _sex;
  ActivityLevel? _activity;
  int? _calories;

  @override
  void dispose() {
    _height.dispose();
    _weight.dispose();
    _age.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _clearResult() {
    if (_calories != null) setState(() => _calories = null);
  }

  String? _measurementError(String? value, double min, double max) {
    final number = double.tryParse(value?.trim() ?? '');
    if (number == null || !number.isFinite || number < min || number > max) {
      return 'Enter a number from ${min.toInt()} to ${max.toInt()}.';
    }
    return null;
  }

  void _calculate() {
    FocusScope.of(context).unfocus();
    if (!_calculatorKey.currentState!.validate()) return;
    setState(() {
      _calories = estimateMaintenanceCalories(
        weightKg: double.parse(_weight.text.trim()),
        heightCm: double.parse(_height.text.trim()),
        age: int.parse(_age.text.trim()),
        sex: _sex!,
        activity: _activity!,
      );
    });
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calorie calculator')),
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _calculatorKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Daily calories',
                      style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Find your daily calorie needs',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 16),
                    ),
                    const SizedBox(height: 28),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF171717),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFF303030)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Daily maintenance estimate', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                          const SizedBox(height: 12),
                          Text(
                            _calories == null ? '-- kcal / day' : '$_calories kcal / day',
                            style: const TextStyle(color: _lime, fontSize: 30, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _calories == null
                                ? 'Enter your details below to calculate your estimate.'
                                : 'Estimated calories to maintain your current weight.',
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.7), height: 1.4),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    const Text('Your details', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _height,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Height (cm)', border: OutlineInputBorder()),
                      onChanged: (_) => _clearResult(),
                      validator: (value) => _measurementError(value, 100, 250),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _weight,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Weight (kg)', border: OutlineInputBorder()),
                      onChanged: (_) => _clearResult(),
                      validator: (value) => _measurementError(value, 30, 300),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _age,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Age (years)', border: OutlineInputBorder()),
                      onChanged: (_) => _clearResult(),
                      validator: (value) {
                        final age = int.tryParse(value?.trim() ?? '');
                        return age == null || age < 18 || age > 120
                            ? 'Enter a whole number from 18 to 120.'
                            : null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<FormulaSex>(
                      initialValue: _sex,
                      decoration: const InputDecoration(labelText: 'Sex used for calculation', border: OutlineInputBorder()),
                      items: const [
                        DropdownMenuItem(value: FormulaSex.female, child: Text('Female')),
                        DropdownMenuItem(value: FormulaSex.male, child: Text('Male')),
                      ],
                      onChanged: (value) => setState(() {
                        _sex = value;
                        _calories = null;
                      }),
                      validator: (value) => value == null ? 'Select an option.' : null,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'The Mifflin-St Jeor formula uses female or male coefficients; individual needs may vary.',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.65), fontSize: 12),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<ActivityLevel>(
                      initialValue: _activity,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Activity level', border: OutlineInputBorder()),
                      items: ActivityLevel.values.map((level) => DropdownMenuItem(
                        value: level,
                        child: Text(level.label),
                      )).toList(),
                      onChanged: (value) => setState(() {
                        _activity = value;
                        _calories = null;
                      }),
                      validator: (value) => value == null ? 'Select an activity level.' : null,
                    ),
                    if (_activity != null) ...[
                      const SizedBox(height: 8),
                      Text(_activity!.description, style: TextStyle(color: Colors.white.withValues(alpha: 0.65), fontSize: 12)),
                    ],
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 64,
                      child: FilledButton(
                        onPressed: _calculate,
                        style: FilledButton.styleFrom(
                          backgroundColor: _lime,
                          foregroundColor: _background,
                          shape: const StadiumBorder(),
                          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                        ),
                        child: const Text('Calculate calories'),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'For adults 18 and over. This is an estimate, not medical advice; it may not suit pregnancy, breastfeeding, or certain medical conditions. Consult a healthcare professional for individual guidance.',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12, height: 1.5),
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

class _HeroBackground extends StatelessWidget {
  const _HeroBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.network(
          'https://images.unsplash.com/photo-1534438327276-14e5300c3a48'
          '?auto=format&fit=crop&w=1200&q=85',
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          errorBuilder: (context, error, stackTrace) {
            return const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF252525), _background],
                ),
              ),
            );
          },
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                _background.withValues(alpha: 0.06),
                _background.withValues(alpha: 0.12),
                _background.withValues(alpha: 0.78),
                _background,
              ],
              stops: const [0, 0.34, 0.64, 0.83],
            ),
          ),
        ),
      ],
    );
  }
}

class _OmniFitMark extends StatelessWidget {
  const _OmniFitMark();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Omifit',
      child: SizedBox(
        width: 72,
        height: 54,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: 5,
              child: Transform.rotate(
                angle: -0.08,
                child: Container(
                  width: 45,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: _lime,
                    borderRadius: BorderRadius.all(Radius.circular(1)),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 21,
              left: 16,
              child: Transform.rotate(
                angle: -0.58,
                child: Container(width: 16, height: 9, color: _lime),
              ),
            ),
            Positioned(
              top: 23,
              right: 15,
              child: Transform.rotate(
                angle: -0.58,
                child: Container(width: 20, height: 10, color: _lime),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
