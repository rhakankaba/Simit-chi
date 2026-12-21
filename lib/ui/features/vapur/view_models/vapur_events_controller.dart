part of 'vapur_view_model.dart';

/// Vapur olayları: Rakip Çift, Olta, Sis/Köprü, Karşı Vapur, güverte karakterleri, yunuslar ve dost martı.
extension VapurEventsController on VapurViewModel {
  void _updateRivalCouple(double dt) {
    if (!level.hasRivalCouple) return;

    switch (_rivalCouple.phase) {
      case RivalCouplePhase.idle:
      case RivalCouplePhase.cooldown:
        _coupleCooldown -= dt;
        // Olta aktifken, son 3 sn içinde engel bittiyse veya zaten 2 engel varsa çift devreye girmez!
        final hazardClear =
            _activeRod == null &&
            activeHazardCount < VapurViewModel.maxConcurrentHazards &&
            (_elapsedTime - _lastHazardEndElapsed) >=
                VapurViewModel.minHazardGapSeconds;
        if (_coupleCooldown <= 0 && hazardClear) {
          final candidate = _pickHazardCandidateSeagull();
          if (candidate != null) {
            candidate.targetedByCouple = true;
            _rivalCouple.targetSeagullId = candidate.id;
            _rivalCouple.phase = RivalCouplePhase.preparing;
            _rivalCouple.timer = _rivalCouple.prepareDuration;
            _rivalCouple.windupProgress = 0.0;
            _rivalCouple.speech = 'Bak aşkım şuna atalım!';
            _rivalCouple.speechTimer = 1.5;
            if (_enableMechanicTutorials && !_coupleTutorialSeen) {
              _coupleTutorialSeen = true;
              _activeMechanicTutorial = VapurMechanicTutorial.rivalCouple;
              _isCharging = false;
              _chargeValue = 0.0;
            }
          } else {
            _coupleCooldown = 2.0;
          }
        }
      case RivalCouplePhase.preparing:
        final target = _findSeagullById(_rivalCouple.targetSeagullId);
        if (target == null || target.status != SeagullStatus.flying) {
          _cancelRivalCoupleAttack();
          return;
        }
        _rivalCouple.timer -= dt;
        _rivalCouple.windupProgress =
            (1.0 - _rivalCouple.timer / _rivalCouple.prepareDuration).clamp(
              0.0,
              1.0,
            );
        if (_rivalCouple.timer <= 0) {
          _rivalCouple.phase = RivalCouplePhase.throwing;
          _simits.add(
            VapurFlyingSimit(
              start: Offset(
                _rivalCouple.position.dx - 8,
                _rivalCouple.position.dy - 14,
              ),
              target: target.position,
              duration: 0.72,
              peakZ: 74.0,
              rotationSpeed: -9.0,
              windDriftX: 0.0,
              fromRivalCouple: true,
              rivalTargetSeagullId: target.id,
            ),
          );
        }
      case RivalCouplePhase.throwing:
        // Güvenlik: çiftin simidi herhangi bir sebeple listeden silindiyse kilitlenme olmasın.
        if (!_simits.any((s) => s.fromRivalCouple)) {
          _cancelRivalCoupleAttack();
        }
        break;
    }
  }

  void _cancelRivalCoupleAttack() {
    final prev = _findSeagullById(_rivalCouple.targetSeagullId);
    if (prev != null) prev.targetedByCouple = false;
    _simits.removeWhere((s) => s.fromRivalCouple);
    _rivalCouple.phase = RivalCouplePhase.cooldown;
    _rivalCouple.targetSeagullId = null;
    _rivalCouple.windupProgress = 0.0;
    _lastHazardEndElapsed = _elapsedTime;
    _coupleCooldown = level.coupleIntervalSeconds;
  }

