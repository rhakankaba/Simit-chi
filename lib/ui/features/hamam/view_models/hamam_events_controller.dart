part of 'hamam_view_model.dart';

/// Türk Hamamı simit isabet çözümlemesi, sabun/peştemal/tellak olayları ve bölüm akışı.
extension HamamEventsController on HamamViewModel {
  void _resolveSimitLand(HamamFlyingSimit simit) {
    final land = simit.landingPoint;

    // 1) Kalpli Hamam Ağası isabeti (+1 can, can 5 ise +250 bonus; geçiş başına 1 kez!)
    final aga = _activeAgasi;
    if (aga != null &&
        !aga.fed &&
        (land - aga.position).distance <= aga.hitRadius + 4.0) {
      aga.fed = true;
      aga.speechTimer = 1.6;
      _agasiFedCount++;
      _playerHappyTimer = 0.9;
      _playerSadTimer = 0.0;
      audioPlayer?.playAgasiBereket();
      _spawnBurst(aga.position, 20, golden: true);
      if (_lives < SharedThrowMechanics.maxLivesWithBonus) {
        _lives++;
        _addBanner(
          Offset(aga.position.dx, aga.position.dy - 28),
          'Bereket versin evlat! +1 ♥',
          const Color(0xFFF472B6),
          1.08,
        );
      } else {
        _score += HamamViewModel.agasiFullLifeBonus;
        _addBanner(
          Offset(aga.position.dx, aga.position.dy - 28),
          'Bereket versin evlat! +${HamamViewModel.agasiFullLifeBonus}',
          const Color(0xFFFDE047),
          1.08,
        );
      }
      if (enableHaptics) {
        HapticFeedback.mediumImpact();
      }
      return;
    }

    // 2) Kurna müşterisi veya havuz yüzücüsü isabeti
    final hit = findHitBather(land, radiusOffset: 4.0);
    if (hit == null) {
      _combo = 0;
      _missedCount++;
      _playerSadTimer = 0.8;
      _playerHappyTimer = 0.0;
      if (HamamLayout.isInsidePool(land)) {
        _poolSplashesCount++;
        if (_poolSimits.length >= 5) _poolSimits.removeAt(0);
        _poolSimits.add(PoolFloatingSimit(position: land));
        audioPlayer?.playSimitSplash();
        final poolMissAsset = _rng.nextBool()
            ? 'audio/hamam/hamam_miss_3.mp3'
            : _pickMissLine().$2;
        audioPlayer?.playBatherMiss(poolMissAsset);
        _spawnBurst(land, 12, golden: false);
        _addBanner(
          Offset(land.dx, land.dy - 14),
          'Simit banyo yaptı!',
          const Color(0xFF7DD3FC),
          1.0,
        );
      } else {
        final (missText, missAsset) = _pickMissLine();
        audioPlayer?.playBatherMiss(missAsset);
        _spawnBurst(land, 8, golden: false);
        _addBanner(
          Offset(land.dx, land.dy - 10),
          missText,
          const Color(0xFFFCA5A5),
          0.95,
        );
      }
      return;
    }

    _combo++;
    if (_combo > _bestCombo) _bestCombo = _combo;
    if (!_comboLifeBonusGranted &&
        _combo >= 5 &&
        _lives < SharedThrowMechanics.maxLivesWithBonus) {
      _comboLifeBonusGranted = true;
      _lives++;
      _addBanner(
        const Offset(195.0, 560.0),
        '${_combo}x KOMBO! +1 ♥',
        const Color(0xFF4ADE80),
        1.2,
      );
    }
    _servedCount++;
    if (hit.isSwimmer) _swimmersServedCount++;
    _playerHappyTimer = 0.85;
    _playerSadTimer = 0.0;

    final base = hit.isSwimmer ? HamamViewModel.swimmerBasePoints : 115;
    final distBonus = hit.position.dy < 245
        ? 45
        : (hit.position.dy < 360 ? 20 : 0);
    final gained = ((base + distBonus) * currentComboMultiplier).round();
    _score += gained;

    final (thanksText, thanksAsset) = _pickThanksLine();
    hit.status = HamamBatherStatus.served;
    hit.stateTimer = 0.95;
    hit.speech = thanksText;
    hit.speechTimer = 1.35;
    audioPlayer?.playBatherThanks(thanksAsset);
    _spawnBurst(hit.position, 16, golden: true);
    _addBanner(
      Offset(hit.position.dx, hit.position.dy - 24),
      hit.isSwimmer
          ? 'YÜZÜCÜYE İSABET! +$gained'
          : (_combo >= 3 ? '${_combo}x SERİ! +$gained' : '+$gained'),
      hit.isSwimmer ? const Color(0xFF7DD3FC) : const Color(0xFF86EFAC),
      1.05,
    );
    if (enableHaptics) {
      HapticFeedback.mediumImpact();
    }
  }

