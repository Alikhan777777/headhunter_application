import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../constants.dart';
import '../components/components.dart';
import '../components/auth_form.dart';
import '../models/user_role.dart';
import '../providers.dart';

class AccountPage extends ConsumerStatefulWidget {
  const AccountPage({
    super.key,
    required this.useLightMode,
    required this.colorSelected,
    required this.onThemeChanged,
    required this.onColorChanged,
  });

  final bool useLightMode;
  final ColorSelection colorSelected;
  final ValueChanged<bool> onThemeChanged;
  final ValueChanged<int> onColorChanged;

  @override
  ConsumerState<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends ConsumerState<AccountPage> {
  late bool _useLightMode;
  late ColorSelection _colorSelected;

  @override
  void initState() {
    super.initState();
    _useLightMode = widget.useLightMode;
    _colorSelected = widget.colorSelected;
  }

  @override
  Widget build(BuildContext context) {
    final userDao = ref.watch(userDaoProvider);
    final loggedIn = userDao.isLoggedIn();
    final role = userDao.role();
    final theme = Theme.of(context);

    if (loggedIn && !userDao.isProfileLoaded) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!loggedIn)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: AuthForm(
                  compact: true,
                  onAuthenticated: () {
                    if (mounted) setState(() {});
                  },
                ),
              ),
            )
          else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 44,
                      backgroundColor: theme.colorScheme.primaryContainer,
                      child: Text(
                        _initials(userDao.displayName()),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      userDao.displayName(),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    _RoleBadge(role: role),
                    const SizedBox(height: 8),
                    Text(
                      userDao.email() ?? '',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (role != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        role.description,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.logout),
                        label: const Text('Sign Out'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red[700],
                          side: BorderSide(color: Colors.red[300]!),
                        ),
                        onPressed: () async {
                          await userDao.logout();
                          if (context.mounted) context.go('/login');
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Settings',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.brightness_6),
                title: const Text('Dark Mode'),
                trailing: Switch(
                  value: !_useLightMode,
                  onChanged: (value) {
                    setState(() => _useLightMode = !value);
                    widget.onThemeChanged(_useLightMode);
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'App Color',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: List.generate(
                        ColorSelection.values.length,
                        (index) => ColorButton(
                          color: ColorSelection.values[index].color,
                          selected:
                              _colorSelected == ColorSelection.values[index],
                          onPressed: () {
                            setState(() {
                              _colorSelected = ColorSelection.values[index];
                            });
                            widget.onColorChanged(index);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

class _RoleBadge extends StatelessWidget {
  const _RoleBadge({required this.role});

  final UserRole? role;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (role == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: theme.colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          'Role not set — sign out and sign in again',
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onErrorContainer,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    final isRecruiter = role == UserRole.recruiter;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isRecruiter
            ? theme.colorScheme.primaryContainer
            : theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isRecruiter ? Icons.business_center : Icons.work_outline,
            size: 20,
            color: isRecruiter
                ? theme.colorScheme.onPrimaryContainer
                : theme.colorScheme.onSecondaryContainer,
          ),
          const SizedBox(width: 8),
          Text(
            'Account type: ${role!.label}',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: isRecruiter
                  ? theme.colorScheme.onPrimaryContainer
                  : theme.colorScheme.onSecondaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}
