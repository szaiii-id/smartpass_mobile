import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/config/server_url.dart';
import '../../core/theme/app_theme.dart';
import '../../routes/app_routes.dart';
import '../auth/auth_controller.dart';
import 'server_health_probe.dart';
import 'server_settings_controller.dart';

Future<void> showServerSettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => const ServerSettingsSheet(),
  );
}

class ServerSettingsSheet extends StatefulWidget {
  const ServerSettingsSheet({super.key});

  @override
  State<ServerSettingsSheet> createState() => _ServerSettingsSheetState();
}

class _ServerSettingsSheetState extends State<ServerSettingsSheet> {
  final _formKey = GlobalKey<FormState>();
  late final ServerSettingsController _settings;
  late final TextEditingController _urlController;
  String? _busy;
  String? _feedback;
  bool _feedbackIsError = false;

  @override
  void initState() {
    super.initState();
    _settings = Get.find<ServerSettingsController>();
    _urlController = TextEditingController(text: _settings.baseUrl.value);
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _test() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = 'test';
      _feedback = null;
    });
    try {
      await _settings.testConnection(_urlController.text);
      if (!mounted) return;
      setState(() {
        _busy = null;
        _feedback = 'Terhubung ke server.';
        _feedbackIsError = false;
      });
    } on ServerConfigException catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = null;
        _feedback = error.message;
        _feedbackIsError = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = null;
        _feedback = 'Terjadi kesalahan saat menguji koneksi.';
        _feedbackIsError = true;
      });
    }
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final auth = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>()
        : null;
    final wasLoggedIn = auth?.isLoggedIn ?? false;
    setState(() {
      _busy = 'save';
      _feedback = null;
    });
    try {
      final changed = await _settings.connect(_urlController.text);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      if (changed && wasLoggedIn) {
        Get.offAllNamed(AppRoutes.login);
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            !changed
                ? 'Alamat server tidak berubah.'
                : wasLoggedIn
                ? 'Server diubah. Silakan masuk kembali.'
                : 'Server berhasil diperbarui.',
          ),
        ),
      );
    } on ServerConfigException catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = null;
        _feedback = error.message;
        _feedbackIsError = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = null;
        _feedback = 'Alamat server gagal diperbarui. Coba lagi.';
        _feedbackIsError = true;
      });
    }
  }

  void _useDefault() {
    setState(() {
      _urlController.text = _settings.defaultUrl;
      _feedback = null;
    });
    _formKey.currentState?.validate();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * .86;
    final isDefault = _urlController.text.trim() == _settings.defaultUrl;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(22, 0, 22, 24 + bottomInset),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: colors.brandSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.dns_rounded, color: colors.brand),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Server SmartPass', style: context.display(21)),
                        Text(
                          'Alamat backend aplikasi',
                          style: context.sans(12.5, color: colors.muted),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Tutup',
                    onPressed: _busy == null
                        ? () => Navigator.of(context).pop()
                        : null,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Atur alamat backend yang dipakai aplikasi. Untuk Cloudflare Quick Tunnel, tempel alamat HTTPS dari terminal cloudflared.',
                style: context.sans(13.5, color: colors.muted, height: 1.45),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.brandSoft,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lan_rounded, color: colors.brand),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Server aktif',
                            style: context.sans(
                              12,
                              weight: FontWeight.w600,
                              color: colors.brand,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            serverHostLabel(_settings.baseUrl.value),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.mono(12, color: colors.brand),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('serverUrlField'),
                controller: _urlController,
                keyboardType: TextInputType.url,
                autocorrect: false,
                enableSuggestions: false,
                textInputAction: TextInputAction.done,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                style: context.mono(12.5),
                decoration: InputDecoration(
                  labelText: 'Alamat server',
                  hintText: 'https://nama-acak.trycloudflare.com',
                  filled: true,
                  fillColor: colors.surfaceAlt,
                  prefixIcon: const Icon(Icons.link_rounded, size: 20),
                ),
                validator: (value) => _settings.validateAddress(value ?? ''),
                onChanged: (_) => setState(() => _feedback = null),
                onFieldSubmitted: (_) => _save(),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.warningBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: colors.warning,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Quick Tunnel gratis dan sementara. Alamat berubah setiap cloudflared dijalankan ulang. Laptop dan backend harus tetap menyala.',
                        style: context.sans(
                          12,
                          color: colors.warning,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_feedback != null) ...[
                const SizedBox(height: 12),
                Container(
                  key: const Key('serverFeedback'),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _feedbackIsError
                        ? colors.dangerBg
                        : colors.successBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        _feedbackIsError
                            ? Icons.error_outline_rounded
                            : Icons.check_circle_outline_rounded,
                        color: _feedbackIsError
                            ? colors.danger
                            : colors.success,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _feedback!,
                          style: context.sans(
                            12.5,
                            weight: FontWeight.w600,
                            color: _feedbackIsError
                                ? colors.danger
                                : colors.success,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 18),
              OutlinedButton.icon(
                key: const Key('testServerButton'),
                onPressed: _busy == null ? _test : null,
                icon: _busy == 'test'
                    ? SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.brand,
                        ),
                      )
                    : const Icon(Icons.wifi_tethering_rounded, size: 18),
                label: Text(
                  _busy == 'test' ? 'Menguji koneksi...' : 'Uji koneksi',
                ),
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                key: const Key('saveServerButton'),
                onPressed: _busy == null ? _save : null,
                icon: _busy == 'save'
                    ? SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.onBrand,
                        ),
                      )
                    : const Icon(Icons.check_rounded, size: 19),
                label: Text(
                  _busy == 'save' ? 'Menyimpan...' : 'Simpan & gunakan',
                ),
              ),
              TextButton(
                key: const Key('defaultServerButton'),
                onPressed: _busy == null && !isDefault ? _useDefault : null,
                child: const Text('Pakai alamat bawaan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
