import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/booking.dart';
import '../models/court.dart';
import '../utils/app_theme.dart';

class TimelineBookingCard extends StatelessWidget {
  final Booking booking;
  final Court? court;
  final bool isFirst;
  final bool isLast;
  final VoidCallback onCancel;
  final VoidCallback onEdit;

  const TimelineBookingCard({
    super.key,
    required this.booking,
    required this.court,
    this.isFirst = false,
    this.isLast = false,
    required this.onCancel,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final isPast = booking.isPast;
    final isCancelled = booking.status == BookingStatus.cancelled;
    final isToday = booking.isToday;

    Color statusColor;
    if (isCancelled) {
      statusColor = AppTheme.errorRed;
    } else if (isPast) {
      statusColor = AppTheme.textGray;
    } else if (isToday) {
      statusColor = AppTheme.accentYellow;
    } else {
      statusColor = AppTheme.primaryGreen;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline
          Column(
            children: [
              // Top Line
              if (!isFirst)
                Container(
                  width: 2,
                  height: 20,
                  color: AppTheme.textGray.withOpacity(0.3),
                ),

              // Node
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: statusColor.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  isCancelled
                      ? Icons.close
                      : (isPast ? Icons.check : Icons.schedule),
                  size: 14,
                  color: Colors.white,
                ),
              ),

              // Bottom Line
              if (!isLast)
                Container(
                  width: 2,
                  height: 140,
                  color: AppTheme.textGray.withOpacity(0.3),
                ),
            ],
          ),

          const SizedBox(width: 16),

          // Card
          Expanded(
            child: GestureDetector(
              onLongPress: !isPast && !isCancelled ? _showOptions : null,
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: _getCardGradient(court, isCancelled, isPast),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: statusColor.withValues(alpha: 0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Date & Status
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: 16,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              DateFormat(
                                'EEEE, dd/MM/yyyy',
                                'vi_VN',
                              ).format(booking.date),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        if (isToday)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'HÔM NAY',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Court Name
                    if (court != null) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  court!.name,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.location_on,
                                      size: 14,
                                      color: Colors.white.withValues(
                                        alpha: 0.8,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        court!.location,
                                        style: TextStyle(
                                          color: Colors.white.withValues(
                                            alpha: 0.8,
                                          ),
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // Price display
                          if (!isCancelled)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${court!.formattedPrice}đ',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  '${(court!.pricePerHour * booking.durationInHours / 1000).toStringAsFixed(0)}k total',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.7),
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 14),

                    // Time & Duration Row
                    Row(
                      children: [
                        // Time Box
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.access_time,
                                  size: 18,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${booking.startTime} - ${booking.endTime}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      '${booking.durationInHours.toStringAsFixed(0)} giờ',
                                      style: TextStyle(
                                        color: Colors.white.withValues(
                                          alpha: 0.8,
                                        ),
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Status indicator
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            isCancelled
                                ? Icons.cancel
                                : (isPast
                                      ? Icons.check_circle
                                      : Icons.schedule),
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ],
                    ),

                    // Status label
                    if (isCancelled || isPast) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(
                            isCancelled ? Icons.cancel : Icons.check,
                            size: 14,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isCancelled ? 'Đã hủy' : 'Đã hoàn thành',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  LinearGradient _getCardGradient(Court? court, bool isCancelled, bool isPast) {
    if (isCancelled) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF64748B), Color(0xFF475569)],
      );
    }

    if (isPast) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF94A3B8), Color(0xFF64748B)],
      );
    }

    if (court?.isVip == true) {
      return AppTheme.vipGradient;
    }

    return AppTheme.primaryGradient;
  }

  void _showOptions() {
    // This will be handled by the parent widget via onLongPress
    // which shows a bottom sheet with edit/cancel options
  }
}
