import 'package:flutter/material.dart';
import '../forms/profile_form.dart';

/// Trang Tài khoản cá nhân (`Page` — bọc [ProfileForm]).
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, this.showAppBar = true});

  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: showAppBar ? AppBar(title: const Text('Tài khoản')) : null,
      body: const SafeArea(child: ProfileForm()),
    );
  }
}
