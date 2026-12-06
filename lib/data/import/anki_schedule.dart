import 'dart:convert';

import 'package:fsrs_dart/fsrs_dart.dart';

class AnkiRevlogInput {
  const AnkiRevlogInput({
    required this.idMillis,
    required this.ease,
    required this.type,
  });

  /// Review timestamp, in milliseconds. Anki stores it as the revlog id.
  final int idMillis;
  final int ease;

  /// 0 learning, 1 review, 2 relearning, 3 cram, 4 manual.
  final int type;
}

class AnkiCardInput {
  const AnkiCardInput({
    required this.id,
    required this.type,
    required this.queue,
    required this.due,
    required this.ivl,
    required this.reps,
    required this.lapses,
    required this.left,
    required this.data,
    required this.revlog,
  });

  final int id;
  final int type;
  final int queue;
  final int due;
  final int ivl;
  final int reps;
  final int lapses;
  final int left;
  final String data;
  final List<AnkiRevlogInput> revlog;
}

class MappedSchedule {
  const MappedSchedule({
    required this.phase,
    required this.stability,
    required this.difficulty,
    required this.due,
    required this.lastReview,
    required this.step,
    required this.reps,
    required this.lapses,
    required this.suspended,
    required this.buriedUntil,
    required this.newPosition,
  });

  /// `new`, `learning`, `review` or `relearning`.
  final String phase;
  final double? stability;
  final double? difficulty;
  final DateTime due;
  final DateTime? lastReview;
  final int step;
  final int reps;
  final int lapses;
  final bool suspended;
  final DateTime? buriedUntil;
  final int newPosition;
}

class ParsedMemory {
  const ParsedMemory({required this.stability, required this.difficulty, this.lastReview});

  final double stability;
  final double difficulty;
  final DateTime? lastReview;
}

/// Review cards store [due] as a day count from [crtSeconds]. Learning cards
/// in the intraday queue store a unix timestamp in seconds.
DateTime ankiDueDate({
  required int type,
  required int queue,
  required int due,
  required int crtSeconds,
}) {
  if (queue == 1 || (type != 2 && _isTimestamp(due))) {
    return _timestampDate(due);
  }
  return DateTime.fromMillisecondsSinceEpoch(
    (crtSeconds + due * 86400) * 1000,
    isUtc: true,
  );
}

bool _isTimestamp(int due) => due >= 1000000000;

DateTime _timestampDate(int due) {
  final millis = due > 100000000000 ? due : due * 1000;
  return DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true);
}

ParsedMemory? parseAnkiMemory(String data) {
  if (data.trim().isEmpty) return null;
  Object? decoded;
  try {
    decoded = jsonDecode(data);
  } on FormatException {
    return null;
  }
  if (decoded is! Map) return null;
  var stability = decoded['s'];
  var difficulty = decoded['d'];
  if ((stability == null || difficulty == null) && decoded['cd'] is String) {
    try {
      final custom = jsonDecode(decoded['cd'] as String);
      if (custom is Map) {
        stability ??= custom['s'];
        difficulty ??= custom['d'];
      }
    } on FormatException {
      // Ignore add-on payloads that are not JSON.
    }
  }
  if (stability is! num || difficulty is! num) return null;
  var stabilityValue = stability.toDouble();
  var difficultyValue = difficulty.toDouble();
  if (!stabilityValue.isFinite || stabilityValue <= 0) return null;
  if (!difficultyValue.isFinite) return null;
  if (difficultyValue > 0 && difficultyValue < 1) {
    difficultyValue = 1 + difficultyValue * 9;
  }
  if (difficultyValue < 1) difficultyValue = 1;
  if (difficultyValue > 10) difficultyValue = 10;

  DateTime? lastReview;
  final lrt = decoded['lrt'];
  if (lrt is num && lrt > 0) {
    final raw = lrt.toInt();
    lastReview = DateTime.fromMillisecondsSinceEpoch(
      raw > 100000000000 ? raw : raw * 1000,
      isUtc: true,
    );
  }
  return ParsedMemory(
    stability: stabilityValue,
    difficulty: difficultyValue,
    lastReview: lastReview,
  );
}

