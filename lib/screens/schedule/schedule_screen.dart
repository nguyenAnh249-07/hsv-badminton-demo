import 'package:flutter/material.dart';
import '../../models/user.dart';
import '../../models/booking.dart';
import '../../services/database_service.dart';
import '../../utils/app_theme.dart';
import '../../widgets/timeline_booking_card.dart';

class ScheduleScreen extends StatefulWidget {
  final User user;
  final VoidCallback? onNavigateToHome;

  const ScheduleScreen({super.key, required this.user, this.onNavigateToHome});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  List<Booking> _bookings = [];
  String _filter = 'upcoming'; // upcoming, past, all

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  @override
  void didUpdateWidget(ScheduleScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reload bookings when widget updates
    _loadBookings();
  }

  void _loadBookings() {
    final bookings = DatabaseService.getUserBookings(widget.user.id);
    setState(() {
      _bookings = bookings;
    });
  }

  List<Booking> get _filteredBookings {
    switch (_filter) {
      case 'upcoming':
        return _bookings.where((booking) {
          return !booking.isPast && booking.status != BookingStatus.cancelled;
        }).toList();
      case 'past':
        return _bookings.where((booking) {
          return booking.isPast || booking.status == BookingStatus.cancelled;
        }).toList();
      default:
        return _bookings;
    }
  }

  Future<void> _refreshBookings() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _loadBookings();
  }

  @override
  Widget build(BuildContext context) {
    final upcomingCount = _bookings
        .where((b) => !b.isPast && b.status != BookingStatus.cancelled)
        .length;
    final pastCount = _bookings
        .where((b) => b.isPast || b.status == BookingStatus.cancelled)
        .length;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: Theme.of(context).brightness == Brightness.dark
              ? AppTheme.darkGradient
              : const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.white, Color(0xFFF8FAFC)],
                ),
        ),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: _refreshBookings,
            color: AppTheme.primaryGreen,
            child: CustomScrollView(
              slivers: [
                // Enhanced Header
                SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title with Icon
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                gradient: AppTheme.primaryGradient,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.primaryGreen.withValues(
                                      alpha: 0.3,
                                    ),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.calendar_month_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Lịch đặt sân',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Quản lý lịch trình của bạn',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(color: AppTheme.textGray),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Quick Stats Cards
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                context,
                                'Sắp tới',
                                upcomingCount.toString(),
                                Icons.event_available,
                                [
                                  AppTheme.primaryGreen,
                                  AppTheme.primaryGreen.withValues(alpha: 0.7),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildStatCard(
                                context,
                                'Đã qua',
                                pastCount.toString(),
                                Icons.history,
                                [
                                  AppTheme.textGray.withValues(alpha: 0.8),
                                  AppTheme.textGray.withValues(alpha: 0.6),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildStatCard(
                                context,
                                'Tổng cộng',
                                _bookings.length.toString(),
                                Icons.calendar_today,
                                [
                                  AppTheme.accentYellow,
                                  AppTheme.accentYellow.withValues(alpha: 0.7),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Filter Tabs with new design
                SliverToBoxAdapter(
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        _buildFilterTab('Sắp tới', 'upcoming', upcomingCount),
                        const SizedBox(width: 4),
                        _buildFilterTab('Đã qua', 'past', pastCount),
                        const SizedBox(width: 4),
                        _buildFilterTab('Tất cả', 'all', _bookings.length),
                      ],
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 8)),

                // Bookings Timeline
                _filteredBookings.isEmpty
                    ? SliverFillRemaining(
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(40),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(32),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        AppTheme.primaryGreen.withValues(
                                          alpha: 0.1,
                                        ),
                                        AppTheme.primaryGreen.withValues(
                                          alpha: 0.05,
                                        ),
                                      ],
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    _filter == 'upcoming'
                                        ? Icons.event_note
                                        : (_filter == 'past'
                                              ? Icons.history
                                              : Icons.calendar_today),
                                    size: 80,
                                    color: AppTheme.primaryGreen.withValues(
                                      alpha: 0.5,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Text(
                                  _filter == 'upcoming'
                                      ? 'Chưa có lịch sắp tới'
                                      : (_filter == 'past'
                                            ? 'Chưa có lịch sử'
                                            : 'Chưa có lịch đặt sân'),
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.textGray,
                                      ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  _filter == 'upcoming'
                                      ? 'Hãy đặt sân ngay để bắt đầu chơi!'
                                      : (_filter == 'past'
                                            ? 'Bạn chưa có lịch sử đặt sân nào'
                                            : 'Khám phá các sân và đặt lịch ngay'),
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: AppTheme.textGray),
                                  textAlign: TextAlign.center,
                                ),
                                if (_filter == 'upcoming') ...[
                                  const SizedBox(height: 24),
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      // Navigate to home tab
                                      widget.onNavigateToHome?.call();
                                    },
                                    icon: const Icon(Icons.add_circle_outline),
                                    label: const Text('Đặt sân ngay'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppTheme.primaryGreen,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 32,
                                        vertical: 16,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      elevation: 0,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      )
                    : SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            final booking = _filteredBookings[index];
                            final court = DatabaseService.getCourtById(
                              booking.courtId,
                            );

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: TimelineBookingCard(
                                booking: booking,
                                court: court,
                                isFirst: index == 0,
                                isLast: index == _filteredBookings.length - 1,
                                onCancel: () => _cancelBooking(booking),
                                onEdit: () => _editBooking(booking),
                              ),
                            );
                          }, childCount: _filteredBookings.length),
                        ),
                      ),

                // Bottom Spacing
                const SliverToBoxAdapter(child: SizedBox(height: 20)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    List<Color> gradientColors,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: gradientColors[0].withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.white.withValues(alpha: 0.9),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTab(String label, String value, int count) {
    final isSelected = _filter == value;

    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _filter = value),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            gradient: isSelected ? AppTheme.primaryGradient : null,
            color: isSelected ? null : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppTheme.primaryGreen.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: isSelected ? Colors.white : AppTheme.textGray,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withValues(alpha: 0.2)
                      : AppTheme.textGray.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  count.toString(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : AppTheme.textGray,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _cancelBooking(Booking booking) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hủy đặt sân'),
        content: const Text('Bạn có chắc chắn muốn hủy lịch đặt sân này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Không'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorRed),
            child: const Text('Hủy đặt sân'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      booking.status = BookingStatus.cancelled;
      await booking.save();

      setState(() {
        _loadBookings();
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã hủy đặt sân'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
      }
    }
  }

  void _editBooking(Booking booking) {
    // TODO: Implement edit booking functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Chức năng chỉnh sửa đang được phát triển')),
    );
  }
}
