import 'package:get/get.dart';
import '../models/article_model.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';

class NewsController extends GetxController {
  final RxList<Article> articles = <Article>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isLoadingMore = false.obs;

  String type = 'articles';
  int _offset = 0;
  static const _limit = 15;
  bool _hasMore = true;

  @override
  void onInit() {
    super.onInit();
    type = Get.arguments?['type'] ?? 'articles';
    fetchArticles();
  }

  Future<void> fetchArticles({bool refresh = false}) async {
    if (refresh) {
      _offset = 0;
      _hasMore = true;
      articles.clear();
    }
    if (!_hasMore) return;

    isLoading.value = articles.isEmpty;
    hasError.value = false;

    try {
      final data = await ApiService.fetchList(type,
          limit: _limit, offset: _offset);
      articles.addAll(data);
      _offset += data.length;
      _hasMore = data.length == _limit;

      if (refresh && data.isNotEmpty) {
        await NotificationService.instance.showNotification(
          id: 10,
          title: '🛸 ${_typeLabel(type)} Terbaru',
          body: data.first.title,
        );
      }
    } catch (e) {
      hasError.value = true;
      errorMessage.value = 'Gagal memuat data. Periksa koneksi internet.';
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> loadMore() async {
    if (isLoadingMore.value || !_hasMore) return;
    isLoadingMore.value = true;
    await fetchArticles();
  }

  String _typeLabel(String t) {
    switch (t) {
      case 'blogs':
        return 'Blog';
      case 'reports':
        return 'Report';
      default:
        return 'Berita';
    }
  }

  String get screenTitle {
    switch (type) {
      case 'blogs':
        return 'Blog Terbaru';
      case 'reports':
        return 'Report Terkini';
      default:
        return 'Berita Terkini';
    }
  }
}
