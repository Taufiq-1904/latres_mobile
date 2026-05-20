import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import '../../controllers/news_controller.dart';
import '../../models/article_model.dart';
import '../../utils/app_routes.dart';
import '../../utils/app_theme.dart';

class NewsListScreen extends StatelessWidget {
  const NewsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<NewsController>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Get.back(),
        ),
        title: Obx(() => Text(ctrl.screenTitle)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ctrl.fetchArticles(refresh: true),
          ),
        ],
      ),
      body: Obx(() {
        if (ctrl.isLoading.value) return _ShimmerList();
        if (ctrl.hasError.value) return _ErrorView(ctrl: ctrl);
        if (ctrl.articles.isEmpty) return _EmptyView();

        return NotificationListener<ScrollNotification>(
          onNotification: (s) {
            if (s.metrics.pixels >= s.metrics.maxScrollExtent - 200) {
              ctrl.loadMore();
            }
            return false;
          },
          child: RefreshIndicator(
            onRefresh: () => ctrl.fetchArticles(refresh: true),
            color: AppTheme.accent,
            backgroundColor: AppTheme.bgCard,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: ctrl.articles.length + 1,
              itemBuilder: (_, i) {
                if (i == ctrl.articles.length) {
                  return Obx(() => ctrl.isLoadingMore.value
                      ? const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(
                            child: CircularProgressIndicator(
                                color: AppTheme.accent, strokeWidth: 2),
                          ),
                        )
                      : const SizedBox());
                }
                return _ArticleCard(
                  article: ctrl.articles[i],
                  index: i,
                );
              },
            ),
          ),
        );
      }),
    );
  }
}

class _ArticleCard extends StatelessWidget {
  final Article article;
  final int index;

  const _ArticleCard({required this.article, required this.index});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(
        AppRoutes.detail,
        arguments: {'article': article},
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppTheme.divider),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image
              AspectRatio(
                aspectRatio: 16 / 9,
                child: article.imageUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: article.imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => _imgPlaceholder(),
                        errorWidget: (_, __, ___) => _imgPlaceholder(),
                      )
                    : _imgPlaceholder(),
              ),

              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.title,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.language_rounded,
                            color: AppTheme.accent, size: 13),
                        const SizedBox(width: 4),
                        Text(
                          article.newsSite,
                          style: const TextStyle(
                              color: AppTheme.accent,
                              fontSize: 12,
                              fontWeight: FontWeight.w500),
                        ),
                        const Spacer(),
                        const Icon(Icons.calendar_today_outlined,
                            color: AppTheme.textSecondary, size: 12),
                        const SizedBox(width: 4),
                        Text(
                          article.formattedDate,
                          style: const TextStyle(
                              color: AppTheme.textSecondary, fontSize: 12),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.arrow_forward_ios_rounded,
                            color: AppTheme.textSecondary, size: 12),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _imgPlaceholder() {
    return Container(
      color: AppTheme.bgSurface,
      child: const Center(
        child: Icon(Icons.image_outlined,
            color: AppTheme.textSecondary, size: 40),
      ),
    );
  }
}

class _ShimmerList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      itemBuilder: (_, __) => Container(
        margin: const EdgeInsets.only(bottom: 16),
        height: 260,
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Shimmer.fromColors(
          baseColor: AppTheme.bgCard,
          highlightColor: AppTheme.bgSurface,
          child: Column(
            children: [
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                        height: 14, color: Colors.white,
                        margin: const EdgeInsets.only(right: 40)),
                    const SizedBox(height: 6),
                    Container(height: 14, color: Colors.white,
                        margin: const EdgeInsets.only(right: 80)),
                    const SizedBox(height: 10),
                    Container(height: 12, width: 100, color: Colors.white),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final NewsController ctrl;
  const _ErrorView({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded,
                color: AppTheme.textSecondary, size: 60),
            const SizedBox(height: 16),
            Obx(() => Text(ctrl.errorMessage.value,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppTheme.textSecondary))),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => ctrl.fetchArticles(refresh: true),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inbox_rounded, color: AppTheme.textSecondary, size: 60),
          SizedBox(height: 12),
          Text('Tidak ada data',
              style: TextStyle(color: AppTheme.textSecondary)),
        ],
      ),
    );
  }
}
