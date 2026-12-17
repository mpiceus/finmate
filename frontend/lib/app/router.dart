import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/auth/app_session.dart';
import '../features/foundation/presentation/foundation_screens.dart';
import '../features/auth/presentation/auth_screens.dart';
import '../features/accounts/presentation/screens/account_detail_screen.dart';
import '../features/accounts/presentation/screens/account_form_screen.dart';
import '../features/accounts/presentation/screens/accounts_screen.dart';
import '../features/categories/presentation/screens/categories_screen.dart';
import '../features/categories/presentation/screens/category_detail_screen.dart';
import '../features/categories/presentation/screens/category_form_screen.dart';
import '../features/categories/data/models/category.dart';
import '../features/transactions/presentation/screens/transaction_detail_screen.dart';
import '../features/transactions/presentation/screens/transaction_form_screen.dart';
import '../features/transactions/presentation/screens/transactions_screen.dart';
import '../features/reports/presentation/screens/analytics_screen.dart';
import '../features/budgets/presentation/screens/budgets_screen.dart';
import '../features/budgets/presentation/screens/budget_detail_screen.dart';
import '../features/budgets/presentation/screens/budget_form_screen.dart';
import '../features/saving_goals/presentation/screens/saving_goals_screen.dart';
import '../features/saving_goals/presentation/screens/saving_goal_detail_screen.dart';
import '../features/saving_goals/presentation/screens/saving_goal_form_screen.dart';
import '../features/saving_goals/presentation/screens/goal_contribution_screen.dart';
import '../features/saving_goals/presentation/screens/goal_completion_screen.dart';
import '../features/recurring/presentation/screens/recurring_screens.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/profile/presentation/screens/profile_screens.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final session = ref.watch(appSessionProvider);
  return GoRouter(
    initialLocation: '/splash',
    overridePlatformDefaultLocation: true,
    refreshListenable: session,
    redirect: (_, state) {
      final publicPaths = {'/splash', '/welcome', '/login', '/register'};
      final isPublic = publicPaths.contains(state.matchedLocation);
      if (!session.isAuthenticated && !isPublic) return '/welcome';
      if (session.isAuthenticated &&
          isPublic &&
          state.matchedLocation != '/splash') {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, _) => const RegistrationScreen()),
      GoRoute(
        path: '/accounts',
        builder: (_, _) => const AccountsScreen(),
        routes: [
          GoRoute(path: 'new', builder: (_, _) => const AccountFormScreen()),
          GoRoute(
            path: ':id',
            builder: (_, state) => AccountDetailScreen(
              accountId: int.parse(state.pathParameters['id']!),
            ),
            routes: [
              GoRoute(
                path: 'edit',
                builder: (_, state) => EditAccountScreen(
                  accountId: int.parse(state.pathParameters['id']!),
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/profile/edit',
        builder: (_, _) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/profile/about',
        builder: (_, _) => const AboutFinMateScreen(),
      ),
      GoRoute(
        path: '/profile/password',
        builder: (_, _) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: '/categories/new',
        builder: (_, state) {
          final type = switch (state.uri.queryParameters['type']) {
            'INCOME' => CategoryType.income,
            _ => CategoryType.expense,
          };
          return CategoryFormScreen(
            initialType: type,
            initialParentId: int.tryParse(
              state.uri.queryParameters['parentId'] ?? '',
            ),
          );
        },
      ),
      GoRoute(
        path: '/categories/:id',
        builder: (_, state) => CategoryDetailScreen(
          categoryId: int.parse(state.pathParameters['id']!),
        ),
        routes: [
          GoRoute(
            path: 'edit',
            builder: (_, state) => EditCategoryScreen(
              categoryId: int.parse(state.pathParameters['id']!),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/transactions/new',
        builder: (_, _) => const TransactionFormScreen(),
      ),
      GoRoute(
        path: '/transactions/:id',
        builder: (_, state) => TransactionDetailScreen(
          transactionId: int.parse(state.pathParameters['id']!),
        ),
        routes: [
          GoRoute(
            path: 'edit',
            builder: (_, state) => EditTransactionScreen(
              transactionId: int.parse(state.pathParameters['id']!),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/recurring/schedules',
        builder: (_, _) => const RecurringScheduleListScreen(),
      ),
      GoRoute(
        path: '/recurring/schedules/new',
        builder: (_, _) => const RecurringScheduleFormScreen(),
      ),
      GoRoute(
        path: '/recurring/schedules/:id',
        builder: (_, state) => RecurringScheduleDetailScreen(
          scheduleId: int.parse(state.pathParameters['id']!),
        ),
        routes: [
          GoRoute(
            path: 'edit',
            builder: (_, state) => RecurringScheduleFormScreen(
              scheduleId: int.parse(state.pathParameters['id']!),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/recurring/occurrences',
        builder: (_, _) => const RecurringOccurrenceListScreen(),
      ),
      GoRoute(
        path: '/recurring/occurrences/:id',
        builder: (_, state) => RecurringOccurrenceDetailScreen(
          occurrenceId: int.parse(state.pathParameters['id']!),
        ),
        routes: [
          GoRoute(
            path: 'confirm',
            builder: (_, state) => RecurringConfirmationScreen(
              occurrenceId: int.parse(state.pathParameters['id']!),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/recurring/forecast',
        builder: (_, _) => const RecurringForecastScreen(),
      ),
      GoRoute(path: '/budgets', builder: (_, _) => const BudgetsScreen()),
      GoRoute(
        path: '/budgets/new',
        builder: (_, _) => const BudgetFormScreen(),
      ),
      GoRoute(
        path: '/budgets/:id',
        builder: (_, state) => BudgetDetailScreen(
          budgetId: int.parse(state.pathParameters['id']!),
        ),
        routes: [
          GoRoute(
            path: 'edit',
            builder: (_, state) => EditBudgetScreen(
              budgetId: int.parse(state.pathParameters['id']!),
            ),
          ),
        ],
      ),
      GoRoute(path: '/goals', builder: (_, _) => const SavingGoalsScreen()),
      GoRoute(
        path: '/goals/new',
        builder: (_, _) => const SavingGoalFormScreen(),
      ),
      GoRoute(
        path: '/goals/:id',
        builder: (_, state) => SavingGoalDetailScreen(
          goalId: int.parse(state.pathParameters['id']!),
        ),
        routes: [
          GoRoute(
            path: 'edit',
            builder: (_, state) => EditSavingGoalScreen(
              goalId: int.parse(state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: 'contribute',
            builder: (_, state) => GoalContributionScreen(
              goalId: int.parse(state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: 'complete',
            builder: (_, state) => GoalCompletionScreen(
              goalId: int.parse(state.pathParameters['id']!),
            ),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => FinMateShell(shell: shell),
        branches: [
          _branch('/home', const HomeScreen()),
          _branch('/analytics', const AnalyticsScreen()),
          _branch('/transactions', const TransactionsScreen()),
          _branch('/categories', const CategoriesScreen()),
          _branch('/profile', const ProfileScreen()),
        ],
      ),
    ],
  );
});

StatefulShellBranch _branch(String path, Widget child) => StatefulShellBranch(
  routes: [GoRoute(path: path, builder: (_, _) => child)],
);
