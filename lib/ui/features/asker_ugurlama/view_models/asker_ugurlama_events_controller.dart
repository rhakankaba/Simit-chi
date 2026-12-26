part of 'asker_ugurlama_view_model.dart';

/// Asker Uğurlaması simit isabet çözümlemesi, peronlar arası geçen otobüs,
/// 4 otogar engeli (meşale dumanı, ay-yıldızlı tül, asker konvoyu, kına tepsili yenge)
/// ve bonus enişteden harçlık (+1 can) akışı.
extension AskerUgurlamaEventsController on AskerUgurlamaViewModel {
  /// Sabit park halindeki yolcu otobüsü (hareket etmez; yalnızca dörtlü sinyali yanıp söner).
  void _updatePassingBus(double dt) {
    _bus.x = AskerUgurlamaLayout.parkedBusX;
    _bus.speed = 0.0;
    _bus.hazardPhase += dt * 3.8;
  }

  void _updateTargetMovement(AskerTargetInstance t, double dt) {
    // 1) Asker adayı Sv 5+'da arkadaşlarının omuzlarında sağa sola gezdirilip havaya atılır!
    if (t.kind == AskerTargetKind.soldier && t.isTossedInAir) {
      t.movePhase += dt * 4.2;
      var nx = t.position.dx + t.moveDirX * t.moveSpeed * dt;
      if (nx < AskerUgurlamaLayout.soldierTossMinX) {
        nx = AskerUgurlamaLayout.soldierTossMinX;
        t.moveDirX = 1.0;
      } else if (nx > AskerUgurlamaLayout.soldierTossMaxX) {
        nx = AskerUgurlamaLayout.soldierTossMaxX;
        t.moveDirX = -1.0;
      }
      final tossBounceY = sin(t.movePhase).abs() * 18.0;
      t.position = Offset(
        nx,
        AskerUgurlamaLayout.soldierBasePos.dy - tossBounceY,
      );
      return;
    }

    // 2) Arkadaşlar (Sv 1+: hareketli; Sv 4+: halay ritminde sağa-sola!)
    if (t.kind == AskerTargetKind.friend) {
      t.movePhase += dt * (t.isHalayDancing ? 4.4 : 3.0);
      var nx = t.position.dx + t.moveDirX * t.moveSpeed * dt;
      if (nx < AskerUgurlamaLayout.friendsMinX) {
        nx = AskerUgurlamaLayout.friendsMinX;
        t.moveDirX = 1.0;
      } else if (nx > AskerUgurlamaLayout.friendsMaxX) {
        nx = AskerUgurlamaLayout.friendsMaxX;
        t.moveDirX = -1.0;
      }
      final swayY = sin(t.movePhase * 1.5) * (t.isHalayDancing ? 6.5 : 4.0);
      t.position = Offset(nx, t.basePosition.dy + swayY);
      return;
    }

    // 3) Otobüs bagajına bavul taşıyan hareketli Muavin (Sv 3+)
    if (t.kind == AskerTargetKind.muavin) {
      t.movePhase += dt * 5.0;
      var nx = t.position.dx + t.moveDirX * t.moveSpeed * dt;
      if (nx < AskerUgurlamaLayout.muavinMinX) {
        nx = AskerUgurlamaLayout.muavinMinX;
        t.moveDirX = 1.0;
      } else if (nx > AskerUgurlamaLayout.muavinMaxX) {
        nx = AskerUgurlamaLayout.muavinMaxX;
        t.moveDirX = -1.0;
      }
      final walkY = sin(t.movePhase).abs() * 3.0;
      t.position = Offset(nx, AskerUgurlamaLayout.muavinY - walkY);
    }
  }

  /// Havadaki simitin kına tepsisi taşıyan yengeye çarpması kontrolü (-1 Can, sesi KESİLMEZ!).
  bool _checkMidFlightInterception(AskerFlyingSimit simit) {
    final yenge = _activeYenge;
    if (yenge != null &&
        yenge.phase == HennaYengePhase.crossing &&
        !yenge.wasHit &&
        simit.progress >= 0.28 &&
        simit.progress <= 0.94 &&
        (simit.groundPosition - yenge.position).distance <= yenge.hitRadius) {
      _handleYengeHit(yenge);
      simit.intercepted = true;
      return true;
    }
    return false;
  }

