import 'package:flashcards/review/study_service.dart';
import 'package:material_ui/material_ui.dart';

Future<PracticeRequest?> showPracticeSheet(BuildContext context) {
  return showModalBottomSheet<PracticeRequest>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => const _PracticeSheet(),
  );
}

class _PracticeSheet extends StatefulWidget {
  const _PracticeSheet();

  @override
  State<_PracticeSheet> createState() => _PracticeSheetState();
}

class _PracticeSheetState extends State<_PracticeSheet> {
  PracticeSource _source = PracticeSource.extraNew;
  var _limit = 20;
  var _persist = false;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Révision ciblée',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Text('Ces cartes sont choisies en dehors de la file du jour.'),
          const SizedBox(height: 12),
          RadioGroup<PracticeSource>(
            groupValue: _source,
            onChanged: (value) {
              if (value != null) setState(() => _source = value);
            },
            child: const Column(
              children: [
                RadioListTile<PracticeSource>(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Nouvelles au-delà de la limite'),
                  value: PracticeSource.extraNew,
                ),
                RadioListTile<PracticeSource>(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Révisions pas encore dues'),
                  value: PracticeSource.ahead,
                ),
                RadioListTile<PracticeSource>(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Ratées récemment'),
                  value: PracticeSource.recentAgain,
                ),
                RadioListTile<PracticeSource>(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Toutes les cartes'),
                  value: PracticeSource.all,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Nombre de cartes',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final count in const [10, 20, 50, 100])
                ChoiceChip(
                  label: Text('$count'),
                  selected: _limit == count,
                  onSelected: (_) => setState(() => _limit = count),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Mettre à jour le planning'),
            subtitle: const Text(
              'Les réponses modifient l\'échéance et les quotas du jour.',
            ),
            value: _persist,
            onChanged: (value) => setState(() => _persist = value),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                Navigator.of(context).pop(
                  PracticeRequest(
                    source: _source,
                    limit: _limit,
                    persist: _persist,
                  ),
                );
              },
              child: const Text('Commencer'),
            ),
          ),
        ],
      ),
    );
  }
}