  bool get _canStartNewObstacle =>
      activeObstacleCount < HamamViewModel.maxConcurrentObstacles &&
      (_elapsedTime - _lastObstacleEventElapsed) >=
          HamamViewModel.minObstacleGapSeconds;

  void _updateSoap(double dt) {
    if (!level.hasSoap) return;
    if (_activeSoap != null) {
      final s = _activeSoap!;
      s.wobblePhase += dt;
      if (s.phase == SoapSlipPhase.warning) {
        s.warningRemaining -= dt;
        if (s.warningRemaining <= 0) {
          s.warningRemaining = 0;
          s.phase = SoapSlipPhase.slipping;
          audioPlayer?.playSoapSlip();
          _showTopNotice(
            'SABUNA BASTIN! 3 sn denge sallanıyor (atış serbest)',
            const Color(0xFFFDE047),
            duration: 2.4,
          );
        }
      } else {
        s.slipRemaining -= dt;
        if (s.slipRemaining <= 0) {
          _activeSoap = null;
          _lastObstacleEventElapsed = _elapsedTime;
          _soapCooldown = level.soapIntervalSeconds;
        }
      }
      return;
    }

    // Bölüm başına en fazla `level.maxSoapSlips` (varsayılan: 2) kez sabuna basılır!
    if (_soapSpawnsCount >= level.maxSoapSlips) return;

    _soapCooldown -= dt;
    if (_soapCooldown <= 0 && _canStartNewObstacle) {
      _activeSoap = SoapSlipEvent();
      _soapSpawnsCount++;
      _lastObstacleEventElapsed = _elapsedTime;
      _showTopNotice(
        'DİKKAT! Ayak ucunda kaygan sabun (1 sn)',
        const Color(0xFFFDE68A),
        duration: 1.4,
      );
    }
  }

  void _updatePestemal(double dt) {
    if (!level.hasPestemal) return;
    if (_activePestemal != null) {
      final p = _activePestemal!;
      if (p.phase == PestemalPhase.warning) {
        p.warningRemaining -= dt;
        if (p.warningRemaining <= 0) {
          p.warningRemaining = 0;
          p.phase = PestemalPhase.covered;
          // Ekran kapanınca varsa yarım şarjı iptal et (kaydırma atış sayılmasın!)
          _isCharging = false;
          _isThrowCancelled = false;
          _chargeValue = 0.0;
          audioPlayer?.playPestemalSlap();
        }
      } else {
        p.coverRemaining -= dt;
        if (p.coverRemaining <= 0) {
          _activePestemal = null;
          _pestemalSwipeStartY = null;
          _pestemalSwipeBySecondary = false;
          _lastObstacleEventElapsed = _elapsedTime;
          _pestemalCooldown = level.pestemalIntervalSeconds;
        }
      }
      return;
    }

    _pestemalCooldown -= dt;
    // Peştemal ile Tellak asla çakışmaz!
    if (_pestemalCooldown <= 0 &&
        _activeTellak == null &&
        _canStartNewObstacle) {
      _activePestemal = FlyingPestemalEvent();
      _lastObstacleEventElapsed = _elapsedTime;
      _showTopNotice(
        'YEDEK PEŞTEMAL UÇUYOR! (1 sn)',
        const Color(0xFFFCA5A5),
        duration: 1.3,
      );
    }
  }

