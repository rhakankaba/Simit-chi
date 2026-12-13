# Simit-chi — Yarı Gerçekçi Sprite Klasörü

Bu klasöre koyacağınız şeffaf PNG dosyaları uygulama açılışında `SpriteCache.instance.preloadAll()` ile belleğe alınır ve `KiraathanePainter` içinde `canvas.drawImageRect` ile otomatik çizilir. Henüz eklenmemiş dosyalar mevcut vektör çizimiyle sorunsuz çalışmaya devam eder.

## Klasör Yapısı
- `characters/` — 256×256 şeffaf PNG:
  - `{hayri|sukru|kemal|riza|muhtar}_{front|back|side}_{drinking|impatient|happy|sad}.png` (`east` yönü `side` görselini otomatik aynalar)
  - `simitci_player.png`
  - `cayci_walk_0.png` .. `cayci_walk_3.png`
- `objects/` — 128×128 .. 320×272 şeffaf PNG:
  - `table_single.png`, `table_double_wide.png`, `table_double_tall.png`, `table_quad.png`
  - `chair_top.png`, `chair_side.png`
  - `tea_full.png`, `tea_half.png`, `tea_empty.png`, `plate_empty.png`
  - `simit_normal.png`, `simit_golden.png`
  - `tray_wood.png`, `tray_copper.png`, `tray_gold.png`
  - `tavla_dice.png`, `okey_tiles.png`, `newspaper_open.png`
  - `copper_semaver.png`, `ceiling_fan.png`, `winter_stove.png`, `cat_table.png`
- `env/` — Zemin ve duvar dokuları:
  - `floor_tile.png` (256×256 kesintisiz karo zemin)
  - `wall_lambri.png` (780×216 lambrili duvar)
