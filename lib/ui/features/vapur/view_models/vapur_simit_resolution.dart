part of 'vapur_view_model.dart';

/// Vapur simit isabet, havada kaptı, hırsız ve rakip çift çözümlemeleri.
extension VapurSimitResolution on VapurViewModel {
  /// Martının kendisine veya altındaki hedef gölgesine göre en yakın uçan martıyı bulur.
  /// Altın simit buff'ı aktifken isabet yarıçapı +16 px genişler.
  SeagullInstance? findHitSeagull(Offset land, {double radiusOffset = 0.0}) {
    SeagullInstance? best;
    var bestDist = double.infinity;
    final bonusRadius = activeHitRadiusBonus;
    for (final g in _seagulls) {
      if (g.status != SeagullStatus.flying) continue;
      final dBody = (land - g.position).distance;
      final dShadow = (land - g.targetShadowCenter).distance;
      final d = min(dBody, dShadow);
      final effectiveRadius =
          g.hitRadius * SharedThrowMechanics.globalHitRadiusMultiplier +
          bonusRadius +
          radiusOffset;
      if (d <= effectiveRadius && d < bestDist) {
        bestDist = d;
        best = g;
      }
    }
    return best;
  }

  /// Uçan simit havadaki görsel konumunda bir martının gövdesine denk gelirse
  /// "Havada kaptı!" yakalamasını bulur.
  SeagullInstance? findAirCatchSeagull(Offset visualSimitPos) {
    SeagullInstance? best;
    var bestDist = double.infinity;
    final catchRadius = 26.0 + activeHitRadiusBonus * 0.5;
    for (final g in _seagulls) {
      if (g.status != SeagullStatus.flying) continue;
      // Başkasının simidine saldıran hırsız martı "Havada kaptı!" bonusu vermez.
      if (g.isDashingToSteal) continue;
      final d = (visualSimitPos - g.position).distance;
      if (d <= catchRadius && d < bestDist) {
        bestDist = d;
        best = g;
      }
    }
    return best;
  }

  /// Başka bir martıya atılan simit için hızlanıp kapabilecek en yakın Hırsız Martıyı bulur.
  SeagullInstance? _findThiefInterceptor(
    VapurFlyingSimit simit, {
    double maxRange = 165.0,
  }) {
    // Doğrudan Hırsız'a atıldıysa çalma değil normal besleme sayılır!
    if (simit.aimedAtThief) return null;

    final intended = _findSeagullById(simit.intendedTargetSeagullId);
    final intendedValid =
        intended != null &&
        intended.status == SeagullStatus.flying &&
        !intended.archetype.canStealSimit;
    final currentHit = findHitSeagull(simit.landingPoint);
    final hasOtherVictim =
        intendedValid ||
        (currentHit != null && !currentHit.archetype.canStealSimit);
    if (!hasOtherVictim) return null;

    SeagullInstance? best;
    var bestDist = double.infinity;
    for (final g in _seagulls) {
      if (g.status != SeagullStatus.flying) continue;
      if (!g.archetype.canStealSimit || g.stealCooldown > 0) continue;
      final d = (g.position - simit.landingPoint).distance;
      if (d <= maxRange && d < bestDist) {
        bestDist = d;
        best = g;
      }
    }
    return best;
  }

  SeagullInstance? _findNearbyThiefSeagull(VapurFlyingSimit simit) {
    return _findThiefInterceptor(simit, maxRange: 86.0);
  }

  void _resolveThiefSteal(SeagullInstance thief, VapurFlyingSimit simit) {
    _thiefStealsCount++;
    _servedCount++;
    _combo = 0;
    _playerSadTimer = 0.85;
    _playerHappyTimer = 0.0;
    thief.simitsReceived++;
    thief.stealCooldown = 4.5;
    thief.isDashingToSteal = false;
    thief.stealDashTarget = null;
    thief.position = Offset.lerp(thief.position, simit.visualPosition, 0.72)!;
    // Simidi kapan hırsız martı beslenen martı sayılır ve hızla ekrandan uçup gider.
    _clearHazardsTargeting(thief.id);
    _progressRepository?.recordSeagullFed(thief.archetype.type);
    thief.status = SeagullStatus.fed;
    thief.stateTimer = 0.9;
    final escapeDir = thief.velocity.dx >= 0 ? 1.0 : -1.0;
    thief.velocity = Offset(escapeDir * 145.0, 0);
    _spawnBurst(thief.position, 10, golden: false);
    _audioPlayer?.playSeagull();
    _addBanner(
      Offset(thief.position.dx, thief.position.dy - 24),
      'Hırsız martı simidi kaptı!',
      const Color(0xFFFCA5A5),
      1.0,
    );
  }

