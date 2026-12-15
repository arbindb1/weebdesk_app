import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/network/json.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/arcade_sheet.dart';
import '../../application/community_feed_controller.dart';
import '../../data/community_repository.dart';
import '../../domain/share_post_type.dart';
import '../community_actions.dart';
import '../widgets/shared_post_cards.dart';

/// Opens the share sheet. [preview] defaults to the same embedded card the
/// feed renders for [metadata].
Future<void> showShareToCommunitySheet(
  BuildContext context, {
  required SharePostType postType,
  required Json metadata,
  required String title,
  required String defaultCaption,
  Widget? preview,
}) {
  return showArcadeSheet<void>(
    context,
    ShareToCommunitySheet(
      postType: postType,
      metadata: metadata,
      title: title,
      defaultCaption: defaultCaption,
      preview: preview ?? SharedPostCard(type: postType, metadata: metadata),
    ),
  );
}

/// Preview, editable caption and a Post button for one shareable result.
class ShareToCommunitySheet extends ConsumerStatefulWidget {
  const ShareToCommunitySheet({
    super.key,
    required this.postType,
    required this.metadata,
    required this.title,
    required this.defaultCaption,
    required this.preview,
  });

  final SharePostType postType;
  final Json metadata;

  /// Post headline shown on detail screens and in notifications.
  final String title;
  final String defaultCaption;
  final Widget preview;

  @override
  ConsumerState<ShareToCommunitySheet> createState() =>
      _ShareToCommunitySheetState();
}

class _ShareToCommunitySheetState extends ConsumerState<ShareToCommunitySheet> {
  static const int _maxCaption = 140;

  late final TextEditingController _caption = TextEditingController(
    text: widget.defaultCaption,
  );
  bool _sending = false;

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_sending) return;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final repository = ref.read(communityRepositoryProvider);
    final caption = _caption.text.trim();

    setState(() => _sending = true);
    final posted = await runCommunityWrite(
      context,
      ref,
      signInMessage: 'Sign in to share to Community.',
      action: () => repository.createSharePost(
        type: widget.postType,
        title: widget.title,
        caption: caption,
        metadata: widget.metadata,
      ),
    );
    if (!mounted) return;
    setState(() => _sending = false);
    if (!posted) return;

    ref.invalidate(communityFeedControllerProvider);
    navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Posted to Community!'),
          action: SnackBarAction(
            label: 'View in Community',
            onPressed: () => router.go('/community'),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final accent = t.tierList;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('SHARE TO COMMUNITY', style: context.arcadeText.titleLarge),
        const SizedBox(height: 12),
        widget.preview,
        const SizedBox(height: 12),
        TextField(
          key: const Key('share-caption-field'),
          controller: _caption,
          maxLength: _maxCaption,
          maxLines: 2,
          minLines: 1,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Caption (optional)'),
        ),
        const SizedBox(height: 8),
        ArcadeButton(
          key: const Key('share-post-button'),
          label: 'Post',
          icon: Icons.send_rounded,
          accent: accent,
          loading: _sending,
          onPressed: _submit,
        ),
      ],
    );
  }
}
