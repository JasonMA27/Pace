import 'package:flutter/material.dart';

class ProfileSettings extends StatefulWidget {
  const ProfileSettings({super.key});

  @override
  State<ProfileSettings> createState() => _ProfileSettingsState();
}

class _ProfileSettingsState extends State<ProfileSettings> {
  Color selectedColor = const Color(0xFF8A9A86);
  String selectedTheme = 'Sage Green';

  final Map<String, Color> themeColors = {
    'Sage Green': const Color(0xFF8A9A86),
    'Ocean Blue': const Color(0xFF397FC2),
    'Lavender': const Color(0xFF9775C8),
    'Rose Pink': const Color(0xFFD77E9C),
    'Sunset Orange': const Color(0xFFDF8A45),
  };

  void _chooseTheme() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Choose App Theme'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: themeColors.entries.map((entry) {
              return ListTile(
                leading: CircleAvatar(backgroundColor: entry.value, radius: 15),
                title: Text(entry.key),
                trailing: selectedTheme == entry.key
                    ? const Icon(Icons.check)
                    : null,
                onTap: () {
                  setState(() {
                    selectedTheme = entry.key;
                    selectedColor = entry.value;
                  });

                  Navigator.pop(dialogContext);
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile Settings'),
        backgroundColor: selectedColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: selectedColor,
                        child: const Icon(
                          Icons.person,
                          size: 50,
                          color: Colors.white,
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: selectedColor,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'John Doe',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'john.doe@email.com',
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.white54 : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            _buildSection(
              context,
              title: 'Personal Information',
              isDark: isDark,
              children: [
                _buildSettingTile(
                  context,
                  icon: Icons.person_outline,
                  title: 'Edit Profile',
                  subtitle: 'Name, bio, photo',
                  isDark: isDark,
                  onTap: () {},
                ),
                _buildSettingTile(
                  context,
                  icon: Icons.email_outlined,
                  title: 'Email',
                  subtitle: 'john.doe@email.com',
                  isDark: isDark,
                  onTap: () {},
                ),
                _buildSettingTile(
                  context,
                  icon: Icons.phone_outlined,
                  title: 'Phone',
                  subtitle: '+1 234 567 8900',
                  isDark: isDark,
                  onTap: () {},
                ),
              ],
            ),
            _buildSection(
              context,
              title: 'Preferences',
              isDark: isDark,
              children: [
                _buildSettingTile(
                  context,
                  icon: Icons.palette_outlined,
                  title: 'App Theme',
                  subtitle: selectedTheme,
                  isDark: isDark,
                  onTap: _chooseTheme,
                ),
                _buildSettingTile(
                  context,
                  icon: Icons.font_download_outlined,
                  title: 'Font Style',
                  subtitle: 'Default',
                  isDark: isDark,
                  onTap: () {},
                ),
                _buildSwitchTile(
                  context,
                  icon: Icons.notifications_outlined,
                  title: 'Push Notifications',
                  isDark: isDark,
                  value: true,
                  onChanged: (v) {},
                ),
                _buildSettingTile(
                  context,
                  icon: Icons.schedule_outlined,
                  title: 'Reminder Time',
                  subtitle: '15 minutes before',
                  isDark: isDark,
                  onTap: () {},
                ),
                _buildSwitchTile(
                  context,
                  icon: Icons.dark_mode_outlined,
                  title: 'Dark Mode',
                  isDark: isDark,
                  value: isDark,
                  onChanged: (v) {},
                ),
                _buildSwitchTile(
                  context,
                  icon: Icons.language_outlined,
                  title: 'Language',
                  isDark: isDark,
                  value: false,
                  subtitle: 'English',
                  onChanged: (v) {},
                ),
              ],
            ),
            _buildSection(
              context,
              title: 'Connected Accounts',
              isDark: isDark,
              children: [
                _buildSettingTile(
                  context,
                  icon: Icons.link,
                  title: 'Google',
                  subtitle: 'Connected',
                  isDark: isDark,
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Connected',
                      style: TextStyle(color: Colors.green, fontSize: 12),
                    ),
                  ),
                  onTap: () {},
                ),
                _buildSettingTile(
                  context,
                  icon: Icons.link_off,
                  title: 'Facebook',
                  subtitle: 'Not connected',
                  isDark: isDark,
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Connect',
                      style: TextStyle(color: Colors.blue, fontSize: 12),
                    ),
                  ),
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required bool isDark,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white54 : Colors.grey[600],
            ),
          ),
        ),
        ...children,
      ],
    );
  }

  Widget _buildSettingTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    required bool isDark,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: selectedColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: selectedColor),
      ),
      title: Text(title),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(
                color: isDark ? Colors.white54 : Colors.grey[600],
                fontSize: 12,
              ),
            )
          : null,
      trailing:
          trailing ??
          Icon(
            Icons.chevron_right,
            color: isDark ? Colors.white30 : Colors.grey[400],
          ),
      onTap: onTap,
    );
  }

  Widget _buildSwitchTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required bool isDark,
    required bool value,
    String? subtitle,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: selectedColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: selectedColor),
      ),
      title: Text(title),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(
                color: isDark ? Colors.white54 : Colors.grey[600],
                fontSize: 12,
              ),
            )
          : null,
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: selectedColor,
      ),
    );
  }
}

class ProfilePage1 extends ProfileSettings {
  const ProfilePage1({super.key});
}
