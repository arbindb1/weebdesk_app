import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../network/api_error.dart';
import '../../ui/arcade_button.dart';
import '../application/auth_controller.dart';

/// Shown whenever a guest tries to post, vote, or comment in Community.
class AuthBottomSheet extends ConsumerStatefulWidget {
  const AuthBottomSheet({super.key, this.message});

  final String? message;

  @override
  ConsumerState<AuthBottomSheet> createState() => _AuthBottomSheetState();
}

class _AuthBottomSheetState extends ConsumerState<AuthBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _registering = false;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _submitting = true;
      _error = null;
    });

    final auth = ref.read(authControllerProvider.notifier);
    try {
      if (_registering) {
        await auth.register(
          name: _name.text.trim(),
          email: _email.text.trim(),
          password: _password.text,
          passwordConfirmation: _confirmation.text,
        );
      } else {
        await auth.login(email: _email.text.trim(), password: _password.text);
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = apiErrorMessage(error);
      });
    }
  }

  static String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'Required' : null;

  Widget _field(
    String name,
    String label,
    TextEditingController controller, {
    bool obscure = false,
    TextInputType? keyboardType,
    String? Function(String?) validator = _required,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        key: Key('auth-$name-field'),
        controller: controller,
        obscureText: obscure,
        autocorrect: false,
        keyboardType: keyboardType,
        decoration: InputDecoration(labelText: label),
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.arcade.tierList;

    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _registering ? 'CREATE ACCOUNT' : 'SIGN IN',
            style: context.arcadeText.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            widget.message ??
                'Posting, voting, and commenting need an account.',
          ),
          const SizedBox(height: 16),
          if (_registering) _field('name', 'Display name', _name),
          _field(
            'email',
            'Email',
            _email,
            keyboardType: TextInputType.emailAddress,
          ),
          _field('password', 'Password', _password, obscure: true),
          if (_registering)
            _field(
              'confirmation',
              'Confirm password',
              _confirmation,
              obscure: true,
              validator: (value) =>
                  value == _password.text ? null : 'Passwords do not match',
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: accent),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_error!)),
                ],
              ),
            ),
          ArcadeButton(
            key: const Key('auth-submit-button'),
            label: _registering ? 'Register' : 'Sign in',
            accent: accent,
            loading: _submitting,
            onPressed: _submit,
          ),
          const SizedBox(height: 12),
          ArcadeButton(
            key: const Key('auth-mode-toggle'),
            label: _registering ? 'I have an account' : 'Create an account',
            accent: accent,
            variant: ArcadeButtonVariant.outline,
            onPressed: _submitting
                ? null
                : () => setState(() {
                    _registering = !_registering;
                    _error = null;
                  }),
          ),
        ],
      ),
    );
  }
}
