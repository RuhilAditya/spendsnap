/// # Profile Screen
/// 
/// User profile and settings page.
/// Displays user information and app settings.
/// 
/// **Features:**
/// - Display current user email
/// - Dark mode toggle switch
/// - Sign out button
/// - Theme persistence (can be enhanced)
/// 
/// **Settings:**
/// - Dark Mode: Toggle between light and dark themes
///   - Controlled by ThemeProvider
///   - Changes app theme in real-time
///   - Affects entire app including all screens
/// 
/// **User Actions:**
/// - Toggle Dark Mode: Immediate theme switch
/// - Sign Out: Clears Firebase session, returns to AuthScreen
/// 
/// **Navigation:**
/// - Accessible from Home screen tab
/// - Sign out returns to AuthScreen
/// 
/// **Design:**
/// - User avatar with circle
/// - Profile option items with icons
/// - Responsive layout

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import '../../providers/theme_provider.dart';
import '../auth/auth_screen.dart';

/// Displays user profile and settings.
class ProfilePage
    extends StatelessWidget {
  const ProfilePage(
      {super.key});

  /// Logs the user out of Firebase and clears the navigation stack to return to AuthScreen
  Future<void> logout(
      BuildContext context) async {
    // Call Firebase Auth to terminate the session
    await FirebaseAuth.instance
        .signOut();

    if (!context.mounted) return;

    // Remove all previous routes from the stack so user cannot go back to private pages
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) =>
        const AuthScreen(),
      ),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Provider is used here to get both the state and the toggle function
    final themeProvider = Provider.of<ThemeProvider>(context);

    // Get the current logged-in user from Firebase to display their email
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // User Avatar Section
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.2), width: 2),
              ),
              child: CircleAvatar(
                radius: 50,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Icon(
                  Icons.person_rounded,
                  size: 50,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 20),
            // User Email Display
            Text(
              user?.email ?? "User",
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 40),
            // Theme Settings: Toggle between light/dark mode
            _buildProfileOption(
              context,
              icon: Icons.dark_mode_rounded,
              title: "Dark Mode",
              trailing: Switch.adaptive(
                value: themeProvider.isDark,
                onChanged: (value) => themeProvider.toggleTheme(),
              ),
            ),
            const SizedBox(height: 16),
            const SizedBox(height: 24),
            // Logout Action
            SizedBox(
              width: double.infinity,
              height: 56,
              child: OutlinedButton.icon(
                onPressed: () => logout(context),
                icon: const Icon(Icons.logout_rounded),
                label: const Text("Sign Out"),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.redAccent,
                  side: const BorderSide(color: Colors.redAccent, width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileOption(BuildContext context,
      {required IconData icon, required String title, required Widget trailing}) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        border: theme.cardTheme.shape is RoundedRectangleBorder
            ? Border.fromBorderSide((theme.cardTheme.shape as RoundedRectangleBorder).side)
            : null,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: theme.colorScheme.primary, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}
