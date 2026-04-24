import 'package:flutter/material.dart';
import '../models/hadith_item.dart';
import '../utils/constants.dart';
import 'highlight_text.dart';
import 'package:google_fonts/google_fonts.dart';

class HadithCard extends StatelessWidget {
  final HadithItem hadith;
  final bool isFavorite;
  final String selectedLanguage;
  final String searchQuery;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggle;

  const HadithCard({
    super.key,
    required this.hadith,
    required this.isFavorite,
    required this.selectedLanguage,
    required this.searchQuery,
    required this.onTap,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    final displayText = selectedLanguage == 'en'
        ? hadith.hadithEnglish
        : hadith.hadithUrdu;
    final narrator = selectedLanguage == 'en'
        ? hadith.englishNarrator
        : hadith.urduNarrator;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(cardRadius),
          child: Container(
            padding: const EdgeInsets.all(defaultPadding),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[200]!, width: 1),
              color: Colors.white,
              borderRadius: BorderRadius.circular(cardRadius),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 12),
                _buildArabicText(),
                const SizedBox(height: 10),
                HighlightText(
                  text: displayText,
                  highlight: searchQuery,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: lightText,
                  ),
                  maxLines: 2,
                ),
                if (narrator.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    '— $narrator',
                    style: TextStyle(
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Divider(color: Colors.grey[200], height: 1),
                const SizedBox(height: 8),
                _buildFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: primaryRed.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              hadith.hadithNumber,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: primaryRed,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                hadith.bookName,
                style: TextStyle(fontSize: 11, color: Colors.grey[500]),
              ),
              const SizedBox(height: 2),
              Text(
                selectedLanguage == 'en'
                    ? hadith.chapterEnglish
                    : hadith.chapterUrdu,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: primaryRed,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: hadith.status == 'sahih'
                ? Colors.green.withOpacity(0.1)
                : Colors.orange.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.verified_rounded,
                size: 12,
                color: hadith.status == 'sahih' ? Colors.green : Colors.orange,
              ),
              const SizedBox(width: 4),
              Text(
                hadith.status.toUpperCase(),
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: hadith.status == 'sahih'
                      ? Colors.green
                      : Colors.orange,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildArabicText() {
    return Text(
      hadith.hadithArabic,
      style: GoogleFonts.notoSans(
        fontSize: 18,

        height: 1.4,
        color: Color(0xFF3E2723),
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(Icons.bookmark_border, size: 14, color: Colors.grey[400]),
            const SizedBox(width: 4),
            Text(
              'Hadith #${hadith.hadithNumber}',
              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
            ),
          ],
        ),
        Row(
          children: [
            IconButton(
              icon: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                size: 18,
                color: isFavorite ? primaryRed : Colors.grey[400],
              ),
              onPressed: onFavoriteToggle,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: primaryRed.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.arrow_forward_rounded,
                size: 14,
                color: primaryRed,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