  void _updateTellakAndAgasi(double dt) {
    if (!level.hasTellak) return;

    // Hamam Ağası (Tellak geçerken ortada dolaşır)
    if (_activeAgasi != null) {
      final aga = _activeAgasi!;
      aga.animPhase += dt * 6.0;
      if (aga.speechTimer > 0) aga.speechTimer = max(0.0, aga.speechTimer - dt);
      var nx = aga.position.dx + aga.dirX * 38.0 * dt;
      if (nx < 126.0) {
        nx = 126.0;
        aga.dirX = 1.0;
      } else if (nx > 264.0) {
        nx = 264.0;
        aga.dirX = -1.0;
      }
      aga.position = Offset(nx, aga.position.dy);
    }

    if (_activeTellak != null) {
      final t = _activeTellak!;
      t.walkPhase += dt * 13.0;
      if (t.phase == TellakPhase.warning) {
        t.warningRemaining -= dt;
        if (t.warningRemaining <= 0) {
          t.warningRemaining = 0;
          t.phase = TellakPhase.passing;
          audioPlayer?.playNalinClack();
          // Tellak geçerken kalp işaretli Hamam Ağası ortada dolaşmaya başlar!
          _activeAgasi = HamamAgasiEvent(fromLeft: !t.fromLeft)
            ..dirX = t.fromLeft ? -1.0 : 1.0;
        }
      } else {
        final dirX = t.fromLeft ? 1.0 : -1.0;
        t.position = Offset(t.position.dx + dirX * t.speed * dt, t.position.dy);
        if (t.isFinished) {
          _activeTellak = null;
          _activeAgasi = null;
          _lastObstacleEventElapsed = _elapsedTime;
          _tellakCooldown = level.tellakIntervalSeconds;
        }
      }
      return;
    }

    _tellakCooldown -= dt;
    // Peştemal kapalıyken/aktifken Tellak ASLA gelmez!
    if (_tellakCooldown <= 0 && !isPestemalActive && _canStartNewObstacle) {
      final fromLeft = _rng.nextBool();
      _activeTellak = TellakEvent(fromLeft: fromLeft);
      _lastObstacleEventElapsed = _elapsedTime;
      audioPlayer?.playTellakDestuur();
      _showTopNotice(
        'DESTUUUUUUR! Tellak geliyor (1,5 sn) — Ağaya simit +1 ♥!',
        const Color(0xFFFB923C),
        duration: 2.8,
      );
    }
  }

  (String, String) _pickThanksLine() {
    var idx = _rng.nextInt(HamamViewModel._thanksLines.length);
    if (HamamViewModel._thanksLines.length > 1 && idx == _lastThanksIdx) {
      idx = (idx + 1) % HamamViewModel._thanksLines.length;
    }
    _lastThanksIdx = idx;
    return HamamViewModel._thanksLines[idx];
  }

  (String, String) _pickMissLine() {
    var idx = _rng.nextInt(HamamViewModel._missLines.length);
    if (HamamViewModel._missLines.length > 1 && idx == _lastMissIdx) {
      idx = (idx + 1) % HamamViewModel._missLines.length;
    }
    _lastMissIdx = idx;
    return HamamViewModel._missLines[idx];
  }

