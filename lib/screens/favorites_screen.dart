import 'package:flutter/material.dart';
import '../models/hadith_item.dart';
import '../utils/constants.dart';
import '../widgets/highlight_text.dart';
import 'detail_screen.dart';
import 'package:google_fonts/google_fonts.dart';

class FavoritesScreen extends StatefulWidget {
  final List<HadithItem> hadiths;
  final List<String> favoriteIds;
  final Function(int) onToggleFavorite;
  final String selectedLanguage;

  const FavoritesScreen({
    super.key,
    required this.hadiths,
    required this.favoriteIds,
    required this.onToggleFavorite,
    required this.selectedLanguage,
  });

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  String _searchQuery = '';
  List<HadithItem> _filteredFavorites = [];

  @override
  void initState() {
    super.initState();
    _filteredFavorites = _getFavoriteHadiths();
  }

  List<HadithItem> _getFavoriteHadiths() {
    return widget.hadiths
        .where((h) => widget.favoriteIds.contains(h.id.toString()))
        .toList();
  }

  void _searchFavorites(String query) {
    setState(() {
      _searchQuery = query;
      final favorites = _getFavoriteHadiths();
      if (query.isEmpty) {
        _filteredFavorites = favorites;
      } else {
        _filteredFavorites = favorites.where((hadith) {
          final searchLower = query.toLowerCase();
          return hadith.hadithNumber.contains(query) ||
              hadith.hadithEnglish.toLowerCase().contains(searchLower) ||
              hadith.hadithUrdu.contains(searchLower) ||
              hadith.hadithArabic.contains(query);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final favoriteHadiths = _getFavoriteHadiths();
    final isUrdu = widget.selectedLanguage == 'ur';

    return Scaffold(
      backgroundColor: bgLight,
      appBar: AppBar(
        title: const Text('Favorites'),
        centerTitle: true,
        actions: [
          if (favoriteHadiths.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _showDeleteAllDialog(),
              tooltip: 'Remove all favorites',
            ),
        ],
      ),
      body: favoriteHadiths.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.grey[100]!, Colors.grey[200]!],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.favorite_border,
                      size: 60,
                      color: Colors.grey[400],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    isUrdu ? 'کوئی پسندیدہ نہیں' : 'No favorites yet',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isUrdu
                        ? 'دل کے نشان پر کلک کریں'
                        : 'Tap the heart icon to add hadith',
                    style: TextStyle(color: Colors.grey[500], fontSize: 14),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                // Search Bar
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: isUrdu
                            ? 'پسندیدہ میں تلاش کریں...'
                            : 'Search in favorites...',
                        prefixIcon: const Icon(Icons.search, color: primaryRed),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close),
                                onPressed: () => _searchFavorites(''),
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                      ),
                      onChanged: _searchFavorites,
                    ),
                  ),
                ),
                // Stats Bar
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: primaryRed.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.favorite,
                            size: 18,
                            color: primaryRed,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${_filteredFavorites.length} ${isUrdu ? 'پسندیدہ' : 'Favorites'}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: primaryRed,
                            ),
                          ),
                        ],
                      ),
                      if (_searchQuery.isNotEmpty)
                        Text(
                          '${_getFavoriteHadiths().length} total',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                // Favorites List
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredFavorites.length,
                    itemBuilder: (context, index) =>
                        _buildFavoriteCard(_filteredFavorites[index]),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildFavoriteCard(HadithItem hadith) {
    final isUrdu = widget.selectedLanguage == 'ur';
    final displayText = isUrdu ? hadith.hadithUrdu : hadith.hadithEnglish;
    final narrator = isUrdu ? hadith.urduNarrator : hadith.englishNarrator;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailScreen(
                hadith: hadith,
                onToggleFavorite: widget.onToggleFavorite,
                onLanguageToggle: (lang) {},
                isFavorite: true,
                selectedLanguage: widget.selectedLanguage,
                searchQuery: _searchQuery,
              ),
            ),
          ),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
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
                // Header
                Row(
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
                            fontSize: 16,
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
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[500],
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isUrdu ? hadith.chapterUrdu : hadith.chapterEnglish,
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
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: primaryRed.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.favorite,
                          size: 18,
                          color: primaryRed,
                        ),
                        onPressed: () {
                          widget.onToggleFavorite(hadith.id);
                          setState(() {
                            _filteredFavorites = _getFavoriteHadiths();
                            if (_searchQuery.isNotEmpty)
                              _searchFavorites(_searchQuery);
                          });
                        },
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Arabic Text
                Text(
                  hadith.hadithArabic,
                  style: GoogleFonts.notoSans(
                    fontSize: 18,

                    height: 1.4,
                    color: Color(0xFF3E2723),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                // Translation with Highlight
                HighlightText(
                  text: displayText,
                  highlight: _searchQuery,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: Color(0xFF4A4A4A),
                  ),
                  maxLines: 2,
                  textAlign: isUrdu ? TextAlign.right : TextAlign.left,
                ),
                // Narrator with Highlight
                if (narrator.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  HighlightText(
                    text: '— $narrator',
                    highlight: _searchQuery,
                    style: TextStyle(
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                      color: Colors.grey[500],
                    ),
                    maxLines: 1,
                    textAlign: isUrdu ? TextAlign.right : TextAlign.left,
                  ),
                ],
                const SizedBox(height: 8),
                Divider(color: Colors.grey[200], height: 1),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.bookmark_border,
                          size: 12,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Hadith #${hadith.hadithNumber}',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: hadith.status == 'sahih'
                            ? Colors.green.withOpacity(0.1)
                            : Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.verified_rounded,
                            size: 10,
                            color: hadith.status == 'sahih'
                                ? Colors.green
                                : Colors.orange,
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
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteAllDialog() {
    final isUrdu = widget.selectedLanguage == 'ur';
    final favoriteCount = _getFavoriteHadiths().length;

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  size: 48,
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 20),
              // Title
              Text(
                isUrdu ? 'تمام پسندیدہ حذف کریں؟' : 'Remove All Favorites?',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              // Content
              Text(
                isUrdu
                    ? 'کیا آپ واقعی تمام $favoriteCount پسندیدہ احادیث کو حذف کرنا چاہتے ہیں؟ یہ عمل واپس نہیں لیا جا سکتا۔'
                    : 'Are you sure you want to remove all $favoriteCount favorites? This action cannot be undone.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              // Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.grey[700],
                        side: BorderSide(color: Colors.grey[300]!),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        isUrdu ? 'منسوخ کریں' : 'Cancel',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        for (var hadith in _getFavoriteHadiths()) {
                          widget.onToggleFavorite(hadith.id);
                        }
                        Navigator.pop(context);
                        setState(() => _filteredFavorites = []);

                        // Show success snackbar
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isUrdu
                                  ? 'تمام پسندیدہ حذف کر دیے گئے'
                                  : 'All favorites removed',
                              style: const TextStyle(color: Colors.white),
                            ),
                            backgroundColor: Colors.red,
                            duration: const Duration(seconds: 2),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        isUrdu ? 'حذف کریں' : 'Remove',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
