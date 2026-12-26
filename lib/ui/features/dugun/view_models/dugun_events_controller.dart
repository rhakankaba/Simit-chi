part of 'dugun_view_model.dart';

/// Köy Düğünü simit isabet çözümlemesi, 4 düğün engeli, gelin çiçeği (+1 can) ve bölüm akışı.
extension DugunEventsController on DugunViewModel {
  /// Havadaki simitin Gelinin Kız Kardeşi'ne çarpması veya Pistten Alınmayan Çocuklar
  /// tarafından havada kapılması kontrolü.
  bool _checkMidFlightInterception(DugunFlyingSimit simit) {
    final pos = simit.groundPosition;

    // 1) Gelinin kız kardeşi pistten geçerken simit çarparsa: -1 CAN!
    final sister = _activeBrideSister;
    if (sister != null &&
        sister.phase == BrideSisterPhase.crossing &&
        !sister.wasHit &&
        simit.progress >= 0.28 &&
        simit.progress <= 0.94 &&
        (pos - sister.position).distance <= sister.hitRadius) {
      _handleBrideSisterHit(sister);
      simit.intercepted = true;
      return true;
    }

    // 2) Pistten alınmayan çocuklar halayın yanında koşarken simidi havada kapar!
    final kids = _activeRunawayKids;
    if (kids != null &&
        kids.phase == RunawayKidsPhase.roaming &&
        simit.progress >= 0.22 &&
        simit.progress <= 0.94 &&
        _isNearRunawayKids(pos, kids)) {
      _handleRunawayKidsSnatch(kids, pos);
      simit.intercepted = true;
      return true;
    }

    return false;
  }

  bool _isNearRunawayKids(Offset point, RunawayKidsEvent kids) {
    final kid1 = kids.position;
    final kid2 = Offset(
      kids.position.dx - kids.dirX * 26.0,
      kids.position.dy + 6.0,
    );
    return (point - kid1).distance <= kids.interceptRadius ||
        (point - kid2).distance <= kids.interceptRadius;
  }

  void _handleBrideSisterHit(BrideSisterEvent sister) {
    sister.wasHit = true;
    _sisterHitCount++;
    audioPlayer?.playSisterHit();
    final spoken = _speakForObstacle(DugunVoiceRole.kizKardes);
    _spawnBurst(sister.position, 14, golden: false);
    _showTopNotice(
      'Gelinin kız kardeşine çarptın! -1 ♥',
      const Color(0xFFF472B6),
      duration: 2.3,
    );
    _loseLife(
      Offset(sister.position.dx, sister.position.dy - 26),
      spoken ?? 'Ayy saçım makyajım! -1 ♥',
    );
  }

  void _handleRunawayKidsSnatch(RunawayKidsEvent kids, Offset snatchPos) {
    kids.phase = RunawayKidsPhase.snatched;
    kids.snatchAnimTimer = 1.65;
    _kidsSnatchCount++;
    _combo = 0;
    _playerSadTimer = 0.75;
    _playerHappyTimer = 0.0;
    audioPlayer?.playKidSnatch();
    final spoken = _speakForObstacle(DugunVoiceRole.cocuklar);
    _spawnBurst(snatchPos, 12, golden: false);
    _showTopNotice(
      'Pistten alınmayan çocuklar simidi kaptı!',
      const Color(0xFFFB923C),
      duration: 2.6,
    );
    _addBanner(
      Offset(kids.position.dx, kids.position.dy - 26),
      spoken ?? 'Simidi kaptılar!',
      const Color(0xFFFDBA74),
      1.04,
    );
    if (enableHaptics) {
      HapticFeedback.lightImpact();
    }
  }

