<?php

namespace App\Services;

use App\Contracts\DefaultCategoryProvisioner;
use App\Models\Category;
use App\Models\User;

final class DefaultCategoryService implements DefaultCategoryProvisioner
{
    private const TREE = [
        'EXPENSE' => [
            'Ăn uống' => ['Đi chợ', 'Ăn ngoài', 'Cà phê/đồ uống'],
            'Mua sắm' => ['Quần áo', 'Đồ gia dụng', 'Mỹ phẩm', 'Khác'],
            'Nhà ở' => ['Tiền thuê nhà', 'Điện', 'Nước', 'Phí dịch vụ'],
            'Đi lại' => ['Taxi/Grab', 'Xe buýt', 'Tàu xe'],
            'Phương tiện giao thông' => ['Xăng xe', 'Sửa chữa/bảo dưỡng', 'Gửi xe', 'Đăng kiểm/bảo hiểm xe'],
            'Giải trí' => ['Xem phim', 'Du lịch', 'Trò chơi', 'Sở thích'],
            'Liên lạc & máy tính' => ['Điện thoại', 'Internet', 'Phần mềm/dịch vụ số', 'Thiết bị'],
            'Sức khỏe' => ['Khám chữa bệnh', 'Thuốc', 'Chăm sóc sức khỏe'],
            'Giáo dục' => ['Học phí', 'Sách/tài liệu', 'Khóa học'],
            'Tài chính' => ['Phí ngân hàng', 'Lãi vay', 'Bảo hiểm', 'Đầu tư (dòng tiền ra)'],
            'Khác' => ['Chi phí khác'],
        ],
        'INCOME' => [
            'Thu nhập' => ['Lương', 'Thưởng', 'Làm thêm', 'Kinh doanh', 'Quà tặng', 'Lãi tiết kiệm', 'Lợi nhuận đầu tư', 'Thu nhập khác'],
        ],
    ];

    public function provision(User $user): void
    {
        foreach (self::TREE as $type => $parents) {
            foreach ($parents as $parentName => $children) {
                $parent = Category::query()->firstOrCreate([
                    'user_id' => $user->getKey(),
                    'category_name' => $parentName,
                    'category_type' => $type,
                    'parent_category_id' => null,
                ], ['need_type' => null, 'status' => 'ACTIVE']);

                foreach ($children as $childName) {
                    Category::query()->firstOrCreate([
                        'user_id' => $user->getKey(),
                        'category_name' => $childName,
                        'category_type' => $type,
                        'parent_category_id' => $parent->getKey(),
                    ], ['need_type' => null, 'status' => 'ACTIVE']);
                }
            }
        }
    }
}