  void _resolvePlayerSimitLand(VapurFlyingSimit simit) {
    final land = simit.landingPoint;
    final hit = findHitSeagull(land, radiusOffset: 4.0);

    if (hit == null) {
      _combo = 0;
      _missedCount++;
      _playerSadTimer = 0.85;
      _playerHappyTimer = 0.0;
      _spawnBurst(land, 8, golden: simit.isGolden);
      // Iskalanan simit suda yüzer, ördek ya da balık gelip kapar (yalnızca görsel)
      if (_waterSimits.length >= 5) {
        _waterSimits.removeAt(0);
      }
      _waterSimits.add(
        FloatingWaterSimit(
          position: Offset(
            land.dx.clamp(36.0, SharedThrowMechanics.worldWidth - 36.0),
            land.dy.clamp(170.0, 545.0),
          ),
          critterType: _rng.nextBool()
              ? WaterCritterType.duck
              : WaterCritterType.fish,
          approachFromRight: _rng.nextBool(),
          isGolden: simit.isGolden,
        ),
      );
      _addBanner(
        Offset(land.dx, land.dy - 10),
        'Denize düştü!',
        const Color(0xFF93C5FD),
        0.92,
      );
      return;
    }

    _resolvePlayerSimitHit(hit, simit, airCatch: false);
  }

