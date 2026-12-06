// Login screen — entry point. Authenticates against POST /api/auth/login.
import 'package:clinic_app/core/constants/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/theme.dart';
import '../../../core/utils/validators.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../widgets/clinic_widgets.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    final refAuth = ref.read(authViewModelProvider.notifier);
    final ok = await refAuth.login(_emailCtrl.text, _passwordCtrl.text);
    print(ok);
    if (ok && mounted) {
      context.go(Routes.dashboard);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Login failed. Check your email and password.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authViewModelProvider);
    final loggingIn = authState.isLoading;

    return Scaffold(
      backgroundColor: AppColor.backGround,
      body: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.local_hospital,
                        size: 70,
                        color: AppColor.trueCobalt,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Clinic Management',
                        style: context.textTheme.titleLarge!.copyWith(
                          fontWeight: FontWeight.w900,
                          color: AppColor.inkBlack,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Sign in to continue',
                        style: context.textTheme.bodyMedium!.copyWith(
                          color: const Color(0xFF6B7A8D),
                        ),
                      ),
                      const SizedBox(height: 28),
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: (v) => Validators.email(v),
                        style: TextStyle(color: AppColor.carbonBlack),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _passwordCtrl,
                        obscureText: _obscure,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _handleLogin(),
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                          ),
                        ),
                        validator: (v) => Validators.password(v),
                        style: TextStyle(color: AppColor.carbonBlack),
                      ),
                      const SizedBox(height: 24),
                      ClinicButton(
                        text: 'Sign In',
                        onPressed: loggingIn ? null : _handleLogin,
                        loading: loggingIn,
                        icon: Icons.login_rounded,
                      ),
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 16),
                      Text(
                        'Seed accounts',
                        style: context.textTheme.labelLarge!.copyWith(
                          color: const Color(0xFF9FB0C0),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...AppConstants.seedAccounts.entries.map(
                        (e) => Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '${e.key}  ·  ${e.value}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B7A8D),
                            ),
                          ),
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
    );
  }
}
