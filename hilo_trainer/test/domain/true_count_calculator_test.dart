import 'package:flutter_test/flutter_test.dart';
import 'package:hilo_trainer/domain/usecases/hi_lo_engine.dart';

void main() {
  group('TrueCountCalculator', () {
    const TrueCountCalculator calculator = TrueCountCalculator();

    test('calcule précisément les decks restants', () {
      expect(calculator.decksRemaining(cardsRemaining: 26), 0.5);
      expect(calculator.decksRemaining(cardsRemaining: 104), 2);
    });

    test('applique un arrondi vers zéro pour un true count positif', () {
      expect(calculator.calculate(runningCount: 6, decksRemaining: 2.4), 2);
    });

    test('applique un arrondi vers zéro pour un true count négatif', () {
      expect(calculator.calculate(runningCount: -5, decksRemaining: 2), -2);
    });
  });
}
