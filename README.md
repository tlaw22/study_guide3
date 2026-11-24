# 7th Grade Math Slideshow

This Flutter app presents a study guide as navigable slides.

## App content

Slide and chapter text is stored in [`data/notes.json`](data/notes.json). The
data model loads and validates the JSON in
[`lib/models/slide_deck_data.dart`](lib/models/slide_deck_data.dart), and the
reusable slide widgets are in
[`lib/widgets/slide_content_widgets.dart`](lib/widgets/slide_content_widgets.dart).

## Dart mini-tutorials

### Variables

A variable gives a name to a value. Dart can infer a variable's type with `var`,
or you can write the type explicitly:

```dart
var studentName = 'Maya'; // Inferred as String
int slideNumber = 3;
double score = 9.5;
bool isFinished = false;
```

Use `final` when a variable should be assigned once at runtime, and `const` for
a value known at compile time:

```dart
final currentSlide = 3;
const slidesPerChapter = 5;
```

### Data types

Common Dart types include `String` (text), `int` (whole numbers), `double`
(decimal numbers), and `bool` (`true` or `false`). Collections group values:

```dart
List<String> chapterTitles = ['Percents', 'Proportions'];
Map<String, int> slideByTitle = {'Percents': 3, 'Proportions': 12};
```

Use a type that describes the values a variable should hold. For example,
`List<String>` is a list of strings, while `Map<String, int>` maps string keys
to integer values.

### Decisions

Use `if`, `else if`, and `else` to choose which code runs:

```dart
double score = 9.5;
if (score >= 9) {
  print('Excellent');
} else if (score >= 6) {
  print('Keep practicing');
} else {
  print('Review the lesson');
}
```

A conditional expression is a compact choice between two values:

```dart
const bool isFinished = false;
final message = isFinished ? 'Done' : 'Keep going';
```

### Loops

Use a `for` loop when you need an index, such as numbering slides:

```dart
for (int index = 0; index < chapterTitles.length; index++) {
  print('${index + 1}: ${chapterTitles[index]}');
}
```

Use a `for-in` loop when you need each value but not its index:

```dart
for (final title in chapterTitles) {
  print(title);
}
```

## Null safety when passing variables

Dart variables are non-null by default. A `String` must contain text, while a
`String?` may contain text or `null`. A function that accepts `String` cannot
be passed a nullable value until you check it:

```dart
void greet(String name) {
  print('Hello, $name');
}

String? nickname;
if (nickname != null) {
  greet(nickname); // The check promotes nickname to a non-null String here.
}
```

Use `?.` to access a value only when it is not null, and `??` to provide a
default. Avoid `!` unless you can guarantee the value is not null; it throws at
runtime if that guarantee is wrong.
