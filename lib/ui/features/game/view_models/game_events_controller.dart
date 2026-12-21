part of 'game_view_model.dart';

/// Kıraathane seviye kurulumu, amca davranışları, çaycı, kedi ve pervane olayları.
extension GameEventsController on GameViewModel {
  void _resetInternal({required bool startPlaying}) {
    _score = 0;
    _lives = GameViewModel.maxLives;
    _combo = 0;
    _bestCombo = 0;
    _comboLifeBonusGranted = false;
    _servedCount = 0;
    _missedCount = 0;
    _expiredTeaCount = 0;
    _earnedStars = 0;
    _rewardedReviveUsed = false;
    _reportedServedToQuest = 0;
    _reportedCayciToQuest = 0;
    _reportedServedToTotal = 0;
    _traySimits = GameViewModel.maxTraySimits;
    _simitRefillTimer = 0.0;
    _throwCooldownRemaining = 0.0;
    _playerThrowPoseTimer = 0.0;
    _playerHappyTimer = 0.0;
    _playerSadTimer = 0.0;
    _shiftTimeRemaining = level.shiftDurationSeconds;
    _endlessElapsed = 0.0;
    _nextEndlessGustAt = 18.0;
    _elapsedTime = 0.0;
    _spawnCooldown = 1.0;
    _isCharging = false;
    _isThrowCancelled = false;
    _chargeValue = 0.0;
    _chargeDir = 1;
    _aimAngle = -pi / 2;
    _throwsSinceGolden = 0;
    _nextSimitIsGolden = false;
    _activeCat = null;
    _nextCatCooldown = 15.0 + _rng.nextDouble() * 6.0;
    _nextMuhtarCooldown = 18.0 + _rng.nextDouble() * 8.0;
    _muhtarServedCount = 0;
    _goldenServedCount = 0;
    _simits.clear();
    _particles.clear();
    _banners.clear();
    _gustWarningRemaining = 0.0;
    _gustTimeRemaining = 0.0;
    _gustDirection = 1;
    _gustsTriggeredCount = 0;
    _activeOkeyTile = null;
    _okeyTileCooldown = 9.5 + _rng.nextDouble() * 3.5;
    _activeBillUncle = null;
    _billUncleCooldown = 14.0 + _rng.nextDouble() * 4.0;
    _lastObstacleElapsed = -10.0;
    _topAlertText = null;
    _topAlertTimer = 0.0;
    _scheduleRandomFanGusts();

    _tables = _buildTables(level);
    _cayciHitsCount = 0;
    _initCayciForLevel();

    // Bölüm başında ilk amcaları hemen oturt (çoklu masalarda aynı masaya gruplu!)
    for (var i = 0; i < level.initialUncles; i++) {
      _spawnNextUncle(ignoreCooldown: true);
    }

    _phase = startPlaying ? GamePhase.playing : GamePhase.ready;
  }