int learningStepIndex({required int left, required int stepCount}) {
  if (stepCount <= 0) return 0;
  final index = stepCount - left;
  if (index < 0) return 0;
  if (index >= stepCount) return stepCount - 1;
  return index;
}

MappedSchedule mapAnkiCard({
  required AnkiCardInput card,
  required int crtSeconds,
  required DateTime now,
  required FsrsScheduler scheduler,
  required List<Duration> learningSteps,
  required List<Duration> relearningSteps,
}) {
  final suspended = card.queue == -1;
  final buriedUntil = card.queue <= -2 ? _nextLocalMidnight(now) : null;
  final newPosition = card.type == 0 ? card.due : 0;
  final memory = parseAnkiMemory(card.data);
  final phase = _phaseForType(card.type);

  if (phase != 'new' && memory != null) {
    final due = ankiDueDate(
      type: card.type,
      queue: card.queue,
      due: card.due,
      crtSeconds: crtSeconds,
    );
    final steps = phase == 'relearning' ? relearningSteps : learningSteps;
    final step = phase == 'review'
        ? 0
        : learningStepIndex(left: card.left, stepCount: steps.length);
    final lastReview =
        memory.lastReview ??
        (card.ivl > 0 ? due.subtract(Duration(days: card.ivl)) : due);
    return MappedSchedule(
      phase: phase,
      stability: memory.stability,
      difficulty: memory.difficulty,
      due: due,
      lastReview: lastReview,
      step: step,
      reps: card.reps < 0 ? 0 : card.reps,
      lapses: card.lapses < 0 ? 0 : card.lapses,
      suspended: suspended,
      buriedUntil: buriedUntil,
      newPosition: newPosition,
    );
  }

  final history = _history(card.revlog);
  if (phase != 'new' && history.isNotEmpty) {
    try {
      final replay = scheduler.reschedule(
        FsrsNewCard(id: card.id, due: history.first.at),
        history,
      );
      final mapped = _fromFsrs(
        replay.card,
        suspended: suspended,
        buriedUntil: buriedUntil,
        newPosition: newPosition,
        fallbackDue: now,
      );
      return mapped;
    } on Object {
      // A malformed revlog should not discard the card.
    }
  }

  return MappedSchedule(
    phase: 'new',
    stability: null,
    difficulty: null,
    due: now.toUtc(),
    lastReview: null,
    step: 0,
    reps: 0,
    lapses: 0,
    suspended: suspended,
    buriedUntil: buriedUntil,
    newPosition: newPosition,
  );
}

List<FsrsHistoryEntry> _history(List<AnkiRevlogInput> revlog) {
  final ordered = [...revlog]..sort((a, b) => a.idMillis.compareTo(b.idMillis));
  final history = <FsrsHistoryEntry>[];
  for (final entry in ordered) {
    if (entry.type == 3 || entry.type == 4) continue;
    if (entry.ease < 1 || entry.ease > 4) continue;
    history.add(
      FsrsHistoryEntry.review(
        DateTime.fromMillisecondsSinceEpoch(entry.idMillis, isUtc: true),
        FsrsRating.fromValue(entry.ease),
      ),
    );
  }
  return history;
}

MappedSchedule _fromFsrs(
  FsrsCard card, {
  required bool suspended,
  required DateTime? buriedUntil,
  required int newPosition,
  required DateTime fallbackDue,
}) {
  if (card is FsrsActiveCard) {
    return MappedSchedule(
      phase: card.phase.name,
      stability: card.memory.stability,
      difficulty: card.memory.difficulty,
      due: card.due,
      lastReview: card.lastReview,
      step: card.step,
      reps: card.reps,
      lapses: card.lapses,
      suspended: suspended,
      buriedUntil: buriedUntil,
      newPosition: newPosition,
    );
  }
  return MappedSchedule(
    phase: 'new',
    stability: null,
    difficulty: null,
    due: card.due.isUtc ? card.due : fallbackDue.toUtc(),
    lastReview: null,
    step: 0,
    reps: card.reps,
    lapses: card.lapses,
    suspended: suspended,
    buriedUntil: buriedUntil,
    newPosition: newPosition,
  );
}

