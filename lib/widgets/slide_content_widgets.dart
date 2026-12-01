import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/slide_deck_data.dart';
import '../theme/study_guide_colors.dart';

class SlideContentCard extends StatelessWidget {
  // A stateless widget receives immutable data and builds its UI from it.
  final SlidePageData slide;
  final VoidCallback? onReadAloud;
  final bool isReading;

  const SlideContentCard({
    super.key,
    required this.slide,
    this.onReadAloud,
    this.isReading = false,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isWideDesktop = constraints.maxWidth > 820;
        final double maxContainerWidth = isWideDesktop ? 1360 : 760;

        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxContainerWidth),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isWideDesktop ? 32 : 14,
                vertical: 16,
              ),
              child: Card(
                color: slide.isCover ? const Color(0xFF0F172A) : Colors.white,
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(isWideDesktop ? 32 : 20),
                  child: Column(
                    crossAxisAlignment: slide.isCover
                        ? CrossAxisAlignment.center
                        : CrossAxisAlignment.start,
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: IconButton(
                          tooltip: onReadAloud == null
                              ? 'Read aloud unavailable on this platform'
                              : isReading
                              ? 'Stop reading'
                              : 'Read slide aloud',
                          onPressed: onReadAloud,
                          icon: Icon(
                            isReading ? Icons.stop : Icons.volume_up,
                            color: slide.isCover
                                ? Colors.white
                                : StudyGuideColors.bodyText,
                          ),
                        ),
                      ),
                      Text(
                        slide.header,
                        textAlign: slide.isCover
                            ? TextAlign.center
                            : TextAlign.left,
                        style: GoogleFonts.pacifico(
                          color: StudyGuideColors.header,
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
                          textAlign: slide.isCover
                              ? TextAlign.center
                              : TextAlign.left,
                          style: TextStyle(
                            color: slide.isCover
                                ? Colors.white70
                                : StudyGuideColors.bodyText,
                            fontSize: isWideDesktop ? 16 : 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                      const Divider(height: 28, thickness: 1),
                      StudyItemGrid(
                        items: slide.items,
                        isCover: slide.isCover,
                        // Desktop gets two columns when there is enough content.
                        twoColumns: isWideDesktop && slide.items.length >= 2,
                      ),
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
}

class StudyItemGrid extends StatelessWidget {
  final List<StudyItem> items;
  final bool isCover;
  final bool twoColumns;

  const StudyItemGrid({
    super.key,
    required this.items,
    required this.isCover,
    this.twoColumns = false,
  });

  @override
  Widget build(BuildContext context) {
    // This decision keeps cards in one column on narrow screens.
    if (!twoColumns) {
      return Column(
        children: items
            .map((item) => StudyItemCard(item: item, isCover: isCover))
            .toList(growable: false),
      );
    }

    final List<Widget> rows = [];
    // Step by two to place each pair of study items on the same row.
    for (int i = 0; i < items.length; i += 2) {
      // The final item can have no partner when the list length is odd.
      final StudyItem? rightItem = i + 1 < items.length ? items[i + 1] : null;
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: StudyItemCard(item: items[i], isCover: isCover),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: rightItem != null
                    ? StudyItemCard(item: rightItem, isCover: isCover)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}

class StudyItemCard extends StatelessWidget {
  final StudyItem item;
  final bool isCover;

  const StudyItemCard({super.key, required this.item, this.isCover = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCover ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCover ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.question,
            style: const TextStyle(
              color: StudyGuideColors.question,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item.answer,
            style: TextStyle(
              color: isCover ? Colors.white : StudyGuideColors.bodyText,
              fontSize: 15,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
