import 'package:flutter/material.dart';
import 'package:hadith/screens/favorites_screen.dart';
import '../models/hadith_item.dart';
import '../utils/constants.dart';
import '../widgets/highlight_text.dart';
import 'package:google_fonts/google_fonts.dart';

class DetailScreen extends StatefulWidget {
  final HadithItem hadith;
  final Function(int) onToggleFavorite;
  final Function(String) onLanguageToggle;
  final bool isFavorite;
  final String selectedLanguage;
  final String searchQuery;

  const DetailScreen({
    super.key,
    required this.hadith,
    required this.onToggleFavorite,
    required this.onLanguageToggle,
    required this.isFavorite,
    required this.selectedLanguage,
    this.searchQuery = '',
  });

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late String _selectedLanguage;
  late bool _isFavorite;

  @override
  void initState() {
    super.initState();
    _selectedLanguage = widget.selectedLanguage;
    _isFavorite = widget.isFavorite;
  }

  void _toggleLanguage() {
    setState(() {
      _selectedLanguage = _selectedLanguage == 'en' ? 'ur' : 'en';
    });
    widget.onLanguageToggle(_selectedLanguage);
  }

  void _toggleFavorite() {
    setState(() {
      _isFavorite = !_isFavorite;
    });
    widget.onToggleFavorite(widget.hadith.id);
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = _selectedLanguage == 'ur';

    final displayText = isUrdu
        ? widget.hadith.hadithUrdu
        : widget.hadith.hadithEnglish;
    final narrator = isUrdu
        ? widget.hadith.urduNarrator
        : widget.hadith.englishNarrator;
    final chapterText = isUrdu
        ? widget.hadith.chapterUrdu
        : widget.hadith.chapterEnglish;
    final bookDisplayName = isUrdu ? 'سنن ابو داؤد' : widget.hadith.bookName;

    return Scaffold(
      backgroundColor: bgLight,
      appBar: AppBar(
        title: Text('Hadith #${widget.hadith.hadithNumber}'),
        centerTitle: true,
        actions: [
          // Language Toggle Button
          IconButton(
            icon: const Icon(Icons.language, color: Colors.white),
            onPressed: _toggleLanguage,
            tooltip: isUrdu ? 'English' : 'Urdu',
          ),
          // Navigate to Favorites Screen
          IconButton(
            icon: const Icon(Icons.favorite, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => FavoritesScreen(
                    hadiths: [widget.hadith], // or pass all hadiths
                    favoriteIds: [
                      widget.hadith.id.toString(),
                    ], // pass appropriate
                    onToggleFavorite: widget.onToggleFavorite,
                    selectedLanguage: _selectedLanguage,
                  ),
                ),
              );
            },
          ),

          // Toggle Favorite for Current Hadith
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Chapter Card with Favorite Icon
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFB71C1C), Color(0xFFD32F2F)],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: primaryRed.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.bookmark_outline,
                      size: 24,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isUrdu ? 'باب' : 'Chapter',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          chapterText,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (widget.hadith.chapterArabic.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            widget.hadith.chapterArabic,
                            style: GoogleFonts.notoSans(
                              fontSize: 13,

                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  // Favorite Icon in Chapter Card
                  IconButton(
                    icon: Icon(
                      _isFavorite ? Icons.favorite : Icons.favorite_border,
                      size: 20,
                      color: Colors.white,
                    ),
                    onPressed: _toggleFavorite,
                  ),
                ],
              ),
            ),
            // Book Info Card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(Icons.book_rounded, size: 20, color: primaryRed),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      bookDisplayName,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: widget.hadith.status == 'sahih'
                          ? Colors.green.withOpacity(0.1)
                          : Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.verified_rounded,
                          size: 12,
                          color: widget.hadith.status == 'sahih'
                              ? Colors.green
                              : Colors.orange,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          widget.hadith.status.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: widget.hadith.status == 'sahih'
                                ? Colors.green
                                : Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Arabic Text Card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: creamBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: primaryRed.withOpacity(0.15)),
              ),
              child: Text(
                widget.hadith.hadithArabic,
                style: GoogleFonts.notoSans(
                  fontSize: 22,

                  height: 1.6,
                  color: Color(0xFF3E2723),
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
            // Translation Card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 3,
                        height: 16,
                        decoration: BoxDecoration(
                          color: primaryRed,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isUrdu ? 'اردو ترجمہ' : 'English Translation',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: primaryRed,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (narrator.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        '— $narrator',
                        style: TextStyle(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: Colors.grey[500],
                        ),
                      ),
                    ),
                  HighlightText(
                    text: displayText,
                    highlight: widget.searchQuery,
                    style: const TextStyle(fontSize: 15, height: 1.6),
                    maxLines: 20,
                    textAlign: isUrdu ? TextAlign.right : TextAlign.left,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Chapter Number Row
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.format_list_numbered_rounded,
                        size: 18,
                        color: primaryRed,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isUrdu ? 'باب نمبر' : 'Chapter Number',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: primaryRed.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      widget.hadith.chapterNumber,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: primaryRed,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Action Buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.share, size: 18),
                      label: Text(isUrdu ? 'شیئر کریں' : 'Share'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryRed,
                        side: const BorderSide(color: primaryRed),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _toggleFavorite,
                      icon: Icon(
                        _isFavorite ? Icons.favorite : Icons.favorite_border,
                        size: 18,
                      ),
                      label: Text(
                        _isFavorite
                            ? (isUrdu ? 'پسندیدہ' : 'Favorited')
                            : (isUrdu ? 'پسند کریں' : 'Favorite'),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryRed,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
