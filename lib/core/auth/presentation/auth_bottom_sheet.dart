import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/auth_controller.dart';

/// Shown whenever a guest tries to post, vote, or comment in Community.
/// Signing in just records a display name — there is no backend auth yet.
class AuthBottomSheet extends ConsumerStatefulWidget {
  const AuthBottomSheet({super.key, this.message});

  final String? message;

  @override
  ConsumerState<AuthBottomSheet> createState() => _AuthBottomSheetState();
}

class _AuthBottomSheetState extends ConsumerState<AuthBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await ref
        .read(authControllerProvider.notifier)
        .signIn(_usernameController.text.trim());
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: 24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Sign in to continue',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              widget.message ??
                  'Posting, voting, and commenting need a username.',
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('auth-username-field'),
              controller: _usernameController,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Username'),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Enter a username'
                  : null,
            ),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('auth-submit-button'),
              onPressed: _submit,
              child: const Text('Continue'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
