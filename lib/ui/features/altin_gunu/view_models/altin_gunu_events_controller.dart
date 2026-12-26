part of 'altin_gunu_view_model.dart';

/// Altın Günü simit isabet çözümlemesi, 4 salon engeli, simit kapan çocuklar,
/// çeyrek altın bonusu (+1 can) ve bölüm akışı.
extension AltinGunuEventsController on AltinGunuViewModel {
  /// Havadaki simitin tepsiyle çay dağıtan geline çarpması (-1 can) veya
  /// Seviye 9–10'daki çocuklar tarafından havada kapılması (ıska, ek ceza yok) kontrolü.
  bool _checkMidFlightInterception(AltinGunuFlyingSimit simit) {
    final pos = simit.groundPosition;

    // 1) Tepsiyle çay dağıtan gelin: simit çarparsa -1 CAN + "Çaylar döküldü!"
    final bride = _activeTeaBride;
    if (bride != null &&
        bride.phase == TeaBridePhase.crossing &&
        !bride.wasHit &&
        simit.progress >= 0.28 &&
        simit.progress <= 0.94 &&
        (pos - bride.position).distance <= bride.hitRadius) {
      _handleTeaBrideHit(bride);
      simit.intercepted = true;
      return true;
    }

    // 2) Seviye 9–10'da göbek atan teyzelerle oynayan çocuklar simidi kapıp kaçar!
    if (_kids.isNotEmpty && simit.progress >= 0.30 && simit.progress <= 0.95) {
      for (final kid in _kids) {
        if (kid.isEscaping) continue;
        if ((pos - kid.position).distance <= kid.interceptRadius) {
          _handleKidSnatch(kid, pos);
          simit.intercepted = true;
          return true;
        }
      }
    }

    return false;
  }

  void _handleTeaBrideHit(TeaServingBrideEvent bride) {
    bride.wasHit = true;
    _teaBrideHitCount++;
    audioPlayer?.playTeaSpill();
    _spawnBurst(bride.position, 14, golden: false);
    _showTopNotice('Çaylar döküldü!', const Color(0xFFF87171), duration: 2.4);
    _loseLife(
      Offset(bride.position.dx, bride.position.dy - 26),
      'Çaylar döküldü! -1 ♥',
    );
  }

  /// Çocuk simidi havada kapıp kaçınca: ıska ile aynı sonuç (ek ceza / can kaybı YOK!),
  /// çocuk balonu ve kaçış animasyonu çalışır.
  void _handleKidSnatch(AltinGunuKidAgent kid, Offset snatchPos) {
    kid.snatchEscapeTimer = 1.65;
    _kidsSnatchCount++;
    _combo = 0;
    _missedCount++;
    _playerSadTimer = 0.72;
    _playerHappyTimer = 0.0;
    audioPlayer?.playKidSnatch();
    final line = _pickNextLine(
      AltinGunuVoiceRole.cocuk,
      AltinGunuVoiceMood.grab,
    );
    if (line != null) {
      kid.speech = line.text;
      kid.speechTimer = 1.65;
      audioPlayer?.playVoiceLine(line);
    }
    _spawnBurst(snatchPos, 10, golden: false);
    _addBanner(
      Offset(kid.position.dx, kid.position.dy - 24),
      kid.speech.isNotEmpty ? kid.speech : 'Alıp kaçtım bile!',
      const Color(0xFFFDBA74),
      1.02,
    );
    if (enableHaptics) {
      HapticFeedback.lightImpact();
    }
  }