  void _handleYengeHit(HennaTrayYengeEvent yenge) {
    yenge.wasHit = true;
    _yengeHitCount++;
    // KRİTİK: playYengeHit() ayrı SFX kanalında çalar; yengenin "Su gibi git gel yengem." sesini KESMEZ!
    audioPlayer?.playYengeHit();
    _spawnBurst(yenge.position, 14, golden: false);
    _showTopNotice(
      'Kına tepsisi devrildi! -1 ♥',
      const Color(0xFFF87171),
      duration: 2.3,
    );
    _loseLife(
      Offset(yenge.position.dx, yenge.position.dy - 26),
      'Kına tepsisi devrildi! -1 ♥',
    );
  }

  void _resolveSimitLand(AskerFlyingSimit simit) {
    final land = simit.landingPoint;

    // 1) İniş anında kına tepsili yenge çarpma kontrolü (-1 Can, ses bölünmez!)
    final yenge = _activeYenge;
    if (yenge != null &&
        yenge.phase == HennaYengePhase.crossing &&
        !yenge.wasHit &&
        (land - yenge.position).distance <= yenge.hitRadius + 4.0) {
      _handleYengeHit(yenge);
      return;
    }

    // 2) Bonus ENİŞTEDEN HARÇLIK isabeti: +1 CAN (maks 5, skor/hedef sayacına SAYILMAZ!)
    final harclik = _activeHarclik;
    if (harclik != null &&
        !harclik.caught &&
        (land - harclik.position).distance <= harclik.hitRadius + 6.0) {
      harclik.caught = true;
      harclik.caughtAnimTimer = 0.85;
      _harclikCaughtCount++;
      _playerHappyTimer = 0.9;
      _playerSadTimer = 0.0;
      audioPlayer?.playHarclikCatch();
      _spawnBurst(harclik.position, 20, golden: true);
      if (_lives < SharedThrowMechanics.maxLivesWithBonus) {
        _lives++;
        _addBanner(
          Offset(harclik.position.dx, harclik.position.dy - 22),
          'Harçlığı kaptın! +1 ♥',
          const Color(0xFF4ADE80),
          1.12,
        );
      } else {
        _addBanner(
          Offset(harclik.position.dx, harclik.position.dy - 22),
          'Harçlığı kaptın!',
          const Color(0xFF4ADE80),
          1.08,
        );
      }
      _showTopNotice(
        'Harçlığı kaptın!',
        const Color(0xFF10B981),
        duration: 2.0,
      );
      if (enableHaptics) {
        HapticFeedback.mediumImpact();
      }
      return;
    }

    // 3) Asker Uğurlaması hedeflerine isabet
    final hit = findHitTarget(land, radiusOffset: 6.0);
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
        speech = _speakForTarget(nearest, AskerVoiceMood.miss);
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
      AskerTargetKind.soldier => hit.isTossedInAir ? 180 : 155,
      AskerTargetKind.muavin => 165,
      AskerTargetKind.friend => hit.isHalayDancing ? 155 : 140,
      AskerTargetKind.davulcu => 150,
      AskerTargetKind.zurnaci => 150,
      AskerTargetKind.mother => 135,
      AskerTargetKind.father => 135,
      AskerTargetKind.relativeFemale => 120,
      AskerTargetKind.relativeMale => 120,
    };
    final distBonus = hit.position.dy < 275
        ? 45
        : (hit.position.dy < 370 ? 25 : 0);
    final gained = ((base + distBonus) * currentComboMultiplier).round();
    _score += gained;

