import 'package:flutter/material.dart';
import 'package:pace/data/app_theme.dart';

import '../data/user_preferences_repository.dart';

class ProfileSettings extends StatefulWidget {
  const ProfileSettings({
    super.key,
    required this.userId,
    this.preferencesRepository,
  });

  final String userId;
  final UserPreferencesRepository? preferencesRepository;

  @override
  State<ProfileSettings> createState() => _ProfileSettingsState();
}

class _ProfileSettingsState extends State<ProfileSettings> {
  late final UserPreferencesRepository _preferencesRepository;

  Color selectedColor = AppTheme.selectedColor.value;
  String selectedTheme = AppTheme.selectedTheme;
  String _profileName = '';
  String _userEmail = '';

  final Map<String, Color> themeColors = {
    'Sage Green': const Color(0xFF8A9A86),
    'Ocean Blue': const Color(0xFF397FC2),
    'Lavender': const Color(0xFF9775C8),
    'Rose Pink': const Color(0xFFD77E9C),
    'Sunset Orange': const Color(0xFFDF8A45),
  };

  @override
  void initState() {
    super.initState();
    _preferencesRepository =
        widget.preferencesRepository ??
        const ClerkUserPreferencesRepository();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final preferences = await _preferencesRepository.load(
        userId: widget.userId,
      );

      if (!mounted) return;

      AppTheme.applyPreference(preferences.theme);
      setState(() {
        _profileName = preferences.displayName;
        _userEmail = preferences.email;
        selectedTheme = AppTheme.selectedTheme;
        selectedColor = AppTheme.selectedColor.value;
      });
    } catch (error) {
      debugPrint('Could not load profile preferences: $error');
    }
  }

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
                trailing: AppTheme.selectedTheme == entry.key
                  ? const Icon(Icons.check)
                  : null,
                onTap: () async {
                  final previousPreference = AppTheme.selectedPreference;
                  final preference = AppTheme.preferenceForName(entry.key);

                  setState(() {
                    selectedTheme = entry.key;
                    selectedColor = entry.value;
                  });

                  AppTheme.applyPreference(preference);

                  Navigator.pop(dialogContext);

                  try {
                    await _preferencesRepository.saveTheme(
                      userId: widget.userId,
                      theme: preference,
                    );
                  } catch (error) {
                    if (AppTheme.selectedPreference == preference) {
                      AppTheme.applyPreference(previousPreference);
                    }

                    if (!mounted) return;

                    setState(() {
                      selectedTheme = AppTheme.selectedTheme;
                      selectedColor = AppTheme.selectedColor.value;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Could not save theme: $error')),
                    );
                  }
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  void _showEditProfileDialog() {
  final nameController = TextEditingController(
    text: _profileName,
  );

  final emailController = TextEditingController(
    text: _userEmail,
  );

  showDialog(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Edit Profile'),

        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              // Name field
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  hintText: 'Enter your name',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              // Email field
              TextField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  hintText: 'Enter your email',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text('Cancel'),
          ),

          ElevatedButton(
            onPressed: () async {
              final displayName = nameController.text.trim();
              if (displayName.isEmpty) return;

              final previousName = _profileName;
              setState(() {
                _profileName = displayName;
              });

              Navigator.pop(dialogContext);

              try {
                await _preferencesRepository.saveDisplayName(
                  userId: widget.userId,
                  displayName: displayName,
                );
              } catch (error) {
                if (!mounted) return;

                setState(() {
                  _profileName = previousName;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Could not save display name: $error'),
                  ),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      );
    },
  ).then((_) async {
    // Let the closing dialog animation release both text fields first.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    nameController.dispose();
    emailController.dispose();
  });
}

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile Settings'),
        backgroundColor: Theme.of(context).colorScheme.primary,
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
                        backgroundColor: Theme.of(context).colorScheme.primary,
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
                            color: Theme.of(context).colorScheme.primary,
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
                  Text(
                    _profileName,
                    style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _userEmail,
                    style: TextStyle(fontSize: 12),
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
                  subtitle: 'Name & email',
                  isDark: isDark,
                  onTap: _showEditProfileDialog,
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
                  subtitle: AppTheme.selectedTheme,
                  isDark: isDark,
                  onTap: _chooseTheme,
                ),
                _buildSwitchTile(
                  context,
                  icon: Icons.notifications_outlined,
                  title: 'Push Notifications',
                  isDark: isDark,
                  value: true,
                  onChanged: (v) {},
                ),
              ],
            ),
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
        activeThumbColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

class ProfilePage1 extends ProfileSettings {
  const ProfilePage1({
    super.key,
    required super.userId,
    super.preferencesRepository,
  });
}
