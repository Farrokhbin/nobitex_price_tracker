class CryptoModel {
  final String name;
  final String latestPrice;
  final String dayChange;
  final String dayHigh;
  final String dayLow;
  final String volume;
  bool isFavorite;

  CryptoModel({
    required this.name,
    required this.latestPrice,
    required this.dayChange,
    required this.dayHigh,
    required this.dayLow,
    required this.volume,
    this.isFavorite = false,
  });

  factory CryptoModel.fromJson(String name, Map<String, dynamic> json) {
    return CryptoModel(
      name: name,
      latestPrice: json['latest'] ?? '0',
      dayChange: json['dayChange'] ?? '0',
      dayHigh: json['dayHigh'] ?? '0',
      dayLow: json['dayLow'] ?? '0',
      volume: json['volumeSrc'] ?? '0',
    );
  }
}