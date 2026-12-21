part of 'game_view_model.dart';

/// Kıraathane simit isabet çözümlemesi, yıldız/görev kaydı ve bölüm sonu akışları.
extension GameSimitResolution on GameViewModel {
  /// Koltuk bazlı isabet kontrolü: en yakın aktif çay içen koltuğu döndürür.
  SeatInstance? findHitSeat(Offset landingPoint) {
    SeatInstance? bestSeat;
    var bestDistance = double.infinity;

    for (final table in _tables) {
      for (final seat in table.seats) {
        if (seat.status != SeatStatus.drinking) continue;
        final dCenter = (landingPoint - seat.seatCenter).distance;
        final dPlate = (landingPoint - seat.plateOffset).distance;
        final d = min(dCenter, dPlate);
        if (d <=
                seat.hitRadius *
                    SharedThrowMechanics.globalHitRadiusMultiplier &&
            d < bestDistance) {
          bestDistance = d;
          bestSeat = seat;
        }
      }
    }
    return bestSeat;
  }

  void _resolveSimitLanding(FlyingSimit simit) {
    final land = simit.landingPoint;
    final goldenMult = simit.isGolden ? 2 : 1;

    // 101 hesabı ödeyecek amcaya iniş anında çarpma (-1 Can!)
    final billUncle = _activeBillUncle;
    if (billUncle != null &&
        billUncle.phase == BillUnclePhase.crossing &&
        !billUncle.wasHit &&
        (land - billUncle.position).distance <= billUncle.hitRadius + 4.0) {
      _handleBillUncleHit(billUncle);
      return;
    }

    // 0. Masaya zıplayan kediye çarparsa kedi simidi patiler!
    if (_activeCat != null && (land - _activeCat!.position).distance <= 26.0) {
      _combo = 0;
      _missedCount++;
      _spawnSesameBurst(_activeCat!.position, 12, golden: false);
      _addBanner(
        Offset(_activeCat!.position.dx, _activeCat!.position.dy - 22),
        'Miyav! Kedi kaptı!',
        const Color(0xFFFDBA74),
        1.0,
      );
      _activeCat = null;
      return;
    }

    final hitSeat = findHitSeat(land);
    final dCayci = (land - _cayci.position).distance;
    final hitCayci =
        _cayci.canCatchSimit &&
        dCayci <=
            _cayci.hitRadius * SharedThrowMechanics.globalHitRadiusMultiplier;

    // Hareket halindeki çaycıya isabet ettiyse (veya masadan daha yakınsa): 2x PUAN + "ÇAYLAAAR!"
    if (hitCayci &&
        (hitSeat == null || dCayci <= (land - hitSeat.seatCenter).distance)) {
      _combo++;
      if (_combo > _bestCombo) _bestCombo = _combo;
      if (!_comboLifeBonusGranted &&
          _combo >= 5 &&
          _lives < GameViewModel.maxLivesWithBonus) {
        _comboLifeBonusGranted = true;
        _lives++;
        _addBanner(
          Offset(GameViewModel.playerPos.dx, GameViewModel.playerPos.dy - 54),
          '${_combo}x KOMBO! +1 ♥',
          const Color(0xFF4ADE80),
          1.2,
        );
      }
      _servedCount++;
      _cayciHitsCount++;
      if (simit.isGolden) _goldenServedCount++;

      final multiplier = 1.0 + min(_combo - 1, 4) * 0.25;
      final gained =
          (GameViewModel.cayciBasePoints * 2 * goldenMult * multiplier).round();
      _score += gained;

      final shout = _voicePlayer?.playCayciShout();
      _cayci.hitCooldown = 1.9;
      final canGrantBonusTea = level.levelNumber >= 5;
      if (canGrantBonusTea) {
        _cayci.simitsCaughtTowardsTea++;
      }

      if (canGrantBonusTea &&
          _cayci.simitsCaughtTowardsTea >= GameViewModel.simitsForBonusTea) {
        // 2. isabet (5. seviye ve sonrası): Çaycı hemen sana sıcak çay getirir ve +1 hak verir!
        _cayci.simitsCaughtTowardsTea = 0;
        _cayci.deliveringTeaToPlayer = true;
        _cayci.targetEmptySeat = null;
        _cayci.returningToCounter = false;
        _cayci.targetPosition = GameViewModel.playerTeaDropPoint;
        _cayci.speech = 'Sana çay geliyor!';
        _cayci.speechTimer = 2.4;
        _addBanner(
          Offset(_cayci.position.dx, _cayci.position.dy - 32),
          'ÇAYLAAAR! 2x +$gained · ÇAY GELİYOR!',
          const Color(0xFF4ADE80),
          1.15,
        );
      } else {
        _cayci.speech = shout?.text ?? 'ÇAYLAAAR!!';
        _cayci.speechTimer = 1.9;
        _addBanner(
          Offset(_cayci.position.dx, _cayci.position.dy - 30),
          canGrantBonusTea
              ? 'ÇAYLAAAR! 2x +$gained (${_cayci.simitsCaughtTowardsTea}/${GameViewModel.simitsForBonusTea} ☕)'
              : 'ÇAYLAAAR! 2x +$gained',
          const Color(0xFF38BDF8),
          1.15,
        );
      }

      _spawnSesameBurst(_cayci.position, 22, golden: true);
      _playerHappyTimer = 0.85;
      _playerSadTimer = 0.0;
      if (enableHaptics) {
        HapticFeedback.mediumImpact();
      }
      return;
    }

    if (hitSeat != null) {
      // Kemal Amca gazetesini kaldırdıysa simidi engeller!
      if (hitSeat.isBlockingWithNewspaper) {
        _combo = 0;
        _missedCount++;
        _playerSadTimer = 0.85;
        _playerHappyTimer = 0.0;
        final spokenMiss = _voicePlayer?.playRandomMiss();
        hitSeat.speech = spokenMiss?.text ?? 'Gazeteme geldi evlat!';
        hitSeat.speechTimer = 1.6;
        _spawnSesameBurst(hitSeat.plateOffset, 10, golden: false);
        _addBanner(
          Offset(hitSeat.seatCenter.dx, hitSeat.seatCenter.dy - 24),
          'Gazeteye çarptı!',
          const Color(0xFFFCA5A5),
          0.98,
        );
        return;
      }

      final table = _tables[hitSeat.tableId];
      _combo++;
      if (_combo > _bestCombo) _bestCombo = _combo;
      if (!_comboLifeBonusGranted &&
          _combo >= 5 &&
          _lives < GameViewModel.maxLivesWithBonus) {
        _comboLifeBonusGranted = true;
        _lives++;
        _addBanner(
          Offset(GameViewModel.playerPos.dx, GameViewModel.playerPos.dy - 54),
          '${_combo}x KOMBO! +1 ♥',
          const Color(0xFF4ADE80),
          1.2,
        );
      }
      _servedCount++;
      if (simit.isGolden) _goldenServedCount++;

      final isMuhtar = hitSeat.uncle?.isMuhtar ?? false;
      final lastSecond = hitSeat.teaRatio < 0.25;
      final multiplier = 1.0 + min(_combo - 1, 4) * 0.25;
      final basePts =
          (hitSeat.uncle!.basePoints +
              table.distanceBonus +
              (lastSecond ? 50 : 0)) *
          goldenMult;
      final gained = (basePts * multiplier).round();
      _score += gained;

      hitSeat.status = SeatStatus.happy;
      hitSeat.stateTimer = 1.65;
      hitSeat.hitPop = 1.0;
      hitSeat.newspaperWarningTimer = 0.0;
      hitSeat.newspaperBlockTimer = 0.0;
      _sfxPlayer?.playPlateHit();

      if (isMuhtar) {
        _muhtarServedCount++;
        // Muhtar'dan ikram: diğer içen tüm amcaların çayını %25 tazele!
        for (final t in _tables) {
          for (final s in t.seats) {
            if (!identical(s, hitSeat) && s.status == SeatStatus.drinking) {
              s.teaLeft = min(s.teaMax, s.teaLeft + s.teaMax * 0.25);
            }
          }
        }
        hitSeat.speech = 'Muhtar\'dan herkese çay!';
        hitSeat.speechTimer = 2.0;
      } else {
        final spoken = _voicePlayer?.playRandomHit();
        if (spoken != null) {
          hitSeat.speech = spoken.text;
        } else {
          final lines = hitSeat.uncle!.happyLines;
          hitSeat.speech = lines[_rng.nextInt(lines.length)];
        }
        hitSeat.speechTimer = 1.6;
      }

      _spawnSesameBurst(
        hitSeat.plateOffset,
        simit.isGolden ? 24 : 15,
        golden: true,
      );
      _playerHappyTimer = 0.85;
      _playerSadTimer = 0.0;
      final bannerText = isMuhtar
          ? 'MUHTAR İKRAMI! +$gained'
          : (simit.isGolden
                ? 'ALTIN SİMİT 2x! +$gained'
                : (lastSecond
                      ? 'SON ANDA! +$gained'
                      : (_combo >= 3
                            ? '${_combo}x SERİ! +$gained'
                            : '+$gained')));
      _addBanner(
        Offset(hitSeat.seatCenter.dx, hitSeat.seatCenter.dy - 22),
        bannerText,
        (isMuhtar || simit.isGolden)
            ? const Color(0xFFFEF08A)
            : (lastSecond ? const Color(0xFF86EFAC) : const Color(0xFFFDE68A)),
        (isMuhtar || simit.isGolden || _combo >= 3) ? 1.15 : 1.0,
      );
      if (enableHaptics) {
        HapticFeedback.mediumImpact();
      }
    } else {
      _combo = 0;
      _missedCount++;
      _playerSadTimer = 0.85;
      _playerHappyTimer = 0.0;
      final spokenMiss = _voicePlayer?.playRandomMiss();
      _spawnSesameBurst(land, 9, golden: false);

      // En yakın oturan amcanın konuşma baloncuğunda da sitem repliğini göster
      final nearestUncleSeat = _findNearestOccupiedSeat(land);
      if (spokenMiss != null && nearestUncleSeat != null) {
        nearestUncleSeat.speech = spokenMiss.text;
        nearestUncleSeat.speechTimer = 1.6;
      }

      _addBanner(
        Offset(land.dx, land.dy - 12),
        spokenMiss?.text ?? 'Iska!',
        const Color(0xFFFCA5A5),
        0.92,
      );
    }
  }

