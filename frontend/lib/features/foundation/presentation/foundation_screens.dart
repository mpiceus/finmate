import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/finmate_tokens.dart';
import '../../../core/widgets/finmate_content_surface.dart';
import '../../../core/widgets/finmate_bottom_navigation.dart';
import '../../../features/auth/presentation/auth_controller.dart';

class FoundationLoginScreen extends StatelessWidget {
  const FoundationLoginScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(FinMateSpacing.xxl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(FinMateSpacing.xxl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.account_balance_wallet_rounded, size: 64),
                    const SizedBox(height: FinMateSpacing.lg),
                    Text(
                      'FinMate',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: FinMateSpacing.md),
                    const Text(
                      'Nền tảng ứng dụng đã sẵn sàng. Đăng nhập email và đăng ký sẽ được kết nối API trong Phase 3.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: FinMateSpacing.xl),
                    TextFormField(
                      enabled: false,
                      decoration: const InputDecoration(labelText: 'Email'),
                    ),
                    const SizedBox(height: FinMateSpacing.md),
                    TextFormField(
                      enabled: false,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Mật khẩu'),
                    ),
                    const SizedBox(height: FinMateSpacing.xl),
                    const SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: null,
                        child: Text('Đăng nhập'),
                      ),
                    ),
                    const SizedBox(height: FinMateSpacing.sm),
                    Text(
                      'Google Sign-In chưa được tích hợp thực tế.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class FinMateShell extends StatelessWidget {
  const FinMateShell({required this.shell, super.key});
  final StatefulNavigationShell shell;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: shell,
    bottomNavigationBar: FinMateBottomNavigation(
      selectedIndex: shell.currentIndex,
      onSelected: (index) =>
          shell.goBranch(index, initialLocation: index == shell.currentIndex),
    ),
  );
}

class FoundationHomeScreen extends StatelessWidget {
  const FoundationHomeScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: Colors.transparent,
      title: const Text('FinMate'),
      centerTitle: true,
    ),
    body: FinMateContentSurface(
      child: ListView(
        padding: const EdgeInsets.all(FinMateSpacing.xxl),
        children: [
          Container(
            padding: const EdgeInsets.all(FinMateSpacing.xl),
            decoration: BoxDecoration(
              color: FinMateColors.oceanBlue,
              borderRadius: BorderRadius.circular(FinMateRadii.card),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'FLUTTER FOUNDATION',
                  style: TextStyle(color: Colors.white),
                ),
                SizedBox(height: FinMateSpacing.sm),
                Text(
                  'Sẵn sàng cho dữ liệu thật',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: FinMateSpacing.lg),
          const _Item(
            Icons.route_rounded,
            'Điều hướng',
            'go_router với 5 nhánh bottom navigation',
          ),
          const _Item(
            Icons.security_rounded,
            'Phiên đăng nhập',
            'Bearer token trong secure storage',
          ),
          const _Item(
            Icons.cloud_outlined,
            'API client',
            'Dio, timeout và ánh xạ lỗi Laravel',
          ),
          const _Item(
            Icons.devices_rounded,
            'Responsive',
            'SafeArea, constraint và nội dung cuộn',
          ),
        ],
      ),
    ),
  );
}

class FoundationFeatureScreen extends StatelessWidget {
  const FoundationFeatureScreen({required this.title, super.key});
  final String title;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title),
      centerTitle: true,
      backgroundColor: Colors.transparent,
    ),
    body: FinMateContentSurface(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('$title sẽ được triển khai trong Phase 3.'),
        ),
      ),
    ),
  );
}

class FoundationProfileScreen extends ConsumerWidget {
  const FoundationProfileScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(
      title: const Text('Cá nhân'),
      centerTitle: true,
      backgroundColor: Colors.transparent,
    ),
    body: FinMateContentSurface(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          ListTile(
            leading: const Icon(Icons.link_rounded),
            title: const Text('API base URL'),
            subtitle: Text(AppConfig.apiBaseUrl),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout_rounded),
            title: const Text('Đăng xuất'),
            onTap: () => ref.read(authControllerProvider.notifier).logout(),
          ),
        ],
      ),
    ),
  );
}

class _Item extends StatelessWidget {
  const _Item(this.icon, this.title, this.subtitle);
  final IconData icon;
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      minTileHeight: 72,
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
    ),
  );
}