  void _updateFishingRod(double dt) {
    if (!level.hasFishingRod) return;

    if (_activeRod == null) {
      _rodCooldown -= dt;
      final coupleBusy =
          _rivalCouple.phase == RivalCouplePhase.preparing ||
          _rivalCouple.phase == RivalCouplePhase.throwing;
      final hazardClear =
          !coupleBusy &&
          activeHazardCount < VapurViewModel.maxConcurrentHazards &&
          (_elapsedTime - _lastHazardEndElapsed) >=
              VapurViewModel.minHazardGapSeconds;
      if (_rodCooldown <= 0 && hazardClear) {
        final candidate = _pickHazardCandidateSeagull();
        if (candidate != null) {
          candidate.targetedByRod = true;
          _activeRod = FishingRodEvent(
            fromRight: _rng.nextBool(),
            targetSeagullId: candidate.id,
            warningRemaining: VapurViewModel.rodWarningSeconds,
          );
          _audioPlayer?.playFishingReel();
          _showTopNotice(
            'OLTA UYARISI! 1,5 sn içinde simit at!',
            const Color(0xFFFBBF24),
            duration: 1.8,
          );
          if (_enableMechanicTutorials && !_rodTutorialSeen) {
            _rodTutorialSeen = true;
            _activeMechanicTutorial = VapurMechanicTutorial.fishingRod;
            _isCharging = false;
            _chargeValue = 0.0;
          }
        } else {
          _rodCooldown = 2.0;
        }
      }
      return;
    }

    final rod = _activeRod!;
    final target = _findSeagullById(rod.targetSeagullId);
    if (rod.phase == FishingRodPhase.warning) {
      if (target == null || target.status != SeagullStatus.flying) {
        _activeRod = null;
        _lastHazardEndElapsed = _elapsedTime;
        _rodCooldown = level.rodIntervalSeconds;
        return;
      }
      rod.warningRemaining -= dt;
      if (rod.warningRemaining <= 0) {
        // Yetişemedik: çizgi film tarzında olta martıyı ekrandan çeker!
        rod.phase = FishingRodPhase.pulling;
        rod.pullProgress = 0.0;
        target.status = SeagullStatus.hooked;
        target.targetedByRod = false;
        _audioPlayer?.playFishingReel();
        _loseLife(
          const Offset(SharedThrowMechanics.worldWidth / 2, 180),
          'Acemi bir balıkçı martı yakaladı!',
        );
      }
    } else {
      rod.pullProgress += dt / 0.75;
      if (target != null) {
        final exitX = rod.fromRight
            ? SharedThrowMechanics.worldWidth + 40
            : -40.0;
        target.position = Offset(
          target.position.dx + (exitX - target.position.dx) * (dt * 4.2),
          target.position.dy - 14 * dt,
        );
      }
      if (rod.pullProgress >= 1.0) {
        _seagulls.removeWhere((g) => g.id == rod.targetSeagullId);
        _activeRod = null;
        _lastHazardEndElapsed = _elapsedTime;
        _rodCooldown = level.rodIntervalSeconds;
      }
    }
  }

  void _updateVisibilityHazard(double dt) {
    if (!level.hasVisibilityHazard) return;
    if (_activeVisibilityHazard != null) {
      _activeVisibilityHazard!.elapsed += dt;
      if (_activeVisibilityHazard!.isFinished) {
        _activeVisibilityHazard = null;
        _visibilityCooldown = 14.0 + _rng.nextDouble() * 5.0;
      }
      return;
    }

    _visibilityCooldown -= dt;
    if (_visibilityCooldown <= 0 &&
        activeHazardCount < VapurViewModel.maxConcurrentHazards) {
      final type = _rng.nextBool()
          ? VisibilityHazardType.fog
          : VisibilityHazardType.bridgeShadow;
      _activeVisibilityHazard = VisibilityHazardEvent(
        type: type,
        duration: 5.0,
      );
      _showTopNotice(
        type == VisibilityHazardType.fog
            ? 'BOĞAZ SİSİ — Görüş azaldı!'
            : 'KÖPRÜ GÖLGESİ — Dikkat!',
        const Color(0xFFCBD5E1),
        duration: 2.3,
      );
    }
  }

