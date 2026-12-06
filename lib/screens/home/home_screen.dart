import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../models/user.dart';
import '../../models/court.dart';
import '../../models/booking.dart';
import '../../services/database_service.dart';
import '../../utils/app_theme.dart';
import '../../widgets/court_card.dart';
import '../booking/booking_screen.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  final User user;
  final VoidCallback? onBookingSuccess;

  const HomeScreen({super.key, required this.user, this.onBookingSuccess});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Court> _courts = [];
  bool _isLoading = true;
  String _filter = 'all'; // all, available, booked
  String _selectedDistrict = 'Tất cả'; // District filter
  String _sortBy = 'distance'; // distance, price_low, price_high, rating
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadCourts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCourts() async {
    setState(() => _isLoading = true);

    // Simulate loading delay for shimmer effect
    await Future.delayed(const Duration(milliseconds: 800));

    try {
      final courts = DatabaseService.getAllCourts();
      print('DEBUG: Loaded ${courts.length} courts');

      if (mounted) {
        setState(() {
          _courts = courts;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('ERROR loading courts: $e');
      if (mounted) {
        setState(() {
          _courts = [];
          _isLoading = false;
        });
      }
    }
  }

  List<String> get _availableDistricts {
    final districts = _courts.map((court) => court.district).toSet().toList();
    districts.sort();
    return ['Tất cả', ...districts];
  }

  List<Court> get _filteredCourts {
    var filtered = _courts;

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((court) {
        final query = _searchQuery.toLowerCase();
        return court.name.toLowerCase().contains(query) ||
            court.address.toLowerCase().contains(query) ||
            court.district.toLowerCase().contains(query);
      }).toList();
    }

    // Filter by district
    if (_selectedDistrict != 'Tất cả') {
      filtered = filtered
          .where((court) => court.district == _selectedDistrict)
          .toList();
    }

    // Filter by availability
    if (_filter != 'all') {
      filtered = filtered.where((court) {
        final today = DateTime.now();
        final bookings = DatabaseService.getCourtBookings(court.id, today);

        if (_filter == 'available') {
          return bookings.isEmpty || bookings.length < 12;
        } else {
          return bookings.isNotEmpty;
        }
      }).toList();
    }

    // Sort
    switch (_sortBy) {
      case 'price_low':
        filtered.sort((a, b) => a.pricePerHour.compareTo(b.pricePerHour));
        break;
      case 'price_high':
        filtered.sort((a, b) => b.pricePerHour.compareTo(a.pricePerHour));
        break;
      case 'rating':
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'distance':
      default:
        filtered.sort((a, b) => a.distance.compareTo(b.distance));
        break;
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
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
            onRefresh: _loadCourts,
            child: CustomScrollView(
              slivers: [
                // App Bar
                SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const SettingsScreen(),
                              ),
                            );
                          },
                          child: Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 2.5,
                              ),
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
                            child: Center(
                              child: Text(
                                widget.user.name[0].toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Xin chào! 👋',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: AppTheme.textGray),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.user.name,
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    Icons.emoji_events,
                                    size: 14,
                                    color: AppTheme.accentYellow,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _getLevelText(widget.user.level),
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: AppTheme.accentYellow,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Search Bar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppTheme.textGray.withValues(alpha: 0.2),
                              ),
                            ),
                            child: TextField(
                              controller: _searchController,
                              onChanged: (value) {
                                setState(() {
                                  _searchQuery = value;
                                });
                              },
                              decoration: InputDecoration(
                                hintText: 'Tìm kiếm sân...',
                                prefixIcon: Icon(
                                  Icons.search,
                                  color: AppTheme.textGray,
                                ),
                                suffixIcon: _searchQuery.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.clear, size: 20),
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() {
                                            _searchQuery = '';
                                          });
                                        },
                                        color: AppTheme.textGray,
                                      )
                                    : null,
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          decoration: BoxDecoration(
                            gradient:
                                (_selectedDistrict != 'Tất cả' ||
                                    _sortBy != 'distance')
                                ? AppTheme.primaryGradient
                                : null,
                            color:
                                (_selectedDistrict == 'Tất cả' &&
                                    _sortBy == 'distance')
                                ? Theme.of(context).cardColor
                                : null,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color:
                                  (_selectedDistrict != 'Tất cả' ||
                                      _sortBy != 'distance')
                                  ? Colors.transparent
                                  : AppTheme.textGray.withValues(alpha: 0.2),
                            ),
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.tune),
                            onPressed: _showFilterDialog,
                            color:
                                (_selectedDistrict != 'Tất cả' ||
                                    _sortBy != 'distance')
                                ? Colors.white
                                : AppTheme.textGray,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Stats Cards
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            icon: Icons.stadium,
                            value: '${_courts.length}',
                            label: 'Sân có sẵn',
                            color: AppTheme.primaryGreen,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            icon: Icons.location_city,
                            value: '${_availableDistricts.length - 1}',
                            label: 'Khu vực',
                            color: const Color(0xFF2196F3),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            icon: Icons.star,
                            value: '4.5★',
                            label: 'Đánh giá',
                            color: AppTheme.accentYellow,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Section Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Sân Badminton',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on,
                                    color: AppTheme.textGray,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _selectedDistrict == 'Tất cả'
                                        ? 'TP. Hồ Chí Minh'
                                        : _selectedDistrict,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(color: AppTheme.textGray),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: AppTheme.primaryGradient,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '${_filteredCourts.length}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Filter Chips
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    child: Row(
                      children: [
                        _buildFilterChip('Tất cả', 'all'),
                        const SizedBox(width: 8),
                        _buildFilterChip('Còn trống', 'available'),
                        const SizedBox(width: 8),
                        _buildFilterChip('Đã đặt', 'booked'),
                      ],
                    ),
                  ),
                ),

                // Court List
                _isLoading
                    ? SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => _buildShimmerCard(),
                          childCount: 3,
                        ),
                      )
                    : _courts.isEmpty
                    ? SliverFillRemaining(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: 80,
                                color: Colors.red.withOpacity(0.5),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Lỗi tải dữ liệu',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(color: Colors.red),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Vui lòng khởi động lại ứng dụng',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: AppTheme.textGray),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: _loadCourts,
                                child: const Text('Thử lại'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : _filteredCourts.isEmpty
                    ? SliverFillRemaining(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.sports_tennis,
                                size: 80,
                                color: AppTheme.textGray.withOpacity(0.5),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Không tìm thấy sân',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(color: AppTheme.textGray),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Thử thay đổi bộ lọc hoặc tìm kiếm',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: AppTheme.textGray),
                              ),
                            ],
                          ),
                        ),
                      )
                    : SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            final court = _filteredCourts[index];
                            return CourtCard(
                              court: court,
                              onTap: () => _navigateToBooking(court),
                            );
                          }, childCount: _filteredCourts.length),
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

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _filter == value;

    return InkWell(
      onTap: () => setState(() => _filter = value),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: isSelected ? AppTheme.primaryGradient : null,
          color: isSelected ? null : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? Colors.transparent
                : AppTheme.textGray.withOpacity(0.3),
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: isSelected ? Colors.white : AppTheme.textGray,
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Shimmer.fromColors(
        baseColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey[800]!
            : Colors.grey[300]!,
        highlightColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey[700]!
            : Colors.grey[100]!,
        child: Container(
          height: 200,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppTheme.textGray),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _getLevelText(String level) {
    switch (level) {
      case 'Beginner':
        return 'Mới bắt đầu';
      case 'Intermediate':
        return 'Trung bình';
      case 'Advanced':
        return 'Khá';
      case 'Professional':
        return 'Chuyên nghiệp';
      default:
        return level;
    }
  }

  void _navigateToBooking(Court court) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => BookingScreen(user: widget.user, court: court),
      ),
    );

    // Refresh data if booking was successful
    if (result == true && mounted) {
      _loadCourts();
      widget.onBookingSuccess?.call();
    }
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: AppTheme.textGray.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Title
            const Text(
              'Lọc và sắp xếp',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),

            // District Filter
            const Text(
              'Chọn quận/huyện',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _availableDistricts.map((district) {
                final isSelected = _selectedDistrict == district;
                return InkWell(
                  onTap: () {
                    setState(() {
                      _selectedDistrict = district;
                    });
                    Navigator.pop(context);
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      gradient: isSelected ? AppTheme.primaryGradient : null,
                      color: isSelected ? null : Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? Colors.transparent
                            : AppTheme.textGray.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      district,
                      style: TextStyle(
                        color: isSelected ? Colors.white : AppTheme.textGray,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Sort Options
            const Text(
              'Sắp xếp theo',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            _buildSortOption('Khoảng cách gần nhất', 'distance', Icons.near_me),
            _buildSortOption(
              'Giá thấp đến cao',
              'price_low',
              Icons.arrow_upward,
            ),
            _buildSortOption(
              'Giá cao đến thấp',
              'price_high',
              Icons.arrow_downward,
            ),
            _buildSortOption('Đánh giá cao nhất', 'rating', Icons.star),
            const SizedBox(height: 16),

            // Reset Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  setState(() {
                    _selectedDistrict = 'Tất cả';
                    _sortBy = 'distance';
                  });
                  Navigator.pop(context);
                },
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: BorderSide(
                    color: AppTheme.textGray.withValues(alpha: 0.3),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text('Đặt lại bộ lọc'),
              ),
            ),
            SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
          ],
        ),
      ),
    );
  }

  Widget _buildSortOption(String label, String value, IconData icon) {
    final isSelected = _sortBy == value;
    return InkWell(
      onTap: () {
        setState(() {
          _sortBy = value;
        });
        Navigator.pop(context);
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          gradient: isSelected ? AppTheme.primaryGradient : null,
          color: isSelected ? null : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? Colors.transparent
                : AppTheme.textGray.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : AppTheme.textGray,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : null,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: Colors.white, size: 20),
          ],
        ),
      ),
    );
  }
}
