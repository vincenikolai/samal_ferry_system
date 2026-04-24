import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../supabase_service.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({Key? key}) : super(key: key);

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  late Future<Map<String, dynamic>> _getUserInfo;

  @override
  void initState() {
    super.initState();
    _getUserInfo = _loadUserInfo();
  }

  // ===== H. FETCH USER DATA FROM SUPABASE AUTH =====
  Future<Map<String, dynamic>> _loadUserInfo() async {
    try {
      final user = SupabaseService.currentUser;

      if (user == null) {
        return {};
      }

      // Format dates immediately - parse from ISO 8601 string
      String formattedCreatedAt = 'N/A';
      String formattedLastSignIn = 'N/A';

      try {
        if (user.createdAt != null) {
          final createdDateTime = DateTime.parse(user.createdAt.toString());
          formattedCreatedAt =
              DateFormat('MMM dd, yyyy - hh:mm a').format(createdDateTime);
        }
      } catch (e) {
        debugPrint('Error formatting createdAt: $e');
      }

      try {
        if (user.lastSignInAt != null) {
          final lastSignInDateTime =
              DateTime.parse(user.lastSignInAt.toString());
          formattedLastSignIn =
              DateFormat('MMM dd, yyyy - hh:mm a').format(lastSignInDateTime);
        }
      } catch (e) {
        debugPrint('Error formatting lastSignInAt: $e');
      }

      return {
        'email': user.email,
        'id': user.id,
        'provider': user.appMetadata['provider'] ?? 'Google',
        'createdAt': formattedCreatedAt,
        'lastSignInAt': formattedLastSignIn,
        'userName':
            user.userMetadata?['full_name'] ?? user.email?.split('@')[0],
        'userAvatarUrl': user.userMetadata?['avatar_url'],
      };
    } catch (e) {
      debugPrint('Error loading user info: $e');
      return {};
    }
  }

  // Handle logout
  Future<void> _handleLogout() async {
    try {
      await SupabaseService.client.auth.signOut();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Logged out successfully')),
        );
        // Navigation handled by StreamBuilder in main.dart
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const Text(
            'My Account',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00294D),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Manage your profile and account settings',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 32),

          // Load user data
          FutureBuilder<Map<String, dynamic>>(
            future: _getUserInfo,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3E0),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFFB74D)),
                  ),
                  child: Text('Error loading account info: ${snapshot.error}'),
                );
              }

              final userInfo = snapshot.data ?? {};

              if (userInfo.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3E0),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFFB74D)),
                  ),
                  child: const Text('Unable to load account information'),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile Card with Avatar
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withValues(alpha: 0.08),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Profile Avatar
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0066CC),
                            borderRadius: BorderRadius.circular(50),
                            border: Border.all(
                              color: const Color(0xFF00294D),
                              width: 3,
                            ),
                          ),
                          child: userInfo['userAvatarUrl'] != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(50),
                                  child: Image.network(
                                    userInfo['userAvatarUrl'],
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return const Icon(
                                        Icons.person,
                                        size: 50,
                                        color: Colors.white,
                                      );
                                    },
                                  ),
                                )
                              : const Icon(
                                  Icons.person,
                                  size: 50,
                                  color: Colors.white,
                                ),
                        ),
                        const SizedBox(height: 20),

                        // User Name
                        Text(
                          userInfo['userName'] ?? 'User',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF00294D),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),

                        // Provider Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.verified,
                                size: 14,
                                color: Color(0xFF2E7D32),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                userInfo['provider'] ?? 'Google',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF2E7D32),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Account Details
                  const Text(
                    'Account Details',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00294D),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Email Field
                  _buildAccountField(
                    icon: Icons.email,
                    label: 'Email Address',
                    value: userInfo['email'] ?? 'N/A',
                    color: const Color(0xFF0066CC),
                  ),
                  const SizedBox(height: 12),

                  // User ID Field
                  _buildAccountField(
                    icon: Icons.fingerprint,
                    label: 'User ID (UUID)',
                    value: userInfo['id'] ?? 'N/A',
                    color: const Color(0xFF00BFA5),
                    isCopyable: true,
                  ),
                  const SizedBox(height: 12),

                  // Account Created
                  _buildAccountField(
                    icon: Icons.calendar_today,
                    label: 'Account Created',
                    value: userInfo['createdAt'] ?? 'N/A',
                    color: const Color(0xFFFF6F00),
                  ),
                  const SizedBox(height: 12),

                  // Last Sign-In
                  _buildAccountField(
                    icon: Icons.login,
                    label: 'Last Sign-In',
                    value: userInfo['lastSignInAt'] ?? 'N/A',
                    color: const Color(0xFF6A1B9A),
                  ),
                  const SizedBox(height: 32),

                  // Logout Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _handleLogout,
                      icon: const Icon(Icons.logout),
                      label: const Text('Logout'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  // ===== HELPER: Build account field with icon =====
  Widget _buildAccountField({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    bool isCopyable = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF00294D),
                    overflow: TextOverflow.ellipsis,
                  ),
                  maxLines: 1,
                ),
              ],
            ),
          ),
          if (isCopyable)
            IconButton(
              icon: Icon(Icons.copy, color: color, size: 18),
              onPressed: () {
                // Copy to clipboard
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Copied to clipboard')),
                );
              },
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
        ],
      ),
    );
  }
}