  void _updatePassingFerry(double dt) {
    if (!level.hasPassingFerry) return;
    if (_activePassingFerry != null) {
      _activePassingFerry!.elapsed += dt;
      if (_activePassingFerry!.isFinished) {
        _activePassingFerry = null;
        _passingFerryCooldown = 15.0 + _rng.nextDouble() * 5.0;
      }
      return;
    }

    _passingFerryCooldown -= dt;
    if (_passingFerryCooldown <= 0 &&
        activeHazardCount < VapurViewModel.maxConcurrentHazards) {
      _activePassingFerry = PassingFerryEvent(
        fromRight: _rng.nextBool(),
        hornPlayed: true,
      );
      _audioPlayer?.playFerryHorn();
      _showTopNotice(
        'KARŞIDAN VAPUR! Dalga geliyor',
        const Color(0xFF38BDF8),
        duration: 2.4,
      );
    }
  }

  void _feedCuriousChild(CuriousChildEvent child) {
    child.fed = true;
    child.happyTimer = 1.6;
    _childFedCount++;
    _score += VapurViewModel.childFeedBonus;
    _spawnBurst(child.position, 14, golden: true);
    _addBanner(
      Offset(child.position.dx + 16, child.position.dy - 26),
      'Teşekkürler abi! +${VapurViewModel.childFeedBonus}',
      const Color(0xFF86EFAC),
      1.0,
    );
    if (enableHaptics) {
      HapticFeedback.lightImpact();
    }
  }

  void _updateDeckCayci(double dt) {
    if (!level.hasDeckCayci) return;
    if (_activeDeckCayci != null) {
      _activeDeckCayci!.elapsed += dt;
      if (_activeDeckCayci!.isFinished) {
        _activeDeckCayci = null;
        _deckCayciCooldown = 13.0 + _rng.nextDouble() * 5.0;
      }
      return;
    }

    _deckCayciCooldown -= dt;
    if (_deckCayciCooldown <= 0 &&
        activeHazardCount < VapurViewModel.maxConcurrentHazards) {
      _activeDeckCayci = DeckCayciEvent(fromRight: _rng.nextBool());
      final cayciLine =
          VapurAudioService.deckCayciLines[_rng.nextInt(
            VapurAudioService.deckCayciLines.length,
          )];
      _audioPlayer?.playDeckCayci(cayciLine.assetPath);
      _showTopNotice(cayciLine.text, const Color(0xFFFDE68A), duration: 2.2);
    }
  }

  void _updateCuriousChild(double dt) {
    if (!level.hasCuriousChild) return;
    if (_activeCuriousChild != null) {
      final child = _activeCuriousChild!;
      if (child.fed) {
        child.happyTimer -= dt;
      } else {
        child.elapsed += dt;
      }
      if (child.isFinished) {
        // Vermezsek hiçbir ceza yok, çocuk sakince gider.
        _activeCuriousChild = null;
        _curiousChildCooldown = 14.0 + _rng.nextDouble() * 6.0;
      }
      return;
    }

    _curiousChildCooldown -= dt;
    if (_curiousChildCooldown <= 0) {
      _activeCuriousChild = CuriousChildEvent();
    }
  }

  void _updateDeckMusician(double dt) {
    if (!level.hasDeckMusician) return;
    if (_activeDeckMusician != null) {
      _activeDeckMusician!.elapsed += dt;
      if (_activeDeckMusician!.isFinished) {
        _activeDeckMusician = null;
        _deckMusicianCooldown = 16.0 + _rng.nextDouble() * 6.0;
      }
      return;
    }

    if (_isBonusRush) return;
    _deckMusicianCooldown -= dt;
    if (_deckMusicianCooldown <= 0) {
      _activeDeckMusician = DeckMusicianEvent();
      _audioPlayer?.playMusicianRiff();
      _showTopNotice(
        '♪ SOKAK MÜZİSYENİ — Seri puanı +%35!',
        const Color(0xFFA7F3D0),
        duration: 2.4,
      );
    }
  }