    hit.status = AskerTargetStatus.served;
    hit.stateTimer = 0.90;
    audioPlayer?.playHit();
    _speakForTarget(hit, AskerVoiceMood.thanks);
    _spawnBurst(
      hit.position,
      hit.kind == AskerTargetKind.soldier ? 20 : 16,
      golden: true,
    );
    _addBanner(
      Offset(hit.position.dx, hit.position.dy - 24),
      _combo >= 3 ? '${_combo}x SERİ! +$gained' : '+$gained',
      hit.kind == AskerTargetKind.soldier
          ? const Color(0xFFFDE047)
          : (hit.isMoving ? const Color(0xFF7DD3FC) : const Color(0xFF86EFAC)),
      1.05,
    );
    if (enableHaptics) {
      HapticFeedback.mediumImpact();
    }
  }

  /// İki engel asla aynı anda başlamaz ve engeller bonus harçlıkla ÇAKIŞMAZ!
  bool get _canStartNewObstacle =>
      activeObstacleCount == 0 &&
      _activeHarclik == null &&
      (_elapsedTime - _lastObstacleEventElapsed) >=
          AskerUgurlamaViewModel.minObstacleGapSeconds;

  void _updateActiveObstacles(double dt) {
    // 1) Meşale dumanı
    if (level.hasFlareSmoke) {
      if (_activeFlare != null) {
        final fl = _activeFlare!;
        fl.driftPhase += dt;
        if (fl.phase == FlareSmokePhase.warning) {
          fl.warningRemaining -= dt;
          if (fl.warningRemaining <= 0) {
            fl.warningRemaining = 0;
            fl.phase = FlareSmokePhase.active;
            audioPlayer?.playFlareWhoosh();
            _showTopNotice(
              'Arkadaşlar meşale yaktı!',
              const Color(0xFFFB923C),
              duration: 2.6,
            );
          }
        } else {
          fl.activeRemaining -= dt;
          if (fl.activeRemaining <= 0) {
            _activeFlare = null;
            _lastObstacleEventElapsed = _elapsedTime;
            _flareCooldown =
                level.flareIntervalSeconds * (0.85 + _rng.nextDouble() * 0.32);
          }
        }
      } else {
        _flareCooldown -= dt;
      }
    }

    // 2) Ay-yıldızlı tül (aşağı kaydırarak kaldır!)
    if (level.hasCrescentTulle) {
      if (_activeTulle != null) {
        final t = _activeTulle!;
        t.flutterPhase += dt;
        if (t.phase == CrescentTullePhase.warning) {
          t.warningRemaining -= dt;
          if (t.warningRemaining <= 0) {
            t.warningRemaining = 0;
            t.phase = CrescentTullePhase.covered;
            _isCharging = false;
            _isThrowCancelled = false;
            _chargeValue = 0.0;
            audioPlayer?.playTulleWhoosh();
            _showTopNotice(
              'Askerin ay yıldızlı tülü yüzüne çarptı!',
              const Color(0xFFFCA5A5),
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
      } else {
        _tulleCooldown -= dt;
      }
    }

    // 3) Asker konvoyu ortalığı salladı
    if (level.hasConvoyShake) {
      if (_activeConvoy != null) {
        final cv = _activeConvoy!;
        cv.wobblePhase += dt;
        final dir = cv.fromLeft ? 1.0 : -1.0;
        cv.convoyX += dir * 165.0 * dt;
        if (cv.phase == ConvoyShakePhase.warning) {
          cv.warningRemaining -= dt;
          if (cv.warningRemaining <= 0) {
            cv.warningRemaining = 0;
            cv.phase = ConvoyShakePhase.shaking;
            audioPlayer?.playConvoyHorn();
            _showTopNotice(
              'Asker konvoyu ortalığı salladı!',
              const Color(0xFFFACC15),
              duration: 2.6,
            );
            if (enableHaptics) {
              HapticFeedback.mediumImpact();
            }
          }
        } else {
          cv.shakeRemaining -= dt;
          if (cv.shakeRemaining <= 0) {
            _activeConvoy = null;
            _lastObstacleEventElapsed = _elapsedTime;
            _convoyCooldown =
                level.convoyIntervalSeconds * (0.85 + _rng.nextDouble() * 0.32);
          }
        }
      } else {
        _convoyCooldown -= dt;
      }
    }

    // 4) Kına tepsisi taşıyan yenge (-1 Can, "Su gibi git gel yengem." ASLA kesilmez!)
    if (level.hasHennaYenge) {
      if (_activeYenge != null) {
        final y = _activeYenge!;
        y.walkPhase += dt * 7.2;
        if (y.speechTimer > 0) {
          y.speechTimer = max(0.0, y.speechTimer - dt);
        }
        if (y.phase == HennaYengePhase.warning) {
          y.warningRemaining -= dt;
          if (y.warningRemaining <= 0) {
            y.warningRemaining = 0;
            y.phase = HennaYengePhase.crossing;
            y.speech = AskerUgurlamaVoiceLines.yengeObstacleLine.text;
            y.speechTimer = 4.6;
            audioPlayer?.playYengeVoiceLine(
              AskerUgurlamaVoiceLines.yengeObstacleLine,
            );
            _showTopNotice(
              'Kına tepsisiyle yenge geçiyor!',
              const Color(0xFFF472B6),
              duration: 2.3,
            );
          }
        } else {
          final dir = y.fromLeft ? 1.0 : -1.0;
          y.position = Offset(y.position.dx + dir * y.speed * dt, y.laneY);
          if (y.isFinished) {
            _activeYenge = null;
            _lastObstacleEventElapsed = _elapsedTime;
            _yengeCooldown =
                level.yengeIntervalSeconds * (0.85 + _rng.nextDouble() * 0.32);
          }
        }
      } else {
        _yengeCooldown -= dt;
      }
    }
  }

  /// Süresi dolan uygun engellerden RASTGELE birini başlatır (hiçbir engel aç kalmaz!).
  void _maybeTriggerNextObstacle() {
    if (!_canStartNewObstacle) return;
    final eligible = <void Function()>[];

    if (level.hasFlareSmoke && _flareCooldown <= 0) {
      eligible.add(() {
        _activeFlare = FlareSmokeEvent();
        _flareSpawnsCount++;
        _lastObstacleEventElapsed = _elapsedTime;
        _showTopNotice(
          'Dikkat! Meşaleler yakılıyor...',
          const Color(0xFFFDBA74),
          duration: 1.0,
        );
      });
    }
    if (level.hasCrescentTulle && _tulleCooldown <= 0) {
      eligible.add(() {
        _activeTulle = CrescentTulleEvent();
        _tulleSpawnsCount++;
        _lastObstacleEventElapsed = _elapsedTime;
        _showTopNotice(
          'Dikkat! Rüzgâr ay-yıldızlı tülü uçuruyor...',
          const Color(0xFFFECACA),
          duration: 1.0,
        );
      });
    }
    if (level.hasConvoyShake && _convoyCooldown <= 0) {
      eligible.add(() {
        _activeConvoy = ConvoyShakeEvent(fromLeft: _rng.nextBool());
        _convoySpawnsCount++;
        _lastObstacleEventElapsed = _elapsedTime;
        _showTopNotice(
          'Dikkat! Asker konvoyu geliyor...',
          const Color(0xFF93C5FD),
          duration: 1.0,
        );
      });
    }
    if (level.hasHennaYenge && _yengeCooldown <= 0) {
      eligible.add(() {
        _activeYenge = HennaTrayYengeEvent(fromLeft: _rng.nextBool());
        _yengeSpawnsCount++;
        _lastObstacleEventElapsed = _elapsedTime;
        _showTopNotice(
          'Kına tepsisiyle yenge geçiyor!',
          const Color(0xFFFBCFE8),
          duration: 1.1,
        );
      });
    }

    if (eligible.isEmpty) return;
    eligible[_rng.nextInt(eligible.length)]();
  }

  /// Bonus "Enişteden harçlığı kap!" (+1 Can, Sv 5+, engellerle çakışmaz!).
  void _updateHarclikBonus(double dt) {
    if (!level.hasHarclikBonus || _plannedHarclikSpawns <= 0) return;

    if (_activeHarclik != null) {
      final h = _activeHarclik!;
      h.flutterPhase += dt * 5.2;
      if (h.caught) {
        h.caughtAnimTimer -= dt;
        if (h.caughtAnimTimer <= 0) {
          _activeHarclik = null;
        }
        return;
      }
      final dir = h.fromLeft ? 1.0 : -1.0;
      h.position = Offset(
        h.position.dx + dir * h.speed * dt,
        AskerUgurlamaLayout.harclikY + sin(h.flutterPhase) * 9.0,
      );
      if (h.isOffScreen) {
        _activeHarclik = null;
      }
      return;
    }

    if (_harclikSpawnedCount >= _plannedHarclikSpawns) return;
    _harclikCooldown -= dt;
    if (_harclikCooldown <= 0 && activeObstacleCount == 0) {
      _activeHarclik = UncleHarclikBonusEvent(fromLeft: _rng.nextBool());
      _harclikSpawnedCount++;
      _harclikCooldown = 14.0 + _rng.nextDouble() * 8.0;
      _showTopNotice(
        'Enişteden harçlığı kap!',
        const Color(0xFF10B981),
        duration: 2.6,
      );
    }
  }

  bool _hasKindAtSlot(AskerTargetKind kind, int slot) {
    return _targets.any(
      (t) =>
          t.kind == kind &&
          t.slotIndex == slot &&
          t.status != AskerTargetStatus.left,
    );
  }

  AskerTargetInstance _createSoldier(double pat) {
    return AskerTargetInstance(
      id: _nextTargetId++,
      kind: AskerTargetKind.soldier,
      profile: AskerCharacterProfile.soldier,
      slotIndex: 0,
      position: AskerUgurlamaLayout.soldierBasePos,
      moveDirX: _rng.nextBool() ? 1.0 : -1.0,
      moveSpeed: level.soldierTossedInAir ? level.soldierTossSpeed : 0.0,
      isTossedInAir: level.soldierTossedInAir,
      patienceMax: pat * 1.15,
      patienceLeft: pat * 1.15,
      hitRadius: 33.0,
    );
  }

  AskerTargetInstance _createFriend(int slot, double pat) {
    final prof = AskerCharacterProfile
        .friends[slot % AskerCharacterProfile.friends.length];
    final laneY = AskerUgurlamaLayout
        .friendsLaneYs[slot % AskerUgurlamaLayout.friendsLaneYs.length];
    final startX =
        AskerUgurlamaLayout.friendsMinX +
        (slot + 0.5) *
            ((AskerUgurlamaLayout.friendsMaxX -
                    AskerUgurlamaLayout.friendsMinX) /
                max(1, level.friendsCount));
    return AskerTargetInstance(
      id: _nextTargetId++,
      kind: AskerTargetKind.friend,
      profile: prof,
      slotIndex: slot,
      position: Offset(startX, laneY),
      moveDirX: slot.isEven ? 1.0 : -1.0,
      moveSpeed: level.friendsSpeed * (0.90 + (slot % 3) * 0.08),
      movePhase: _rng.nextDouble() * pi * 2,
      isHalayDancing: level.friendsHalayMode,
      patienceMax: pat * 1.18,
      patienceLeft: pat * 1.18,
      hitRadius: 32.0,
    );
  }

  void _spawnNextTarget() {
    final jitter = 0.92 + _rng.nextDouble() * 0.16;
    final pat = level.patienceSeconds * jitter;
    final candidates = <AskerTargetInstance Function()>[];

    // 1) Kırmızı tüllü Asker Adayı (Sv 1+; Sv 5+ omuzda havaya atılır!)
    if (!_hasKindAtSlot(AskerTargetKind.soldier, 0)) {
      candidates.add(() => _createSoldier(pat));
    }

    // 2) Askerin Annesi (kadın) & Babası (erkek)
    if (!_hasKindAtSlot(AskerTargetKind.mother, 0)) {
      candidates.add(
        () => AskerTargetInstance(
          id: _nextTargetId++,
          kind: AskerTargetKind.mother,
          profile: AskerCharacterProfile.mother,
          slotIndex: 0,
          position: AskerUgurlamaLayout.motherPos,
          patienceMax: pat * 1.08,
          patienceLeft: pat * 1.08,
          hitRadius: 31.0,
        ),
      );
    }
    if (!_hasKindAtSlot(AskerTargetKind.father, 0)) {
      candidates.add(
        () => AskerTargetInstance(
          id: _nextTargetId++,
          kind: AskerTargetKind.father,
          profile: AskerCharacterProfile.father,
          slotIndex: 0,
          position: AskerUgurlamaLayout.fatherPos,
          patienceMax: pat * 1.08,
          patienceLeft: pat * 1.08,
          hitRadius: 31.0,
        ),
      );
    }

    // 3) Akrabalar (Sv 1: 1 -> Sv 10: 5, kadın-erkek ayrı profiller & sesler!)
    final relCount = min(
      level.relativeCount,
      AskerUgurlamaLayout.relativeSeats.length,
    );
    for (var r = 0; r < relCount; r++) {
      final prof = AskerCharacterProfile
          .relatives[r % AskerCharacterProfile.relatives.length];
      final kind = prof.isFemale
          ? AskerTargetKind.relativeFemale
          : AskerTargetKind.relativeMale;
      if (!_hasKindAtSlot(kind, r)) {
        candidates.add(
          () => AskerTargetInstance(
            id: _nextTargetId++,
            kind: kind,
            profile: prof,
            slotIndex: r,
            position: AskerUgurlamaLayout.relativeSeats[r],
            patienceMax: pat,
            patienceLeft: pat,
            hitRadius: 30.0,
          ),
        );
      }
    }

    // 4) Hareketli arkadaşlar & halay ekibi (Sv 1: 2 -> Sv 10: 6)
    for (var f = 0; f < level.friendsCount; f++) {
      if (!_hasKindAtSlot(AskerTargetKind.friend, f)) {
        candidates.add(() => _createFriend(f, pat));
      }
    }

    // 5) Bagaja bavul taşıyan hareketli Muavin (Sv 3+)
    if (level.hasMuavin && !_hasKindAtSlot(AskerTargetKind.muavin, 0)) {
      candidates.add(
        () => AskerTargetInstance(
          id: _nextTargetId++,
          kind: AskerTargetKind.muavin,
          profile: AskerCharacterProfile.muavin,
          slotIndex: 0,
          position: const Offset(195.0, AskerUgurlamaLayout.muavinY),
          moveDirX: _rng.nextBool() ? 1.0 : -1.0,
          moveSpeed: level.muavinSpeed,
          patienceMax: pat * 1.18,
          patienceLeft: pat * 1.18,
          hitRadius: 32.0,
        ),
      );
    }

    // 6) Kenarda Davulcu (Sv 2+) ve Zurnacı (Sv 4+)
    if (level.hasDavulcu && !_hasKindAtSlot(AskerTargetKind.davulcu, 0)) {
      candidates.add(
        () => AskerTargetInstance(
          id: _nextTargetId++,
          kind: AskerTargetKind.davulcu,
          profile: AskerCharacterProfile.davulcu,
          slotIndex: 0,
          position: AskerUgurlamaLayout.davulcuPos,
          patienceMax: pat * 1.10,
          patienceLeft: pat * 1.10,
          hitRadius: 32.0,
        ),
      );
    }
    if (level.hasZurnaci && !_hasKindAtSlot(AskerTargetKind.zurnaci, 0)) {
      candidates.add(
        () => AskerTargetInstance(
          id: _nextTargetId++,
          kind: AskerTargetKind.zurnaci,
          profile: AskerCharacterProfile.zurnaci,
          slotIndex: 0,
          position: AskerUgurlamaLayout.zurnaciPos,
          patienceMax: pat * 1.10,
          patienceLeft: pat * 1.10,
          hitRadius: 32.0,
        ),
      );
    }

    if (candidates.isEmpty) return;
    _targets.add(candidates[_rng.nextInt(candidates.length)]());
  }

  AskerTargetInstance? _findNearestWaitingTarget(Offset point) {
    AskerTargetInstance? best;
    var bestDist = double.infinity;
    for (final t in _targets) {
      if (t.status != AskerTargetStatus.waiting) continue;
      final d = (point - t.position).distance;
      if (d < bestDist) {
        bestDist = d;
        best = t;
      }
    }
    return best;
  }

  String? _speakForTarget(AskerTargetInstance target, AskerVoiceMood mood) {
    final targetKey = '${target.kind.name}_${target.slotIndex}';
    final lastSpoken = _lastSpokenByTargetKey[targetKey];
    if (lastSpoken != null &&
        (_elapsedTime - lastSpoken) <
            AskerUgurlamaViewModel.perTargetSpeechCooldownSeconds) {
      return null;
    }

    final role = AskerUgurlamaVoiceLines.roleForTarget(target.kind);
    final line = _pickNextLine(role, mood);
    if (line == null) return null;

    _lastSpokenByTargetKey[targetKey] = _elapsedTime;
    target.speech = line.text;
    target.speechTimer = 1.65;
    audioPlayer?.playVoiceLine(line);
    return line.text;
  }

  AskerVoiceLine? _pickNextLine(AskerVoiceRole role, AskerVoiceMood mood) {
    final pool = AskerUgurlamaVoiceLines.forRoleAndMood(role, mood);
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
      if (t.status == AskerTargetStatus.waiting && t.patienceLeft < 3.5) {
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
    progressRepository?.saveAskerUgurlamaLevelResult(
      levelNumber: level.levelNumber,
      stars: _earnedStars,
      score: _score,
    );
    _flushQuestAndServed(completedShift: true);
    notifyListeners();
  }

  void _showTopNotice(String text, Color accentColor, {double duration = 2.4}) {
    _topNotice = AskerTopNotice(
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
                    : const Color(0xFFEF4444))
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
    _flareSpawnsCount = 0;
    _tulleSpawnsCount = 0;
    _tulleSwipedDismissCount = 0;
    _convoySpawnsCount = 0;
    _yengeSpawnsCount = 0;
    _yengeHitCount = 0;
    _harclikCaughtCount = 0;
    _throwsCount = 0;
    _earnedStars = 0;
    _rewardedReviveUsed = false;
    _reportedServedToQuest = 0;
    _reportedServedToTotal = 0;

    _shiftTimeRemaining = level.shiftDurationSeconds;
    _elapsedTime = 0.0;
    _spawnCooldown = 1.3;
    _flareCooldown = 6.2 + _rng.nextDouble() * 4.0;
    _tulleCooldown = 7.8 + _rng.nextDouble() * 4.2;
    _convoyCooldown = 8.6 + _rng.nextDouble() * 4.2;
    _yengeCooldown = 9.4 + _rng.nextDouble() * 4.2;
    _plannedHarclikSpawns = !level.hasHarclikBonus
        ? 0
        : (level.maxHarclikSpawns <= 1 ? 1 : (1 + _rng.nextInt(2)));
    _harclikSpawnedCount = 0;
    _harclikCooldown = 11.5 + _rng.nextDouble() * 5.5;
    _lastObstacleEventElapsed = -10.0;
    _nextTargetId = 1;

    _tray.reset();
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

    _bus.x = AskerUgurlamaLayout.parkedBusX;
    _bus.dirX = 1.0;
    _bus.speed = 0.0;
    _bus.hazardPhase = 0.0;

    _targets.clear();
    _simits.clear();
    _particles.clear();
    _banners.clear();
    _lastSpokenByTargetKey.clear();
    _lastLineIndexByBucket.clear();

    _activeFlare = null;
    _activeTulle = null;
    _activeConvoy = null;
    _activeYenge = null;
    _activeHarclik = null;
    _topNotice = null;
    _activeTip = null;
    _phase = startPlaying ? GamePhase.playing : GamePhase.ready;

    // Başlangıçta kırmızı tüllü asker adayı + en az 1 arkadaş sahada hazır olsun!
    final basePat = level.patienceSeconds;
    _targets.add(_createSoldier(basePat));
    _targets.add(_createFriend(0, basePat));
    var safety = 0;
    while (_targets.length < level.initialTargets && safety < 6) {
      _spawnNextTarget();
      safety++;
    }
  }
}
