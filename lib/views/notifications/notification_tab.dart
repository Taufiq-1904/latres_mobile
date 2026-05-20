import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../services/notification_service.dart';
import '../../utils/app_theme.dart';

class NotificationTab extends StatefulWidget {
  const NotificationTab({super.key});

  @override
  State<NotificationTab> createState() => _NotificationTabState();
}

class _NotificationTabState extends State<NotificationTab> {
  final List<Map<String, dynamic>> _notifications = [
    {
      'icon': Icons.rocket_launch_rounded,
      'color': AppTheme.accent,
      'title': 'Berita Baru Tersedia',
      'body': 'Ada berita terbaru tentang misi luar angkasa. Cek sekarang!',
      'time': '2 mnt lalu',
      'read': false,
    },
    {
      'icon': Icons.article_outlined,
      'color': AppTheme.accentGold,
      'title': 'Blog Terbaru',
      'body': 'Blog baru tentang peluncuran SpaceX telah dipublikasikan.',
      'time': '1 jam lalu',
      'read': true,
    },
    {
      'icon': Icons.assessment_outlined,
      'color': AppTheme.accentGreen,
      'title': 'Report ISS',
      'body': 'International Space Station mempublikasikan laporan terbaru.',
      'time': '3 jam lalu',
      'read': true,
    },
  ];

  Future<void> _sendTestNotification() async {
    await NotificationService.instance.showNotification(
      id: DateTime.now().millisecondsSinceEpoch % 10000,
      title: '🚀 Test Notifikasi',
      body: 'Notifikasi SpaceNews berfungsi dengan baik!',
    );
    setState(() {
      _notifications.insert(0, {
        'icon': Icons.notifications_active_rounded,
        'color': AppTheme.accent,
        'title': 'Test Notifikasi',
        'body': 'Notifikasi SpaceNews berfungsi dengan baik!',
        'time': 'Baru saja',
        'read': false,
      });
    });
    Get.snackbar(
      '✅ Berhasil',
      'Notifikasi dikirim!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppTheme.bgSurface,
      colorText: AppTheme.accentGreen,
    );
  }

  Future<void> _scheduleNotification() async {
    await NotificationService.instance.scheduleNotification(
      id: 999,
      title: '⏰ Pengingat SpaceNews',
      body: 'Jangan lupa cek berita luar angkasa terbaru!',
      delay: const Duration(seconds: 10),
    );
    Get.snackbar(
      '⏰ Dijadwalkan',
      'Notifikasi akan muncul dalam 10 detik',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppTheme.bgSurface,
      colorText: AppTheme.accentGold,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.mark_email_read_outlined),
            onPressed: () {
              setState(() {
                for (final n in _notifications) n['read'] = true;
              });
            },
            tooltip: 'Tandai semua dibaca',
          ),
        ],
      ),
      body: Column(
        children: [
          // Action buttons
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.bgCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.divider),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Kelola Notifikasi',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _ActionBtn(
                        label: 'Kirim Sekarang',
                        icon: Icons.send_rounded,
                        color: AppTheme.accent,
                        onTap: _sendTestNotification,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ActionBtn(
                        label: 'Jadwalkan (10s)',
                        icon: Icons.schedule_rounded,
                        color: AppTheme.accentGold,
                        onTap: _scheduleNotification,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _notifications.length,
              itemBuilder: (_, i) {
                final n = _notifications[i];
                return _NotifCard(
                  icon: n['icon'],
                  color: n['color'],
                  title: n['title'],
                  body: n['body'],
                  time: n['time'],
                  read: n['read'],
                  onTap: () => setState(() => _notifications[i]['read'] = true),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionBtn(
      {required this.label,
      required this.icon,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                    color: color, fontSize: 12, fontWeight: FontWeight.w700),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotifCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title, body, time;
  final bool read;
  final VoidCallback onTap;

  const _NotifCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
    required this.time,
    required this.read,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: read ? AppTheme.bgCard : AppTheme.bgSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: read ? AppTheme.divider : color.withOpacity(0.3),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 13,
                            fontWeight:
                                read ? FontWeight.w500 : FontWeight.w700,
                          ),
                        ),
                      ),
                      if (!read)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                              color: color, shape: BoxShape.circle),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    body,
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 12),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    time,
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
