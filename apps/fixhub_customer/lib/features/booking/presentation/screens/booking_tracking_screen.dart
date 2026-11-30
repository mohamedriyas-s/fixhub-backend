import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart' as latlong2;
import '../../../../core/config/theme/app_colors.dart';
import '../../../../core/config/theme/app_spacing.dart';
import '../../../../core/widgets/fixhub_app_bar.dart';
import '../../../../core/widgets/fixhub_error_state.dart';
import '../../../../core/widgets/fixhub_status_chip.dart';
import '../providers/booking_provider.dart';
import '../providers/tracking_provider.dart';
import '../widgets/start_service_otp_card.dart';
import '../widgets/technician_contact_card.dart';

class BookingTrackingScreen extends ConsumerStatefulWidget {
  const BookingTrackingScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  ConsumerState<BookingTrackingScreen> createState() => _BookingTrackingScreenState();
}

class _BookingTrackingScreenState extends ConsumerState<BookingTrackingScreen> {
  final MapController _mapController = MapController();
  bool _isMapReady = false;

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookingAsync = ref.watch(bookingDetailProvider(widget.bookingId));
    final trackingState = ref.watch(bookingTrackingProvider(widget.bookingId));

    // Animate map when live location changes
    ref.listen<TrackingState>(bookingTrackingProvider(widget.bookingId), (previous, next) {
      if (next.technicianLocation != null &&
          previous?.technicianLocation != next.technicianLocation &&
          _isMapReady) {
        final loc = next.technicianLocation!;
        _mapController.move(
          latlong2.LatLng(loc.latitude, loc.longitude),
          _mapController.camera.zoom,
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const FixHubAppBar(title: 'Live Tracking'),
      body: bookingAsync.when(
        data: (booking) {
          final isArrived = booking.statusType == BookingStatusType.arrived;
          final isEnRoute = booking.statusType == BookingStatusType.enRoute;
          final canShowTechMarker = isEnRoute && !isArrived;

          // Get locations
          final customerLat = booking.address?.latitude;
          final customerLng = booking.address?.longitude;

          final initialTechLat = booking.technician != null && booking.technician!['latitude'] != null
              ? double.tryParse(booking.technician!['latitude'].toString())
              : null;
          final initialTechLng = booking.technician != null && booking.technician!['longitude'] != null
              ? double.tryParse(booking.technician!['longitude'].toString())
              : null;

          final customerPos = (customerLat != null && customerLng != null)
              ? latlong2.LatLng(customerLat, customerLng)
              : const latlong2.LatLng(13.0827, 80.2707);

          // Priority: Live Socket Location -> HTTP Initial Location
          final liveLoc = trackingState.technicianLocation;
          final techPos = liveLoc != null
              ? latlong2.LatLng(liveLoc.latitude, liveLoc.longitude)
              : ((initialTechLat != null && initialTechLng != null)
                  ? latlong2.LatLng(initialTechLat, initialTechLng)
                  : null);

          final initialCameraPos = canShowTechMarker ? (techPos ?? customerPos) : customerPos;

          final markers = <Marker>[
            Marker(
              point: customerPos,
              width: 44,
              height: 44,
              child: const Tooltip(
                message: 'Service Location',
                child: Icon(
                  Icons.location_on_rounded,
                  color: AppColors.error,
                  size: 38,
                ),
              ),
            ),
          ];

          if (techPos != null && canShowTechMarker) {
            markers.add(
              Marker(
                point: techPos,
                width: 44,
                height: 44,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.buttonPrimary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.5),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.engineering_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            );
          }

          return Column(
            children: [
              // Map View
              Expanded(
                child: Stack(
                  children: [
                    FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: initialCameraPos,
                        initialZoom: 15.0,
                        maxZoom: 19.0,
                        minZoom: 4.0,
                        onMapReady: () {
                          if (mounted) {
                            setState(() => _isMapReady = true);
                          }
                        },
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.fixhub.customer.fixhub_customer',
                        ),
                        MarkerLayer(markers: markers),
                      ],
                    ),
                    // Floating Status Card
                    Positioned(
                      top: AppSpacing.md,
                      left: AppSpacing.md,
                      right: AppSpacing.md,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Booking ID',
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: AppColors.textSecondary,
                                          ),
                                    ),
                                    Text(
                                      '#${booking.id.substring(0, 8).toUpperCase()}',
                                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ],
                                ),
                                FixHubStatusChip(status: booking.statusType, label: booking.displayStatus),
                              ],
                            ),
                          ),
                          if (!isEnRoute && !isArrived) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Text(
                                'Technician has not started travelling yet. Live location will appear once they are en route.',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              // Bottom Section
              Container(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: Offset(0, -4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isArrived ? 'Your expert has arrived' : 'Your expert is on the way',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      isArrived 
                          ? '${booking.technician?['user']?['name'] ?? 'Technician'} is at your location.'
                          : 'Expected arrival by ${TimeOfDay.now().replacing(hour: (TimeOfDay.now().hour + 1) % 24).format(context)}', // Mock ETA for now
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    TechnicianContactCard(technicianData: booking.technician),
                    if (booking.startOtp != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      StartServiceOtpCard(
                        otp: booking.startOtp!,
                        isTechnicianArrived: isArrived,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => FixHubErrorState(
          onRetry: () => ref.invalidate(bookingDetailProvider(widget.bookingId)),
        ),
      ),
    );
  }
}