  SeatInstance? _findNearestOccupiedSeat(Offset point) {
    SeatInstance? nearest;
    var bestDist = double.infinity;
    for (final table in _tables) {
      for (final seat in table.seats) {
        if (seat.uncle == null) continue;
        final d = (seat.seatCenter - point).distance;
        if (d < bestDist) {
          bestDist = d;
          nearest = seat;
        }
      }
    }
    return nearest;
  }

  void _flushQuestAndServed({required bool completedShift}) {
    final servedQuestDelta = _servedCount - _reportedServedToQuest;
    final cayciDelta = _cayciHitsCount - _reportedCayciToQuest;
    final servedTotalDelta = _servedCount - _reportedServedToTotal;
    if (servedQuestDelta > 0) _reportedServedToQuest = _servedCount;
    if (cayciDelta > 0) _reportedCayciToQuest = _cayciHitsCount;
    if (servedTotalDelta > 0) {
      _reportedServedToTotal = _servedCount;
      _progressRepository?.recordServedSimits(servedTotalDelta);
    }
    _progressRepository?.recordDailyQuestProgress(
      servedDelta: servedQuestDelta > 0 ? servedQuestDelta : 0,
      cayciHitsDelta: cayciDelta > 0 ? cayciDelta : 0,
      bestCombo: _bestCombo,
      completedShift: completedShift,
    );
  }

  void _completeVictory() {
    _phase = GamePhase.won;
    _isCharging = false;
    _sfxPlayer?.stopAmbience();
    _voicePlayer?.stopAll();
    _earnedStars = _calculateStars();
    _progressRepository?.saveLevelResult(
      levelNumber: level.levelNumber,
      stars: _earnedStars,
      score: _score,
    );
    _flushQuestAndServed(completedShift: true);
    if (enableHaptics) {
      HapticFeedback.mediumImpact();
    }
    notifyListeners();
  }

  void _handleDefeat() {
    _phase = GamePhase.lost;
    _isCharging = false;
    _sfxPlayer?.stopAmbience();
    _voicePlayer?.stopAll();
    if (level.isEndless) {
      _progressRepository?.saveEndlessBestScore(_score);
    }
    _flushQuestAndServed(completedShift: false);
    notifyListeners();
  }

  int _calculateStars() {
    if (_lives >= GameViewModel.maxLives && _score >= level.threeStarScore) {
      return 3;
    }
    if (_lives >= 2 && _score >= level.twoStarScore) {
      return 2;
    }
    return 1;
  }
}
