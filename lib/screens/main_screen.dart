import 'package:flutter/material.dart';
import '../models/user.dart';
import '../utils/app_theme.dart';
import 'home/home_screen.dart';
import 'schedule/schedule_screen.dart';
import 'statistics/statistics_screen.dart';
import 'settings/settings_screen.dart';
import 'voucher/voucher_screen.dart';

class MainScreen extends StatefulWidget {
  final User user;

  const MainScreen({super.key, required this.user});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  int _scheduleKey = 0;
  int _statsKey = 0;

  void _onBookingSuccess() {
    setState(() {
      _scheduleKey++;
      _statsKey++;
    });
  }

  void _navigateToHome() {
    setState(() {
      _currentIndex = 0;
    });
  }

  List<Widget> get _screens => [
    HomeScreen(user: widget.user, onBookingSuccess: _onBookingSuccess),
    ScheduleScreen(
      key: ValueKey(_scheduleKey),
      user: widget.user,
      onNavigateToHome: _navigateToHome,
    ),
    StatisticsScreen(
      key: ValueKey(_statsKey),
      user: widget.user,
      onNavigateToHome: _navigateToHome,
    ),
    const VoucherScreen(),
    const SettingsScreen(),
  ];

  Widget _buildNavIcon(IconData icon, int index, {bool active = false}) {
    final isSelected = _currentIndex == index;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isSelected && active
            ? const Color(0xFFE53935)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2E),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
            type: BottomNavigationBarType.fixed,
            backgroundColor: const Color(0xFF1E1E2E),
            selectedItemColor: const Color(0xFFE53935),
            unselectedItemColor: Colors.white.withOpacity(0.5),
            selectedFontSize: 12,
            unselectedFontSize: 11,
            elevation: 0,
            items: [
              BottomNavigationBarItem(
                icon: _buildNavIcon(Icons.home_outlined, 0),
                activeIcon: _buildNavIcon(Icons.home, 0, active: true),
                label: 'Trang chủ',
              ),
              BottomNavigationBarItem(
                icon: _buildNavIcon(Icons.calendar_today_outlined, 1),
                activeIcon: _buildNavIcon(
                  Icons.calendar_today,
                  1,
                  active: true,
                ),
                label: 'Lịch',
              ),
              BottomNavigationBarItem(
                icon: _buildNavIcon(Icons.bar_chart_outlined, 2),
                activeIcon: _buildNavIcon(Icons.bar_chart, 2, active: true),
                label: 'Thống kê',
              ),
              BottomNavigationBarItem(
                icon: _buildNavIcon(Icons.local_offer_outlined, 3),
                activeIcon: _buildNavIcon(Icons.local_offer, 3, active: true),
                label: 'Ưu đãi',
              ),
              BottomNavigationBarItem(
                icon: _buildNavIcon(Icons.person_outline, 4),
                activeIcon: _buildNavIcon(Icons.person, 4, active: true),
                label: 'Cài đặt',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
