import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt demo')),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          SwitchListTile(
            title: const Text('Giao diện tối'),
            value: theme.isDarkMode,
            onChanged: theme.toggleTheme,
          ),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('HSV Badminton Demo'),
            subtitle: Text(
              'Sân, giá và lịch đặt đều là dữ liệu mẫu. '
              'Không có đăng nhập, thanh toán hay đặt sân thật.',
            ),
          ),
        ],
      ),
    );
  }
}
