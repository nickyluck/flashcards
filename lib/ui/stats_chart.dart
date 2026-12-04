import 'package:flashcards/review/study_service.dart';
import 'package:material_ui/material_ui.dart';

class DailyBarsChart extends StatelessWidget {
  const DailyBarsChart({required this.days, super.key});

  final List<DayStat> days;

  @override
  Widget build(BuildContext context) {
    final introduced = days.fold<int>(0, (sum, day) => sum + day.introduced);
    final maxCount = days.fold<int>(
      0,
      (max, day) => day.reviews > max ? day.reviews : max,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Résultats jour après jour',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 180,
          width: double.infinity,
          child: CustomPaint(
            painter: _BarsPainter(
              days: days,
              maxCount: maxCount,
              again: Colors.red.shade700,
              hard: Colors.orange.shade800,
              good: Colors.green.shade700,
              easy: Colors.blue.shade700,
            ),
          ),
        ),
        if (days.isNotEmpty) ...[
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_formatDay(days.first.day)),
              Text(_formatDay(days[days.length ~/ 2].day)),
              Text(_formatDay(days.last.day)),
            ],
          ),
        ],
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            _Legend(label: 'Encore', color: Colors.red.shade700),
            _Legend(label: 'Difficile', color: Colors.orange.shade800),
            _Legend(label: 'Bien', color: Colors.green.shade700),
            _Legend(label: 'Facile', color: Colors.blue.shade700),
          ],
        ),
        const SizedBox(height: 8),
        Text('Nouvelles introduites : $introduced'),
      ],
    );
  }
}

String _formatDay(DateTime day) {
  final date = day.day.toString().padLeft(2, '0');
  final month = day.month.toString().padLeft(2, '0');
  return '$date/$month';
}

class _Legend extends StatelessWidget {
  const _Legend({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(label),
      ],
    );
  }
}

class _BarsPainter extends CustomPainter {
  const _BarsPainter({
    required this.days,
    required this.maxCount,
    required this.again,
    required this.hard,
    required this.good,
    required this.easy,
  });

  final List<DayStat> days;
  final int maxCount;
  final Color again;
  final Color hard;
  final Color good;
  final Color easy;

  @override
  void paint(Canvas canvas, Size size) {
    if (days.isEmpty || size.width <= 0 || size.height <= 0) return;
    final baseline = Paint()
      ..color = const Color(0x33000000)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      baseline,
    );
    final gap = days.length > 1 ? 2.0 : 0.0;
    final barWidth = (size.width - gap * (days.length - 1)) / days.length;
    final peak = maxCount <= 0 ? 1 : maxCount;
    for (var i = 0; i < days.length; i++) {
      final day = days[i];
      final x = i * (barWidth + gap);
      var y = size.height;
      void band(int count, Color color) {
        if (count <= 0) return;
        final height = size.height * count / peak;
        y -= height;
        canvas.drawRect(
          Rect.fromLTWH(x, y, barWidth, height),
          Paint()..color = color,
        );
      }

      band(day.again, again);
      band(day.hard, hard);
      band(day.good, good);
      band(day.easy, easy);
    }
  }

  @override
  bool shouldRepaint(_BarsPainter oldDelegate) {
    return oldDelegate.days != days || oldDelegate.maxCount != maxCount;
  }
}