  void _spawnKurnaBather() {
    final occupiedKurnas = _bathers
        .where(
          (b) =>
              !b.isSwimmer &&
              b.status == HamamBatherStatus.waiting &&
              b.kurnaId != null,
        )
        .map((b) => b.kurnaId!)
        .toSet();
    final freeKurnas = level.activeKurnaIds
        .where((id) => !occupiedKurnas.contains(id))
        .map((id) => HamamLayout.kurnas[id])
        .toList();
    if (freeKurnas.isEmpty) return;

    final kurna = freeKurnas[_rng.nextInt(freeKurnas.length)];
    final spawnPair =
        level.pairKurnaChance > 0 &&
        activeKurnaBatherCount + 2 <= level.maxConcurrentBathers &&
        _rng.nextDouble() < level.pairKurnaChance;

    if (spawnPair) {
      for (var slot = 0; slot < 2; slot++) {
        final profile = HamamAdultProfile
            .all[(_nextBatherId + slot) % HamamAdultProfile.all.length];
        final pat = level.patienceSeconds * (1.04 + slot * 0.14);
        _bathers.add(
          HamamBatherInstance(
            id: _nextBatherId++,
            profile: profile,
            kurnaId: kurna.id,
            seatSlot: slot,
            position: kurna.pairSeats[slot],
            patienceMax: pat,
            patienceLeft: pat,
            hitRadius: 26.0,
          ),
        );
      }
      return;
    }

    final profile =
        HamamAdultProfile.all[_rng.nextInt(HamamAdultProfile.all.length)];
    final jitter = 0.92 + _rng.nextDouble() * 0.16;
    final pat = level.patienceSeconds * jitter;
    _bathers.add(
      HamamBatherInstance(
        id: _nextBatherId++,
        profile: profile,
        kurnaId: kurna.id,
        position: kurna.singleSeat,
        patienceMax: pat,
        patienceLeft: pat,
        hitRadius: 30.0,
      ),
    );
  }

  void _spawnSwimmer() {
    final occupiedLanes = _bathers
        .where((b) => b.isSwimmer && b.status == HamamBatherStatus.waiting)
        .map((b) => b.position.dy > HamamLayout.poolCenter.dy ? 1 : 0)
        .toSet();
    final lane = occupiedLanes.contains(0) ? 1 : 0;
    final laneY = lane == 0
        ? HamamLayout.poolCenter.dy - 17.0
        : HamamLayout.poolCenter.dy + 17.0;
    final fromLeft = _rng.nextBool();
    final profile =
        HamamAdultProfile.all[_rng.nextInt(HamamAdultProfile.all.length)];
    _bathers.add(
      HamamBatherInstance(
        id: _nextBatherId++,
        profile: profile,
        isSwimmer: true,
        swimDirX: fromLeft ? 1.0 : -1.0,
        swimSpeed: 30.0 + _rng.nextDouble() * 12.0,
        position: Offset(
          fromLeft
              ? HamamLayout.poolCenter.dx - 32.0
              : HamamLayout.poolCenter.dx + 32.0,
          laneY,
        ),
        patienceMax: 9.0,
        patienceLeft: 9.0,
        hitRadius: 28.0,
      ),
    );
  }

  void _loseLife(Offset pos, String text) {
    _combo = 0;
    _lives--;
    lifeLossTracker.record(text);
    _playerSadTimer = 0.9;
    _playerHappyTimer = 0.0;
    _addBanner(pos, text, const Color(0xFFF87171), 1.02);
    if (enableHaptics) {
      HapticFeedback.heavyImpact();
    }
    if (_lives <= 0) {
      _phase = GamePhase.lost;
      _isCharging = false;
      audioPlayer?.stopWaterAmbience();
      _flushQuestAndServed(completedShift: false);
      notifyListeners();
    }
  }

  /// İsteğe bağlı ödüllü reklam sonrası bölüm başına EN FAZLA 1 kez +1 hak verir.
  bool reviveWithRewardedLife() {
    if (!canUseRewardedRevive) return false;
    _rewardedReviveUsed = true;
    _lives = 1;
    lifeLossTracker.clearActiveBanner();
    _phase = GamePhase.playing;
    _isCharging = false;
    _isThrowCancelled = false;
    _chargeValue = 0.0;
    _tray.reset();
    for (final b in _bathers) {
      if (b.status == HamamBatherStatus.waiting &&
          !b.isSwimmer &&
          b.patienceLeft < 3.5) {
        b.patienceLeft = min(b.patienceMax, 4.5);
      }
    }
    audioPlayer?.startWaterAmbience();
    _addBanner(
      const Offset(195, 310),
      '+1 EKSTRA HAK!',
      const Color(0xFF4ADE80),
      1.15,
    );
    notifyListeners();
    return true;
  }

