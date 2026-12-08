import 'package:material_ui/material_ui.dart';
import 'package:why_did_i_do_that/Services/check_in.dart';
import 'package:why_did_i_do_that/Services/check_in_service.dart';

class HomePage extends StatefulWidget {
  final VoidCallback onCheckInSaved;

  const HomePage({
    super.key,
    required this.onCheckInSaved,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final CheckInService checkInService = CheckInService();
  bool isSaving = false;

  Future<void> saveCheckIn(CheckIn checkIn) async {
    setState(() {
      isSaving = true;
    });

    try {
      await checkInService.saveCheckIn(checkIn);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Check-in saved successfully!')
        ),
      );

      widget.onCheckInSaved();

    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save check-in: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CheckInForm(isSaving: isSaving, onSave: saveCheckIn),
    );
  }
}

class CheckInForm extends StatefulWidget {
  final bool isSaving;
  final ValueChanged<CheckIn> onSave;

  const CheckInForm({super.key, required this.isSaving, required this.onSave});

  @override
  State<CheckInForm> createState() => _CheckInFormState();
}

class _CheckInFormState extends State<CheckInForm> {
  int mood = 3;
  int energy = 3;
  int stress = 3;
  int focus = 3;

  String? sleep;
  final Set<String> location = {};
  final Set<String> whoAmIWith = {};
  final Set<String> trigger = {};
  final Set<String> response = {};
  String? hydration;
  String? exercise;
  String? nutrition;
  final reflectionController = TextEditingController();

  static const sleepOptions = [
    'Below 4 hours',
    '4-6 hours',
    '6-8 hours',
    '8-10 hours',
    '10+ hours',
  ];
  static const locationOptions = [
    'In transit',
    'Private living space',
    'Quiet public space',
    'Work / school',
    'Lively / crowded space',
    'Outdoors / nature',
    'Waiting area',
  ];
  static const peopleOptions = [
    'Alone',
    'Family',
    'Partner',
    'Friend',
    'Colleague / coworker',
    'Stranger',
  ];
  static const triggerOptions = [
    'Studying',
    'Working',
    'Playing',
    'Socializing',
    'Alone',
    'Scrolling',
    'Ruminating',
    'Conflict',
    'Something went wrong',
    'Nothing particular',
    'Other',
  ];
  static const responseOptions = [
    'Work',
    'Avoid',
    'Sleep',
    'Eat',
    'Scroll',
    'Talk to someone',
    'Exercise',
    'Quit',
    'Continue',
  ];
  static const hydrationOptions = ['Very little', 'Some', 'Enough', 'A lot'];
  static const exerciseOptions = [
    'No activity',
    'Light activity',
    'Moderate activity',
    'Intense activity',
  ];
  static const nutritionOptions = [
    'Not very balanced',
    'Somewhat balanced',
    'Mostly balanced',
    'Very balanced',
  ];

