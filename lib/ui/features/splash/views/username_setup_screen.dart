import 'package:flutter/material.dart';

import '../../../../data/repositories/progress_repository.dart';
import '../../../core/theme.dart';
import '../../home/views/home_screen.dart';

/// İlk açılışta (tanıtım ekranından hemen sonra) oyuncunun kendi kullanıcı
/// adını belirlediği ekran. Ana menüden ad değiştirmek için de açılabilir.
class UsernameSetupScreen extends StatefulWidget {
  const UsernameSetupScreen({
    super.key,
    required this.progressRepository,
    this.openedFromHome = false,
    this.initialUsername = '',
  });

  static const int minUsernameLength = 2;
  static const int maxUsernameLength = 20;

  final ProgressRepository progressRepository;
  final bool openedFromHome;
  final String initialUsername;

  @override
  State<UsernameSetupScreen> createState() => _UsernameSetupScreenState();
}

class _UsernameSetupScreenState extends State<UsernameSetupScreen> {
  late final TextEditingController _controller;
  String? _errorText;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialUsername);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _normalize(String raw) {
    return raw.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  Future<void> _submit() async {
    if (_saving) return;
    final cleaned = _normalize(_controller.text);
    if (cleaned.length < UsernameSetupScreen.minUsernameLength) {
      setState(() {
        _errorText =
            'En az ${UsernameSetupScreen.minUsernameLength} karakterli bir kullanıcı adı yaz.';
      });
      return;
    }
    if (cleaned.length > UsernameSetupScreen.maxUsernameLength) {
      setState(() {
        _errorText =
            'Kullanıcı adı en fazla ${UsernameSetupScreen.maxUsernameLength} karakter olabilir.';
      });
      return;
    }

    setState(() {
      _saving = true;
      _errorText = null;
    });

    await widget.progressRepository.setPlayerUsername(cleaned);
    if (!mounted) return;

    if (widget.openedFromHome) {
      Navigator.of(context).pop(cleaned);
      return;
    }

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 320),
        pageBuilder: (_, _, _) =>
            HomeScreen(progressRepository: widget.progressRepository),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.openedFromHome
          ? AppBar(
              title: const Text(
                'Kullanıcı Adı',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            )
          : null,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: KiraathaneTheme.cardDark,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: KiraathaneTheme.amberGold,
                    width: 1.8,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: KiraathaneTheme.amberGold.withValues(
                          alpha: 0.16,
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: KiraathaneTheme.amberGold,
                          width: 1.5,
                        ),
                      ),
                      child: const Icon(
                        Icons.badge_rounded,
                        color: KiraathaneTheme.amberGold,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.openedFromHome
                          ? 'Kullanıcı Adını Güncelle'
                          : 'Simitçi Adını Oluştur!',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w900,
                        color: KiraathaneTheme.creamText,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Oyuna başlamadan önce sana nasıl seslenelim? '
                      'Kullanıcı adını yalnızca bir kez oluşturabilirsin, daha sonra değiştirilemez.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.0,
                        color: Color(0xFFF3E3D3),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      key: const Key('username_input_field'),
                      controller: _controller,
                      maxLength: UsernameSetupScreen.maxUsernameLength,
                      textInputAction: TextInputAction.done,
                      autofocus: !widget.openedFromHome,
                      style: const TextStyle(
                        color: KiraathaneTheme.creamText,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Örn: UstaSimitçi',
                        hintStyle: const TextStyle(
                          color: Colors.white38,
                          fontWeight: FontWeight.w500,
                        ),
                        prefixIcon: const Icon(
                          Icons.person_rounded,
                          color: KiraathaneTheme.amberGold,
                        ),
                        filled: true,
                        fillColor: const Color(0xFF1F130C),
                        counterStyle: const TextStyle(
                          color: Colors.white54,
                          fontSize: 11,
                        ),
                        errorText: _errorText,
                        errorStyle: const TextStyle(
                          color: Color(0xFFFCA5A5),
                          fontWeight: FontWeight.w700,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: KiraathaneTheme.cardBorder,
                            width: 1.4,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: KiraathaneTheme.amberGold,
                            width: 1.8,
                          ),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: Color(0xFFEF4444),
                            width: 1.5,
                          ),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: Color(0xFFEF4444),
                            width: 1.8,
                          ),
                        ),
                      ),
                      onChanged: (_) {
                        if (_errorText != null) {
                          setState(() => _errorText = null);
                        }
                      },
                      onSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        key: const Key('username_submit_button'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: KiraathaneTheme.amberGold,
                          foregroundColor: const Color(0xFF1C120B),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: _saving ? null : _submit,
                        icon: Icon(
                          widget.openedFromHome
                              ? Icons.check_rounded
                              : Icons.play_arrow_rounded,
                          size: 22,
                        ),
                        label: Text(
                          widget.openedFromHome ? 'Kaydet' : 'Oyuna Başla!',
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
