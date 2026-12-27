import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/validators.dart';
import '../providers/auth_provider.dart';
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
  bool _showPassword = false;
  bool _submitted = false;

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_submitted) setState(() => _submitted = true);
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
        autovalidateMode: _submitted
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const FieldLabel('Утас'),
            TextFormField(
              key: const Key('login_phone'),
              controller: _phone,
              onChanged: (_) => auth.clearError(),
              keyboardType: TextInputType.phone,
              // gadaad garnaas ch useg bichigdehgui
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              maxLength: 8,
              decoration: const InputDecoration(
                hintText: '88001234',
                helperText: '8 оронтой, 6–9-өөр эхэлнэ',
                counterText: '',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: validatePhone,
            ),
            const SizedBox(height: 12),
            const FieldLabel('Нууц үг'),
            TextFormField(
              key: const Key('login_password'),
              controller: _password,
              onChanged: (_) => auth.clearError(),
              obscureText: !_showPassword,
              forceErrorText: auth.error,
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
              onFieldSubmitted: (_) => _submit(),
            ),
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
