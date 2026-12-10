import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
import '../../data/models/requests.dart';
import '../../domain/entities/library.dart';
import '../library/library_controllers.dart';

/// Create-playlist dialog. Returns the created playlist.
Future<Playlist?> showCreatePlaylistDialog(
  BuildContext context,
  WidgetRef ref,
) => showDialog<Playlist>(
  context: context,
  useRootNavigator: true,
  builder: (_) => const _PlaylistFormDialog(),
);

/// Edit name, description, cover image URL and visibility.
Future<void> showEditPlaylistDialog(
  BuildContext context,
  PlaylistDetail playlist,
) => showDialog<void>(
  context: context,
  useRootNavigator: true,
  builder: (_) => _PlaylistFormDialog(existing: playlist),
);

class _PlaylistFormDialog extends ConsumerStatefulWidget {
  const _PlaylistFormDialog({this.existing});
  final PlaylistDetail? existing;

  @override
  ConsumerState<_PlaylistFormDialog> createState() =>
      _PlaylistFormDialogState();
}

class _PlaylistFormDialogState extends ConsumerState<_PlaylistFormDialog> {
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _description = TextEditingController(
    text: widget.existing?.description,
  );
  late final _cover = TextEditingController(text: widget.existing?.coverImage);
  late bool _public = widget.existing?.isPublic ?? false;
  final _form = GlobalKey<FormState>();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _cover.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final controller = ref.read(playlistsProvider.notifier);
    try {
      final existing = widget.existing;
      if (existing == null) {
        final created = await controller.create(
          name: _name.text.trim(),
          description: _description.text.trim().isEmpty
              ? null
              : _description.text.trim(),
          isPublic: _public,
        );
        if (mounted) Navigator.of(context).pop(created);
      } else {
        // Only changed fields are sent; an empty string clears a value.
        await controller.edit(
          existing.id,
          UpdatePlaylistRequest(
            name: _name.text.trim() != existing.name ? _name.text.trim() : null,
            description:
                _description.text.trim() != (existing.description ?? '')
                ? _description.text.trim()
                : null,
            coverImage: _cover.text.trim() != (existing.coverImage ?? '')
                ? _cover.text.trim()
                : null,
            isPublic: _public != existing.isPublic ? _public : null,
          ),
        );
        if (mounted) Navigator.of(context).pop();
      }
    } on ApiException catch (error) {
      setState(() {
        _saving = false;
        _error = error.fieldErrors.values.firstOrNull ?? error.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.existing != null;
    return AlertDialog(
      title: Text(editing ? 'Edit playlist' : 'New playlist'),
      content: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _name,
                autofocus: !editing,
                maxLength: 100,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Give it a name' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _description,
                maxLength: 300,
                maxLines: 3,
                minLines: 1,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                ),
              ),
              if (editing) ...[
                const SizedBox(height: 8),
                TextFormField(
                  controller: _cover,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'Cover image URL (https)',
                    helperText: 'Leave empty to use the first song’s artwork',
                  ),
                  validator: (v) {
                    final value = v?.trim() ?? '';
                    if (value.isEmpty) return null;
                    final uri = Uri.tryParse(value);
                    return uri != null &&
                            uri.scheme == 'https' &&
                            uri.host.isNotEmpty
                        ? null
                        : 'Use an https:// image link';
                  },
                ),
              ],
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _public,
                onChanged: (v) => setState(() => _public = v),
                title: const Text('Public'),
                subtitle: const Text('Anyone with the link can view it'),
              ),
              if (_error != null)
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: Text(editing ? 'Save' : 'Create'),
        ),
      ],
    );
  }
}
