import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:furqan/core/services/storage_manager.dart';
import 'package:furqan/features/reading/data/data_source/data/local_tafsir_data_source.dart';
import 'package:furqan/features/reading/data/data_source/local/recitation_local_data_source.dart';
import 'package:easy_localization/easy_localization.dart';

/// Storage management screen for clearing cached data
class StorageSettingsScreen extends StatefulWidget {
  const StorageSettingsScreen({super.key});

  @override
  State<StorageSettingsScreen> createState() => _StorageSettingsScreenState();
}

class _StorageSettingsScreenState extends State<StorageSettingsScreen> {
  StorageStats? _stats;
  bool _loading = true;
  bool _clearing = false;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _loading = true);
    try {
      final stats = await StorageManager.getStorageStats();
      setState(() {
        _stats = stats;
        _loading = false;
      });
    } catch (e) {
      log('Error loading storage stats: $e');
      setState(() => _loading = false);
    }
  }

  Future<void> _clearAudioCache() async {
    final confirm = await _showConfirmDialog(
      title: 'settings_clear_audio_cache'.tr(),
      message: 'settings_clear_audio_cache_confirm'.tr(),
    );
    if (confirm != true) return;

    setState(() => _clearing = true);
    try {
      final bytesFreed = await StorageManager.clearAllAudioCache();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Cleared ${(bytesFreed / 1024 / 1024).toStringAsFixed(1)} MB',
            ),
          ),
        );
      }
      await _loadStats();
    } finally {
      if (mounted) setState(() => _clearing = false);
    }
  }

  Future<void> _clearTafsirDatabases() async {
    final confirm = await _showConfirmDialog(
      title: 'settings_clear_tafsir'.tr(),
      message: 'settings_clear_tafsir_confirm'.tr(),
    );
    if (confirm != true) return;

    setState(() => _clearing = true);
    try {
      final tafsirSource = LocalTafsirDataSource();
      final bytesFreed = await tafsirSource.deleteAllDownloadedTafsirs();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Cleared ${(bytesFreed / 1024 / 1024).toStringAsFixed(1)} MB',
            ),
          ),
        );
      }
      await _loadStats();
    } finally {
      if (mounted) setState(() => _clearing = false);
    }
  }

  Future<void> _clearReciterDatabases() async {
    final confirm = await _showConfirmDialog(
      title: 'settings_clear_reciters'.tr(),
      message: 'settings_clear_reciters_confirm'.tr(),
    );
    if (confirm != true) return;

    setState(() => _clearing = true);
    try {
      final recitationSource = RecitationLocalDataSource();
      final bytesFreed = await recitationSource.deleteAllDownloadedReciters();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Cleared ${(bytesFreed / 1024 / 1024).toStringAsFixed(1)} MB',
            ),
          ),
        );
      }
      await _loadStats();
    } finally {
      if (mounted) setState(() => _clearing = false);
    }
  }

  Future<bool?> _showConfirmDialog({
    required String title,
    required String message,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('cancel'.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'confirm'.tr(),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text('settings_storage'.tr())),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Storage Overview Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'settings_storage_overview'.tr(),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildStorageRow(
                            'settings_total_storage'.tr(),
                            _stats?.totalSizeMB ?? '0 MB',
                            colorScheme.primary,
                          ),
                          const Divider(),
                          _buildStorageRow(
                            'settings_databases'.tr(),
                            _stats?.databasesSizeMB ?? '0 MB',
                            colorScheme.secondary,
                          ),
                          _buildStorageRow(
                            'settings_audio_cache'.tr(),
                            _stats?.audioCacheSizeMB ?? '0 MB',
                            colorScheme.tertiary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Clear Data Section
                  Text(
                    'settings_clear_data'.tr(),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'settings_clear_data_description'.tr(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Clear Audio Cache
                  _buildClearOption(
                    icon: Icons.audiotrack,
                    title: 'settings_clear_audio_cache'.tr(),
                    subtitle: 'settings_clear_audio_cache_desc'.tr(),
                    onTap: _clearing ? null : _clearAudioCache,
                  ),

                  // Clear Tafsir Databases
                  _buildClearOption(
                    icon: Icons.book,
                    title: 'settings_clear_tafsir'.tr(),
                    subtitle: 'settings_clear_tafsir_desc'.tr(),
                    onTap: _clearing ? null : _clearTafsirDatabases,
                  ),

                  // Clear Reciter Databases
                  _buildClearOption(
                    icon: Icons.record_voice_over,
                    title: 'settings_clear_reciters'.tr(),
                    subtitle: 'settings_clear_reciters_desc'.tr(),
                    onTap: _clearing ? null : _clearReciterDatabases,
                  ),

                  const SizedBox(height: 24),

                  // Info Card
                  Card(
                    color: colorScheme.primaryContainer.withValues(alpha: 0.3),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: colorScheme.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'settings_storage_info'.tr(),
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStorageRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text(label),
            ],
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildClearOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback? onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: _clearing
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.delete_outline),
        onTap: onTap,
      ),
    );
  }
}
