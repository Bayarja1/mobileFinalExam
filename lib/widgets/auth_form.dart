import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import 'brand_background.dart';
import 'home_layout.dart';

class AuthForm extends StatelessWidget {
  const AuthForm({
    super.key,
    required this.formKey,
    required this.title,
    required this.fields,
    required this.submitLabel,
    required this.onSubmit,
    required this.footer,
  });

  final GlobalKey<FormState> formKey;
  final String title;
  final List<Widget> fields;
  final String submitLabel;
  final VoidCallback onSubmit;
  final Widget footer;

  @override
  Widget build(BuildContext context) => AnnotatedRegion(
    value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
    child: Scaffold(
      body: BrandBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 24, 24, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GlassIcon(Icons.local_shipping_outlined, size: 60),
                    SizedBox(height: 20),
                    Text(
                      'Карго',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Ачаагаа бүртгүүлж, явцыг нь хянаарай',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: BrandSheet(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: _form(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _form(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: theme.textTheme.headlineMedium),
          const SizedBox(height: 20),
          for (final field in fields) ...[field, const SizedBox(height: 16)],
          if (auth.error != null) ...[
            Text(auth.error!, style: TextStyle(color: theme.colorScheme.error)),
            const SizedBox(height: 16),
          ],
          FilledButton(
            onPressed: auth.isLoading ? null : onSubmit,
            child: auth.isLoading
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(submitLabel),
          ),
          const SizedBox(height: 8),
          footer,
        ],
      ),
    );
  }
}
