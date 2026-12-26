part of 'mahalle_maci_view_model.dart';

/// Mahalle Maçı simit isabet çözümlemesi, 4 mahalle engeli (toz bulutu, top
/// çarpması, mahalle abisi, annesi yemeğe çağırdı), salçalı ekmek bonusu (+1 can)
/// ve bölüm akışı.
extension MahalleMaciEventsController on MahalleMaciViewModel {
  /// Sahada çocukların peşinden koştuğu canlı top hareketi.
  void _updateMatchBall(double dt) {
    final b = _matchBall;
    var nx = b.position.dx + b.velocity.dx * dt;
    var ny = b.position.dy + b.velocity.dy * dt;
    var vx = b.velocity.dx;
    var vy = b.velocity.dy;

    const minX = MahalleMaciLayout.fieldMinX + 8.0;
    const maxX = MahalleMaciLayout.fieldMaxX - 8.0;
    const minY = MahalleMaciLayout.fieldMinY + 12.0;
    const maxY = MahalleMaciLayout.fieldMaxY - 12.0;

    if (nx < minX) {
      nx = minX;
      vx = vx.abs();
    } else if (nx > maxX) {
      nx = maxX;
      vx = -vx.abs();
    }
    if (ny < minY) {
      ny = minY;
      vy = vy.abs();
    } else if (ny > maxY) {
      ny = maxY;
      vy = -vy.abs();
    }

    b.position = Offset(nx, ny);
    b.velocity = Offset(vx, vy);
    b.spinAngle += (vx.abs() + vy.abs()) * dt * 0.04;
  }

  /// Hareketli hedeflerin (oynayan çocuklar, kaleciler, top getiren küçük çocuk)
  /// sahadaki doğal hareketini günceller.
  void _updateTargetMovement(MahalleTargetInstance t, double dt) {
    if (t.kind == MahalleTargetKind.playingKid) {
      // Her çocuk kendi formasyon ofsetiyle canlı topun peşinden koşar (sağa-sola, ileri-geri).
      t.movePhase += dt * (2.2 + (t.slotIndex % 3) * 0.35);
      final orbitAngle = (t.slotIndex * 1.15) + t.movePhase * 0.65;
      final orbitRadius = 38.0 + (t.slotIndex % 3) * 20.0;
      final desiredX = (_matchBall.position.dx + cos(orbitAngle) * orbitRadius)
          .clamp(MahalleMaciLayout.fieldMinX, MahalleMaciLayout.fieldMaxX);
      final desiredY =
          (_matchBall.position.dy + sin(orbitAngle) * orbitRadius * 0.85).clamp(
            MahalleMaciLayout.fieldMinY,
            MahalleMaciLayout.fieldMaxY,
          );

      final delta = Offset(desiredX - t.position.dx, desiredY - t.position.dy);
      final dist = delta.distance;
      if (dist > 2.0) {
        final step = min(dist, t.moveSpeed * dt);
        final dir = delta / dist;
        t.velocity = dir * t.moveSpeed;
        t.position = Offset(
          (t.position.dx + dir.dx * step).clamp(
            MahalleMaciLayout.fieldMinX,
            MahalleMaciLayout.fieldMaxX,
          ),
          (t.position.dy + dir.dy * step).clamp(
            MahalleMaciLayout.fieldMinY,
            MahalleMaciLayout.fieldMaxY,
          ),
        );
      }
      return;
    }

    if (t.kind == MahalleTargetKind.goalkeeper) {
      // Kale önünde sağa-sola/yukarı-aşağı yaylanarak topu takip eden panter kaleci!
      t.movePhase += dt * 3.1;
      final goalX = t.slotIndex == 0
          ? MahalleMaciLayout.leftGoalCenter.dx
          : MahalleMaciLayout.rightGoalCenter.dx;
      final swayY = t.velocity.dy == 0 ? 1.0 : t.velocity.dy.sign;
      var ny = t.position.dy + swayY * t.moveSpeed * dt;
      var dirY = swayY;
      if (ny < MahalleMaciLayout.goalkeeperMinY) {
        ny = MahalleMaciLayout.goalkeeperMinY;
        dirY = 1.0;
      } else if (ny > MahalleMaciLayout.goalkeeperMaxY) {
        ny = MahalleMaciLayout.goalkeeperMaxY;
        dirY = -1.0;
      }
      final swayX = sin(t.movePhase * 1.4) * 5.0;
      t.velocity = Offset(0.0, dirY * t.moveSpeed);
      t.position = Offset(goalX + swayX, ny);
      return;
    }

    if (t.kind == MahalleTargetKind.ballRetriever) {
      // Taşın üstünde bekler, periyodik olarak kenara fırlayıp topu getirir ve döner.
      t.movePhase += dt * 1.35;
      final wave = (sin(t.movePhase) * 0.5 + 0.5);
      final fetchProgress = wave > 0.45 ? ((wave - 0.45) / 0.55) : 0.0;
      final nx =
          MahalleMaciLayout.ballRetrieverStonePos.dx +
          fetchProgress *
              (MahalleMaciLayout.ballRetrieverMaxX -
                  MahalleMaciLayout.ballRetrieverStonePos.dx);
      final ny =
          MahalleMaciLayout.ballRetrieverStonePos.dy + fetchProgress * 18.0;
      t.position = Offset(nx, ny);
    }
  }

