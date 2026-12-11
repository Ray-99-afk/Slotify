import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:slotify_app/services/auth_service.dart';
import 'package:go_router/go_router.dart';
import 'package:slotify_app/services/settings_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _commissionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Initialize controller with current value
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final commission = Provider.of<SettingsService>(context, listen: false).platformCommission;
      _commissionController.text = commission.toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('System Settings'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () {
              final settings = Provider.of<SettingsService>(context, listen: false);
              final commission = double.tryParse(_commissionController.text) ?? 15.0;
              settings.setPlatformCommission(commission);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Settings saved successfully!'),
                  backgroundColor: Color(0xFF10B981),
                ),
              );
            },
            child: const Text(
              'SAVE',
              style: TextStyle(
                color: Color(0xFF10B981),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topLeft,
            radius: 1.5,
            colors: [
              Theme.of(context).colorScheme.surface,
              Theme.of(context).scaffoldBackgroundColor,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSectionHeader('Global Controls'),
                Consumer<SettingsService>(
                  builder: (context, settings, _) {
                    return _buildGlassCard(
                      child: Column(
                        children: [
                          _buildSwitchTile(
                            'Maintenance Mode',
                            'Shows a maintenance screen to all users',
                            settings.maintenanceMode,
                            (val) => settings.toggleMaintenanceMode(val),
                          ),
                          const Divider(color: Colors.white10),
                          _buildSwitchTile(
                            'Pause New Registrations',
                            'Prevents new users from signing up',
                            settings.pauseRegistrations,
                            (val) => settings.togglePauseRegistrations(val),
                          ),
                          const Divider(color: Colors.white10),
                          _buildSwitchTile(
                            'Require Shop Approval',
                            'New shops must be manually approved',
                            settings.requireShopApproval,
                            (val) => settings.toggleRequireShopApproval(val),
                          ),
                        ],
                      ),
                    );
                  }
                ),

                const SizedBox(height: 32),

                _buildSectionHeader('Financials'),
                _buildGlassCard(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Platform Commission (%)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'The percentage of each booking that the platform takes as a fee.',
                          style: TextStyle(fontSize: 13),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _commissionController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(),
                          decoration: InputDecoration(
                            suffixText: '%',
                            suffixStyle: const TextStyle(),
                            filled: true,
                            fillColor: Colors.black26,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                _buildSectionHeader('Danger Zone'),
                _buildGlassCard(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    title: const Text(
                      'Purge Test Data',
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: const Text(
                      'Delete all test users, shops, and bookings.',
                      style: TextStyle(),
                    ),
                    trailing: OutlinedButton(
                      onPressed: () {
                        Provider.of<SettingsService>(context, listen: false).purgeTestData();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Test data purged!'), backgroundColor: Colors.redAccent),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.redAccent,
                        side: const BorderSide(color: Colors.redAccent),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                      child: const Text('PURGE'),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _buildGlassCard(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    title: const Text(
                      'Log Out',
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: const Text('End your current session.'),
                    trailing: OutlinedButton(
                      onPressed: () async {
                        final authService = Provider.of<AuthService>(
                          context,
                          listen: false,
                        );
                        await authService.signOut();
                        if (!mounted) return;
                        context.go('/welcome');
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.redAccent,
                        side: const BorderSide(color: Colors.redAccent),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                      child: const Text('LOG OUT'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0, left: 8.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildGlassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return SwitchListTile(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: const TextStyle()),
      value: value,
      onChanged: onChanged,
      activeColor: const Color(0xFF10B981),
      inactiveTrackColor: Colors.black38,
    );
  }
}
