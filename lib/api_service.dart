import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:p4_api/article_model.dart';

class ApiService {
  static const String _apiKey = '589f26cc01f64da786167d1f79fac595';

  Future<List<Article>> fetchArticles() async {
    // Paket gratis NewsAPI hanya boleh mengambil berita maksimal 1 bulan ke
    // belakang, jadi tanggal dibuat dinamis (bukan tanggal tetap).
    final now = DateTime.now();
    final from = now.subtract(const Duration(days: 7));

    String tanggal(DateTime d) =>
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

    final url = Uri.parse(
      'https://newsapi.org/v2/everything'
      '?q=apple'
      '&from=${tanggal(from)}'
      '&to=${tanggal(now)}'
      '&sortBy=popularity'
      '&apiKey=$_apiKey',
    );

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 20));

      final Map<String, dynamic> data =
          jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200 && data['status'] == 'ok') {
        final List<dynamic> articlesJson = data['articles'] as List<dynamic>;

        return articlesJson
            .whereType<Map<String, dynamic>>()
            .map((json) => Article.fromJson(json))
            .toList();
      }

      final message = data['message'] ?? 'Gagal mengambil berita';

      throw Exception('NewsAPI (${response.statusCode}): $message');
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Terjadi kesalahan saat memuat berita: $e');
    }
  }
}