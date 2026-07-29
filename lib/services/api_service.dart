import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/crypto_model.dart';

class ApiService {
  static const String apiUrl = 'https://apiv2.nobitex.ir/market/stats';

  // متد برای گرفتن لیست قیمت ارزها
  Future<List<CryptoModel>> fetchMarketStats() async {
    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        body: {'srcCurrency': '', 'dstCurrency': 'rls'}, // دریافت بازارهای ریالی
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        
        if (data['status'] == 'ok' && data.containsKey('stats')) {
          Map<String, dynamic> stats = data['stats'];
          List<CryptoModel> cryptoList = [];

          stats.forEach((key, value) {
            // فقط بازارهای فعال و معتبر را جدا می‌کنیم
            if (value is Map<String, dynamic> && value['isClosed'] == false) {
              cryptoList.add(CryptoModel.fromJson(key, value));
            }
          });

          return cryptoList;
        } else {
          throw Exception('پاسخ معتبر از سرور دریافت نشد');
        }
      } else {
        throw Exception('خطا در برقراری ارتباط با سرور: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('خطا در دریافت اطلاعات: $e');
    }
  }
}