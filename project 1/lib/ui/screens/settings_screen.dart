import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microfit_app/core/providers/app_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.user;

    return Scaffold(
      backgroundColor: const Color(0xFF1a1a2e),
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: const Color(0xFF16213e),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSection('Profile'),
          _buildSettingTile(Icons.person, 'Name', user.name, () {}),
          _buildSettingTile(Icons.email, 'Email', user.email.isEmpty ? 'Not set' : user.email, () {}),
          const SizedBox(height: 24),
          _buildSection('Preferences'),
          _buildToggleTile(Icons.notifications, 'Push Notifications', true, (_) {}),
          _buildToggleTile(Icons.vibration, 'Workout Reminders', true, (_) {}),
          _buildToggleTile(Icons.watch, 'Apple Watch / Wear OS', false, (_) {}),
          const SizedBox(height: 24),
          _buildSection('Workout'),
          _buildSettingTile(Icons.timer, 'Default Duration', '3 min', () {}),
          _buildSettingTile(Icons.fitness_center, 'Default Difficulty', 'Medium', () {}),
          _buildSettingTile(Icons.eject, 'Rest Between Sets', '30 sec', () {}),
          const SizedBox(height: 24),
          _buildSection('Account'),
          _buildActionTile(Icons.fitness_center, 'Reset Progress', Colors.orange, () {
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                backgroundColor: const Color(0xFF16213e),
                title: const Text('Reset Progress?', style: TextStyle(color: Colors.white)),
                content: const Text('This will erase all your workout data. This cannot be undone.',
                    style: TextStyle(color: Colors.white70)),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      Navigator.pop(context);
                    },
                    child: const Text('Reset', style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            );
          }),
          _buildActionTile(Icons.logout, 'Sign Out', Colors.red, () {
            Navigator.pop(context);
          }),
          const SizedBox(height: 40),
          Center(
            child: Text('MicroFit v1.0.0',
                style: TextStyle(color: Colors.grey[600], fontSize: 12)),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSection(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF4CAF50),
          )),
    );
  }

  Widget _buildSettingTile(IconData icon, String title, String subtitle, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF16213e),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF4CAF50), size: 24),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
        subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[400], fontSize: 13)),
        trailing: const Icon(Icons.chevron_right, color: Colors.white38),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildToggleTile(IconData icon, String title, bool value, ValueChanged<bool> onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF16213e),
        borderRadius: BorderRadius.circular(12),
      ),
      child: SwitchListTile(
        secondary: Icon(icon, color: const Color(0xFF4CAF50), size: 24),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
        value: value,
        onChanged: onChanged,
        activeColor: const Color(0xFF4CAF50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildActionTile(IconData icon, String title, Color color, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF16213e),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: color, size: 24),
        title: Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w500)),
        trailing: const Icon(Icons.chevron_right, color: Colors.white38),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
