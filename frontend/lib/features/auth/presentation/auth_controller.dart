import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/app_session.dart';
import '../../../core/network/api_exception.dart';
import '../data/auth_repository.dart';
import '../../accounts/presentation/providers/accounts_controller.dart';
import '../../budgets/presentation/providers/budgets_controller.dart';
import '../../home/presentation/providers/home_controller.dart';
import '../../profile/presentation/providers/profile_controller.dart';
import '../../recurring/presentation/providers/recurring_controller.dart';
import '../../reports/presentation/providers/analytics_controller.dart';
import '../../saving_goals/presentation/providers/saving_goals_controller.dart';
import '../../transactions/presentation/providers/transactions_controller.dart';

class AuthFormState {
  const AuthFormState({
    this.isLoading = false,
    this.message,
    this.fieldErrors = const {},
  });
  final bool isLoading;
  final String? message;
  final Map<String, List<String>> fieldErrors;
}

final authControllerProvider = NotifierProvider<AuthController, AuthFormState>(
  AuthController.new,
);

class AuthController extends Notifier<AuthFormState> {
  @override
  AuthFormState build() => const AuthFormState();

  Future<bool> login(String email, String password) async {
    return _run(
      () => ref
          .read(authRepositoryProvider)
          .login(email: email, password: password),
    );
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) {
    return _run(
      () => ref
          .read(authRepositoryProvider)
          .register(
            fullName: fullName,
            email: email,
            password: password,
            passwordConfirmation: passwordConfirmation,
          ),
    );
  }

  Future<void> logout() async {
    state = const AuthFormState(isLoading: true);
    try {
      await ref.read(authRepositoryProvider).logout();
    } finally {
      ref.invalidate(currentUserProvider);
      ref.invalidate(homeControllerProvider);
      ref.invalidate(accountsControllerProvider);
      ref.invalidate(transactionsControllerProvider);
      ref.invalidate(transactionLookupsProvider);
      ref.invalidate(budgetsControllerProvider);
      ref.invalidate(savingGoalsControllerProvider);
      ref.invalidate(goalReservationsProvider);
      ref.invalidate(analyticsControllerProvider);
      ref.invalidate(recurringSchedulesProvider);
      ref.invalidate(recurringOccurrencesProvider);
      ref.invalidate(recurringForecastProvider);
      ref.invalidate(recurringReportProvider);
      await ref.read(appSessionProvider).clear();
      state = const AuthFormState();
    }
  }

  Future<bool> _run(Future<String> Function() request) async {
    state = const AuthFormState(isLoading: true);
    try {
      final token = await request();
      await ref.read(appSessionProvider).establish(token);
      state = const AuthFormState();
      return true;
    } on ValidationApiException catch (error) {
      state = AuthFormState(message: error.message, fieldErrors: error.errors);
    } on ApiException catch (error) {
      state = AuthFormState(message: error.message);
    } on FormatException catch (error) {
      state = AuthFormState(message: error.message);
    } catch (_) {
      state = const AuthFormState(
        message: 'Không thể hoàn tất đăng nhập. Vui lòng thử lại.',
      );
    }
    return false;
  }
}
