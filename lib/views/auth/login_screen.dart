import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../utils/app_routes.dart';
import '../../utils/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  final auth = Get.find<AuthController>();

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _login() async {
    FocusScope.of(context).unfocus();
    final ok =
        await auth.login(uname: _userCtrl.text.trim(), password: _passCtrl.text);
    if (ok) Get.offAllNamed(AppRoutes.main);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Starfield background
          Positioned.fill(
            child: CustomPaint(painter: _StarPainter()),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 60),
                  // Logo
                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppTheme.bgCard,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.accent, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.accent.withOpacity(0.25),
                            blurRadius: 25,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.rocket_launch_rounded,
                          color: AppTheme.accent, size: 38),
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'Selamat\nDatang Kembali',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Masuk untuk menjelajahi berita luar angkasa',
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                  ),
                  const SizedBox(height: 40),
                  // Form
                  TextField(
                    controller: _userCtrl,
                    style: const TextStyle(color: AppTheme.textPrimary),
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _passCtrl,
                    obscureText: _obscure,
                    style: const TextStyle(color: AppTheme.textPrimary),
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                      suffixIcon: IconButton(
                        icon: Icon(_obscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined),
                        onPressed: () => setState(() => _obscure = !_obscure),
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    onSubmitted: (_) => _login(),
                  ),
                  const SizedBox(height: 32),
                  Obx(() => SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: auth.isLoading.value ? null : _login,
                          child: auth.isLoading.value
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                      color: AppTheme.bgDark, strokeWidth: 2.5))
                              : const Text('MASUK'),
                        ),
                      )),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Belum punya akun? ',
                          style: TextStyle(color: AppTheme.textSecondary)),
                      GestureDetector(
                        onTap: () => Get.toNamed(AppRoutes.register),
                        child: const Text(
                          'Daftar Sekarang',
                          style: TextStyle(
                            color: AppTheme.accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Simple star background painter
class _StarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x33FFFFFF);
    final stars = [
      Offset(0.1, 0.1), Offset(0.3, 0.05), Offset(0.6, 0.15),
      Offset(0.85, 0.08), Offset(0.2, 0.3), Offset(0.7, 0.25),
      Offset(0.5, 0.4), Offset(0.9, 0.35), Offset(0.15, 0.6),
      Offset(0.45, 0.7), Offset(0.75, 0.65), Offset(0.95, 0.75),
      Offset(0.08, 0.85), Offset(0.35, 0.9), Offset(0.65, 0.88),
    ];
    for (final s in stars) {
      canvas.drawCircle(
          Offset(s.dx * size.width, s.dy * size.height), 1.5, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
