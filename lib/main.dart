import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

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

class StudyItem {
  final String question;
  final String answer;

  const StudyItem({required this.question, required this.answer});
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
}

class ChapterEntry {
  final String title;
  final int slideNumber; // 1-based slide number

  const ChapterEntry({required this.title, required this.slideNumber});
}

class SlideDeckScreen extends StatefulWidget {
  const SlideDeckScreen({super.key});

  @override
  State<SlideDeckScreen> createState() => _SlideDeckScreenState();
}

class _SlideDeckScreenState extends State<SlideDeckScreen> {
  final PageController _pageController = PageController();
  final TextEditingController _jumpController = TextEditingController();
  int _currentIndex = 0;

  static const Color headerColor = Color(0xFFE09F3E);
  static const Color questionColor = Color(0xFF34A0A4);
  static const Color bodyTextColor = Color(0xFF001219);

  // Free online British Text-to-Speech service
  static final Uri _britishTtsUri =
      Uri.parse('https://www.narakeet.com/languages/british-accent-generator/');

  // Chapter shortcuts for the AppBar Table of Contents menu
  static const List<ChapterEntry> _chapters = [
    ChapterEntry(title: 'Cover Slide', slideNumber: 1),
    ChapterEntry(title: 'Table of Contents', slideNumber: 2),
    ChapterEntry(title: 'Part 1: Multi-Step Percent Problems', slideNumber: 3),
    ChapterEntry(title: 'Part 2: Proportions', slideNumber: 12),
    ChapterEntry(title: 'Part 3: Constant of Proportionality', slideNumber: 15),
    ChapterEntry(title: 'Part 4: Graphing & Real-World Problems', slideNumber: 20),
    ChapterEntry(title: 'Part 5: Converting Between Systems', slideNumber: 27),
  ];

