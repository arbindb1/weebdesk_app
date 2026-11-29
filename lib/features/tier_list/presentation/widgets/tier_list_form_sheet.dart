import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/ui/arcade_button.dart';

/// Title and description for publishing or editing a tier list. Pops `true`
/// once [onSubmit] succeeds.
class TierListFormSheet extends StatefulWidget {
  const TierListFormSheet({
    super.key,
    required this.heading,
    required this.submitLabel,
    required this.onSubmit,
    this.initialTitle = '',
    this.initialDescription = '',
  });

  final String heading;
  final String submitLabel;
  final String initialTitle;
  final String initialDescription;
  final Future<void> Function(String title, String? description) onSubmit;

  @override
  State<TierListFormSheet> createState() => _TierListFormSheetState();
}

class _TierListFormSheetState extends State<TierListFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.initialTitle);
  late final _description = TextEditingController(
    text: widget.initialDescription,
  );
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    final description = _description.text.trim();
    try {
      await widget.onSubmit(
        _title.text.trim(),
        description.isEmpty ? null : description,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = apiErrorMessage(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.heading.toUpperCase(),
            style: context.arcadeText.titleLarge,
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('tier-list-title-field'),
            controller: _title,
            maxLength: 255,
            decoration: const InputDecoration(labelText: 'Title'),
            validator: (value) => (value == null || value.trim().isEmpty)
                ? 'Enter a title'
                : null,
          ),
          TextFormField(
            key: const Key('tier-list-description-field'),
            controller: _description,
            maxLength: 5000,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Description (optional)',
            ),
          ),
          if (_error != null) ...[Text(_error!), const SizedBox(height: 12)],
          ArcadeButton(
            key: const Key('tier-list-submit-button'),
            label: widget.submitLabel,
            accent: context.arcade.tierList,
            loading: _submitting,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
