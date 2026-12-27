import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/validators.dart';
import '../providers/auth_provider.dart';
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
  bool _showPassword = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final success = await context.read<AuthProvider>().register(
      _name.text,
      _phone.text,
      _password.text,
    );
    if (success) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Бүртгэл амжилттай боллоо')),
      );
    }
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
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const FieldLabel('Нэр'),
            TextFormField(
              controller: _name,
              onChanged: (_) => auth.clearError(),
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: validateName,
            ),
            const SizedBox(height: 12),
            const FieldLabel('Утас'),
            TextFormField(
              controller: _phone,
              onChanged: (_) => auth.clearError(),
              forceErrorText: auth.error,
              keyboardType: TextInputType.phone,
              // gadaad garnaas ch useg bichigdehgui
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              maxLength: 8,
              decoration: const InputDecoration(
                counterText: '',
                prefixIcon: Icon(Icons.phone_outlined),
                helperText: '8 оронтой, 6–9-өөр эхэлнэ',
              ),
              validator: validatePhone,
            ),
            const SizedBox(height: 12),
            const FieldLabel('Нууц үг'),
            TextFormField(
              controller: _password,
              onChanged: (_) => auth.clearError(),
              obscureText: !_showPassword,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.lock_outline),
                helperText: '6-аас доошгүй тэмдэгт',
                suffixIcon: IconButton(
                  tooltip: _showPassword ? 'Нууц үг нуух' : 'Нууц үг харах',
                  onPressed: () =>
                      setState(() => _showPassword = !_showPassword),
                  icon: Icon(
                    _showPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                ),
              ),
              validator: validatePassword,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: auth.busy ? null : _submit,
              child: auth.busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Бүртгүүлэх'),
            ),
          ],
        ),
      ),
    );
  }
}
