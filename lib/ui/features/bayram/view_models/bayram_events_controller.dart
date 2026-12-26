part of 'bayram_view_model.dart';

/// Bayram Sabahı simit isabet çözümlemesi, 3 sokak engeli (torpil sisi, kaçan koyun,
/// eli sargılı acemi kasap), baklava tepsisi (+1 can) ve bölüm akışı.
extension BayramEventsController on BayramViewModel {
  /// Havadaki simit eli sargılı Acemi Kasap'a çarparsa: -1 CAN!
  bool _checkMidFlightButcherHit(BayramFlyingSimit simit) {
    final butcher = _activeAmateurButcher;
    if (butcher != null &&
        butcher.phase == AmateurButcherPhase.crossing &&
        !butcher.wasHit &&
        simit.progress >= 0.28 &&
        simit.progress <= 0.94 &&
        (simit.groundPosition - butcher.position).distance <=
            butcher.hitRadius) {
      _handleButcherHit(butcher);
      simit.intercepted = true;
      return true;
    }
    return false;
  }

  void _handleButcherHit(AmateurButcherEvent butcher) {
    butcher.wasHit = true;
    _butcherHitCount++;
    audioPlayer?.playButcherHit();
    _spawnBurst(butcher.position, 14, golden: false);
    _showTopNotice(
      'Acemi kasap elini kesti! Sargılı eline çarptın! -1 ♥',
      const Color(0xFFF87171),
      duration: 2.4,
    );
    _loseLife(
      Offset(butcher.position.dx, butcher.position.dy - 26),
      'Ah sargılı elim! -1 ♥',
    );
  }

