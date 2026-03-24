import 'package:flutter/material.dart';

import '../../domain/entities/card.dart';

class PlayingCardWidget extends StatelessWidget {
  const PlayingCardWidget({
    required this.card,
    this.showValueHint = false,
    this.hiLoValue,
    super.key,
  });

  final PlayingCard card;
  final bool showValueHint;
  final int? hiLoValue;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      height: 220,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: <BoxShadow>[
          BoxShadow(
            blurRadius: 18,
            color: Colors.black.withValues(alpha: 0.12),
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Image.asset(
              card.assetPath,
              fit: BoxFit.cover,
              errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) {
                return Container(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(card.rank.label, style: Theme.of(context).textTheme.headlineMedium),
                      const Spacer(),
                      Text(card.suit.symbol, style: Theme.of(context).textTheme.displayMedium),
                    ],
                  ),
                );
              },
            ),
            if (showValueHint && hiLoValue != null)
              Positioned(
                right: 12,
                bottom: 12,
                child: Chip(
                  label: Text(
                    hiLoValue! > 0 ? '+$hiLoValue' : '$hiLoValue',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
