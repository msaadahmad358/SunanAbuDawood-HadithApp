class HadithItem {
  final int id;
  final String hadithNumber;
  final String hadithEnglish;
  final String hadithUrdu;
  final String hadithArabic;
  final String englishNarrator;
  final String urduNarrator;
  final String status;
  final String bookName;
  final String writerName;
  final String writerDeath;
  final String chapterNumber;
  final String chapterEnglish;
  final String chapterUrdu;
  final String chapterArabic;

  HadithItem({
    required this.id,
    required this.hadithNumber,
    required this.hadithEnglish,
    required this.hadithUrdu,
    required this.hadithArabic,
    required this.englishNarrator,
    required this.urduNarrator,
    required this.status,
    required this.bookName,
    required this.writerName,
    required this.writerDeath,
    required this.chapterNumber,
    required this.chapterEnglish,
    required this.chapterUrdu,
    required this.chapterArabic,
  });

  factory HadithItem.fromJson(Map<String, dynamic> json) {
    return HadithItem(
      id: json['id'] ?? 0,
      hadithNumber: json['hadithNumber']?.toString() ?? '',
      hadithEnglish: json['hadithEnglish'] ?? '',
      hadithUrdu: json['hadithUrdu'] ?? '',
      hadithArabic: json['hadithArabic'] ?? '',
      englishNarrator: json['englishNarrator'] ?? '',
      urduNarrator: json['urduNarrator'] ?? '',
      status: json['status'] ?? '',
      bookName: json['book']?['bookName'] ?? '',
      writerName: json['book']?['writerName'] ?? '',
      writerDeath: json['book']?['writerDeath'] ?? '',
      chapterNumber: json['chapter']?['chapterNumber']?.toString() ?? '',
      chapterEnglish: json['chapter']?['chapterEnglish'] ?? '',
      chapterUrdu: json['chapter']?['chapterUrdu'] ?? '',
      chapterArabic: json['chapter']?['chapterArabic'] ?? '',
    );
  }

  set isFavorite(bool isFavorite) {}
}
