import 'package:material_ui/material_ui.dart';
import 'package:why_did_i_do_that/Services/check_in.dart';
import 'package:why_did_i_do_that/Services/check_in_service.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<CheckIn>>(
      stream: CheckInService().getCheckIns(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text('Error loading history: ${snapshot.error}'),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final checkIns = snapshot.data ?? [];

        if (checkIns.isEmpty) {
          return const Center(
            child: Text('No check-ins yet. Start by adding one!'),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Your History',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('${checkIns.length} saved check-ins'),
            const SizedBox(height: 16),

            ...checkIns.map((checkIn) {
              return Card(
                child: ListTile(
                  title: Text('${checkIn.session} Check-In'),
                  subtitle: Text(
                    '${checkIn.dateTime.toLocal().toString().substring(0, 16)}\n'
                    'Mood: ${checkIn.mood}/5  •  '
                    'Stress: ${checkIn.stress}/5  •  '
                    'Energy: ${checkIn.energy}/5',
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            CheckInDetailPage(checkIn: checkIn),
                      ),
                    );
                  },
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

class CheckInDetailPage extends StatelessWidget {
  final CheckIn checkIn;

  const CheckInDetailPage({
    super.key,
    required this.checkIn,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Check-In Details'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            '${checkIn.session} Check-In',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 4),
          Text(checkIn.dateTime.toLocal().toString()),

          const SizedBox(height: 20),

          _detailSection('Ratings', [
            'Mood: ${checkIn.mood} / 5',
            'Energy: ${checkIn.energy} / 5',
            'Stress: ${checkIn.stress} / 5',
            'Focus: ${checkIn.focus} / 5',
          ]),

          if (checkIn.sleep != null)
            _detailSection('How much did you sleep?', [checkIn.sleep!]),

          _detailSection('Where were you?', checkIn.location),
          _detailSection('Who were you with?', checkIn.whoAmIWith),
          _detailSection('What was happening?', checkIn.trigger),
          _detailSection('What did you feel like doing?', checkIn.response),
          _detailSection('Hydration', checkIn.hydration),
          _detailSection('Physical activity', checkIn.exercise),
          _detailSection('Nutrition', checkIn.nutrition),
          _reflectionSection(context, checkIn.reflection),
        ],
      ),
    );
  }

  Widget _reflectionSection(BuildContext context, String? reflection) {
    final text = reflection?.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Reflection',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(
            minHeight: 140,
          ),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: SelectableText(
            text == null || text.isEmpty
                ? 'No reflection recorded.'
                : text,
            style: const TextStyle(
              fontSize: 15,
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }

  Widget _detailSection(String title, List<String> values) {
    if (values.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: values.map((value) {
              return Chip(
                label: Text(value),
                visualDensity: VisualDensity.compact,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
