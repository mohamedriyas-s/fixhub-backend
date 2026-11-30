import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/config/theme/app_colors.dart';
import '../../../../core/config/theme/app_radius.dart';
import '../../../../core/config/theme/app_spacing.dart';
import '../../../../core/router/route_names.dart';
import '../../data/models/booking_model.dart';
import '../../../../core/widgets/fixhub_app_bar.dart';
import '../../../../core/widgets/fixhub_card.dart';
import '../../../../core/widgets/fixhub_shimmer.dart';
import '../../../../core/widgets/fixhub_error_state.dart';
import '../../../../core/widgets/fixhub_status_chip.dart';
import '../providers/booking_provider.dart';
import '../providers/tracking_provider.dart';
import '../widgets/additional_charge_confirmation_card.dart';
import '../widgets/final_quotation_otp_card.dart';
import '../widgets/start_service_otp_card.dart';
import 'rate_service_screen.dart';
import '../../../location/presentation/screens/pinpoint_location_screen.dart';

class BookingDetailScreen extends ConsumerWidget {
  const BookingDetailScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Listen to real-time status updates via tracking socket
    ref.watch(bookingTrackingProvider(bookingId));
    final bookingAsync = ref.watch(bookingDetailProvider(bookingId));

    void handleBack() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(RouteNames.bookings);
      }
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        handleBack();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: FixHubAppBar(
          title: 'Booking Details',
          leading: IconButton(
            onPressed: handleBack,
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.textPrimary,
            ),
            tooltip: 'Back',
          ),
        ),
        body: bookingAsync.when(
        data: (booking) {
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(bookingDetailProvider(bookingId));
              try {
                await ref.read(bookingDetailProvider(bookingId).future);
              } catch (_) {}
            },
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              children: [
              // Header Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Booking ID: #${booking.id.substring(0, 8).toUpperCase()}',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                  FixHubStatusChip(status: booking.statusType, label: booking.displayStatus),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              if (booking.startOtp != null &&
                  [
                    BookingStatusType.confirmed,
                    BookingStatusType.assigned,
                    BookingStatusType.enRoute,
                    BookingStatusType.arrived,
                  ].contains(booking.statusType)) ...[
                StartServiceOtpCard(
                  otp: booking.startOtp!,
                  isTechnicianArrived: booking.statusType == BookingStatusType.arrived,
                ),
                const SizedBox(height: AppSpacing.md),
              ],

              // Service Details
              FixHubCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Service Details',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    // Use actual service name when populated from backend
                    Text(
                      booking.subService?['name'] ?? 'Service',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded, size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            '${DateFormat('EEEE, MMM d, yyyy').format(booking.scheduledDate)} · ${booking.scheduledSlot}',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // ── Issue Details ──────────────────────────────────
              _BookingIssueDetailsCard(
                booking: booking,
                canEdit: [
                  BookingStatusType.pending,
                  BookingStatusType.confirmed,
                  BookingStatusType.assigned,
                  BookingStatusType.enRoute,
                  BookingStatusType.arrived,
                ].contains(booking.statusType),
              ),
              const SizedBox(height: AppSpacing.md),

              // Address
              if (booking.address != null) ...[
                FixHubCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Address',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.location_on_rounded,
                              color: AppColors.buttonPrimary,
                            ),
                            tooltip: 'Pinpoint Exact Doorstep on Map',
                            onPressed: () async {
                              final address = booking.address;
                              if (address == null) return;
                              await PinpointLocationScreen.ensureGpsEnabled(context);
                              if (!context.mounted) return;
                              final updated = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (ctx) => PinpointLocationScreen(
                                    initialAddress: address,
                                    bookingId: booking.id,
                                  ),
                                ),
                              );
                              if (updated != null) {
                                ref.invalidate(bookingDetailProvider(bookingId));
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Doorstep location updated successfully!'),
                                      backgroundColor: AppColors.success,
                                    ),
                                  );
                                }
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        booking.address!.label,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        booking.address!.formattedAddress,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      if (booking.address!.latitude != null &&
                          booking.address!.latitude != 0 &&
                          booking.address!.longitude != null &&
                          booking.address!.longitude != 0) ...[
                        Row(
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              size: 14,
                              color: AppColors.success,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                'Doorstep location pinned',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppColors.success,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ] else ...[
                        Row(
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              size: 14,
                              color: AppColors.warning,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                'Tap the location icon to pin your exact doorstep',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppColors.warning,
                                      fontWeight: FontWeight.w500,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],

              // Payment
              FixHubCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Payment Details',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (booking.platformFee > 0) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Base Service Price',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                          ),
                          Text(
                            '₹${_fmtBookingAmt((booking.totalAmount - booking.platformFee).clamp(0, double.infinity).toDouble())}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Platform Fee',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                          ),
                          Text(
                            '₹${_fmtBookingAmt(booking.platformFee)}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                      const Divider(height: AppSpacing.md, color: AppColors.divider),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total Paid', style: Theme.of(context).textTheme.bodyLarge),
                        Text(
                          '₹${_fmtBookingAmt(booking.totalAmount)}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                    if (booking.approvedAdditionalAmount != null &&
                        booking.approvedAdditionalAmount! > 0 &&
                        !booking.isExtraChargePaid) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Approved Extra (Pending)',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.warning,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                          Text(
                            '+ ₹${_fmtBookingAmt(booking.approvedAdditionalAmount!)}',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: AppColors.warning,
                                ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Status', style: Theme.of(context).textTheme.bodyLarge),
                        Text(
                          booking.paymentStatus,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: booking.paymentStatus == 'PAID'
                                    ? AppColors.success
                                    : AppColors.warning,
                              ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Technician Details
              if (booking.technician != null) ...[
                FixHubCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Assigned Technician',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: const BoxDecoration(
                              color: AppColors.surface,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.person, color: AppColors.textPrimary),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  booking.technician!['user']?['name'] ?? 'Technician',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: AppSpacing.xxs),
                                if ((booking.technician!['user']?['phone'] as String? ?? '').isNotEmpty ||
                                    (booking.technician!['user']?['email'] as String? ?? '').isNotEmpty)
                                  Text(
                                    (booking.technician!['user']?['phone'] as String? ?? '').isNotEmpty
                                        ? booking.technician!['user']!['phone'] as String
                                        : (booking.technician!['user']?['email'] as String? ?? ''),
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                  ),
                              ],
                            ),
                          ),
                          if ((booking.technician!['user']?['phone'] as String? ?? '').isNotEmpty)
                            IconButton(
                              icon: const Icon(Icons.phone, color: AppColors.buttonPrimary),
                              onPressed: () async {
                                final phone = booking.technician!['user']?['phone'];
                                if (phone != null && phone.isNotEmpty) {
                                  final uri = Uri.parse('tel:$phone');
                                  if (await canLaunchUrl(uri)) {
                                    await launchUrl(uri);
                                  } else {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Could not launch dialer')),
                                      );
                                    }
                                  }
                                }
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              
              // Timeline
              if (booking.timeline.isNotEmpty) ...[
                FixHubCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Status History',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      ...booking.timeline.map((event) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: const EdgeInsets.only(top: 4, right: AppSpacing.sm),
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppColors.buttonPrimary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      event.status,
                                      style: Theme.of(context).textTheme.titleMedium,
                                    ),
                                    Text(
                                      DateFormat('MMM d, hh:mm a').format(event.createdAt),
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: AppColors.textSecondary,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],

              // ── "Searching for technician" banner (CONFIRMED, no technician yet) ──
              if (booking.statusType == BookingStatusType.confirmed &&
                  booking.technician == null) ...[
                const SizedBox(height: AppSpacing.md),
                _SearchingTechnicianBanner(bookingNumber: booking.bookingNumber),
              ],

              // ── "No technician found / auto-cancelled" banner (FAILED) ──
              if (booking.statusType == BookingStatusType.failed) ...[
                const SizedBox(height: AppSpacing.md),
                _NoTechnicianFoundBanner(
                  failureReason: booking.failureReason,
                  onContactSupport: () {
                    context.push('/support');
                  },
                ),
              ],

              
              // Action Buttons — customer can only cancel before technician starts journey (EN_ROUTE)
              if (const [
                'DRAFT',
                'PENDING_PAYMENT',
                'CONFIRMED',
                'ASSIGNED',
                'ACCEPTED',
              ].contains(booking.status.toUpperCase())) ...[
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error,
                      foregroundColor: AppColors.surface,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Cancel Booking'),
                          content: const Text('Are you sure you want to cancel this booking?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('No'),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(ctx);
                                ref.read(bookingActionProvider.notifier).cancelBooking(booking.id, 'User requested cancellation');
                              },
                              child: const Text('Yes, Cancel', style: TextStyle(color: AppColors.error)),
                            ),
                          ],
                        ),
                      );
                    },
                    child: const Text('Cancel Booking'),
                  ),
                ),
              ],
              // Additional charge approval confirmation card
              if (booking.status == 'PRICE_REVISION_PENDING') ...[ 
                const SizedBox(height: AppSpacing.lg),
                AdditionalChargeConfirmationCard(booking: booking),
              ],
              // Final Quotation & Completion OTP Card
              if (booking.isAwaitingVerification || booking.isPendingCollection) ...[
                const SizedBox(height: AppSpacing.lg),
                FinalQuotationOtpCard(booking: booking),
              ],
              // Action Buttons
              const SizedBox(height: AppSpacing.lg),
              
              if (booking.statusType == BookingStatusType.assigned)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.directions_car_outlined,
                        color: AppColors.textSecondary,
                        size: 22,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          'Technician has not started travelling yet. Live tracking will be available once they are en route.',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),

              if (booking.statusType == BookingStatusType.enRoute)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.buttonPrimary,
                      foregroundColor: AppColors.surface,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () {
                      context.pushNamed('bookingTracking', pathParameters: {'id': booking.id});
                    },
                    child: const Text('Track Technician'),
                  ),
                ),

              if ([BookingStatusType.arrived, BookingStatusType.inProgress].contains(booking.statusType))
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.buttonPrimary,
                      foregroundColor: AppColors.surface,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () {
                      context.pushNamed('bookingProgress', pathParameters: {'id': booking.id});
                    },
                    child: const Text('View Job Progress'),
                  ),
                ),

              if (booking.statusType == BookingStatusType.completed)
                if (booking.review != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.cardPadding),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 20),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          'You rated this service ${booking.review!['rating'] ?? ''}/5',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                        ),
                      ],
                    ),
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.buttonPrimary,
                        foregroundColor: AppColors.surface,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => RateServiceScreen(
                              bookingId: booking.id,
                              serviceName: booking.subService?['name'] ?? 'Service',
                            ),
                          ),
                        ).then((submitted) {
                          if (submitted == true) {
                            ref.invalidate(bookingDetailProvider(bookingId));
                          }
                        });
                      },
                      child: const Text('Rate Service'),
                    ),
                  ),
              const SizedBox(height: AppSpacing.xxxl),
            ],
          ),
        );
      },
      loading: () => Padding(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: Column(
          children: [
            FixHubShimmer.card(height: 120),
            const SizedBox(height: AppSpacing.md),
            FixHubShimmer.card(height: 100),
            const SizedBox(height: AppSpacing.md),
            FixHubShimmer.card(height: 100),
          ],
        ),
      ),
        error: (error, _) => FixHubErrorState(
          onRetry: () => ref.invalidate(bookingDetailProvider(bookingId)),
        ),
      ),
      ),
    );
  }
}