  void _resolveSimitLand(BayramFlyingSimit simit) {
    final land = simit.landingPoint;

    // 1) İniş anında Acemi Kasap çarpma kontrolü (-1 CAN)
    final butcher = _activeAmateurButcher;
    if (butcher != null &&
        butcher.phase == AmateurButcherPhase.crossing &&
        !butcher.wasHit &&
        (land - butcher.position).distance <= butcher.hitRadius + 4.0) {
      _handleButcherHit(butcher);
      return;
    }

    // 2) Bonus BAKLAVA TEPSİSİ isabeti: +1 CAN (maks 5, skor/hedef sayacına SAYILMAZ!)
    final baklava = _activeBaklava;
    if (baklava != null &&
        !baklava.caught &&
        (land - baklava.position).distance <= baklava.hitRadius + 6.0) {
      baklava.caught = true;
      baklava.caughtAnimTimer = 0.85;
      _baklavaCaughtCount++;
      _playerHappyTimer = 0.9;
      _playerSadTimer = 0.0;
      audioPlayer?.playBaklavaCatch();
      _spawnBurst(baklava.position, 20, golden: true);
      if (_lives < SharedThrowMechanics.maxLivesWithBonus) {
        _lives++;
        _addBanner(
          Offset(baklava.position.dx, baklava.position.dy - 22),
          'Baklava tepsisi! +1 ♥',
          const Color(0xFFBEF264),
          1.12,
        );
      } else {
        _addBanner(
          Offset(baklava.position.dx, baklava.position.dy - 22),
          'Fıstıklı baklava!',
          const Color(0xFFBEF264),
          1.08,
        );
      }
      if (enableHaptics) {
        HapticFeedback.mediumImpact();
      }
      return;
    }

    // 3) Bayram hedeflerine isabet
    final hit = findHitTarget(land, radiusOffset: 5.0);
    if (hit == null) {
      _combo = 0;
      _missedCount++;
      _playerSadTimer = 0.8;
      _playerHappyTimer = 0.0;
      audioPlayer?.playMiss();
      _spawnBurst(land, 8, golden: false);

      final nearest = _findNearestWaitingTarget(land);
      String? speech;
      if (nearest != null) {
        speech = _speakForTarget(nearest, BayramVoiceMood.miss);
      }
      _addBanner(
        Offset(land.dx, land.dy - 12),
        speech ?? 'Iska!',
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

    final base = switch (hit.kind) {
      BayramTargetKind.imam => 180,
      BayramTargetKind.hurryingMan || BayramTargetKind.congregant => 155,
      BayramTargetKind.balconyBasket => 145,
      BayramTargetKind.sidewalkNeighbor => 115,
    };
    final distBonus = hit.position.dy < 260
        ? 45
        : (hit.position.dy < 370 ? 25 : 0);
    final gained = ((base + distBonus) * currentComboMultiplier).round();
    _score += gained;

    hit.status = BayramTargetStatus.served;
    hit.stateTimer = 0.95;
    audioPlayer?.playHit();
    _speakForTarget(hit, BayramVoiceMood.thanks);
    _spawnBurst(hit.position, 16, golden: true);
    _addBanner(
      Offset(hit.position.dx, hit.position.dy - 24),
      _combo >= 3 ? '${_combo}x SERİ! +$gained' : '+$gained',
      hit.kind == BayramTargetKind.imam
          ? const Color(0xFFFDE047)
          : (hit.isMoving ? const Color(0xFF7DD3FC) : const Color(0xFF86EFAC)),
      1.05,
    );
    if (enableHaptics) {
      HapticFeedback.mediumImpact();
    }
  }

  /// İki sokak engeli asla aynı anda başlamaz!
  bool get _canStartNewObstacle =>
      activeObstacleCount == 0 &&
      _activeBaklava == null &&
      (_elapsedTime - _lastObstacleEventElapsed) >=
          BayramViewModel.minObstacleGapSeconds;

  void _updateTorpilSmoke(double dt) {
    if (!level.hasTorpilSmoke) return;
    if (_activeTorpilSmoke != null) {
      final s = _activeTorpilSmoke!;
      s.driftPhase += dt;
      if (s.phase == TorpilSmokePhase.warning) {
        s.warningRemaining -= dt;
        if (s.warningRemaining <= 0) {
          s.warningRemaining = 0;
          s.phase = TorpilSmokePhase.active;
          audioPlayer?.playTorpilPop();
          _spawnBurst(BayramLayout.torpilBlastPos, 18, golden: true);
          _showTopNotice(
            'Çocuklar torpil patlattı! Sokak sise boğuldu!',
            const Color(0xFFFB923C),
            duration: 2.6,
          );
          _maybeShowTip(BayramMechanicTip.torpilSmoke);
          if (enableHaptics) {
            HapticFeedback.mediumImpact();
          }
        }
      } else {
        s.activeRemaining -= dt;
        if (s.activeRemaining <= 0) {
          _activeTorpilSmoke = null;
          _lastObstacleEventElapsed = _elapsedTime;
          _torpilCooldown =
              level.torpilIntervalSeconds * (0.85 + _rng.nextDouble() * 0.32);
        }
      }
      return;
    }

    _torpilCooldown -= dt;
    if (_torpilCooldown <= 0 && _canStartNewObstacle) {
      _activeTorpilSmoke = TorpilSmokeEvent(fromLeft: _rng.nextBool());
      _torpilSpawnsCount++;
      _lastObstacleEventElapsed = _elapsedTime;
      _showTopNotice(
        'Dikkat! Şeker toplayan çocuklar torpil attı!',
        const Color(0xFFFDE047),
        duration: 1.2,
      );
    }
  }

  void _updateEscapedSheep(double dt) {
    if (!level.hasEscapedSheep) return;
    if (_activeEscapedSheep != null) {
      final sh = _activeEscapedSheep!;
      sh.wobblePhase += dt;
      if (sh.phase == EscapedSheepPhase.approaching) {
        sh.approachRemaining -= dt;
        final p = sh.approachProgress;
        final targetPos = Offset(
          SharedThrowMechanics.playerPos.dx + (sh.fromLeft ? -22.0 : 22.0),
          SharedThrowMechanics.playerPos.dy - 14.0,
        );
        final hop = sin(p * pi * 5.0).abs() * 10.0;
        sh.position = Offset(
          sh.startPos.dx + (targetPos.dx - sh.startPos.dx) * p,
          sh.startPos.dy + (targetPos.dy - sh.startPos.dy) * p - hop,
        );
        if (sh.approachRemaining <= 0) {
          sh.approachRemaining = 0;
          sh.phase = EscapedSheepPhase.bumped;
          audioPlayer?.playSheepBump();
          final spoken = _speakForObstacle(BayramVoiceRole.koyun);
          _addBanner(
            sh.position.translate(0, -26),
            spoken ?? 'Meee! Meee!',
            const Color(0xFFFEF08A),
            1.02,
          );
          _showTopNotice(
            'Kaçan kurbanlık koyun sana çarptı! Nişangâhın bozuldu!',
            const Color(0xFFBEF264),
            duration: 2.8,
          );
          _maybeShowTip(BayramMechanicTip.congregationAndSheep);
          if (enableHaptics) {
            HapticFeedback.mediumImpact();
          }
        }
      } else {
        sh.dazeRemaining -= dt;
        if (sh.dazeRemaining <= 0) {
          _activeEscapedSheep = null;
          _lastObstacleEventElapsed = _elapsedTime;
          _sheepCooldown =
              level.sheepIntervalSeconds * (0.85 + _rng.nextDouble() * 0.32);
        }
      }
      return;
    }

    _sheepCooldown -= dt;
    if (_sheepCooldown <= 0 && _canStartNewObstacle) {
      final sheep = EscapedSheepEvent(fromLeft: _rng.nextBool());
      _activeEscapedSheep = sheep;
      _sheepSpawnsCount++;
      _lastObstacleEventElapsed = _elapsedTime;
      final spoken = _speakForObstacle(BayramVoiceRole.koyun);
      _addBanner(
        Offset(sheep.fromLeft ? 86.0 : 304.0, sheep.startPos.dy - 24.0),
        spoken ?? 'Meee! Meee!',
        const Color(0xFFFEF08A),
        0.96,
      );
      _showTopNotice(
        'Tutun kaçtı! Kurbanlık koyun geliyor!',
        const Color(0xFFFCA5A5),
        duration: 1.2,
      );
    }
  }

  void _updateAmateurButcher(double dt) {
    if (!level.hasAmateurButcher) return;
    if (_activeAmateurButcher != null) {
      final b = _activeAmateurButcher!;
      b.walkPhase += dt * 8.0;
      if (b.phase == AmateurButcherPhase.warning) {
        b.warningRemaining -= dt;
        if (b.warningRemaining <= 0) {
          b.warningRemaining = 0;
          b.phase = AmateurButcherPhase.crossing;
          final spoken = _speakForObstacle(BayramVoiceRole.kasap);
          if (spoken != null) {
            _addBanner(
              Offset(b.fromLeft ? 105.0 : 285.0, b.laneY - 30.0),
              spoken,
              const Color(0xFFFECACA),
              0.98,
            );
          }
          _showTopNotice(
            'Acemi kasap elini kesti! Sakın simit çarpma!',
            const Color(0xFFF87171),
            duration: 2.3,
          );
          _maybeShowTip(BayramMechanicTip.amateurButcher);
        }
      } else {
        final dir = b.fromLeft ? 1.0 : -1.0;
        b.position = Offset(b.position.dx + dir * b.speed * dt, b.laneY);
        if (b.isFinished) {
          _activeAmateurButcher = null;
          _lastObstacleEventElapsed = _elapsedTime;
          _butcherCooldown =
              level.butcherIntervalSeconds * (0.85 + _rng.nextDouble() * 0.32);
        }
      }
      return;
    }

    _butcherCooldown -= dt;
    if (_butcherCooldown <= 0 && _canStartNewObstacle) {
      _activeAmateurButcher = AmateurButcherEvent(fromLeft: _rng.nextBool());
      _butcherSpawnsCount++;
      _lastObstacleEventElapsed = _elapsedTime;
      _showTopNotice(
        'Acemi kasap elini kesti! Sargılı geçiyor...',
        const Color(0xFFFCA5A5),
        duration: 1.5,
      );
    }
  }

  void _updateBaklava(double dt) {
    if (!level.hasBaklavaBonus || _plannedBaklavas <= 0) return;

    if (_activeBaklava != null) {
      final b = _activeBaklava!;
      b.bobPhase += dt * 4.2;
      if (b.caught) {
        b.caughtAnimTimer -= dt;
        if (b.caughtAnimTimer <= 0) {
          _activeBaklava = null;
        }
        return;
      }
      final dir = b.fromLeft ? 1.0 : -1.0;
      b.position = Offset(
        b.position.dx + dir * b.speed * dt,
        BayramLayout.baklavaY + sin(b.bobPhase) * 4.5,
      );
      if (b.isOffScreen) {
        _activeBaklava = null;
      }
      return;
    }

    if (_baklavasSpawnedCount >= _plannedBaklavas) return;
    _baklavaCooldown -= dt;
    if (_baklavaCooldown <= 0 && activeObstacleCount == 0) {
      _activeBaklava = BaklavaTrayEvent(fromLeft: _rng.nextBool());
      _baklavasSpawnedCount++;
      _baklavaCooldown = 14.0 + _rng.nextDouble() * 8.0;
      _showTopNotice(
        'Baklava tepsisi geçiyor! Vur ve +1 ♥ kazan!',
        const Color(0xFFBEF264),
        duration: 2.6,
      );
    }
  }

  void _spawnNextTargetOrCongregation() {
    bool hasKindAtSlot(BayramTargetKind kind, int slot) {
      return _targets.any(
        (t) =>
            t.kind == kind &&
            t.seatSlot == slot &&
            t.status != BayramTargetStatus.left,
      );
    }

    final jitter = 0.92 + _rng.nextDouble() * 0.16;
    final pat = level.patienceSeconds * jitter;

    // İlerleyen bölümlerde (Sv 4+): aynı cemaatten 2 veya 3 hedef AYNI ANDA camiden dağılır!
    final activeCongregants = _targets
        .where(
          (t) =>
              (t.kind == BayramTargetKind.congregant ||
                  t.kind == BayramTargetKind.imam) &&
              t.status == BayramTargetStatus.waiting,
        )
        .length;
    final freeSlots = level.maxConcurrentTargets - activeWaitingCount;

    if (level.congregationBatchSize >= 2 &&
        activeCongregants == 0 &&
        freeSlots >= 2 &&
        (_congregationWavesSpawned == 0 || _rng.nextDouble() < 0.55)) {
      final batch = min(level.congregationBatchSize, freeSlots);
      final lanes = List<int>.generate(
        BayramLayout.congregationLaneXs.length,
        (i) => i,
      )..shuffle(_rng);
      final selectedLanes = lanes.take(batch).toList()..sort();

      // Sv 6+ seviyelerinde cemaatin arasından İmam çıkar!
      final spawnImamHere =
          level.hasImam &&
          !hasKindAtSlot(BayramTargetKind.imam, 0) &&
          (_imamSpawnedCount == 0 || _rng.nextDouble() < 0.45);
      final imamIdx = selectedLanes.length ~/ 2;

      for (var i = 0; i < selectedLanes.length; i++) {
        final lane = selectedLanes[i];
        final laneX = BayramLayout.congregationLaneXs[lane];
        final startY = BayramLayout.streetMinY + i * 24.0;
        if (spawnImamHere && i == imamIdx) {
          _imamSpawnedCount++;
          _targets.add(
            BayramTargetInstance(
              id: _nextTargetId++,
              kind: BayramTargetKind.imam,
              profile: BayramCharacterProfile.imam,
              seatSlot: 0,
              position: Offset(laneX, startY),
              moveSpeed: level.streetMoveSpeed * 0.85,
              moveDirY: 1.0,
              swayPhase: _rng.nextDouble() * pi * 2,
              patienceMax: pat * 1.26,
              patienceLeft: pat * 1.26,
              hitRadius: 32.0,
            ),
          );
        } else {
          final prof = BayramCharacterProfile
              .congregants[lane % BayramCharacterProfile.congregants.length];
          _targets.add(
            BayramTargetInstance(
              id: _nextTargetId++,
              kind: BayramTargetKind.congregant,
              profile: prof,
              seatSlot: lane,
              position: Offset(laneX, startY),
              moveSpeed: level.streetMoveSpeed * (0.90 + i * 0.08),
              moveDirY: 1.0,
              swayPhase: _rng.nextDouble() * pi * 2,
              patienceMax: pat * 1.24,
              patienceLeft: pat * 1.24,
              hitRadius: 31.0,
            ),
          );
        }
      }
      _congregationWavesSpawned++;
      return;
    }

    final candidates = <BayramTargetInstance Function()>[];

    // 1) İlk bölümlerde camiye yetişmeye çalışan hareketli adam (Sv 1–3)
    if (level.hasHurryingMan &&
        !hasKindAtSlot(BayramTargetKind.hurryingMan, 0)) {
      candidates.add(
        () => BayramTargetInstance(
          id: _nextTargetId++,
          kind: BayramTargetKind.hurryingMan,
          profile: BayramCharacterProfile.hurryingMan,
          seatSlot: 0,
          position: const Offset(195.0, BayramLayout.streetMaxY - 12.0),
          moveSpeed: level.streetMoveSpeed * 1.15,
          moveDirY: -1.0, // Camiye doğru aceleyle yukarı yürür!
          swayPhase: _rng.nextDouble() * pi * 2,
          patienceMax: pat * 1.12,
          patienceLeft: pat * 1.12,
          hitRadius: 32.0,
        ),
      );
    }

    // 2) Balkondan teyzelerin sarkıttığı hasır sepetler (Sv 2+)
    if (level.hasBalconyBaskets) {
      for (var b = 0; b < BayramLayout.balconyBasketTargets.length; b++) {
        if (!hasKindAtSlot(BayramTargetKind.balconyBasket, b)) {
          final prof = BayramCharacterProfile
              .balconyAunties[b % BayramCharacterProfile.balconyAunties.length];
          candidates.add(
            () => BayramTargetInstance(
              id: _nextTargetId++,
              kind: BayramTargetKind.balconyBasket,
              profile: prof,
              seatSlot: b,
              position: BayramLayout.balconyBasketTargets[b],
              patienceMax: pat * 1.08,
              patienceLeft: pat * 1.08,
              hitRadius: 31.0,
            ),
          );
        }
      }
    }

    // 3) Kaldırım / bakkal / kapı önü sabit komşuları
    final nCount = min(
      level.sidewalkNeighborCount,
      BayramLayout.sidewalkSpots.length,
    );
    for (var s = 0; s < nCount; s++) {
      if (!hasKindAtSlot(BayramTargetKind.sidewalkNeighbor, s)) {
        final prof =
            BayramCharacterProfile.sidewalkNeighbors[s %
                BayramCharacterProfile.sidewalkNeighbors.length];
        candidates.add(
          () => BayramTargetInstance(
            id: _nextTargetId++,
            kind: BayramTargetKind.sidewalkNeighbor,
            profile: prof,
            seatSlot: s,
            position: BayramLayout.sidewalkSpots[s],
            patienceMax: pat,
            patienceLeft: pat,
            hitRadius: 30.0,
          ),
        );
      }
    }

    if (candidates.isEmpty) return;
    final chosen = candidates[_rng.nextInt(candidates.length)];
    _targets.add(chosen());
  }

  BayramTargetInstance? _findNearestWaitingTarget(Offset point) {
    BayramTargetInstance? best;
    var bestDist = double.infinity;
    for (final t in _targets) {
      if (t.status != BayramTargetStatus.waiting) continue;
      final d = (point - t.position).distance;
      if (d < bestDist) {
        bestDist = d;
        best = t;
      }
    }
    return best;
  }

  /// Hedefin rolü ve cinsiyetine uygun bir `BayramVoiceLine` seçer (aynı replik
  /// art arda seçilmez). Konuşma balonu ve seslendirmeyi aynı anda başlatır;
  /// ses kapalıysa yalnızca balon görünür.
  String? _speakForTarget(BayramTargetInstance target, BayramVoiceMood mood) {
    final targetKey = '${target.kind.name}_${target.seatSlot}';
    final lastSpoken = _lastSpokenByTargetKey[targetKey];
    if (lastSpoken != null &&
        (_elapsedTime - lastSpoken) <
            BayramViewModel.perTargetSpeechCooldownSeconds) {
      return null;
    }

    final role = BayramVoiceLines.roleForTarget(target.kind, target.profile);
    final line = _pickNextLine(role, mood);
    if (line == null) return null;

    _lastSpokenByTargetKey[targetKey] = _elapsedTime;
    target.speech = line.text;
    target.speechTimer = 1.65;
    audioPlayer?.playVoiceLine(line);
    return line.text;
  }

  /// Engel olayları için (acemi kasap, kaçan kurbanlık koyun) seslendirme çalar.
  String? _speakForObstacle(BayramVoiceRole role) {
    final line = _pickNextLine(role, BayramVoiceMood.event);
    if (line == null) return null;
    audioPlayer?.playVoiceLine(line);
    return line.text;
  }

  BayramVoiceLine? _pickNextLine(BayramVoiceRole role, BayramVoiceMood mood) {
    final pool = BayramVoiceLines.forRoleAndMood(role, mood);
    if (pool.isEmpty) return null;
    if (pool.length == 1) return pool.first;

    final bucketKey = '${role.slug}_${mood.slug}';
    final lastIdx = _lastLineIndexByBucket[bucketKey];
    var idx = _rng.nextInt(pool.length);
    if (lastIdx != null && idx == lastIdx) {
      idx = (idx + 1) % pool.length;
    }
    _lastLineIndexByBucket[bucketKey] = idx;
    return pool[idx];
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
      if (t.status == BayramTargetStatus.waiting && t.patienceLeft < 3.5) {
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
    progressRepository?.saveBayramLevelResult(
      levelNumber: level.levelNumber,
      stars: _earnedStars,
      score: _score,
    );
    _flushQuestAndServed(completedShift: true);
    notifyListeners();
  }

  void _showTopNotice(String text, Color accentColor, {double duration = 2.4}) {
    _topNotice = BayramTopNotice(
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
                    : const Color(0xFFBEF264))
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
    _torpilSpawnsCount = 0;
    _sheepSpawnsCount = 0;
    _butcherSpawnsCount = 0;
    _butcherHitCount = 0;
    _baklavaCaughtCount = 0;
    _congregationWavesSpawned = 0;
    _imamSpawnedCount = 0;
    _throwsCount = 0;
    _earnedStars = 0;
    _rewardedReviveUsed = false;
    _reportedServedToQuest = 0;
    _reportedServedToTotal = 0;

    _shiftTimeRemaining = level.shiftDurationSeconds;
    _elapsedTime = 0.0;
    _spawnCooldown = 1.4;
    _torpilCooldown = 6.5 + _rng.nextDouble() * 4.0;
    _sheepCooldown = 8.0 + _rng.nextDouble() * 4.5;
    _butcherCooldown = 9.5 + _rng.nextDouble() * 4.5;
    _plannedBaklavas = !level.hasBaklavaBonus
        ? 0
        : (level.maxBaklavaTrays <= 1 ? 1 : (1 + _rng.nextInt(2)));
    _baklavasSpawnedCount = 0;
    _baklavaCooldown = 8.5 + _rng.nextDouble() * 7.0;
    _lastObstacleEventElapsed = -10.0;

    _isCharging = false;
    _isThrowCancelled = false;
    _chargeValue = 0.0;
    _chargeDir = 1;
    _aimAngle = -pi / 2;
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
    _activeTorpilSmoke = null;
    _activeEscapedSheep = null;
    _activeAmateurButcher = null;
    _activeBaklava = null;
    _topNotice = null;
    _activeTip = null;

    // Başlangıç hedeflerini yerleştir
    var safety = 0;
    while (activeWaitingCount < level.initialTargets && safety < 6) {
      _spawnNextTargetOrCongregation();
      safety++;
    }
    _phase = startPlaying ? GamePhase.playing : GamePhase.ready;
  }
}
