import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_mode_button.dart';
import '../../core/widgets/event_artwork.dart';
import '../server_settings/server_settings_sheet.dart';
import 'auth_controller.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final auth = Get.find<AuthController>();
    final ok = await auth.login(
      _emailController.text.trim(),
      _passwordController.text,
    );
    if (!ok && mounted) {
      Get.snackbar(
        'Login Gagal',
        auth.errorMessage.value ?? 'Email atau password salah',
        backgroundColor: context.colors.dangerBg,
        colorText: context.colors.danger,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 14,
        duration: const Duration(seconds: 4),
      );
    }
  }

  void _fillDemo(String email) {
    _emailController.text = email;
    _passwordController.text = 'password123';
    _formKey.currentState?.validate();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final auth = Get.find<AuthController>();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: LayoutBuilder(
          builder: (context, bounds) {
            final height = (bounds.maxHeight * .62).clamp(320.0, 590.0);
            final heroWidth =
                (bounds.maxWidth * MediaQuery.devicePixelRatioOf(context))
                    .ceil();
            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Stack(
                children: [
                  Positioned.fill(
                    bottom: null,
                    child: SizedBox(
                      height: height,
                      child: Image.asset(
                        EventArtwork.login,
                        cacheWidth: heroWidth,
                        fit: BoxFit.cover,
                        alignment: Alignment.bottomCenter,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                  Positioned.fill(
                    bottom: null,
                    child: Container(
                      height: height * .77,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            colors.inverseSurface,
                            colors.inverseSurface.withValues(alpha: .76),
                            colors.inverseSurface.withValues(alpha: 0),
                          ],
                          stops: const [0, .61, 1],
                        ),
                      ),
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 500),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 22),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: height - 36,
                                ),
                                child: SafeArea(
                                  bottom: false,
                                  child: _Welcome(compact: height < 410),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: colors.surface.withValues(alpha: .97),
                                  borderRadius: BorderRadius.circular(25),
                                ),
                                child: _credentials(context),
                              ),
                              const SizedBox(height: 16),
                              Obx(
                                () => FilledButton(
                                  key: const Key('loginButton'),
                                  onPressed: auth.isLoading.value
                                      ? null
                                      : _submit,
                                  child: auth.isLoading.value
                                      ? SizedBox.square(
                                          dimension: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: colors.onBrand,
                                          ),
                                        )
                                      : const Text('Masuk'),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                children: [
                                  TextButton(
                                    onPressed: () =>
                                        _fillDemo('customer@smartpass.id'),
                                    child: const Text('Demo pembeli'),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        _fillDemo('officer@smartpass.id'),
                                    child: const Text('Demo petugas'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              TextButton.icon(
                                key: const Key('serverSettingsButton'),
                                onPressed: () =>
                                    showServerSettingsSheet(context),
                                icon: const Icon(Icons.dns_outlined, size: 18),
                                label: const Text('Atur server'),
                              ),
                              const SizedBox(height: 6),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _credentials(BuildContext context) {
    final colors = context.colors;
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          children: [
            TextFormField(
              key: const Key('emailField'),
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.username],
              style: context.sans(14),
              decoration: InputDecoration(
                labelText: 'Email',
                filled: true,
                fillColor: colors.surfaceAlt,
                prefixIcon: const Icon(Icons.mail_outline, size: 21),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Email wajib diisi'
                  : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              key: const Key('passwordField'),
              controller: _passwordController,
              obscureText: _obscure,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onFieldSubmitted: (_) => _submit(),
              style: context.sans(14),
              decoration: InputDecoration(
                labelText: 'Kata sandi',
                filled: true,
                fillColor: colors.surfaceAlt,
                prefixIcon: const Icon(Icons.lock_outline, size: 21),
                suffixIcon: IconButton(
                  tooltip: _obscure
                      ? 'Tampilkan password'
                      : 'Sembunyikan password',
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                  ),
                ),
              ),
              validator: (value) => value == null || value.isEmpty
                  ? 'Password wajib diisi'
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome({required this.compact});
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final foreground = context.colors.onInverseSurface;
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 12, 0, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(EventArtwork.logo, width: 38, height: 38),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  'SmartPass',
                  style: context.display(23, color: foreground),
                ),
              ),
              ThemeModeButton(color: foreground),
            ],
          ),
          SizedBox(height: compact ? 10 : 28),
          Text(
            'Selamat datang\nkembali.',
            style: context.display(
              compact ? 28 : 35,
              color: foreground,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Masuk untuk melihat tiket Anda.',
            style: context.sans(15, color: foreground),
          ),
        ],
      ),
    );
  }
}
