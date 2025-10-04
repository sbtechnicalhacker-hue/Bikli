import 'package:flutter/material.dart';

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool loading;

  const PrimaryButton({super.key, required this.label, required this.onPressed, this.loading = false});

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: loading ? null : onPressed,
      child: loading
          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
          : Text(label),
    );
  }
}

class LabeledTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool obscure;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;

  const LabeledTextField({
    super.key,
    required this.label,
    required this.controller,
    this.obscure = false,
    this.validator,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      validator: validator,
    );
  }
}

class ResponsiveScaffold extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? floatingActionButton;

  const ResponsiveScaffold({super.key, this.appBar, required this.body, this.floatingActionButton});

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.of(context).size.width > 600 ? 24.0 : 12.0;
    return Scaffold(
      appBar: appBar,
      body: Padding(padding: EdgeInsets.all(padding), child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 900), child: body))),
      floatingActionButton: floatingActionButton,
    );
  }
}

class BadgeChip extends StatelessWidget {
  final String label;
  final String? emoji;
  const BadgeChip({super.key, required this.label, this.emoji});

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: emoji != null ? Text(emoji!) : null,
      label: Text(label),
    );
  }
}
