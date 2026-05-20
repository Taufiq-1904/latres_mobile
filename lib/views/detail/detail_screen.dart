import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/article_model.dart';
import '../../services/notification_service.dart';
import '../../utils/app_theme.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Article article = Get.arguments['article'];

    Future<void> openUrl() async {
      final uri = Uri.parse(article.url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        Get.snackbar('Error', 'Tidak dapat membuka link',
            snackPosition: SnackPosition.BOTTOM);
      }
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: openUrl,
        icon: const Icon(Icons.open_in_browser_rounded),
        label: const Text(
          'Buka Web',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: AppTheme.accent,
        foregroundColor: AppTheme.bgDark,
      ),
      body: CustomScrollView(
        slivers: [
          // SliverAppBar with hero image
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: AppTheme.bgDark,
            leading: GestureDetector(
              onTap: () => Get.back(),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.bgDark.withOpacity(0.7),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back_ios_rounded,
                    color: AppTheme.textPrimary, size: 18),
              ),
            ),
            actions: [
              GestureDetector(
                onTap: () async {
                  await NotificationService.instance.showNotification(
                    id: article.id,
                    title: '📌 Disimpan!',
                    body: 'Artikel "${article.title}" telah ditandai.',
                  );
                  Get.snackbar(
                    '📌 Ditandai',
                    'Notifikasi bookmark dikirim!',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: AppTheme.bgSurface,
                    colorText: AppTheme.accent,
                  );
                },
                child: Container(
                  margin: const EdgeInsets.all(8),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppTheme.bgDark.withOpacity(0.7),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.bookmark_border_rounded,
                      color: AppTheme.textPrimary, size: 22),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: article.imageUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: article.imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                          color: AppTheme.bgSurface,
                          child: const Center(
                              child: CircularProgressIndicator(
                                  color: AppTheme.accent))),
                      errorWidget: (_, __, ___) => Container(
                        color: AppTheme.bgSurface,
                        child: const Icon(Icons.image_outlined,
                            color: AppTheme.textSecondary, size: 60),
                      ),
                    )
                  : Container(
                      color: AppTheme.bgSurface,
                      child: const Icon(Icons.image_outlined,
                          color: AppTheme.textSecondary, size: 60),
                    ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Type badge
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.accent.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.accent.withOpacity(0.3)),
                    ),
                    child: Text(
                      _typeLabel(article.type),
                      style: const TextStyle(
                        color: AppTheme.accent,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Title
                  Text(
                    article.title,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Meta
                  Row(
                    children: [
                      const Icon(Icons.language_rounded,
                          color: AppTheme.accent, size: 14),
                      const SizedBox(width: 5),
                      Text(article.newsSite,
                          style: const TextStyle(
                              color: AppTheme.accent,
                              fontSize: 13,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(width: 16),
                      const Icon(Icons.calendar_today_outlined,
                          color: AppTheme.textSecondary, size: 14),
                      const SizedBox(width: 5),
                      Text(article.formattedDate,
                          style: const TextStyle(
                              color: AppTheme.textSecondary, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Divider
                  Container(height: 1, color: AppTheme.divider),
                  const SizedBox(height: 20),

                  // Summary
                  const Text(
                    'Ringkasan',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    article.summary.isNotEmpty
                        ? article.summary
                        : 'Tidak ada ringkasan tersedia untuk artikel ini.',
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 14,
                      height: 1.7,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // CTA info
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.bgSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.accent.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline_rounded,
                            color: AppTheme.accent, size: 20),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Tekan tombol "Buka Web" di bawah untuk membaca artikel lengkap.',
                            style: TextStyle(
                                color: AppTheme.textSecondary, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _typeLabel(String type) {
    switch (type) {
      case 'blogs':
        return 'BLOG';
      case 'reports':
        return 'REPORT';
      default:
        return 'NEWS';
    }
  }
}