String _phaseForType(int type) => switch (type) {
  1 => 'learning',
  2 => 'review',
  3 => 'relearning',
  _ => 'new',
};

DateTime _nextLocalMidnight(DateTime now) {
  final local = now.toLocal();
  return DateTime(local.year, local.month, local.day).add(const Duration(days: 1));
}

/// Validates a weight list. 17, 19 and 21 select FSRS-6; 34 selects FSRS-7.
List<double>? normalizeFsrsWeights(Object? raw) {
  if (raw is! List) return null;
  final weights = <double>[];
  for (final item in raw) {
    if (item is! num || !item.isFinite) return null;
    weights.add(item.toDouble());
  }
  const accepted = {17, 19, 21, 34};
  if (!accepted.contains(weights.length)) return null;
  return weights;
}

FsrsScheduler buildScheduler({
  required double desiredRetention,
  required List<double>? weights,
  required List<Duration> learningSteps,
  required List<Duration> relearningSteps,
  required int maxIntervalDays,
  bool enableFuzz = true,
}) {
  final retention = desiredRetention > 0 && desiredRetention < 1
      ? desiredRetention
      : 0.9;
  return FsrsScheduler(
    model: _model(weights),
    desiredRetention: retention,
    learningSteps: learningSteps,
    relearningSteps: relearningSteps,
    maximumInterval: Duration(days: maxIntervalDays <= 0 ? 36500 : maxIntervalDays),
    enableShortTerm: true,
    enableFuzz: enableFuzz,
  );
}

FsrsModel _model(List<double>? weights) {
  if (weights == null) return FsrsModel();
  try {
    return FsrsModel(parameters: weights);
  } on Object {
    return FsrsModel();
  }
}

List<Duration> minutesToSteps(List<double> minutes) {
  return [
    for (final minute in minutes)
      if (minute > 0) Duration(milliseconds: (minute * 60000).round()),
  ];
}

FsrsCard cardToFsrs(MappedSchedule schedule, {required int? id}) {
  if (schedule.phase == 'new' ||
      schedule.stability == null ||
      schedule.difficulty == null) {
    return FsrsNewCard(
      id: id,
      due: schedule.due,
      reps: schedule.reps,
      lapses: schedule.lapses,
    );
  }
  final phase = switch (schedule.phase) {
    'learning' => FsrsPhase.learning,
    'relearning' => FsrsPhase.relearning,
    _ => FsrsPhase.review,
  };
  return FsrsActiveCard(
    id: id,
    phase: phase,
    memory: FsrsMemoryState(
      stability: schedule.stability!,
      difficulty: schedule.difficulty!,
    ),
    due: schedule.due,
    lastReview: schedule.lastReview ?? schedule.due,
    step: phase == FsrsPhase.review ? 0 : schedule.step,
    reps: schedule.reps,
    lapses: schedule.lapses,
  );
}

String formatInterval(Duration interval) {
  if (interval.inSeconds < 60) return 'moins d’1 min';
  if (interval.inMinutes < 60) return '${interval.inMinutes} min';
  if (interval.inHours < 24) return '${interval.inHours} h';
  final days = interval.inHours / 24;
  if (days < 30) return '${days.round()} j';
  if (days < 365) return '${(days / 30.4).round()} mois';
  final years = days / 365;
  if (years >= 10) return '${years.round()} ans';
  return '${years.toStringAsFixed(1)} ans';
}

String formatDueInterval(DateTime now, DateTime due) {
  var delta = due.difference(now);
  if (delta.isNegative) delta = Duration.zero;
  return formatInterval(delta);
}
