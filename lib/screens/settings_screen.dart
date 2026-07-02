import 'package:flutter/material.dart';
import '../widgets/app_background.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _darkMode = false;
  bool _pushNotifications = true;
  bool _emailUpdates = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Settings')),
      body: AppBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              _SectionTitle(title: 'Preferences'),
              _SettingsCard(
                child: Column(
                  children: [
                    SwitchListTile(
                      value: _darkMode,
                      onChanged: (value) => setState(() => _darkMode = value),
                      title: const Text('Dark Mode'),
                      subtitle: const Text('Auto switch after sunset'),
                    ),
                    Divider(height: 1, color: Colors.grey[100]),
                    SwitchListTile(
                      value: _pushNotifications,
                      onChanged: (value) =>
                          setState(() => _pushNotifications = value),
                      title: const Text('Push Notifications'),
                      subtitle: const Text('Daily reminders and streak alerts'),
                    ),
                    Divider(height: 1, color: Colors.grey[100]),
                    SwitchListTile(
                      value: _emailUpdates,
                      onChanged: (value) => setState(() => _emailUpdates = value),
                      title: const Text('Email Updates'),
                      subtitle: const Text('Weekly performance recap'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _SectionTitle(title: 'Account'),
              _SettingsCard(
                child: Column(
                  children: [
                    ListTile(
                      leading: _IconBadge(icon: Icons.person_outline_rounded),
                      title: const Text('Personal Info'),
                      trailing: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                      ),
                      onTap: () {},
                    ),
                    Divider(height: 1, color: Colors.grey[100]),
                    ListTile(
                      leading: _IconBadge(icon: Icons.lock_outline_rounded),
                      title: const Text('Security'),
                      trailing: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                      ),
                      onTap: () {},
                    ),
                    Divider(height: 1, color: Colors.grey[100]),
                    ListTile(
                      leading: _IconBadge(icon: Icons.language_rounded),
                      title: const Text('Language'),
                      trailing: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                      ),
                      onTap: () {},
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _SectionTitle(title: 'Support'),
              _SettingsCard(
                child: Column(
                  children: [
                    ListTile(
                      leading: _IconBadge(icon: Icons.help_outline_rounded),
                      title: const Text('Help Center'),
                      trailing: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                      ),
                      onTap: () {},
                    ),
                    Divider(height: 1, color: Colors.grey[100]),
                    ListTile(
                      leading: _IconBadge(icon: Icons.privacy_tip_outlined),
                      title: const Text('Privacy Policy'),
                      trailing: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                      ),
                      onTap: () {},
                    ),
                    Divider(height: 1, color: Colors.grey[100]),
                    ListTile(
                      leading: _IconBadge(icon: Icons.info_outline_rounded),
                      title: const Text('About'),
                      trailing: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                      ),
                      onTap: () {},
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
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 6, bottom: 12),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: Colors.grey[500],
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final Widget child;

  const _SettingsCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _IconBadge extends StatelessWidget {
  final IconData icon;

  const _IconBadge({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
    );
  }
}
