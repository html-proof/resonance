import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/errors/app_exception.dart';
import '../../core/providers.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/requests.dart';
import '../../domain/entities/library.dart';
import '../../shared/extensions/navigation.dart';
import '../../shared/widgets/artwork.dart';
import '../../shared/widgets/states.dart';
import '../auth/auth_controller.dart';
import '../settings/settings_screen.dart';

final devicesProvider = FutureProvider.autoDispose<List<Device>>(
  (ref) => ref.watch(userRepositoryProvider).devices(),
);

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final theme = Theme.of(context);
    if (user == null) return const Scaffold(body: SizedBox.shrink());
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(devicesProvider);
              await ref.read(authControllerProvider.notifier).refreshUser();
            },
            child: ListView(
              padding: const EdgeInsets.only(bottom: 40),
              children: [
                const SizedBox(height: 16),
                Center(
                  child: user.avatarUrl == null
                      ? CircleAvatar(
                          radius: 48,
                          backgroundColor: theme.colorScheme.primaryContainer,
                          child: Text(
                            user.shownName.characters.first.toUpperCase(),
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                        )
                      : ArtworkWidget(
                          url: user.avatarUrl,
                          size: 96,
                          circle: true,
                          icon: Icons.person_rounded,
                        ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    user.shownName,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                Center(
                  child: Text(
                    '@${user.username} · ${user.email}',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                if (user.bio?.isNotEmpty ?? false)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                    child: Text(user.bio!, textAlign: TextAlign.center),
                  ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      [
                        'Member since ${DateFormat.yMMMM().format(user.createdAt.toLocal())}',
                        ?user.country,
                      ].join(' · '),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('Edit profile'),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (_) => _EditProfileDialog(user: user),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.tune_rounded),
                  title: const Text('Music preferences'),
                  subtitle: const Text('Languages, artists and genres'),
                  onTap: () => GoRouter.of(context).push('/preferences'),
                ),
                const ListTile(
                  leading: Icon(Icons.verified_user_outlined),
                  title: Text('Signed in with Google'),
                  subtitle: Text(
                    'Your Google account is how you sign in. Resonance never '
                    'sees your Google password.',
                  ),
                ),
                const SectionHeader(
                  title: 'Signed-in devices',
                  subtitle: 'Sign out a device you no longer use',
                ),
                const _DevicesList(),
                const Divider(height: 32),
                ListTile(
                  leading: Icon(
                    Icons.logout_rounded,
                    color: theme.colorScheme.error,
                  ),
                  title: Text(
                    'Sign out',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                  onTap: () => confirmSignOut(context, ref),
                ),
                ListTile(
                  leading: Icon(
                    Icons.delete_forever_rounded,
                    color: theme.colorScheme.error,
                  ),
                  title: Text(
                    'Delete account',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                  subtitle: const Text(
                    'Permanently erase your playlists, likes, history and '
                    'recommendations',
                  ),
                  onTap: () => confirmDeleteAccount(context, ref),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DevicesList extends ConsumerWidget {
  const _DevicesList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final devices = ref.watch(devicesProvider);
    return devices.when(
      loading: () => const LoadingSkeleton.list(count: 2),
      error: (error, _) => ErrorState(
        error: error,
        compact: true,
        onRetry: () => ref.invalidate(devicesProvider),
      ),
      data: (list) => Column(
        children: [
          for (final device in list)
            ListTile(
              leading: Icon(switch (device.platform) {
                'android' => Icons.phone_android_rounded,
                'ios' => Icons.phone_iphone_rounded,
                'web' => Icons.language_rounded,
                _ => Icons.devices_other_rounded,
              }),
              title: Text(device.deviceName),
              subtitle: Text(
                device.current
                    ? 'This device'
                    : 'Last active ${formatRelative(device.lastSeenAt)}',
              ),
              trailing: device.current
                  ? const Chip(label: Text('Current'))
                  : IconButton(
                      tooltip: 'Sign out this device',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () async {
                        try {
                          await ref
                              .read(userRepositoryProvider)
                              .removeDevice(device.id);
                          ref.invalidate(devicesProvider);
                          if (context.mounted) {
                            context.showMessage(
                              'Signed out ${device.deviceName}',
                            );
                          }
                        } on Object catch (error) {
                          if (context.mounted) {
                            context.showMessage(describeError(error));
                          }
                        }
                      },
                    ),
            ),
        ],
      ),
    );
  }
}

class _EditProfileDialog extends ConsumerStatefulWidget {
  const _EditProfileDialog({required this.user});
  final User user;

  @override
  ConsumerState<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends ConsumerState<_EditProfileDialog> {
  final _form = GlobalKey<FormState>();
  late final _username = TextEditingController(text: widget.user.username);
  late final _displayName = TextEditingController(
    text: widget.user.displayName,
  );
  late final _bio = TextEditingController(text: widget.user.bio);
  late final _avatar = TextEditingController(text: widget.user.avatarUrl);
  late final _country = TextEditingController(text: widget.user.country);
  bool _busy = false;
  Map<String, String> _errors = const {};

  @override
  void dispose() {
    for (final c in [_username, _displayName, _bio, _avatar, _country]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Only changed fields are sent; an emptied field is sent as "" so the
  /// server clears it.
  String? _changed(TextEditingController c, String? original) {
    final value = c.text.trim();
    return value == (original ?? '') ? null : value;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final u = widget.user;
    final request = UpdateProfileRequest(
      username: _changed(_username, u.username),
      displayName: _changed(_displayName, u.displayName),
      bio: _changed(_bio, u.bio),
      avatarUrl: _changed(_avatar, u.avatarUrl),
      country: _changed(_country, u.country)?.toUpperCase(),
    );
    if (request.toJson().isEmpty) {
      Navigator.pop(context);
      return;
    }
    setState(() {
      _busy = true;
      _errors = const {};
    });
    try {
      final updated = await ref
          .read(userRepositoryProvider)
          .updateProfile(request);
      ref.read(authControllerProvider.notifier).updateUser(updated);
      if (mounted) Navigator.pop(context);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _errors = error.kind == ApiErrorKind.conflict
            ? const {'username': 'That username is taken'}
            : error.fieldErrors;
      });
      if (_errors.isEmpty) context.showMessage(error.message);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Edit profile'),
    content: SizedBox(
      width: 420,
      child: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _username,
                decoration: InputDecoration(
                  labelText: 'Username',
                  errorText: _errors['username'],
                ),
                validator: (v) {
                  final value = v?.trim() ?? '';
                  if (value.length < 3 || value.length > 32) {
                    return 'Use 3-32 characters';
                  }
                  if (!RegExp(r'^[A-Za-z0-9_.]+$').hasMatch(value) ||
                      value.startsWith('.') ||
                      value.endsWith('.') ||
                      value.contains('..')) {
                    return 'Letters, digits, _ and . (not at the ends)';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _displayName,
                maxLength: 64,
                decoration: InputDecoration(
                  labelText: 'Display name',
                  errorText: _errors['display_name'],
                ),
              ),
              TextFormField(
                controller: _bio,
                maxLength: 300,
                maxLines: 3,
                minLines: 1,
                decoration: InputDecoration(
                  labelText: 'Bio',
                  errorText: _errors['bio'],
                ),
              ),
              TextFormField(
                controller: _avatar,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  labelText: 'Avatar image URL (https)',
                  errorText: _errors['avatar_url'],
                ),
                validator: (v) {
                  final value = v?.trim() ?? '';
                  if (value.isEmpty) return null;
                  final uri = Uri.tryParse(value);
                  return uri == null ||
                          uri.scheme != 'https' ||
                          uri.host.isEmpty
                      ? 'Use an https:// image link'
                      : null;
                },
              ),
              TextFormField(
                controller: _country,
                maxLength: 2,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: 'Country code (e.g. IN, AU)',
                  errorText: _errors['country'],
                ),
                validator: (v) {
                  final value = v?.trim() ?? '';
                  if (value.isEmpty) return null;
                  return RegExp(r'^[A-Za-z]{2}$').hasMatch(value)
                      ? null
                      : 'Two letters';
                },
              ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: _busy ? null : () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _busy ? null : _save, child: const Text('Save')),
    ],
  );
}

/// Asks for confirmation, then for a fresh Google sign-in, then deletes the
/// account and everything stored for it.
Future<void> confirmDeleteAccount(BuildContext context, WidgetRef ref) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => const _DeleteAccountDialog(),
  );
  if (confirmed != true || !context.mounted) return;
  final messenger = ScaffoldMessenger.maybeOf(context);
  try {
    final deleted = await ref
        .read(authControllerProvider.notifier)
        .deleteAccount();
    if (!deleted) return;
    messenger?.showSnackBar(
      const SnackBar(content: Text('Your account and data were deleted.')),
    );
  } on ApiException catch (error) {
    if (!context.mounted) return;
    context.showMessage(
      error.kind == ApiErrorKind.forbidden
          ? 'Sign in with the Google account you use for Resonance, then '
                'try again.'
          : describeError(error),
    );
  } on Object catch (error) {
    if (context.mounted) context.showMessage(describeError(error));
  }
}

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  bool _understood = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      icon: Icon(Icons.warning_amber_rounded, color: theme.colorScheme.error),
      title: const Text('Delete your account?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'This permanently deletes your playlists, liked songs, followed '
            'artists, listening history and recommendations, and signs out '
            'every device. It cannot be undone.\n\n'
            "You'll be asked to confirm with Google.",
          ),
          const SizedBox(height: 12),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _understood,
            onChanged: (v) => setState(() => _understood = v ?? false),
            title: const Text('I understand this is permanent'),
            controlAffinity: ListTileControlAffinity.leading,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: theme.colorScheme.error,
            foregroundColor: theme.colorScheme.onError,
          ),
          onPressed: _understood ? () => Navigator.pop(context, true) : null,
          child: const Text('Delete'),
        ),
      ],
    );
  }
}