  void _flushQuestAndServed({required bool completedShift}) {
    final questDelta = _servedCount - _reportedServedToQuest;
    final totalDelta = _servedCount - _reportedServedToTotal;
    if (questDelta > 0) _reportedServedToQuest = _servedCount;
    if (totalDelta > 0) {
      _reportedServedToTotal = _servedCount;
      progressRepository?.recordServedSimits(totalDelta);
    }
    progressRepository?.recordDailyQuestProgress(
      servedDelta: questDelta > 0 ? questDelta : 0,
      bestCombo: _bestCombo,
      completedShift: completedShift,
    );
  }

  void _completeVictory() {
    _phase = GamePhase.won;
    _isCharging = false;
    audioPlayer?.stopWaterAmbience();
    _earnedStars = SharedThrowMechanics.calculateStars(
      lives: _lives,
      score: _score,
      twoStarScore: level.twoStarScore,
      threeStarScore: level.threeStarScore,
    );
    progressRepository?.saveHamamLevelResult(
      levelNumber: level.levelNumber,
      stars: _earnedStars,
      score: _score,
    );
    _flushQuestAndServed(completedShift: true);
    notifyListeners();
  }

  void _showTopNotice(String text, Color accentColor, {double duration = 2.4}) {
    _topNotice = HamamTopNotice(
      text: text,
      accentColor: accentColor,
      duration: duration,
    );
  }

  void _spawnBurst(Offset center, int count, {required bool golden}) {
    for (var i = 0; i < count; i++) {
      final ang = _rng.nextDouble() * pi * 2;
      final spd = 28 + _rng.nextDouble() * 88;
      _particles.add(
        SesameParticle(
          position: center,
          velocity: Offset(cos(ang) * spd, sin(ang) * spd - 16),
          life: 0.42 + _rng.nextDouble() * 0.28,
          maxLife: 0.7,
          size: golden
              ? 2.4 + _rng.nextDouble() * 1.8
              : 1.8 + _rng.nextDouble() * 1.5,
          color: golden
              ? (_rng.nextBool()
                    ? const Color(0xFFFDE68A)
                    : const Color(0xFFF59E0B))
              : const Color(0xFFBAE6FD),
        ),
      );
    }
  }

  void _addBanner(Offset pos, String text, Color color, double scale) {
    _banners.add(
      FloatingBanner(position: pos, text: text, color: color, scale: scale),
    );
  }

  void _resetInternal({required bool startPlaying}) {
    _score = 0;
    _lives = SharedThrowMechanics.startingLives;
    _combo = 0;
    _bestCombo = 0;
    _comboLifeBonusGranted = false;
    _servedCount = 0;
    _swimmersServedCount = 0;
    _agasiFedCount = 0;
    _missedCount = 0;
    _poolSplashesCount = 0;
    _tellakHitsCount = 0;
    _pestemalSwipedDismissCount = 0;
    _soapSpawnsCount = 0;
    _throwsCount = 0;
    _earnedStars = 0;
    _rewardedReviveUsed = false;
    _reportedServedToQuest = 0;
    _reportedServedToTotal = 0;
    _shiftTimeRemaining = level.shiftDurationSeconds;
    _elapsedTime = 0.0;
    _spawnCooldown = 1.2;
    _swimmerCooldown = 4.2;
    _soapCooldown = level.shiftDurationSeconds * 0.24;
    _pestemalCooldown = 6.2;
    _tellakCooldown = 5.5;
    _tasAmbienceCooldown = 6.5;
    _lastObstacleEventElapsed = -10.0;
    _isCharging = false;
    _isThrowCancelled = false;
    _chargeValue = 0.0;
    _chargeDir = 1;
    _aimAngle = -pi / 2;
    _pestemalSwipeStartY = null;
    _pestemalSwipeBySecondary = false;
    _playerThrowPoseTimer = 0.0;
    _playerHappyTimer = 0.0;
    _playerSadTimer = 0.0;
    _tray.reset();
    _bathers.clear();
    _simits.clear();
    _poolSimits.clear();
    _particles.clear();
    _banners.clear();
    _activeSoap = null;
    _activePestemal = null;
    _activeTellak = null;
    _activeAgasi = null;
    _topNotice = null;

    for (var i = 0; i < level.initialBathers; i++) {
      _spawnKurnaBather();
    }
    _phase = startPlaying ? GamePhase.playing : GamePhase.ready;
  }
}
