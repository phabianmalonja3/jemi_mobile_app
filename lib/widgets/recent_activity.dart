import 'package:flutter/material.dart';
import 'package:jemiapp/theme/theme.dart';
import '../data/models/dashboard_data.dart';

class RecentActivity extends StatelessWidget {
  final List<ActivityModel> activities;
  final Function(ActivityModel)? onActivityTap;
  final VoidCallback? onSeeAllTap;  // ← ADD THIS LINE
  
  const RecentActivity({
    super.key, 
    required this.activities,
    this.onActivityTap,
    this.onSeeAllTap,  // ← ADD THIS LINE
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),
        const SizedBox(height: 12),
        _buildActivityList(),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Recent Activity',
          style: TextStyle(
            fontSize: 18, 
            fontWeight: FontWeight.bold, 
            color: SystemTheme.textPrimary,
          ),
        ),
        TextButton(
          onPressed: onSeeAllTap ?? () {},  // ← CHANGE THIS LINE (use onSeeAllTap)
          child: Text(
            'View All',
            style: TextStyle(
              color: SystemTheme.primaryColor,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActivityList() {
    if (activities.isEmpty) {
      return _buildEmptyState();
    }
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: activities.map((activity) => _buildActivityItem(activity)).toList(),
      ),
    );
  }

  Widget _buildActivityItem(ActivityModel activity) {
    final Color color = activity.isPositive ? Colors.green : Colors.red;
    final IconData statusIcon = activity.isPositive ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded;
    
    return InkWell(
      onTap: () => onActivityTap?.call(activity),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Colors.grey[200]!, width: 1),
          ),
        ),
        child: Row(
          children: [
            // Icon Container
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(activity.icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          activity.title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: SystemTheme.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(statusIcon, size: 10, color: color),
                            const SizedBox(width: 2),
                            Text(
                              activity.isPositive ? 'Income' : 'Expense',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w500,
                                color: color,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    activity.subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: SystemTheme.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.access_time_rounded, size: 12, color: Colors.grey[400]),
                      const SizedBox(width: 4),
                      Text(
                        activity.time,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[400],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Arrow indicator
            Icon(
              Icons.chevron_right_rounded,
              color: Colors.grey[400],
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        children: [
          Icon(
            Icons.inbox_rounded,
            size: 48,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 12),
          Text(
            'No recent activity',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: SystemTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Your recent transactions will appear here',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[400],
            ),
          ),
        ],
      ),
    );
  }

  // REMOVE OR COMMENT OUT THIS METHOD - No longer needed
  // void _viewAllActivities() {
  //   // Navigate to all activities screen
  //   // You can implement navigation here
  //   // print('View all activities tapped');
  // }
}