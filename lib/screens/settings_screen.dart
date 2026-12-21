import 'package:material_ui/material_ui.dart';

import '../services/attempt_store.dart';
import '../services/haptic_service.dart';
import '../services/settings_store.dart';
import '../theme/app_colors.dart';

/// Screen 8. A tab of the Home screen: vibration, reset and about.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _setVibration(bool on) async {
    setState(() => HapticService.enabled = on);
    if (on) HapticService.right(); // a small demo tap
    try {
      await settingsStore.setSetting('vibration', on ? '1' : '0');
    } catch (_) {
      // not saved: the switch still works until the app closes
    }
  }

  /// Plays one vibration, or tells the student that vibration is off.
  void _feel(Future<void> Function() play) {
    if (!HapticService.enabled) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Vibration is off')));
      return;
    }
    play();
  }

  Future<void> _askReset() async {
    final reset = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset all progress?'),
        content: const Text(
          'This deletes your XP, streak, accuracy and unlocked drills. '
          'It cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (reset != true) return;

    try {
      await attemptStore.clearAll();
    } catch (_) {
      // nothing more we can do; the message below is still shown
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Progress reset')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Settings',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const _SectionTitle('Feedback'),
          SwitchListTile(
            title: const Text('Vibration'),
            subtitle: const Text('Feel a tap for right and wrong answers'),
            value: HapticService.enabled,
            onChanged: _setVibration,
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: () => _feel(HapticService.right),
                child: const Text('Feel right'),
              ),
              OutlinedButton(
                onPressed: () => _feel(HapticService.wrong),
                child: const Text('Feel wrong'),
              ),
              OutlinedButton(
                onPressed: () => _feel(HapticService.tick),
                child: const Text('Feel tick'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const _SectionTitle('Data'),
          OutlinedButton(
            onPressed: _askReset,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.error),
            ),
            child: const Text('Reset progress'),
          ),
          const SizedBox(height: 24),
          const _SectionTitle('About'),
          const Text(
            'Flip Tap Code',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const Text('Version 1.0.0'),
          const SizedBox(height: 4),
          const Text('Practise tracing algorithms by touch.'),
          const SizedBox(height: 4),
          const Text('Made by Furqan Ali'),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
