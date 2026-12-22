import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/finmate_tokens.dart';
import '../../../../core/widgets/finmate_content_surface.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../providers/profile_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentUserProvider);
    final hasPassword = profile.asData?.value.hasPassword;
    return Scaffold(
      backgroundColor: FinMateColors.babyBlue,
      body: Column(
        children: [
          const SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(23, 18, 23, 22),
              child: Center(
                child: Text(
                  'Profile',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
          Expanded(
            child: FinMateContentSurface(
              child: RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(currentUserProvider);
                  await ref.read(currentUserProvider.future);
                },
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(23, 30, 23, 100),
                  children: [
                    profile.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (_, _) => _ProfileError(
                        onRetry: () => ref.invalidate(currentUserProvider),
                      ),
                      data: (user) => Column(
                        children: [
                          CircleAvatar(
                            radius: 42,
                            backgroundColor: FinMateColors.babyBlue,
                            child: Text(
                              user.initials,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            user.fullName,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            user.email,
                            style: const TextStyle(
                              color: FinMateColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    _ProfileAction(
                      Icons.edit_outlined,
                      'Edit Profile',
                      'Change your display name',
                      () => context.push('/profile/edit'),
                    ),
                    _ProfileAction(
                      Icons.lock_outline,
                      'Change Password',
                      hasPassword == true
                          ? 'Update your password securely'
                          : hasPassword == false
                          ? 'This account has no password to change'
                          : 'Password availability is unavailable. Refresh profile.',
                      () => context.push('/profile/password'),
                      enabled: hasPassword == true,
                    ),
                    _ProfileAction(
                      Icons.info_outline,
                      'About FinMate',
                      'Version and application information',
                      () => context.push('/profile/about'),
                    ),
                    _ProfileAction(
                      Icons.logout,
                      'Log Out',
                      'Securely end this session',
                      () => _confirmLogout(context, ref),
                      destructive: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text(
          'You will need to sign in again to access your financial data.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(authControllerProvider.notifier).logout();
    }
  }
}

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});
  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileState();
}

class _EditProfileState extends ConsumerState<EditProfileScreen> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  bool initialized = false;
  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(currentUserProvider);
    final mutation = ref.watch(profileMutationProvider);
    final user = profile.asData?.value;
    if (user != null && !initialized) {
      initialized = true;
      name.text = user.fullName;
    }
    return _StandalonePage(
      title: 'Edit Profile',
      child: profile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) =>
            _ProfileError(onRetry: () => ref.invalidate(currentUserProvider)),
        data: (user) => Form(
          key: formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(23, 26, 23, 100),
            children: [
              TextFormField(
                key: const Key('profile-full-name'),
                controller: name,
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  errorText: mutation.fieldErrors['full_name']?.firstOrNull,
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return 'Full name is required.';
                  if (text.length > 100) return 'Use 100 characters or fewer.';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: user.email,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  helperText: 'Email changes are not supported.',
                ),
              ),
              if (mutation.error != null) ...[
                const SizedBox(height: 15),
                Text(
                  mutation.unknown
                      ? 'The update result is unknown. Refresh Profile before submitting again.'
                      : 'Unable to update profile.',
                  style: const TextStyle(color: FinMateColors.error),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                key: const Key('save-profile'),
                onPressed: mutation.submitting || mutation.unknown
                    ? null
                    : () => _save(context),
                child: mutation.submitting
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save Changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save(BuildContext context) async {
    if (!formKey.currentState!.validate()) return;
    final result = await ref
        .read(profileMutationProvider.notifier)
        .update(name.text);
    if (result != null && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Profile updated.')));
      context.pop();
    }
  }
}

class AboutFinMateScreen extends StatelessWidget {
  const AboutFinMateScreen({super.key});
  static const version = '1.0.0+1';
  @override
  Widget build(BuildContext context) => const _StandalonePage(
    title: 'About FinMate',
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(23, 34, 23, 80),
      child: Column(
        children: [
          CircleAvatar(
            radius: 46,
            backgroundColor: FinMateColors.babyBlue,
            child: Icon(Icons.account_balance_wallet, size: 44),
          ),
          SizedBox(height: 18),
          Text(
            'FinMate',
            style: TextStyle(fontSize: 27, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 8),
          Text(
            'A personal finance companion for accounts, transactions, budgets, saving goals and financial planning.',
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 18),
          Text(
            'Version $version',
            style: TextStyle(color: FinMateColors.textMuted),
          ),
        ],
      ),
    ),
  );
}

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});
  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends ConsumerState<ChangePasswordScreen> {
  final formKey = GlobalKey<FormState>();
  final current = TextEditingController();
  final password = TextEditingController();
  final confirmation = TextEditingController();
  bool showCurrent = false, showNew = false;
  @override
  void dispose() {
    current.dispose();
    password.dispose();
    confirmation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(passwordMutationProvider);
    final hasPassword = ref
        .watch(currentUserProvider)
        .asData
        ?.value
        .hasPassword;
    return _StandalonePage(
      title: 'Change Password',
      child: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(23, 26, 23, 100),
          children: [
            _PasswordField(
              key: const Key('current-password'),
              controller: current,
              label: 'Current Password',
              visible: showCurrent,
              error: state.fieldErrors['current_password']?.firstOrNull,
              onToggle: () => setState(() => showCurrent = !showCurrent),
            ),
            const SizedBox(height: 15),
            _PasswordField(
              key: const Key('new-password'),
              controller: password,
              label: 'New Password',
              visible: showNew,
              error: state.fieldErrors['password']?.firstOrNull,
              onToggle: () => setState(() => showNew = !showNew),
              validator: (value) => (value?.length ?? 0) < 8
                  ? 'Use at least 8 characters.'
                  : null,
            ),
            const SizedBox(height: 15),
            _PasswordField(
              key: const Key('confirm-password'),
              controller: confirmation,
              label: 'Confirm New Password',
              visible: showNew,
              onToggle: () => setState(() => showNew = !showNew),
              validator: (value) =>
                  value != password.text ? 'Passwords do not match.' : null,
            ),
            if (state.error != null) ...[
              const SizedBox(height: 14),
              Text(
                state.unknown
                    ? 'The result is unknown. Do not retry until the server is reachable and your login has been checked.'
                    : 'Unable to change password.',
                style: const TextStyle(color: FinMateColors.error),
              ),
            ],
            if (hasPassword != true) ...[
              const SizedBox(height: 14),
              Text(
                hasPassword == false
                    ? 'This account has no password to change.'
                    : 'Password availability is unavailable. Refresh profile.',
                style: const TextStyle(color: FinMateColors.textMuted),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed:
                  hasPassword != true || state.submitting || state.unknown
                  ? null
                  : _submit,
              child: state.submitting
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Change Password'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!formKey.currentState!.validate()) return;
    final ok = await ref
        .read(passwordMutationProvider.notifier)
        .change(
          currentPassword: current.text,
          password: password.text,
          confirmation: confirmation.text,
        );
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password changed. Other sessions were signed out.'),
        ),
      );
      context.pop();
    }
  }
}

class _PasswordField extends StatelessWidget {
  const _PasswordField({
    required super.key,
    required this.controller,
    required this.label,
    required this.visible,
    required this.onToggle,
    this.error,
    this.validator,
  });
  final TextEditingController controller;
  final String label;
  final bool visible;
  final VoidCallback onToggle;
  final String? error;
  final String? Function(String?)? validator;
  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    obscureText: !visible,
    autocorrect: false,
    enableSuggestions: false,
    decoration: InputDecoration(
      labelText: label,
      errorText: error,
      suffixIcon: IconButton(
        onPressed: onToggle,
        icon: Icon(visible ? Icons.visibility_off : Icons.visibility),
      ),
    ),
    validator:
        validator ??
        (value) => (value?.isEmpty ?? true) ? 'This field is required.' : null,
  );
}

class _StandalonePage extends StatelessWidget {
  const _StandalonePage({required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: FinMateColors.babyBlue,
    body: Column(
      children: [
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 9, 20, 14),
            child: Row(
              children: [
                IconButton(
                  onPressed: () =>
                      context.canPop() ? context.pop() : context.go('/profile'),
                  icon: const Icon(Icons.arrow_back),
                ),
                Expanded(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
        ),
        Expanded(child: FinMateContentSurface(child: child)),
      ],
    ),
  );
}

class _ProfileAction extends StatelessWidget {
  const _ProfileAction(
    this.icon,
    this.title,
    this.subtitle,
    this.onTap, {
    this.destructive = false,
    this.enabled = true,
  });
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  final bool destructive;
  final bool enabled;
  @override
  Widget build(BuildContext context) => Card(
    color: FinMateColors.lighterBlue,
    child: ListTile(
      leading: Icon(icon, color: destructive ? FinMateColors.error : null),
      title: Text(
        title,
        style: TextStyle(color: destructive ? FinMateColors.error : null),
      ),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      enabled: enabled,
      onTap: enabled ? onTap : null,
    ),
  );
}

class _ProfileError extends StatelessWidget {
  const _ProfileError({required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('Unable to load profile.'),
        TextButton(onPressed: onRetry, child: const Text('Retry')),
      ],
    ),
  );
}
