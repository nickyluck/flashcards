import 'package:flashcards/data/import/anki_schedule.dart';
import 'package:flashcards/review/study_service.dart';
import 'package:flashcards/ui/card_surface.dart';
import 'package:flashcards/ui/library_scope.dart';
import 'package:flutter/services.dart';
import 'package:fsrs_dart/fsrs_dart.dart';
import 'package:material_ui/material_ui.dart';

class ReviewPage extends StatefulWidget {
  const ReviewPage({
    required this.deckId,
    required this.deckName,
    this.practice,
    super.key,
  });

  final int deckId;
  final String deckName;
  final PracticeRequest? practice;

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  late final StudyService _study;
  var _loading = true;
  var _busy = false;
  var _revealed = false;
  Object? _error;
  List<CardContent> _queue = const [];
  FsrsPreview? _preview;
  DueCounts? _due;
  CardContent? _undoCard;
  var _undoReady = false;
  var _started = false;
  final _repeatIds = <int>[];
  final _ratings = <FsrsRating>[];
  Regularity? _regularity;
  var _generation = 0;
  _RepeatUndo? _repeatUndo;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _study = StudyService(LibraryScope.of(context).db);
    if (!_started) {
      _started = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _reload();
      });
    }
  }

  Future<void> _reload({bool keepUndo = false, bool showLoading = true}) async {
    final practice = widget.practice;
    setState(() {
      if (showLoading) _loading = true;
      _busy = true;
      _error = null;
      if (!keepUndo) {
        _undoReady = false;
        _undoCard = null;
      }
    });
    try {
      final now = DateTime.now();
      final due = await _study.dueCounts(rootDeckId: widget.deckId, now: now);
      final rows = practice == null
          ? await _study.queue(rootDeckId: widget.deckId, now: now)
          : await _study.practiceQueue(
              rootDeckId: widget.deckId,
              now: now,
              source: practice.source,
              limit: practice.limit,
            );
      final contents = await _study.contentsFor(rows);
      final repeated = <int, CardContent>{};
      if (practice == null) {
        for (final id in _repeatIds) {
          if (contents.any((item) => item.card.id == id)) continue;
          final content = await _study.contentById(id);
          if (content != null) repeated[id] = content;
        }
        final alive = [
          for (final id in _repeatIds)
            if (contents.any((item) => item.card.id == id) ||
                repeated.containsKey(id))
              id,
        ];
        _repeatIds
          ..clear()
          ..addAll(alive);
      }
      final queue = practice == null
          ? appendSessionRepeats(
              scheduled: contents,
              repeatIds: _repeatIds,
              idOf: (item) => item.card.id,
              available: repeated,
            )
          : contents;
      final regularity = queue.isEmpty
          ? await _study.regularity(now: DateTime.now())
          : _regularity;
      if (!mounted) return;
      setState(() {
        _queue = queue;
        _due = due;
        _regularity = regularity;
        _revealed = false;
        _preview = null;
        _loading = false;
        _busy = false;
        _generation++;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _loading = false;
        _busy = false;
      });
    }
  }

  Future<void> _reveal() async {
    final current = _queue.firstOrNull;
    if (current == null || _busy) return;
    setState(() => _busy = true);
    try {
      final preview = await _study.preview(current.card, DateTime.now());
      if (!mounted) return;
      setState(() {
        _preview = preview;
        _revealed = true;
        _busy = false;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  Future<void> _grade(FsrsRating rating) async {
    final current = _queue.firstOrNull;
    if (current == null || _busy) return;
    setState(() => _busy = true);
    try {
      final practice = widget.practice;
      final now = DateTime.now();
      final repeat = repeatsInSession(rating);
      if (practice == null) {
        final wasRepeating = _repeatIds.contains(current.card.id);
        await _study.answer(current.card, rating, now);
        if (!mounted) return;
        if (repeat) {
          _repeatIds.remove(current.card.id);
          _repeatIds.add(current.card.id);
        } else {
          _repeatIds.remove(current.card.id);
        }
        _repeatUndo = _RepeatUndo(
          cardId: current.card.id,
          wasRepeating: wasRepeating,
          rating: rating,
        );
        _ratings.add(rating);
        _undoReady = true;
        HapticFeedback.lightImpact();
        final rest = _queue.sublist(1);
        if (repeat) {
          final refreshed = await _study.contentById(current.card.id);
          if (!mounted) return;
          final next = refreshed ?? current;
          _showLocal([
            ...rest.where((item) => item.card.id != next.card.id),
            next,
          ]);
          return;
        }
        if (rest.isEmpty) {
          await _reload(keepUndo: true, showLoading: false);
          return;
        }
        _showLocal(rest);
        return;
      }
      await _study.answerPractice(
        current.card,
        rating,
        now,
        persist: practice.persist,
      );
      final refreshed = practice.persist
          ? await _study.contentById(current.card.id)
          : current;
      if (!mounted) return;
      final due = await _study.dueCounts(
        rootDeckId: widget.deckId,
        now: DateTime.now(),
      );
      if (!mounted) return;
      final rest = _queue.sublist(1);
      final next = refreshed ?? current;
      final queue = repeat
          ? [...rest.where((item) => item.card.id != next.card.id), next]
          : rest;
      _ratings.add(rating);
      HapticFeedback.lightImpact();
      final regularity = queue.isEmpty
          ? await _study.regularity(now: DateTime.now())
          : _regularity;
      if (!mounted) return;
      setState(() {
        _undoCard = current;
        _undoReady = practice.persist;
        _queue = queue;
        _due = due;
        _regularity = regularity;
        _revealed = false;
        _preview = null;
        _busy = false;
        _generation++;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  Future<void> _undo() async {
    if (_busy) return;
    final practice = widget.practice;
    if (practice != null) {
      final card = _undoCard;
      if (!practice.persist || card == null) return;
      setState(() => _busy = true);
      final undone = await _study.undo();
      if (!mounted) return;
      if (!undone) {
        setState(() {
          _undoReady = false;
          _busy = false;
        });
        return;
      }
      if (_ratings.isNotEmpty) _ratings.removeLast();
      final due = await _study.dueCounts(
        rootDeckId: widget.deckId,
        now: DateTime.now(),
      );
      if (!mounted) return;
      setState(() {
        _queue = [
          card,
          ..._queue.where((item) => item.card.id != card.card.id),
        ];
        _undoCard = null;
        _undoReady = false;
        _revealed = false;
        _preview = null;
        _due = due;
        _busy = false;
        _generation++;
      });
      return;
    }
    setState(() => _busy = true);
    final undone = await _study.undo();
    if (!mounted) return;
    if (!undone) {
      setState(() => _busy = false);
      return;
    }
    if (_ratings.isNotEmpty) _ratings.removeLast();
    _restoreRepeat();
    _undoReady = false;
    await _reload(showLoading: false);
  }

  void _showLocal(List<CardContent> queue) {
    setState(() {
      _queue = queue;
      _undoReady = true;
      _revealed = false;
      _preview = null;
      _busy = false;
      _loading = false;
      _generation++;
    });
  }

  void _restoreRepeat() {
    final undo = _repeatUndo;
    _repeatUndo = null;
    if (undo == null) return;
    if (repeatsInSession(undo.rating)) {
      if (!undo.wasRepeating) _repeatIds.remove(undo.cardId);
      return;
    }
    if (undo.wasRepeating) {
      _repeatIds.remove(undo.cardId);
      _repeatIds.insert(0, undo.cardId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deckName),
        actions: [
          IconButton(
            tooltip: 'Annuler',
            onPressed: _undoReady && !_busy ? _undo : null,
            icon: const Icon(Icons.undo),
          ),
        ],
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(child: Text('La révision a échoué.\n$_error'));
    }
    final current = _queue.firstOrNull;
    if (current == null) {
      final due = _due;
      final blocked =
          widget.practice == null && due != null && due.dueToday > 0;
      final waiting = due?.dueToday ?? 0;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                blocked ? 'Limite du jour atteinte' : 'Session terminée',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                widget.practice != null && _ratings.isEmpty
                    ? 'Aucune carte ne correspond à cette révision.'
                    : blocked
                    ? 'Il reste $waiting carte${waiting > 1 ? 's' : ''} en attente. Le plafond du jour est atteint.'
                    : _ratings.isEmpty
                    ? 'Rien à réviser pour le moment.'
                    : _notedLabel(_ratings.length),
                textAlign: TextAlign.center,
              ),
              if (_ratings.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(sessionRatingLine(_ratings), textAlign: TextAlign.center),
              ],
              if (_regularity != null && (_ratings.isNotEmpty || blocked)) ...[
                const SizedBox(height: 12),
                Text(
                  sessionStreakLine(_regularity!, blocked: blocked),
                  textAlign: TextAlign.center,
                ),
              ],
              if (widget.practice != null &&
                  !widget.practice!.persist &&
                  _ratings.isNotEmpty) ...[
                const SizedBox(height: 8),
                const Text(
                  'Révision libre : ces réponses ne sont pas enregistrées.',
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Revenir aux paquets'),
              ),
            ],
          ),
        ),
      );
    }
    final library = LibraryScope.of(context);
    final side = _revealed
        ? current.rendered.answer
        : current.rendered.question;
    final practice = widget.practice;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_queue.length} restante${_queue.length > 1 ? 's' : ''}',
                ),
                if (practice != null)
                  Text(practice.persist ? 'Révision ciblée' : 'Révision libre'),
              ],
            ),
          ),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            layoutBuilder: (currentChild, previousChildren) {
              return Stack(
                fit: StackFit.expand,
                children: [...previousChildren, ?currentChild],
              );
            },
            child: CardSurface(
              key: ValueKey(_generation),
              html: side.html,
              plain: side.plain,
              sounds: side.sounds,
              css: current.rendered.css,
              webDir: library.webDir,
              mediaDir: library.mediaDir,
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: _revealed ? _gradeButtons() : _showButton(),
          ),
        ),
      ],
    );
  }

  Widget _showButton() {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: _busy ? null : _reveal,
        child: const Text('Afficher la réponse'),
      ),
    );
  }

  Widget _gradeButtons() {
    final preview = _preview;
    final now = DateTime.now();
    String label(FsrsReviewResult? result) {
      if (result == null) return '';
      return formatDueInterval(now, result.card.due);
    }

    return Row(
      children: [
        _gradeButton(
          'Encore',
          label(preview?.again),
          FsrsRating.again,
          Colors.red.shade700,
        ),
        _gradeButton(
          'Difficile',
          label(preview?.hard),
          FsrsRating.hard,
          Colors.orange.shade800,
        ),
        _gradeButton(
          'Bien',
          label(preview?.good),
          FsrsRating.good,
          Colors.green.shade700,
        ),
        _gradeButton(
          'Facile',
          label(preview?.easy),
          FsrsRating.easy,
          Colors.blue.shade700,
        ),
      ],
    );
  }

  Widget _gradeButton(
    String title,
    String interval,
    FsrsRating rating,
    Color color,
  ) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          ),
          onPressed: _busy ? null : () => _grade(rating),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(interval, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}

