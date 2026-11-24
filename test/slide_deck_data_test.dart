import 'package:flutter_test/flutter_test.dart';
import 'package:study_guide3/models/slide_deck_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'loads all slide content and chapter shortcuts from the asset',
    () async {
      final SlideDeckData deck = await SlideDeckData.load();

      expect(deck.slides, hasLength(31));
      expect(deck.chapters, hasLength(7));
      expect(deck.slides.first.header, 'Module 4: Complete Math Study Guide');
      expect(
        deck.slides[1].subtitle,
        'Overview of All 5 Module 4 Topics (Slides 3–31)',
      );
      expect(deck.slides[4].items[1].answer, contains(r'$49.00'));
      expect(deck.slides[10].items[1].answer, contains('90 − 75'));
      expect(deck.slides[10].items[1].answer, contains('\n'));
      expect(deck.slides.last.header, 'Conversions with Money');
      expect(
        deck.slides.last.items.single.answer,
        contains('16,500 Japanese yen'),
      );
      final String text = deck.toPlainText();
      expect(text, contains('Slide 1: Module 4: Complete Math Study Guide'));
      expect(text, contains('Slide 31: Conversions with Money'));
      expect(text, contains('Question: Convert \$150 USD'));
      expect(text, contains('Answer: \$150 × (110 yen / 1 dollar)'));
      expect(text.toLowerCase(), isNot(contains('read aloud')));
    },
  );
}
