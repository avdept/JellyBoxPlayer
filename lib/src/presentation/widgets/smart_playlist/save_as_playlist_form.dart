import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/params/params.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/home_sections_provider.dart';
import 'package:jplayer/src/domain/providers/item_list_providers.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_songs_source.dart';
import 'package:jplayer/src/presentation/themes/app_colors.dart';
import 'package:jplayer/src/presentation/widgets/app_checkbox.dart';
import 'package:jplayer/src/presentation/widgets/app_text_input.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/smart_playlist/smart_modal_theme.dart';

class SaveAsPlaylistForm extends ConsumerStatefulWidget {
  const SaveAsPlaylistForm({required this.playlist, super.key});

  final SmartPlaylist playlist;

  @override
  ConsumerState<SaveAsPlaylistForm> createState() => _SaveAsPlaylistFormState();
}

class _SaveAsPlaylistFormState extends ConsumerState<SaveAsPlaylistForm> {
  late final _name = TextEditingController(text: widget.playlist.name);
  var _isPublic = true;
  var _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    if (_busy || name.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final client = ref.read(mediaServerClientProvider);
    String? createdId;
    try {
      final songs = await ref
          .read(playlistSongsSourceProvider)
          .songsOf(widget.playlist.id);
      if (songs.isEmpty) {
        _fail('This playlist has no songs yet.');
        return;
      }
      createdId = await client.createPlaylist(
        PlaylistData(
          name: name,
          userId: ref.read(currentUserProvider)!.userId,
          isPublic: _isPublic,
        ),
      );
      if (createdId == null) throw StateError('no playlist id');
      await client.replacePlaylistItems(
        playlistId: createdId,
        itemIds: [for (final song in songs) song.id],
      );
      await _copyCover(createdId, name);
      ref
        ..invalidate(playlistsProvider)
        ..invalidate(homePlaylistsProvider);
      if (mounted) Navigator.of(context).pop(true);
    } on Object catch (error) {
      debugPrint('[SmartPlaylists] save as playlist failed: $error');
      if (createdId case final id?) {
        await client.deletePlaylist(id).catchError((Object _) {});
      }
      _fail("Couldn't save the playlist to your server.");
    }
  }

  Future<void> _copyCover(String playlistId, String name) async {
    final covers = ref.read(playlistCoversProvider.notifier);
    try {
      await covers.restored;
      final design = covers.designOf(widget.playlist.id);
      if (design == null) return;
      await covers.save(
        playlistId,
        design.title == widget.playlist.name
            ? design.copyWith(title: name)
            : design,
      );
    } on Object catch (error) {
      debugPrint('[SmartPlaylists] copying the cover failed: $error');
    }
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final secondary = TextStyle(
      fontSize: 13,
      color: AppColors.from(context).secondaryText,
    );
    return SmartModalTheme(
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ModalFormHeader('Save as playlist'),
            const SizedBox(height: 8),
            Text(
              'Saves the current songs as a normal playlist on your server. '
              'It does not change when this smart playlist updates.',
              style: secondary,
            ),
            const SizedBox(height: 12),
            AppTextInput(
              controller: _name,
              fontSize: 16,
              autofocus: true,
              hint: 'Playlist name',
              onChanged: (_) => setState(() {}),
            ),
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  error,
                  style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppCheckbox(
                value: _isPublic,
                label: const Text('Is public'),
                onChanged: (value) => setState(() => _isPublic = value),
              ),
            ),
            const SizedBox(height: 16),
            ModalFormActions(
              submitLabel: 'Save',
              onSubmit: _name.text.trim().isEmpty
                  ? null
                  : () => unawaited(_submit()),
              busy: _busy,
            ),
          ],
        ),
      ),
    );
  }
}