  Future<void> _openBritishTts() async {
    if (!await launchUrl(_britishTtsUri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open British TTS link.')),
        );
      }
    }
  }

  void _jumpToSlideNumber(int oneBasedPage) {
    final int clampedIndex =
        (oneBasedPage - 1).clamp(0, _slides.length - 1);
    _pageController.animateToPage(
      clampedIndex,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _handleJumpSubmitted(String rawValue) {
    final int? parsed = int.tryParse(rawValue.trim());
    if (parsed == null || parsed < 1 || parsed > _slides.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Enter a slide number between 1 and ${_slides.length}.'),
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
            color: headerColor,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        content: const Text(
          'Exit the presentation or return to Slide 1?',
          style: TextStyle(color: bodyTextColor, fontSize: 15),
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
            leadingWidth: isDesktop ? 190 : 56,
            leading: PopupMenuButton<int>(
              tooltip: 'Table of Contents',
              onSelected: _jumpToSlideNumber,
              offset: const Offset(0, 48),
              itemBuilder: (context) => _chapters
                  .map(
                    (chapter) => PopupMenuItem<int>(
                      value: chapter.slideNumber,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              chapter.title,
                              style: const TextStyle(
                                color: bodyTextColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Text(
                            'Slide ${chapter.slideNumber}',
                            style: const TextStyle(
                              color: questionColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.menu_book, color: headerColor, size: 24),
                    if (isDesktop) ...[
                      const SizedBox(width: 8),
                      const Text(
                        'Chapters',
                        style: TextStyle(
                          color: bodyTextColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      const Icon(Icons.arrow_drop_down, color: bodyTextColor),
                    ],
                  ],
                ),
              ),
            ),
            centerTitle: true,
            title: Text(
              'Slide ${_currentIndex + 1} of ${_slides.length}',
              style: const TextStyle(
                color: bodyTextColor,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            actions: [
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
                      color: bodyTextColor,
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
                          color: questionColor,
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
                          color: questionColor,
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
                icon: const Icon(Icons.close, color: bodyTextColor, size: 28),
              ),
            ],
          ),
          body: PageView.builder(
            controller: _pageController,
            itemCount: _slides.length,
            onPageChanged: (index) => setState(() => _currentIndex = index),
            itemBuilder: (context, index) {
              final slide = _slides[index];
              return _buildResponsiveSlide(slide);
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
                      color: isFirst ? Colors.grey.shade300 : bodyTextColor,
                    ),
                  ),
                  InkWell(
                    onTap: _openBritishTts,
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.record_voice_over,
                            size: 18,
                            color: questionColor,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isDesktop
                                ? 'Read Aloud (Free British Voice Service)'
                                : 'British Voice TTS',
                            style: const TextStyle(
                              color: questionColor,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                              decorationColor: questionColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Next Slide',
                    onPressed: isLast ? null : _goForward,
                    icon: Icon(
                      Icons.arrow_forward,
                      size: 30,
                      color: isLast ? Colors.grey.shade300 : bodyTextColor,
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

  Widget _buildResponsiveSlide(SlidePageData slide) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isWideDesktop = constraints.maxWidth > 820;
        // Widen significantly on desktop monitors up to 1360px
        final double maxContainerWidth = isWideDesktop ? 1360 : 760;

        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxContainerWidth),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isWideDesktop ? 32.0 : 14.0,
                vertical: 16.0,
              ),
              child: Card(
                color: slide.isCover ? const Color(0xFF0F172A) : Colors.white,
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(isWideDesktop ? 32.0 : 20.0),
                  child: Column(
                    crossAxisAlignment: slide.isCover
                        ? CrossAxisAlignment.center
                        : CrossAxisAlignment.start,
                    children: [
                      Text(
                        slide.header,
                        textAlign:
                            slide.isCover ? TextAlign.center : TextAlign.left,
                        style: GoogleFonts.pacifico(
                          color: headerColor,
                          fontWeight: FontWeight.bold,
                          fontSize: slide.isCover
                              ? (isWideDesktop ? 38 : 30)
                              : (isWideDesktop ? 30 : 24),
                        ),
                      ),
                      if (slide.subtitle.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          slide.subtitle,
                          textAlign:
                              slide.isCover ? TextAlign.center : TextAlign.left,
                          style: TextStyle(
                            color:
                                slide.isCover ? Colors.white70 : bodyTextColor,
                            fontSize: isWideDesktop ? 16 : 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                      const Divider(height: 28, thickness: 1),
                      // 2-column grid on wide desktop screens when there are 2+ items
                      if (isWideDesktop && slide.items.length >= 2)
                        _buildTwoColumnItems(slide)
                      else
                        ...slide.items.map((item) => _buildItemBox(item, slide)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTwoColumnItems(SlidePageData slide) {
    final List<Widget> rows = [];
    for (int i = 0; i < slide.items.length; i += 2) {
      final StudyItem leftItem = slide.items[i];
      final StudyItem? rightItem =
          (i + 1 < slide.items.length) ? slide.items[i + 1] : null;

      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _buildItemBox(leftItem, slide)),
              const SizedBox(width: 18),
              Expanded(
                child: rightItem != null
                    ? _buildItemBox(rightItem, slide)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _buildItemBox(StudyItem item, SlidePageData slide) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16.0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: slide.isCover
            ? const Color(0xFF1E293B)
            : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: slide.isCover
              ? const Color(0xFF334155)
              : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.question,
            style: const TextStyle(
              color: questionColor,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item.answer,
            style: TextStyle(
              color: slide.isCover ? Colors.white : bodyTextColor,
              fontSize: 15,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  static const List<SlidePageData> _slides = [
    SlidePageData(
      isCover: true,
      header: 'Module 4: Complete Math Study Guide',
      subtitle:
          'Multi-Step Percent Problems • Proportions • Constant of Proportionality • Graphing • Unit Conversions',
      items: [
        StudyItem(
          question: 'What is included in this study guide?',
          answer:
              'Complete definitions, fill-in-the-blank answers, and step-by-step solutions for all 28 pages of Module 4 Guided Notes.',
        ),
        StudyItem(
          question: 'How do I navigate or listen aloud?',
          answer:
              'Use the Chapters menu on the top left, type any slide number on the top right, or tap the British Voice link below to have text read aloud.',
        ),
      ],
    ),
    SlidePageData(
      header: 'Table of Contents',
      subtitle: 'Overview of All 5 Module 4 Topics (Slides 3–31)',
      items: [
        StudyItem(
          question: 'Part 1: Multi-Step Percent Problems (Slides 3–11)',
          answer:
              'Vocabulary, Discounts, Markups, Tax/Tips, Order of Operations, Simple Interest, Percent Change, and Percent Error.',
        ),
        StudyItem(
          question: 'Part 2: Proportions (Slides 12–14)',
          answer:
              'Proportional Reasoning, Solving for Variables, Cross-Product Method, Similar Triangles, and Unit Rates.',
        ),
        StudyItem(
          question: 'Part 3: Constant of Proportionality (Slides 15–19)',
          answer:
              'Finding k = y/x, Writing Equations (y = kx), Tables, Graphs, Written Descriptions, and Creating Tables.',
        ),
        StudyItem(
          question: 'Part 4: Graphing & Real-World Problems (Slides 20–26)',
          answer:
              'Coordinate Plane Plotting, Graphing from Tables/Equations/Descriptions, Homework & Puppy Formula Problems, and Comparing Rates.',
        ),
        StudyItem(
          question: 'Part 5: Converting Between Systems (Slides 27–31)',
          answer:
              'Customary & Metric Conversion Chart, Conversion Ratios, Proportions, Multi-Step Conversions, and Currency Exchange.',
        ),
      ],
    ),
    SlidePageData(
      header: 'Multi-Step Percent Vocabulary',
      items: [
        StudyItem(
          question: 'Define percent error.',
          answer:
              'The difference between the estimated number and the actual number as a percentage of the actual value.',
        ),
        StudyItem(
          question: 'Define percent of change.',
          answer:
              'The difference between a final value and an initial value, expressed as a percentage of the initial value.',
        ),
        StudyItem(
          question: 'Define simple interest.',
          answer:
              'A method of computing interest where interest is computed from the original principal alone, no matter how much money has accrued so far.',
        ),
      ],
    ),
    SlidePageData(
      header: 'Understanding Percent Parts & Discounts',
      items: [
        StudyItem(
          question: 'Fill in the blank: What helps in solving percentage problems?',
          answer:
              'Understanding part and whole relationships (such as bar models or ratio tables) can help in solving percentage problems.',
        ),
        StudyItem(
          question: 'Fill in the blank: What is a discount?',
          answer:
              'A discount is part of the original amount or cost of the item.',
        ),
        StudyItem(
          question: 'Fill in the blank: Write the formulas for Part and Sale Price.',
          answer: 'Part = Percent × Whole\nSale price = Original Price − Discount',
        ),
        StudyItem(
          question: 'What is the discount on a \$49 sweatshirt at 25% off?',
          answer: '\$49 × 0.25 = \$12.25 discount.',
        ),
      ],
    ),
    SlidePageData(
      header: 'Finding Sale Price & Markups',
      items: [
        StudyItem(
          question:
              'If 25% is taken away as a discount, what percentage do you actually pay?',
          answer: '100% − 25% = 75% of the original price.',
        ),
        StudyItem(
          question: 'What is the new sale price of the \$49 sweatshirt?',
          answer: '\$49.00 − \$12.25 = \$36.75 (or \$49 × 0.75 = \$36.75).',
        ),
        StudyItem(
          question: 'Fill in the blank: Another term for a discount is a ____.',
          answer: 'Markdown (or price reduction).',
        ),
        StudyItem(
          question: 'Explain markup and selling price, then solve the \$150 TV (35% markup).',
          answer:
              'Markup is the amount added to a store\'s cost; Selling Price = Cost + Markup.\nMarkup = \$150 × 0.35 = \$52.50\nSelling Price = \$150 + \$52.50 = \$202.50',
        ),
      ],
    ),
    SlidePageData(
      header: 'Determining Tax, Tips, and Fees',
      items: [
        StudyItem(
          question: 'What is the total cost of a \$400 laptop with 7% sales tax?',
          answer: 'Tax = \$400 × 0.07 = \$28.00\nTotal Cost = \$400 + \$28 = \$428.00',
        ),
        StudyItem(
          question: 'What is the total cost of a \$42.17 dinner bill with an 18% tip?',
          answer:
              'Tip = \$42.17 × 0.18 = \$7.59\nTotal Cost = \$42.17 + \$7.59 = \$49.76',
        ),
        StudyItem(
          question:
              'Fill in the blank: How do percentages affect total cost?',
          answer:
              'You are using percentages to increase (markup, tax, tips, fees) or decrease (discount) the total cost.',
        ),
      ],
    ),
    SlidePageData(
      header: 'Original Price & Percent Markup',
      items: [
        StudyItem(
          question: 'Fill in the blank: How do you solve for original price?',
          answer:
              'Use a part-to-whole proportion or equation: Sale Price = (1 − Discount %) × Original Price.',
        ),
        StudyItem(
          question:
              'A skateboard sold for \$30 after a 40% discount. What was the original price?',
          answer:
              'You paid 60% (0.60) of the original price.\n\$30 ÷ 0.60 = \$50.00 original price.',
        ),
        StudyItem(
          question: 'Fill in the blank: Percent markup formula.',
          answer:
              'Find the ratio of whole-to-part (Selling Price ÷ Original Cost), then subtract 1.\nPercent markup = (Selling Price ÷ Original Cost) − 1',
        ),
        StudyItem(
          question:
              'Boots cost the store \$55 and sold for \$88. What is the percent markup?',
          answer: '(\$88 ÷ \$55) − 1 = 1.60 − 1 = 0.60 = 60% markup.',
        ),
      ],
    ),
    SlidePageData(
      header: 'Using the Total to Find the Tip',
      items: [
        StudyItem(
          question: 'How is a tax, tip, or fee calculated?',
          answer:
              'Multiply the original cost (subtotal) by the tax, tip, or fee rate written as a decimal: Amount = Original Cost × Rate.',
        ),
        StudyItem(
          question:
              'Pet grooming cost \$48, and Brandi paid \$57 total. What percentage of the total was for tip?',
          answer:
              'Tip Amount = \$57 − \$48 = \$9\nPercentage of the total (\$57): \$9 ÷ \$57 ≈ 0.1579 = 15.8% (Note: tip is 18.75% of the \$48 base price).',
        ),
      ],
    ),
    SlidePageData(
      header: 'Percentage and Order',
      items: [
        StudyItem(
          question: 'Fill in the blank: Does the order of discount and tax change the final price?',
          answer:
              'Additional costs (tax) and discounts are a percentage of the price, and because multiplication is commutative, the percentages can be applied in either order to get the exact same total.',
        ),
        StudyItem(
          question: 'Compare Discount-then-Tax vs. Tax-then-Discount for \$15 sunglasses (20% off, 7% tax).',
          answer:
              'Method 1 (Discount first): \$15 × 0.80 = \$12.00; \$12.00 × 1.07 = \$12.84.\nMethod 2 (Tax first): \$15 × 1.07 = \$16.05; \$16.05 × 0.80 = \$12.84.',
        ),
        StudyItem(
          question: 'Name business transactions that apply percentages.',
          answer:
              'Retail sales/discounts, wholesale markups, sales tax, restaurant tips, loan/credit card interest, and sales commissions.',
        ),
      ],
    ),
    SlidePageData(
      header: 'Simple Interest',
      items: [
        StudyItem(
          question: 'Fill in the blank: Money earned from investing over time is called ____.',
          answer: 'Interest (specifically simple interest when calculated only on principal).',
        ),
        StudyItem(
          question: 'Define the variables in the simple interest formula I = p × r × t.',
          answer:
              'I = Interest earned or owed\np = Principal (initial amount)\nr = Annual interest rate (as a decimal)\nt = Time (in years)',
        ),
        StudyItem(
          question: 'Arnold borrowed \$1,200 at 9% for 3 years. Find the interest (rate is 9%).',
          answer: 'I = \$1,200 × 0.09 × 3 = \$324.00 in interest.',
        ),
        StudyItem(
          question: 'Ren bought a \$680 phone and paid \$244.80 interest over 2 years. Find the rate.',
          answer: '244.80 = 680 × r × 2 → 244.80 = 1360r → r = 0.18 = 18%.',
        ),
        StudyItem(
          question: 'How do you write months in terms of years?',
          answer: 'Divide the number of months by 12 (e.g., 6 months = 6/12 = 0.5 years).',
        ),
      ],
    ),
    SlidePageData(
      header: 'Percent Increase, Decrease & Error',
      items: [
        StudyItem(
          question: 'Fill in the blank: Define percent of change, increase, and decrease.',
          answer:
              'Percent of change is the percentage that an amount increases or decreases.\nIncrease: Final value > initial value.\nDecrease: Final value < initial value.',
        ),
        StudyItem(
          question: 'Elaine\'s heart rate rose from 75 to 90 bpm, then cooled down to 81 bpm. Calculate both.',
          answer:
              'Percent Increase: (90 − 75) ÷ 75 = 15 ÷ 75 = 0.20 = 20% increase.\nPercent Decrease: (90 − 81) ÷ 90 = 9 ÷ 90 = 0.10 = 10% decrease.',
        ),
        StudyItem(
          question: 'Fill in the blank: A discount is a percent ____; a markup is a percent ____.',
          answer:
              'A discount is a percent decrease in the price; a markup is a percent increase in the cost.',
        ),
        StudyItem(
          question: 'Tressa estimated \$6 for gas, but it actually cost \$8. Find the percent error.',
          answer:
              'Percent Error = |Estimated − Actual| ÷ Actual × 100%\n|6 − 8| ÷ 8 = 2 ÷ 8 = 0.25 = 25% error.',
        ),
      ],
    ),
    SlidePageData(
      header: 'Proportions & Proportional Reasoning',
      items: [
        StudyItem(
          question: 'Define proportion and proportional relationships.',
          answer:
              'Proportion: An equation where two ratios are equal (a/b = c/d).\nProportional relationships: A collection of pairs of numbers in equivalent ratios.',
        ),
        StudyItem(
          question: 'Fill in the blank: Quantities written using equivalent ratios have a ____ relationship.',
          answer: 'Proportional relationship (e.g., 1/2 = 2/4 = 3/6).',
        ),
        StudyItem(
          question: 'Does the order of ratios in a proportion matter?',
          answer:
              'Yes—corresponding units must align in the same positions (both numerators or both denominators). Example: 1 meal / \$8.99 = 3 meals / x.',
        ),
        StudyItem(
          question: 'How much do 3 chicken sandwich meals cost at \$8.99 each?',
          answer: '1 / 8.99 = 3 / x → x = 3 × \$8.99 = \$26.97.',
        ),
      ],
    ),
    SlidePageData(
      header: 'Cross-Product Method',
      items: [
        StudyItem(
          question: 'Fill in the blank: Explain the cross-product property for a/b = c/d.',
          answer:
              'For the proportion a/b = c/d, the cross products a · d and b · c are equal (a · d = b · c).',
        ),
        StudyItem(
          question: 'Connor used 12 lemons for 2 gallons of lemonade. How many lemons for 5 gallons?',
          answer: '12 / 2 = x / 5 → 2x = 60 → x = 30 lemons (6 lemons per gallon).',
        ),
        StudyItem(
          question: 'If 2 gallons of paint cover 125 sq ft, how many sq ft do 5 gallons cover?',
          answer: '2 / 125 = 5 / x → 2x = 625 → x = 312.5 square feet.',
        ),
        StudyItem(
          question: 'When can the cross-product method be used?',
          answer:
              'Whenever two ratios are set equal to each other in a proportion (a/b = c/d, where b ≠ 0 and d ≠ 0).',
        ),
      ],
    ),
    SlidePageData(
      header: 'Solving Proportions in the Real World',
      items: [
        StudyItem(
          question: 'A hot air balloon rose 950 ft in 2 min. How high in 5 min, and in yards?',
          answer:
              '950 / 2 = x / 5 → 2x = 4,750 → x = 2,375 feet.\nIn yards: 2,375 ÷ 3 = 791.67 ≈ 792 yards.',
        ),
        StudyItem(
          question: 'Similar triangles have bases 13 ft and 6.5 ft, and smaller height 2 ft. Find x.',
          answer:
              '13 / 6.5 = x / 2 → 2 = x / 2 → x = 4 feet (if height is 5 ft, 5 − 2 = 3 feet smaller).',
        ),
        StudyItem(
          question: 'Sweetness Candy Store charges \$7.50 for 1.5 lbs (\$10 for 2 lbs). Cost for 4.5 lbs?',
          answer:
              'Unit price = \$10 ÷ 2 = \$5.00 per pound.\nCost for 4.5 lbs = 4.5 × \$5.00 = \$22.50.',
        ),
      ],
    ),
    SlidePageData(
      header: 'Constant of Proportionality',
      items: [
        StudyItem(
          question: 'Define constant of proportionality.',
          answer:
              'The constant value (k) of the ratio of two proportional quantities (y/x).',
        ),
        StudyItem(
          question: 'Fill in the blank: Write the equation for k and define k, y, and x.',
          answer:
              'k = y / x\n• k represents the constant of proportionality\n• y represents the dependent variable (y-coordinate)\n• x represents the independent variable (x-coordinate)',
        ),
        StudyItem(
          question: 'List the 3 steps to calculate the constant of proportionality.',
          answer:
              'Step 1: Identify x (independent) and y (dependent).\nStep 2: Substitute a pair of values into k = y / x.\nStep 3: Simplify the ratio to find k.',
        ),
      ],
    ),
    SlidePageData(
      header: 'Equation of a Proportional Relationship',
      items: [
        StudyItem(
          question: 'What is the equation of a proportional relationship?',
          answer: 'y = kx',
        ),
        StudyItem(
          question: 'List the steps to write an equation from a table.',
          answer:
              'Step 1: Choose an ordered pair (x, y) from the table and compute k = y / x.\nStep 2: Substitute the value of k into the equation y = kx.',
        ),
      ],
    ),
    SlidePageData(
      header: 'Graphs & Written Descriptions to Equations',
      items: [
        StudyItem(
          question: 'Fill in the blank: Which axis holds independent vs. dependent values?',
          answer:
              'The horizontal axis (x-axis) contains the independent values and the vertical axis (y-axis) contains the dependent values.',
        ),
        StudyItem(
          question: 'How do you write an equation from a graph?',
          answer:
              'Step 1: Find a clear point (x, y) on the line and calculate k = y / x.\nStep 2: Write the equation in the form y = kx.',
        ),
        StudyItem(
          question: 'Kenya rents an e-bike for \$5.50 per hour. Write the equation.',
          answer: 'Step 1: k = 5.50.\nStep 2: y = 5.50x (or c = 5.50h).',
        ),
        StudyItem(
          question: 'g and h are proportional; when g = 2, h = 6. Write the equation.',
          answer: 'Step 1: k = h / g = 6 / 2 = 3.\nStep 2: h = 3g.',
        ),
      ],
    ),
    SlidePageData(
      header: 'Writing a Description from an Equation',
      items: [
        StudyItem(
          question: 'What are the 3 steps to write a description from an equation?',
          answer:
              'Step 1: Identify the independent (x) and dependent (y) variables.\nStep 2: Identify the constant of proportionality k.\nStep 3: State that for every 1 unit of x, there are k units of y.',
        ),
        StudyItem(
          question: 'Write a description for punch equation y = 2x (x = lemon-lime soda, y = cranberry juice).',
          answer:
              'The relationship between cups of lemon-lime soda and cups of cranberry juice is proportional. For every 1 cup of lemon-lime soda, there are 2 cups of cranberry juice.',
        ),
      ],
    ),
    SlidePageData(
      header: 'Creating a Table from an Equation',
      items: [
        StudyItem(
          question: 'What are the 4 steps to create a table from an equation?',
          answer:
              'Step 1: Set up a two-column table for x and y.\nStep 2: Choose input values for x (e.g., 1, 2, 3, 4).\nStep 3: Substitute each x into y = kx to compute y.\nStep 4: Record each (x, y) pair in the table.',
        ),
        StudyItem(
          question: 'Create a table for Gunnar\'s videos: v = 25.5h (h = hours, v = videos).',
          answer:
              'h = 1 hr → v = 25.5 videos\nh = 2 hrs → v = 51 videos\nh = 3 hrs → v = 76.5 videos\nh = 4 hrs → v = 102 videos',
        ),
      ],
    ),
    SlidePageData(
      header: 'Graphing Proportional Relationships',
      items: [
        StudyItem(
          question: 'Define dependent variable and independent variable.',
          answer:
              'Dependent variable (y): A variable whose value depends on another variable.\nIndependent variable (x): A variable whose value does not depend on another variable.',
        ),
        StudyItem(
          question: 'Fill in the blank: The graph of a proportional relationship is a ____ that goes through the ____.',
          answer: 'A straight line that goes through the origin (0, 0).',
        ),
        StudyItem(
          question: 'List the 3 steps to graph a proportional relationship.',
          answer:
              'Step 1: Identify at least two ordered pairs (including (0, 0)).\nStep 2: Plot the points on the coordinate plane.\nStep 3: Draw a straight line through the points.',
        ),
      ],
    ),
    SlidePageData(
      header: 'Graphing from Tables, Equations & Descriptions',
      items: [
        StudyItem(
          question: 'How do you plot a point (x, y) on the coordinate plane?',
          answer:
              'Step 1: Start at the origin (0, 0).\nStep 2: Move x units horizontally (right if positive, left if negative).\nStep 3: Move y units vertically (up if positive, down if negative) and plot the dot.',
        ),
        StudyItem(
          question: 'Graph b = 7a.',
          answer:
              'Plot (0, 0), (1, 7), and (2, 14) with a on the horizontal axis and b on the vertical axis, then connect with a straight line.',
        ),
        StudyItem(
          question: 'c is proportional to j; if j = 4, c = −8. How do you graph it?',
          answer:
              'k = −8 / 4 = −2, so c = −2j. Plot (0, 0), (2, −4), and (4, −8) and draw a straight line.',
        ),
      ],
    ),
    SlidePageData(
      header: 'Graphing in Real-World Contexts',
      items: [
        StudyItem(
          question: 'Book fair table: 25 books = \$12.50 profit; 33 books = \$16.50 profit. Describe the graph.',
          answer:
              'Unit rate k = \$12.50 ÷ 25 = \$0.50 per book (p = 0.50b). Plot (0, 0), (25, 12.50), and (33, 16.50) and draw a ray from the origin.',
        ),
        StudyItem(
          question: 'Swimming pool equation g = 6.2f (f = cubic feet, g = gallons). Describe the graph.',
          answer:
              'Plot (0, 0), (1, 6.2), (2, 12.4), (3, 18.6), (4, 24.8), (5, 31.0) and connect with a straight line.',
        ),
        StudyItem(
          question: 'A game earns \$1 for every 25 ad views. Write the equation and points to graph.',
          answer:
              'Equation: y = (1/25)x or y = 0.04x. Plot (0, 0), (25, 1), (50, 2), (75, 3), (100, 4).',
        ),
      ],
    ),
    SlidePageData(
      header: 'Solving Real-World Problems by Graphing',
      items: [
        StudyItem(
          question: 'How do you solve proportional problems by graphing?',
          answer:
              'Step 1: Plot known ordered pairs and (0, 0).\nStep 2: Draw a straight line through the points.\nStep 3: Locate the target x-value on the line to read its y-value.',
        ),
        StudyItem(
          question: 'Fabi completes 8 math problems in 22 minutes. How long for 12 problems?',
          answer:
              'Unit rate = 22 ÷ 8 = 2.75 minutes per problem.\nFor 12 problems: 12 × 2.75 = 33 minutes.',
        ),
      ],
    ),
    SlidePageData(
      header: 'Puppy Formula Table & Hurricane Rain',
      items: [
        StudyItem(
          question: 'Complete the puppy formula table: 3 feedings = 37.5 mL; 5 feedings = 62.5 mL. Find 8 and 9.',
          answer:
              'Unit rate = 37.5 ÷ 3 = 12.5 mL per feeding.\n• 8 feedings = 8 × 12.5 = 100 mL\n• 9 feedings = 9 × 12.5 = 112.5 mL',
        ),
        StudyItem(
          question: 'Hurricane rain averages 0.7 inches in 4 hours. How much rain in 13 hours?',
          answer:
              'Step 1: k = 0.7 ÷ 4 = 0.175 in/hr.\nStep 2: r = 0.175h.\nStep 3: r = 0.175 × 13 = 2.275 inches of rain.',
        ),
      ],
    ),
    SlidePageData(
      header: 'Comparing Proportional Relationships',
      items: [
        StudyItem(
          question: 'How do you compare two proportional relationships?',
          answer:
              'Step 1: Find the unit rate (k = y / x) for each option.\nStep 2: Compare the unit rates to see which is lower or higher.',
        ),
        StudyItem(
          question: 'Robertson Farm: 5 lbs blueberries for \$17.50. Vincent Farm: 7 lbs for \$22.75. Which is better?',
          answer:
              'Robertson: \$17.50 ÷ 5 = \$3.50/lb.\nVincent: \$22.75 ÷ 7 = \$3.25/lb.\nVincent Blueberry Farm is the better deal by \$0.25 per pound.',
        ),
      ],
    ),
    SlidePageData(
      header: 'Comparing Canoe Rentals',
      items: [
        StudyItem(
          question: 'Compare Canoe Action (y = 12x), Canoe Outfitters (\$42 for 3 hrs), and Canoe Shack (\$53 for 5 hrs) for 8 hours.',
          answer:
              '• Canoe Action: \$12.00/hr → 8 × \$12 = \$96.00\n• Canoe Outfitters: \$42 ÷ 3 = \$14.00/hr → 8 × \$14 = \$112.00\n• Canoe Shack: \$53 ÷ 5 = \$10.60/hr → 8 × \$10.60 = \$84.80\nLeast expensive: Canoe Shack at \$84.80 for 8 hours.',
        ),
      ],
    ),
    SlidePageData(
      header: 'Converting Between Systems: Vocabulary & Chart',
      items: [
        StudyItem(
          question: 'Define conversion ratio, customary units, and metric units.',
          answer:
              'Conversion ratio: Formula/fraction to convert a measurement in one unit to another.\nCustomary units: U.S. units (inches, feet, yards, miles, ounces, pounds, cups, gallons).\nMetric units: Base-10 world units (cm, m, km, mg, g, kg, mL, L).',
        ),
        StudyItem(
          question: 'Key Conversion Factors Reference',
          answer:
              '1 in = 2.54 cm | 1 ft = 0.305 m | 1 m = 3.28 ft | 1 mi = 1.61 km | 1 km = 0.62 mi\n1 cup = 0.24 L | 1 L = 4.23 cups | 1 gal = 3.785 L | 1 oz = 28.35 g | 1 lb = 0.454 kg | 1 kg = 2.204 lbs',
        ),
      ],
    ),
    SlidePageData(
      header: 'Using Conversion Ratios',
      items: [
        StudyItem(
          question: 'Fill in the blank: How does a conversion ratio work?',
          answer:
              'A conversion ratio is multiplied by the given unit in a problem to convert it to the unknown unit.',
        ),
        StudyItem(
          question: 'Converting 10 miles to km: put miles in denominator or numerator?',
          answer:
              'Put the units you are converting FROM (miles) in the denominator and the units you are converting TO (kilometers) in the numerator: 10 miles × (1.61 km / 1 mile) = 16.1 km.',
        ),
        StudyItem(
          question: 'Convert 2.5 liters to cups.',
          answer: '2.5 L × (4.23 cups / 1 L) = 10.575 cups.',
        ),
      ],
    ),
    SlidePageData(
      header: 'Converting Using Proportions',
      items: [
        StudyItem(
          question: 'Convert 25 kilograms to pounds using a proportion.',
          answer: '2.204 lbs / 1 kg = x lbs / 25 kg → x = 25 × 2.204 = 55.1 pounds.',
        ),
        StudyItem(
          question: 'Fill in the blank: Compare conversion ratios vs. proportions.',
          answer:
              'With conversion ratios, the two ratios are multiplied together so common units simplify to 1.\nWith proportions, the units in the numerator and denominator should be the same for both ratios, separated by an equals (=) sign.',
        ),
        StudyItem(
          question: 'If a plant grew 2 feet, how many centimeters did it grow?',
          answer: '2 ft × (12 in / 1 ft) × (2.54 cm / 1 in) = 24 × 2.54 = 60.96 cm.',
        ),
      ],
    ),
    SlidePageData(
      header: 'Multi-Step & Real-World Conversions',
      items: [
        StudyItem(
          question: 'Fitness watch shows 5,650 meters. Convert meters → feet → miles.',
          answer:
              '5,650 m × (3.28 ft / 1 m) = 18,532 ft\n18,532 ft ÷ 5,280 ft/mi ≈ 3.51 miles.',
        ),
        StudyItem(
          question: 'Friends live 9,277 km apart. How many miles apart are they?',
          answer: '9,277 km × 0.62 mi/km = 5,751.74 miles.',
        ),
        StudyItem(
          question: 'Max 12 tablets/day at 0.325 g each. What is the max in ounces?',
          answer:
              '12 × 0.325 g = 3.9 g\n3.9 g × 0.0352 oz/g = 0.13728 oz (≈ 0.14 oz).',
        ),
        StudyItem(
          question: 'Room measures 36 ft by 38 ft. Flooring costs \$42 per sq meter. Find total cost.',
          answer:
              'Dimensions in meters: (36 × 0.305) = 10.98 m; (38 × 0.305) = 11.59 m.\nArea = 10.98 × 11.59 = 127.2582 m².\nCost = 127.2582 × \$42 = \$5,344.84.',
        ),
      ],
    ),
    SlidePageData(
      header: 'Conversions with Money',
      items: [
        StudyItem(
          question: 'Convert \$150 USD to Japanese yen if 1 U.S. dollar = 110 Japanese yen.',
          answer:
              '\$150 × (110 yen / 1 dollar) = 16,500 Japanese yen.',
        ),
      ],
    ),
  ];
}
