import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../models/crypto_model.dart';
import '../utils/formatters.dart';
import '../utils/translations.dart';

class DetailScreen extends StatefulWidget {
  final CryptoModel crypto;
  final String lang;
  final VoidCallback onFavoriteToggle;

  const DetailScreen({
    Key? key,
    required this.crypto,
    required this.lang,
    required this.onFavoriteToggle,
  }) : super(key: key);

  @override
  _DetailScreenState createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final TextEditingController _amountController = TextEditingController();
  double _calculatedResult = 0.0;

  @override
  void initState() {
    super.initState();
    _amountController.text = '1';
    _calculate(1.0);
  }

  void _calculate(double amount) {
    double price = double.tryParse(widget.crypto.latestPrice) ?? 0.0;
    setState(() {
      _calculatedResult = amount * price;
    });
  }

  void _sharePrice() {
    String symbol = widget.crypto.name.split('-').first.toUpperCase();
    String msg = Translations.get('share_msg', widget.lang)
        .replaceAll('{symbol}', symbol)
        .replaceAll('{price}', formatPrice(widget.crypto.latestPrice))
        .replaceAll('{change}', formatPercent(widget.crypto.dayChange, widget.lang));
    Share.share(msg);
  }

  @override
  Widget build(BuildContext context) {
    String symbol = widget.crypto.name.split('-').first.toUpperCase();
    double change = double.tryParse(widget.crypto.dayChange) ?? 0.0;
    bool isPositive = change >= 0;
    Color mainColor = isPositive ? const Color(0xFF10B981) : const Color(0xFFEF4444);

    double high = double.tryParse(widget.crypto.dayHigh) ?? 1.0;
    double low = double.tryParse(widget.crypto.dayLow) ?? 0.0;
    double current = double.tryParse(widget.crypto.latestPrice) ?? 0.0;
    double rangeProgress = (high - low) > 0 ? ((current - low) / (high - low)).clamp(0.0, 1.0) : 0.5;

    return Scaffold(
      appBar: AppBar(
        title: Text('${Translations.get('details', widget.lang)} $symbol',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              widget.crypto.isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
              color: widget.crypto.isFavorite ? Colors.amber : null,
            ),
            onPressed: () {
              setState(() {
                widget.onFavoriteToggle();
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: _sharePrice,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // هدر اصلی قیمت
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [mainColor, mainColor.withOpacity(0.8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: mainColor.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    symbol,
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${formatPrice(widget.crypto.latestPrice)} ${Translations.get('rial', widget.lang)}',
                    style: const TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${Translations.get('change_24h', widget.lang)} ${formatPercent(widget.crypto.dayChange, widget.lang)}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // نوار نوسان قیمت بصری
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.withOpacity(0.15)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('موقعیت قیمت در ۲۴ ساعت گذشته:',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: rangeProgress,
                    backgroundColor: Colors.grey.shade300,
                    valueColor: AlwaysStoppedAnimation<Color>(mainColor),
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // بالاترین / پایین‌ترین قیمت
            Row(
              children: [
                Expanded(
                    child: _infoCard(Translations.get('high_24h', widget.lang),
                        formatPrice(widget.crypto.dayHigh), const Color(0xFF10B981))),
                const SizedBox(width: 12),
                Expanded(
                    child: _infoCard(Translations.get('low_24h', widget.lang),
                        formatPrice(widget.crypto.dayLow), const Color(0xFFEF4444))),
              ],
            ),
            const SizedBox(height: 12),
            _infoCard(Translations.get('volume', widget.lang), widget.crypto.volume, Colors.orange),

            const SizedBox(height: 25),
            Text(
              Translations.get('calc_title', widget.lang),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: '${Translations.get('calc_label', widget.lang)} $symbol',
                prefixIcon: const Icon(Icons.calculate_outlined),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onChanged: (value) {
                double val = double.tryParse(value) ?? 0.0;
                _calculate(val);
              },
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
              ),
              child: Text(
                '${Translations.get('total_value', widget.lang)} ${formatPrice(_calculatedResult.toStringAsFixed(0))} ${Translations.get('rial', widget.lang)}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        ],
      ),
    );
  }
}