  @override
  void dispose() {
    reflectionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        Text(
          'Check in',
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          'Fill in this quick Check-In to see how you are doing.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 18),
        _buildRating(
          icon: Icons.mood_outlined,
          label: 'How are you feeling?',
          value: mood,
          onChanged: (value) => setState(() => mood = value),
        ),
        _buildRating(
          icon: Icons.bolt,
          label: 'Mental energy',
          value: energy,
          onChanged: (value) => setState(() => energy = value),
        ),
        _buildRating(
          icon: Icons.spa_outlined,
          label: 'How stressed are you?',
          value: stress,
          onChanged: (value) => setState(() => stress = value),
        ),
        _buildRating(
          icon: Icons.visibility,
          label: 'Can you concentrate?',
          value: focus,
          onChanged: (value) => setState(() => focus = value),
        ),
        _buildSingleChoice(
          question: 'How much did you sleep?',
          options: sleepOptions,
          selected: sleep,
          onSelected: (value) => setState(() => sleep = value),
        ),
        _buildMultiChoice(
          question: 'Where are you?',
          options: locationOptions,
          selected: location,
        ),
        _buildMultiChoice(
          question: 'Who are you with?',
          options: peopleOptions,
          selected: whoAmIWith,
        ),
        _buildMultiChoice(
          question: 'What was happening immediately before?',
          options: triggerOptions,
          selected: trigger,
        ),
        _buildMultiChoice(
          question: 'What do you feel like doing?',
          options: responseOptions,
          selected: response,
        ),
        _buildSingleChoice(
          question: 'How much water have you had today?',
          options: hydrationOptions,
          selected: hydration,
          onSelected: (value) => setState(() => hydration = value),
        ),
        _buildSingleChoice(
          question: 'Have you been physically active today?',
          options: exerciseOptions,
          selected: exercise,
          onSelected: (value) => setState(() => exercise = value),
        ),
        _buildSingleChoice(
          question: 'How would you describe your eating today?',
          options: nutritionOptions,
          selected: nutrition,
          onSelected: (value) => setState(() => nutrition = value),
        ),
        _buildReflection(),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: widget.isSaving ? null : _save,
          icon: widget.isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.check),
          label: Text(widget.isSaving ? 'Saving...' : 'Save check-in'),
        ),
      ],
    );
  }

  Widget _buildRating({
    IconData icon = Icons.circle_outlined,
    required String label,
    required int value,
    required ValueChanged<int> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _QuestionLabel(icon: icon, text: '$label  $value / 5'),
          Slider(
            min: 1,
            max: 5,
            divisions: 4,
            value: value.toDouble(),
            onChanged: (next) => onChanged(next.round()),
          ),
        ],
      ),
    );
  }

  Widget _buildSingleChoice({
    required String question,
    required List<String> options,
    required String? selected,
    required ValueChanged<String> onSelected,
  }) {
    return _ChoiceCard(
      question: question,
      children: [
        for (final option in options)
          ChoiceChip(
            label: Text(option, style: const TextStyle(fontSize: 12)),
            selected: selected == option,
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: const EdgeInsets.symmetric(horizontal: 5),
            onSelected: (_) => onSelected(option),
          ),
      ],
    );
  }

  Widget _buildMultiChoice({
    required String question,
    required List<String> options,
    required Set<String> selected,
  }) {
    return _ChoiceCard(
      question: question,
      children: [
        for (final option in options)
          FilterChip(
            label: Text(option, style: const TextStyle(fontSize: 12)),
            selected: selected.contains(option),
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: const EdgeInsets.symmetric(horizontal: 5),
            onSelected: (isSelected) {
              setState(() {
                if (isSelected) {
                  selected.add(option);
                } else {
                  selected.remove(option);
                }
              });
            },
          ),
      ],
    );
  }

  Widget _buildReflection() {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _QuestionLabel(
            icon: Icons.edit_outlined,
            text: 'Personal reflection',
          ),
          const SizedBox(height: 6),
          const Text(
            'Take a moment to write about how you feel.',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: reflectionController,
            minLines: 4,
            maxLines: 7,
            decoration: InputDecoration(
              hintText: 'What is on your mind? What happened today? Why might you be feeling this way?',
              hintStyle: const TextStyle(fontSize: 13),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              filled: true,
              isDense: true,
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
        ],
      ),
    );
  }

  void _save() {
    widget.onSave(
      CheckIn(
        dateTime: DateTime.now(),
        session: 'Morning',
        mood: mood,
        energy: energy,
        stress: stress,
        focus: focus,
        sleep: sleep,
        location: location.toList(),
        whoAmIWith: whoAmIWith.toList(),
        trigger: trigger.toList(),
        response: response.toList(),
        hydration: hydration == null ? [] : [hydration!],
        exercise: exercise == null ? [] : [exercise!],
        nutrition: nutrition == null ? [] : [nutrition!],
        reflection: reflectionController.text.trim().isEmpty
            ? null
            : reflectionController.text.trim(),
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  final String question;
  final List<Widget> children;

  const _ChoiceCard({required this.question, required this.children});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _QuestionLabel(text: question),
          const SizedBox(height: 6),
          Wrap(spacing: 6, runSpacing: 4, children: children),
          const SizedBox(height: 8),
          const Divider(height: 1),
        ],
      ),
    );
  }
}

class _QuestionLabel extends StatelessWidget {
  final IconData? icon;
  final String text;

  const _QuestionLabel({this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null) Icon(icon, size: 19),
        if (icon != null) const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