  /// Havadaki simitin Mahalle Abisi'ne çarpması kontrolü (-1 Can, abinin sesi KESİLMEZ!).
  bool _checkMidFlightInterception(MahalleFlyingSimit simit) {
    final abi = _activeAbi;
    if (abi != null &&
        abi.phase == MahalleAbisiPhase.crossing &&
        !abi.wasHit &&
        simit.progress >= 0.28 &&
        simit.progress <= 0.94 &&
        (simit.groundPosition - abi.position).distance <= abi.hitRadius) {
      _handleAbiHit(abi);
      simit.intercepted = true;
      return true;
    }
    return false;
  }

  void _handleAbiHit(MahalleAbisiEvent abi) {
    abi.wasHit = true;
    _abiHitCount++;
    // KRİTİK: playAbiHit() ayrı SFX kanalında çalar; abinin konuşma kanalını ASLA kesmez!
    audioPlayer?.playAbiHit();
    _spawnBurst(abi.position, 14, golden: false);
    _showTopNotice(
      'Mahalle abisine çarptın! -1 ♥',
      const Color(0xFFF87171),
      duration: 2.2,
    );
    _loseLife(
      Offset(abi.position.dx, abi.position.dy - 26),
      'Mahalle abisine çarptın! -1 ♥',
    );
  }

  void _resolveSimitLand(MahalleFlyingSimit simit) {
    final land = simit.landingPoint;

    // 1) İniş anında Mahalle Abisi çarpma kontrolü (-1 CAN, abinin sesi bölünmez!)
    final abi = _activeAbi;
    if (abi != null &&
        abi.phase == MahalleAbisiPhase.crossing &&
        !abi.wasHit &&
        (land - abi.position).distance <= abi.hitRadius + 4.0) {
      _handleAbiHit(abi);
      return;
    }

    // 2) Bonus SALÇALI EKMEK isabeti: +1 CAN (maks 5, skor/hedef sayacına SAYILMAZ!)
    final salcali = _activeSalcaliEkmek;
    if (salcali != null &&
        !salcali.caught &&
        !salcali.landedOnGround &&
        (land - salcali.position).distance <= salcali.hitRadius + 6.0) {
      salcali.caught = true;
      salcali.caughtAnimTimer = 0.85;
      _salcaliCaughtCount++;
      _playerHappyTimer = 0.9;
      _playerSadTimer = 0.0;
      audioPlayer?.playSalcaliEkmekCatch();
      _spawnBurst(salcali.position, 20, golden: true);
      if (_lives < SharedThrowMechanics.maxLivesWithBonus) {
        _lives++;
        _addBanner(
          Offset(salcali.position.dx, salcali.position.dy - 22),
          'Salçalı ekmek kurtuldu! +1 ♥',
          const Color(0xFFFDE047),
          1.10,
        );
      } else {
        _addBanner(
          Offset(salcali.position.dx, salcali.position.dy - 22),
          'Salçalı ekmek kurtuldu!',
          const Color(0xFFFDE047),
          1.06,
        );
      }
      _showTopNotice(
        'Salçalı ekmek kurtuldu!',
        const Color(0xFFEF4444),
        duration: 2.0,
      );
      if (enableHaptics) {
        HapticFeedback.mediumImpact();
      }
      return;
    }

    // 3) Mahalle Maçı hedeflerine isabet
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
        speech = _speakForTarget(nearest, MahalleMaciVoiceMood.miss);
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
      MahalleTargetKind.goalkeeper => 165,
      MahalleTargetKind.balconyAuntie => 160,
      MahalleTargetKind.bakkalAmca => 150,
      MahalleTargetKind.playingKid => 145,
      MahalleTargetKind.ballRetriever => 135,
      MahalleTargetKind.spectatorKid => 115,
    };
    final distBonus = hit.position.dy < 255
        ? 45
        : (hit.position.dy < 365 ? 25 : 0);
    final gained = ((base + distBonus) * currentComboMultiplier).round();
    _score += gained;

