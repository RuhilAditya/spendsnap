/// # SpendSnap Logo Widget
/// 
/// Displays the app's branding logo with customizable size.
/// Features a gradient purple background with wallet icon.
/// 
/// **Design Elements:**
/// - Gradient background (Purple -> Indigo)
/// - Wallet icon in center
/// - Sparkle accent (✨ emoji replacement)
/// - Circular dot accent
/// - Optional app name label below
/// 
/// **Usage:**
/// - Splash screen (main branding)
/// - Auth screen (login/signup pages)
/// - Can be resized with `size` parameter
/// - Can toggle label with `showLabel` parameter
/// 
/// **Responsive Design:**
/// All proportions scale with the size parameter

import 'package:flutter/material.dart';

/// Displays the SpendSnap application logo.
/// Features a gradient background with wallet icon.
class SpendSnapLogo extends StatelessWidget {
  final double size;
  final bool showLabel;

  const SpendSnapLogo({
    super.key,
    this.size = 92,
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    final logoSize = size;
    final iconSize = logoSize * 0.52;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: logoSize,
          height: logoSize,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF7C3AED), Color(0xFF4F46E5), Color(0xFF8B5CF6)],
              stops: [0.0, 0.55, 1.0],
            ),
            borderRadius: BorderRadius.circular(logoSize * 0.28),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF7C3AED).withValues(alpha: 0.35),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                top: logoSize * 0.14,
                right: logoSize * 0.14,
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: logoSize * 0.16,
                  color: Colors.white.withValues(alpha: 0.95),
                ),
              ),
              Container(
                width: logoSize * 0.58,
                height: logoSize * 0.42,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(logoSize * 0.12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.32),
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  Icons.account_balance_wallet_rounded,
                  size: iconSize,
                  color: Colors.white,
                ),
              ),
              Positioned(
                bottom: logoSize * 0.13,
                left: logoSize * 0.14,
                child: Container(
                  width: logoSize * 0.12,
                  height: logoSize * 0.12,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showLabel) ...[
          const SizedBox(height: 14),
          const Text(
            'SpendSnap',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.8,
              color: Color(0xFF7C3AED),
            ),
          ),
        ],
      ],
    );
  }
}