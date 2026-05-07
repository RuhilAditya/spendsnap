/// # Offline State Banner Widget
/// 
/// Shows a warning banner when the app is in offline mode.
/// Informs users that they're viewing cached/synced data.
/// 
/// **Display:**
/// - WiFi-off icon (red color)
/// - Custom message about offline mode
/// - Rounded container with error color theme
/// 
/// **Usage Locations:**
/// - Top of TransactionsPage when offline
/// - Top of GoalsPage when offline
/// - Top of AnalyticsPage when offline
/// - Removed when app is back online
/// 
/// **Customization:**
/// - Message can be overridden via constructor
/// - Uses theme colors for consistency
/// - Responsive to theme changes

import 'package:flutter/material.dart';

/// Displays a banner indicating offline mode.
/// Shows when device loses connectivity.
class OfflineStateBanner extends StatelessWidget {
  const OfflineStateBanner({
    super.key,
    this.message = 'Offline mode: showing your last synced data.',
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    // Access the current theme to ensure the banner matches the app's visual state
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        // Use a subtle background color derived from the error palette
        color: theme.colorScheme.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        // Add a thin border to distinguish the banner from the background
        border: Border.all(color: theme.colorScheme.error.withValues(alpha: 0.2), width: 1.2),
      ),
      child: Row(
        children: [
          // Visual cue indicating connectivity issue
          Icon(Icons.wifi_off_rounded, color: theme.colorScheme.error),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                // Use error color for text to convey a warning/state notification
                color: theme.colorScheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}