import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/finmate_tokens.dart';
import '../../../../core/widgets/finmate_content_surface.dart';
import '../../../accounts/presentation/widgets/account_widgets.dart';

class FinancialPlanningScreen extends StatelessWidget {
  const FinancialPlanningScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: FinMateColors.babyBlue,
    body: Column(
      children: [
        const AccountsHeader(
          title: 'Financial Planning',
          showNotification: true,
        ),
        Expanded(
          child: FinMateContentSurface(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(23, 28, 23, 110),
              children: [
                Text(
                  'Plan with confidence',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Set spending limits and reserve funds for your goals. Financial reporting will be available in a later phase.',
                ),
                const SizedBox(height: 24),
                _Entry(
                  key: const Key('budgets-entry'),
                  icon: Icons.account_balance_wallet_outlined,
                  title: 'Budgets',
                  subtitle: 'Plan limits and track authoritative spending.',
                  onTap: () => context.push('/budgets'),
                ),
                const SizedBox(height: 14),
                _Entry(
                  key: const Key('saving-goals-entry'),
                  icon: Icons.savings_outlined,
                  title: 'Saving Goals',
                  subtitle: 'Reserve funds and plan towards your goals.',
                  onTap: () => context.push('/goals'),
                ),
                const SizedBox(height: 14),
                const _Entry(
                  icon: Icons.query_stats,
                  title: 'Analytics & Reports',
                  subtitle: 'Reporting is not implemented yet.',
                  disabled: true,
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _Entry extends StatelessWidget {
  const _Entry({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.disabled = false,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool disabled;
  @override
  Widget build(BuildContext context) => Opacity(
    opacity: disabled ? .55 : 1,
    child: Material(
      color: FinMateColors.lighterBlue,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: disabled ? null : onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    Text(subtitle),
                  ],
                ),
              ),
              if (!disabled) const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    ),
  );
}