    hit.status = MahalleTargetStatus.served;
    hit.stateTimer = 0.90;
    audioPlayer?.playHit();
    _speakForTarget(hit, MahalleMaciVoiceMood.thanks);
    _spawnBurst(hit.position, 16, golden: true);
    _addBanner(
      Offset(hit.position.dx, hit.position.dy - 24),
      _combo >= 3 ? '${_combo}x SERİ! +$gained' : '+$gained',
      hit.kind == MahalleTargetKind.goalkeeper
          ? const Color(0xFFFDE047)
          : (hit.isMoving ? const Color(0xFF7DD3FC) : const Color(0xFF86EFAC)),
      1.05,
    );
    if (enableHaptics) {
      HapticFeedback.mediumImpact();
    }
  }

  /// İki engel asla aynı anda başlamaz ve engeller bonus salçalı ekmekle ÇAKIŞMAZ!
  bool get _canStartNewObstacle =>
      activeObstacleCount == 0 &&
      _activeSalcaliEkmek == null &&
      (_elapsedTime - _lastObstacleEventElapsed) >=
          MahalleMaciViewModel.minObstacleGapSeconds;

  /// Aktif engel durumlarını ve tüm bekleme sayaçlarını günceller (yeni başlatmaz).
  void _updateActiveObstacles(double dt) {
    if (level.hasDustCloud) {
      if (_activeDust != null) {
        final dust = _activeDust!;
        dust.driftPhase += dt;
        if (dust.phase == DustCloudPhase.warning) {
          dust.warningRemaining -= dt;
          if (dust.warningRemaining <= 0) {
            dust.warningRemaining = 0;
            dust.phase = DustCloudPhase.active;
            audioPlayer?.playDustWhoosh();
            _showTopNotice(
              'Ortalık toz oldu!',
              const Color(0xFFFDE68A),
              duration: 2.6,
            );
          }
        } else {
          dust.activeRemaining -= dt;
          if (dust.activeRemaining <= 0) {
            _activeDust = null;
            _lastObstacleEventElapsed = _elapsedTime;
            _dustCooldown =
                level.dustIntervalSeconds * (0.85 + _rng.nextDouble() * 0.32);
          }
        }
      } else {
        _dustCooldown -= dt;
      }
    }

    if (level.hasBallHitHero) {
      if (_activeBallHit != null) {
        final bh = _activeBallHit!;
        bh.wobblePhase += dt;
        if (bh.phase == BallHitPhase.warning) {
          bh.warningRemaining -= dt;
          if (bh.warningRemaining <= 0) {
            bh.warningRemaining = 0;
            bh.phase = BallHitPhase.dazed;
            audioPlayer?.playBallBonk();
            _showTopNotice(
              'Top sana çarptı!',
              const Color(0xFFFACC15),
              duration: 2.6,
            );
            if (enableHaptics) {
              HapticFeedback.mediumImpact();
            }
          }
        } else {
          bh.dazeRemaining -= dt;
          if (bh.dazeRemaining <= 0) {
            _activeBallHit = null;
            _lastObstacleEventElapsed = _elapsedTime;
            _ballHitCooldown =
                level.ballHitIntervalSeconds *
                (0.85 + _rng.nextDouble() * 0.32);
          }
        }
      } else {
        _ballHitCooldown -= dt;
      }
    }

    if (level.hasMahalleAbisi) {
      if (_activeAbi != null) {
        final abi = _activeAbi!;
        abi.walkPhase += dt * 6.8;
        if (abi.speechTimer > 0) {
          abi.speechTimer = max(0.0, abi.speechTimer - dt);
        }
        if (abi.phase == MahalleAbisiPhase.warning) {
          abi.warningRemaining -= dt;
          if (abi.warningRemaining <= 0) {
            abi.warningRemaining = 0;
            abi.phase = MahalleAbisiPhase.crossing;
            abi.speech = MahalleMaciVoiceLines.abiObstacleLine.text;
            abi.speechTimer = 4.6;
            audioPlayer?.playAbiVoiceLine(
              MahalleMaciVoiceLines.abiObstacleLine,
            );
            _showTopNotice(
              'Mahalle abisi geçiyor!',
              const Color(0xFFFB923C),
              duration: 2.4,
            );
          }
        } else {
          final dir = abi.fromLeft ? 1.0 : -1.0;
          abi.position = Offset(
            abi.position.dx + dir * abi.speed * dt,
            abi.laneY,
          );
          if (abi.isFinished) {
            _activeAbi = null;
            _lastObstacleEventElapsed = _elapsedTime;
            _abiCooldown =
                level.abiIntervalSeconds * (0.85 + _rng.nextDouble() * 0.32);
          }
        }
      } else {
        _abiCooldown -= dt;
      }
    }

    if (level.hasMomDinnerCall) {
      if (_activeMomCall != null) {
        final mc = _activeMomCall!;
        mc.runPhase += dt * 13.0;
        if (mc.phase == MomDinnerCallPhase.warning) {
          mc.warningRemaining -= dt;
          if (mc.warningRemaining <= 0) {
            mc.warningRemaining = 0;
            mc.phase = MomDinnerCallPhase.fleeing;
            final idx = _targets.indexWhere(
              (t) =>
                  t.id == mc.targetId &&
                  t.status == MahalleTargetStatus.waiting,
            );
            if (idx != -1 && activeWaitingPlayingKidsCount >= 2) {
              final removed = _targets[idx];
              removed.status = MahalleTargetStatus.calledHome;
              removed.stateTimer = 0.05;
              mc.runnerPosition = removed.position;
              _momCalledHomeCount++;
              audioPlayer?.playMomCall();
              _showTopNotice(
                'Annesi yemeğe çağırdı!',
                const Color(0xFFC4B5FD),
                duration: 2.3,
              );
              _addBanner(
                Offset(removed.position.dx, removed.position.dy - 24),
                'Annesi yemeğe çağırdı!',
                const Color(0xFFDDD6FE),
                0.98,
              );
            } else {
              _activeMomCall = null;
              _lastObstacleEventElapsed = _elapsedTime;
              _momCallCooldown =
                  level.momCallIntervalSeconds *
                  (0.85 + _rng.nextDouble() * 0.30);
            }
          }
        } else {
          mc.fleeRemaining -= dt;
          const targetDoor = Offset(112.0, 232.0);
          final t = mc.fleeProgress;
          mc.runnerPosition = Offset(
            mc.startPosition.dx + (targetDoor.dx - mc.startPosition.dx) * t,
            mc.startPosition.dy + (targetDoor.dy - mc.startPosition.dy) * t,
          );
          if (mc.fleeRemaining <= 0) {
            _activeMomCall = null;
            _lastObstacleEventElapsed = _elapsedTime;
            _momCallCooldown =
                level.momCallIntervalSeconds *
                (0.85 + _rng.nextDouble() * 0.30);
          }
        }
      } else {
        _momCallCooldown -= dt;
      }
    }
  }

  /// Süresi dolan uygun engeller arasından RASTGELE birini başlatır; böylece
  /// hiçbir engel diğerlerini aç bırakmaz ve iki engel asla aynı anda başlamaz!
  void _maybeTriggerNextObstacle() {
    if (!_canStartNewObstacle) return;
    final eligible = <void Function()>[];

    if (level.hasDustCloud && _dustCooldown <= 0) {
      eligible.add(() {
        _activeDust = DustCloudEvent();
        _dustSpawnsCount++;
        _lastObstacleEventElapsed = _elapsedTime;
        _showTopNotice(
          'Dikkat! Arsa rüzgârı toz kaldırıyor...',
          const Color(0xFFF3D5B5),
          duration: 1.0,
        );
      });
    }
    if (level.hasBallHitHero && _ballHitCooldown <= 0) {
      eligible.add(() {
        _activeBallHit = BallHitHeroEvent(fromLeft: _rng.nextBool());
        _ballHitSpawnsCount++;
        _lastObstacleEventElapsed = _elapsedTime;
        _showTopNotice(
          'Dikkat! Serseri top geliyor!',
          const Color(0xFF86EFAC),
          duration: 1.0,
        );
      });
    }
    if (level.hasMahalleAbisi && _abiCooldown <= 0) {
      eligible.add(() {
        _activeAbi = MahalleAbisiEvent(fromLeft: _rng.nextBool());
        _abiSpawnsCount++;
        _lastObstacleEventElapsed = _elapsedTime;
        _showTopNotice(
          'Mahalle abisi geçiyor!',
          const Color(0xFFFDBA74),
          duration: 1.1,
        );
      });
    }
    if (level.hasMomDinnerCall && _momCallCooldown <= 0) {
      final eligiblePlayers = _targets
          .where(
            (t) =>
                t.status == MahalleTargetStatus.waiting &&
                t.kind == MahalleTargetKind.playingKid,
          )
          .toList(growable: false);
      if (eligiblePlayers.length >= 2) {
        eligible.add(() {
          final picked = eligiblePlayers[_rng.nextInt(eligiblePlayers.length)];
          _activeMomCall = MomDinnerCallEvent(
            targetId: picked.id,
            targetProfile: picked.profile,
            startPosition: picked.position,
          );
          _lastObstacleEventElapsed = _elapsedTime;
          _showTopNotice(
            'Balkondan anne sesi geliyor...',
            const Color(0xFFE9D5FF),
            duration: 0.9,
          );
        });
      }
    }

    if (eligible.isEmpty) return;
    eligible[_rng.nextInt(eligible.length)]();
  }

  /// Bonus SALÇALI EKMEK (+1 Can, Seviye 5+, engellerle ASLA çakışmaz!).
  void _updateSalcaliEkmek(double dt) {
    if (!level.hasSalcaliEkmekBonus || _plannedSalcaliSpawns <= 0) return;

    if (_activeSalcaliEkmek != null) {
      final s = _activeSalcaliEkmek!;
      s.floatPhase += dt * 4.6;
      if (s.caught) {
        s.caughtAnimTimer -= dt;
        if (s.caughtAnimTimer <= 0) {
          _activeSalcaliEkmek = null;
        }
        return;
      }
      final dir = s.fromLeft ? 1.0 : -1.0;
      final ny = s.position.dy + s.descentSpeed * dt;
      s.position = Offset(
        s.position.dx + dir * s.speed * dt,
        ny + sin(s.floatPhase) * 0.45,
      );
      if (ny >= MahalleMaciLayout.salcaliEndY) {
        s.landedOnGround = true;
      }
      if (s.isOffScreen) {
        _activeSalcaliEkmek = null;
      }
      return;
    }

    if (_salcaliSpawnedCount >= _plannedSalcaliSpawns) return;
    _salcaliCooldown -= dt;
    if (_salcaliCooldown <= 0 && activeObstacleCount == 0) {
      _activeSalcaliEkmek = SalcaliEkmekBonusEvent(fromLeft: _rng.nextBool());
      _salcaliSpawnedCount++;
      _salcaliCooldown = 14.0 + _rng.nextDouble() * 8.0;
      _showTopNotice(
        'Salçalı ekmeği havada yakala!',
        const Color(0xFFEF4444),
        duration: 2.6,
      );
    }
  }

  bool _hasKindAtSlot(MahalleTargetKind kind, int slot) {
    return _targets.any(
      (t) =>
          t.kind == kind &&
          t.slotIndex == slot &&
          t.status != MahalleTargetStatus.left &&
          t.status != MahalleTargetStatus.calledHome,
    );
  }

  void _spawnPlayingKidIfPossible() {
    final jitter = 0.94 + _rng.nextDouble() * 0.14;
    final pat = level.patienceSeconds * jitter;
    for (var p = 0; p < level.playingKidsCount; p++) {
      if (!_hasKindAtSlot(MahalleTargetKind.playingKid, p)) {
        _targets.add(_createPlayingKid(p, pat));
        return;
      }
    }
  }

  MahalleTargetInstance _createPlayingKid(int slot, double pat) {
    final prof = MahalleCharacterProfile
        .playingKids[slot % MahalleCharacterProfile.playingKids.length];
    final cols = max(2, min(4, level.playingKidsCount));
    final col = slot % cols;
    final row = slot ~/ cols;
    final x =
        MahalleMaciLayout.fieldMinX +
        24.0 +
        col *
            ((MahalleMaciLayout.fieldMaxX -
                    MahalleMaciLayout.fieldMinX -
                    48.0) /
                max(1, cols - 1));
    final y = (MahalleMaciLayout.fieldMinY + 34.0 + row * 72.0).clamp(
      MahalleMaciLayout.fieldMinY,
      MahalleMaciLayout.fieldMaxY - 12.0,
    );
    return MahalleTargetInstance(
      id: _nextTargetId++,
      kind: MahalleTargetKind.playingKid,
      profile: prof,
      slotIndex: slot,
      position: Offset(x, y),
      moveSpeed: level.playerRunSpeed * (0.90 + (slot % 3) * 0.08),
      movePhase: _rng.nextDouble() * pi * 2,
      patienceMax: pat * 1.15,
      patienceLeft: pat * 1.15,
      hitRadius: 33.0,
    );
  }

  void _spawnNextTarget() {
    final jitter = 0.92 + _rng.nextDouble() * 0.16;
    final pat = level.patienceSeconds * jitter;
    final candidates = <MahalleTargetInstance Function()>[];

    // 1) Sahada top peşinde koşan oynayan çocuklar (Sv 1: 2 -> Sv 10: 7)
    for (var p = 0; p < level.playingKidsCount; p++) {
      if (!_hasKindAtSlot(MahalleTargetKind.playingKid, p)) {
        candidates.add(() => _createPlayingKid(p, pat));
      }
    }

    // 2) Kenarda oturan seyirci çocuklar (Sv 1: 1 -> Sv 6+: 3)
    final specCount = min(
      level.spectatorCount,
      MahalleMaciLayout.spectatorSeats.length,
    );
    for (var s = 0; s < specCount; s++) {
      if (!_hasKindAtSlot(MahalleTargetKind.spectatorKid, s)) {
        final prof = MahalleCharacterProfile
            .spectators[s % MahalleCharacterProfile.spectators.length];
        candidates.add(
          () => MahalleTargetInstance(
            id: _nextTargetId++,
            kind: MahalleTargetKind.spectatorKid,
            profile: prof,
            slotIndex: s,
            position: MahalleMaciLayout.spectatorSeats[s],
            patienceMax: pat,
            patienceLeft: pat,
            hitRadius: 30.0,
          ),
        );
      }
    }

    // 3) Kapıdaki Bakkal Amca (Sv 2+)
    if (level.hasBakkalAmca &&
        !_hasKindAtSlot(MahalleTargetKind.bakkalAmca, 0)) {
      candidates.add(
        () => MahalleTargetInstance(
          id: _nextTargetId++,
          kind: MahalleTargetKind.bakkalAmca,
          profile: MahalleCharacterProfile.bakkalAmca,
          slotIndex: 0,
          position: MahalleMaciLayout.bakkalAmcaPos,
          patienceMax: pat * 1.08,
          patienceLeft: pat * 1.08,
          hitRadius: 32.0,
        ),
      );
    }

    // 4) Top getiren küçük çocuk (Sv 2+)
    if (level.hasBallRetriever &&
        !_hasKindAtSlot(MahalleTargetKind.ballRetriever, 0)) {
      candidates.add(
        () => MahalleTargetInstance(
          id: _nextTargetId++,
          kind: MahalleTargetKind.ballRetriever,
          profile: MahalleCharacterProfile.ballRetriever,
          slotIndex: 0,
          position: MahalleMaciLayout.ballRetrieverStonePos,
          moveSpeed: 34.0,
          movePhase: _rng.nextDouble() * pi * 2,
          patienceMax: pat * 1.12,
          patienceLeft: pat * 1.12,
          hitRadius: 30.0,
        ),
      );
    }

    // 5) Kaleci çocuklar (Sv 4+: 1. kaleci, Sv 8+: 2. kaleci)
    final gkCount = min(level.goalkeeperCount, 2);
    for (var g = 0; g < gkCount; g++) {
      if (!_hasKindAtSlot(MahalleTargetKind.goalkeeper, g)) {
        final goalCenter = g == 0
            ? MahalleMaciLayout.leftGoalCenter
            : MahalleMaciLayout.rightGoalCenter;
        final prof = MahalleCharacterProfile
            .goalkeepers[g % MahalleCharacterProfile.goalkeepers.length];
        candidates.add(
          () => MahalleTargetInstance(
            id: _nextTargetId++,
            kind: MahalleTargetKind.goalkeeper,
            profile: prof,
            slotIndex: g,
            position: goalCenter,
            velocity: Offset(
              0,
              g.isEven ? level.goalkeeperSpeed : -level.goalkeeperSpeed,
            ),
            moveSpeed: level.goalkeeperSpeed,
            movePhase: _rng.nextDouble() * pi * 2,
            patienceMax: pat * 1.18,
            patienceLeft: pat * 1.18,
            hitRadius: 32.0,
          ),
        );
      }
    }

    // 6) Balkondaki teyze (Sv 5+)
    if (level.hasBalconyAuntie &&
        !_hasKindAtSlot(MahalleTargetKind.balconyAuntie, 0)) {
      candidates.add(
        () => MahalleTargetInstance(
          id: _nextTargetId++,
          kind: MahalleTargetKind.balconyAuntie,
          profile: MahalleCharacterProfile.balconyAuntie,
          slotIndex: 0,
          position: MahalleMaciLayout.balconyAuntiePos,
          patienceMax: pat * 1.10,
          patienceLeft: pat * 1.10,
          hitRadius: 32.0,
        ),
      );
    }

    if (candidates.isEmpty) return;
    final chosen = candidates[_rng.nextInt(candidates.length)];
    _targets.add(chosen());
  }

  MahalleTargetInstance? _findNearestWaitingTarget(Offset point) {
    MahalleTargetInstance? best;
    var bestDist = double.infinity;
    for (final t in _targets) {
      if (t.status != MahalleTargetStatus.waiting) continue;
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
  /// Mahalle Abisi konuşuyorsa ses kuyruğa alınır, abiyi ASLA bölmez!
  String? _speakForTarget(
    MahalleTargetInstance target,
    MahalleMaciVoiceMood mood,
  ) {
    final targetKey = '${target.kind.name}_${target.slotIndex}';
    final lastSpoken = _lastSpokenByTargetKey[targetKey];
    if (lastSpoken != null &&
        (_elapsedTime - lastSpoken) <
            MahalleMaciViewModel.perTargetSpeechCooldownSeconds) {
      return null;
    }

    final role = MahalleMaciVoiceLines.roleForTarget(target.kind);
    final line = _pickNextLine(role, mood);
    if (line == null) return null;

    _lastSpokenByTargetKey[targetKey] = _elapsedTime;
    target.speech = line.text;
    target.speechTimer = 1.65;
    audioPlayer?.playVoiceLine(line);
    return line.text;
  }

  MahalleMaciVoiceLine? _pickNextLine(
    MahalleMaciVoiceRole role,
    MahalleMaciVoiceMood mood,
  ) {
    final pool = MahalleMaciVoiceLines.forRoleAndMood(role, mood);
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
      if (t.status == MahalleTargetStatus.waiting && t.patienceLeft < 3.5) {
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
      twoStarScore: effectiveTwoStarScore,
      threeStarScore: effectiveThreeStarScore,
    );
    progressRepository?.saveMahalleMaciLevelResult(
      levelNumber: level.levelNumber,
      stars: _earnedStars,
      score: _score,
    );
    _flushQuestAndServed(completedShift: true);
    notifyListeners();
  }

  void _showTopNotice(String text, Color accentColor, {double duration = 2.4}) {
    _topNotice = MahalleTopNotice(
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
                    : const Color(0xFF86EFAC))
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
    _dustSpawnsCount = 0;
    _ballHitSpawnsCount = 0;
    _abiSpawnsCount = 0;
    _abiHitCount = 0;
    _momCalledHomeCount = 0;
    _salcaliCaughtCount = 0;
    _throwsCount = 0;
    _earnedStars = 0;
    _rewardedReviveUsed = false;
    _reportedServedToQuest = 0;
    _reportedServedToTotal = 0;

    _shiftTimeRemaining = level.shiftDurationSeconds;
    _elapsedTime = 0.0;
    _spawnCooldown = 1.3;
    _dustCooldown = 6.2 + _rng.nextDouble() * 4.0;
    _ballHitCooldown = 8.0 + _rng.nextDouble() * 4.5;
    _abiCooldown = 9.0 + _rng.nextDouble() * 4.5;
    _momCallCooldown = 10.0 + _rng.nextDouble() * 4.5;
    _plannedSalcaliSpawns = !level.hasSalcaliEkmekBonus
        ? 0
        : (level.maxSalcaliEkmekSpawns <= 1 ? 1 : (1 + _rng.nextInt(2)));
    _salcaliSpawnedCount = 0;
    _salcaliCooldown = 11.5 + _rng.nextDouble() * 6.0;
    _lastObstacleEventElapsed = -10.0;
    _nextTargetId = 1;

    _tray.reset();
    _isCharging = false;
    _isThrowCancelled = false;
    _chargeValue = 0.0;
    _chargeDir = 1;
    _aimAngle = -pi / 2;
    _playerThrowPoseTimer = 0.0;
    _playerHappyTimer = 0.0;
    _playerSadTimer = 0.0;

    _matchBall.position = const Offset(195.0, 392.0);
    final bSpd = level.ballSpeed;
    _matchBall.velocity = Offset(bSpd * 0.82, bSpd * 0.56);
    _matchBall.spinAngle = 0.0;

    _targets.clear();
    _simits.clear();
    _particles.clear();
    _banners.clear();
    _lastSpokenByTargetKey.clear();
    _lastLineIndexByBucket.clear();

    _activeDust = null;
    _activeBallHit = null;
    _activeAbi = null;
    _activeMomCall = null;
    _activeSalcaliEkmek = null;
    _topNotice = null;
    _activeTip = null;
    _phase = startPlaying ? GamePhase.playing : GamePhase.ready;

    // İlk kurulumda en az 2 oyuncu (Lv 1: 2 oyuncu + 1 seyirci!) sahada hazır olsun.
    final basePat = level.patienceSeconds;
    _targets.add(_createPlayingKid(0, basePat));
    if (level.playingKidsCount >= 2) {
      _targets.add(_createPlayingKid(1, basePat));
    }
    if (level.levelNumber == 1) {
      // Seviye 1: tam 2 oyuncu + 1 seyirci çocuk!
      _targets.add(
        MahalleTargetInstance(
          id: _nextTargetId++,
          kind: MahalleTargetKind.spectatorKid,
          profile: MahalleCharacterProfile.spectators.first,
          slotIndex: 0,
          position: MahalleMaciLayout.spectatorSeats.first,
          patienceMax: basePat,
          patienceLeft: basePat,
          hitRadius: 30.0,
        ),
      );
    } else {
      var safety = 0;
      while (_targets.length < level.initialTargets && safety < 6) {
        _spawnNextTarget();
        safety++;
      }
    }
  }
}
