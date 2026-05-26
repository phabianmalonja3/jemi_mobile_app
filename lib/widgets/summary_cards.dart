import 'package:flutter/material.dart';
import 'package:jemiapp/theme/theme.dart';

class SummaryCards extends StatelessWidget {
  final VoidCallback? onSeeAllBookings; // ADD THIS CALLBACK
  
  const SummaryCards({super.key, this.onSeeAllBookings}); // ADD THIS

  @override
  Widget build(BuildContext context) {
    // Mfano wa data za bookings (Baadae utazipokea kutoka kwenye API au State)
    final List<Map<String, dynamic>> dummyBookings = [
      {
        'clientName': 'John Doe',
        'service': 'Wedding Photography',
        'date': '28 May 2026',
        'status': 'Confirmed',
        'amount': 'TZS 350,000',
      },
      {
        'clientName': 'Anna Mary',
        'service': 'Pre-Wedding Shoot',
        'date': '02 June 2026',
        'status': 'Pending',
        'amount': 'TZS 150,000',
      },
      {
        'clientName': 'Hamis Juma',
        'service': 'Birthday Party',
        'date': '15 June 2026',
        'status': 'Confirmed',
        'amount': 'TZS 200,000',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Active Bookings', 
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: SystemTheme.textPrimary)
            ),
            TextButton(
              onPressed: () {
                // USE CALLBACK INSTEAD OF Navigator.push
                if (onSeeAllBookings != null) {
                  onSeeAllBookings!();
                } else {
                  // Fallback - just in case callback is not provided
                  print('⚠️ onSeeAllBookings callback is null');
                }
              },
              child: Text(
                'See All', 
                style: TextStyle(
                  color: SystemTheme.primaryColor, 
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        
        // HAPA NDIPO TUNAPOFIKICHA LISTVIEW YA HORIZONTAL
        SizedBox(
          height: 140, // Urefu wa kadi nzima ya booking
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: dummyBookings.length,
            itemBuilder: (context, index) {
              final booking = dummyBookings[index];
              return _buildBookingCard(booking);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBookingCard(Map<String, dynamic> booking) {
    final bool isConfirmed = booking['status'] == 'Confirmed';

    return Container(
      width: 260, // Upana wa kila kadi ya booking pembeni
      margin: const EdgeInsets.only(right: 14, bottom: 4, top: 4), // Margin ya kulia ili zisigusage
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
          // Mstari wa Juu: Jina la Huduma na Status Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  booking['service'],
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: SystemTheme.textPrimary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              // Status Badge (Kijani kwa Confirmed, Manjano kwa Pending)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isConfirmed ? Colors.green.withOpacity(0.1) : Colors.amber.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  booking['status'],
                  style: TextStyle(
                    fontSize: 11, 
                    fontWeight: FontWeight.w600, 
                    color: isConfirmed ? Colors.green : Colors.amber.shade800
                  ),
                ),
              ),
            ],
          ),
          
          // Mstari wa Kati: Jina la Mteja
          Text(
            'Client: ${booking['clientName']}',
            style: const TextStyle(fontSize: 13, color: SystemTheme.textSecondary),
          ),
          
          const Divider(height: 12, thickness: 0.5),

          // Mstari wa Chini: Tarehe na Kiasi cha Pesa
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.calendar_today_rounded, size: 14, color: Colors.grey.shade400),
                  const SizedBox(width: 6),
                  Text(
                    booking['date'],
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
              Text(
                booking['amount'],
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: SystemTheme.primaryColor),
              ),
            ],
          ),
        ],
      ),
    );
  }
}