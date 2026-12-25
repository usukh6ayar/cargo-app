import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/validators.dart';
import '../providers/auth_provider.dart';
import '../theme.dart';
import '../widgets/auth_scaffold.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await context.read<AuthProvider>().register(
      _name.text,
      _phone.text,
      _password.text,
    );
  }

  void _toLogin(AuthProvider auth) {
    auth.clearError();
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return AuthScaffold(
      title: 'Бүртгүүлэх',
      onBack: () => _toLogin(auth),
      footerText: 'Бүртгэлтэй юу?',
      footerLink: 'Нэвтрэх',
      onFooterTap: () => _toLogin(auth),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const FieldLabel('Нэр'),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              validator: validateName,
            ),
            const SizedBox(height: 12),
            const FieldLabel('Утас'),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              maxLength: 8,
              decoration: const InputDecoration(counterText: ''),
              validator: validatePhone,
            ),
            const SizedBox(height: 12),
            const FieldLabel('Нууц үг'),
            TextFormField(
              controller: _password,
              obscureText: true,
              validator: validatePassword,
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
              onPressed: auth.busy ? null : _submit,
              child: const Text('Бүртгүүлэх'),
            ),
          ],
        ),
      ),
    );
  }
}
