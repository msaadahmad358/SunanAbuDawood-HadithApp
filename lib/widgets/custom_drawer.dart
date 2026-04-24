import 'package:flutter/material.dart';
import '../utils/constants.dart';

class CustomDrawer extends StatelessWidget {
  final String selectedLanguage;
  final Function(String) onLanguageChange;
  final VoidCallback onHome;
  final VoidCallback onFavorites;

  const CustomDrawer({
    super.key,
    required this.selectedLanguage,
    required this.onLanguageChange,
    required this.onHome,
    required this.onFavorites,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [primaryRed, secondaryRed],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    _buildHeader(),
                    const Divider(color: Colors.white24),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(24, 16, 24, 8),
                      child: Text(
                        'MENU',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white70,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    _buildMenuItem(Icons.home, 'Home', onHome),
                    _buildMenuItem(
                      Icons.favorite_border,
                      'Favorites',
                      onFavorites,
                    ),
                    _buildLanguageSection(),
                    _buildAboutSection(),
                    const SizedBox(height: 40),
                    Center(
                      child: Text(
                        '© $appYear Hafiz Apps',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.4),
                          fontSize: 10,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 32),
      child: Column(
        children: [
          Image.asset('assets/images/hadith_icon.png', width: 80, height: 80),
          const SizedBox(height: 16),
          const Text(
            appName,
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Hadith Collection App',
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Version $appVersion',
              style: TextStyle(color: Colors.white70, fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, size: 22, color: Colors.white),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      trailing: const Icon(
        Icons.chevron_right,
        size: 20,
        color: Colors.white38,
      ),
      onTap: onTap,
    );
  }

  Widget _buildLanguageSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(Icons.language, size: 20, color: Colors.white),
                SizedBox(width: 12),
                Text(
                  'Translation',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white24),
          RadioListTile<String>(
            title: const Text('English', style: TextStyle(color: Colors.white)),
            value: 'en',
            groupValue: selectedLanguage,
            onChanged: (value) => onLanguageChange('en'),
            activeColor: Colors.white,
          ),
          RadioListTile<String>(
            title: const Text('Urdu', style: TextStyle(color: Colors.white)),
            value: 'ur',
            groupValue: selectedLanguage,
            onChanged: (value) => onLanguageChange('ur'),
            activeColor: Colors.white,
          ),
        ],
      ),
    );
  }

  Widget _buildAboutSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: ExpansionTile(
        leading: const Icon(Icons.info_outline, size: 22, color: Colors.white),
        title: const Text('About', style: TextStyle(color: Colors.white)),
        iconColor: Colors.white,
        collapsedIconColor: Colors.white,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Text(
                  'Authentic Hadith collection from Sunan AbuDawood. Verified for accuracy.',
                  style: TextStyle(color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildContactIcon(Icons.email_outlined, contactEmail),
                    const SizedBox(width: 32),
                    _buildContactIcon(Icons.language, website),
                  ],
                ),
                const SizedBox(height: 12),
                Text(contactEmail, style: TextStyle(color: Colors.white60)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactIcon(IconData icon, String text) {
    return InkWell(
      onTap: () => debugPrint('Contact: $text'),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 22, color: Colors.white70),
      ),
    );
  }
}