// ── Searching for Technician Banner ──────────────────────────────────────────

class _SearchingTechnicianBanner extends StatefulWidget {
  const _SearchingTechnicianBanner({required this.bookingNumber});

  final String bookingNumber;

  @override
  State<_SearchingTechnicianBanner> createState() =>
      _SearchingTechnicianBannerState();
}

class _SearchingTechnicianBannerState extends State<_SearchingTechnicianBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FadeTransition(
                opacity: _pulseAnimation,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: Color(0xFF3B82F6),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'Finding Your Technician',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1D4ED8),
                    ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Your booking is confirmed and payment received. We\'re matching you with the best available technician in your area. You\'ll receive a notification as soon as one is assigned.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF1E40AF),
                  height: 1.5,
                ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              const Icon(Icons.access_time_rounded, size: 14, color: Color(0xFF3B82F6)),
              const SizedBox(width: 4),
              Text(
                'Usually takes 10–30 minutes',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: const Color(0xFF3B82F6),
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── No Technician Found Banner ────────────────────────────────────────────────

class _NoTechnicianFoundBanner extends StatelessWidget {
  const _NoTechnicianFoundBanner({
    this.failureReason,
    required this.onContactSupport,
  });

  final String? failureReason;
  final VoidCallback onContactSupport;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1F2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.cancel_rounded, color: AppColors.error, size: 22),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'We Couldn\'t Find a Technician',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.error,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'We\'re sincerely sorry for the inconvenience. Despite our best efforts, no technicians were available in your area for this booking.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.verified_rounded, color: AppColors.success, size: 18),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'A full refund has been initiated and will reflect in 3–5 business days.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onContactSupport,
              icon: const Icon(Icons.headset_mic_rounded, size: 18),
              label: const Text('Contact Support'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _fmtBookingAmt(double amount) =>
    amount == amount.roundToDouble() ? amount.toStringAsFixed(0) : amount.toStringAsFixed(2);

class _BookingIssueDetailsCard extends StatelessWidget {
  const _BookingIssueDetailsCard({
    required this.booking,
    required this.canEdit,
  });

  final BookingModel booking;
  final bool canEdit;

  void _showImagePreview(BuildContext context, String url) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                url,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(24),
                  child: const Text('Could not load image'),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 28),
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

  void _openVideo(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final media = booking.beforeServiceMedia;
    final hasDesc = booking.description != null && booking.description!.trim().isNotEmpty;
    final hasTags = booking.issueTags.isNotEmpty;
    final hasMedia = media.isNotEmpty;

    if (!hasDesc && !hasMedia && !hasTags) {
      if (!canEdit) return const SizedBox.shrink();

      return FixHubCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadius.smallRadius,
                  ),
                  child: const Icon(
                    Icons.add_photo_alternate_outlined,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Describe your issue', style: textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        'Add photos or video to help technician prepare',
                        style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  context.push(RouteNames.addIssueDetailsPath(booking.id));
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.small),
                  ),
                ),
                child: const Text('Add Issue Photos & Notes'),
              ),
            ),
          ],
        ),
      );
    }

    return FixHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Issue Details', style: textTheme.titleLarge),
              if (canEdit)
                GestureDetector(
                  onTap: () {
                    context.push(
                      RouteNames.addIssueDetailsPath(booking.id),
                      extra: booking.description,
                    );
                  },
                  child: Text(
                    'Edit',
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.buttonPrimary,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
            ],
          ),
          if (hasTags) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: booking.issueTags.map((tag) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    tag,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          if (hasDesc) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              booking.description!,
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textPrimary,
                height: 1.4,
              ),
            ),
          ],
          if (hasMedia) ...[
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: 84,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: media.length,
                separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
                itemBuilder: (ctx, index) {
                  final item = media[index];
                  final rawUrl = item['url'] as String? ?? '';
                  final url = rawUrl.replaceAll(
                    'fixhub-uploads.s3.ap-south-1.amazonaws.com',
                    'spotfluencerbucket2.s3.ap-south-1.amazonaws.com',
                  );
                  final isVideo = item['type'] == 'VIDEO';

                  return GestureDetector(
                    onTap: () {
                      if (isVideo) {
                        _openVideo(url);
                      } else {
                        _showImagePreview(context, url);
                      }
                    },
                    child: Stack(
                      children: [
                        Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(AppRadius.small),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadius.small),
                            child: isVideo
                                ? const Center(
                                    child: Icon(
                                      Icons.play_circle_fill_rounded,
                                      size: 32,
                                      color: AppColors.buttonPrimary,
                                    ),
                                  )
                                : Image.network(
                                    url,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      color: AppColors.surface,
                                      child: const Center(
                                        child: Icon(
                                          Icons.broken_image_outlined,
                                          size: 28,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                        if (isVideo)
                          Positioned(
                            bottom: 4,
                            left: 4,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'VIDEO',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