  void _resolveSimitLand(AltinGunuFlyingSimit simit) {
    final land = simit.landingPoint;

    // 1) İniş anında tepsiyle çay dağıtan gelin çarpma kontrolü (-1 CAN)
    final bride = _activeTeaBride;
    if (bride != null &&
        bride.phase == TeaBridePhase.crossing &&
        !bride.wasHit &&
        (land - bride.position).distance <= bride.hitRadius + 4.0) {
      _handleTeaBrideHit(bride);
      return;
    }

    // 1b) Seviye 9–10'da simit tam çocukların üstüne inerse de kapıp kaçarlar!
    if (_kids.isNotEmpty) {
      for (final kid in _kids) {
        if (kid.isEscaping) continue;
        if ((land - kid.position).distance <= kid.interceptRadius) {
          _handleKidSnatch(kid, land);
          return;
        }
      }
    }

    // 2) Bonus ÇEYREK ALTIN isabeti: +1 CAN (maks 5, skor/hedef sayacına SAYILMAZ!)
    final gold = _activeQuarterGold;
    if (gold != null &&
        !gold.caught &&
        (land - gold.position).distance <= gold.hitRadius + 6.0) {
      gold.caught = true;
      gold.caughtAnimTimer = 0.85;
      _quarterGoldCaughtCount++;
      _playerHappyTimer = 0.9;
      _playerSadTimer = 0.0;
      audioPlayer?.playQuarterGoldChime();
      _spawnBurst(gold.position, 20, golden: true);
      if (_lives < SharedThrowMechanics.maxLivesWithBonus) {
        _lives++;
        _addBanner(
          Offset(gold.position.dx, gold.position.dy - 22),
          'Altın kurtuldu! +1 ♥',
          const Color(0xFFFDE047),
          1.12,
        );
      } else {
        _addBanner(
          Offset(gold.position.dx, gold.position.dy - 22),
          'Altın kurtuldu!',
          const Color(0xFFFDE047),
          1.08,
        );
      }
      _showTopNotice('Altın kurtuldu!', const Color(0xFFFACC15), duration: 2.0);
      if (enableHaptics) {
        HapticFeedback.mediumImpact();
      }
      return;
    }

    // 3) Altın Günü hedeflerine isabet
    final hit = findHitTarget(land, radiusOffset: 5.0);
    if (hit == null) {
      _combo = 0;
      _missedCount++;
      final hitDiningTable = AltinGunuLayout.isOnDiningTable(land);
      if (hitDiningTable) {
        _tableMissCount++;
      }
      _playerSadTimer = 0.8;
      _playerHappyTimer = 0.0;
      audioPlayer?.playMiss();
      _spawnBurst(land, 8, golden: false);

      final nearest = _findNearestWaitingTarget(land);
      String? speech;
      if (nearest != null) {
        speech = _speakForTarget(nearest, AltinGunuVoiceMood.miss);
      }
      _addBanner(
        Offset(land.dx, land.dy - 12),
        speech ?? (hitDiningTable ? 'Yemeklere düştü!' : 'Iska!'),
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
      AltinGunuTargetKind.motherInLaw => 175,
      AltinGunuTargetKind.dancingTeyze => 160,
      AltinGunuTargetKind.host => 135,
      AltinGunuTargetKind.youngWoman => 130,
      AltinGunuTargetKind.teyze => 115,
    };
    final distBonus = hit.position.dy < 250
        ? 45
        : (hit.position.dy < 370 ? 25 : 0);
    final gained = ((base + distBonus) * currentComboMultiplier).round();
    _score += gained;

    hit.status = AltinGunuTargetStatus.served;
    hit.stateTimer = 0.95;
    audioPlayer?.playHit();
    _speakForTarget(hit, AltinGunuVoiceMood.thanks);
    _spawnBurst(
      hit.position,
      hit.kind == AltinGunuTargetKind.motherInLaw ? 20 : 16,
      golden: true,
    );
    _addBanner(
      Offset(hit.position.dx, hit.position.dy - 24),
      _combo >= 3 ? '${_combo}x SERİ! +$gained' : '+$gained',
      hit.kind == AltinGunuTargetKind.motherInLaw
          ? const Color(0xFFFDE047)
          : (hit.isMoving ? const Color(0xFF7DD3FC) : const Color(0xFF86EFAC)),
      1.05,
    );
    if (enableHaptics) {
      HapticFeedback.mediumImpact();
    }
  }

  /// İki salon engeli asla aynı anda başlamaz!
  bool get _canStartNewObstacle =>
      activeObstacleCount == 0 &&
      (_elapsedTime - _lastObstacleEventElapsed) >=
          AltinGunuViewModel.minObstacleGapSeconds;

  void _updateMotherSlipper(double dt) {
    if (!level.hasMotherSlipper) return;
    if (_activeSlipper != null) {
      final sl = _activeSlipper!;
      sl.wobblePhase += dt;
      if (sl.phase == SlipperObstaclePhase.warning) {
        sl.warningRemaining -= dt;
        if (sl.warningRemaining <= 0) {
          sl.warningRemaining = 0;
          sl.phase = SlipperObstaclePhase.dazed;
          audioPlayer?.playSlipperBonk();
          _showTopNotice(
            'Ayakkabıyla eve girdiğin için anne terliğini yedin!',
            const Color(0xFFF472B6),
            duration: 2.8,
          );
          if (enableHaptics) {
            HapticFeedback.mediumImpact();
          }
        }
      } else {
        sl.dazeRemaining -= dt;
        if (sl.dazeRemaining <= 0) {
          _activeSlipper = null;
          _lastObstacleEventElapsed = _elapsedTime;
          _slipperCooldown =
              level.slipperIntervalSeconds * (0.85 + _rng.nextDouble() * 0.32);
        }
      }
      return;
    }

    _slipperCooldown -= dt;
    if (_slipperCooldown <= 0 && _canStartNewObstacle) {
      _activeSlipper = MotherSlipperEvent(fromLeft: _rng.nextBool());
      _slipperSpawnsCount++;
      _lastObstacleEventElapsed = _elapsedTime;
      _showTopNotice(
        'Dikkat! Anne terliği geliyor!',
        const Color(0xFFFBCFE8),
        duration: 1.0,
      );
    }
  }

  void _updateTulleCurtain(double dt) {
    if (!level.hasTulleCurtain) return;
    if (_activeTulle != null) {
      final t = _activeTulle!;
      t.flutterPhase += dt;
      if (t.phase == TulleObstaclePhase.warning) {
        t.warningRemaining -= dt;
        if (t.warningRemaining <= 0) {
          t.warningRemaining = 0;
          t.phase = TulleObstaclePhase.covered;
          _isCharging = false;
          _isThrowCancelled = false;
          _chargeValue = 0.0;
          audioPlayer?.playTulleWhoosh();
          _showTopNotice(
            'Rüzgâr çıktı, tül yüzüne geldi!',
            const Color(0xFFDDD6FE),
            duration: 2.8,
          );
          if (enableHaptics) {
            HapticFeedback.lightImpact();
          }
        }
      } else {
        t.coverRemaining -= dt;
        if (t.coverRemaining <= 0) {
          _activeTulle = null;
          _tulleSwipeStartY = null;
          _tulleSwipeBySecondary = false;
          _lastObstacleEventElapsed = _elapsedTime;
          _tulleCooldown =
              level.tulleIntervalSeconds * (0.85 + _rng.nextDouble() * 0.32);
        }
      }
      return;
    }

    _tulleCooldown -= dt;
    if (_tulleCooldown <= 0 && _canStartNewObstacle) {
      _activeTulle = TulleCurtainEvent();
      _tulleSpawnsCount++;
      _lastObstacleEventElapsed = _elapsedTime;
      _showTopNotice(
        'Dikkat! Pencereden rüzgâr esiyor...',
        const Color(0xFFE9D5FF),
        duration: 1.1,
      );
    }
  }

  void _updateTeapotSteam(double dt) {
    if (!level.hasTeapotSteam) return;
    if (_activeSteam != null) {
      final st = _activeSteam!;
      st.driftPhase += dt;
      if (st.phase == TeapotSteamPhase.warning) {
        st.warningRemaining -= dt;
        if (st.warningRemaining <= 0) {
          st.warningRemaining = 0;
          st.phase = TeapotSteamPhase.active;
          audioPlayer?.playSteamHiss();
          _showTopNotice(
            'Buhar odayı kapladı!',
            const Color(0xFFFDBA74),
            duration: 2.6,
          );
        }
      } else {
        st.activeRemaining -= dt;
        if (st.activeRemaining <= 0) {
          _activeSteam = null;
          _lastObstacleEventElapsed = _elapsedTime;
          _steamCooldown =
              level.steamIntervalSeconds * (0.85 + _rng.nextDouble() * 0.32);
        }
      }
      return;
    }

    _steamCooldown -= dt;
    if (_steamCooldown <= 0 && _canStartNewObstacle) {
      _activeSteam = TeapotSteamEvent();
      _steamSpawnsCount++;
      _lastObstacleEventElapsed = _elapsedTime;
      _showTopNotice(
        'Dikkat! Çaydanlık taşıyor...',
        const Color(0xFFFED7AA),
        duration: 1.1,
      );
    }
  }

  void _updateTeaBride(double dt) {
    if (!level.hasTeaBride) return;
    if (_activeTeaBride != null) {
      final b = _activeTeaBride!;
      b.walkPhase += dt * 7.8;
      if (b.phase == TeaBridePhase.warning) {
        b.warningRemaining -= dt;
        if (b.warningRemaining <= 0) {
          b.warningRemaining = 0;
          b.phase = TeaBridePhase.crossing;
          _showTopNotice(
            'Tepsiyle çay dağıtılıyor! Sakın simit çarpma!',
            const Color(0xFFFCA5A5),
            duration: 2.2,
          );
        }
      } else {
        final dir = b.fromLeft ? 1.0 : -1.0;
        b.position = Offset(b.position.dx + dir * b.speed * dt, b.laneY);
        if (b.isFinished) {
          _activeTeaBride = null;
          _lastObstacleEventElapsed = _elapsedTime;
          _teaBrideCooldown =
              level.teaBrideIntervalSeconds * (0.85 + _rng.nextDouble() * 0.32);
        }
      }
      return;
    }

    _teaBrideCooldown -= dt;
    if (_teaBrideCooldown <= 0 && _canStartNewObstacle) {
      _activeTeaBride = TeaServingBrideEvent(fromLeft: _rng.nextBool());
      _teaBrideSpawnsCount++;
      _lastObstacleEventElapsed = _elapsedTime;
      _showTopNotice(
        'Dikkat! Gelin tepsiyle çay dağıtıyor...',
        const Color(0xFFFCA5A5),
        duration: 1.2,
      );
    }
  }

  void _updateQuarterGold(double dt) {
    if (!level.hasQuarterGoldBonus || _plannedQuarterGolds <= 0) return;

    if (_activeQuarterGold != null) {
      final g = _activeQuarterGold!;
      g.shimmerPhase += dt * 5.0;
      if (g.caught) {
        g.caughtAnimTimer -= dt;
        if (g.caughtAnimTimer <= 0) {
          _activeQuarterGold = null;
        }
        return;
      }
      final dir = g.fromLeft ? 1.0 : -1.0;
      g.position = Offset(
        g.position.dx + dir * g.speed * dt,
        AltinGunuLayout.quarterGoldY + sin(g.shimmerPhase * 0.9) * 8.0,
      );
      if (g.isOffScreen) {
        _activeQuarterGold = null;
      }
      return;
    }

    if (_quarterGoldsSpawnedCount >= _plannedQuarterGolds) return;
    _quarterGoldCooldown -= dt;
    // Bonus çeyrek altın engellerle ÇAKIŞMAZ!
    if (_quarterGoldCooldown <= 0 && activeObstacleCount == 0) {
      _activeQuarterGold = QuarterGoldBonusEvent(fromLeft: _rng.nextBool());
      _quarterGoldsSpawnedCount++;
      _quarterGoldCooldown = 14.0 + _rng.nextDouble() * 8.0;
      _showTopNotice(
        'Babannenin çeyrek altınını havada kap!',
        const Color(0xFFFACC15),
        duration: 2.8,
      );
    }
  }

  void _updateSnatcherKids(double dt) {
    if (_kids.isEmpty) return;
    for (final kid in _kids) {
      kid.runPhase += dt * (kid.isEscaping ? 14.0 : 8.2);
      if (kid.speechTimer > 0) {
        kid.speechTimer = max(0.0, kid.speechTimer - dt);
      }
      if (kid.isEscaping) {
        kid.snatchEscapeTimer = max(0.0, kid.snatchEscapeTimer - dt);
        var nx = kid.position.dx + kid.dirX * (kid.speed * 1.9) * dt;
        if (nx < AltinGunuLayout.kidsMinX - 18.0) {
          nx = AltinGunuLayout.kidsMinX - 18.0;
          kid.dirX = 1.0;
        } else if (nx > AltinGunuLayout.kidsMaxX + 18.0) {
          nx = AltinGunuLayout.kidsMaxX + 18.0;
          kid.dirX = -1.0;
        }
        final hop = sin(kid.runPhase).abs() * 6.0;
        kid.position = Offset(nx, kid.laneY - hop);
      } else {
        var nx = kid.position.dx + kid.dirX * kid.speed * dt;
        if (nx < AltinGunuLayout.kidsMinX) {
          nx = AltinGunuLayout.kidsMinX;
          kid.dirX = 1.0;
        } else if (nx > AltinGunuLayout.kidsMaxX) {
          nx = AltinGunuLayout.kidsMaxX;
          kid.dirX = -1.0;
        }
        final hop = sin(kid.runPhase).abs() * 3.5;
        kid.position = Offset(nx, kid.laneY - hop);
      }
    }
  }

  void _spawnNextTarget() {
    bool hasKindAtSlot(AltinGunuTargetKind kind, int slot) {
      return _targets.any(
        (t) =>
            t.kind == kind &&
            t.seatSlot == slot &&
            t.status != AltinGunuTargetStatus.left,
      );
    }

    final jitter = 0.92 + _rng.nextDouble() * 0.16;
    final pat = level.patienceSeconds * jitter;
    final candidates = <AltinGunuTargetInstance Function()>[];

    // 1) Ev sahibi (Seviye 1+)
    if (!hasKindAtSlot(AltinGunuTargetKind.host, 0)) {
      candidates.add(
        () => AltinGunuTargetInstance(
          id: _nextTargetId++,
          kind: AltinGunuTargetKind.host,
          profile: AltinGunuCharacterProfile.host,
          seatSlot: 0,
          position: AltinGunuLayout.hostPos,
          patienceMax: pat * 1.08,
          patienceLeft: pat * 1.08,
          hitRadius: 31.0,
        ),
      );
    }

    // 2) Masa ve koltuklarda oturan teyzeler (Seviye 1: 2 -> en fazla 6)
    final teyzeCount = min(
      level.teyzeSeatCount,
      AltinGunuLayout.teyzeSeats.length,
    );
    for (var s = 0; s < teyzeCount; s++) {
      if (!hasKindAtSlot(AltinGunuTargetKind.teyze, s)) {
        final prof = AltinGunuCharacterProfile
            .teyzeler[s % AltinGunuCharacterProfile.teyzeler.length];
        candidates.add(
          () => AltinGunuTargetInstance(
            id: _nextTargetId++,
            kind: AltinGunuTargetKind.teyze,
            profile: prof,
            seatSlot: s,
            position: AltinGunuLayout.teyzeSeats[s],
            patienceMax: pat,
            patienceLeft: pat,
            hitRadius: 30.0,
          ),
        );
      }
    }

    // 3) Telefonla fotoğraf çeken genç kadın (Seviye 3+)
    if (level.hasYoungWoman &&
        !hasKindAtSlot(AltinGunuTargetKind.youngWoman, 0)) {
      candidates.add(
        () => AltinGunuTargetInstance(
          id: _nextTargetId++,
          kind: AltinGunuTargetKind.youngWoman,
          profile: AltinGunuCharacterProfile.youngWoman,
          seatSlot: 0,
          position: AltinGunuLayout.youngWomanPos,
          patienceMax: pat * 1.05,
          patienceLeft: pat * 1.05,
          hitRadius: 31.0,
        ),
      );
    }

    // 4) Kayınvalide — yaşlı, bastonlu, köşede (Seviye 5+)
    if (level.hasMotherInLaw &&
        !hasKindAtSlot(AltinGunuTargetKind.motherInLaw, 0)) {
      candidates.add(
        () => AltinGunuTargetInstance(
          id: _nextTargetId++,
          kind: AltinGunuTargetKind.motherInLaw,
          profile: AltinGunuCharacterProfile.motherInLaw,
          seatSlot: 0,
          position: AltinGunuLayout.motherInLawPos,
          patienceMax: pat * 1.12,
          patienceLeft: pat * 1.12,
          hitRadius: 32.0,
        ),
      );
    }

    // 5) Ortada göbek atan hareketli teyzeler (Sv 4: 2, Sv 7: 3, Sv 8+: 4)
    final dancerCount = min(
      level.dancingTeyzeCount,
      AltinGunuLayout.danceLaneYs.length,
    );
    for (var d = 0; d < dancerCount; d++) {
      if (!hasKindAtSlot(AltinGunuTargetKind.dancingTeyze, d)) {
        final prof =
            AltinGunuCharacterProfile.dancingTeyzeler[d %
                AltinGunuCharacterProfile.dancingTeyzeler.length];
        final startX =
            AltinGunuLayout.danceMinX +
            (d + 0.5) *
                ((AltinGunuLayout.danceMaxX - AltinGunuLayout.danceMinX) /
                    max(1, dancerCount));
        candidates.add(
          () => AltinGunuTargetInstance(
            id: _nextTargetId++,
            kind: AltinGunuTargetKind.dancingTeyze,
            profile: prof,
            seatSlot: d,
            position: Offset(startX, AltinGunuLayout.danceLaneYs[d]),
            moveDirX: d.isEven ? 1.0 : -1.0,
            moveSpeed: level.danceSpeed * (0.90 + (d % 3) * 0.08),
            dancePhase: _rng.nextDouble() * pi * 2,
            patienceMax: pat * 1.20,
            patienceLeft: pat * 1.20,
            hitRadius: 32.0,
          ),
        );
      }
    }

    if (candidates.isEmpty) return;
    final chosen = candidates[_rng.nextInt(candidates.length)];
    _targets.add(chosen());
  }

  AltinGunuTargetInstance? _findNearestWaitingTarget(Offset point) {
    AltinGunuTargetInstance? best;
    var bestDist = double.infinity;
    for (final t in _targets) {
      if (t.status != AltinGunuTargetStatus.waiting) continue;
      final d = (point - t.position).distance;
      if (d < bestDist) {
        bestDist = d;
        best = t;
      }
    }
    return best;
  }

  /// Hedefin rolüne uygun rastgele (art arda tekrar etmeyen) replik seçer,
  /// konuşma balonu ve seslendirmeyi aynı anda başlatır.
  String? _speakForTarget(
    AltinGunuTargetInstance target,
    AltinGunuVoiceMood mood,
  ) {
    final targetKey = '${target.kind.name}_${target.seatSlot}';
    final lastSpoken = _lastSpokenByTargetKey[targetKey];
    if (lastSpoken != null &&
        (_elapsedTime - lastSpoken) <
            AltinGunuViewModel.perTargetSpeechCooldownSeconds) {
      return null;
    }

    final role = AltinGunuVoiceLines.roleForTarget(target.kind);
    final line = _pickNextLine(role, mood);
    if (line == null) return null;

    _lastSpokenByTargetKey[targetKey] = _elapsedTime;
    target.speech = line.text;
    target.speechTimer = 1.65;
    audioPlayer?.playVoiceLine(line);
    return line.text;
  }

  AltinGunuVoiceLine? _pickNextLine(
    AltinGunuVoiceRole role,
    AltinGunuVoiceMood mood,
  ) {
    final pool = AltinGunuVoiceLines.forRoleAndMood(role, mood);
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
      if (t.status == AltinGunuTargetStatus.waiting && t.patienceLeft < 3.5) {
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
    progressRepository?.saveAltinGunuLevelResult(
      levelNumber: level.levelNumber,
      stars: _earnedStars,
      score: _score,
    );
    _flushQuestAndServed(completedShift: true);
    notifyListeners();
  }

  void _showTopNotice(String text, Color accentColor, {double duration = 2.4}) {
    _topNotice = AltinGunuTopNotice(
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
                    ? const Color(0xFFFDE047)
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
    _tableMissCount = 0;
    _slipperSpawnsCount = 0;
    _tulleSpawnsCount = 0;
    _tulleSwipedDismissCount = 0;
    _steamSpawnsCount = 0;
    _teaBrideSpawnsCount = 0;
    _teaBrideHitCount = 0;
    _quarterGoldCaughtCount = 0;
    _kidsSnatchCount = 0;
    _throwsCount = 0;
    _earnedStars = 0;
    _rewardedReviveUsed = false;
    _reportedServedToQuest = 0;
    _reportedServedToTotal = 0;

    _shiftTimeRemaining = level.shiftDurationSeconds;
    _elapsedTime = 0.0;
    _spawnCooldown = 1.4;
    _slipperCooldown = 6.5 + _rng.nextDouble() * 4.0;
    _tulleCooldown = 8.0 + _rng.nextDouble() * 4.5;
    _steamCooldown = 9.0 + _rng.nextDouble() * 4.5;
    _teaBrideCooldown = 10.0 + _rng.nextDouble() * 4.5;
    _plannedQuarterGolds = !level.hasQuarterGoldBonus
        ? 0
        : (level.maxQuarterGoldSpawns <= 1 ? 1 : (1 + _rng.nextInt(2)));
    _quarterGoldsSpawnedCount = 0;
    _quarterGoldCooldown = 8.5 + _rng.nextDouble() * 6.5;
    _lastObstacleEventElapsed = -10.0;

    _isCharging = false;
    _isThrowCancelled = false;
    _chargeValue = 0.0;
    _chargeDir = 1;
    _aimAngle = -pi / 2;
    _tulleSwipeStartY = null;
    _tulleSwipeBySecondary = false;
    _playerThrowPoseTimer = 0.0;
    _playerHappyTimer = 0.0;
    _playerSadTimer = 0.0;
    _tray.reset();

    _targets.clear();
    _kids.clear();
    _simits.clear();
    _particles.clear();
    _banners.clear();
    _lastSpokenByTargetKey.clear();
    _lastLineIndexByBucket.clear();
    _activeSlipper = null;
    _activeTulle = null;
    _activeSteam = null;
    _activeTeaBride = null;
    _activeQuarterGold = null;
    _topNotice = null;
    _activeTip = null;

    // Seviye 9 (2 kişi) ve Seviye 10 (3 kişi) göbek atan teyzelerle oynayan çocuklar!
    final kidCount = min(
      level.snatcherKidsCount,
      AltinGunuLayout.kidsLaneYs.length,
    );
    for (var k = 0; k < kidCount; k++) {
      final startX =
          AltinGunuLayout.kidsMinX +
          (k + 0.5) *
              ((AltinGunuLayout.kidsMaxX - AltinGunuLayout.kidsMinX) /
                  max(1, kidCount));
      final laneY = AltinGunuLayout.kidsLaneYs[k];
      _kids.add(
        AltinGunuKidAgent(
          index: k,
          profile: AltinGunuCharacterProfile
              .kids[k % AltinGunuCharacterProfile.kids.length],
          laneY: laneY,
          position: Offset(startX, laneY),
          dirX: k.isEven ? 1.0 : -1.0,
          speed: level.kidsSpeed * (0.92 + (k % 2) * 0.12),
        ),
      );
    }

    // Başlangıç hedeflerini yerleştir
    var safety = 0;
    while (activeWaitingCount < level.initialTargets && safety < 6) {
      _spawnNextTarget();
      safety++;
    }
    _phase = startPlaying ? GamePhase.playing : GamePhase.ready;
  }
}
