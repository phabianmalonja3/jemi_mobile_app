import "package:flutter/material.dart";
import "package:dio/dio.dart";
import "package:jemiapp/core/constants/app_constants.dart";
import "package:jemiapp/core/services/api_service.dart";
import "package:jemiapp/data/models/booking_model.dart";
import "package:jemiapp/theme/theme.dart";

class BookingDetail extends StatefulWidget {
  final BookingModel booking;
  const BookingDetail({super.key, required this.booking});

  @override
  State<BookingDetail> createState() => _BookingDetailState();
}

class _BookingDetailState extends State<BookingDetail> {
  final _apiDio = ApiService().dio;
  bool _isActionLoading = false;

  // Generic method to handle the status update using Query Parameters
  Future<void> _updateBookingStatus(String statusName) async {
    setState(() => _isActionLoading = true);

    try {
      // FIX: Changed from 'data' (request body) to 'queryParameters' 
      // This matches your Spring Boot @RequestParam BookingStatus status
      final response = await _apiDio.patch(
        '${AppConstants.bookingsEndpoint}/${widget.booking.id}/status',
        queryParameters: {
          'status': statusName.toUpperCase(), // Sends 'CONFIRMED' or 'CANCELLED'
        },
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Booking successfully marked as $statusName!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true); // Returns true to trigger lists refresh
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = "An error occurred";
        if (e is DioException) {
          errorMessage = e.response?.data?['message'] ?? e.message ?? e.toString();
        } else {
          errorMessage = e.toString();
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $errorMessage'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isActionLoading = false);
    }
  }

  // Triggered when Accept button is pressed
  void _handleAcceptBooking() {
    // Adjust "CONFIRMED" to match your Spring Boot BookingStatus Enum name exactly
    _updateBookingStatus("CONFIRMED"); 
  }

  // Triggered when Cancel/Decline button is pressed
  Future<void> _handleCancelBooking() async {
    final bool? confirmCancel = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Cancel Booking'),
        content: const Text('Are you sure you want to decline or cancel this booking?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );

    if (confirmCancel == true) {
      // Adjust "CANCELLED" to match your Spring Boot BookingStatus Enum name exactly
      _updateBookingStatus("CANCELLED");
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = widget.booking.status.color;
    final statusIcon = widget.booking.status.icon;
    final statusName = widget.booking.status.displayName;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: SystemTheme.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Booking #${widget.booking.id.length > 8 ? widget.booking.id.substring(0, 8) : widget.booking.id}...",
          style: const TextStyle(color: SystemTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // TOP CARD: SERVICE & STATUS BADGE
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                  border: Border.all(color: Colors.grey.shade100),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            widget.booking.service,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: SystemTheme.textPrimary),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(statusIcon, size: 14, color: statusColor),
                              const SizedBox(width: 4),
                              Text(
                                statusName,
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: statusColor),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      widget.booking.amount,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: SystemTheme.primaryColor),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // DETAILS SECTION
              const Text(
                "Booking Information",
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: SystemTheme.textSecondary),
              ),
              const SizedBox(height: 12),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.grey.shade100),
                ),
                child: Column(
                  children: [
                    _buildInfoRow(
                      icon: Icons.business_center_outlined,
                      title: "Studio / Provider",
                      value: widget.booking.provider,
                    ),
                    const Divider(height: 24, thickness: 0.5),
                    _buildInfoRow(
                      icon: Icons.calendar_today_rounded,
                      title: "Date",
                      value: widget.booking.date,
                    ),
                    const Divider(height: 24, thickness: 0.5),
                    _buildInfoRow(
                      icon: Icons.access_time_rounded,
                      title: "Time Slot",
                      value: widget.booking.time,
                    ),
                    const Divider(height: 24, thickness: 0.5),
                    _buildInfoRow(
                      icon: Icons.location_on_outlined,
                      title: "Location",
                      value: widget.booking.location,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),

      // ACTION BUTTONS: Only shown if booking is PENDING
      bottomNavigationBar: widget.booking.status == BookingStatus.pending
          ? Container(
              padding: const EdgeInsets.only(left: 20, right: 20, bottom: 30, top: 15),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -4)),
                ],
              ),
              child: _isActionLoading
                  ? const Center(child: CircularProgressIndicator.adaptive())
                  : Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _handleCancelBooking,
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.redAccent),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            child: const Text(
                              'Decline',
                              style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _handleAcceptBooking,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: SystemTheme.primaryColor,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              elevation: 0,
                            ),
                            child: const Text(
                              'Accept',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                          ),
                        ),
                      ],
                    ),
            )
          : null,
    );
  }

  Widget _buildInfoRow({required IconData icon, required String title, required String value}) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: SystemTheme.primaryColor.withOpacity(0.05),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: SystemTheme.primaryColor),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(fontSize: 11, color: Colors.grey[400], fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: SystemTheme.textPrimary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}