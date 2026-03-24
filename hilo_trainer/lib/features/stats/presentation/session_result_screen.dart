import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/formatters.dart';
import '../../../domain/entities/session_result.dart';
import '../../../shared/widgets/info_card.dart';

class SessionResultScreen extends StatelessWidget {
  const SessionResultScreen({
    required this.result,
    super.key,
  });

  final SessionResult result;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Résultat de session')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            InfoCard(
              title: 'Bilan',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Mode: ${result.type.name}'),
                  const SizedBox(height: 8),
                  Text('Précision: ${AppFormatters.percent(result.accuracy)}'),
                  const SizedBox(height: 8),
                  Text('Score: ${result.score}'),
                  const SizedBox(height: 8),
                  Text('XP gagnée: ${result.xpEarned}'),
                  const SizedBox(height: 8),
                  Text('Temps moyen: ${AppFormatters.seconds(result.averageResponseMs)}'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/home'),
              child: const Text('Retour au tableau de bord'),
            ),
          ],
        ),
      ),
    );
  }
}
