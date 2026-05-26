import 'package:flutter/material.dart';
import 'package:jemiapp/data/models/booking_model.dart';
import 'package:jemiapp/widgets/bookings_header.dart';
import 'package:jemiapp/widgets/filter_chips.dart';
import 'package:jemiapp/widgets/booking_card.dart';
import 'package:jemiapp/widgets/booking_details_sheet.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  List<BookingModel> _bookings = [];
  String _selectedFilter = 'All';
  
  final List<String> _filters = ['All', 'Confirmed', 'Pending', 'Completed', 'Cancelled'];

  @override
  void initState() {
    super.initState();
    _bookings = BookingModel.getSampleBookings();
  }

  List<BookingModel> get _filteredBookings {
    if (_selectedFilter == 'All') return _bookings;
    
    BookingStatus status;
    switch (_selectedFilter) {
      case 'Confirmed':
        status = BookingStatus.confirmed;
        break;
      case 'Pending':
        status = BookingStatus.pending;
        break;
      case 'Completed':
        status = BookingStatus.completed;
        break;
      case 'Cancelled':
        status = BookingStatus.cancelled;
        break;
      default:
        return _bookings;
    }
    
    return _bookings.where((booking) => booking.status == status).toList();
  }

  int get _confirmedCount => _bookings.where((b) => b.status == BookingStatus.confirmed).length;
  int get _pendingCount => _bookings.where((b) => b.status == BookingStatus.pending).length;

  @override
  Widget build(BuildContext context) {
    // Imebadilishwa kutoka Scaffold kwenda Material ili isiharibu bottom navigation bar ya mzazi (HomeScreen)
    return Material(
      color: Colors.grey[50],
      child: SafeArea(
        top: true,
        bottom: false,
        child: Column(
          children: [
            BookingsHeader(
              totalBookings: _bookings.length,
              confirmedCount: _confirmedCount,
              pendingCount: _pendingCount,
              onSearchTap: () => _showSearchDialog(),
            ),
            FilterChips(
              filters: _filters,
              selectedFilter: _selectedFilter,
              onFilterSelected: (filter) {
                setState(() {
                  _selectedFilter = filter;
                });
              },
            ),
            Expanded(
              child: _filteredBookings.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _filteredBookings.length,
                      itemBuilder: (context, index) {
                        final booking = _filteredBookings[index];
                        return BookingCard(
                          booking: booking,
                          onTap: () => _showBookingDetails(booking),
                          onCancel: () => _cancelBooking(booking.id),
                          onConfirm: () => _confirmBooking(booking.id),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.event_busy_rounded, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No bookings found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try changing the filter',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Search Bookings',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextField(
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Booking ID, Service, or Provider',
                  prefixIcon: const Icon(Icons.search_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onSubmitted: (value) {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showBookingDetails(BookingModel booking) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BookingDetailsSheet(booking: booking),
    );
  }

  void _cancelBooking(String bookingId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Cancel Booking'),
        content: const Text('Are you sure you want to cancel this booking?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('No')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Booking $bookingId cancelled')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }

  void _confirmBooking(String bookingId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Confirm Booking'),
        content: const Text('Confirm this booking to proceed?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('No')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Booking $bookingId confirmed')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Yes, Confirm'),
          ),
        ],
      ),
    );
  }
}