  List<TableInstance> _buildTables(LevelDefinition def) {
    final result = <TableInstance>[];
    for (var i = 0; i < def.tables.length; i++) {
      final placement = def.tables[i];
      final size = placement.tableSize;
      final cx = placement.center.dx;
      final cy = placement.center.dy;
      final hw = size.width / 2;
      final hh = size.height / 2;
      final isSingle = !placement.isMultiSeat;

      final seats = <SeatInstance>[];
      for (final side in placement.sides) {
        if (isSingle) {
          seats.add(
            SeatInstance(
              tableId: i,
              side: side,
              seatCenter: Offset(cx, cy),
              uncleAnchor: Offset(cx, cy - hh - 16),
              plateOffset: Offset(cx + 15, cy + 4),
              teaOffset: Offset(cx - 16, cy + 1),
              hitRadius: 44.0,
            ),
          );
        } else {
          switch (side) {
            case SeatSide.north:
              seats.add(
                SeatInstance(
                  tableId: i,
                  side: side,
                  seatCenter: Offset(cx, cy - hh + 17),
                  uncleAnchor: Offset(cx, cy - hh - 16),
                  plateOffset: Offset(cx + 12, cy - hh + 17),
                  teaOffset: Offset(cx - 12, cy - hh + 16),
                  hitRadius: 31.0,
                ),
              );
            case SeatSide.south:
              seats.add(
                SeatInstance(
                  tableId: i,
                  side: side,
                  seatCenter: Offset(cx, cy + hh - 17),
                  uncleAnchor: Offset(cx, cy + hh + 17),
                  plateOffset: Offset(cx - 12, cy + hh - 17),
                  teaOffset: Offset(cx + 12, cy + hh - 16),
                  hitRadius: 31.0,
                ),
              );
            case SeatSide.west:
              seats.add(
                SeatInstance(
                  tableId: i,
                  side: side,
                  seatCenter: Offset(cx - hw + 20, cy),
                  uncleAnchor: Offset(cx - hw - 18, cy),
                  plateOffset: Offset(cx - hw + 20, cy + 11),
                  teaOffset: Offset(cx - hw + 20, cy - 11),
                  hitRadius: 31.0,
                ),
              );
            case SeatSide.east:
              seats.add(
                SeatInstance(
                  tableId: i,
                  side: side,
                  seatCenter: Offset(cx + hw - 20, cy),
                  uncleAnchor: Offset(cx + hw + 18, cy),
                  plateOffset: Offset(cx + hw - 20, cy + 11),
                  teaOffset: Offset(cx + hw - 20, cy - 11),
                  hitRadius: 31.0,
                ),
              );
          }
        }
      }

      result.add(
        TableInstance(
          id: i,
          center: placement.center,
          width: size.width,
          height: size.height,
          zoneLabel: placement.zoneLabel,
          distanceBonus: placement.distanceBonus,
          seats: seats,
        ),
      );
    }
    return result;
  }

  /// Çoklu koltuklu masalarda aynı masaya 2-3-4 amca oturmasını teşvik ederek yeni amca oturtur.
  bool _spawnNextUncle({bool ignoreCooldown = false}) {
    final readySeats = <SeatInstance>[];
    final sharedTableSeats = <SeatInstance>[];

    for (final table in _tables) {
      final hasSomeone = table.activeDrinkingCount > 0;
      for (final seat in table.seats) {
        if (seat.status == SeatStatus.empty &&
            (ignoreCooldown || seat.respawnTimer <= 0)) {
          readySeats.add(seat);
          if (hasSomeone && table.maxSeats >= 2) {
            sharedTableSeats.add(seat);
          }
        }
      }
    }

    if (readySeats.isEmpty) return false;

    // Aynı masada 2-3-4 kişilik gruplar oluşsun diye dolu masadaki boş koltuklara %72 öncelik ver.
    final SeatInstance chosen;
    if (sharedTableSeats.isNotEmpty && _rng.nextDouble() < 0.72) {
      chosen = sharedTableSeats[_rng.nextInt(sharedTableSeats.length)];
    } else {
      chosen = readySeats[_rng.nextInt(readySeats.length)];
    }

    final archetype =
        level.allowedUncles[_rng.nextInt(level.allowedUncles.length)];
    // Hafif rastgele çeşitlilik (%92..%108) — aynı anda 4 amca tam aynı saniyede bitmesin!
    final jitter = 0.92 + _rng.nextDouble() * 0.16;
    final speedMult = level.isEndless
        ? min(1.55, level.teaSpeedMultiplier + _endlessElapsed * 0.0055)
        : level.teaSpeedMultiplier;
    final teaDuration = (archetype.teaDurationSeconds / speedMult) * jitter;

    chosen.status = SeatStatus.drinking;
    chosen.uncle = archetype;
    chosen.hasEmptyGlass = false;
    chosen.teaMax = teaDuration;
    chosen.teaLeft = teaDuration;
    chosen.stateTimer = 0.0;
    chosen.speech = '';
    chosen.speechTimer = 0.0;
    chosen.warnedUrgent = false;
    chosen.hitPop = 0.0;
    chosen.newspaperWarningTimer = 0.0;
    chosen.newspaperBlockTimer = 0.0;
    chosen.specialBehaviorCooldown = 3.8 + _rng.nextDouble() * 2.5;
    return true;
  }