  void _updateDeckCat(double dt) {
    if (!level.hasDeckCat) return;
    if (_activeDeckCat != null) {
      final cat = _activeDeckCat!;
      cat.walkPhase += dt * 10.0;
      if (cat.phase == DeckCatPhase.approaching) {
        final delta = cat.targetTrayPos - cat.position;
        final dist = delta.distance;
        const speed = 36.0;
        if (dist <= 16.0) {
          cat.phase = DeckCatPhase.snatched;
          cat.exitTimer = 0.75;
          if (_tray.stealOne()) {
            _audioPlayer?.playCatMeow();
            _addBanner(
              Offset(cat.position.dx + 44, cat.position.dy - 26),
              'Tekir 1 simit kaptı!',
              const Color(0xFFFCA5A5),
              0.95,
            );
          }
        } else {
          final step = min(dist, speed * dt);
          cat.position = cat.position + (delta / dist) * step;
        }
      } else {
        cat.exitTimer -= dt;
        // Kovalanınca veya kapınca sağa doğru zıplayarak uzaklaşır
        cat.position = Offset(
          cat.position.dx + 120 * dt,
          cat.position.dy - 12 * dt,
        );
      }

      if (cat.isFinished) {
        _activeDeckCat = null;
        _deckCatCooldown = 15.0 + _rng.nextDouble() * 6.0;
      }
      return;
    }

    _deckCatCooldown -= dt;
    if (_deckCatCooldown <= 0) {
      _activeDeckCat = DeckCatEvent(
        position: const Offset(270, 646),
        targetTrayPos: const Offset(92, 646),
      );
      _audioPlayer?.playCatMeow();
      _showTopNotice(
        'GÜVERTE KEDİSİ! Tepsiye gelmeden dokun kovala',
        const Color(0xFFFDBA74),
        duration: 2.3,
      );
    }
  }

  VapurPassengerLine _drawNextPassengerLine() {
    if (_passengerBag.isEmpty) {
      _passengerBag.addAll(VapurAudioService.passengerLines);
      _passengerBag.shuffle(_rng);
    }
    // Seslerin belirgin farklılaşması için bir öncekiyle farklı cinsiyet/ton grubuna öncelik ver.
    int chosenIndex = _passengerBag.length - 1;
    if (_lastPassengerVoiceGroup != null) {
      final altIdx = _passengerBag.lastIndexWhere(
        (l) =>
            l.voiceGroup != _lastPassengerVoiceGroup &&
            l.assetPath != _lastPassengerAsset,
      );
      if (altIdx != -1) {
        chosenIndex = altIdx;
      } else if (_passengerBag[chosenIndex].assetPath == _lastPassengerAsset &&
          _passengerBag.length > 1) {
        chosenIndex = _passengerBag.length - 2;
      }
    }
    final picked = _passengerBag.removeAt(chosenIndex);
    _lastPassengerAsset = picked.assetPath;
    _lastPassengerVoiceGroup = picked.voiceGroup;
    return picked;
  }

  void _updateAdvisorUncle(double dt) {
    if (!level.hasAdvisorUncle) return;
    if (_advisorUncle.tipTimer > 0) {
      _advisorUncle.tipTimer = max(0.0, _advisorUncle.tipTimer - dt);
    }
    _advisorCooldown -= dt;
    if (_advisorCooldown <= 0 && _passengerSpeechTimer <= 0) {
      _advisorCooldown = 10.5 + _rng.nextDouble() * 4.5;
      var line = computeContextualAdvisorLine();
      // Aynı dayı repliği üst üste gelmesin diye alternatif cümlelerden birini seç
      if (line.assetPath == _lastAdvisorAsset) {
        if (line.assetPath == VapurAudioService.advisorFar.assetPath) {
          line = VapurAudioService.advisorFarAlt;
        } else {
          final alts = VapurAudioService.advisorGoodVariants
              .where((v) => v.assetPath != _lastAdvisorAsset)
              .toList();
          if (alts.isNotEmpty) {
            line = alts[_rng.nextInt(alts.length)];
          }
        }
      }
      _lastAdvisorAsset = line.assetPath;
      _advisorUncle.tip = line.text;
      _advisorUncle.tipTimer = 2.9;
      _audioPlayer?.playAdvisorTip(line.assetPath);
    }
  }

