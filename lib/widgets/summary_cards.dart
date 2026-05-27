import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:jemiapp/core/constants/app_constants.dart';
import 'package:jemiapp/core/services/api_service.dart';
import 'package:jemiapp/data/models/booking_model.dart';
import 'package:jemiapp/screens/booking_detail.dart';
import 'package:jemiapp/theme/theme.dart';

// Badilisha AppConstants kulingana na muundo wa app yako kama haipo hapa

class SummaryCards extends StatefulWidget {
  final VoidCallback? onSeeAllBookings;
  

  const SummaryCards({super.key, this.onSeeAllBookings});

  @override
  State<SummaryCards> createState() => _SummaryCardsState();
}

class _SummaryCardsState extends State<SummaryCards> {
  final _apiDio = ApiService().dio;
  List<BookingModel> _pendingBookings = [];
  bool _isLoading = false;
  String _errorMessage = '';
  // Ufungaji wa Dio ndani ya widget yenyewe

  @override
  void initState() {
    super.initState();
    _fetchPendingBookings(); // Kuvuta data live punde kadi zinapofunguka
  }

  Future<void> _fetchPendingBookings() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      // Hapa tunatumia endpoint uliyoiomba ya AppConstants.mybookings
      final response = await _apiDio.get(AppConstants.mybookings);

      if (response.statusCode == 200 && response.data != null) {
        // Tunapenya kwenye ufunguo wa 'content' kutoka kwenye muundo wa API yako
        final List<dynamic> contentData = response.data['content'] ?? [];

        // Tunageuza kuwa List ya BookingModel
        final List<BookingModel> allBookings = contentData
            .map((item) => BookingModel.fromJson(item))
            .toList();

        setState(() {
          // CHUJA: Inaonyesha tu booking ambazo status yake ni PENDING
          _pendingBookings = allBookings
              .where((booking) => booking.status == BookingStatus.pending)
              .toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Imeshindwa kupata data';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Kosa: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Active Bookings',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: SystemTheme.textPrimary,
                ),
              ),
              TextButton(
                onPressed: () {
                  if (widget.onSeeAllBookings != null) {
                    widget.onSeeAllBookings!();
                  } else {
                    debugPrint('⚠️ onSeeAllBookings callback is null');
                  }
                },
                child: const Text(
                  'See All',
                  style: TextStyle(
                    color: SystemTheme.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Eneo la kuonyesha Kadi, Loading, au Error
        SizedBox(height: 155, child: _buildBodyContent()),
      ],
    );
  }

  // Kuchagua cha kuonyesha ndani ya kadi za usawa (Horizontal Area)
  Widget _buildBodyContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator.adaptive());
    }

    if (_errorMessage.isNotEmpty) {
      return Center(
        child: IconButton(
          icon: const Icon(
            Icons.refresh_rounded,
            color: SystemTheme.primaryColor,
            size: 30,
          ),
          onPressed: _fetchPendingBookings,
        ),
      );
    }

    if (_pendingBookings.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: const Center(
          child: Text(
            'Huna booking yoyote inayosubiri (Pending)',
            style: TextStyle(color: SystemTheme.textSecondary, fontSize: 13),
          ),
        ),
      );
    }

    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(left: 16, right: 2),
      itemCount: _pendingBookings.length,
      itemBuilder: (context, index) {
        final booking = _pendingBookings[index];
        return _buildBookingCard(booking, context);
      },
    );
  }

  Widget _buildBookingCard(BookingModel booking, BuildContext context) {
    final statusColor = booking.status.color;
    final statusName = booking.status.displayName;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BookingDetail(booking: booking),
          ),
        );
      },
      child: Container(
        width: 260,
        margin: const EdgeInsets.only(right: 14, bottom: 6, top: 4),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    booking.service,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: SystemTheme.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    statusName,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),

            Text(
              'Studio: ${booking.provider}',
              style: const TextStyle(
                fontSize: 13,
                color: SystemTheme.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),

            const Divider(height: 12, thickness: 0.5),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 14,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      booking.date,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
                Text(
                  booking.amount,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: SystemTheme.primaryColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
