import 'package:flutter/material.dart';
import '../models/hadith_item.dart';
import '../services/data_service.dart';
import '../services/storage_service.dart';
import '../widgets/hadith_card.dart';
import '../widgets/custom_drawer.dart';
import '../widgets/search_bar.dart';
import 'detail_screen.dart';
import 'favorites_screen.dart';
import 'package:hadith/utils/constants.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<HadithItem> _allHadiths = [];
  List<HadithItem> _filteredHadiths = [];
  List<String> _favoriteIds = [];
  String _searchQuery = '';
  String _selectedLanguage = 'en';
  bool _isLoading = true;

  String _selectedStatus = 'All';
  List<String> _selectedChapters = [];
  bool _showOnlyFavorites = false;
  List<String> _chapters = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final language = await StorageService.getLanguage();
    final favorites = await StorageService.getFavorites();
    final hadiths = await DataService.loadHadiths();

    for (var hadith in hadiths) {
      hadith.isFavorite = favorites.contains(hadith.id.toString());
    }

    final chapters = hadiths
        .map((h) => language == 'en' ? h.chapterEnglish : h.chapterUrdu)
        .toSet()
        .toList();
    chapters.sort();

    setState(() {
      _allHadiths = hadiths;
      _filteredHadiths = hadiths;
      _favoriteIds = favorites;
      _selectedLanguage = language;
      _chapters = chapters;
      _isLoading = false;
    });
  }

  void _toggleFavorite(int id) {
    setState(() {
      if (_favoriteIds.contains(id.toString())) {
        _favoriteIds.remove(id.toString());
      } else {
        _favoriteIds.add(id.toString());
      }
    });
    StorageService.saveFavorites(_favoriteIds);
    _applyFilters();
  }

  bool _isFavorite(int id) => _favoriteIds.contains(id.toString());

  void _changeLanguage(String lang) {
    setState(() => _selectedLanguage = lang);
    StorageService.saveLanguage(lang);
    _updateChapters();
    _applyFilters();
  }

  void _updateChapters() {
    final chapters = _allHadiths
        .map(
          (h) => _selectedLanguage == 'en' ? h.chapterEnglish : h.chapterUrdu,
        )
        .toSet()
        .toList();
    chapters.sort();
    setState(() => _chapters = chapters);
  }

  void _searchHadith(String query) {
    setState(() {
      _searchQuery = query;
      _filteredHadiths = _allHadiths.where((hadith) {
        if (query.isEmpty) return true;

        final searchTerm = query.toLowerCase().trim();

        // Search in Hadith Number (exact match)
        if (hadith.hadithNumber == query) return true;

        // Search in English text
        if (hadith.hadithEnglish.toLowerCase().contains(searchTerm))
          return true;

        // Search in Urdu text
        if (hadith.hadithUrdu.toLowerCase().contains(searchTerm)) return true;

        // Search in Arabic text
        if (hadith.hadithArabic.contains(query)) return true;

        return false;
      }).toList();
    });
  }

  void _applyFilters() {
    setState(() {
      _filteredHadiths = _allHadiths.where((hadith) {
        // Search filter - FIXED: proper string search
        bool matchesSearch = true;
        if (_searchQuery.isNotEmpty) {
          final searchLower = _searchQuery.toLowerCase().trim();
          matchesSearch =
              hadith.hadithNumber.toString().contains(_searchQuery) ||
              hadith.hadithEnglish.toLowerCase().contains(searchLower) ||
              hadith.hadithUrdu.toLowerCase().contains(searchLower) ||
              hadith.hadithArabic.contains(_searchQuery);
        }

        // Status filter
        final matchesStatus =
            _selectedStatus == 'All' ||
            hadith.status == _selectedStatus.toLowerCase();

        // Chapter filter - multi-select
        final chapterText = _selectedLanguage == 'en'
            ? hadith.chapterEnglish
            : hadith.chapterUrdu;
        final matchesChapter =
            _selectedChapters.isEmpty ||
            _selectedChapters.contains(chapterText);

        // Favorites filter
        final matchesFavorite =
            !_showOnlyFavorites || _favoriteIds.contains(hadith.id.toString());

        return matchesSearch &&
            matchesStatus &&
            matchesChapter &&
            matchesFavorite;
      }).toList();
    });
  }

  void _openFilterSheet() {
    List<String> tempSelectedChapters = List.from(_selectedChapters);
    String tempSelectedStatus = _selectedStatus;
    bool tempShowOnlyFavorites = _showOnlyFavorites;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              height: MediaQuery.of(context).size.height * 0.85,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Advanced Filter',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Status Section
                  const Text(
                    'Status',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: ['All', 'Sahih', 'Hasan', 'Daif'].map((status) {
                      final isSelected = tempSelectedStatus == status;
                      return ChoiceChip(
                        label: Text(status),
                        selected: isSelected,
                        onSelected: (selected) {
                          setSheetState(() {
                            tempSelectedStatus = selected ? status : 'All';
                            if (status != 'All')
                              tempSelectedStatus = status;
                            else
                              tempSelectedStatus = 'All';
                          });
                        },
                        backgroundColor: Colors.grey[100],
                        selectedColor: primaryRed,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : Colors.grey[700],
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                        elevation: 0,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  // Chapters Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Chapters',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (tempSelectedChapters.isNotEmpty)
                        TextButton(
                          onPressed: () {
                            setSheetState(() => tempSelectedChapters.clear());
                          },
                          child: const Text(
                            'Clear All',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 280,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: _chapters.length,
                      itemBuilder: (context, index) {
                        final chapter = _chapters[index];
                        final isSelected = tempSelectedChapters.contains(
                          chapter,
                        );
                        return CheckboxListTile(
                          title: Text(
                            chapter,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                          ),
                          value: isSelected,
                          onChanged: (selected) {
                            setSheetState(() {
                              if (selected == true) {
                                tempSelectedChapters.add(chapter);
                              } else {
                                tempSelectedChapters.remove(chapter);
                              }
                            });
                          },
                          activeColor: primaryRed,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                          ),
                          dense: true,
                          controlAffinity: ListTileControlAffinity.leading,
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Favorites Only
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Checkbox(
                          value: tempShowOnlyFavorites,
                          onChanged: (value) {
                            setSheetState(() => tempShowOnlyFavorites = value!);
                          },
                          activeColor: primaryRed,
                        ),
                        const Text('Show only favorites'),
                        const Spacer(),
                        Icon(
                          Icons.favorite_border,
                          color: primaryRed,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setSheetState(() {
                              tempSelectedStatus = 'All';
                              tempSelectedChapters.clear();
                              tempShowOnlyFavorites = false;
                            });
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: primaryRed),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('Reset All'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _selectedStatus = tempSelectedStatus;
                              _selectedChapters = tempSelectedChapters;
                              _showOnlyFavorites = tempShowOnlyFavorites;
                            });
                            _applyFilters();
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryRed,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Apply Filters',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _resetFilters() {
    setState(() {
      _selectedStatus = 'All';
      _selectedChapters.clear();
      _showOnlyFavorites = false;
      _searchQuery = '';
    });
    _searchController.clear();
    _applyFilters();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: CustomDrawer(
        selectedLanguage: _selectedLanguage,
        onLanguageChange: _changeLanguage,
        onHome: () => Navigator.pop(context),
        onFavorites: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FavoritesScreen(
              hadiths: _allHadiths,
              favoriteIds: _favoriteIds,
              onToggleFavorite: _toggleFavorite,
              selectedLanguage: _selectedLanguage,
            ),
          ),
        ),
      ),
      backgroundColor: bgLight,
      body: Column(
        children: [
          // Fixed AppBar
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFB71C1C), Color(0xFFD32F2F)],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  // AppBar Row
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Builder(
                          builder: (context) => IconButton(
                            icon: const Icon(Icons.menu, color: Colors.white),
                            onPressed: () => Scaffold.of(context).openDrawer(),
                          ),
                        ),
                        const Expanded(
                          child: Text(
                            appName,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.filter_list,
                            color: Colors.white,
                          ),
                          onPressed: _openFilterSheet,
                        ),
                        IconButton(
                          icon: const Icon(Icons.language, color: Colors.white),
                          onPressed: () {
                            final newLang = _selectedLanguage == 'en'
                                ? 'ur'
                                : 'en';
                            _changeLanguage(newLang);
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.favorite, color: Colors.white),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => FavoritesScreen(
                                hadiths: _allHadiths,
                                favoriteIds: _favoriteIds,
                                onToggleFavorite: _toggleFavorite,
                                selectedLanguage: _selectedLanguage,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Search Bar
                  CustomSearchBar(
                    onSearch: _searchHadith,
                    controller: _searchController,
                    currentQuery: _searchQuery,
                  ),
                  // Active Filters Chips
                  if (_selectedStatus != 'All' ||
                      _selectedChapters.isNotEmpty ||
                      _showOnlyFavorites ||
                      _searchQuery.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            if (_selectedStatus != 'All')
                              _buildFilterChip('Status: $_selectedStatus', () {
                                setState(() => _selectedStatus = 'All');
                                _applyFilters();
                              }),
                            if (_selectedChapters.isNotEmpty)
                              _buildFilterChip(
                                'Chapters: ${_selectedChapters.length}',
                                () {
                                  setState(() => _selectedChapters.clear());
                                  _applyFilters();
                                },
                              ),
                            if (_showOnlyFavorites)
                              _buildFilterChip('Favorites Only', () {
                                setState(() => _showOnlyFavorites = false);
                                _applyFilters();
                              }),
                            if (_searchQuery.isNotEmpty)
                              _buildFilterChip(
                                'Search: $_searchQuery',
                                _resetFilters,
                              ),
                            _buildFilterChip(
                              'Reset All',
                              _resetFilters,
                              isReset: true,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          // Results Count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_filteredHadiths.length} Ahadith Found',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[600],
                  ),
                ),
                if (_selectedStatus != 'All' ||
                    _selectedChapters.isNotEmpty ||
                    _showOnlyFavorites)
                  TextButton(
                    onPressed: _resetFilters,
                    child: const Text(
                      'Clear All',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),
          // Hadith List
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: primaryRed),
                  )
                : _filteredHadiths.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No hadith found',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 0,
                      vertical: 8,
                    ),
                    itemCount: _filteredHadiths.length,
                    itemBuilder: (context, index) => HadithCard(
                      hadith: _filteredHadiths[index],
                      isFavorite: _isFavorite(_filteredHadiths[index].id),
                      selectedLanguage: _selectedLanguage,
                      searchQuery: _searchQuery,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetailScreen(
                            hadith: _filteredHadiths[index],
                            onToggleFavorite: _toggleFavorite,
                            onLanguageToggle: _changeLanguage,
                            isFavorite: _isFavorite(_filteredHadiths[index].id),
                            selectedLanguage: _selectedLanguage,
                            searchQuery: _searchQuery,
                          ),
                        ),
                      ),
                      onFavoriteToggle: () =>
                          _toggleFavorite(_filteredHadiths[index].id),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    String label,
    VoidCallback onPressed, {
    bool isReset = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: Chip(
        label: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: isReset ? Colors.white : Colors.grey[700],
          ),
        ),
        backgroundColor: isReset ? primaryRed : Colors.grey[200],
        deleteIcon: Icon(
          Icons.close,
          size: 14,
          color: isReset ? Colors.white : Colors.grey[600],
        ),
        onDeleted: onPressed,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}