  void _resolvePlayerSimitHit(
    SeagullInstance hit,
    VapurFlyingSimit simit, {
    required bool airCatch,
  }) {
    hit.simitsReceived++;
    _audioPlayer?.playSeagull();

    // Altın simit isabet ederse 10 sn boyunca tüm martılarda isabet alanı genişler!
    if (simit.isGolden) {
      _goldenBuffRemaining = VapurViewModel.goldenBuffDurationSeconds;
      _showTopNotice(
        'ALTIN SİMİT! 10 sn geniş isabet',
        const Color(0xFFFACC15),
        duration: 2.5,
      );
    }

    // Reis Martı gibi 2 simit isteyen martıda 1. simit
    if (hit.simitsReceived < hit.archetype.simitsRequired) {
      hit.patienceLeft = min(hit.patienceMax, hit.patienceLeft + 4.5);
      _spawnBurst(hit.position, 14, golden: true);
      if (airCatch) {
        _airCatchesCount++;
        _score += VapurViewModel.airCatchBonus;
      }
      _addBanner(
        Offset(hit.position.dx, hit.position.dy - 24),
        airCatch
            ? 'Havada kaptı!'
            : 'REİS ${hit.simitsReceived}/${hit.archetype.simitsRequired} — Bir simit daha!',
        const Color(0xFFFEF08A),
        1.02,
      );
      return;
    }

    // Martı doydu!
    _combo++;
    if (_combo > _bestCombo) _bestCombo = _combo;
    _servedCount++;
    _playerHappyTimer = 0.85;
    _playerSadTimer = 0.0;
    _progressRepository?.recordSeagullFed(hit.archetype.type);

    var extraBonus = 0;
    String? specialBanner;

    // Reis Martı 2 simitle doyduğunda +1 Can bonusu verir!
    if (hit.archetype.type == SeagullType.reis) {
      if (_lives < SharedThrowMechanics.maxLivesWithBonus) {
        _lives++;
        specialBanner = 'REİS MARTI DOYDU! +1 ♥';
        _showTopNotice(
          'REİS MARTI DOYDU! +1 ♥',
          const Color(0xFF4ADE80),
          duration: 2.2,
        );
      } else {
        extraBonus += 150;
        specialBanner = 'REİS MARTI DOYDU! +150';
      }
    }

    // 5x kombo serisinde bölüm başına 1 kez +1 Can bonusu!
    if (!_comboLifeBonusGranted &&
        _combo >= 5 &&
        _lives < SharedThrowMechanics.maxLivesWithBonus) {
      _comboLifeBonusGranted = true;
      _lives++;
      _showTopNotice(
        '${_combo}x KOMBO! +1 ♥',
        const Color(0xFF4ADE80),
        duration: 2.2,
      );
      specialBanner ??= '${_combo}x KOMBO! +1 ♥';
    }

    if (airCatch) {
      extraBonus += VapurViewModel.airCatchBonus;
      _airCatchesCount++;
      specialBanner = 'Havada kaptı!';
    }

    // Rakip çiftin hedeflediği kalpli martıya önce biz ulaştırdık!
    if (hit.targetedByCouple) {
      extraBonus += VapurViewModel.coupleBeatBonus;
      _coupleBeatsCount++;
      hit.targetedByCouple = false;
      _cancelRivalCoupleAttack();
      _playerSpeech = 'Burda romantizme yer yok!';
      _playerSpeechTimer = 2.1;
      _audioPlayer?.playNoRomanceLine();
      specialBanner =
          'Burda romantizme yer yok! +${VapurViewModel.coupleBeatBonus}';
    }

    // Oltanın hedeflediği martıyı 1,5 sn içinde kurtardık!
    if (hit.targetedByRod && _activeRod?.targetSeagullId == hit.id) {
      extraBonus += VapurViewModel.rodRescueBonus;
      _rodRescuesCount++;
      hit.targetedByRod = false;
      _activeRod = null;
      _lastHazardEndElapsed = _elapsedTime;
      specialBanner = 'Martı kurtuldu! +${VapurViewModel.rodRescueBonus}';
    }

    final distBonus = hit.position.dy < 250
        ? 50
        : (hit.position.dy < 350 ? 25 : 0);
    final mult = currentComboMultiplier;
    final rushMult = _isBonusRush ? 1.25 : 1.0;
    final goldenMult = simit.isGolden ? 1.5 : 1.0;
    final gained =
        ((hit.archetype.basePoints + distBonus + extraBonus) *
                mult *
                rushMult *
                goldenMult)
            .round();
    _score += gained;

    hit.status = SeagullStatus.fed;
    hit.stateTimer = 0.9;
    _spawnBurst(hit.position, simit.isGolden ? 22 : 16, golden: true);
    _addBanner(
      Offset(hit.position.dx, hit.position.dy - 24),
      specialBanner ??
          (simit.isGolden
              ? 'ALTIN SİMİT! +$gained'
              : (_combo >= 3 ? '${_combo}x SERİ! +$gained' : '+$gained')),
      specialBanner != null || simit.isGolden
          ? const Color(0xFF86EFAC)
          : const Color(0xFFFDE68A),
      specialBanner != null ? 1.05 : 1.0,
    );
    if (enableHaptics) {
      HapticFeedback.mediumImpact();
    }
  }

  void _resolveRivalCoupleSimitLand(VapurFlyingSimit simit) {
    final targetId = simit.rivalTargetSeagullId;
    final target = _findSeagullById(targetId);
    if (target != null &&
        target.status == SeagullStatus.flying &&
        target.targetedByCouple) {
      target.targetedByCouple = false;
      target.status = SeagullStatus.takenByCouple;
      target.stateTimer = 0.9;
      _rivalCouple.speech = 'Ay ne tatlı!';
      _rivalCouple.speechTimer = 1.6;
      _loseLife(
        Offset(target.position.dx, target.position.dy - 24),
        'Çift önce attı! -1 ♥',
      );
    }
    _rivalCouple.phase = RivalCouplePhase.cooldown;
    _rivalCouple.targetSeagullId = null;
    _rivalCouple.windupProgress = 0.0;
    _lastHazardEndElapsed = _elapsedTime;
    _coupleCooldown = level.coupleIntervalSeconds;
  }
}