  /// Akıl veren dayının sahnedeki güncel duruma uygun metin + ses repliğini seçer.
  VapurAdvisorLine computeContextualAdvisorLine() {
    if (_activeDeckCat != null &&
        _activeDeckCat!.phase == DeckCatPhase.approaching) {
      return VapurAudioService.advisorCat;
    }
    if (_activeRod != null && _activeRod!.phase == FishingRodPhase.warning) {
      return VapurAudioService.advisorRod;
    }
    if (_rivalCouple.phase == RivalCouplePhase.preparing) {
      return VapurAudioService.advisorCouple;
    }
    if (_activeDeckCayci != null) {
      return VapurAudioService.advisorCayci;
    }
    if (_seagulls.any(
      (g) =>
          g.status == SeagullStatus.flying &&
          g.archetype.type == SeagullType.hirsiz,
    )) {
      return VapurAudioService.advisorThief;
    }
    if (currentWindX.abs() >= 16.0) {
      return currentWindX > 0
          ? VapurAudioService.advisorWindRight
          : VapurAudioService.advisorWindLeft;
    }
    // En sabırsız martıya göre yön/mesafe ipucu
    SeagullInstance? urgent;
    for (final g in _seagulls) {
      if (g.status != SeagullStatus.flying) continue;
      if (urgent == null || g.patienceRatio < urgent.patienceRatio) {
        urgent = g;
      }
    }
    if (urgent != null) {
      if (urgent.position.dx < 140) return VapurAudioService.advisorLeft;
      if (urgent.position.dx > 250) return VapurAudioService.advisorRight;
      if (urgent.position.dy < 250) {
        return _lastAdvisorAsset == VapurAudioService.advisorFar.assetPath
            ? VapurAudioService.advisorFarAlt
            : VapurAudioService.advisorFar;
      }
    }
    return VapurAudioService.advisorGoodVariants[_rng.nextInt(
      VapurAudioService.advisorGoodVariants.length,
    )];
  }

  /// Akıl veren amcanın sahnedeki güncel duruma uygun taktiksel ipucunu seçer.
  String computeContextualAdvisorTip() => computeContextualAdvisorLine().text;

  Future<void> _loadCompanionFromAlbum() async {
    final album = await _progressRepository?.loadSeagullAlbum();
    if (_disposed || album == null || !album.hasNamedCompanion) return;
    _loadedCompanionName = album.companionName;
    _loadedCompanionType = album.favoriteType ?? SeagullType.acemi;
    _companion ??= NamedCompanionState(
      name: _loadedCompanionName!,
      type: _loadedCompanionType,
    );
    notifyListeners();
  }

