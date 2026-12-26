import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/app_config.dart';
import '../../../../data/altin_gunu_level_catalog.dart';
import '../../../../data/asker_ugurlama_level_catalog.dart';
import '../../../../data/bayram_level_catalog.dart';
import '../../../../data/dugun_level_catalog.dart';
import '../../../../data/hamam_level_catalog.dart';
import '../../../../data/level_catalog.dart';
import '../../../../data/mahalle_maci_level_catalog.dart';
import '../../../../data/pazar_level_catalog.dart';
import '../../../../data/piknik_level_catalog.dart';
import '../../../../data/repositories/daily_wheel_repository.dart';
import '../../../../data/repositories/progress_repository.dart';
import '../../../../data/services/ad_consent_service.dart';
import '../../../../data/services/menu_music_service.dart';
import '../../../../data/services/rewarded_ad_service.dart';
import '../../../../data/vapur_level_catalog.dart';
import '../../../../domain/models/cosmetics.dart';
import '../../../../domain/models/daily_wheel_models.dart';
import '../../../core/daily_wheel_dialog.dart';
import '../../../core/theme.dart';
import '../../altin_gunu/views/altin_gunu_game_screen.dart';
import '../../altin_gunu/views/altin_gunu_level_select_screen.dart';
import '../../anitkabir/views/anitkabir_game_screen.dart';
import '../../asker_ugurlama/views/asker_ugurlama_game_screen.dart';
import '../../asker_ugurlama/views/asker_ugurlama_level_select_screen.dart';
import '../../bayram/views/bayram_game_screen.dart';
import '../../bayram/views/bayram_level_select_screen.dart';
import '../../dugun/views/dugun_game_screen.dart';
import '../../dugun/views/dugun_level_select_screen.dart';
import '../../game/views/game_screen.dart';
import 'endless_practice_screen.dart';
import '../../hamam/views/hamam_game_screen.dart';
import '../../hamam/views/hamam_level_select_screen.dart';
import '../../levels/views/level_select_screen.dart';
import '../../mahalle_maci/views/mahalle_maci_game_screen.dart';
import '../../mahalle_maci/views/mahalle_maci_level_select_screen.dart';
import '../../pazar/views/pazar_game_screen.dart';
import '../../pazar/views/pazar_level_select_screen.dart';
import '../../piknik/views/piknik_game_screen.dart';
import '../../piknik/views/piknik_level_select_screen.dart';
import '../../splash/views/intro_screen.dart';
import '../../vapur/views/vapur_game_screen.dart';
import '../../vapur/views/vapur_level_select_screen.dart';

