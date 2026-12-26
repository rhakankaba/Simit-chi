part of 'pazar_view_model.dart';

/// Semt Pazarı simit isabet çözümlemesi, zabıta/afacan/rüzgar/kedi olayları ve bölüm akışı.
extension PazarEventsController on PazarViewModel {
  void _resolveSimitLand(PazarFlyingSimit simit) {
    final land = simit.landingPoint;

    // 1) Uğrayan dost pazar kedisine simit verildiyse +1 hak kazandır!
    final cat = _activeCat;
    if (cat != null &&
        cat.canReceiveSimit &&
        (land - cat.position).distance <= cat.hitRadius + 4.0) {
      cat.phase = PazarCatPhase.fed;
      cat.exitTimer = 1.1;
      _catsFedCount++;
      final gainedLife = _lives < SharedThrowMechanics.maxLivesWithBonus;
      if (gainedLife) {
        _lives++;
      }
      _score += PazarViewModel.catFeedBonus;
      _playerHappyTimer = 0.9;
      _playerSadTimer = 0.0;
      audioPlayer?.playCatMeow();
      _spawnBurst(cat.position, 18, golden: true);
      _addBanner(
        Offset(cat.position.dx, cat.position.dy - 26),
        gainedLife
            ? 'Tekir doydu! +1 ♥'
            : 'Tekir doydu! +${PazarViewModel.catFeedBonus}',
        const Color(0xFFF472B6),
        1.08,
      );
      if (enableHaptics) {
        HapticFeedback.mediumImpact();
      }
      return;
    }

    final hit = findHitCustomer(land, radiusOffset: 4.0);
    if (hit == null) {
      _combo = 0;
      _missedCount++;
      _playerSadTimer = 0.8;
      _playerHappyTimer = 0.0;
      final missLine = _pickMissLine();
      audioPlayer?.playMissReaction(missLine.assetPath);
      _spawnBurst(land, 8, golden: false);
      _addBanner(
        Offset(land.dx, land.dy - 10),
        missLine.text,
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

    final basePoints = switch (hit.kind) {
      PazarCustomerKind.stallFront => 110,
      PazarCustomerKind.roadWalker => 150,
      PazarCustomerKind.sideBySide => 130,
      PazarCustomerKind.vendor => 165,
    };
    final distBonus = hit.position.dy < 270
        ? 45
        : (hit.position.dy < 370 ? 20 : 0);
    final gained = ((basePoints + distBonus) * currentComboMultiplier).round();
    _score += gained;

    hit.status = PazarCustomerStatus.served;
    hit.stateTimer = 0.95;
    if (hit.kind == PazarCustomerKind.vendor) {
      _vendorsServedCount++;
      final line = _pickNonRepeatingLine(
        PazarAudioService.vendorThanksLines,
        _lastVendorThanksAsset,
      );
      _lastVendorThanksAsset = line.assetPath;
      hit.speech = line.text;
      hit.speechTimer = 1.35;
      audioPlayer?.playVendorThanks(line.assetPath);
    } else {
      final line = _pickNonRepeatingLine(
        PazarAudioService.teyzeThanksLines,
        _lastTeyzeThanksAsset,
      );
      _lastTeyzeThanksAsset = line.assetPath;
      hit.speech = line.text;
      hit.speechTimer = 1.35;
      audioPlayer?.playTeyzeThanks(line.assetPath);
    }
    _spawnBurst(hit.position, 16, golden: true);
    _addBanner(
      Offset(hit.position.dx, hit.position.dy - 24),
      _combo >= 3 ? '${_combo}x SERİ! +$gained' : '+$gained',
      const Color(0xFF86EFAC),
      1.04,
    );
    if (enableHaptics) {
      HapticFeedback.mediumImpact();
    }
  }

  void _updateZabita(double dt) {
    if (!level.hasZabita) return;
    if (_activeZabita != null) {
      final z = _activeZabita!;
      z.walkPhase += dt * 15.0;
      if (z.phase == ZabitaPhase.warning) {
        z.warningRemaining -= dt;
        if (z.warningRemaining <= 0) {
          z.warningRemaining = 0;
          z.phase = ZabitaPhase.passing;
        }
      } else {
        final dirY = z.fromTop ? 1.0 : -1.0;
        z.position = Offset(z.position.dx, z.position.dy + dirY * z.speed * dt);
        if (z.isFinished) {
          _activeZabita = null;
          _zabitaCooldown = level.zabitaIntervalSeconds;
        }
      }
      return;
    }

    _zabitaCooldown -= dt;
    // Zabıta ve Şiddetli Rüzgar ASLA aynı anda gelmez; toplam en fazla 2 engel!
    if (_zabitaCooldown <= 0 &&
        _activeWind == null &&
        activeObstacleCount < PazarViewModel.maxConcurrentObstacles) {
      _activeZabita = ZabitaEvent(fromTop: _rng.nextBool());
      audioPlayer?.playZabitaWhistle();
      _showTopNotice(
        'ZABITA GELİYOR! (1,5 sn) — Bekle, sabır yavaşladı',
        const Color(0xFF60A5FA),
        duration: 2.6,
      );
    }
  }

  void _updateStreetKid(double dt) {
    if (!level.hasStreetKid) return;
    if (_activeStreetKid != null) {
      final kid = _activeStreetKid!;
      kid.walkPhase += dt * 13.0;
      if (kid.phase == StreetKidPhase.approaching) {
        final delta = kid.targetPos - kid.position;
        final dist = delta.distance;
        const approachSpeed = 42.0;
        if (dist <= 16.0) {
          kid.phase = StreetKidPhase.stolen;
          kid.exitTimer = 0.78;
          final stolen = _tray.stealCount(kid.stealAmount);
          _combo = 0;
          _streetKidStealsCount++;
          _playerSadTimer = 0.9;
          _playerHappyTimer = 0.0;
          audioPlayer?.playStreetKidSteal();
          _spawnBurst(kid.position, 12, golden: false);
          _addBanner(
            Offset(
              SharedThrowMechanics.playerPos.dx,
              SharedThrowMechanics.playerPos.dy - 46,
            ),
            stolen > 0
                ? 'Sokak çocuğu $stolen simit çaldı! Seri sıfırlandı'
                : 'Sokak çocuğu tepsiyi karıştırdı! Seri sıfırlandı',
            const Color(0xFFF87171),
            1.0,
          );
        } else {
          final step = min(dist, approachSpeed * dt);
          kid.position = kid.position + (delta / dist) * step;
        }
      } else {
        kid.exitTimer -= dt;
        final escapeDir = kid.fromLeft ? -1.0 : 1.0;
        kid.position = Offset(
          kid.position.dx + escapeDir * 145 * dt,
          kid.position.dy,
        );
      }
      if (kid.isFinished) {
        _activeStreetKid = null;
        _streetKidCooldown = level.streetKidIntervalSeconds;
      }
      return;
    }

    _streetKidCooldown -= dt;
    if (_streetKidCooldown <= 0 &&
        activeObstacleCount < PazarViewModel.maxConcurrentObstacles) {
      _activeStreetKid = StreetKidEvent(fromLeft: _rng.nextBool());
      _showTopNotice(
        'SOKAK ÇOCUĞU YAKLAŞIYOR! Dokunup kov (3 simit çalar!)',
        const Color(0xFFFBBF24),
        duration: 2.5,
      );
    }
  }

  void _updateWind(double dt) {
    if (!level.hasStrongWind) return;
    if (_activeWind != null) {
      final w = _activeWind!;
      if (w.phase == PazarWindPhase.warning) {
        w.warningRemaining -= dt;
        if (w.warningRemaining <= 0) {
          w.warningRemaining = 0;
          w.phase = PazarWindPhase.active;
          audioPlayer?.playWindGust();
          _showTopNotice(
            w.direction > 0
                ? 'ŞİDDETLİ RÜZGAR → Sağa itiyor (4 sn)'
                : 'ŞİDDETLİ RÜZGAR ← Sola itiyor (4 sn)',
            const Color(0xFF38BDF8),
            duration: 2.2,
          );
        }
      } else {
        w.activeRemaining -= dt;
        if (w.activeRemaining <= 0) {
          _activeWind = null;
          _windCooldown = level.windIntervalSeconds;
        }
      }
      return;
    }

    _windCooldown -= dt;
    // Zabıta ve Şiddetli Rüzgar ASLA aynı anda gelmez; toplam en fazla 2 engel!
    if (_windCooldown <= 0 &&
        _activeZabita == null &&
        activeObstacleCount < PazarViewModel.maxConcurrentObstacles) {
      final dir = _rng.nextBool() ? 1 : -1;
      _activeWind = PazarWindEvent(direction: dir);
      _showTopNotice(
        dir > 0
            ? 'RÜZGAR UYARISI (1,5 sn) → Sağa esecek!'
            : 'RÜZGAR UYARISI (1,5 sn) ← Sola esecek!',
        const Color(0xFF7DD3FC),
        duration: 1.8,
      );
    }
  }

  void _updateMarketCart(double dt) {
    final enabled = level.hasMarketCart || level.levelNumber >= 3;
    if (!enabled) return;

    if (_activeCart != null) {
      final cart = _activeCart!;
      cart.wobblePhase += dt;
      if (cart.phase == PazarCartPhase.warning) {
        cart.warningRemaining -= dt;
        if (cart.warningRemaining <= 0) {
          cart.warningRemaining = 0;
          cart.phase = PazarCartPhase.dazed;
          _showTopNotice(
            'Pazar arabası ayağına çarptı!',
            const Color(0xFFFBBF24),
            duration: 3.0,
          );
          if (enableHaptics) {
            HapticFeedback.mediumImpact();
          }
        }
      } else {
        cart.dazeRemaining -= dt;
        if (cart.dazeRemaining <= 0) {
          _activeCart = null;
          _cartCooldown = 12.0 + _rng.nextDouble() * 4.5;
        }
      }
      return;
    }

    _cartCooldown -= dt;
    if (_cartCooldown <= 0 &&
        _activeZabita == null &&
        _activeStreetKid == null &&
        activeObstacleCount < PazarViewModel.maxConcurrentObstacles) {
      _activeCart = PazarMarketCartEvent(fromLeft: _rng.nextBool());
      _showTopNotice(
        'Dikkat! Pazar arabası geliyor!',
        const Color(0xFFFDE68A),
        duration: 1.0,
      );
    }
  }

  void _updateBonusCat(double dt) {
    if (_activeCat != null) {
      final cat = _activeCat!;
      cat.walkPhase += dt * 9.5;
      switch (cat.phase) {
        case PazarCatPhase.entering:
          final delta = cat.stopSpot - cat.position;
          final dist = delta.distance;
          const speed = 52.0;
          if (dist <= 6.0) {
            cat.position = cat.stopSpot;
            cat.phase = PazarCatPhase.waiting;
          } else {
            cat.position =
                cat.position + (delta / dist) * min(dist, speed * dt);
          }
        case PazarCatPhase.waiting:
          cat.waitElapsed += dt;
          if (cat.waitElapsed >= cat.waitDuration) {
            // Beslenmeden giderse hiçbir ceza yok!
            cat.phase = PazarCatPhase.leaving;
            cat.exitTimer = 0.9;
          }
        case PazarCatPhase.fed:
        case PazarCatPhase.leaving:
          cat.exitTimer -= dt;
          final exitDir = cat.fromLeft ? 1.0 : -1.0;
          cat.position = Offset(
            cat.position.dx + exitDir * 72 * dt,
            cat.position.dy,
          );
      }
      if (cat.isFinished) {
        _activeCat = null;
      }
      return;
    }

    if (!level.hasBonusCat || !_catScheduledThisShift || _catSpawnedThisShift) {
      return;
    }
    if (_elapsedTime >= _catTriggerElapsed && !isZabitaActive) {
      _catSpawnedThisShift = true;
      _activeCat = PazarCatEvent(fromLeft: _rng.nextBool());
      audioPlayer?.playCatMeow();
      _showTopNotice(
        'PAZAR KEDİSİ GELDİ! Simit verip +1 ♥ kazan!',
        const Color(0xFFF472B6),
        duration: 2.6,
      );
    }
  }

  void _spawnNextCustomer() {
    // 0) İlerleyen bölümlerde (Bölüm 6+) tezgah başındaki pazarcılar da acıkıp simit ister!
    final activeVendors = _customers
        .where(
          (c) =>
              c.status == PazarCustomerStatus.waiting &&
              c.kind == PazarCustomerKind.vendor,
        )
        .toList();
    if (level.hasHungryVendors &&
        activeVendors.isEmpty &&
        _rng.nextDouble() < 0.32) {
      final stall = PazarLayout.stalls[_rng.nextInt(PazarLayout.stalls.length)];
      final pat = level.patienceSeconds * 1.08;
      _customers.add(
        PazarCustomerInstance(
          id: _nextCustomerId++,
          kind: PazarCustomerKind.vendor,
          style: PazarTeyzeStyle.all[stall.id % PazarTeyzeStyle.all.length],
          stallId: stall.id,
          facingLeft: !stall.isLeftSide,
          position: stall.vendorSpot,
          patienceMax: pat,
          patienceLeft: pat,
          hitRadius: 34.0,
        ),
      );
      return;
    }

    // 1) Yoldan geçen teyze (Bölüm 4+)
    final activeRoadWalkers = _customers
        .where(
          (c) =>
              c.status == PazarCustomerStatus.waiting &&
              c.kind == PazarCustomerKind.roadWalker,
        )
        .length;
    if (level.hasRoadWalkers &&
        activeRoadWalkers < 1 &&
        _rng.nextDouble() < 0.34) {
      final walkDown = _rng.nextBool();
      final laneX = 178.0 + _rng.nextDouble() * 34.0;
      final style =
          PazarTeyzeStyle.all[_rng.nextInt(PazarTeyzeStyle.all.length)];
      final pat = level.patienceSeconds * 1.1;
      _customers.add(
        PazarCustomerInstance(
          id: _nextCustomerId++,
          kind: PazarCustomerKind.roadWalker,
          style: style,
          position: Offset(laneX, walkDown ? 156.0 : 532.0),
          patienceMax: pat,
          patienceLeft: pat,
          walkSpeed: level.roadWalkerSpeed,
          walkDirY: walkDown ? 1.0 : -1.0,
          hitRadius: 34.0,
        ),
      );
      return;
    }

    // 2) Boş tezgah önlerini bul (pazarcı müşterisi ayrı arkada beklediği için ön tezgahı engellemez)
    final occupiedStalls = _customers
        .where(
          (c) =>
              c.status == PazarCustomerStatus.waiting &&
              c.stallId != null &&
              c.kind != PazarCustomerKind.vendor,
        )
        .map((c) => c.stallId!)
        .toSet();
    final freeStalls = PazarLayout.stalls
        .where((s) => !occupiedStalls.contains(s.id))
        .toList();
    if (freeStalls.isEmpty) return;

    final stall = freeStalls[_rng.nextInt(freeStalls.length)];

    // 3) Yan yana bekleyen iki teyze (Bölüm 6+, her birine ayrı simit!)
    final canSpawnPair =
        level.hasSideBySide &&
        activeWaitingCount + 2 <= level.maxConcurrentCustomers &&
        _rng.nextDouble() < 0.42;
    if (canSpawnPair) {
      for (var slot = 0; slot < 2; slot++) {
        final style = PazarTeyzeStyle
            .all[(_nextCustomerId + slot) % PazarTeyzeStyle.all.length];
        final pat = level.patienceSeconds * (1.02 + slot * 0.12);
        _customers.add(
          PazarCustomerInstance(
            id: _nextCustomerId++,
            kind: PazarCustomerKind.sideBySide,
            style: style,
            stallId: stall.id,
            slotIndex: slot,
            facingLeft: !stall.isLeftSide,
            position: stall.pairSpots[slot],
            patienceMax: pat,
            patienceLeft: pat,
            hitRadius: 28.0,
          ),
        );
      }
      return;
    }

    // 4) Tekil tezgah önü teyzesi
    final style = PazarTeyzeStyle.all[_rng.nextInt(PazarTeyzeStyle.all.length)];
    final jitter = 0.92 + _rng.nextDouble() * 0.16;
    final pat = level.patienceSeconds * jitter;
    _customers.add(
      PazarCustomerInstance(
        id: _nextCustomerId++,
        kind: PazarCustomerKind.stallFront,
        style: style,
        stallId: stall.id,
        facingLeft: !stall.isLeftSide,
        position: stall.singleSpot,
        patienceMax: pat,
        patienceLeft: pat,
        hitRadius: 32.0,
      ),
    );
  }

  PazarVoiceLine _pickNonRepeatingLine(
    List<PazarVoiceLine> pool,
    String? lastAsset,
  ) {
    var idx = _rng.nextInt(pool.length);
    if (pool.length > 1 && pool[idx].assetPath == lastAsset) {
      idx = (idx + 1) % pool.length;
    }
    return pool[idx];
  }

  PazarVoiceLine _pickMissLine() {
    final line = _pickNonRepeatingLine(
      PazarAudioService.missReactionLines,
      _lastMissAsset,
    );
    _lastMissAsset = line.assetPath;
    return line;
  }

  void _triggerVendorShout() {
    final line = _pickNonRepeatingLine(
      PazarAudioService.vendorShoutLines,
      _lastVendorShoutAsset,
    );
    _lastVendorShoutAsset = line.assetPath;
    _activeVendorStallId = _rng.nextInt(PazarLayout.stalls.length);
    _vendorBubbleText = line.text;
    _vendorBubbleTimer = 2.6;
    _vendorShoutCooldown = 9.5 + _rng.nextDouble() * 4.5;
    audioPlayer?.playVendorShout(line.assetPath);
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
      audioPlayer?.stopMarketAmbience();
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
    for (final c in _customers) {
      if (c.status == PazarCustomerStatus.waiting && c.patienceLeft < 3.5) {
        c.patienceLeft = min(c.patienceMax, 4.5);
      }
    }
    audioPlayer?.startMarketAmbience();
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
    final totalServedNow = _servedCount;
    final questDelta = totalServedNow - _reportedServedToQuest;
    final totalDelta = totalServedNow - _reportedServedToTotal;
    if (questDelta > 0) _reportedServedToQuest = totalServedNow;
    if (totalDelta > 0) {
      _reportedServedToTotal = totalServedNow;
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
    audioPlayer?.stopMarketAmbience();
    _earnedStars = SharedThrowMechanics.calculateStars(
      lives: _lives,
      score: _score,
      twoStarScore: level.twoStarScore,
      threeStarScore: level.threeStarScore,
    );
    progressRepository?.savePazarLevelResult(
      levelNumber: level.levelNumber,
      stars: _earnedStars,
      score: _score,
    );
    _flushQuestAndServed(completedShift: true);
    notifyListeners();
  }

  void _showTopNotice(String text, Color accentColor, {double duration = 2.4}) {
    _topNotice = PazarTopNotice(
      text: text,
      accentColor: accentColor,
      duration: duration,
    );
  }

  void _spawnBurst(Offset center, int count, {required bool golden}) {
    for (var i = 0; i < count; i++) {
      final ang = _rng.nextDouble() * pi * 2;
      final spd = 30 + _rng.nextDouble() * 88;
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
              : const Color(0xFFFCA5A5),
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
    _vendorsServedCount = 0;
    _missedCount = 0;
    _earnedStars = 0;
    _rewardedReviveUsed = false;
    _reportedServedToQuest = 0;
    _reportedServedToTotal = 0;
    _zabitaHitsCount = 0;
    _streetKidsShooedCount = 0;
    _streetKidStealsCount = 0;
    _catsFedCount = 0;
    _throwsCount = 0;
    _shiftTimeRemaining = level.shiftDurationSeconds;
    _elapsedTime = 0.0;
    _spawnCooldown = 1.2;
    _zabitaCooldown = 4.8;
    _streetKidCooldown = 5.2;
    _windCooldown = 5.8;
    _vendorShoutCooldown = 8.0;
    _catSpawnedThisShift = false;
    _catScheduledThisShift =
        level.hasBonusCat && _rng.nextDouble() < level.catSpawnChance;
    _catTriggerElapsed =
        level.shiftDurationSeconds * (0.34 + _rng.nextDouble() * 0.28);
    _isCharging = false;
    _isThrowCancelled = false;
    _chargeValue = 0.0;
    _chargeDir = 1;
    _aimAngle = -pi / 2;
    _playerThrowPoseTimer = 0.0;
    _playerHappyTimer = 0.0;
    _playerSadTimer = 0.0;
    _activeVendorStallId = null;
    _vendorBubbleText = '';
    _vendorBubbleTimer = 0.0;
    _tray.reset();
    _customers.clear();
    _simits.clear();
    _particles.clear();
    _banners.clear();
    _activeZabita = null;
    _activeStreetKid = null;
    _activeWind = null;
    _activeCart = null;
    _cartCooldown = 9.5 + _rng.nextDouble() * 3.5;
    _activeCat = null;
    _topNotice = null;

    for (var i = 0; i < level.initialCustomers; i++) {
      _spawnNextCustomer();
    }
    _phase = startPlaying ? GamePhase.playing : GamePhase.ready;
  }
}
