import 'account.dart';

class AccountPagination {
  const AccountPagination({
    required this.currentPage,
    required this.perPage,
    required this.total,
    required this.lastPage,
  });

  factory AccountPagination.fromJson(Map<String, dynamic> json) =>
      AccountPagination(
        currentPage: _asInt(json['current_page'], 'current_page'),
        perPage: _asInt(json['per_page'], 'per_page'),
        total: _asInt(json['total'], 'total'),
        lastPage: _asInt(json['last_page'], 'last_page'),
      );

  final int currentPage;
  final int perPage;
  final int total;
  final int lastPage;
  bool get hasMore => currentPage < lastPage;
}

class AccountPage {
  const AccountPage({required this.accounts, required this.pagination});

  factory AccountPage.fromJson(Map<String, dynamic> json) {
    final rawAccounts = json['accounts'];
    final rawPagination = json['pagination'];
    if (rawAccounts is! List || rawPagination is! Map) {
      throw const FormatException('Invalid accounts page');
    }
    return AccountPage(
      accounts: rawAccounts
          .map(
            (value) =>
                Account.fromJson(Map<String, dynamic>.from(value as Map)),
          )
          .toList(growable: false),
      pagination: AccountPagination.fromJson(
        Map<String, dynamic>.from(rawPagination),
      ),
    );
  }

  final List<Account> accounts;
  final AccountPagination pagination;
}

int _asInt(Object? value, String key) {
  if (value is int) return value;
  final parsed = int.tryParse(value?.toString() ?? '');
  if (parsed == null) throw FormatException('Invalid $key');
  return parsed;
}
