import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../models/voucher.dart';
import '../../services/database_service.dart';
import '../../utils/app_theme.dart';

class VoucherScreen extends StatefulWidget {
  const VoucherScreen({super.key});

  @override
  State<VoucherScreen> createState() => _VoucherScreenState();
}

class _VoucherScreenState extends State<VoucherScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _codeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  List<Voucher> get _availableVouchers =>
      DatabaseService.getValidVouchers().where((v) => v.isValid).toList();

  List<Voucher> get _expiredVouchers => DatabaseService.getAllVouchers()
      .where((v) => !v.isValid || DateTime.now().isAfter(v.validUntil))
      .toList();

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
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ưu đãi',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Sử dụng mã giảm giá để tiết kiệm chi phí đặt sân',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textGray,
                      ),
                    ),
                  ],
                ),
              ),

              // Enter Code Section
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.accentYellow.withValues(alpha: 0.1),
                      AppTheme.accentYellow.withValues(alpha: 0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.accentYellow.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _codeController,
                        textCapitalization: TextCapitalization.characters,
                        decoration: InputDecoration(
                          hintText: 'Nhập mã giảm giá',
                          border: InputBorder.none,
                          hintStyle: TextStyle(color: AppTheme.textGray),
                        ),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: _validateCode,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentYellow,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Áp dụng',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Tabs
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: AppTheme.textGray,
                  dividerColor: Colors.transparent,
                  tabs: [
                    Tab(text: 'Khả dụng (${_availableVouchers.length})'),
                    Tab(text: 'Hết hạn (${_expiredVouchers.length})'),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Vouchers List
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildVoucherList(_availableVouchers, isAvailable: true),
                    _buildVoucherList(_expiredVouchers, isAvailable: false),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVoucherList(
    List<Voucher> vouchers, {
    required bool isAvailable,
  }) {
    if (vouchers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.local_offer_outlined,
              size: 80,
              color: AppTheme.textGray.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              isAvailable
                  ? 'Chưa có voucher khả dụng'
                  : 'Chưa có voucher hết hạn',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(color: AppTheme.textGray),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: vouchers.length,
      itemBuilder: (context, index) {
        final voucher = vouchers[index];
        return _buildVoucherCard(voucher, isAvailable: isAvailable);
      },
    );
  }

  Widget _buildVoucherCard(Voucher voucher, {required bool isAvailable}) {
    final daysLeft = voucher.validUntil.difference(DateTime.now()).inDays;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: isAvailable
            ? LinearGradient(
                colors: [
                  AppTheme.accentYellow.withValues(alpha: 0.15),
                  AppTheme.accentYellow.withValues(alpha: 0.05),
                ],
              )
            : null,
        color: isAvailable ? null : AppTheme.textGray.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isAvailable
              ? AppTheme.accentYellow.withValues(alpha: 0.3)
              : AppTheme.textGray.withValues(alpha: 0.2),
          width: 2,
        ),
      ),
      child: Stack(
        children: [
          // Voucher Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Icon
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    gradient: isAvailable
                        ? LinearGradient(
                            colors: [
                              AppTheme.accentYellow,
                              AppTheme.accentYellow.withValues(alpha: 0.7),
                            ],
                          )
                        : null,
                    color: isAvailable
                        ? null
                        : AppTheme.textGray.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.local_offer, color: Colors.white, size: 32),
                ),

                const SizedBox(width: 16),

                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Code and Discount
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              voucher.code,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: isAvailable ? null : AppTheme.textGray,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isAvailable
                                  ? AppTheme.accentYellow
                                  : AppTheme.textGray,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              voucher.discountText,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 6),

                      // Title
                      Text(
                        voucher.title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: isAvailable ? null : AppTheme.textGray,
                        ),
                      ),

                      const SizedBox(height: 4),

                      // Min Purchase
                      Text(
                        voucher.minPurchaseText,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.textGray,
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Validity
                      Row(
                        children: [
                          Icon(
                            isAvailable ? Icons.access_time : Icons.event_busy,
                            size: 14,
                            color: isAvailable
                                ? (daysLeft < 7
                                      ? AppTheme.errorRed
                                      : AppTheme.primaryGreen)
                                : AppTheme.textGray,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isAvailable
                                ? (daysLeft < 7
                                      ? 'Còn $daysLeft ngày'
                                      : 'HSD: ${DateFormat('dd/MM/yyyy').format(voucher.validUntil)}')
                                : 'Đã hết hạn',
                            style: TextStyle(
                              fontSize: 12,
                              color: isAvailable
                                  ? (daysLeft < 7
                                        ? AppTheme.errorRed
                                        : AppTheme.textGray)
                                  : AppTheme.textGray,
                              fontWeight: daysLeft < 7 ? FontWeight.w600 : null,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${voucher.usedCount}/${voucher.usageLimit} đã dùng',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppTheme.textGray,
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

          // Copy Button
          if (isAvailable)
            Positioned(
              top: 8,
              right: 8,
              child: InkWell(
                onTap: () => _copyCode(voucher.code),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.copy,
                    size: 16,
                    color: AppTheme.accentYellow,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _validateCode() {
    final code = _codeController.text.trim().toUpperCase();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập mã giảm giá')),
      );
      return;
    }

    final voucher = DatabaseService.getVoucherByCode(code);
    if (voucher == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mã giảm giá không hợp lệ'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
      return;
    }

    if (!voucher.isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mã giảm giá đã hết hạn hoặc đã hết lượt sử dụng'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Mã "${voucher.code}" hợp lệ - ${voucher.discountText}'),
        backgroundColor: AppTheme.successGreen,
      ),
    );
    _codeController.clear();
    setState(() {});
  }

  void _copyCode(String code) {
    Clipboard.setData(ClipboardData(text: code));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã sao chép: $code'),
        duration: const Duration(seconds: 1),
        backgroundColor: AppTheme.successGreen,
      ),
    );
  }
}
