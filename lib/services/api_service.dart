import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article_model.dart';

class ApiService {
  static const _base = 'https://api.spaceflightnewsapi.net/v4';

  static String _endpoint(String type) {
    switch (type) {
      case 'blogs':
        return '$_base/blogs/';
      case 'reports':
        return '$_base/reports/';
      default:
        return '$_base/articles/';
    }
  }

  static Future<List<Article>> fetchList(String type,
      {int limit = 20, int offset = 0}) async {
    final uri = Uri.parse(
        '${_endpoint(type)}?limit=$limit&offset=$offset');
    final res = await http.get(uri).timeout(const Duration(seconds: 15));
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final results = data['results'] as List;
      return results.map((e) => Article.fromJson(e, type)).toList();
    }
    throw Exception('Failed to load $type: ${res.statusCode}');
  }

  static Future<Article> fetchDetail(String type, int id) async {
    final uri = Uri.parse('${_endpoint(type)}$id/');
    final res = await http.get(uri).timeout(const Duration(seconds: 15));
    if (res.statusCode == 200) {
      return Article.fromJson(jsonDecode(res.body), type);
    }
    throw Exception('Failed to load detail: ${res.statusCode}');
  }
}
