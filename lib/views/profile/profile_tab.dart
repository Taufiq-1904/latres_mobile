import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../services/location_service.dart';
import '../../utils/app_theme.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  final auth = Get.find<AuthController>();
  final loc = LocationService.instance;

  final List<List<Color>> _avatarGradients = [
    [AppTheme.accent, const Color(0xFF0066FF)],
    [AppTheme.accentGold, const Color(0xFFFF6B00)],
    [AppTheme.accentGreen, const Color(0xFF0088FF)],
    [const Color(0xFFFF00AA), const Color(0xFF8800FF)],
    [const Color(0xFFFF4444), AppTheme.accentGold],
  ];

  void _editProfile() {
    final uCtrl = TextEditingController(text: auth.username.value);
    final eCtrl = TextEditingController(text: auth.email.value);
    final bCtrl = TextEditingController(text: auth.bio.value);
    int selectedAvatar = auth.avatarIndex.value;

    Get.dialog(
      StatefulBuilder(builder: (ctx, setS) {
        return AlertDialog(
          backgroundColor: AppTheme.bgCard,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Edit Profil',
              style: TextStyle(color: AppTheme.textPrimary)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Avatar picker
                const Text('Pilih Avatar',
                    style: TextStyle(
                        color: AppTheme.textSecondary, fontSize: 12)),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _avatarGradients.length,
                    (i) => GestureDetector(
                      onTap: () => setS(() => selectedAvatar = i),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                              colors: _avatarGradients[i],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight),
                          border: selectedAvatar == i
                              ? Border.all(
                                  color: AppTheme.textPrimary, width: 2.5)
                              : null,
                        ),
                        child: const Icon(Icons.person_rounded,
                            color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: uCtrl,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: const InputDecoration(labelText: 'Username'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: eCtrl,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: bCtrl,
                  maxLines: 3,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration:
                      const InputDecoration(labelText: 'Bio (opsional)'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: const Text('Batal',
                  style: TextStyle(color: AppTheme.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () async {
                await auth.updateProfile(
                  newUsername: uCtrl.text.trim(),
                  newEmail: eCtrl.text.trim(),
                  newBio: bCtrl.text.trim(),
                  newAvatarIndex: selectedAvatar,
                );
                Get.back();
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Saya'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: _editProfile,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Avatar
            Obx(() {
              final idx = auth.avatarIndex.value
                  .clamp(0, _avatarGradients.length - 1);
              return Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                      colors: _avatarGradients[idx],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight),
                  boxShadow: [
                    BoxShadow(
                      color: _avatarGradients[idx][0].withOpacity(0.4),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: const Icon(Icons.person_rounded,
                    color: Colors.white, size: 50),
              );
            }),
            const SizedBox(height: 16),
            Obx(() => Text(
                  auth.username.value.isEmpty ? 'User' : auth.username.value,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                )),
            Obx(() => Text(
                  auth.email.value,
                  style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 13),
                )),
            const SizedBox(height: 8),
            Obx(() => auth.bio.value.isNotEmpty
                ? Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.bgSurface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      auth.bio.value,
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                  )
                : const SizedBox()),

            const SizedBox(height: 32),

            // Location Card
            Obx(() => _InfoCard(
                  icon: Icons.location_on_rounded,
                  color: AppTheme.accentGold,
                  title: 'Lokasi Saat Ini (LBS)',
                  value: loc.currentLocation.value,
                  extra: loc.hasPermission.value && loc.latitude.value != 0
                      ? '${loc.latitude.value.toStringAsFixed(4)}°N, ${loc.longitude.value.toStringAsFixed(4)}°E'
                      : null,
                  trailing: IconButton(
                    icon: loc.isLoading.value
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                color: AppTheme.accentGold, strokeWidth: 2))
                        : const Icon(Icons.refresh_rounded,
                            color: AppTheme.accentGold, size: 20),
                    onPressed: loc.getCurrentLocation,
                  ),
                )),
            const SizedBox(height: 14),

            // Settings section
            Container(
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.divider),
              ),
              child: Column(
                children: [
                  _SettingsTile(
                    icon: Icons.notifications_outlined,
                    color: AppTheme.accent,
                    title: 'Notifikasi',
                    subtitle: 'Kelola pengaturan notifikasi',
                    onTap: () {},
                  ),
                  Divider(color: AppTheme.divider, height: 1),
                  _SettingsTile(
                    icon: Icons.info_outline_rounded,
                    color: AppTheme.textSecondary,
                    title: 'Tentang Aplikasi',
                    subtitle: 'SpaceNews v1.0.0 - PAM Praktikum',
                    onTap: () {},
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Logout
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Get.dialog(AlertDialog(
                    backgroundColor: AppTheme.bgCard,
                    title: const Text('Keluar',
                        style: TextStyle(color: AppTheme.textPrimary)),
                    content: const Text('Yakin ingin keluar dari akun?',
                        style: TextStyle(color: AppTheme.textSecondary)),
                    actions: [
                      TextButton(
                          onPressed: () => Get.back(),
                          child: const Text('Batal',
                              style:
                                  TextStyle(color: AppTheme.textSecondary))),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red),
                        onPressed: auth.logout,
                        child: const Text('Keluar'),
                      ),
                    ],
                  ));
                },
                icon: const Icon(Icons.logout_rounded, color: Colors.red),
                label: const Text('Keluar',
                    style: TextStyle(color: Colors.red)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title, value;
  final String? extra;
  final Widget? trailing;

  const _InfoCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
    this.extra,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 11)),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
                if (extra != null)
                  Text(extra!,
                      style: TextStyle(
                          color: color, fontSize: 11)),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title, subtitle;
  final VoidCallback onTap;

  const _SettingsTile(
      {required this.icon,
      required this.color,
      required this.title,
      required this.subtitle,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(title,
          style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle,
          style: const TextStyle(
              color: AppTheme.textSecondary, fontSize: 12)),
      trailing:
          const Icon(Icons.chevron_right_rounded, color: AppTheme.textSecondary),
    );
  }
}
