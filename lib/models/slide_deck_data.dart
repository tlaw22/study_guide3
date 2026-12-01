import 'dart:convert';

import 'package:flutter/services.dart';

class StudyItem {
  final String question;
  final String answer;

  const StudyItem({required this.question, required this.answer});

  factory StudyItem.fromJson(Object? json) {
    final Map<String, Object?> data = _asObject(json, 'study item');
    return StudyItem(
      question: _requiredString(data, 'question', 'study item'),
      answer: _requiredString(data, 'answer', 'study item'),
    );
  }
}

class SlidePageData {
  final String header;
  final String subtitle;
  final List<StudyItem> items;
  final bool isCover;

  const SlidePageData({
    required this.header,
    this.subtitle = '',
    required this.items,
    this.isCover = false,
  });

  String toSpeechText() => [
    header,
    if (subtitle.isNotEmpty) subtitle,
    for (final item in items) ...[item.question, item.answer],
  ].join('\n');

  factory SlidePageData.fromJson(Object? json) {
    final Map<String, Object?> data = _asObject(json, 'slide');
    final Object? itemsJson = data['items'];
    if (itemsJson is! List) {
      throw const FormatException('Slide "items" must be a list.');
    }
    final Object? isCoverJson = data['isCover'];
    if (isCoverJson is! bool) {
      throw const FormatException('Slide "isCover" must be a boolean.');
    }

    return SlidePageData(
      header: _requiredString(data, 'header', 'slide'),
      subtitle: _requiredString(data, 'subtitle', 'slide'),
      isCover: isCoverJson,
      items: itemsJson.map(StudyItem.fromJson).toList(growable: false),
    );
  }
}

class ChapterEntry {
  final String title;
  final int slideNumber;

  const ChapterEntry({required this.title, required this.slideNumber});

  factory ChapterEntry.fromJson(Object? json) {
    final Map<String, Object?> data = _asObject(json, 'chapter');
    final Object? slideNumber = data['slideNumber'];
    if (slideNumber is! int) {
      throw const FormatException('Chapter "slideNumber" must be an integer.');
    }
    return ChapterEntry(
      title: _requiredString(data, 'title', 'chapter'),
      slideNumber: slideNumber,
    );
  }
}

class SlideDeckData {
  final List<ChapterEntry> chapters;
  final List<SlidePageData> slides;

  const SlideDeckData({required this.chapters, required this.slides});

  String toPlainText() {
    final StringBuffer text = StringBuffer();
    // A counted loop gives each slide its one-based label in the export.
    for (int i = 0; i < slides.length; i++) {
      final SlidePageData slide = slides[i];
      if (i > 0) text.writeln();
      text.writeln('Slide ${i + 1}: ${slide.header}');
      if (slide.subtitle.isNotEmpty) {
        text.writeln(slide.subtitle);
      }
      for (final StudyItem item in slide.items) {
        text
          ..writeln()
          ..writeln('Question: ${item.question}')
          ..writeln('Answer: ${item.answer}');
      }
    }
    return text.toString();
  }

  factory SlideDeckData.fromJson(Object? json) {
    final Map<String, Object?> data = _asObject(json, 'slide deck');
    final Object? chaptersJson = data['chapters'];
    final Object? slidesJson = data['slides'];
    // `is!` guards reject invalid JSON before the values are used as lists.
    if (chaptersJson is! List || slidesJson is! List) {
      throw const FormatException(
        'Slide deck "chapters" and "slides" must be lists.',
      );
    }
    if (slidesJson.isEmpty) {
      throw const FormatException('Slide deck must contain at least one slide.');
    }

    return SlideDeckData(
      chapters: chaptersJson.map(ChapterEntry.fromJson).toList(growable: false),
      slides: slidesJson.map(SlidePageData.fromJson).toList(growable: false),
    );
  }

  static Future<SlideDeckData> load() async {
    final String source = await rootBundle.loadString('data/notes.json');
    return SlideDeckData.fromJson(jsonDecode(source));
  }
}

Map<String, Object?> _asObject(Object? value, String description) {
  if (value is Map<String, dynamic>) {
    return value;
  }
  throw FormatException('Expected $description to be a JSON object.');
}

String _requiredString(
  Map<String, Object?> data,
  String key,
  String description,
) {
  final Object? value = data[key];
  if (value is String) {
    return value;
  }
  throw FormatException('$description "$key" must be a string.');
}
