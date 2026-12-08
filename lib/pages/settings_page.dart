import 'package:material_ui/material_ui.dart';

class SettingsPage extends StatelessWidget {
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final int musicOption;
  final ValueChanged<int> onMusicOptionChanged;

  const SettingsPage({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.musicOption,
    required this.onMusicOptionChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Settings',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),

          const SizedBox(height: 20),

          // Appearance settings
          Text(
            'Appearance',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),

          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(
                value: ThemeMode.light,
                icon: Icon(Icons.light_mode_outlined),
                label: Text('Light mode'),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                icon: Icon(Icons.dark_mode_outlined),
                label: Text('Dark mode'),
              ),
            ],
            selected: {themeMode},
            onSelectionChanged: (selection) {
              onThemeModeChanged(selection.first);
            },
          ),

          const SizedBox(height: 28),

          // Music settings
          Text(
            'Music',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),

          const Text(
            'Choose a sound option for your check-in time.',
          ),
          const SizedBox(height: 8),

          RadioGroup<int>(
            groupValue: musicOption,
            onChanged: (value) {
              if (value != null) {
                onMusicOptionChanged(value);
              }
            },
            child: Card(
              margin: EdgeInsets.zero,
              child: Column(
                // children: [
                //   RadioListTile<int>(
                //     value: 0,
                //     title: const Text('Soft piano'),
                //     secondary: const Icon(Icons.music_note_outlined),
                //   ),
                //   const Divider(
                //     height: 1,
                //     indent: 16,
                //     endIndent: 16,
                //   ),
                //   RadioListTile<int>(
                //     value: 1,
                //     title: const Text('Ambient nature'),
                //     secondary: const Icon(Icons.spa_outlined),
                //   ),
                // ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
