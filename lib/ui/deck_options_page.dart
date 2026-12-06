import 'package:flashcards/data/db/database.dart';
import 'package:flashcards/review/study_service.dart';
import 'package:flashcards/ui/library_scope.dart';
import 'package:material_ui/material_ui.dart';

class DeckOptionsPage extends StatefulWidget {
  const DeckOptionsPage({required this.deckId, super.key});

  final int deckId;

  @override
  State<DeckOptionsPage> createState() => _DeckOptionsPageState();
}

class _DeckOptionsPageState extends State<DeckOptionsPage> {
  final _formKey = GlobalKey<FormState>();
  late final StudyService _study;
  final _newPerDay = TextEditingController();
  final _reviewsPerDay = TextEditingController();
  final _maxInterval = TextEditingController();
  final _learningSteps = TextEditingController();
  final _relearningSteps = TextEditingController();
  DeckRow? _deck;
  var _started = false;
  var _loading = true;
  var _saving = false;
  var _enabled = true;
  var _randomOrder = false;
  var _retention = 0.9;
  var _customWeights = false;
  var _resetWeights = false;
  Object? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _study = StudyService(LibraryScope.of(context).db);
    if (!_started) {
      _started = true;
      _load();
    }
  }

  @override
  void dispose() {
    _newPerDay.dispose();
    _reviewsPerDay.dispose();
    _maxInterval.dispose();
    _learningSteps.dispose();
    _relearningSteps.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final deck = await _study.findDeck(widget.deckId);
    if (!mounted) return;
    if (deck == null) {
      setState(() {
        _loading = false;
        _error = 'Ce paquet est introuvable.';
      });
      return;
    }
    _newPerDay.text = '${deck.newPerDay}';
    _reviewsPerDay.text = '${deck.reviewsPerDay}';
    _maxInterval.text = '${deck.maxIntervalDays}';
    _learningSteps.text = formatStepMinutes(deck.learningStepsMinutes);
    _relearningSteps.text = formatStepMinutes(deck.relearningStepsMinutes);
    setState(() {
      _deck = deck;
      _enabled = deck.enabled;
      _randomOrder = deck.randomOrder;
      _retention = _snapRetention(deck.desiredRetention);
      _customWeights = deck.fsrsWeights != null && deck.fsrsWeights!.isNotEmpty;
      _loading = false;
    });
  }

  Future<void> _save() async {
    final deck = _deck;
    if (deck == null || _saving) return;
    if (_formKey.currentState?.validate() != true) return;
    final learning = parseStepMinutes(_learningSteps.text);
    final relearning = parseStepMinutes(_relearningSteps.text);
    if (learning == null || relearning == null) return;
    setState(() => _saving = true);
    try {
      await _study.saveDeckOptions(
        deckId: deck.id,
        enabled: _enabled,
        newPerDay: int.parse(_newPerDay.text.trim()),
        reviewsPerDay: int.parse(_reviewsPerDay.text.trim()),
        desiredRetention: _retention,
        maxIntervalDays: int.parse(_maxInterval.text.trim()),
        learningMinutes: learning,
        relearningMinutes: relearning,
        resetWeights: _resetWeights,
        randomOrder: _randomOrder,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Enregistrement impossible.\n$error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final deck = _deck;
    return Scaffold(
      appBar: AppBar(
        title: Text(deck == null ? 'Réglages' : deck.name.split('::').last),
        actions: [
          if (deck != null)
            TextButton(
              onPressed: _saving ? null : _save,
              child: const Text('Enregistrer'),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null || deck == null
          ? Center(child: Text('$_error'))
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Paquet activé'),
                    subtitle: const Text(
                      'Désactiver ce paquet désactive aussi ses sous-paquets. Le réactiver les réactive tous.',
                    ),
                    value: _enabled,
                    onChanged: (value) => setState(() => _enabled = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Ordre aléatoire'),
                    subtitle: const Text(
                      'Les cartes en apprentissage restent en premier, puis les révisions, puis les nouvelles. Dans chaque groupe, l\'ordre change à chaque session, et le plafond du jour peut retenir d\'autres cartes.',
                    ),
                    value: _randomOrder,
                    onChanged: (value) => setState(() => _randomOrder = value),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Limites du jour',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Quand vous étudiez ce paquet, ces plafonds limitent ses cartes et celles de ses sous-paquets. Un sous-paquet peut imposer un plafond plus bas. Les cartes en apprentissage reviennent dans la session même une fois le plafond atteint.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _newPerDay,
                    decoration: const InputDecoration(
                      labelText: 'Nouvelles cartes par jour',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: _validateCount,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _reviewsPerDay,
                    decoration: const InputDecoration(
                      labelText: 'Révisions par jour',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: _validateCount,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Algorithme FSRS',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Rétention souhaitée : ${(_retention * 100).round()} %. Une valeur plus haute fait revenir les cartes plus tôt.',
                  ),
                  Slider(
                    value: _retention,
                    min: 0.7,
                    max: 0.99,
                    divisions: 29,
                    label: '${(_retention * 100).round()} %',
                    onChanged: (value) => setState(() => _retention = value),
                  ),
                  TextFormField(
                    controller: _maxInterval,
                    decoration: const InputDecoration(
                      labelText: 'Intervalle maximum (jours)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      final parsed = int.tryParse(value?.trim() ?? '');
                      if (parsed == null || parsed < 1 || parsed > 36500) {
                        return 'Indiquez un nombre entre 1 et 36500.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _learningSteps,
                    decoration: const InputDecoration(
                      labelText: 'Étapes d\'apprentissage (minutes)',
                      hintText: '1 10',
                      helperText:
                          'Durées séparées par des espaces. Exemple : 1 10',
                      border: OutlineInputBorder(),
                    ),
                    validator: _validateSteps,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _relearningSteps,
                    decoration: const InputDecoration(
                      labelText: 'Étapes de réapprentissage (minutes)',
                      hintText: '10',
                      helperText:
                          'Durées séparées par des espaces. Exemple : 10',
                      border: OutlineInputBorder(),
                    ),
                    validator: _validateSteps,
                  ),
                  const SizedBox(height: 12),
                  if (_customWeights && !_resetWeights)
                    OutlinedButton(
                      onPressed: () => setState(() => _resetWeights = true),
                      child: const Text('Revenir au modèle FSRS standard'),
                    )
                  else if (_resetWeights)
                    const Text(
                      'Le modèle standard sera utilisé à l\'enregistrement. Les paramètres importés d\'Anki seront oubliés.',
                    )
                  else
                    const Text('Ce paquet utilise le modèle FSRS standard.'),
                  const SizedBox(height: 16),
                  const Text(
                    'Ces réglages restent en place si vous réimportez le paquet.',
                  ),
                ],
              ),
            ),
    );
  }

  double _snapRetention(double value) {
    final clamped = value.clamp(0.7, 0.99).toDouble();
    return (clamped * 100).round() / 100;
  }

  String? _validateCount(String? value) {
    final parsed = int.tryParse(value?.trim() ?? '');
    if (parsed == null || parsed < 0 || parsed > 9999) {
      return 'Indiquez un nombre entre 0 et 9999.';
    }
    return null;
  }

  String? _validateSteps(String? value) {
    if (parseStepMinutes(value ?? '') == null) {
      return 'Indiquez au moins une durée en minutes, par exemple 1 10.';
    }
    return null;
  }
}