  /// Kemal Amca'nın gazete kaldırma engeli ve Hayri Amca'nın tek dikişte yudumu.
  void _updateUncleBehavior(SeatInstance seat, double dt) {
    final uncle = seat.uncle;
    if (uncle == null) return;

    if (seat.newspaperWarningTimer > 0) {
      seat.newspaperWarningTimer = max(0.0, seat.newspaperWarningTimer - dt);
      if (seat.newspaperWarningTimer <= 0) {
        seat.newspaperBlockTimer = 2.3;
      }
      return;
    }

    if (seat.newspaperBlockTimer > 0) {
      seat.newspaperBlockTimer = max(0.0, seat.newspaperBlockTimer - dt);
      return;
    }

    seat.specialBehaviorCooldown -= dt;
    if (seat.specialBehaviorCooldown > 0) return;

    if (uncle.id == 'hayri' && seat.teaRatio > 0.34) {
      // Hüptürükçü Hayri bir dikişte çayının %22'sini içer!
      seat.teaLeft = max(0.8, seat.teaLeft - seat.teaMax * 0.22);
      seat.specialBehaviorCooldown = 5.5 + _rng.nextDouble() * 2.5;
      _sfxPlayer?.playGlassClink();
      _addBanner(
        Offset(seat.teaOffset.dx, seat.teaOffset.dy - 16),
        'Hüüüp! ☕',
        const Color(0xFFFBBF24),
        0.92,
      );
    } else {
      seat.specialBehaviorCooldown = 6.0;
    }
  }

  bool get _canStartKiraathaneObstacle =>
      !isFanGustWarning &&
      !isFanGustActive &&
      _activeOkeyTile == null &&
      _activeBillUncle == null &&
      (_elapsedTime - _lastObstacleElapsed) >= 3.5;

  void _showKiraathaneAlert(String text, Color color, {double duration = 2.6}) {
    _topAlertText = text;
    _topAlertColor = color;
    _topAlertTimer = duration;
  }

  void _updateKiraathaneObstacles(double dt) {
    if (_topAlertTimer > 0) {
      _topAlertTimer = max(0.0, _topAlertTimer - dt);
    }

    // 1) Okey taşı kafaya çarpması (Sv 3+, 3 sn nişan sarsar, can gitmez!)
    final hasOkeyTile = level.levelNumber >= 3 || level.isEndless;
    if (hasOkeyTile) {
      if (_activeOkeyTile != null) {
        final tile = _activeOkeyTile!;
        tile.wobblePhase += dt;
        if (tile.phase == OkeyTilePhase.warning) {
          tile.warningRemaining -= dt;
          if (tile.warningRemaining <= 0) {
            tile.warningRemaining = 0;
            tile.phase = OkeyTilePhase.dazed;
            _showKiraathaneAlert(
              'Okey taşı kafana çarptı!',
              const Color(0xFFFBBF24),
              duration: 3.0,
            );
            if (enableHaptics) {
              HapticFeedback.mediumImpact();
            }
          }
        } else {
          tile.dazeRemaining -= dt;
          if (tile.dazeRemaining <= 0) {
            _activeOkeyTile = null;
            _lastObstacleElapsed = _elapsedTime;
            _okeyTileCooldown = 12.5 + _rng.nextDouble() * 4.5;
          }
        }
      } else {
        _okeyTileCooldown -= dt;
        if (_okeyTileCooldown <= 0 && _canStartKiraathaneObstacle) {
          final origin = _tables.isNotEmpty
              ? _tables[_rng.nextInt(_tables.length)].center
              : const Offset(195.0, 290.0);
          _activeOkeyTile = OkeyTileBonkEvent(startPos: origin);
          _lastObstacleElapsed = _elapsedTime;
          _showKiraathaneAlert(
            'Dikkat! Masadan okey taşı fırladı!',
            const Color(0xFFFDE68A),
            duration: 1.0,
          );
        }
      }
    }

    // 2) "101 hesabı ödeyecek bu amcaya dikkat!" (Sv 5+, çarparsan -1 Can!)
    final hasBillUncle = level.levelNumber >= 5 || level.isEndless;
    if (hasBillUncle) {
      if (_activeBillUncle != null) {
        final u = _activeBillUncle!;
        if (u.phase == BillUnclePhase.warning) {
          u.warningRemaining -= dt;
          if (u.warningRemaining <= 0) {
            u.warningRemaining = 0;
            u.phase = BillUnclePhase.crossing;
          }
        } else {
          u.walkPhase += dt * 9.0;
          final dir = u.fromLeft ? 1.0 : -1.0;
          u.position = Offset(u.position.dx + dir * u.speed * dt, u.position.dy);
          if (u.isOffScreen) {
            _activeBillUncle = null;
            _lastObstacleElapsed = _elapsedTime;
            _billUncleCooldown = 14.5 + _rng.nextDouble() * 4.5;
          }
        }
      } else {
        _billUncleCooldown -= dt;
        if (_billUncleCooldown <= 0 && _canStartKiraathaneObstacle) {
          _activeBillUncle = BillPayingUncleEvent(fromLeft: _rng.nextBool());
          _lastObstacleElapsed = _elapsedTime;
          _showKiraathaneAlert(
            '101 hesabı ödeyecek bu amcaya dikkat!',
            const Color(0xFFF87171),
            duration: 3.2,
          );
        }
      }
    }
  }

