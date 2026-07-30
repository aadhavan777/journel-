import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/constants.dart';
import '../../../core/security/app_lock_provider.dart';
import '../../../core/services/export_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../providers/journal_providers.dart';
import '../../../widgets/glass_card.dart';
import '../../authentication/screens/setup_security_screen.dart';
import '../../recycle_bin/screens/recycle_bin_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked != null) {
      setState(() => _reminderTime = picked);
      await NotificationService.scheduleDailyReminder(
        hour: picked.hour,
        minute: picked.minute,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Daily reminder scheduled for ${picked.format(context)}')),
        );
      }
    }
  }

  Future<void> _exportPdf() async {
    final entries = ref.read(journalListProvider);
    await ExportService.exportToPdf(entries);
  }

  Future<void> _exportTxt() async {
    final entries = ref.read(journalListProvider);
    final file = await ExportService.exportToTxt(entries);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Exported to TXT: ${file.path}')),
      );
    }
  }

  Future<void> _exportJsonBackup() async {
    final repo = ref.read(journalRepositoryProvider);
    final jsonStr = repo.exportToJson();
    final file = await ExportService.exportToTxt(ref.read(journalListProvider));
    final backupFile = File(file.path.replaceAll('.txt', '.json'));
    await backupFile.writeAsString(jsonStr);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Backup JSON saved to: ${backupFile.path}')),
      );
    }
  }

  Future<void> _importJsonBackup() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      final content = await file.readAsString();
      final count = await ref.read(journalRepositoryProvider).importFromJson(content);
      ref.read(journalListProvider.notifier).refresh();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Successfully imported $count journal entries!')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeState = ref.watch(themeProvider);
    final lockState = ref.watch(appLockProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Theme & Appearance Section
          _sectionHeader('Appearance', theme),
          GlassCard(
            child: Column(
              children: [
                ListTile(
                  title: const Text('Theme Mode'),
                  subtitle: Text(themeState.themeMode.name.toUpperCase()),
                  trailing: DropdownButton<AppThemeMode>(
                    value: themeState.themeMode,
                    items: AppThemeMode.values.map((mode) {
                      return DropdownMenuItem(
                        value: mode,
                        child: Text(mode.name),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        ref.read(themeProvider.notifier).setThemeMode(val);
                      }
                    },
                  ),
                ),
                const Divider(),
                ListTile(
                  title: const Text('Accent Color'),
                  subtitle: Text(themeState.accentColor.name.toUpperCase()),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: AppAccentColor.values.map((accent) {
                      final color = AppColors.getPrimaryAccent(accent);
                      final isSelected = themeState.accentColor == accent;
                      return GestureDetector(
                        onTap: () {
                          ref.read(themeProvider.notifier).setAccentColor(accent);
                        },
                        child: Container(
                          margin: const EdgeInsets.only(left: 6),
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: isSelected ? Border.all(color: Colors.white, width: 2) : null,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Security & Vault Section
          _sectionHeader('Security & Vault', theme),
          GlassCard(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Passcode PIN Lock'),
                  subtitle: Text(lockState.isPinConfigured ? 'Enabled' : 'Disabled'),
                  value: lockState.isPinConfigured,
                  onChanged: (val) {
                    if (val) {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const SetupSecurityScreen()),
                      );
                    } else {
                      ref.read(securityServiceProvider).removePin();
                      ref.read(appLockProvider.notifier).checkSecurityStatus();
                    }
                  },
                ),
                if (lockState.isPinConfigured) ...[
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.password),
                    title: const Text('Change PIN & Security Answer'),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const SetupSecurityScreen()),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Notifications & Daily Reminder
          _sectionHeader('Notifications', theme),
          GlassCard(
            child: ListTile(
              leading: const Icon(Icons.notifications_active_outlined),
              title: const Text('Daily Writing Reminder'),
              subtitle: Text('Scheduled for ${_reminderTime.format(context)}'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: _pickReminderTime,
            ),
          ),
          const SizedBox(height: 20),

          // Backup & Export Section
          _sectionHeader('Data & Export', theme),
          GlassCard(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.picture_as_pdf_outlined, color: Colors.red),
                  title: const Text('Export to PDF'),
                  onTap: _exportPdf,
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.description_outlined, color: Colors.blue),
                  title: const Text('Export to TXT'),
                  onTap: _exportTxt,
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.backup_outlined, color: Colors.green),
                  title: const Text('Create JSON Backup'),
                  onTap: _exportJsonBackup,
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.restore_outlined, color: Colors.orange),
                  title: const Text('Restore Backup JSON'),
                  onTap: _importJsonBackup,
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: Colors.grey),
                  title: const Text('Recycle Bin'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const RecycleBinScreen()),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // About & Privacy Section
          _sectionHeader('About Chronicle', theme),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ListTile(
                  leading: Icon(Icons.shield_outlined, color: Colors.teal),
                  title: Text('Privacy-First & Offline-First'),
                  subtitle: Text('100% local database storage. No external servers, no cloud tracking, no backend required.'),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('App Version'),
                  trailing: Text(AppConstants.appVersion, style: theme.textTheme.bodySmall),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: theme.primaryColor,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
