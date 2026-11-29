import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/application/auth_controller.dart';
import '../application/community_feed_controller.dart';
import '../domain/post_flair.dart';

class CreatePostSheet extends ConsumerStatefulWidget {
  const CreatePostSheet({super.key});

  @override
  ConsumerState<CreatePostSheet> createState() => _CreatePostSheetState();
}

class _CreatePostSheetState extends ConsumerState<CreatePostSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  PostFlair _flair = PostFlair.discussion;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    final author = ref.read(authControllerProvider).username ?? 'Guest';
    await ref.read(communityFeedControllerProvider.notifier).createPost(
      author: author,
      title: _titleController.text.trim(),
      body: _bodyController.text.trim(),
      flair: _flair,
    );

    if (mounted) Navigator.of(context).pop();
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
              'New Post',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('create-post-title-field'),
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
              validator: (value) =>
                  (value == null || value.trim().isEmpty) ? 'Enter a title' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('create-post-body-field'),
              controller: _bodyController,
              decoration: const InputDecoration(labelText: 'Body'),
              maxLines: 3,
              validator: (value) =>
                  (value == null || value.trim().isEmpty) ? 'Enter a body' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<PostFlair>(
              key: const Key('create-post-flair-field'),
              initialValue: _flair,
              decoration: const InputDecoration(labelText: 'Flair'),
              items: [
                for (final flair in PostFlair.values)
                  DropdownMenuItem(value: flair, child: Text(flair.label)),
              ],
              onChanged: (value) => setState(() => _flair = value ?? _flair),
            ),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('create-post-submit-button'),
              onPressed: _isSubmitting ? null : _submit,
              child: const Text('Post'),
            ),
          ],
        ),
      ),
    );
  }
}
