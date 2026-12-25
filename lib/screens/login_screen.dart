import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/validators.dart';
import '../providers/auth_provider.dart';
import '../theme.dart';
import '../widgets/auth_scaffold.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    // amjilttai bol router redirect ooroo /user esvel /admin ruu shiljuulne
    await context.read<AuthProvider>().login(_phone.text, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return AuthScaffold(
      showLogo: true,
      title: 'Нэвтрэх',
      footerText: 'Бүртгэлгүй юу?',
      footerLink: 'Бүртгүүлэх',
      onFooterTap: () {
        auth.clearError();
        context.go('/register');
      },
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const FieldLabel('Утас'),
            TextFormField(
              key: const Key('login_phone'),
              controller: _phone,
              keyboardType: TextInputType.phone,
              maxLength: 8,
              decoration: const InputDecoration(
                hintText: '88001234',
                helperText: '8 оронтой, 6–9-өөр эхэлнэ',
                counterText: '',
              ),
              validator: validatePhone,
            ),
            const SizedBox(height: 12),
            const FieldLabel('Нууц үг'),
            TextFormField(
              key: const Key('login_password'),
              controller: _password,
              obscureText: true,
              validator: validatePassword,
              onFieldSubmitted: (_) => _submit(),
            ),
            if (auth.error != null) ...[
              const SizedBox(height: 8),
              Text(
                auth.error!,
                style: const TextStyle(color: AppColors.danger),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              key: const Key('login_submit'),
              onPressed: auth.busy ? null : _submit,
              child: auth.busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Нэвтрэх'),
            ),
          ],
        ),
      ),
    );
  }
}
