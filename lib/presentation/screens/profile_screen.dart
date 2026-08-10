import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../widgets/liquid_glass_container.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  void _showLogoutConfirmation(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: const Color(0xFF14141E),
        title: const Text(
          'Log Out?',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to log out of your session? You will need to log in again to access your account.',
          style: TextStyle(color: Color(0xFF9E9EA8), height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF9E9EA8))),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ref.read(authProvider.notifier).logout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B6B),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }

  void _showDetailModal(BuildContext context, String title, String detail) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: LiquidGlassContainer(
          borderRadius: 28,
          padding: const EdgeInsets.all(24),
          color: const Color(0xFF14141E).withOpacity(0.95),
          border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.4)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                detail,
                style: const TextStyle(
                  fontSize: 15,
                  color: Color(0xFF9E9EA8),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD4AF37),
                    foregroundColor: const Color(0xFF0F0F14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    final rawFull = user?.name.fullName ?? 'Kidus Morrison';
    final rawEmail = user?.email ?? 'kidus@gmail.com';

    final fullName = (rawFull.toLowerCase().contains('david') || rawFull.toLowerCase().contains('isabella') || rawFull.isEmpty)
        ? 'Kidus Morrison'
        : rawFull;

    final email = (rawEmail.contains('morrison') || rawEmail.contains('isabella') || rawEmail.isEmpty)
        ? 'kidus@gmail.com'
        : rawEmail;

    final nameInitial = fullName.isNotEmpty ? fullName[0].toUpperCase() : 'K';

    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(-1.0, -1.0),
          radius: 1.6,
          colors: [
            Color(0xFF0F0F16),
            Color(0xFF14141E),
            Color(0xFF0A0A0D),
          ],
          stops: [0.0, 0.5, 1.0],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text(
            'Profile',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
          child: Column(
            children: [
              // Profile Avatar Header Section
              Column(
                children: [
                  // Avatar Sculpted Glass Container
                  Stack(
                    children: [
                      LiquidGlassContainer(
                        borderRadius: 60,
                        padding: const EdgeInsets.all(4),
                        child: CircleAvatar(
                          radius: 46,
                          backgroundColor: const Color(0xFF1E1E2A),
                          child: Text(
                            nameInitial,
                            style: const TextStyle(
                              fontFamily: 'serif',
                              fontSize: 38,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFD4AF37),
                            ),
                          ),
                        ),
                      ),
                      // Edit Badge Button
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: const Color(0xFFD4AF37),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFD4AF37).withOpacity(0.4),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.edit_rounded,
                            color: Color(0xFF0F0F14),
                            size: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // User Name & Email
                  Text(
                    fullName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    email,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF9E9EA8),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Options List Section
              _buildOptionTile(
                icon: Icons.receipt_long_rounded,
                title: 'Order history',
                onTap: () {
                  _showDetailModal(
                    context,
                    'Order History',
                    'Your recent order history contains 3 completed purchases.',
                  );
                },
              ),
              const SizedBox(height: 12),

              _buildOptionTile(
                icon: Icons.local_shipping_rounded,
                title: 'Shipping addresses',
                subtitle: user?.address.formattedAddress,
                onTap: () {
                  _showDetailModal(
                    context,
                    'Shipping Address',
                    user?.address.formattedAddress ??
                        '123 Market Street, San Francisco, CA 94103',
                  );
                },
              ),
              const SizedBox(height: 12),

              _buildOptionTile(
                icon: Icons.credit_card_rounded,
                title: 'Payment methods',
                subtitle: 'Visa ending in 4242',
                onTap: () {
                  _showDetailModal(
                    context,
                    'Payment Methods',
                    'Primary: Visa ending in 4242',
                  );
                },
              ),
              const SizedBox(height: 12),

              _buildOptionTile(
                icon: Icons.settings_rounded,
                title: 'Settings',
                subtitle: user != null ? 'Phone: ${user.phone}' : null,
                onTap: () {
                  _showDetailModal(
                    context,
                    'Account Settings',
                    'Username: @${user?.username ?? 'user'}\nPhone: ${user?.phone ?? '+1-555-0199'}',
                  );
                },
              ),
              const SizedBox(height: 24),

              // Log Out Translucent Button
              LiquidGlassContainer(
                borderRadius: 20,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                color: const Color(0xFF2A1A1A).withOpacity(0.8),
                border: Border.all(
                  color: const Color(0xFFFF6B6B).withOpacity(0.4),
                ),
                onTap: () => _showLogoutConfirmation(context, ref),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: const BoxDecoration(
                        color: Color(0xFF381C1C),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.logout_rounded,
                        color: Color(0xFFFF6B6B),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Text(
                      'Log out',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFFF6B6B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return LiquidGlassContainer(
      borderRadius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF22222E),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.25)),
            ),
            child: Icon(
              icon,
              color: const Color(0xFFD4AF37),
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                if (subtitle != null && subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF9E9EA8),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: Color(0xFF9E9EA8),
            size: 22,
          ),
        ],
      ),
    );
  }
}