  void _handleBillUncleHit(BillPayingUncleEvent uncle) {
    uncle.wasHit = true;
    _combo = 0;
    _lives--;
    _playerSadTimer = 0.9;
    _playerHappyTimer = 0.0;
    lifeLossTracker.record('101 hesabı ödeyecek amcaya çarptın!');
    _spawnSesameBurst(uncle.position, 14, golden: false);
    _addBanner(
      Offset(uncle.position.dx, uncle.position.dy - 28),
      'Zaten 101 hesabı bana kaldı! -1 ♥',
      const Color(0xFFF87171),
      1.1,
    );
    if (enableHaptics) {
      HapticFeedback.heavyImpact();
    }
    if (_lives <= 0) {
      _handleDefeat();
    } else {
      notifyListeners();
    }
  }

  /// Masaya zıplayan kedi ve Muhtar ziyareti özel olaylarını yönetir.
  void _updateSpecialEvents(double dt) {
    // 1. Masaya zıplayan kedi
    if (_activeCat != null) {
      _activeCat!.timeRemaining -= dt;
      if (_activeCat!.timeRemaining <= 0) {
        _activeCat = null;
      }
    } else {
      _nextCatCooldown -= dt;
      if (_nextCatCooldown <= 0 && _tables.isNotEmpty) {
        final table = _tables[_rng.nextInt(_tables.length)];
        _activeCat = TableCatEvent(
          tableId: table.id,
          position: table.center,
          timeRemaining: 4.8,
        );
        _nextCatCooldown = 17.0 + _rng.nextDouble() * 8.0;
        _addBanner(
          Offset(table.center.dx, table.center.dy - 26),
          'Miyav! Tekir masada!',
          const Color(0xFFFDBA74),
          0.95,
        );
      }
    }

    // 2. Muhtar Ziyareti
    _nextMuhtarCooldown -= dt;
    if (_nextMuhtarCooldown <= 0) {
      final hasMuhtarAlready = _tables.any(
        (t) => t.seats.any(
          (s) =>
              s.status == SeatStatus.drinking && (s.uncle?.isMuhtar ?? false),
        ),
      );
      if (!hasMuhtarAlready) {
        final emptySeats = _tables
            .expand((t) => t.seats)
            .where((s) => s.status == SeatStatus.empty)
            .toList();
        if (emptySeats.isNotEmpty) {
          final seat = emptySeats[_rng.nextInt(emptySeats.length)];
          seat.status = SeatStatus.drinking;
          seat.uncle = UncleCatalog.muhtar;
          seat.hasEmptyGlass = false;
          seat.teaMax = UncleCatalog.muhtar.teaDurationSeconds;
          seat.teaLeft = seat.teaMax;
          seat.stateTimer = 0.0;
          seat.warnedUrgent = false;
          seat.newspaperWarningTimer = 0.0;
          seat.newspaperBlockTimer = 0.0;
          seat.speech = 'Selamün aleyküm!';
          seat.speechTimer = 1.8;
          _addBanner(
            const Offset(GameViewModel.worldWidth / 2, 148),
            'MUHTAR GELDİ! (+300 VIP)',
            const Color(0xFFFEF08A),
            1.1,
          );
          _nextMuhtarCooldown = 26.0 + _rng.nextDouble() * 10.0;
        } else {
          _nextMuhtarCooldown = 5.0;
        }
      } else {
        _nextMuhtarCooldown = 12.0;
      }
    }
  }

