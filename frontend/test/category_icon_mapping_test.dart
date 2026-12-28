import 'package:finmate_app/features/categories/data/models/category.dart';
import 'package:finmate_app/features/categories/presentation/widgets/category_widgets.dart';
import 'package:finmate_app/features/transactions/data/models/transaction.dart';
import 'package:finmate_app/features/transactions/presentation/widgets/transaction_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Exact provisioned names from origin/feature DefaultCategoryService::TREE.
  const names = <String>[
    'Ăn uống',
    'Đi chợ',
    'Ăn ngoài',
    'Cà phê/đồ uống',
    'Mua sắm',
    'Quần áo',
    'Đồ gia dụng',
    'Mỹ phẩm',
    'Khác',
    'Nhà ở',
    'Tiền thuê nhà',
    'Điện',
    'Nước',
    'Phí dịch vụ',
    'Đi lại',
    'Taxi/Grab',
    'Xe buýt',
    'Tàu xe',
    'Phương tiện giao thông',
    'Xăng xe',
    'Sửa chữa/bảo dưỡng',
    'Gửi xe',
    'Đăng kiểm/bảo hiểm xe',
    'Giải trí',
    'Xem phim',
    'Du lịch',
    'Trò chơi',
    'Sở thích',
    'Liên lạc & máy tính',
    'Điện thoại',
    'Internet',
    'Phần mềm/dịch vụ số',
    'Thiết bị',
    'Sức khỏe',
    'Khám chữa bệnh',
    'Thuốc',
    'Chăm sóc sức khỏe',
    'Giáo dục',
    'Học phí',
    'Sách/tài liệu',
    'Khóa học',
    'Tài chính',
    'Phí ngân hàng',
    'Lãi vay',
    'Bảo hiểm',
    'Đầu tư (dòng tiền ra)',
    'Chi phí khác',
    'Thu nhập',
    'Lương',
    'Thưởng',
    'Làm thêm',
    'Kinh doanh',
    'Quà tặng',
    'Lãi tiết kiệm',
    'Lợi nhuận đầu tư',
    'Thu nhập khác',
  ];

  Category category(String name, {String? icon}) => Category(
    id: 1,
    name: name,
    type: CategoryType.expense,
    status: CategoryStatus.active,
    isAvailableForTransactions: true,
    icon: icon,
  );

  test(
    'all 56 provisioned category labels resolve without generic fallback',
    () {
      expect(names.length, 56);
      for (final name in names) {
        expect(
          CategoryIconResolver.materialFor(category(name)),
          isNot(Icons.sell_outlined),
          reason: name,
        );
      }
    },
  );

  test('accented and plain Vietnamese names resolve consistently', () {
    expect(
      CategoryIconResolver.materialFor(category('Cà phê/đồ uống')),
      Icons.local_cafe,
    );
    expect(
      CategoryIconResolver.materialFor(category('Ca phe/do uong')),
      Icons.local_cafe,
    );
    expect(
      CategoryIconResolver.materialFor(category('Sửa chữa/bảo dưỡng')),
      Icons.build,
    );
    expect(
      CategoryIconResolver.materialFor(category('Sua chua/bao duong')),
      Icons.build,
    );
  });

  test('legacy key uses SVG and custom category has stable fallback', () {
    expect(
      CategoryIconResolver.assetFor('food'),
      'assets/images/category_food.svg',
    );
    expect(
      CategoryIconResolver.materialFor(category('Personal custom')),
      Icons.sell_outlined,
    );
  });

  testWidgets('transaction card reuses the category icon tile', (tester) async {
    final food = category('Ăn uống');
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: TransactionCard(
      transaction: Transaction(id: 7, accountId: 1, categoryId: 1,
        type: TransactionType.expense, amount: '1000.00',
        date: DateTime.utc(2026, 12, 13), status: TransactionStatus.completed),
      accountLabel: 'Cash', categoryLabel: food.name,
      category: food, onTap: () {},
    ))));
    expect(find.byType(CategoryIconTile), findsOneWidget);
    expect(find.byIcon(Icons.restaurant), findsOneWidget);
  });
}