/// "Simit-chi" mobil oyununun ana giriş ekranı.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.progressRepository,
    this.consentService,
    this.privacyPolicyUrlOverride,
  });

  final ProgressRepository progressRepository;
  final AdConsentService? consentService;
  final String? privacyPolicyUrlOverride;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _highestUnlocked = 1;
  int _totalStars = 0;
  int _vapurHighestUnlocked = 1;
  int _vapurTotalStars = 0;
  int _pazarHighestUnlocked = 1;
  int _pazarTotalStars = 0;
  int _hamamHighestUnlocked = 1;
  int _hamamTotalStars = 0;
  int _piknikHighestUnlocked = 1;
  int _piknikTotalStars = 0;
  int _dugunHighestUnlocked = 1;
  int _dugunTotalStars = 0;
  int _bayramHighestUnlocked = 1;
  int _bayramTotalStars = 0;
  int _altinGunuHighestUnlocked = 1;
  int _altinGunuTotalStars = 0;
  int _mahalleMaciHighestUnlocked = 1;
  int _mahalleMaciTotalStars = 0;
  int _askerUgurlamaHighestUnlocked = 1;
  int _askerUgurlamaTotalStars = 0;
  int _allChaptersStars = 0;
  int _totalSimitsServed = 0;
  bool _finalUnlocked = false;
  bool _finalCompleted = false;
  int _endlessBest = 0;
  bool _aimAssist = true;
  bool _soundEnabled = true;
  bool _menuMusicEnabled = true;
  bool _tutorialSeen = false;
  bool _privacyOptionsRequired = false;
  bool _celebrationDialogOpen = false;
  bool _isNavigating = false;
  String _playerUsername = '';
  Map<String, ChapterUnlockState> _unlockStates = const {};
  CosmeticLoadout _loadout = CosmeticLoadout.defaultLoadout;
  final DailyWheelRepository _dailyWheelRepository = DailyWheelRepository();
  DailyWheelState? _dailyWheelState;

  ChapterUnlockState _unlockStateFor(String chapterId) =>
      _unlockStates[chapterId] ??
      const ChapterUnlockState(prevCompletedLevels: 0, prevStars: 0);

  AdConsentService get _consent =>
      widget.consentService ?? AdConsentService.instance;

  String get _privacyUrl =>
      (widget.privacyPolicyUrlOverride ?? AppConfig.privacyPolicyUrl).trim();

  @override
  void initState() {
    super.initState();
    _consent.consentUpdateNotifier.addListener(_onConsentUpdated);
    _refresh();
  }

  @override
  void dispose() {
    _consent.consentUpdateNotifier.removeListener(_onConsentUpdated);
    super.dispose();
  }

  Future<void> _onConsentUpdated() async {
    final privacyOptionsReq = await _consent.isPrivacyOptionsRequired();
    if (!mounted || privacyOptionsReq == _privacyOptionsRequired) return;
    setState(() {
      _privacyOptionsRequired = privacyOptionsReq;
    });
  }

  Future<void> _refresh() async {
    final unlocked = await widget.progressRepository.getHighestUnlockedLevel();
    final stars = await widget.progressRepository.getTotalStars();
    final vapurUnlockedLvl = await widget.progressRepository
        .getVapurHighestUnlockedLevel();
    final vapurStars = await widget.progressRepository.getVapurTotalStars();
    final pazarUnlockedLvl = await widget.progressRepository
        .getPazarHighestUnlockedLevel();
    final pazarStars = await widget.progressRepository.getPazarTotalStars();
    final hamamUnlockedLvl = await widget.progressRepository
        .getHamamHighestUnlockedLevel();
    final hamamStars = await widget.progressRepository.getHamamTotalStars();
    final piknikUnlockedLvl = await widget.progressRepository
        .getPiknikHighestUnlockedLevel();
    final piknikStars = await widget.progressRepository.getPiknikTotalStars();
    final dugunUnlockedLvl = await widget.progressRepository
        .getDugunHighestUnlockedLevel();
    final dugunStars = await widget.progressRepository.getDugunTotalStars();
    final bayramUnlockedLvl = await widget.progressRepository
        .getBayramHighestUnlockedLevel();
    final bayramStars = await widget.progressRepository.getBayramTotalStars();
    final altinGunuUnlockedLvl = await widget.progressRepository
        .getAltinGunuHighestUnlockedLevel();
    final altinGunuStars = await widget.progressRepository
        .getAltinGunuTotalStars();
    final mahalleMaciUnlockedLvl = await widget.progressRepository
        .getMahalleMaciHighestUnlockedLevel();
    final mahalleMaciStars = await widget.progressRepository
        .getMahalleMaciTotalStars();
    final askerUnlockedLvl = await widget.progressRepository
        .getAskerUgurlamaHighestUnlockedLevel();
    final askerStars = await widget.progressRepository
        .getAskerUgurlamaTotalStars();
    final allStars = await widget.progressRepository.getAllChaptersTotalStars();
    final totalSimits = await widget.progressRepository.getTotalSimitsServed();
    final finalUnlocked = await widget.progressRepository
        .isFinalChapterUnlocked();
    final unlockStates = await widget.progressRepository
        .loadChapterUnlockStates();
    final finalDone = await widget.progressRepository.isAnitkabirCompleted();
    final endlessBest = await widget.progressRepository.getEndlessBestScore();
    final assist = await widget.progressRepository.getAimAssist();
    final sound = await widget.progressRepository.getSoundEnabled();
    final menuMusic = await widget.progressRepository.getMenuMusicEnabled();
    final tutSeen = await widget.progressRepository.getTutorialSeen();
    final playerUsername = await widget.progressRepository.getPlayerUsername();
    final loadout = await widget.progressRepository.loadCosmeticLoadout();
    final privacyOptionsReq = await _consent.isPrivacyOptionsRequired();
    final newlyUnlocked = await widget.progressRepository
        .consumeNewlyUnlockedChapters();
    final dailyWheel = await _dailyWheelRepository.loadState();
    if (!mounted) return;
    setState(() {
      _dailyWheelState = dailyWheel;
      _highestUnlocked = unlocked;
      _totalStars = stars;
      _vapurHighestUnlocked = vapurUnlockedLvl;
      _vapurTotalStars = vapurStars;
      _pazarHighestUnlocked = pazarUnlockedLvl;
      _pazarTotalStars = pazarStars;
      _hamamHighestUnlocked = hamamUnlockedLvl;
      _hamamTotalStars = hamamStars;
      _piknikHighestUnlocked = piknikUnlockedLvl;
      _piknikTotalStars = piknikStars;
      _dugunHighestUnlocked = dugunUnlockedLvl;
      _dugunTotalStars = dugunStars;
      _bayramHighestUnlocked = bayramUnlockedLvl;
      _bayramTotalStars = bayramStars;
      _altinGunuHighestUnlocked = altinGunuUnlockedLvl;
      _altinGunuTotalStars = altinGunuStars;
      _mahalleMaciHighestUnlocked = mahalleMaciUnlockedLvl;
      _mahalleMaciTotalStars = mahalleMaciStars;
      _askerUgurlamaHighestUnlocked = askerUnlockedLvl;
      _askerUgurlamaTotalStars = askerStars;
      _allChaptersStars = allStars;
      _totalSimitsServed = totalSimits;
      _finalUnlocked = finalUnlocked;
      _unlockStates = unlockStates;
      _finalCompleted = finalDone;
      _endlessBest = endlessBest;
      _playerUsername = playerUsername;
      _aimAssist = assist;
      _soundEnabled = sound;
      _menuMusicEnabled = menuMusic;
      _tutorialSeen = tutSeen;
      _privacyOptionsRequired = privacyOptionsReq;
      _loadout = loadout;
    });
    MenuMusicService.instance.setEnabled(menuMusic);
    if (newlyUnlocked.isNotEmpty && !_celebrationDialogOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showUnlockCelebration(newlyUnlocked);
      });
    }
  }

  Future<void> _toggleMenuMusic() async {
    final next = !_menuMusicEnabled;
    setState(() => _menuMusicEnabled = next);
    await widget.progressRepository.setMenuMusicEnabled(next);
  }

  List<UnlockedChapterEntry> _unlockedChaptersForWheel() {
    final entries = <UnlockedChapterEntry>[
      const UnlockedChapterEntry(
        slug: 'kiraathane',
        name: 'Kıraathane',
        wheelLabel: 'Kıraathane',
        color: Color(0xFFD97706),
      ),
    ];
    if (_unlockStateFor('vapur').isUnlocked) {
      entries.add(
        const UnlockedChapterEntry(
          slug: 'vapur',
          name: 'Vapur',
          wheelLabel: 'Vapur',
          color: Color(0xFF0284C7),
        ),
      );
    }
    if (_unlockStateFor('pazar').isUnlocked) {
      entries.add(
        const UnlockedChapterEntry(
          slug: 'pazar',
          name: 'Semt Pazarı',
          wheelLabel: 'Semt\nPazarı',
          color: Color(0xFF16A34A),
        ),
      );
    }
    if (_unlockStateFor('hamam').isUnlocked) {
      entries.add(
        const UnlockedChapterEntry(
          slug: 'hamam',
          name: 'Türk Hamamı',
          wheelLabel: 'Türk\nHamamı',
          color: Color(0xFF0D9488),
        ),
      );
    }
    if (_unlockStateFor('piknik').isUnlocked) {
      entries.add(
        const UnlockedChapterEntry(
          slug: 'piknik',
          name: 'Göl Kenarı Pikniği',
          wheelLabel: 'Piknik',
          color: Color(0xFF65A30D),
        ),
      );
    }
    if (_unlockStateFor('dugun').isUnlocked) {
      entries.add(
        const UnlockedChapterEntry(
          slug: 'dugun',
          name: 'Köy Düğünü',
          wheelLabel: 'Köy\nDüğünü',
          color: Color(0xFFE11D48),
        ),
      );
    }
    if (_unlockStateFor('bayram').isUnlocked) {
      entries.add(
        const UnlockedChapterEntry(
          slug: 'bayram',
          name: 'Bayram Sabahı',
          wheelLabel: 'Bayram',
          color: Color(0xFF0891B2),
        ),
      );
    }
    if (_unlockStateFor('altin_gunu').isUnlocked) {
      entries.add(
        const UnlockedChapterEntry(
          slug: 'altin_gunu',
          name: 'Altın Günü',
          wheelLabel: 'Altın\nGünü',
          color: Color(0xFFCA8A04),
        ),
      );
    }
    if (_unlockStateFor('mahalle_maci').isUnlocked) {
      entries.add(
        const UnlockedChapterEntry(
          slug: 'mahalle_maci',
          name: 'Mahalle Maçı',
          wheelLabel: 'Mahalle\nMaçı',
          color: Color(0xFFEA580C),
        ),
      );
    }
    if (_unlockStateFor('asker_ugurlama').isUnlocked) {
      entries.add(
        const UnlockedChapterEntry(
          slug: 'asker_ugurlama',
          name: 'Asker Uğurlaması',
          wheelLabel: 'Asker',
          color: Color(0xFFDC2626),
        ),
      );
    }
    return entries;
  }

  Future<void> _openDailyQuestWheel() async {
    final result = await showDialog<DailyWheelState>(
      context: context,
      builder: (_) => DailyQuestWheelDialog(
        unlockedChapters: _unlockedChaptersForWheel(),
        repository: _dailyWheelRepository,
        completedQuestIds: _dailyWheelState?.completedQuestIds ?? const <int>{},
      ),
    );
    if (mounted && result != null) {
      setState(() => _dailyWheelState = result);
    }
  }

  Future<void> _openDailyGiftWheel() async {
    final adService = GoogleRewardedAdService();
    try {
      final result = await showDialog<DailyWheelState>(
        context: context,
        builder: (_) => DailyGiftWheelDialog(
          repository: _dailyWheelRepository,
          adController: adService,
        ),
      );
      if (mounted && result != null) {
        setState(() => _dailyWheelState = result);
      }
    } finally {
      adService.dispose();
    }
  }

  Future<void> _jumpToDailyChapter(String slug) async {
    if (_dailyWheelState?.quest.kind == DailyWheelQuestKind.endlessScore) {
      await _pushGuarded(
        MaterialPageRoute<bool>(
          builder: (_) => GameScreen(
            level: LevelCatalog.endlessLevel,
            progressRepository: widget.progressRepository,
            initialAimAssist: _aimAssist,
            initialSoundEnabled: _soundEnabled,
            cosmetics: _loadout,
          ),
        ),
      );
      return;
    }
    switch (slug) {
      case 'vapur':
        await _playCurrentVapurLevel();
      case 'pazar':
        await _playPazarPilot(_pazarHighestUnlocked);
      case 'hamam':
        await _playHamamPilot(_hamamHighestUnlocked);
      case 'piknik':
        await _playPiknikLevel(_piknikHighestUnlocked);
      case 'dugun':
        await _playDugunLevel(_dugunHighestUnlocked);
      case 'bayram':
        await _playBayramLevel(_bayramHighestUnlocked);
      case 'altin_gunu':
        await _playAltinGunuLevel(_altinGunuHighestUnlocked);
      case 'mahalle_maci':
        await _playMahalleMaciLevel(_mahalleMaciHighestUnlocked);
      case 'asker_ugurlama':
        await _playAskerUgurlamaLevel(_askerUgurlamaHighestUnlocked);
      default:
        await _playCurrentLevel();
    }
  }

  Future<void> _showUnlockCelebration(
    List<ChapterUnlockCelebration> chapters,
  ) async {
    if (_celebrationDialogOpen || !mounted) return;
    _celebrationDialogOpen = true;
    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            key: const Key('chapter_unlock_celebration_dialog'),
            backgroundColor: KiraathaneTheme.cardDark,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(
                color: KiraathaneTheme.amberGold,
                width: 1.8,
              ),
            ),
            title: const Row(
              children: [
                Icon(Icons.auto_awesome_rounded, color: Color(0xFFFACC15)),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Yeni Bölüm Açıldı!',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: KiraathaneTheme.creamText,
                    ),
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: chapters
                    .map(
                      (c) => Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1F130C),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: KiraathaneTheme.amberGold.withValues(
                              alpha: 0.55,
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${c.title} (${c.requiredStars} ★)',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFFFDE047),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              c.subtitle,
                              style: const TextStyle(
                                fontSize: 12.2,
                                color: KiraathaneTheme.warmSubtext,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Harika!'),
                ),
              ),
            ],
          );
        },
      );
    } finally {
      _celebrationDialogOpen = false;
    }
  }

  Future<void> _pushGuarded<T>(Route<T> route) async {
    if (_isNavigating || !mounted) return;
    _isNavigating = true;
    try {
      await Navigator.of(context).push(route);
    } finally {
      _isNavigating = false;
    }
    if (mounted) {
      await _refresh();
    }
  }

  Future<void> _playCurrentLevel() async {
    final def = LevelCatalog.byNumber(_highestUnlocked);
    await _pushGuarded(
      MaterialPageRoute<bool>(
        builder: (_) => GameScreen(
          level: def,
          progressRepository: widget.progressRepository,
          initialAimAssist: _aimAssist,
          initialSoundEnabled: _soundEnabled,
          showTutorialOnStart: !_tutorialSeen && def.levelNumber == 1,
          cosmetics: _loadout,
        ),
      ),
    );
  }

  Future<void> _playEndlessMode() async {
    await _pushGuarded(
      MaterialPageRoute<void>(
        builder: (_) => EndlessPracticeScreen(
          progressRepository: widget.progressRepository,
          initialAimAssist: _aimAssist,
          initialSoundEnabled: _soundEnabled,
          cosmetics: _loadout,
          endlessBest: _endlessBest,
        ),
      ),
    );
  }

  Future<void> _playCurrentVapurLevel() async {
    final def = VapurLevelCatalog.byNumber(_vapurHighestUnlocked);
    await _pushGuarded(
      MaterialPageRoute<bool>(
        builder: (_) => VapurGameScreen(
          level: def,
          progressRepository: widget.progressRepository,
          initialAimAssist: _aimAssist,
          initialSoundEnabled: _soundEnabled,
          cosmetics: _loadout,
        ),
      ),
    );
  }

  Future<void> _openVapurChapter() async {
    await _pushGuarded(
      MaterialPageRoute<void>(
        builder: (_) => VapurLevelSelectScreen(
          progressRepository: widget.progressRepository,
        ),
      ),
    );
  }

  Future<void> _playPazarPilot(int levelNumber) async {
    final def = PazarLevelCatalog.byNumber(levelNumber);
    await _pushGuarded(
      MaterialPageRoute<bool>(
        builder: (_) => PazarGameScreen(
          level: def,
          progressRepository: widget.progressRepository,
          initialAimAssist: _aimAssist,
          initialSoundEnabled: _soundEnabled,
          cosmetics: _loadout,
        ),
      ),
    );
  }

  Future<void> _openPazarChapter() async {
    await _pushGuarded(
      MaterialPageRoute<void>(
        builder: (_) => PazarLevelSelectScreen(
          progressRepository: widget.progressRepository,
        ),
      ),
    );
  }

  Future<void> _playHamamPilot(int levelNumber) async {
    final def = HamamLevelCatalog.byNumber(levelNumber);
    await _pushGuarded(
      MaterialPageRoute<bool>(
        builder: (_) => HamamGameScreen(
          level: def,
          progressRepository: widget.progressRepository,
          initialAimAssist: _aimAssist,
          initialSoundEnabled: _soundEnabled,
          cosmetics: _loadout,
        ),
      ),
    );
  }

  Future<void> _openHamamChapter() async {
    await _pushGuarded(
      MaterialPageRoute<void>(
        builder: (_) => HamamLevelSelectScreen(
          progressRepository: widget.progressRepository,
        ),
      ),
    );
  }

  Future<void> _playPiknikLevel(int levelNumber) async {
    final def = PiknikLevelCatalog.byNumber(levelNumber);
    await _pushGuarded(
      MaterialPageRoute<bool>(
        builder: (_) => PiknikGameScreen(
          level: def,
          progressRepository: widget.progressRepository,
          initialAimAssist: _aimAssist,
          initialSoundEnabled: _soundEnabled,
          cosmetics: _loadout,
        ),
      ),
    );
  }

  Future<void> _openPiknikChapter() async {
    await _pushGuarded(
      MaterialPageRoute<void>(
        builder: (_) => PiknikLevelSelectScreen(
          progressRepository: widget.progressRepository,
        ),
      ),
    );
  }

  Future<void> _playDugunLevel(int levelNumber) async {
    final def = DugunLevelCatalog.byNumber(levelNumber);
    await _pushGuarded(
      MaterialPageRoute<bool>(
        builder: (_) => DugunGameScreen(
          level: def,
          progressRepository: widget.progressRepository,
          initialAimAssist: _aimAssist,
          initialSoundEnabled: _soundEnabled,
          cosmetics: _loadout,
        ),
      ),
    );
  }

  Future<void> _openDugunChapter() async {
    await _pushGuarded(
      MaterialPageRoute<void>(
        builder: (_) => DugunLevelSelectScreen(
          progressRepository: widget.progressRepository,
        ),
      ),
    );
  }

  Future<void> _playBayramLevel(int levelNumber) async {
    final def = BayramLevelCatalog.byNumber(levelNumber);
    await _pushGuarded(
      MaterialPageRoute<bool>(
        builder: (_) => BayramGameScreen(
          level: def,
          progressRepository: widget.progressRepository,
          initialAimAssist: _aimAssist,
          initialSoundEnabled: _soundEnabled,
          cosmetics: _loadout,
        ),
      ),
    );
  }

  Future<void> _openBayramChapter() async {
    await _pushGuarded(
      MaterialPageRoute<void>(
        builder: (_) => BayramLevelSelectScreen(
          progressRepository: widget.progressRepository,
        ),
      ),
    );
  }

  Future<void> _playAltinGunuLevel(int levelNumber) async {
    final def = AltinGunuLevelCatalog.byNumber(levelNumber);
    await _pushGuarded(
      MaterialPageRoute<bool>(
        builder: (_) => AltinGunuGameScreen(
          level: def,
          progressRepository: widget.progressRepository,
          initialAimAssist: _aimAssist,
          initialSoundEnabled: _soundEnabled,
          cosmetics: _loadout,
        ),
      ),
    );
  }

  Future<void> _openAltinGunuChapter() async {
    await _pushGuarded(
      MaterialPageRoute<void>(
        builder: (_) => AltinGunuLevelSelectScreen(
          progressRepository: widget.progressRepository,
        ),
      ),
    );
  }

  Future<void> _playMahalleMaciLevel(int levelNumber) async {
    final def = MahalleMaciLevelCatalog.byNumber(levelNumber);
    await _pushGuarded(
      MaterialPageRoute<bool>(
        builder: (_) => MahalleMaciGameScreen(
          level: def,
          progressRepository: widget.progressRepository,
          initialAimAssist: _aimAssist,
          initialSoundEnabled: _soundEnabled,
          cosmetics: _loadout,
        ),
      ),
    );
  }

  Future<void> _openMahalleMaciChapter() async {
    await _pushGuarded(
      MaterialPageRoute<void>(
        builder: (_) => MahalleMaciLevelSelectScreen(
          progressRepository: widget.progressRepository,
        ),
      ),
    );
  }

  Future<void> _playAskerUgurlamaLevel(int levelNumber) async {
    final def = AskerUgurlamaLevelCatalog.byNumber(levelNumber);
    await _pushGuarded(
      MaterialPageRoute<bool>(
        builder: (_) => AskerUgurlamaGameScreen(
          level: def,
          progressRepository: widget.progressRepository,
          initialAimAssist: _aimAssist,
          initialSoundEnabled: _soundEnabled,
          cosmetics: _loadout,
        ),
      ),
    );
  }

  Future<void> _openAskerUgurlamaChapter() async {
    await _pushGuarded(
      MaterialPageRoute<void>(
        builder: (_) => AskerUgurlamaLevelSelectScreen(
          progressRepository: widget.progressRepository,
        ),
      ),
    );
  }

  Future<void> _openFinalChapter() async {
    await _pushGuarded(
      MaterialPageRoute<bool>(
        builder: (_) => AnitkabirGameScreen(
          progressRepository: widget.progressRepository,
          initialTotalStars: _allChaptersStars,
          initialTotalSimitsServed: _totalSimitsServed,
          initialAimAssist: _aimAssist,
          initialSoundEnabled: _soundEnabled,
          cosmetics: _loadout,
          initialPlayerUsername: _playerUsername,
        ),
      ),
    );
  }

  Future<void> _openIntroGuide() async {
    await _pushGuarded(
      MaterialPageRoute<void>(
        builder: (_) => IntroScreen(
          progressRepository: widget.progressRepository,
          openedFromMenu: true,
        ),
      ),
    );
  }

  Future<void> _openLevelSelect() async {
    await _pushGuarded(
      MaterialPageRoute<void>(
        builder: (_) =>
            LevelSelectScreen(progressRepository: widget.progressRepository),
      ),
    );
  }

  Future<void> _openPrivacyPolicyUrl() async {
    final raw = _privacyUrl;
    if (raw.isEmpty) return;
    final uri = Uri.tryParse(raw);
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Gizlilik politikası bağlantısı açılamadı: $e');
    }
  }

  Future<void> _openAdPrivacyOptions() async {
    await _consent.showPrivacyOptionsForm();
    final stillRequired = await _consent.isPrivacyOptionsRequired();
    if (!mounted) return;
    setState(() => _privacyOptionsRequired = stillRequired);
  }

  void _showPrivacyPolicy() {
    final hasPolicyUrl = _privacyUrl.isNotEmpty;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('privacy_policy_dialog'),
        backgroundColor: KiraathaneTheme.cardDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: KiraathaneTheme.cardBorder),
        ),
        title: const Text(
          'Gizlilik Politikası',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: KiraathaneTheme.creamText,
          ),
        ),
        content: const SingleChildScrollView(
          child: Text(
            'Simit-chi oyun ilerlemenizi (bölüm yıldızları, en yüksek skorlar, '
            'günlük görev ve ayarlar) cihazınızda yerel olarak saklar.\n\n'
            'İsteğe bağlı ödüllü reklamlar Google AdMob ve Google UMP onay akışı '
            'üzerinden sunulur. Onay tercihlerinize bağlı olarak AdMob SDK\'sı '
            'reklam kimliği (AAID/IDFA), IP adresinden yaklaşık konum, reklam '
            'etkileşimi ve çökme/tanılama verilerini işleyebilir.\n\n'
            'Final bölümünde hiçbir reklam gösterilmez.',
            style: TextStyle(
              fontSize: 12.6,
              color: KiraathaneTheme.warmSubtext,
              height: 1.45,
            ),
          ),
        ),
        actions: [
          if (hasPolicyUrl)
            TextButton.icon(
              key: const Key('open_privacy_policy_url_button'),
              onPressed: _openPrivacyPolicyUrl,
              icon: const Icon(Icons.open_in_new_rounded, size: 16),
              label: const Text('Gizlilik Politikasını Aç'),
            ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Kapat'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentLevel = LevelCatalog.byNumber(_highestUnlocked);

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 32).clamp(
                    0.0,
                    double.infinity,
                  ),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          key: const Key('home_player_username_bar'),
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF26170E),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: KiraathaneTheme.cardBorder,
                              width: 1.2,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.person_rounded,
                                color: KiraathaneTheme.amberGold,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _playerUsername.isNotEmpty
                                      ? 'Hoş geldin, $_playerUsername!'
                                      : 'Simit-chi',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: KiraathaneTheme.creamText,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              InkWell(
                                key: const Key('home_menu_music_toggle'),
                                borderRadius: BorderRadius.circular(10),
                                onTap: _toggleMenuMusic,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _menuMusicEnabled
                                        ? KiraathaneTheme.amberGold.withValues(
                                            alpha: 0.16,
                                          )
                                        : Colors.white.withValues(alpha: 0.06),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: _menuMusicEnabled
                                          ? KiraathaneTheme.amberGold
                                          : KiraathaneTheme.cardBorder,
                                      width: 1.1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        _menuMusicEnabled
                                            ? Icons.volume_up_rounded
                                            : Icons.volume_off_rounded,
                                        color: _menuMusicEnabled
                                            ? KiraathaneTheme.amberGold
                                            : KiraathaneTheme.warmSubtext,
                                        size: 17,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        _menuMusicEnabled ? 'Müzik' : 'Sessiz',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          color: _menuMusicEnabled
                                              ? const Color(0xFFFDE68A)
                                              : KiraathaneTheme.warmSubtext,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (_dailyWheelState != null) ...[
                          DailyWheelHomeCard(
                            state: _dailyWheelState!,
                            onSpinQuestWheel: _openDailyQuestWheel,
                            onOpenGiftWheel: _openDailyGiftWheel,
                            onJumpToChapter: _jumpToDailyChapter,
                          ),
                          const SizedBox(height: 12),
                        ],
                        // İki Ana Bölüm Kartı: 1) Kıraathane  2) Kadıköy–Beşiktaş Vapuru
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: KiraathaneTheme.cardDark,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: KiraathaneTheme.amberGold,
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.local_cafe_rounded,
                                    color: KiraathaneTheme.amberGold,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  const Expanded(
                                    child: Text(
                                      'Kıraathane',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                        color: KiraathaneTheme.creamText,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '$_totalStars / 30 ★',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFFFBBF24),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              const Text(
                                'Çay soğumadan masalardaki müdavimlere sıcak simit yetiştir! (10 Bölüm)',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Color(0xFFFDE68A),
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: _playCurrentLevel,
                                  icon: const Icon(Icons.play_arrow_rounded),
                                  label: Text(
                                    'Bölüm ${currentLevel.levelNumber}: ${currentLevel.name}',
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: KiraathaneTheme.creamText,
                                    side: const BorderSide(
                                      color: KiraathaneTheme.cardBorder,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 11,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: _openLevelSelect,
                                  icon: const Icon(
                                    Icons.grid_view_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Bölüm Seç (10 Bölüm)'),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        // 2. Ana Bölüm Kartı: Kadıköy–Beşiktaş Vapuru (15 ★ kilidi!)
                        Builder(
                          builder: (context) {
                            final lockState = _unlockStateFor('vapur');
                            final vapurUnlocked = lockState.isUnlocked;
                            final currentVapurLevel =
                                VapurLevelCatalog.byNumber(
                                  _vapurHighestUnlocked,
                                );
                            final unlockProgress = lockState.progress;
                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F2540),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: vapurUnlocked
                                      ? const Color(0xFF38BDF8)
                                      : const Color(0xFF334155),
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.directions_boat_filled_rounded,
                                        color: Color(0xFF38BDF8),
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      const Expanded(
                                        child: Text(
                                          'Kadıköy–Beşiktaş',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w900,
                                            color: KiraathaneTheme.creamText,
                                          ),
                                        ),
                                      ),
                                      if (vapurUnlocked)
                                        Text(
                                          '$_vapurTotalStars / 30 ★',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF38BDF8),
                                          ),
                                        )
                                      else
                                        _buildLockBadge(lockState.badgeText),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    vapurUnlocked
                                        ? 'Vapur kıçından Boğaz martılarına simit at! (10 Bölüm)'
                                        : 'Kıraathane bölümünde tüm seviyeleri (10/10) en az 1 ★ ile bitir ve 15 ★ topla.',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: Color(0xFFBAE6FD),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  if (vapurUnlocked) ...[
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFF0284C7,
                                          ),
                                        ),
                                        onPressed: _playCurrentVapurLevel,
                                        icon: const Icon(Icons.sailing_rounded),
                                        label: Text(
                                          'Bölüm ${currentVapurLevel.levelNumber}: ${currentVapurLevel.name}',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    SizedBox(
                                      width: double.infinity,
                                      child: OutlinedButton.icon(
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: const Color(
                                            0xFFBAE6FD,
                                          ),
                                          side: const BorderSide(
                                            color: Color(0xFF1E4976),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 11,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                        onPressed: _openVapurChapter,
                                        icon: const Icon(
                                          Icons.grid_view_rounded,
                                          size: 18,
                                        ),
                                        label: const Text(
                                          'Vapur Bölümleri (10 Bölüm)',
                                        ),
                                      ),
                                    ),
                                  ] else ...[
                                    _buildLockedFooter(
                                      progress: unlockProgress,
                                      barColor: const Color(0xFF38BDF8),
                                      remainingStars: lockState.remainingStars,
                                      customLabel: lockState.remainingHint(
                                        'Kıraathane',
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        // 3. Ana Bölüm Kartı: Semt Pazarı (35 ★ kilidi!)
                        Builder(
                          builder: (context) {
                            final lockState = _unlockStateFor('pazar');
                            final pazarUnlocked = lockState.isUnlocked;
                            final curPazar = PazarLevelCatalog.byNumber(
                              _pazarHighestUnlocked,
                            );
                            final unlockProgress = lockState.progress;
                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFF143322),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: pazarUnlocked
                                      ? const Color(0xFF4ADE80)
                                      : const Color(0xFF334155),
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.storefront_rounded,
                                        color: Color(0xFF4ADE80),
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      const Expanded(
                                        child: Text(
                                          'Semt Pazarı',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w900,
                                            color: KiraathaneTheme.creamText,
                                          ),
                                        ),
                                      ),
                                      if (pazarUnlocked)
                                        Text(
                                          '$_pazarTotalStars / 30 ★',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF86EFAC),
                                          ),
                                        )
                                      else
                                        _buildLockBadge(lockState.badgeText),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    pazarUnlocked
                                        ? 'Açık hava giyim pazarında teyzelere ve pazarcılara sıcak simit ulaştır! (10 Bölüm)'
                                        : 'Vapur bölümünde tüm seviyeleri (10/10) en az 1 ★ ile bitir ve 15 ★ topla.',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: Color(0xFFDCFCE7),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  if (pazarUnlocked) ...[
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFF15803D,
                                          ),
                                        ),
                                        onPressed: () => _playPazarPilot(
                                          curPazar.levelNumber,
                                        ),
                                        icon: const Icon(
                                          Icons.store_mall_directory_rounded,
                                        ),
                                        label: Text(
                                          'Bölüm ${curPazar.levelNumber}: ${curPazar.name}',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    SizedBox(
                                      width: double.infinity,
                                      child: OutlinedButton.icon(
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: const Color(
                                            0xFFDCFCE7,
                                          ),
                                          side: const BorderSide(
                                            color: Color(0xFF22C55E),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 11,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                        onPressed: _openPazarChapter,
                                        icon: const Icon(
                                          Icons.grid_view_rounded,
                                          size: 18,
                                        ),
                                        label: const Text(
                                          'Semt Pazarı Bölümleri (10 Bölüm)',
                                        ),
                                      ),
                                    ),
                                  ] else ...[
                                    _buildLockedFooter(
                                      progress: unlockProgress,
                                      barColor: const Color(0xFF4ADE80),
                                      remainingStars: lockState.remainingStars,
                                      customLabel: lockState.remainingHint(
                                        'Vapur',
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        // 4. Ana Bölüm Kartı: Türk Hamamı (60 ★ kilidi!)
                        Builder(
                          builder: (context) {
                            final lockState = _unlockStateFor('hamam');
                            final hamamUnlocked = lockState.isUnlocked;
                            final hamamDef = HamamLevelCatalog.byNumber(
                              _hamamHighestUnlocked,
                            );
                            final unlockProgress = lockState.progress;
                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFF14282A),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: hamamUnlocked
                                      ? const Color(0xFF2DD4BF)
                                      : const Color(0xFF334155),
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.hot_tub_rounded,
                                        color: Color(0xFF2DD4BF),
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      const Expanded(
                                        child: Text(
                                          'Türk Hamamı',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w900,
                                            color: KiraathaneTheme.creamText,
                                          ),
                                        ),
                                      ),
                                      if (hamamUnlocked)
                                        Text(
                                          '$_hamamTotalStars / 30 ★',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF5EEAD4),
                                          ),
                                        )
                                      else
                                        _buildLockBadge(lockState.badgeText),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    hamamUnlocked
                                        ? 'Mermer kurnalar, havuz yüzücüleri, tellak ve Hamam Ağası! (10 Bölüm)'
                                        : 'Semt Pazarı bölümünde tüm seviyeleri (10/10) en az 1 ★ ile bitir ve 15 ★ topla.',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: Color(0xFFCCFBF1),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  if (hamamUnlocked) ...[
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFF0F766E,
                                          ),
                                        ),
                                        onPressed: () => _playHamamPilot(
                                          hamamDef.levelNumber,
                                        ),
                                        icon: const Icon(
                                          Icons.water_drop_rounded,
                                        ),
                                        label: Text(
                                          'Bölüm ${hamamDef.levelNumber}: ${hamamDef.name}',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    SizedBox(
                                      width: double.infinity,
                                      child: OutlinedButton.icon(
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: const Color(
                                            0xFFCCFBF1,
                                          ),
                                          side: const BorderSide(
                                            color: Color(0xFF2DD4BF),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 11,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                        onPressed: _openHamamChapter,
                                        icon: const Icon(
                                          Icons.grid_view_rounded,
                                          size: 18,
                                        ),
                                        label: const Text(
                                          'Türk Hamamı Bölümleri (10 Bölüm)',
                                        ),
                                      ),
                                    ),
                                  ] else ...[
                                    _buildLockedFooter(
                                      progress: unlockProgress,
                                      barColor: const Color(0xFF2DD4BF),
                                      remainingStars: lockState.remainingStars,
                                      customLabel: lockState.remainingHint(
                                        'Semt Pazarı',
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        // 5. Ana Bölüm Kartı: Göl Kenarı Pikniği (80 ★ kilidi!)
                        Builder(
                          builder: (context) {
                            final lockState = _unlockStateFor('piknik');
                            final piknikUnlocked = lockState.isUnlocked;
                            final piknikDef = PiknikLevelCatalog.byNumber(
                              _piknikHighestUnlocked,
                            );
                            final unlockProgress = lockState.progress;
                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFF142818),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: piknikUnlocked
                                      ? const Color(0xFF4ADE80)
                                      : const Color(0xFF334155),
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.park_rounded,
                                        color: Color(0xFF4ADE80),
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      const Expanded(
                                        child: Text(
                                          'Göl Kenarı Pikniği',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w900,
                                            color: KiraathaneTheme.creamText,
                                          ),
                                        ),
                                      ),
                                      if (piknikUnlocked)
                                        Text(
                                          '$_piknikTotalStars / 30 ★',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF86EFAC),
                                          ),
                                        )
                                      else
                                        _buildLockBadge(lockState.badgeText),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    piknikUnlocked
                                        ? 'Mangal, örtüdeki sofra, hamak, top oynayan çocuklar ve gölde karpuz! (10 Bölüm)'
                                        : 'Türk Hamamı bölümünde tüm seviyeleri (10/10) en az 1 ★ ile bitir ve 15 ★ topla.',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: Color(0xFFDCFCE7),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  if (piknikUnlocked) ...[
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        key: const Key(
                                          'home_piknik_play_button',
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFF15803D,
                                          ),
                                        ),
                                        onPressed: () => _playPiknikLevel(
                                          piknikDef.levelNumber,
                                        ),
                                        icon: const Icon(
                                          Icons.outdoor_grill_rounded,
                                        ),
                                        label: Text(
                                          'Bölüm ${piknikDef.levelNumber}: ${piknikDef.name}',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    SizedBox(
                                      width: double.infinity,
                                      child: OutlinedButton.icon(
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: const Color(
                                            0xFFDCFCE7,
                                          ),
                                          side: const BorderSide(
                                            color: Color(0xFF4ADE80),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 11,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                        onPressed: _openPiknikChapter,
                                        icon: const Icon(
                                          Icons.grid_view_rounded,
                                          size: 18,
                                        ),
                                        label: const Text(
                                          'Göl Kenarı Pikniği Bölümleri (10 Bölüm)',
                                        ),
                                      ),
                                    ),
                                  ] else ...[
                                    _buildLockedFooter(
                                      progress: unlockProgress,
                                      barColor: const Color(0xFF4ADE80),
                                      remainingStars: lockState.remainingStars,
                                      customLabel: lockState.remainingHint(
                                        'Türk Hamamı',
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        // 6. Ana Bölüm Kartı: Köy Düğünü (105 ★ kilidi!)
                        Builder(
                          builder: (context) {
                            final lockState = _unlockStateFor('dugun');
                            final dugunUnlocked = lockState.isUnlocked;
                            final dugunDef = DugunLevelCatalog.byNumber(
                              _dugunHighestUnlocked,
                            );
                            final unlockProgress = lockState.progress;
                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2B1020),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: dugunUnlocked
                                      ? const Color(0xFFFACC15)
                                      : const Color(0xFF334155),
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.celebration_rounded,
                                        color: Color(0xFFFACC15),
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      const Expanded(
                                        child: Text(
                                          'Köy Düğünü',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w900,
                                            color: KiraathaneTheme.creamText,
                                          ),
                                        ),
                                      ),
                                      if (dugunUnlocked)
                                        Text(
                                          '$_dugunTotalStars / 30 ★',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFFFDE047),
                                          ),
                                        )
                                      else
                                        _buildLockBadge(lockState.badgeText),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    dugunUnlocked
                                        ? 'Gelin-damat masası, davul zurna, halay ekibi ve düğün sürprizleri! (10 Bölüm)'
                                        : 'Piknik bölümünde tüm seviyeleri (10/10) en az 1 ★ ile bitir ve 15 ★ topla.',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: Color(0xFFFFE4E6),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  if (dugunUnlocked) ...[
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        key: const Key(
                                          'home_dugun_play_button',
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFFBE123C,
                                          ),
                                        ),
                                        onPressed: () => _playDugunLevel(
                                          dugunDef.levelNumber,
                                        ),
                                        icon: const Icon(
                                          Icons.music_note_rounded,
                                        ),
                                        label: Text(
                                          'Bölüm ${dugunDef.levelNumber}: ${dugunDef.name}',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    SizedBox(
                                      width: double.infinity,
                                      child: OutlinedButton.icon(
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: const Color(
                                            0xFFFFE4E6,
                                          ),
                                          side: const BorderSide(
                                            color: Color(0xFFFACC15),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 11,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                        onPressed: _openDugunChapter,
                                        icon: const Icon(
                                          Icons.grid_view_rounded,
                                          size: 18,
                                        ),
                                        label: const Text(
                                          'Köy Düğünü Bölümleri (10 Bölüm)',
                                        ),
                                      ),
                                    ),
                                  ] else ...[
                                    _buildLockedFooter(
                                      progress: unlockProgress,
                                      barColor: const Color(0xFFF43F5E),
                                      remainingStars: lockState.remainingStars,
                                      customLabel: lockState.remainingHint(
                                        'Piknik',
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        // 7. Ana Bölüm Kartı: Bayram Sabahı (130 ★ kilidi!)
                        Builder(
                          builder: (context) {
                            final lockState = _unlockStateFor('bayram');
                            final bayramUnlocked = lockState.isUnlocked;
                            final bayramDef = BayramLevelCatalog.byNumber(
                              _bayramHighestUnlocked,
                            );
                            final unlockProgress = lockState.progress;
                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0E272E),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: bayramUnlocked
                                      ? const Color(0xFF2DD4BF)
                                      : const Color(0xFF334155),
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.wb_sunny_rounded,
                                        color: Color(0xFFFACC15),
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      const Expanded(
                                        child: Text(
                                          'Bayram Sabahı',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w900,
                                            color: KiraathaneTheme.creamText,
                                          ),
                                        ),
                                      ),
                                      if (bayramUnlocked)
                                        Text(
                                          '$_bayramTotalStars / 30 ★',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF5EEAD4),
                                          ),
                                        )
                                      else
                                        _buildLockBadge(lockState.badgeText),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    bayramUnlocked
                                        ? 'Mahalle sokağı, balkondan inen sepetler, cemaat, İmam ve baklava tepsisi! (10 Bölüm)'
                                        : 'Köy Düğünü bölümünde tüm seviyeleri (10/10) en az 1 ★ ile bitir ve 15 ★ topla.',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: Color(0xFFCCFBF1),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  if (bayramUnlocked) ...[
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        key: const Key(
                                          'home_bayram_play_button',
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFF0D9488,
                                          ),
                                        ),
                                        onPressed: () => _playBayramLevel(
                                          bayramDef.levelNumber,
                                        ),
                                        icon: const Icon(Icons.mosque_rounded),
                                        label: Text(
                                          'Bölüm ${bayramDef.levelNumber}: ${bayramDef.name}',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    SizedBox(
                                      width: double.infinity,
                                      child: OutlinedButton.icon(
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: const Color(
                                            0xFFCCFBF1,
                                          ),
                                          side: const BorderSide(
                                            color: Color(0xFF2DD4BF),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 11,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                        onPressed: _openBayramChapter,
                                        icon: const Icon(
                                          Icons.grid_view_rounded,
                                          size: 18,
                                        ),
                                        label: const Text(
                                          'Bayram Sabahı Bölümleri (10 Bölüm)',
                                        ),
                                      ),
                                    ),
                                  ] else ...[
                                    _buildLockedFooter(
                                      progress: unlockProgress,
                                      barColor: const Color(0xFF2DD4BF),
                                      remainingStars: lockState.remainingStars,
                                      customLabel: lockState.remainingHint(
                                        'Köy Düğünü',
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        // 8. Ana Bölüm Kartı: Altın Günü (160 ★ kilidi!)
                        Builder(
                          builder: (context) {
                            final lockState = _unlockStateFor('altin_gunu');
                            final altinUnlocked = lockState.isUnlocked;
                            final altinDef = AltinGunuLevelCatalog.byNumber(
                              _altinGunuHighestUnlocked,
                            );
                            final unlockProgress = lockState.progress;
                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2D1220),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: altinUnlocked
                                      ? const Color(0xFFF59E0B)
                                      : const Color(0xFF334155),
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.monetization_on_rounded,
                                        color: Color(0xFFFACC15),
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      const Expanded(
                                        child: Text(
                                          'Altın Günü',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w900,
                                            color: KiraathaneTheme.creamText,
                                          ),
                                        ),
                                      ),
                                      if (altinUnlocked)
                                        Text(
                                          '$_altinGunuTotalStars / 30 ★',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFFFDE047),
                                          ),
                                        )
                                      else
                                        _buildLockBadge(lockState.badgeText),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    altinUnlocked
                                        ? 'Kısır, börek, göbek atan teyzeler, anne terliği ve çeyrek altın! (10 Bölüm)'
                                        : 'Bayram Sabahı bölümünde tüm seviyeleri (10/10) en az 1 ★ ile bitir ve 15 ★ topla.',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: Color(0xFFFCE7F3),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  if (altinUnlocked) ...[
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        key: const Key(
                                          'home_altin_gunu_play_button',
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFFD97706,
                                          ),
                                        ),
                                        onPressed: () => _playAltinGunuLevel(
                                          altinDef.levelNumber,
                                        ),
                                        icon: const Icon(
                                          Icons.celebration_rounded,
                                        ),
                                        label: Text(
                                          'Bölüm ${altinDef.levelNumber}: ${altinDef.name}',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    SizedBox(
                                      width: double.infinity,
                                      child: OutlinedButton.icon(
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: const Color(
                                            0xFFFEF3C7,
                                          ),
                                          side: const BorderSide(
                                            color: Color(0xFFF59E0B),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 11,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                        onPressed: _openAltinGunuChapter,
                                        icon: const Icon(
                                          Icons.grid_view_rounded,
                                          size: 18,
                                        ),
                                        label: const Text(
                                          'Altın Günü Bölümleri (10 Bölüm)',
                                        ),
                                      ),
                                    ),
                                  ] else ...[
                                    _buildLockedFooter(
                                      progress: unlockProgress,
                                      barColor: const Color(0xFFF59E0B),
                                      remainingStars: lockState.remainingStars,
                                      customLabel: lockState.remainingHint(
                                        'Bayram Sabahı',
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        // 9. Ana Bölüm Kartı: Mahalle Maçı (190 ★ kilidi!)
                        Builder(
                          builder: (context) {
                            final lockState = _unlockStateFor('mahalle_maci');
                            final mahalleUnlocked = lockState.isUnlocked;
                            final mahalleDef = MahalleMaciLevelCatalog.byNumber(
                              _mahalleMaciHighestUnlocked,
                            );
                            final unlockProgress = lockState.progress;
                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFF281A10),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: mahalleUnlocked
                                      ? const Color(0xFFF97316)
                                      : const Color(0xFF334155),
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.sports_soccer_rounded,
                                        color: Color(0xFFFB923C),
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      const Expanded(
                                        child: Text(
                                          'Mahalle Maçı',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w900,
                                            color: KiraathaneTheme.creamText,
                                          ),
                                        ),
                                      ),
                                      if (mahalleUnlocked)
                                        Text(
                                          '$_mahalleMaciTotalStars / 30 ★',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFFFDBA74),
                                          ),
                                        )
                                      else
                                        _buildLockBadge(lockState.badgeText),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    mahalleUnlocked
                                        ? 'Taş kaleler, toprak arsa, panter kaleciler, mahalle abisi ve salçalı ekmek! (10 Bölüm)'
                                        : 'Altın Günü bölümünde tüm seviyeleri (10/10) en az 1 ★ ile bitir ve 15 ★ topla.',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: Color(0xFFFFEDD5),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  if (mahalleUnlocked) ...[
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        key: const Key(
                                          'home_mahalle_maci_play_button',
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFFEA580C,
                                          ),
                                        ),
                                        onPressed: () => _playMahalleMaciLevel(
                                          mahalleDef.levelNumber,
                                        ),
                                        icon: const Icon(
                                          Icons.sports_soccer_rounded,
                                        ),
                                        label: Text(
                                          'Bölüm ${mahalleDef.levelNumber}: ${mahalleDef.name}',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    SizedBox(
                                      width: double.infinity,
                                      child: OutlinedButton.icon(
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: const Color(
                                            0xFFFFEDD5,
                                          ),
                                          side: const BorderSide(
                                            color: Color(0xFFF97316),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 11,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                        onPressed: _openMahalleMaciChapter,
                                        icon: const Icon(
                                          Icons.grid_view_rounded,
                                          size: 18,
                                        ),
                                        label: const Text(
                                          'Mahalle Maçı Bölümleri (10 Bölüm)',
                                        ),
                                      ),
                                    ),
                                  ] else ...[
                                    _buildLockedFooter(
                                      progress: unlockProgress,
                                      barColor: const Color(0xFFF97316),
                                      remainingStars: lockState.remainingStars,
                                      customLabel: lockState.remainingHint(
                                        'Altın Günü',
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        // 10. ve Son Ana Bölüm Kartı: Asker Uğurlaması (220 ★ kilidi!)
                        Builder(
                          builder: (context) {
                            final lockState = _unlockStateFor('asker_ugurlama');
                            final askerUnlocked = lockState.isUnlocked;
                            final askerDef = AskerUgurlamaLevelCatalog.byNumber(
                              _askerUgurlamaHighestUnlocked,
                            );
                            final unlockProgress = lockState.progress;
                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFF280F14),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: askerUnlocked
                                      ? const Color(0xFFEF4444)
                                      : const Color(0xFF334155),
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.directions_bus_rounded,
                                        color: Color(0xFFF87171),
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      const Expanded(
                                        child: Text(
                                          'Asker Uğurlaması',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w900,
                                            color: KiraathaneTheme.creamText,
                                          ),
                                        ),
                                      ),
                                      if (askerUnlocked)
                                        Text(
                                          '$_askerUgurlamaTotalStars / 30 ★',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFFFCA5A5),
                                          ),
                                        )
                                      else
                                        _buildLockBadge(lockState.badgeText),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    askerUnlocked
                                        ? 'Otogar peronu, kırmızı tüllü asker, halay, davul-zurna, meşale ve harçlık! (10 Bölüm)'
                                        : 'Mahalle Maçı bölümünde tüm seviyeleri (10/10) en az 1 ★ ile bitir ve 15 ★ topla.',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: Color(0xFFFEE2E2),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  if (askerUnlocked) ...[
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        key: const Key(
                                          'home_asker_ugurlama_play_button',
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFFDC2626,
                                          ),
                                        ),
                                        onPressed: () =>
                                            _playAskerUgurlamaLevel(
                                              askerDef.levelNumber,
                                            ),
                                        icon: const Icon(
                                          Icons.directions_bus_rounded,
                                        ),
                                        label: Text(
                                          'Bölüm ${askerDef.levelNumber}: ${askerDef.name}',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    SizedBox(
                                      width: double.infinity,
                                      child: OutlinedButton.icon(
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: const Color(
                                            0xFFFEE2E2,
                                          ),
                                          side: const BorderSide(
                                            color: Color(0xFFEF4444),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 11,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                        onPressed: _openAskerUgurlamaChapter,
                                        icon: const Icon(
                                          Icons.grid_view_rounded,
                                          size: 18,
                                        ),
                                        label: const Text(
                                          'Asker Uğurlaması Bölümleri (10 Bölüm)',
                                        ),
                                      ),
                                    ),
                                  ] else ...[
                                    _buildLockedFooter(
                                      progress: unlockProgress,
                                      barColor: const Color(0xFFEF4444),
                                      remainingStars: lockState.remainingStars,
                                      customLabel: lockState.remainingHint(
                                        'Mahalle Maçı',
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        // Son Bölüm Kartı: Final (250 ★ kilidi — önceki açan oyuncuların kilidi korunur!)
                        Builder(
                          builder: (context) {
                            final lockState = _unlockStateFor('final');
                            final finalUnlocked =
                                _finalUnlocked || lockState.isUnlocked;
                            final unlockProgress = lockState.progress;
                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E293B),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: finalUnlocked
                                      ? const Color(0xFFFDE68A)
                                      : const Color(0xFF334155),
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.wb_twilight_rounded,
                                        color: Color(0xFFFDE68A),
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      const Expanded(
                                        child: Text(
                                          'Final',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w900,
                                            color: KiraathaneTheme.creamText,
                                          ),
                                        ),
                                      ),
                                      if (finalUnlocked)
                                        Icon(
                                          _finalCompleted
                                              ? Icons.verified_rounded
                                              : Icons.auto_awesome_rounded,
                                          color: const Color(0xFFFDE047),
                                          size: 20,
                                        )
                                      else
                                        _buildLockBadge(lockState.badgeText),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    finalUnlocked
                                        ? 'Gün batımında özel bir meydanda tanıdık bir dost seni bekliyor.'
                                        : 'Asker Uğurlaması bölümünde tüm seviyeleri (10/10) en az 1 ★ ile bitir ve 15 ★ topla.',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: Color(0xFFFFEDD5),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  if (finalUnlocked)
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        key: const Key(
                                          'home_final_chapter_button',
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFFD97706,
                                          ),
                                        ),
                                        onPressed: _openFinalChapter,
                                        icon: const Icon(
                                          Icons.play_arrow_rounded,
                                        ),
                                        label: const Text('Final\'e Gir'),
                                      ),
                                    )
                                  else
                                    _buildLockedFooter(
                                      progress: unlockProgress,
                                      barColor: const Color(0xFFFBBF24),
                                      remainingStars: lockState.remainingStars,
                                      customLabel: lockState.remainingHint(
                                        'Asker Uğurlaması',
                                      ),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFFEF08A),
                              side: const BorderSide(
                                color: KiraathaneTheme.amberGold,
                              ),
                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: _playEndlessMode,
                            icon: const Icon(
                              Icons.all_inclusive_rounded,
                              size: 18,
                            ),
                            label: Text(
                              _endlessBest > 0
                                  ? 'Sonsuz Mod (Rekor: $_endlessBest)'
                                  : 'Sonsuz Mod',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 6,
                          children: [
                            TextButton.icon(
                              key: const Key('home_reopen_intro_button'),
                              onPressed: _openIntroGuide,
                              icon: const Icon(
                                Icons.help_outline_rounded,
                                size: 17,
                                color: KiraathaneTheme.warmSubtext,
                              ),
                              label: const Text(
                                'Tanıtım',
                                style: TextStyle(
                                  color: KiraathaneTheme.warmSubtext,
                                ),
                              ),
                            ),
                            TextButton.icon(
                              key: const Key('home_privacy_policy_button'),
                              onPressed: _showPrivacyPolicy,
                              icon: const Icon(
                                Icons.privacy_tip_outlined,
                                size: 17,
                                color: KiraathaneTheme.warmSubtext,
                              ),
                              label: const Text(
                                'Gizlilik Politikası',
                                style: TextStyle(
                                  color: KiraathaneTheme.warmSubtext,
                                ),
                              ),
                            ),
                            if (_privacyOptionsRequired)
                              TextButton.icon(
                                key: const Key(
                                  'home_ad_privacy_options_button',
                                ),
                                onPressed: _openAdPrivacyOptions,
                                icon: const Icon(
                                  Icons.tune_rounded,
                                  size: 17,
                                  color: KiraathaneTheme.warmSubtext,
                                ),
                                label: const Text(
                                  'Reklam Gizlilik Tercihleri',
                                  style: TextStyle(
                                    color: KiraathaneTheme.warmSubtext,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLockBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.lock_rounded, size: 12, color: Color(0xFFFEF08A)),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Color(0xFFFEF08A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLockedFooter({
    required double progress,
    required Color barColor,
    required int remainingStars,
    String? customLabel,
  }) {
    final rem = remainingStars < 0 ? 0 : remainingStars;
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: Colors.white12,
            color: barColor,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white54,
              side: const BorderSide(color: Colors.white24),
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: null,
            icon: const Icon(Icons.lock_rounded, size: 16),
            label: Text(
              customLabel ?? 'Kilitli ($rem ★ kaldı)',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }
}
