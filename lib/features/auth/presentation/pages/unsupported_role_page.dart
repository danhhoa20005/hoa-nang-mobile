import 'package:flutter/material.dart';
import '../forms/unsupported_role_form.dart';

/// Trang thông báo khi đăng nhập bằng vai trò chưa hỗ trợ trên ứng dụng di động MVP.
class UnsupportedRolePage extends StatelessWidget {
  const UnsupportedRolePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thông báo phân quyền')),
      body: const SafeArea(child: UnsupportedRoleForm()),
    );
  }
}
