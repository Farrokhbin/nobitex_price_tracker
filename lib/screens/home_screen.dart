import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/crypto_model.dart';
import '../services/api_service.dart';
import '../widgets/crypto_card.dart';
import '../utils/translations.dart';
import '../utils/formatters.dart';
import 'detail_screen.dart';
import 'watchlist_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleLang;
  final bool isDarkMode;
  final String lang;

  const HomeScreen({
    Key? key,
    required this.onToggleTheme,
    required this.onToggleLang,
    required this.isDarkMode,
    required this.lang,
  }) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  List<CryptoModel> _allCryptos = [];
  List<CryptoModel> _filteredCryptos = [];
  bool _isLoading = true;
  String _errorMessage = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    try {
      final data = await _apiService.fetchMarketStats();
      final prefs = await SharedPreferences.getInstance();
      List<String> favs = prefs.getStringList('favorite_cryptos') ?? [];

      for (var crypto in data) {
        if (favs.contains(crypto.name)) {
          crypto.isFavorite = true;
        }
      }

      setState(() {
        _allCryptos = data;
        _filteredCryptos = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleFavorite(CryptoModel crypto) async {
    setState(() {
      crypto.isFavorite = !crypto.isFavorite;
    });

    final prefs = await SharedPreferences.getInstance();
    List<String> favs = _allCryptos.where((c) => c.isFavorite).map((c) => c.name).toList();
    await prefs.setStringList('favorite_cryptos', favs);
  }

  void _filterSearch(String query) {
    setState(() {
      _filteredCryptos = _allCryptos
          .where((crypto) => crypto.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  void _sortList(String criteria) {
    setState(() {
      if (criteria == 'gainers') {
        _filteredCryptos.sort((a, b) => (double.tryParse(b.dayChange) ?? 0)
            .compareTo(double.tryParse(a.dayChange) ?? 0));
      } else if (criteria == 'losers') {
        _filteredCryptos.sort((a, b) => (double.tryParse(a.dayChange) ?? 0)
            .compareTo(double.tryParse(b.dayChange) ?? 0));
      } else if (criteria == 'price') {
        _filteredCryptos.sort((a, b) => (double.tryParse(b.latestPrice) ?? 0)
            .compareTo(double.tryParse(a.latestPrice) ?? 0));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    CryptoModel? usdt = _allCryptos.firstWhere((c) => c.name.startsWith('usdt'),
        orElse: () => CryptoModel(name: 'usdt', latestPrice: '0', dayChange: '0', dayHigh: '0', dayLow: '0', volume: '0'));

    return Scaffold(
      appBar: AppBar(
        title: Text(Translations.get('app_title', widget.lang), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: widget.onToggleLang,
            child: Text(widget.lang == 'fa' ? 'EN' : 'FA', style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          IconButton(
            icon: Icon(widget.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
            onPressed: widget.onToggleTheme,
          ),
          IconButton(
            icon: const Icon(Icons.star_rounded),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => WatchlistScreen(
                    allCryptos: _allCryptos,
                    lang: widget.lang,
                    onFavoriteToggle: _toggleFavorite,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // بنر قیمت تتر/دلار بالای صفحه اصلی
          if (!_isLoading && usdt.latestPrice != '0')
            Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Colors.blueAccent, Colors.indigo]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.attach_money, color: Colors.white),
                      const SizedBox(width: 8),
                      Text(
                        widget.lang == 'fa' ? 'قیمت تتر (دلار):' : 'USDT Price:',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  Text(
                    '${formatPrice(usdt.latestPrice)} ${Translations.get('rial', widget.lang)}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ],
              ),
            ),

          // شريط جستجو و فیلتر
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: Translations.get('search_hint', widget.lang),
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    onChanged: _filterSearch,
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.sort_rounded),
                  onSelected: _sortList,
                  itemBuilder: (context) => [
                    PopupMenuItem(value: 'gainers', child: Text(widget.lang == 'fa' ? 'بیشترین رشد' : 'Top Gainers')),
                    PopupMenuItem(value: 'losers', child: Text(widget.lang == 'fa' ? 'بیشترین افت' : 'Top Losers')),
                    PopupMenuItem(value: 'price', child: Text(widget.lang == 'fa' ? 'highest price' : 'Highest Price')),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 10),
            Text(Translations.get('error', widget.lang)),
            ElevatedButton(onPressed: _loadData, child: Text(Translations.get('retry', widget.lang))),
          ],
        ),
      );
    }
    if (_filteredCryptos.isEmpty) {
      return Center(child: Text(Translations.get('no_data', widget.lang)));
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        itemCount: _filteredCryptos.length,
        itemBuilder: (context, index) {
          final crypto = _filteredCryptos[index];
          return CryptoCard(
            crypto: crypto,
            lang: widget.lang,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DetailScreen(
                    crypto: crypto,
                    lang: widget.lang,
                    onFavoriteToggle: () => _toggleFavorite(crypto),
                  ),
                ),
              );
            },
            onFavoriteToggle: () => _toggleFavorite(crypto),
          );
        },
      ),
    );
  }
}