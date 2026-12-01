import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_fonts/google_fonts.dart';

import 'models/slide_deck_data.dart';
import 'theme/study_guide_colors.dart';
import 'widgets/slide_content_widgets.dart';

void main() {
  runApp(const Mod4StudyGuideApp());
}

class Mod4StudyGuideApp extends StatelessWidget {
  const Mod4StudyGuideApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Module 4 Study Guide',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      ),
      home: const SlideDeckScreen(),
    );
  }
}

class SlideDeckScreen extends StatefulWidget {
  const SlideDeckScreen({super.key});

  @override
  State<SlideDeckScreen> createState() => _SlideDeckScreenState();
}

class _SlideDeckScreenState extends State<SlideDeckScreen> {
  // `final` controllers keep the same objects; `late` data arrives after loading.
  final PageController _pageController = PageController();
  final TextEditingController _jumpController = TextEditingController();
  final FlutterTts _flutterTts = FlutterTts();
  int _currentIndex = 0;
  late SlideDeckData _slideDeck;
  bool _isLoadingSlides = true;
  bool _isReading = false;
  // `Object?` is nullable, so it can store an error or remain null on success.
  Object? _slidesError;

  double _speechRate = 0.5;
  double _pitch = 1.0;
  double _volume = 1.0;
  Map<String, String>? _selectedVoice;
  List<Map<String, String>> _availableVoices = [];

  List<SlidePageData> get _slides => _slideDeck.slides;
  List<ChapterEntry> get _chapters => _slideDeck.chapters;

  @override
  void initState() {
    super.initState();
    _loadSlideDeck();
    _initializeTts();
  }

  Future<void> _initializeTts() async {
    try {
      print('Initializing TTS...');
      
      _flutterTts.setCompletionHandler(() {
        print('TTS completion');
        if (mounted) {
          setState(() => _isReading = false);
        }
      });
      
      _flutterTts.setErrorHandler((msg) {
        print('TTS Error: $msg');
        if (mounted) {
          setState(() => _isReading = false);
        }
      });

      // Force initialization on web by calling any method
      await Future.delayed(const Duration(milliseconds: 500));
      
      print('Getting voices...');
      final voices = await _flutterTts.getVoices;
      print('Got voices: $voices (type: ${voices.runtimeType})');
      
      if (mounted && voices != null) {
        final voicesList = voices is List ? voices : (voices as Iterable).toList();
        print('Voices list length: ${voicesList.length}');
        
        if (voicesList.isNotEmpty) {
          final voiceList = voicesList.map((v) {
            if (v is Map) {
              return {
                'name': (v['name'] ?? '').toString(),
                'locale': (v['locale'] ?? '').toString(),
              };
            }
            return {'name': v.toString(), 'locale': 'unknown'};
          }).toList();
          
          setState(() {
            _availableVoices = voiceList.cast<Map<String, String>>();
            if (_availableVoices.isNotEmpty) {
              _selectedVoice = _availableVoices.first;
              print('TTS initialized with ${_availableVoices.length} voices');
              print('First voice: $_selectedVoice');
            }
          });
        } else {
          print('Voices list is empty');
        }
      } else {
        print('No voices available (voices=$voices)');
      }
    } catch (e, st) {
      print('TTS initialization error: $e');
      print('Stack trace: $st');
    }
  }

  // `Future<void>` describes async work that completes without returning a value.
  Future<void> _loadSlideDeck() async {
    try {
      final SlideDeckData deck = await SlideDeckData.load();
      // Check `mounted` before changing state; loading may finish after disposal.
      if (!mounted) return;
      setState(() {
        _slideDeck = deck;
        _isLoadingSlides = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _slidesError = error;
        _isLoadingSlides = false;
      });
    }
  }

