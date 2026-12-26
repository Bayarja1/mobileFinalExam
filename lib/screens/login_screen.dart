import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/validators.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_form.dart';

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

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthProvider>().login(_phone.text, _password.text);
  }

  @override
  Widget build(BuildContext context) => AuthForm(
    formKey: _formKey,
    title: 'Нэвтрэх',
    submitLabel: 'Нэвтрэх',
    onSubmit: _submit,
    fields: [
      TextFormField(
        controller: _phone,
        decoration: const InputDecoration(labelText: 'Утас'),
        keyboardType: TextInputType.phone,
        textInputAction: TextInputAction.next,
        validator: validatePhone,
      ),
      TextFormField(
        controller: _password,
        decoration: const InputDecoration(labelText: 'Нууц үг'),
        obscureText: true,
        onFieldSubmitted: (_) => _submit(),
        validator: validatePassword,
      ),
    ],
    footer: TextButton(
      onPressed: () {
        context.read<AuthProvider>().clearError();
        context.go('/register');
      },
      child: const Text('Шинээр бүртгүүлэх'),
    ),
  );
}