  void _initCayciForLevel() {
    _cayciWaypoints.clear();
    // Masaların etrafından ve aralarından geçen doğal kıraathane koridor noktaları
    const candidates = <Offset>[
      Offset(66, 148),
      Offset(332, 152),
      Offset(346, 305),
      Offset(195, 315),
      Offset(44, 305),
      Offset(44, 520),
      Offset(195, 535),
      Offset(346, 520),
    ];
    for (final pt in candidates) {
      final hitsTable = _tables.any(
        (t) =>
            (pt.dx - t.center.dx).abs() < t.width / 2 + 12 &&
            (pt.dy - t.center.dy).abs() < t.height / 2 + 12,
      );
      if (!hitsTable) {
        _cayciWaypoints.add(pt);
      }
    }
    if (_cayciWaypoints.isEmpty) {
      _cayciWaypoints.addAll(const [Offset(44, 150), Offset(346, 520)]);
    }
    _cayciWaypointIndex = 1 % _cayciWaypoints.length;
    _cayci = CayciCharacter(
      position: GameViewModel.cayOcagiPoint,
      targetPosition: _cayciWaypoints[_cayciWaypointIndex],
    );
  }

  void _updateCayci(double dt) {
    if (_cayci.hitCooldown > 0) {
      _cayci.hitCooldown = max(0.0, _cayci.hitCooldown - dt);
    }
    if (_cayci.speechTimer > 0) {
      _cayci.speechTimer = max(0.0, _cayci.speechTimer - dt);
    }

    // Hedef boş bardak artık temizlendiyse hedefi sıfırla
    if (_cayci.targetEmptySeat != null &&
        !_cayci.targetEmptySeat!.hasEmptyGlass) {
      _cayci.targetEmptySeat = null;
    }

    // 2 simit topladıysa doğrudan oyuncuya sıcak çay teslim etmeye koşar!
    if (_cayci.deliveringTeaToPlayer) {
      _cayci.targetPosition = GameViewModel.playerTeaDropPoint;
    } else if (_cayci.targetEmptySeat == null && !_cayci.returningToCounter) {
      final nearestEmpty = _findNearestEmptyGlassSeat(_cayci.position);
      if (nearestEmpty != null) {
        _cayci.targetEmptySeat = nearestEmpty;
        _cayci.targetPosition = _emptyGlassPickupPoint(nearestEmpty);
      } else if (_cayci.carriedEmptyGlasses >= 3) {
        _cayci.returningToCounter = true;
        _cayci.targetPosition = GameViewModel.cayOcagiPoint;
      }
    }

    final delta = _cayci.targetPosition - _cayci.position;
    final dist = delta.distance;
    final moveSpeed = _cayci.deliveringTeaToPlayer
        ? _cayci.speed * 1.85
        : _cayci.speed;
    if (dist > 3.0) {
      final step = min(dist, moveSpeed * dt);
      _cayci.position = _cayci.position + (delta / dist) * step;
      if (delta.dx.abs() > 1.0) {
        _cayci.facingX = delta.dx >= 0 ? 1.0 : -1.0;
      }
      _cayci.walkPhase += dt * (_cayci.deliveringTeaToPlayer ? 13.0 : 8.5);
    } else {
      // Hedefe ulaştı!
      if (_cayci.deliveringTeaToPlayer) {
        _cayci.deliveringTeaToPlayer = false;
        _cayci.hitCooldown = 0.0;
        if (_lives < GameViewModel.maxLivesWithBonus) {
          _lives++;
        }
        _cayci.speech = 'Afiyet olsun! +1 Hak';
        _cayci.speechTimer = 1.8;
        _spawnSesameBurst(
          Offset(GameViewModel.playerPos.dx, GameViewModel.playerPos.dy - 24),
          20,
          golden: true,
        );
        _addBanner(
          Offset(GameViewModel.playerPos.dx, GameViewModel.playerPos.dy - 46),
          '+1 HAK! TAZE ÇAY GELDİ ☕',
          const Color(0xFF4ADE80),
          1.2,
        );
        if (enableHaptics) {
          HapticFeedback.mediumImpact();
        }
        _cayciWaypointIndex =
            (_cayciWaypointIndex + 1) % _cayciWaypoints.length;
        _cayci.targetPosition = _cayciWaypoints[_cayciWaypointIndex];
      } else if (_cayci.targetEmptySeat != null) {
        final seat = _cayci.targetEmptySeat!;
        if (seat.hasEmptyGlass) {
          seat.hasEmptyGlass = false;
          _cayci.carriedEmptyGlasses++;
          _cayci.totalCollectedGlasses++;
          _sfxPlayer?.playGlassClink();
          _spawnSesameBurst(seat.teaOffset, 6, golden: false);
        }
        _cayci.targetEmptySeat = null;
      } else if (_cayci.returningToCounter) {
        _cayci.carriedEmptyGlasses = 0;
        _cayci.returningToCounter = false;
      } else {
        // Sıradaki koridor noktasına geç
        _cayciWaypointIndex =
            (_cayciWaypointIndex + 1) % _cayciWaypoints.length;
        _cayci.targetPosition = _cayciWaypoints[_cayciWaypointIndex];
      }
    }
  }

