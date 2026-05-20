import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_routes.dart';
import '../services/notification_service.dart';

class AuthController extends GetxController {
  static const _keyUsername = 'username';
  static const _keyPassword = 'password';
  static const _keyLoggedIn = 'is_logged_in';
  static const _keyEmail = 'email';
  static const _keyBio = 'bio';
  static const _keyAvatarIndex = 'avatar_index';

  final RxString username = ''.obs;
  final RxString email = ''.obs;
  final RxString bio = ''.obs;
  final RxInt avatarIndex = 0.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    username.value = prefs.getString(_keyUsername) ?? '';
    email.value = prefs.getString(_keyEmail) ?? '';
    bio.value = prefs.getString(_keyBio) ?? '';
    avatarIndex.value = prefs.getInt(_keyAvatarIndex) ?? 0;
  }

  Future<bool> register({
    required String uname,
    required String emailVal,
    required String password,
  }) async {
    if (uname.isEmpty || emailVal.isEmpty || password.isEmpty) {
      Get.snackbar('Error', 'Semua field harus diisi',
          snackPosition: SnackPosition.BOTTOM);
      return false;
    }
    if (password.length < 6) {
      Get.snackbar('Error', 'Password minimal 6 karakter',
          snackPosition: SnackPosition.BOTTOM);
      return false;
    }

    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 500));

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUsername, uname);
    await prefs.setString(_keyEmail, emailVal);
    await prefs.setString(_keyPassword, password);

    username.value = uname;
    email.value = emailVal;

    isLoading.value = false;

    await NotificationService.instance.showNotification(
      id: 1,
      title: '🚀 Selamat datang, $uname!',
      body: 'Akun kamu berhasil dibuat. Selamat menjelajahi berita luar angkasa!',
    );

    return true;
  }

  Future<bool> login({
    required String uname,
    required String password,
  }) async {
    if (uname.isEmpty || password.isEmpty) {
      Get.snackbar('Error', 'Username dan password harus diisi',
          snackPosition: SnackPosition.BOTTOM);
      return false;
    }

    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 600));

    final prefs = await SharedPreferences.getInstance();
    final savedUser = prefs.getString(_keyUsername) ?? '';
    final savedPass = prefs.getString(_keyPassword) ?? '';

    if (savedUser != uname || savedPass != password) {
      isLoading.value = false;
      Get.snackbar('Login Gagal', 'Username atau password salah',
          snackPosition: SnackPosition.BOTTOM);
      return false;
    }

    await prefs.setBool(_keyLoggedIn, true);
    username.value = uname;
    email.value = prefs.getString(_keyEmail) ?? '';
    bio.value = prefs.getString(_keyBio) ?? '';
    avatarIndex.value = prefs.getInt(_keyAvatarIndex) ?? 0;
    isLoading.value = false;

    await NotificationService.instance.showNotification(
      id: 2,
      title: '👋 Halo, $uname!',
      body: 'Kamu berhasil login. Cek berita luar angkasa terbaru!',
    );

    return true;
  }

  Future<void> updateProfile({
    required String newUsername,
    required String newEmail,
    required String newBio,
    required int newAvatarIndex,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUsername, newUsername);
    await prefs.setString(_keyEmail, newEmail);
    await prefs.setString(_keyBio, newBio);
    await prefs.setInt(_keyAvatarIndex, newAvatarIndex);

    username.value = newUsername;
    email.value = newEmail;
    bio.value = newBio;
    avatarIndex.value = newAvatarIndex;

    Get.snackbar('Sukses', 'Profil berhasil diperbarui',
        snackPosition: SnackPosition.BOTTOM);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLoggedIn, false);
    username.value = '';
    Get.offAllNamed(AppRoutes.login);
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyLoggedIn) ?? false;
  }
}
