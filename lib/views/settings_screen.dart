import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/progress_controller.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: AppTheme.background,
        foregroundColor: AppTheme.textPrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Haptic feedback'),
            subtitle: const Text('Vibrate lightly on key actions when available'),
            value: progress.hapticsEnabled,
            activeThumbColor: AppTheme.background,
            activeTrackColor: AppTheme.accent,
            onChanged: (value) {
              ref
                  .read(progressControllerProvider.notifier)
                  .setHapticsEnabled(value);
            },
          ),
          const Divider(color: AppTheme.accentSecondary),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Show quick tips'),
            subtitle: const Text('Review how memorize, recall, and lives work'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () async {
              await ref
                  .read(progressControllerProvider.notifier)
                  .markOnboardingSeen();
              // Force sheet by temporarily allowing display via local call.
              if (!context.mounted) return;
              await showModalBottomSheet<void>(
                context: context,
                backgroundColor: AppTheme.surface,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                builder: (_) => const _TipsContent(),
              );
            },
          ),
          const Divider(color: AppTheme.accentSecondary),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('App'),
            subtitle: Text('Number Recall Pro · com.number.recallpro'),
          ),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Support'),
            subtitle: Text('ysfhm.ma@gmail.com'),
          ),
        ],
      ),
    );
  }
}

class _TipsContent extends StatelessWidget {
  const _TipsContent();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Quick tips', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          const Text(
            '1. Memorize the numbered disks.\n'
            '2. Tap them in the order required by your mode.\n'
            '3. You have 2 lives per level — retry when both are gone.',
            style: TextStyle(color: AppTheme.textMuted, height: 1.5),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ),
        ],
      ),
    );
  }
}