  void _resolveSimitLand(DugunFlyingSimit simit) {
    final land = simit.landingPoint;

    // 1) Gelinin kız kardeşine iniş anında isabet kontrolü (-1 CAN)
    final sister = _activeBrideSister;
    if (sister != null &&
        sister.phase == BrideSisterPhase.crossing &&
        !sister.wasHit &&
        (land - sister.position).distance <= sister.hitRadius + 4.0) {
      _handleBrideSisterHit(sister);
      return;
    }

    // 2) Pistten alınmayan çocuklara iniş anında kaptırma kontrolü
    final kids = _activeRunawayKids;
    if (kids != null &&
        kids.phase == RunawayKidsPhase.roaming &&
        _isNearRunawayKids(land, kids)) {
      _handleRunawayKidsSnatch(kids, land);
      return;
    }

    // 3) Bonus havada süzülen GELİN ÇİÇEĞİ isabeti: +1 CAN (maks 5, skor/hedef sayacına SAYILMAZ!)
    final bouquet = _activeBouquet;
    if (bouquet != null &&
        !bouquet.caught &&
        (land - bouquet.position).distance <= bouquet.hitRadius + 6.0) {
      bouquet.caught = true;
      bouquet.caughtAnimTimer = 0.85;
      _bouquetCaughtCount++;
      _playerHappyTimer = 0.9;
      _playerSadTimer = 0.0;
      audioPlayer?.playBouquetCatch();
      _spawnBurst(bouquet.position, 20, golden: true);
      if (_lives < SharedThrowMechanics.maxLivesWithBonus) {
        _lives++;
        _addBanner(
          Offset(bouquet.position.dx, bouquet.position.dy - 22),
          'Gelin çiçeğini yakaladın! +1 ♥',
          const Color(0xFFFB7185),
          1.12,
        );
      } else {
        _addBanner(
          Offset(bouquet.position.dx, bouquet.position.dy - 22),
          'Gelin çiçeği yakalandı!',
          const Color(0xFFFDA4AF),
          1.08,
        );
      }
      if (enableHaptics) {
        HapticFeedback.mediumImpact();
      }
      return;
    }

    // 4) Düğün hedeflerine isabet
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
        speech = _speakForTarget(nearest, DugunVoiceMood.miss);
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

    final base = hit.isMoving
        ? 160
        : (hit.kind == DugunTargetKind.bride ||
              hit.kind == DugunTargetKind.groom)
        ? 140
        : 115;
    final distBonus = hit.position.dy < 240
        ? 45
        : (hit.position.dy < 360 ? 25 : 0);
    final gained = ((base + distBonus) * currentComboMultiplier).round();
    _score += gained;

    hit.status = DugunTargetStatus.served;
    hit.stateTimer = 0.95;
    audioPlayer?.playHit();
    _speakForTarget(hit, DugunVoiceMood.thanks);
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

  /// İki düğün engeli asla aynı anda başlamaz!
  bool get _canStartNewObstacle =>
      activeObstacleCount == 0 &&
      _activeBouquet == null &&
      (_elapsedTime - _lastObstacleEventElapsed) >=
          DugunViewModel.minObstacleGapSeconds;

  void _updateBrideSister(double dt) {
    if (!level.hasBrideSister) return;
    if (_activeBrideSister != null) {
      final s = _activeBrideSister!;
      s.walkPhase += dt * 7.5;
      if (s.phase == BrideSisterPhase.warning) {
        s.warningRemaining -= dt;
        if (s.warningRemaining <= 0) {
          s.warningRemaining = 0;
          s.phase = BrideSisterPhase.crossing;
          _showTopNotice(
            'Gelinin kız kardeşi geçiyor! Simit çarpma!',
            const Color(0xFFF472B6),
            duration: 2.2,
          );
        }
      } else {
        final dir = s.fromLeft ? 1.0 : -1.0;
        s.position = Offset(s.position.dx + dir * s.speed * dt, s.laneY);
        if (s.isFinished) {
          _activeBrideSister = null;
          _lastObstacleEventElapsed = _elapsedTime;
          _sisterCooldown =
              level.sisterIntervalSeconds * (0.85 + _rng.nextDouble() * 0.32);
        }
      }
      return;
    }

    _sisterCooldown -= dt;
    if (_sisterCooldown <= 0 && _canStartNewObstacle) {
      _activeBrideSister = BrideSisterEvent(fromLeft: _rng.nextBool());
      _sisterSpawnsCount++;
      _lastObstacleEventElapsed = _elapsedTime;
      _showTopNotice(
        'Dikkat! Gelinin kız kardeşi piste çıkıyor...',
        const Color(0xFFF9A8D4),
        duration: 1.5,
      );
    }
  }

  void _updateTipsyFriends(double dt) {
    if (!level.hasTipsyFriends) return;
    if (_activeTipsyFriends != null) {
      final f = _activeTipsyFriends!;
      f.wobblePhase += dt;
      if (f.phase == TipsyFriendsPhase.approaching) {
        f.approachRemaining -= dt;
        final p = f.approachProgress;
        final targetPos = Offset(
          SharedThrowMechanics.playerPos.dx + (f.fromLeft ? -28.0 : 28.0),
          SharedThrowMechanics.playerPos.dy - 14.0,
        );
        final sway = sin(f.wobblePhase * 12.0) * 10.0 * (1.0 - p);
        f.position = Offset(
          f.startPos.dx + (targetPos.dx - f.startPos.dx) * p + sway,
          f.startPos.dy + (targetPos.dy - f.startPos.dy) * p,
        );
        if (f.approachRemaining <= 0) {
          f.approachRemaining = 0;
          f.phase = TipsyFriendsPhase.bumped;
          audioPlayer?.playTipsyBump();
          final spoken = _speakForObstacle(DugunVoiceRole.arkadaslar);
          if (spoken != null) {
            _addBanner(
              f.position.translate(0, -28),
              spoken,
              const Color(0xFFE9D5FF),
              0.98,
            );
          }
          _showTopNotice(
            'Damadın arkadaşları çarptı! Nişangâh kayıyor!',
            const Color(0xFFD8B4FE),
            duration: 2.6,
          );
          _maybeShowTip(DugunMechanicTip.tipsyFriends);
          if (enableHaptics) {
            HapticFeedback.mediumImpact();
          }
        }
      } else {
        f.dazeRemaining -= dt;
        if (f.dazeRemaining <= 0) {
          _activeTipsyFriends = null;
          _lastObstacleEventElapsed = _elapsedTime;
          _tipsyCooldown =
              level.tipsyIntervalSeconds * (0.85 + _rng.nextDouble() * 0.35);
        }
      }
      return;
    }

    _tipsyCooldown -= dt;
    if (_tipsyCooldown <= 0 && _canStartNewObstacle) {
      _activeTipsyFriends = TipsyFriendsEvent(fromLeft: _rng.nextBool());
      _tipsySpawnsCount++;
      _lastObstacleEventElapsed = _elapsedTime;
      _showTopNotice(
        'Dikkat! Damadın yüksek promilli arkadaşları geliyor!',
        const Color(0xFFE9D5FF),
        duration: 1.2,
      );
    }
  }

  void _updateUncleMoney(double dt) {
    if (!level.hasUncleMoney) return;
    if (_activeUncleMoney != null) {
      final m = _activeUncleMoney!;
      if (m.phase == UncleMoneyPhase.warning) {
        m.warningRemaining -= dt;
        if (m.warningRemaining <= 0) {
          m.warningRemaining = 0;
          m.phase = UncleMoneyPhase.covered;
          _isCharging = false;
          _isThrowCancelled = false;
          _chargeValue = 0.0;
          audioPlayer?.playMoneySlap();
          _speakForObstacle(DugunVoiceRole.amca);
          _showTopNotice(
            'Damadın amcası alnına para yapıştırdı, görüş alanın kapalı!',
            const Color(0xFF4ADE80),
            duration: 2.6,
          );
          _maybeShowTip(DugunMechanicTip.uncleMoney);
        }
      } else {
        m.coverRemaining -= dt;
        if (m.coverRemaining <= 0) {
          _activeUncleMoney = null;
          _moneySwipeStartY = null;
          _moneySwipeBySecondary = false;
          _lastObstacleEventElapsed = _elapsedTime;
          _moneyCooldown =
              level.moneyIntervalSeconds * (0.85 + _rng.nextDouble() * 0.35);
        }
      }
      return;
    }

    _moneyCooldown -= dt;
    if (_moneyCooldown <= 0 && _canStartNewObstacle) {
      _activeUncleMoney = UncleMoneyEvent();
      _lastObstacleEventElapsed = _elapsedTime;
      _showTopNotice(
        'Damadın amcası desteyle yaklaşıyor!',
        const Color(0xFF86EFAC),
        duration: 1.1,
      );
    }
  }

  void _updateRunawayKids(double dt) {
    if (!level.hasRunawayKids) return;
    if (_activeRunawayKids != null) {
      final k = _activeRunawayKids!;
      k.runPhase += dt * 9.0;
      if (k.phase == RunawayKidsPhase.roaming) {
        k.durationRemaining -= dt;
        var nx = k.position.dx + k.dirX * k.speed * dt;
        if (nx < DugunLayout.runawayKidsMinX) {
          nx = DugunLayout.runawayKidsMinX;
          k.dirX = 1.0;
        } else if (nx > DugunLayout.runawayKidsMaxX) {
          nx = DugunLayout.runawayKidsMaxX;
          k.dirX = -1.0;
        }
        final hop = sin(k.runPhase).abs() * 4.0;
        k.position = Offset(nx, DugunLayout.runawayKidsY - hop);
        if (k.isFinished) {
          _activeRunawayKids = null;
          _lastObstacleEventElapsed = _elapsedTime;
          _runawayKidsCooldown =
              level.runawayKidsIntervalSeconds *
              (0.85 + _rng.nextDouble() * 0.35);
        }
      } else {
        // Simidi kapıp pistin kenarına doğru kaçıyorlar!
        k.snatchAnimTimer -= dt;
        k.position = Offset(
          k.position.dx + k.dirX * 145.0 * dt,
          k.position.dy - 14.0 * dt,
        );
        if (k.isFinished) {
          _activeRunawayKids = null;
          _lastObstacleEventElapsed = _elapsedTime;
          _runawayKidsCooldown =
              level.runawayKidsIntervalSeconds *
              (0.85 + _rng.nextDouble() * 0.35);
        }
      }
      return;
    }

    _runawayKidsCooldown -= dt;
    if (_runawayKidsCooldown <= 0 && _canStartNewObstacle) {
      _activeRunawayKids = RunawayKidsEvent(fromLeft: _rng.nextBool());
      _runawayKidsSpawnsCount++;
      _lastObstacleEventElapsed = _elapsedTime;
      _showTopNotice(
        'Dikkat! Pistte koşan çocuklar var!',
        const Color(0xFFFDBA74),
        duration: 1.8,
      );
      _maybeShowTip(DugunMechanicTip.runawayKids);
    }
  }

  void _updateBouquet(double dt) {
    if (!level.hasBouquetBonus || _plannedBouquets <= 0) return;

    if (_activeBouquet != null) {
      final b = _activeBouquet!;
      b.bobPhase += dt * 4.8;
      if (b.caught) {
        b.caughtAnimTimer -= dt;
        if (b.caughtAnimTimer <= 0) {
          _activeBouquet = null;
        }
        return;
      }
      final dir = b.fromLeft ? 1.0 : -1.0;
      b.position = Offset(
        b.position.dx + dir * b.speed * dt,
        DugunLayout.bouquetY + sin(b.bobPhase) * 6.5,
      );
      if (b.isOffScreen) {
        _activeBouquet = null;
      }
      return;
    }

    if (_bouquetsSpawnedCount >= _plannedBouquets) return;
    _bouquetCooldown -= dt;
    if (_bouquetCooldown <= 0 && activeObstacleCount == 0) {
      _activeBouquet = BrideBouquetEvent(fromLeft: _rng.nextBool());
      _bouquetsSpawnedCount++;
      _bouquetCooldown = 14.0 + _rng.nextDouble() * 8.0;
      _showTopNotice(
        'Gelin çiçeği havada! İsabet ettir: +1 ♥',
        const Color(0xFFFB7185),
        duration: 2.6,
      );
      _maybeShowTip(DugunMechanicTip.bouquet);
    }
  }

  void _spawnNextTarget() {
    final candidates = <DugunTargetInstance Function()>[];

    bool hasKindAtSlot(DugunTargetKind kind, int slot) {
      return _targets.any(
        (t) =>
            t.kind == kind &&
            t.seatSlot == slot &&
            t.status != DugunTargetStatus.left,
      );
    }

    final jitter = 0.92 + _rng.nextDouble() * 0.16;
    final pat = level.patienceSeconds * jitter;

    // 1) Masadaki Gelin (Seviye 1+)
    if (!hasKindAtSlot(DugunTargetKind.bride, 0)) {
      candidates.add(
        () => DugunTargetInstance(
          id: _nextTargetId++,
          kind: DugunTargetKind.bride,
          profile: DugunCharacterProfile.bride,
          seatSlot: 0,
          position: DugunLayout.bridePos,
          patienceMax: pat * 1.08,
          patienceLeft: pat * 1.08,
          hitRadius: 31.0,
        ),
      );
    }

    // 2) Masadaki Damat (Seviye 1+)
    if (!hasKindAtSlot(DugunTargetKind.groom, 0)) {
      candidates.add(
        () => DugunTargetInstance(
          id: _nextTargetId++,
          kind: DugunTargetKind.groom,
          profile: DugunCharacterProfile.groom,
          seatSlot: 0,
          position: DugunLayout.groomPos,
          patienceMax: pat * 1.08,
          patienceLeft: pat * 1.08,
          hitRadius: 31.0,
        ),
      );
    }

    // 3) Sandalyelerde oturan davetliler (zorluk arttıkça 2 → 4 → 6 kişi!)
    final seatCount = min(level.chairGuestCount, DugunLayout.chairSeats.length);
    for (var s = 0; s < seatCount; s++) {
      if (!hasKindAtSlot(DugunTargetKind.chairGuest, s)) {
        final prof = DugunCharacterProfile
            .chairGuests[s % DugunCharacterProfile.chairGuests.length];
        candidates.add(
          () => DugunTargetInstance(
            id: _nextTargetId++,
            kind: DugunTargetKind.chairGuest,
            profile: prof,
            seatSlot: s,
            position: DugunLayout.chairSeats[s],
            patienceMax: pat,
            patienceLeft: pat,
            hitRadius: 30.0,
          ),
        );
      }
    }

    // 4) Davulcu, Zurnacı ve Kazancı Aşçı (Seviye 2+: sahnedeki herkes simit isteyebilir!)
    if (level.allowOrchestraAndCookRequests) {
      if (!hasKindAtSlot(DugunTargetKind.davulcu, 0)) {
        candidates.add(
          () => DugunTargetInstance(
            id: _nextTargetId++,
            kind: DugunTargetKind.davulcu,
            profile: DugunCharacterProfile.davulcu,
            seatSlot: 0,
            position: DugunLayout.davulcuPos,
            patienceMax: pat * 1.05,
            patienceLeft: pat * 1.05,
            hitRadius: 31.0,
          ),
        );
      }
      if (!hasKindAtSlot(DugunTargetKind.zurnaci, 0)) {
        candidates.add(
          () => DugunTargetInstance(
            id: _nextTargetId++,
            kind: DugunTargetKind.zurnaci,
            profile: DugunCharacterProfile.zurnaci,
            seatSlot: 0,
            position: DugunLayout.zurnaciPos,
            patienceMax: pat * 1.05,
            patienceLeft: pat * 1.05,
            hitRadius: 30.0,
          ),
        );
      }
      if (!hasKindAtSlot(DugunTargetKind.cauldronCook, 0)) {
        candidates.add(
          () => DugunTargetInstance(
            id: _nextTargetId++,
            kind: DugunTargetKind.cauldronCook,
            profile: DugunCharacterProfile.cauldronCook,
            seatSlot: 0,
            position: DugunLayout.cookPos,
            patienceMax: pat * 1.05,
            patienceLeft: pat * 1.05,
            hitRadius: 31.0,
          ),
        );
      }
    }

    // 5) Ortada halay çeken hareketli insanlar (Seviye 3+: 2 → 3 → 4 kişi!)
    for (var h = 0; h < level.halayCount; h++) {
      if (!hasKindAtSlot(DugunTargetKind.halayDancer, h)) {
        final prof = DugunCharacterProfile
            .halayDancers[h % DugunCharacterProfile.halayDancers.length];
        final pos = DugunLayout.halayPositionForIndex(
          h,
          level.halayCount,
          _halayPhase,
        );
        candidates.add(
          () => DugunTargetInstance(
            id: _nextTargetId++,
            kind: DugunTargetKind.halayDancer,
            profile: prof,
            seatSlot: h,
            halayIndex: h,
            halayGroupSize: level.halayCount,
            position: pos,
            patienceMax: pat * 1.14,
            patienceLeft: pat * 1.14,
            hitRadius: 32.0,
          ),
        );
      }
    }

    if (candidates.isEmpty) return;
    final chosen = candidates[_rng.nextInt(candidates.length)];
    _targets.add(chosen());
  }

  DugunTargetInstance? _findNearestWaitingTarget(Offset point) {
    DugunTargetInstance? best;
    var bestDist = double.infinity;
    for (final t in _targets) {
      if (t.status != DugunTargetStatus.waiting) continue;
      final d = (point - t.position).distance;
      if (d < bestDist) {
        bestDist = d;
        best = t;
      }
    }
    return best;
  }

  /// Hedefin rolü ve cinsiyetine uygun bir `DugunVoiceLine` seçer (aynı replik
  /// art arda seçilmez). Konuşma balonu ve seslendirmeyi aynı anda başlatır;
  /// ses kapalıysa yalnızca balon görünür.
  String? _speakForTarget(DugunTargetInstance target, DugunVoiceMood mood) {
    final targetKey = '${target.kind.name}_${target.seatSlot}';
    final lastSpoken = _lastSpokenByTargetKey[targetKey];
    if (lastSpoken != null &&
        (_elapsedTime - lastSpoken) <
            DugunViewModel.perTargetSpeechCooldownSeconds) {
      return null;
    }

    final role = DugunVoiceLines.roleForTarget(target.kind, target.profile);
    final line = _pickNextLine(role, mood);
    if (line == null) return null;

    _lastSpokenByTargetKey[targetKey] = _elapsedTime;
    target.speech = line.text;
    target.speechTimer = 1.65;
    audioPlayer?.playVoiceLine(line);
    return line.text;
  }

  /// Engel olayları için (kız kardeş, arkadaşlar, amca, çocuklar) rastgele
  /// tekrar etmeyen replik seçer ve seslendirir.
  String? _speakForObstacle(DugunVoiceRole role) {
    final line = _pickNextLine(role, DugunVoiceMood.event);
    if (line == null) return null;
    audioPlayer?.playVoiceLine(line);
    return line.text;
  }

  DugunVoiceLine? _pickNextLine(DugunVoiceRole role, DugunVoiceMood mood) {
    final pool = DugunVoiceLines.forRoleAndMood(role, mood);
    if (pool.isEmpty) return null;

    final bucketKey = '${role.slug}_${mood.slug}';
    final lastIdx = _lastLineIndexByBucket[bucketKey];
    var idx = _rng.nextInt(pool.length);
    if (pool.length > 1 && lastIdx != null && idx == lastIdx) {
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
      if (t.status == DugunTargetStatus.waiting && t.patienceLeft < 3.5) {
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
    progressRepository?.saveDugunLevelResult(
      levelNumber: level.levelNumber,
      stars: _earnedStars,
      score: _score,
    );
    _flushQuestAndServed(completedShift: true);
    notifyListeners();
  }

  void _showTopNotice(String text, Color accentColor, {double duration = 2.4}) {
    _topNotice = DugunTopNotice(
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
                    : const Color(0xFFF472B6))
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
    _sisterSpawnsCount = 0;
    _sisterHitCount = 0;
    _tipsySpawnsCount = 0;
    _moneySwipedDismissCount = 0;
    _runawayKidsSpawnsCount = 0;
    _kidsSnatchCount = 0;
    _bouquetCaughtCount = 0;
    _throwsCount = 0;
    _earnedStars = 0;
    _rewardedReviveUsed = false;
    _reportedServedToQuest = 0;
    _reportedServedToTotal = 0;

    _shiftTimeRemaining = level.shiftDurationSeconds;
    _elapsedTime = 0.0;
    _halayPhase = 0.0;
    _spawnCooldown = 1.4;
    _sisterCooldown = 6.5 + _rng.nextDouble() * 4.0;
    _tipsyCooldown = 8.0 + _rng.nextDouble() * 4.5;
    _moneyCooldown = 10.0 + _rng.nextDouble() * 4.5;
    _runawayKidsCooldown = 11.5 + _rng.nextDouble() * 4.5;
    _plannedBouquets = !level.hasBouquetBonus
        ? 0
        : (level.maxBouquets <= 1 ? 1 : (1 + _rng.nextInt(2)));
    _bouquetsSpawnedCount = 0;
    _bouquetCooldown = 9.5 + _rng.nextDouble() * 7.5;
    _lastObstacleEventElapsed = -10.0;

    _isCharging = false;
    _isThrowCancelled = false;
    _chargeValue = 0.0;
    _chargeDir = 1;
    _aimAngle = -pi / 2;
    _moneySwipeStartY = null;
    _moneySwipeBySecondary = false;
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
    _activeBrideSister = null;
    _activeTipsyFriends = null;
    _activeUncleMoney = null;
    _activeRunawayKids = null;
    _activeBouquet = null;
    _topNotice = null;
    _activeTip = null;

    for (var i = 0; i < level.initialTargets; i++) {
      _spawnNextTarget();
    }
    _phase = startPlaying ? GamePhase.playing : GamePhase.ready;
  }
}
