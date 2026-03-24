import 'package:flutter/material.dart';

import '../../domain/entities/user_stats.dart';

class ProgressChart extends StatelessWidget {
  const ProgressChart({
    required this.points,
    super.key,
  });

  final List<DailyProgressPoint> points;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return const SizedBox(
        height: 120,
        child: Center(child: Text('Aucune donnée pour le moment.')),
      );
    }
    final int maxXp = points.map((DailyProgressPoint point) => point.xp).reduce((int a, int b) => a > b ? a : b);
    return SizedBox(
      height: 140,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: points.take(7).map((DailyProgressPoint point) {
          final double ratio = maxXp == 0 ? 0.1 : point.xp / maxXp;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    height: 90 * ratio + 12,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('${point.date.day}/${point.date.month}', style: Theme.of(context).textTheme.labelSmall),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