  Future<void> _toggleReadAloud() async {
    if (_isReading) {
      print('Stopping TTS');
      await _flutterTts.stop();
      if (mounted) {
        setState(() => _isReading = false);
      }
      return;
    }

    final slide = _slides[_currentIndex];
    final text = slide.toSpeechText();

    try {
      print('=== Starting TTS ===');
      print('Text: ${text.substring(0, math.min(50, text.length))}...');
      
      if (_selectedVoice != null) {
        print('Setting voice: $_selectedVoice');
        await _flutterTts.setVoice(_selectedVoice!);
      } else {
        print('Warning: No voice selected');
      }
      
      print('Setting speech rate to: $_speechRate');
      await _flutterTts.setSpeechRate(_speechRate);
      
      print('Setting pitch to: $_pitch');
      await _flutterTts.setPitch(_pitch);
      
      print('Setting volume to: $_volume');
      await _flutterTts.setVolume(_volume);

      if (mounted) {
        setState(() => _isReading = true);
      }
      
      print('Calling speak() with ${text.length} characters');
      final result = await _flutterTts.speak(text);
      print('Speak result: $result (type: ${result.runtimeType})');
      
      if (result == 0 || result == null) {
        print('Warning: Speak may have failed (result=$result)');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Text-to-speech failed to start. Try refreshing the page.')),
          );
          setState(() => _isReading = false);
        }
      }
    } catch (e, st) {
      print('=== Error during TTS ===');
      print('Error: $e');
      print('Stack trace: $st');
      if (mounted) {
        setState(() => _isReading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not read slide: $e')),
        );
      }
    }
  }

  void _showTtsSettings() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Text-to-Speech Settings',
          style: GoogleFonts.pacifico(
            color: StudyGuideColors.header,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_availableVoices.isNotEmpty) ...[
                const Text(
                  'Voice:',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: StudyGuideColors.bodyText,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButton<Map<String, String>>(
                  value: _selectedVoice,
                  isExpanded: true,
                  items: _availableVoices.map((voice) {
                    return DropdownMenuItem(
                      value: voice,
                      child: Text(
                        '${voice['name']} (${voice['locale']})',
                        style: const TextStyle(fontSize: 13),
                      ),
                    );
                  }).toList(),
                  onChanged: (voice) {
                    if (voice != null) {
                      setState(() => _selectedVoice = voice);
                      Navigator.of(ctx).pop();
                      _showTtsSettings();
                    }
                  },
                ),
                const SizedBox(height: 16),
              ],
              const Text(
                'Speed:',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: StudyGuideColors.bodyText,
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Slider(
                      value: _speechRate,
                      min: 0.0,
                      max: 1.0,
                      divisions: 10,
                      label: '${(_speechRate * 100).toStringAsFixed(0)}%',
                      onChanged: (value) {
                        setState(() => _speechRate = value);
                      },
                    ),
                  ),
                  Text(
                    '${(_speechRate * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Pitch:',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: StudyGuideColors.bodyText,
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Slider(
                      value: _pitch,
                      min: 0.5,
                      max: 2.0,
                      divisions: 15,
                      label: _pitch.toStringAsFixed(1),
                      onChanged: (value) {
                        setState(() => _pitch = value);
                      },
                    ),
                  ),
                  Text(
                    _pitch.toStringAsFixed(1),
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Volume:',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: StudyGuideColors.bodyText,
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Slider(
                      value: _volume,
                      min: 0.0,
                      max: 1.0,
                      divisions: 10,
                      label: '${(_volume * 100).toStringAsFixed(0)}%',
                      onChanged: (value) {
                        setState(() => _volume = value);
                      },
                    ),
                  ),
                  Text(
                    '${(_volume * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _downloadSlideDeck() async {
    try {
      final String? savedPath = await FileSaver.instance.saveAs(
        name: 'module_4_study_guide',
        bytes: Uint8List.fromList(utf8.encode(_slideDeck.toPlainText())),
        fileExtension: 'txt',
        mimeType: MimeType.text,
        dialogTitle: 'Download Study Guide Text',
      );
      // The nullable path is null when the user cancels the save dialog.
      if (!mounted || savedPath == null) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Study guide saved to $savedPath')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save study guide: $error')),
      );
    }
  }

  void _jumpToSlideNumber(int oneBasedPage) {
    final int clampedIndex = (oneBasedPage - 1).clamp(0, _slides.length - 1);
    _pageController.animateToPage(
      clampedIndex,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _handleJumpSubmitted(String rawValue) {
    // `tryParse` returns null for invalid input; the guard handles both cases.
    final int? parsed = int.tryParse(rawValue.trim());
    if (parsed == null || parsed < 1 || parsed > _slides.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Enter a slide number between 1 and ${_slides.length}.',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }
    _jumpToSlideNumber(parsed);
    _jumpController.clear();
    FocusScope.of(context).unfocus();
  }

  void _goBack() {
    if (_currentIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      );
    }
  }

  void _goForward() {
    if (_currentIndex < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      );
    }
  }

  void _handleClose() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Close Study Guide?',
          style: GoogleFonts.pacifico(
            color: StudyGuideColors.header,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        content: const Text(
          'Exit the presentation or return to Slide 1?',
          style: TextStyle(color: StudyGuideColors.bodyText, fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _pageController.jumpToPage(0);
            },
            child: const Text('Restart (Slide 1)'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              SystemNavigator.pop();
            },
            child: const Text('Exit App'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _jumpController.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // These decisions show loading, error, or the interactive slide deck.
    if (_isLoadingSlides) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_slidesError != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Unable to load slide content: $_slidesError'),
          ),
        ),
      );
    }

    final bool isFirst = _currentIndex == 0;
    final bool isLast = _currentIndex == _slides.length - 1;
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth > 800;

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.arrowLeft): _goBack,
        const SingleActivator(LogicalKeyboardKey.arrowRight): _goForward,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 1,
            leadingWidth: isDesktop ? 194 : 56,
            leading: PopupMenuButton<int>(
              tooltip: 'Table of Contents',
              onSelected: (value) {
                _jumpToSlideNumber(value);
              },
              offset: const Offset(0, 48),
              itemBuilder: (context) => [
                ..._chapters.map(
                  (chapter) => PopupMenuItem<int>(
                    value: chapter.slideNumber,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            chapter.title,
                            style: const TextStyle(
                              color: StudyGuideColors.bodyText,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          'Slide ${chapter.slideNumber}',
                          style: const TextStyle(
                            color: StudyGuideColors.question,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.menu_book,
                      color: StudyGuideColors.header,
                      size: 24,
                    ),
                    if (isDesktop) ...[
                      const SizedBox(width: 8),
                      const Text(
                        'Chapters',
                        style: TextStyle(
                          color: StudyGuideColors.bodyText,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      const Icon(
                        Icons.arrow_drop_down,
                        color: StudyGuideColors.bodyText,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            centerTitle: true,
            title: Text(
              'Slide ${_currentIndex + 1} of ${_slides.length}',
              style: const TextStyle(
                color: StudyGuideColors.bodyText,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            actions: [
              if (_availableVoices.isNotEmpty)
                IconButton(
                  tooltip: 'Text-to-Speech Settings',
                  onPressed: _showTtsSettings,
                  icon: const Icon(
                    Icons.settings,
                    color: StudyGuideColors.bodyText,
                    size: 24,
                  ),
                ),
              // Right-side "Jump to Page" input field
              Center(
                child: Container(
                  width: isDesktop ? 125 : 88,
                  height: 36,
                  margin: const EdgeInsets.only(right: 6),
                  child: TextField(
                    controller: _jumpController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.go,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(2),
                    ],
                    onSubmitted: _handleJumpSubmitted,
                    style: const TextStyle(
                      color: StudyGuideColors.bodyText,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      hintText: isDesktop ? 'Go to page...' : 'Page #',
                      hintStyle: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 12,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 0,
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF1F5F9),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(
                          color: StudyGuideColors.question,
                          width: 1.5,
                        ),
                      ),
                      suffixIcon: IconButton(
                        tooltip: 'Jump to page',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 28),
                        icon: const Icon(
                          Icons.subdirectory_arrow_left,
                          size: 16,
                          color: StudyGuideColors.question,
                        ),
                        onPressed: () =>
                            _handleJumpSubmitted(_jumpController.text),
                      ),
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Close',
                onPressed: _handleClose,
                icon: const Icon(
                  Icons.close,
                  color: StudyGuideColors.bodyText,
                  size: 28,
                ),
              ),
            ],
          ),
          body: PageView.builder(
            controller: _pageController,
            itemCount: _slides.length,
            onPageChanged: (index) => setState(() => _currentIndex = index),
            itemBuilder: (context, index) {
              // Builders create each slide only when the PageView needs it.
              final slide = _slides[index];
              return SlideContentCard(
                slide: slide,
                onReadAloud: _availableVoices.isNotEmpty ? _toggleReadAloud : null,
                isReading: _isReading,
              );
            },
          ),
          bottomNavigationBar: SafeArea(
            child: Container(
              height: 64,
              padding: EdgeInsets.symmetric(horizontal: isDesktop ? 48 : 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    tooltip: 'Previous Slide',
                    onPressed: isFirst ? null : _goBack,
                    icon: Icon(
                      Icons.arrow_back,
                      size: 30,
                      color: isFirst
                          ? Colors.grey.shade300
                          : StudyGuideColors.bodyText,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _downloadSlideDeck,
                    icon: const Icon(Icons.download),
                    label: Text(
                      isDesktop ? 'Download All Notes (.txt)' : 'Download .txt',
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: StudyGuideColors.question,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Next Slide',
                    onPressed: isLast ? null : _goForward,
                    icon: Icon(
                      Icons.arrow_forward,
                      size: 30,
                      color: isLast
                          ? Colors.grey.shade300
                          : StudyGuideColors.bodyText,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
