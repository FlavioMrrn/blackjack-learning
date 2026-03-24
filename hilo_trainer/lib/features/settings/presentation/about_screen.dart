import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/info_card.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('À propos')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: const <Widget>[
            InfoCard(
              title: 'Hi-Lo Trainer',
              child: Text(
                'Application mobile éducative pensée pour apprendre et pratiquer le système Hi-Lo au blackjack.',
              ),
            ),
            SizedBox(height: 16),
            InfoCard(
              title: 'Disclaimer éducatif',
              child: Text(AppConstants.disclaimer),
            ),
          ],
        ),
      ),
    );
  }
}