  /// Aşama 4: İsimli dost martı oyuncuyu takip eder; bölüm başına en fazla 1 kez
  /// oltadan kurtarır ya da +150 bonus getirir.
  void _updateNamedCompanion(double dt, double shiftProgress) {
    final comp = _companion;
    if (comp == null) return;

    if (comp.actionTimer > 0) {
      comp.actionTimer = max(0.0, comp.actionTimer - dt);
    }

    // Vapur kıçının yanında yumuşak takip süzülüşü
    final targetPos = Offset(
      306.0 + sin(_elapsedTime * 1.7) * 18.0,
      494.0 + cos(_elapsedTime * 2.1) * 9.0,
    );
    comp.position = Offset.lerp(comp.position, targetPos, min(1.0, dt * 4.0))!;

    if (comp.helpedThisLevel) return;

    // 1. Öncelik: Olta uyarısı son ana geldiyse martıyı oltadan kurtarır!
    final rod = _activeRod;
    if (rod != null &&
        rod.phase == FishingRodPhase.warning &&
        rod.warningRemaining <= 0.25) {
      final victim = _findSeagullById(rod.targetSeagullId);
      if (victim != null) {
        victim.targetedByRod = false;
        comp.position = Offset(
          victim.position.dx + 18,
          victim.position.dy - 14,
        );
      }
      _activeRod = null;
      _lastHazardEndElapsed = _elapsedTime;
      _rodCooldown = level.rodIntervalSeconds;
      comp.helpedThisLevel = true;
      comp.actionTimer = 2.6;
      comp.actionLabel = 'Oltadan kurtardı!';
      _companionHelpsCount++;
      _rodRescuesCount++;
      _audioPlayer?.playSeagull();
      _spawnBurst(comp.position, 14, golden: true);
      _showTopNotice(
        '${comp.name} martıyı oltadan kurtardı!',
        const Color(0xFF86EFAC),
        duration: 2.6,
      );
      return;
    }

    // 2. Olta kurtarması gerekmediyse vardiya %65'te bonus getirir!
    if (!_isBonusRush && shiftProgress >= 0.65) {
      comp.helpedThisLevel = true;
      comp.actionTimer = 2.6;
      comp.actionLabel = '+${VapurViewModel.companionBonusPoints} Bonus!';
      _companionHelpsCount++;
      _score += VapurViewModel.companionBonusPoints;
      _audioPlayer?.playSeagull();
      _spawnBurst(comp.position, 16, golden: true);
      _showTopNotice(
        '${comp.name} sana +${VapurViewModel.companionBonusPoints} bonus getirdi!',
        const Color(0xFFFDE047),
        duration: 2.6,
      );
    }
  }

  void _updateWaterSimits(double dt) {
    for (var i = _waterSimits.length - 1; i >= 0; i--) {
      final ws = _waterSimits[i];
      ws.age += dt;
      if (!ws.snatched && ws.age >= 1.65) {
        ws.snatched = true;
        _spawnBurst(ws.position, 6, golden: false);
      }
      if (ws.age >= ws.maxAge) {
        _waterSimits.removeAt(i);
      }
    }
  }

  void _updateDolphins(double dt) {
    for (var i = _dolphins.length - 1; i >= 0; i--) {
      final d = _dolphins[i];
      d.elapsed += dt;
      if (d.isFinished) {
        _dolphins.removeAt(i);
      }
    }
    _dolphinCooldown -= dt;
    if (_dolphinCooldown <= 0 && _dolphins.isEmpty) {
      _dolphinCooldown = 13.5 + _rng.nextDouble() * 6.0;
      final movingRight = _rng.nextBool();
      final baseX = movingRight
          ? 70.0 + _rng.nextDouble() * 120.0
          : 200.0 + _rng.nextDouble() * 120.0;
      final baseY = 230.0 + _rng.nextDouble() * 120.0;
      _dolphins.add(
        DolphinJumpEvent(startX: baseX, baseY: baseY, movingRight: movingRight),
      );
      // Bazen 2. yunus hafif gecikmeli eşlik eder
      if (_rng.nextBool()) {
        _dolphins.add(
          DolphinJumpEvent(
            startX: baseX + (movingRight ? -24.0 : 24.0),
            baseY: baseY + 14.0,
            movingRight: movingRight,
            elapsed: -0.25,
          ),
        );
      }
    }
  }

  void _startBonusRush() {
    _isBonusRush = true;
    _bonusRushRemaining = VapurViewModel.bonusRushDurationSeconds;
    // Bonus turda tüm engeller temizlenir; hak kaybı olmaz!
    _cancelRivalCoupleAttack();
    _activeRod = null;
    _activeVisibilityHazard = null;
    _activePassingFerry = null;
    _activeDeckCayci = null;
    _activeDeckCat = null;
    for (final g in _seagulls) {
      g.targetedByCouple = false;
      g.targetedByRod = false;
    }
    _tray.reset();
    _audioPlayer?.playFerryHorn();
    _showTopNotice(
      'MARTI AKINI! 8 sn bonus — Hak kaybı yok!',
      const Color(0xFFFDE047),
      duration: 3.2,
    );
    // Hemen 2 ekstra martı gelsin
    if (activeFlyingCount < level.maxConcurrentSeagulls + 2) {
      _spawnSeagull();
      _spawnSeagull();
    }
  }
}