  SeatInstance? _findNearestEmptyGlassSeat(Offset from) {
    SeatInstance? best;
    var bestDist = double.infinity;
    for (final table in _tables) {
      for (final seat in table.seats) {
        if (!seat.hasEmptyGlass) continue;
        final d = (seat.teaOffset - from).distance;
        if (d < bestDist) {
          bestDist = d;
          best = seat;
        }
      }
    }
    return best;
  }

  Offset _emptyGlassPickupPoint(SeatInstance seat) {
    final table = _tables[seat.tableId];
    // Çaycı masanın kenarına yanaşır
    final away = seat.teaOffset - table.center;
    final dir = away.distance > 1 ? away / away.distance : const Offset(1, 0);
    final pt = seat.teaOffset + dir * 24.0;
    return Offset(
      pt.dx.clamp(34.0, GameViewModel.worldWidth - 34.0),
      pt.dy.clamp(132.0, 548.0),
    );
  }

  void _scheduleRandomFanGusts() {
    _scheduledGusts.clear();
    // İlk 3 bölümde pervane esintisi olmaz.
    if (level.levelNumber <= 3) return;
    final total = level.shiftDurationSeconds;
    // 1. esinti: vardiyanın ilk yarısında rastgele (6 sn .. %42)
    final firstMin = 6.0;
    final firstMax = max(firstMin + 2.0, total * 0.42);
    final t1 = firstMin + _rng.nextDouble() * (firstMax - firstMin);

    // 2. esinti: ilk esintiden sonra vardiyanın ikinci yarısında rastgele (%55 .. bitişten 6.5 sn önce)
    final secondMin = max(
      t1 + GameViewModel.gustDurationSeconds + 3.5,
      total * 0.55,
    );
    final secondMax = max(secondMin + 2.0, total - 6.5);
    final t2 = secondMin + _rng.nextDouble() * (secondMax - secondMin);

    final firstDir = _rng.nextBool() ? 1 : -1;
    final secondDir = _rng.nextBool() ? 1 : -1;

    _scheduledGusts.addAll([
      ScheduledFanGust(triggerAtElapsed: t1, direction: firstDir),
      ScheduledFanGust(triggerAtElapsed: t2, direction: secondDir),
    ]);
  }

  void _spawnSesameBurst(Offset center, int count, {required bool golden}) {
    for (var i = 0; i < count; i++) {
      final ang = _rng.nextDouble() * pi * 2;
      final spd = 35 + _rng.nextDouble() * 95;
      _particles.add(
        SesameParticle(
          position: center,
          velocity: Offset(cos(ang) * spd, sin(ang) * spd - 20),
          life: 0.45 + _rng.nextDouble() * 0.35,
          maxLife: 0.8,
          size: golden
              ? 2.4 + _rng.nextDouble() * 2.2
              : 1.7 + _rng.nextDouble() * 1.6,
          color: golden
              ? (_rng.nextBool()
                    ? const Color(0xFFFDE68A)
                    : const Color(0xFFF59E0B))
              : (_rng.nextBool()
                    ? const Color(0xFFF3E5AB)
                    : const Color(0xFFC68B59)),
        ),
      );
    }
  }

  void _addBanner(Offset pos, String text, Color color, double scale) {
    _banners.add(
      FloatingBanner(position: pos, text: text, color: color, scale: scale),
    );
  }
}
