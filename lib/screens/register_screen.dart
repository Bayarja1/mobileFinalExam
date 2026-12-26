import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/validators.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_form.dart';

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

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthProvider>().register(_name.text, _phone.text, _password.text);
  }

  @override
  Widget build(BuildContext context) => AuthForm(
    formKey: _formKey,
    title: 'Бүртгүүлэх',
    submitLabel: 'Бүртгүүлэх',
    onSubmit: _submit,
    fields: [
      TextFormField(
        controller: _name,
        decoration: const InputDecoration(labelText: 'Нэр'),
        textInputAction: TextInputAction.next,
        validator: validateName,
      ),
      TextFormField(
        controller: _phone,
        decoration: const InputDecoration(labelText: 'Утас'),
        keyboardType: TextInputType.phone,
        textInputAction: TextInputAction.next,
        validator: validatePhone,
      ),
      TextFormField(
        controller: _password,
        decoration: const InputDecoration(
          labelText: 'Нууц үг',
          helperText: 'Хамгийн багадаа 6 тэмдэгт',
        ),
        obscureText: true,
        onFieldSubmitted: (_) => _submit(),
        validator: validatePassword,
      ),
    ],
    footer: TextButton(
      onPressed: () {
        context.read<AuthProvider>().clearError();
        context.go('/login');
      },
      child: const Text('Бүртгэлтэй бол нэвтрэх'),
    ),
  );
}
