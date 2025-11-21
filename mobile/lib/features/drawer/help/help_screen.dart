import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  final List<Map<String, String>> faqs = [
    {
      'question': 'Làm cách nào để thêm một chuyến đi câu mới?',
      'answer':
          'Để thêm một chuyến đi câu mới, hãy vào mục "Quản lý chuyến đi" từ menu chính và nhấn vào nút "Thêm chuyến đi". Điền các thông tin chi tiết cần thiết và lưu lại.',
    },
    {
      'question': 'Làm cách nào để xem nhật ký câu cá của tôi?',
      'answer':
          'Bạn có thể truy cập nhật ký câu cá của mình bằng cách nhấn vào thẻ "Nhật ký câu cá" trên trang chủ. Thao tác này sẽ hiển thị cho bạn danh sách tất cả các mục nhập trước đây của bạn.',
    },
    {
      'question': 'Làm cách nào để cập nhật thông tin tàu của tôi?',
      'answer':
          'Điều hướng đến phần "Quản lý tàu". Tại đây bạn có thể xem và chỉnh sửa thông tin chi tiết về tàu của mình, bao gồm số đăng ký, tên và thiết bị.',
    },
    {
      'question': 'Tôi có thể xem dự báo thời tiết ở đâu?',
      'answer':
          'Phần "Bản đồ & Thời tiết" cung cấp bản đồ với điều kiện thời tiết hiện tại và dự báo cho các địa điểm câu cá của bạn.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Trợ giúp & Hỗ trợ')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Text(
            'Các câu hỏi thường gặp',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          SizedBox(height: 16),
          ...faqs.map((faq) {
            return Card(
              margin: const EdgeInsets.only(bottom: 16.0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ExpansionTile(
                title: Text(faq['question']!),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(faq['answer']!),
                  ),
                ],
              ),
            );
          }).toList(),
          Divider(height: 32),
          Text('Liên hệ chúng tôi', style: Theme.of(context).textTheme.headlineSmall),
          SizedBox(height: 16),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.email_outlined),
                    title: Text('support@quanlytauca.com'),
                    onTap: () {
                      // TODO: Implement email launcher
                    },
                  ),
                  ListTile(
                    leading: Icon(Icons.phone_outlined),
                    title: Text('+84 123 456 789'),
                    onTap: () {
                      // TODO: Implement phone launcher
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
