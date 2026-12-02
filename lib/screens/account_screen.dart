import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/utils/support_helper.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../widgets/profile_avatar.dart';
import 'account/appearance_screen.dart';
import '../../core/theme/app_theme.dart';
import 'account/edit_profile_screen.dart';
import '../widgets/admob_banner.dart';
import 'package:share_plus/share_plus.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out'),
        content: const Text('Are you sure you want to log out from SamVibhag?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancel',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.red,
            ),
            child: const Text('Log out'),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      await FirebaseAuth.instance.signOut();
      if (!context.mounted) return;

      Navigator.of(
        context,
        rootNavigator: true,
      ).pushNamedAndRemoveUntil('/welcome', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final String displayName = user?.displayName ?? 'Neel Savsani';
    final String userEmail = user?.email ?? 'neelsavsani7@gmail.com';
    final String? photoUrl = user?.photoURL;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF121214)
          : const Color(0xFFF8FAFC),
      bottomNavigationBar: const SafeArea(
        top: false,
        child: AdMobBanner(),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Account',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 24),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: theme.colorScheme.outline.withValues(
                      alpha: isDark ? 0.08 : 0.05,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                      stream: user != null
                          ? FirebaseFirestore.instance
                              .collection('users')
                              .doc(user.uid)
                              .snapshots()
                          : null,
                      builder: (context, snapshot) {
                        final data = snapshot.data?.data();
                        final savedAvatarUrl =
                            (data?['avatarUrl'] as String?)?.trim();
                        return ProfileAvatar(
                          radius: 32,
                          imageUrl: savedAvatarUrl?.isNotEmpty == true
                              ? savedAvatarUrl
                              : photoUrl,
                          localPath: data?['avatarLocalPath'] as String?,
                          backgroundColor:
                              AppTheme.primary.withValues(alpha: 0.15),
                          iconColor: AppTheme.primary,
                        );
                      },
                    ),
                    const SizedBox(width: 16),

                    Expanded(
                      child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                        stream: user != null
                            ? FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots()
                            : null,
                        builder: (context, snapshot) {
                          final data = snapshot.data?.data();
                          final effectiveName = data?['fullName'] ?? data?['displayName'] ?? displayName;
                          final effectiveEmail = data?['email'] ?? userEmail;
                          final username = (data?['username'] as String?)?.trim() ?? '';

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                effectiveName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (username.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  '@$username',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.primary,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 3),
                              Text(
                                effectiveEmail,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: theme.colorScheme.onSurface.withValues(
                                    alpha: 0.6,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              GestureDetector(
                                onTap: () {
                                  Navigator.of(context, rootNavigator: true).push(
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const EditProfileScreen(),
                                    ),
                                  );
                                },
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 2),
                                  child: Text(
                                    'Edit Profile',
                                    style: TextStyle(
                                      color: Color(0xFF00B074),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              _AccountTile(
                icon: Icons.palette_outlined,
                title: 'Appearance',
                onTap: () {
                  Navigator.of(context, rootNavigator: true).push(
                    MaterialPageRoute(
                      builder: (context) => const AppearanceScreen(),
                    ),
                  );
                },
              ),
              _AccountTile(
                icon: Icons.security_rounded,
                title: 'Privacy and Policy',
                onTap: () async {
                  final Uri url = Uri.parse('https://neelsavsani.github.io/samvibhag-privacy-policy/');

                  if (await canLaunchUrl(url)) {
                    await launchUrl(
                      url,
                      mode: LaunchMode.externalApplication,
                    );
                  }
                },
              ),
              _AccountTile(
                icon: Icons.contact_support_outlined,
                title: 'Contact SamVibhag Support',
                onTap: () => SupportHelper.openSupportEmail(context),
              ),
              _AccountTile(
                icon: Icons.star_outline_rounded,
                title: 'Rate SamVibhag',
                onTap: () async {
                  final Uri url = Uri.parse(
                    'https://play.google.com/store/apps/details?id=com.neelsavsani.samvibhag&hl=en_IN',
                  );

                  if (await canLaunchUrl(url)) {
                    await launchUrl(
                      url,
                      mode: LaunchMode.externalApplication,
                    );
                  }
                },
              ),
              _AccountTile(
                icon: Icons.share,
                title: 'Share SamVibhag',
                onTap: () async {
                  await SharePlus.instance.share(
                    ShareParams(
                      text: 'Check out SamVibhag – Smart Expense Splitter!\n\n'
                          'Download it from Google Play Store:\n'
                          'https://play.google.com/store/apps/details?id=com.neelsavsani.samvibhag&hl=en_IN',
                    ),
                  );
                },
              ),

              const SizedBox(height: 12),
              const Divider(height: 1, thickness: 0.5),
              const SizedBox(height: 12),

              _AccountTile(
                icon: Icons.logout_rounded,
                title: 'Log out',
                isDestructive: true,
                onTap: () => _logout(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountTile extends StatelessWidget {
  const _AccountTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.isDestructive = false,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final targetColor = isDestructive
        ? Colors.red
        : theme.colorScheme.onSurface;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        leading: Icon(
          icon,
          color: isDestructive
              ? Colors.red
              : theme.colorScheme.onSurface.withValues(alpha: 0.7),
          size: 24,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isDestructive ? FontWeight.bold : FontWeight.w600,
            color: targetColor,
          ),
        ),
        trailing: isDestructive
            ? null
            : Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
              ),
      ),
    );
  }
}
