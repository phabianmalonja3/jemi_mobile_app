import 'package:flutter/material.dart';

enum BookingStatus {
  confirmed,
  pending,
  completed,
  cancelled,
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
    }
  }

  Color get color {
    switch (this) {
      case BookingStatus.confirmed:
        return Colors.green;
      case BookingStatus.pending:
        return Colors.orange;
      case BookingStatus.completed:
        return Colors.blue;
      case BookingStatus.cancelled:
        return Colors.red;
    }
  }

  IconData get icon {
    switch (this) {
      case BookingStatus.confirmed:
        return Icons.check_circle_rounded;
      case BookingStatus.pending:
        return Icons.pending_rounded;
      case BookingStatus.completed:
        return Icons.done_all_rounded;
      case BookingStatus.cancelled:
        return Icons.cancel_rounded;
    }
  }
}

class BookingModel {
  final String id;
  final String service;
  final String provider;
  final String date;
  final String time;
  final BookingStatus status;
  final String amount;
  final String location;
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

  // Convert from JSON
  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'],
      service: json['service'],
      provider: json['provider'],
      date: json['date'],
      time: json['time'],
      status: _parseStatus(json['status']),
      amount: json['amount'],
      location: json['location'],
      imageUrl: json['imageUrl'],
    );
  }

  static BookingStatus _parseStatus(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return BookingStatus.confirmed;
      case 'pending':
        return BookingStatus.pending;
      case 'completed':
        return BookingStatus.completed;
      case 'cancelled':
        return BookingStatus.cancelled;
      default:
        return BookingStatus.pending;
    }
  }

  // Sample data
  static List<BookingModel> getSampleBookings() {
    return const [
      BookingModel(
        id: 'BKG001',
        service: 'Professional Photography',
        provider: 'Studio X Photography',
        date: '2024-12-15',
        time: '14:00 - 16:00',
        status: BookingStatus.confirmed,
        amount: 'TZS 150,000',
        location: 'Dar es Salaam, Masaki',
      ),
      BookingModel(
        id: 'BKG002',
        service: 'Video Editing',
        provider: 'Creative Cuts Studio',
        date: '2024-12-18',
        time: '10:00 - 12:00',
        status: BookingStatus.pending,
        amount: 'TZS 75,000',
        location: 'Dar es Salaam, Mbezi',
      ),
      BookingModel(
        id: 'BKG003',
        service: 'Wedding Videography',
        provider: 'Elegant Weddings',
        date: '2024-12-22',
        time: '08:00 - 18:00',
        status: BookingStatus.completed,
        amount: 'TZS 500,000',
        location: 'Dar es Salaam, Oysterbay',
      ),
      BookingModel(
        id: 'BKG004',
        service: 'Photo Editing',
        provider: 'Pixel Perfect',
        date: '2024-12-10',
        time: '09:00 - 17:00',
        status: BookingStatus.cancelled,
        amount: 'TZS 45,000',
        location: 'Dar es Salaam, Kariakoo',
      ),
    ];
  }
}