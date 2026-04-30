import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/theme/theme_bloc.dart';
import '../blocs/theme/theme_event.dart';
import '../blocs/theme/theme_state.dart';
import '../config/theme.dart';
import 'statistics_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState.isDarkMode;
        final textSecondary = isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Settings'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildSection(
                title: 'Appearance',
                textSecondary: textSecondary,
                children: [
                  _buildSwitchTile(
                    context: context,
                    icon: Icons.dark_mode,
                    title: 'Dark Mode',
                    subtitle: 'Use dark theme',
                    value: isDark,
                    onChanged: (value) {
                      context.read<ThemeBloc>().add(SetThemeMode(value));
                    },
                    textSecondary: textSecondary,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildSection(
                title: 'Overview',
                textSecondary: textSecondary,
                children: [
                  _buildListTile(
                    icon: Icons.bar_chart,
                    title: 'Statistics',
                    subtitle: 'View your collection statistics',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const StatisticsScreen(),
                        ),
                      );
                    },
                    textSecondary: textSecondary,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildSection(
                title: 'Data',
                textSecondary: textSecondary,
                children: [
                  _buildListTile(
                    icon: Icons.cloud_upload_outlined,
                    title: 'Export Data',
                    subtitle: 'Export your collections',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Export feature coming soon'),
                        ),
                      );
                    },
                    textSecondary: textSecondary,
                  ),
                  _buildListTile(
                    icon: Icons.cloud_download_outlined,
                    title: 'Import Data',
                    subtitle: 'Import collections from backup',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Import feature coming soon'),
                        ),
                      );
                    },
                    textSecondary: textSecondary,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildSection(
                title: 'Support',
                textSecondary: textSecondary,
                children: [
                  _buildListTile(
                    icon: Icons.help_outline,
                    title: 'Help & FAQ',
                    subtitle: 'Get help with using MindDock',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Help feature coming soon'),
                        ),
                      );
                    },
                    textSecondary: textSecondary,
                  ),
                  _buildListTile(
                    icon: Icons.feedback_outlined,
                    title: 'Send Feedback',
                    subtitle: 'Help us improve MindDock',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Feedback feature coming soon'),
                        ),
                      );
                    },
                    textSecondary: textSecondary,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildSection(
                title: 'About',
                textSecondary: textSecondary,
                children: [
                  _buildListTile(
                    icon: Icons.info_outline,
                    title: 'App Version',
                    subtitle: '1.0.0',
                    textSecondary: textSecondary,
                  ),
                  _buildListTile(
                    icon: Icons.collections_bookmark_outlined,
                    title: 'MindDock',
                    subtitle: 'Your personal collection app',
                    textSecondary: textSecondary,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSection({
    required String title,
    required Color textSecondary,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 8),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: textSecondary,
            ),
          ),
        ),
        Card(
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    required Color textSecondary,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primary),
      title: Text(title),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 12,
          color: textSecondary,
        ),
      ),
      trailing: onTap != null
          ? Icon(Icons.chevron_right, color: textSecondary)
          : null,
      onTap: onTap,
    );
  }

  Widget _buildSwitchTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required Color textSecondary,
  }) {
    return SwitchListTile(
      secondary: Icon(icon, color: AppTheme.primary),
      title: Text(title),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 12,
          color: textSecondary,
        ),
      ),
      value: value,
      onChanged: onChanged,
      activeThumbColor: AppTheme.primary,
    );
  }
}
