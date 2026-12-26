part of 'piknik_view_model.dart';

/// Göl Kenarı Pikniği simit isabet çözümlemesi, sis/top/uçurtma engelleri,
/// gölde karpuz (+1 can) ve bölüm akışı.
extension PiknikEventsController on PiknikViewModel {
  void _resolveSimitLand(PiknikFlyingSimit simit) {
    final land = simit.landingPoint;

    // 0) İniş anında elinde tepsiyle kanat taşıyan dayıya çarpma (-1 Can!)
    final wd = _activeWingDayi;
    if (wd != null &&
        wd.phase == WingTrayDayiPhase.crossing &&
        !wd.wasHit &&
        (land - wd.position).distance <= wd.hitRadius + 4.0) {
      _handleWingDayiHit(wd);
      return;
    }

    // 1) Gölde süzülen KARPUZ isabeti: +1 CAN (maks. 5 can), skor/hedef sayacına SAYILMAZ!
    final melon = _activeWatermelon;
    if (melon != null &&
        !melon.rescued &&
        (land - melon.position).distance <= melon.hitRadius + 6.0) {
      melon.rescued = true;
      melon.rescueAnimTimer = 0.85;
      _watermelonRescuedCount++;
      _playerHappyTimer = 0.9;
      _playerSadTimer = 0.0;
      audioPlayer?.playWatermelonSplash();
      _spawnBurst(melon.position, 20, golden: true);
      if (_lives < SharedThrowMechanics.maxLivesWithBonus) {
        _lives++;
        _addBanner(
          Offset(melon.position.dx, melon.position.dy - 22),
          'Karpuzu kurtardın! +1 ♥',
          const Color(0xFF4ADE80),
          1.12,
        );
      } else {
        _addBanner(
          Offset(melon.position.dx, melon.position.dy - 22),
          'Karpuzu kurtardın!',
          const Color(0xFF86EFAC),
          1.08,
        );
      }
      if (enableHaptics) {
        HapticFeedback.mediumImpact();
      }
      return;
    }

    // 2) Piknik hedeflerine isabet
    final hit = findHitTarget(land, radiusOffset: 5.0);
    if (hit == null) {
      _combo = 0;
      _missedCount++;
      _playerSadTimer = 0.8;
      _playerHappyTimer = 0.0;
      audioPlayer?.playMiss();
      _spawnBurst(land, 8, golden: false);

      // En yakın bekleyen hedef kendi rolü ve cinsiyetine uygun miss repliğini
      // konuşma balonu + seslendirme ile aynı anda söyler (hedef başına bekleme süreli).
      final nearest = _findNearestWaitingTarget(land);
      String? spokenText;
      if (nearest != null) {
        spokenText = _speakForTarget(nearest, PiknikVoiceMood.miss);
      }
      _addBanner(
        Offset(land.dx, land.dy - 12),
        spokenText ?? 'Iska!',
        const Color(0xFFFCA5A5),
        0.95,
      );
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
    _playerHappyTimer = 0.85;
    _playerSadTimer = 0.0;

    final base = hit.isMoving ? 155 : 115;
    final distBonus = hit.position.dy < 290
        ? 40
        : (hit.position.dy < 390 ? 20 : 0);
    final gained = ((base + distBonus) * currentComboMultiplier).round();
    _score += gained;

    hit.status = PiknikTargetStatus.served;
    hit.stateTimer = 0.95;
    audioPlayer?.playHit();
    _speakForTarget(hit, PiknikVoiceMood.thanks);
    _spawnBurst(hit.position, 16, golden: true);
    _addBanner(
      Offset(hit.position.dx, hit.position.dy - 24),
      _combo >= 3 ? '${_combo}x SERİ! +$gained' : '+$gained',
      hit.isMoving ? const Color(0xFF7DD3FC) : const Color(0xFF86EFAC),
      1.05,
    );
    if (enableHaptics) {
      HapticFeedback.mediumImpact();
    }
  }

  /// İki engel asla aynı anda başlamaz!
  bool get _canStartNewObstacle =>
      activeObstacleCount == 0 &&
      _activeWatermelon == null &&
      (_elapsedTime - _lastObstacleEventElapsed) >=
          PiknikViewModel.minObstacleGapSeconds;

  void _updateSmoke(double dt) {
    if (!level.hasSmoke) return;
    if (_activeSmoke != null) {
      final s = _activeSmoke!;
      s.driftPhase += dt;
      if (s.phase == MangalSmokePhase.warning) {
        s.warningRemaining -= dt;
        if (s.warningRemaining <= 0) {
          s.warningRemaining = 0;
          s.phase = MangalSmokePhase.active;
          audioPlayer?.playSmokeWhoosh();
          _showTopNotice(
            'Enişte mangalı devirdi!',
            const Color(0xFFE2E8F0),
            duration: 2.6,
          );
          _maybeShowTip(PiknikMechanicTip.smoke);
        }
      } else {
        s.activeRemaining -= dt;
        if (s.activeRemaining <= 0) {
          _activeSmoke = null;
          _lastObstacleEventElapsed = _elapsedTime;
          _smokeCooldown =
              level.smokeIntervalSeconds * (0.82 + _rng.nextDouble() * 0.36);
        }
      }
      return;
    }

    _smokeCooldown -= dt;
    if (_smokeCooldown <= 0 && _canStartNewObstacle) {
      _activeSmoke = MangalSmokeEvent();
      _smokeSpawnsCount++;
      _lastObstacleEventElapsed = _elapsedTime;
      _showTopNotice(
        'Dikkat! Mangal dumanı yükseliyor...',
        const Color(0xFFFDE68A),
        duration: 1.3,
      );
    }
  }

  void _updateBallBonk(double dt) {
    // Top engeli yalnızca çocuklar açıldıktan sonra (Seviye 6+) çalışır!
    if (!level.hasBallBonk || level.playingKidsCount <= 0) return;
    if (_activeBallBonk != null) {
      final b = _activeBallBonk!;
      b.wobblePhase += dt;
      if (b.phase == BallBonkPhase.warning) {
        b.warningRemaining -= dt;
        if (b.warningRemaining <= 0) {
          b.warningRemaining = 0;
          b.phase = BallBonkPhase.dazed;
          audioPlayer?.playBallBonk();
          _showTopNotice(
            'Top kafana çarptı!',
            const Color(0xFFFDE047),
            duration: 2.4,
          );
          if (enableHaptics) {
            HapticFeedback.mediumImpact();
          }
        }
      } else {
        b.dazeRemaining -= dt;
        if (b.dazeRemaining <= 0) {
          _activeBallBonk = null;
          _lastObstacleEventElapsed = _elapsedTime;
          _ballBonkCooldown =
              level.ballBonkIntervalSeconds * (0.85 + _rng.nextDouble() * 0.35);
        }
      }
      return;
    }

    _ballBonkCooldown -= dt;
    if (_ballBonkCooldown <= 0 && _canStartNewObstacle) {
      final originX = 150.0 + _rng.nextDouble() * 90.0;
      _activeBallBonk = BallBonkEvent(startPos: Offset(originX, 375.0));
      _ballBonkSpawnsCount++;
      _lastObstacleEventElapsed = _elapsedTime;
      _showTopNotice(
        'Dikkat! Çocukların topu geliyor!',
        const Color(0xFFFDE68A),
        duration: 1.2,
      );
    }
  }

  void _updateKite(double dt) {
    if (!level.hasKite) return;
    if (_activeKite != null) {
      final k = _activeKite!;
      if (k.phase == KiteObstaclePhase.warning) {
        k.warningRemaining -= dt;
        if (k.warningRemaining <= 0) {
          k.warningRemaining = 0;
          k.phase = KiteObstaclePhase.covered;
          _isCharging = false;
          _isThrowCancelled = false;
          _chargeValue = 0.0;
          audioPlayer?.playKiteSlap();
          _showTopNotice(
            'Uçurtma yüzüne geldi!',
            const Color(0xFFFCA5A5),
            duration: 2.2,
          );
          _maybeShowTip(PiknikMechanicTip.kite);
        }
      } else {
        k.coverRemaining -= dt;
        if (k.coverRemaining <= 0) {
          _activeKite = null;
          _kiteSwipeStartY = null;
          _kiteSwipeBySecondary = false;
          _lastObstacleEventElapsed = _elapsedTime;
          _kiteCooldown =
              level.kiteIntervalSeconds * (0.85 + _rng.nextDouble() * 0.35);
        }
      }
      return;
    }

    _kiteCooldown -= dt;
    if (_kiteCooldown <= 0 && _canStartNewObstacle) {
      _activeKite = FlyingKiteEvent();
      _lastObstacleEventElapsed = _elapsedTime;
      _showTopNotice(
        'Gökten uçurtma alçalıyor!',
        const Color(0xFFFCA5A5),
        duration: 1.2,
      );
    }
  }

  void _handleWingDayiHit(WingTrayDayiEvent dayi) {
    dayi.wasHit = true;
    _spawnBurst(dayi.position, 14, golden: false);
    _showTopNotice('Kanatlar döküldü!', const Color(0xFFF87171), duration: 2.4);
    _loseLife(
      Offset(dayi.position.dx, dayi.position.dy - 26),
      'Kanat tepsisi döküldü! -1 ♥',
    );
  }

  void _updateWingTrayDayi(double dt) {
    if (level.levelNumber < 5) return;
    if (_activeWingDayi != null) {
      final d = _activeWingDayi!;
      if (d.phase == WingTrayDayiPhase.warning) {
        d.warningRemaining -= dt;
        if (d.warningRemaining <= 0) {
          d.warningRemaining = 0;
          d.phase = WingTrayDayiPhase.crossing;
        }
      } else {
        d.walkPhase += dt * 9.0;
        final dir = d.fromLeft ? 1.0 : -1.0;
        d.position = Offset(d.position.dx + dir * d.speed * dt, d.position.dy);
        if (d.isOffScreen) {
          _activeWingDayi = null;
          _lastObstacleEventElapsed = _elapsedTime;
          _wingDayiCooldown = 14.5 + _rng.nextDouble() * 4.5;
        }
      }
      return;
    }

    _wingDayiCooldown -= dt;
    if (_wingDayiCooldown <= 0 &&
        _canStartNewObstacle &&
        _activeWatermelon == null) {
      _activeWingDayi = WingTrayDayiEvent(fromLeft: _rng.nextBool());
      _lastObstacleEventElapsed = _elapsedTime;
      _showTopNotice(
        'Kanat tepsisi taşıyan dayı geçiyor!',
        const Color(0xFFF87171),
        duration: 2.8,
      );
    }
  }

  void _updateWatermelon(double dt) {
    if (!level.hasSemaverciAndWatermelon || _plannedWatermelons <= 0) return;

    if (_activeWatermelon != null) {
      final m = _activeWatermelon!;
      m.bobPhase += dt * 4.5;
      if (m.rescued) {
        m.rescueAnimTimer -= dt;
        if (m.rescueAnimTimer <= 0) {
          _activeWatermelon = null;
        }
        return;
      }
      if (m.isDropping) {
        // Semaverci çocuk karpuzu göle kaçırıyor: kıyıdan suya düşüp sıçrama animasyonu
        m.dropProgress = min(1.0, m.dropProgress + dt / m.dropDuration);
        final p = m.dropProgress;
        final start = PiknikLayout.watermelonDropOrigin;
        const end = Offset(
          PiknikLayout.watermelonMaxX - 10.0,
          PiknikLayout.watermelonSwimY,
        );
        m.position = Offset(
          start.dx + (end.dx - start.dx) * p,
          start.dy + (end.dy - start.dy) * p - sin(p * pi) * 18.0,
        );
        if (m.dropProgress >= 1.0) {
          audioPlayer?.playWatermelonSplash();
          _spawnBurst(m.position, 10, golden: false);
        }
        return;
      }
      final dir = m.fromLeft ? 1.0 : -1.0;
      m.position = Offset(
        m.position.dx + dir * m.speed * dt,
        PiknikLayout.watermelonSwimY + sin(m.bobPhase) * 2.4,
      );
      if (m.isOffScreen) {
        // Iska/kaçırmanın cezası yok — karpuz akıp gider.
        _activeWatermelon = null;
      }
      return;
    }

    if (_watermelonsSpawnedCount >= _plannedWatermelons) return;
    _watermelonCooldown -= dt;
    if (_watermelonCooldown <= 0 && activeObstacleCount == 0) {
      // Semaverci çocuk göle çok yakın kıyıda karpuzu göle kaçırır!
      _activeWatermelon = LakeWatermelonEvent(fromLeft: false);
      _watermelonsSpawnedCount++;
      _watermelonCooldown = 14.0 + _rng.nextDouble() * 8.0;
      _showTopNotice(
        'Karpuz göle kaçtı, kurtar!',
        const Color(0xFF4ADE80),
        duration: 2.8,
      );
      _maybeShowTip(PiknikMechanicTip.watermelon);
    }
  }

  void _spawnNextTarget() {
    // Mevcut boş slotları topla: Enişte, Teyze, sofradaki misafirler, hamak dayısı, çocuklar
    final candidates = <PiknikTargetInstance Function()>[];

    bool hasKindAtSlot(PiknikTargetKind kind, int slot) {
      return _targets.any(
        (t) =>
            t.kind == kind &&
            t.seatSlot == slot &&
            t.status != PiknikTargetStatus.left,
      );
    }

    final jitter = 0.92 + _rng.nextDouble() * 0.16;
    final pat = level.patienceSeconds * jitter;

    // 1) Mangaldaki Enişte (sağ, sabit — Seviye 1+)
    if (!hasKindAtSlot(PiknikTargetKind.eniste, 0)) {
      candidates.add(
        () => PiknikTargetInstance(
          id: _nextTargetId++,
          kind: PiknikTargetKind.eniste,
          profile: PiknikCharacterProfile.eniste,
          seatSlot: 0,
          position: PiknikLayout.enistePos,
          patienceMax: pat,
          patienceLeft: pat,
          hitRadius: 32.0,
        ),
      );
    }

    // 2) Örtüdeki Teyze (sol, sabit — Seviye 1+)
    if (!hasKindAtSlot(PiknikTargetKind.teyze, 0)) {
      candidates.add(
        () => PiknikTargetInstance(
          id: _nextTargetId++,
          kind: PiknikTargetKind.teyze,
          profile: PiknikCharacterProfile.teyze,
          seatSlot: 0,
          position: PiknikLayout.blanketSeats[0],
          patienceMax: pat,
          patienceLeft: pat,
          hitRadius: 31.0,
        ),
      );
    }

    // 3) Sofranın etrafındaki ek sabit kişiler (Seviye 2/4/6/8 → +1..+4 kişi, toplam en fazla 5)
    for (var g = 0; g < level.extraBlanketGuests; g++) {
      final seatIdx = g + 1;
      if (seatIdx >= PiknikLayout.blanketSeats.length) break;
      if (!hasKindAtSlot(PiknikTargetKind.blanketGuest, seatIdx)) {
        final prof = PiknikCharacterProfile
            .blanketGuests[g % PiknikCharacterProfile.blanketGuests.length];
        candidates.add(
          () => PiknikTargetInstance(
            id: _nextTargetId++,
            kind: PiknikTargetKind.blanketGuest,
            profile: prof,
            seatSlot: seatIdx,
            position: PiknikLayout.blanketSeats[seatIdx],
            patienceMax: pat,
            patienceLeft: pat,
            hitRadius: 29.0,
          ),
        );
      }
    }

    // 4) Hamakta sallanan dayı (çizgili pijama, HAREKETLİ — Seviye 4+)
    if (level.hasHammockUncle &&
        !hasKindAtSlot(PiknikTargetKind.hammockUncle, 0)) {
      candidates.add(
        () => PiknikTargetInstance(
          id: _nextTargetId++,
          kind: PiknikTargetKind.hammockUncle,
          profile: PiknikCharacterProfile.hammockUncle,
          seatSlot: 0,
          position: PiknikLayout.hammockCenter,
          moveSpeed: level.hammockSpeed,
          swingPhase: _rng.nextDouble() * pi * 2,
          patienceMax: pat * 1.12,
          patienceLeft: pat * 1.12,
          hitRadius: 33.0,
        ),
      );
    }

    // 5) Ortada top oynayan çocuklar (HAREKETLİ — Seviye 6: 2 çocuk, Seviye 9: 3 çocuk)
    for (var k = 0; k < level.playingKidsCount; k++) {
      if (k >= PiknikLayout.kidsLaneYs.length) break;
      if (!hasKindAtSlot(PiknikTargetKind.playingChild, k)) {
        final prof =
            PiknikCharacterProfile.kids[k % PiknikCharacterProfile.kids.length];
        final startX =
            PiknikLayout.kidsMinX +
            _rng.nextDouble() * (PiknikLayout.kidsMaxX - PiknikLayout.kidsMinX);
        candidates.add(
          () => PiknikTargetInstance(
            id: _nextTargetId++,
            kind: PiknikTargetKind.playingChild,
            profile: prof,
            seatSlot: k,
            position: Offset(startX, PiknikLayout.kidsLaneYs[k]),
            moveDirX: _rng.nextBool() ? 1.0 : -1.0,
            moveSpeed: level.kidsSpeed * (0.9 + k * 0.08),
            patienceMax: pat * 1.15,
            patienceLeft: pat * 1.15,
            hitRadius: 31.0,
          ),
        );
      }
    }

    if (candidates.isEmpty) return;
    final chosen = candidates[_rng.nextInt(candidates.length)];
    _targets.add(chosen());
  }

  PiknikTargetInstance? _findNearestWaitingTarget(Offset point) {
    PiknikTargetInstance? best;
    var bestDist = double.infinity;
    for (final t in _targets) {
      if (t.status != PiknikTargetStatus.waiting) continue;
      final d = (point - t.position).distance;
      if (d < bestDist) {
        bestDist = d;
        best = t;
      }
    }
    return best;
  }

  /// Hedefin rolü ve cinsiyetine uygun bir `PiknikVoiceLine` seçer; aynı hedef
  /// bekleme süresindeyse tekrar konuşturmaz. Hazırsa konuşma balonu ve seslendirmeyi
  /// aynı anda başlatır (ses kapalıysa yalnızca balon görünür).
  String? _speakForTarget(PiknikTargetInstance target, PiknikVoiceMood mood) {
    final targetKey = '${target.kind.name}_${target.seatSlot}';
    final lastSpoken = _lastSpokenByTargetKey[targetKey];
    if (lastSpoken != null &&
        (_elapsedTime - lastSpoken) <
            PiknikViewModel.perTargetSpeechCooldownSeconds) {
      return null;
    }

    final role = PiknikVoiceLines.roleForTarget(target.kind, target.profile);
    final pool = PiknikVoiceLines.forRoleAndMood(role, mood);
    if (pool.isEmpty) return null;

    final bucketKey = '${role.slug}_${mood.slug}';
    final lastIdx = _lastLineIndexByBucket[bucketKey];
    var idx = _rng.nextInt(pool.length);
    if (pool.length > 1 && lastIdx != null && idx == lastIdx) {
      idx = (idx + 1) % pool.length;
    }
    _lastLineIndexByBucket[bucketKey] = idx;
    _lastSpokenByTargetKey[targetKey] = _elapsedTime;

    final line = pool[idx];
    target.speech = line.text;
    target.speechTimer = 1.65;
    audioPlayer?.playVoiceLine(line);
    return line.text;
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
      audioPlayer?.stopAmbience();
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
    for (final t in _targets) {
      if (t.status == PiknikTargetStatus.waiting && t.patienceLeft < 3.5) {
        t.patienceLeft = min(t.patienceMax, 4.5);
      }
    }
    audioPlayer?.startAmbience();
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
    audioPlayer?.stopAmbience();
    _earnedStars = SharedThrowMechanics.calculateStars(
      lives: _lives,
      score: _score,
      twoStarScore: level.twoStarScore,
      threeStarScore: level.threeStarScore,
    );
    progressRepository?.savePiknikLevelResult(
      levelNumber: level.levelNumber,
      stars: _earnedStars,
      score: _score,
    );
    _flushQuestAndServed(completedShift: true);
    notifyListeners();
  }

  void _showTopNotice(String text, Color accentColor, {double duration = 2.4}) {
    _topNotice = PiknikTopNotice(
      text: text,
      accentColor: accentColor,
      duration: duration,
    );
  }

  void _spawnBurst(Offset center, int count, {required bool golden}) {
    for (var i = 0; i < count; i++) {
      final ang = _rng.nextDouble() * pi * 2;
      final spd = 28 + _rng.nextDouble() * 86;
      _particles.add(
        SesameParticle(
          position: center,
          velocity: Offset(cos(ang) * spd, sin(ang) * spd - 16),
          life: 0.42 + _rng.nextDouble() * 0.28,
          maxLife: 0.7,
          size: golden
              ? 2.4 + _rng.nextDouble() * 1.8
              : 1.8 + _rng.nextDouble() * 1.4,
          color: golden
              ? (_rng.nextBool()
                    ? const Color(0xFFFDE68A)
                    : const Color(0xFF4ADE80))
              : const Color(0xFFFCA5A5),
        ),
      );
    }
  }

  void _addBanner(Offset pos, String text, Color color, double scale) {
    _banners.add(
      FloatingBanner(
        position: pos,
        text: text,
        color: color,
        life: 1.05,
        scale: scale,
      ),
    );
  }

  void _resetInternal({required bool startPlaying}) {
    _score = 0;
    _lives = SharedThrowMechanics.startingLives;
    _combo = 0;
    _bestCombo = 0;
    _comboLifeBonusGranted = false;
    _servedCount = 0;
    _missedCount = 0;
    _watermelonRescuedCount = 0;
    _smokeSpawnsCount = 0;
    _ballBonkSpawnsCount = 0;
    _kiteSwipedDismissCount = 0;
    _throwsCount = 0;
    _earnedStars = 0;
    _rewardedReviveUsed = false;
    _reportedServedToQuest = 0;
    _reportedServedToTotal = 0;

    _shiftTimeRemaining = level.shiftDurationSeconds;
    _elapsedTime = 0.0;
    _spawnCooldown = 1.4;
    _smokeCooldown = 6.5 + _rng.nextDouble() * 4.5;
    _ballBonkCooldown = 8.0 + _rng.nextDouble() * 5.0;
    _kiteCooldown = 10.5 + _rng.nextDouble() * 5.0;
    _plannedWatermelons = !level.hasSemaverciAndWatermelon
        ? 0
        : (level.maxWatermelons <= 1 ? 1 : (1 + _rng.nextInt(2)));
    _watermelonsSpawnedCount = 0;
    _watermelonCooldown = 9.0 + _rng.nextDouble() * 8.0;
    _lastObstacleEventElapsed = -10.0;

    _isCharging = false;
    _isThrowCancelled = false;
    _chargeValue = 0.0;
    _chargeDir = 1;
    _aimAngle = -pi / 2;
    _kiteSwipeStartY = null;
    _kiteSwipeBySecondary = false;
    _playerThrowPoseTimer = 0.0;
    _playerHappyTimer = 0.0;
    _playerSadTimer = 0.0;
    _tray.reset();

    _targets.clear();
    _simits.clear();
    _particles.clear();
    _banners.clear();
    _lastSpokenByTargetKey.clear();
    _lastLineIndexByBucket.clear();
    _activeSmoke = null;
    _activeBallBonk = null;
    _activeKite = null;
    _activeWingDayi = null;
    _wingDayiCooldown = 13.5 + _rng.nextDouble() * 4.0;
    _activeWatermelon = null;
    _topNotice = null;
    _activeTip = null;

    // Başlangıç hedeflerini yerleştir
    for (var i = 0; i < level.initialTargets; i++) {
      _spawnNextTarget();
    }
    _phase = startPlaying ? GamePhase.playing : GamePhase.ready;
  }
}
