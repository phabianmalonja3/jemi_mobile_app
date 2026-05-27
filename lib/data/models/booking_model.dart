import 'package:flutter/material.dart';

enum BookingStatus {
  pending,
  accepted,
  completed,  
  cancelled,
  confirmed, // Fixed typo from 'comfirmed'
  rejected,
  enRoute,
  arrived,
  inProgress
}

extension BookingStatusExtension on BookingStatus {
  String get displayName {
    switch (this) {
      case BookingStatus.confirmed:
        return 'Confirmed';
      case BookingStatus.pending:
        return 'Pending';
      case BookingStatus.completed:
        return 'Completed';
      case BookingStatus.cancelled:
        return 'Cancelled';
      case BookingStatus.accepted:
        return 'Accepted';
      case BookingStatus.rejected:
        return 'Rejected';
      case BookingStatus.enRoute:
        return 'En Route';
      case BookingStatus.arrived:
        return 'Arrived';
      case BookingStatus.inProgress:
        return 'In Progress';
    }
  }

  Color get color {
    switch (this) {
      case BookingStatus.confirmed:
      case BookingStatus.accepted:
        return Colors.green;
      case BookingStatus.pending:
        return Colors.orange;
      case BookingStatus.completed:
        return Colors.blue;
      case BookingStatus.cancelled:
      case BookingStatus.rejected:
        return Colors.red;
      case BookingStatus.enRoute:
        return Colors.purple;
      case BookingStatus.arrived:
        return Colors.teal;
      case BookingStatus.inProgress:
        return Colors.amber;
    }
  }

  IconData get icon {
    switch (this) {
      case BookingStatus.confirmed:
      case BookingStatus.accepted:
        return Icons.check_circle_rounded;
      case BookingStatus.pending:
        return Icons.pending_rounded;
      case BookingStatus.completed:
        return Icons.done_all_rounded;
      case BookingStatus.cancelled:
      case BookingStatus.rejected:
        return Icons.cancel_rounded;
      case BookingStatus.enRoute:
        return Icons.directions_run_rounded;
      case BookingStatus.arrived:
        return Icons.location_on_rounded;
      case BookingStatus.inProgress:
        return Icons.autorenew_rounded;
    }
  }
}

class BookingModel {
  final String id;
  final String service; // Maps to packageName
  final String provider; // Maps to photographerName
  final String date;
  final String time;
  final BookingStatus status;
  final String amount; // Built from packagePrice
  final String location; // Maps to address
  final String? imageUrl;

  const BookingModel({
    required this.id,
    required this.service,
    required this.provider,
    required this.date,
    required this.time,
    required this.status,
    required this.amount,
    required this.location,
    this.imageUrl,
  });

  // Convert from JSON dynamically matching your backend key configurations
  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'] ?? '',
      service: json['packageName'] ?? json['service'] ?? 'Unknown Package',
      provider: json['photographerName'] ?? json['provider'] ?? 'Unknown Photographer',
      date: json['date'] ?? '',
      time: json['time'] ?? '',
      status: _parseStatus(json['status'] ?? 'PENDING'),
      // Gracefully formats numbers or raw strings from the API
      amount: json['packagePrice'] != null 
          ? 'TZS ${(json['packagePrice'])}' 
          : (json['amount'] ?? 'TZS 0'),
      location: json['address'] ?? json['location'] ?? 'No Address Provided',
      imageUrl: json['imageUrl'],
    );
  }

  static BookingStatus _parseStatus(String status) {
    switch (status.toUpperCase().trim()) {
      case 'CONFIRMED':
        return BookingStatus.confirmed;
      case 'PENDING':
        return BookingStatus.pending;
      case 'COMPLETED':
        return BookingStatus.completed;
      case 'CANCELLED':
        return BookingStatus.cancelled;
      case 'ACCEPTED':
        return BookingStatus.accepted;
      case 'REJECTED':
        return BookingStatus.rejected;
      case 'EN_ROUTE':
        return BookingStatus.enRoute;
      case 'ARRIVED':
        return BookingStatus.arrived;
      case 'IN_PROGRESS':
        return BookingStatus.inProgress;
      default:
        return BookingStatus.pending;
    }
  }

  // Updated Sample Data matching production layout formatting
  static List<BookingModel> getSampleBookings() {
    return const [
      BookingModel(
        id: 'BKG001',
        service: 'Professional Photography',
        provider: 'Studio X Photography',
        date: '2026-05-28',
        time: '01:00 PM',
        status: BookingStatus.confirmed,
        amount: 'TZS 150,000',
        location: 'Dar es Salaam, Masaki',
      ),
      BookingModel(
        id: 'BKG002',
        service: 'Premium Safari Session',
        provider: 'Creative Cuts Studio',
        date: '2026-05-27',
        time: '04:00 PM',
        status: BookingStatus.inProgress,
        amount: 'TZS 75,000',
        location: 'Dar es Salaam, Mbezi',
      ),
    ];
  }
}