String _notedLabel(int count) {
  return count == 1 ? '1 carte notée' : '$count cartes notées';
}

String sessionRatingLine(List<FsrsRating> ratings) {
  int count(FsrsRating rating) =>
      ratings.where((item) => item == rating).length;
  final again = count(FsrsRating.again);
  final hard = count(FsrsRating.hard);
  final good = count(FsrsRating.good);
  final easy = count(FsrsRating.easy);
  return '$again Encore · $hard Difficile · $good Bien · $easy Facile';
}

/// Lancée si la journée compte et que la série commence, conservée si elle
/// continue, ou encore à faire quand le plafond bloque avant toute révision.
String sessionStreakLine(Regularity regularity, {required bool blocked}) {
  if (regularity.studiedToday) {
    if (regularity.streak <= 1) {
      return 'Série lancée : 1 jour d\'affilée';
    }
    return 'Série conservée : ${regularity.streak} jours d\'affilée';
  }
  if (blocked) {
    return 'La limite du jour est atteinte avant la série d\'aujourd\'hui.';
  }
  if (regularity.streak > 0) {
    return 'Révisez aujourd\'hui pour garder la série';
  }
  return 'Révisez pour lancer la série';
}

class _RepeatUndo {
  const _RepeatUndo({
    required this.cardId,
    required this.wasRepeating,
    required this.rating,
  });

  final int cardId;
  final bool wasRepeating;
  final FsrsRating rating;
}
