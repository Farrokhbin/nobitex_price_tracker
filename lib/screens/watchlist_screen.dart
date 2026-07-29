import 'package:flutter/material.dart';
import '../models/crypto_model.dart';
import '../widgets/crypto_card.dart';
import '../utils/translations.dart';
import 'detail_screen.dart';

class WatchlistScreen extends StatelessWidget {
  final List<CryptoModel> allCryptos;
  final String lang;
  final Function(CryptoModel) onFavoriteToggle;

  const WatchlistScreen({
    Key? key,
    required this.allCryptos,
    required this.lang,
    required this.onFavoriteToggle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final favoriteList = allCryptos.where((c) => c.isFavorite).toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(Translations.get('watchlist_title', lang)),
          centerTitle: true,
          bottom: TabBar(
            tabs: [
              Tab(icon: const Icon(Icons.star_rounded), text: Translations.get('favorites_tab', lang)),
              Tab(icon: const Icon(Icons.badge_outlined), text: Translations.get('about_tab', lang)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            favoriteList.isEmpty
                ? Center(child: Text(Translations.get('no_favorites', lang)))
                : ListView.builder(
                    itemCount: favoriteList.length,
                    itemBuilder: (context, index) {
                      final crypto = favoriteList[index];
                      return CryptoCard(
                        crypto: crypto,
                        lang: lang,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DetailScreen(
                                crypto: crypto,
                                lang: lang,
                                onFavoriteToggle: () => onFavoriteToggle(crypto),
                              ),
                            ),
                          );
                        },
                        onFavoriteToggle: () => onFavoriteToggle(crypto),
                      );
                    },
                  ),

            Padding(
              padding: const EdgeInsets.all(20.0),
              child: SingleChildScrollView(
                child: Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        const CircleAvatar(
                          radius: 38,
                          backgroundColor: Colors.blueAccent,
                          child: Icon(Icons.person, size: 45, color: Colors.white),
                        ),
                        const SizedBox(height: 15),
                        Text(
                          Translations.get('project_title', lang),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const Divider(height: 30),
                        _infoRow(Translations.get('name_label', lang), Translations.get('student_name', lang)),
                        _infoRow(Translations.get('id_label', lang), Translations.get('student_id', lang)),
                        _infoRow(Translations.get('prof_label', lang), Translations.get('professor_name', lang)),
                        _infoRow(Translations.get('source_label', lang), Translations.get('api_source', lang)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value, style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}