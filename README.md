# ☕🥯 Simit-chi

Klasik Türk kıraathanesinden Kadıköy–Beşiktaş vapuruna, semt pazarından Türk hamamına, göl kenarı pikniğinden köy düğününe, bayram sabahından altın gününe, mahalle maçından asker uğurlamasına uzanan, dikey (9:16) tek elle oynanabilen **Flutter** arcade mobil oyunu (10 ana bölüm × 10 seviye = **100 seviye** + **Final**).
Basılı tutarak mesafeyi ayarla, sıcak susamlı simitleri vakit dolmadan hedeflere yetiştir!

## Mağaza Metinleri (App Store & Google Play)
- **Kısa Açıklama (≤80 karakter):** `10 Türk mekânında tek elle simit at: Kıraathane'den Asker Uğurlamasına!`
- **Uzun Açıklama Özeti:** Kıraathane, Kadıköy–Beşiktaş Vapuru, Semt Pazarı, Türk Hamamı, Göl Kenarı Pikniği, Köy Düğünü, Bayram Sabahı, Altın Günü, Mahalle Maçı ve **Asker Uğurlaması** olmak üzere 10 ana bölümde toplam 100 seviye ve özel Final seni bekliyor! Tek dokunuşla güç doldur, sıcak simitleri hedeflere ulaştır; sürpriz engelleri aş, ekstra can fırsatlarını yakala!

## Özellikler
- **10 Bölümlük Progresif Kampanya:** Her bölümde değişen masa düzeni; 1 kişiden 2, 3 ve 4 kişilik okey masalarına (koltuk bazlı nişan).
- **Sonsuz Mod:** Zamanla artan dalga zorluğu ve kalıcı yüksek skor kaydı.
- **Amca Davranışları & Özel Olaylar:**
  - *Kemal Amca* ön uyarıyla gazetesini kaldırıp simidi engelleyebilir.
  - *Hüptürükçü Hayri Amca* arada bir dikişte çayının önemli kısmını hüpürdetir.
  - *Gezen Çaycı* boş bardakları toplar; vurulunca **2x puan + "ÇAYLAAAR!!"** verir, 2. isabette sana sıcak çay getirip **+1 ekstra hak** tanır.
  - *Pervane Esintisi* (4. bölümden itibaren her bölümde 2 kez, 1,5 sn ön uyarılı), *Altın Simit (2x)*, *Masaya Zıplayan Kedi* ve *Muhtar Ziyareti*.
- **Yıldızlarla Açılan Kozmetik & Dekor:** Simitçi yeleği, tepsi ve kıraathane dekorları.
- **Günlük Görev & Skor Paylaşımı:** Her güne özel görev takibi ve tek dokunuşla skor paylaşımı.
- **Performans:** Sabit kıraathane arka planı (`ui.Picture`) ve `TextPainter` önbelleği, `RepaintBoundary` oyun alanı ve yalnızca değer değişince güncellenen `ValueNotifier<HudSnapshot>` üst bar.
- **2. Ana Bölüm — Kadıköy–Beşiktaş Vapuru (10 Bölüm):**
  - Toplam **15 yıldız** toplanınca açılır; ilerlemesi ayrı kaydedilir.
  - 5 martı türü (*Acemi*, *Obur*, *Hızlı*, *Hırsız*, *Reis* — 2 simit ister), hedef gölgeleri ve sabır çubukları.
  - **Rakip Çift:** Kalpli martıyı hedefler, hazırlanma hareketi vardır; çiftten önce beslerseniz bonus + *"Burda romantizme yer yok!"*.
  - **Olta:** Sağdan/soldan 1,5 sn ön uyarıyla gelir; zamanında simitle martıyı kurtarabilir, yetişemezseniz çizgi film tarzında çekilir (*"Acemi bir balıkçı martı yakaladı!"*).
  - Çift ve olta aynı anda çakışmaz (aralarında en az 3 sn boşluk) ve tüm engellerde aynı anda en fazla **2 engel** aktiftir.
  - **Oynanış & Güverte Detayları:** *Havada kaptı!* bonusu, suda yüzen ıskalanmış simit (ördek/balık görseli), Boğaz sisi / köprü gölgesi, karşıdan geçen vapur dalgası, 10 sn geniş isabetli Altın Simit, bölüm sonu 8 sn hak kayıpsız *Martı Akını*, güverte çaycısı (*"Tost, ayran, çay!"*), meraklı çocuk, sokak müzisyeni (+%35 seri), dokunarak kovalanan güverte kedisi ve duruma uygun ipucu veren akıl veren amca.
  - **Manzara & Ödüller:** Zıplayan yunuslar, kıyıda balık tutanlar, gün batımında yanan şehir ışıkları, isteğe bağlı Yağmurlu/Karlı özel bölümler, dalgalanan bayrak, çift can simidi, **Martı Albümü**, bölüm başına 1 kez yardım eden **İsimli Dost Martı** ve 3★ ile açılan değiştirilebilir **İstanbul Vapur Kartpostalları** (`assets/images/postcards/`).
- **3. Ana Bölüm — Semt Pazarı (10 Bölüm, 35 ★):** Tezgâh önü teyzeleri, aç pazarcılar, zabıta geçişi, sokak çocuğu, rüzgâr ve bonus pazar kedisi.
- **4. Ana Bölüm — Türk Hamamı (10 Bölüm, 60 ★):** 5 mermer kurna, havuz yüzücüleri, kaygan sabun, aşağı kaydırılan peştemal, *"DESTUR!"* diyen tellak ve +1 can veren Hamam Ağası.
- **5. Ana Bölüm — Göl Kenarı Pikniği (10 Bölüm, 80 ★):**
  - Ağaçlar arasında göl kıyısı, sağda atletli mangalcı enişte, solda örtü üzerinde sofra (teyze ve 4 ek misafir, toplam en fazla 5 kişi), arka planda açık bagajlı markasız sade kombi araç.
  - **Hareketli Hedefler:** Seviye 4'te hamakta sallanan çizgili pijamalı dayı, Seviye 6'da 2 ve Seviye 9'da 3 top oynayan çocuk.
  - **Engeller (çakışmasız):** Mangal dumanı/sisi (Seviye 3+), çocukların topuyla baş dönmesi (Seviye 6+), aşağı kaydırılan alçalan uçurtma (Seviye 7+).
  - **Bonus Gölde Karpuz (+1 Can):** Seviye 5+'da semaverci çocuğun göle bıraktığı karpuza simit isabet ettirerek +1 can (maks. 5 can; skor/yıldız sayacına eklenmez).
- **6. Ana Bölüm — Köy Düğünü (10 Bölüm, 105 ★):**
  - Sıcak köy akşamı taş döşeli avlu, ampul dizileri, çiçekli gelin-damat masası, sol üstte davulcu-zurnacı, sağ üstte buharlı keşkek kazanı ve aşçı, yanlarda sandalyeler (2 → 4 → 6 davetli) ve ortada hareketli halay pisti (2 → 3 → 4 kişi).
  - **Engeller (çakışmasız):** Abartılı uzun saçlı & aşırı makyajlı gelinin kız kardeşi (Seviye 3+, simit çarparsa -1 can), damadın yüksek promilli arkadaşları (Seviye 4+, 3 sn nişangâh kayması), damadın amcası alnına para yapıştırdı (Seviye 6+, aşağı kaydırarak aç), pistten alınmayan çocuklar (Seviye 7+, simidi havada kaparlar!).
  - **Bonus Gelin Çiçeği (+1 Can):** Seviye 5+'da havada süzülen gelin çiçeğine simit isabet ettirerek +1 can (maks. 5 can; skor/yıldız sayacına eklenmez).
- **7. Ana Bölüm — Bayram Sabahı (10 Bölüm, 130 ★):**
  - Güneşli bayram sabahı mahalle sokağı, karşıda kubbeli cami, sağ-sol apartman balkonları ve bakkal.
  - **Hedefler:** İlk bölümlerde camiye yetişmeye çalışan hareketli adam; teyzelerin balkondan iple sarkıttığı hasır sepetler; ilerleyen bölümlerde camiden aynı anda 2–3'lü gruplar halinde dağılan cemaat ve cemaatin arasından çıkan İmam.
  - **Engeller (çakışmasız):** Torpil patlatan çocuklar (sokağı barut sisine boğar), kaçan kurbanlık koyun (kahramana çarpıp 3 sn nişangâhı bozar), acemi kasap elini kesti (eli sargılı ortadan geçer, çarparsa -1 can).
  - **Bonus Baklava Tepsisi (+1 Can):** Sokaktan geçen fıstıklı baklava tepsisini vurarak +1 can (maks. 5 can).
- **8. Ana Bölüm — Altın Günü (10 Bölüm, 160 ★):**
  - Öğleden sonra güneşi süzülen büyük Türk salonu: koltuk takımı, dantel örtülü sehpa, kristal vitrin, tüllü perde, nötr manzara tablosu, saksı, semaver ve kısır, börek, sarma, mantı, salata, kek, kurabiye, tatlı tepsileri, çay ve ayranla dolu sabit büyük yemek masası.
  - **Hedefler:** Ev sahibi, masa/koltuk teyzeleri (2 → en fazla 6), telefonla fotoğraf çeken genç kadın (Sv 3+), ortada göbek atan teyzeler (Sv 4: 2, Sv 7: 3, Sv 8+: 4), bastonlu kayınvalide (Sv 5+); ayrıca Sv 9'da 2 ve Sv 10'da 3 çocuk havadaki simidi kapıp kaçar (ıska sayılır, can götürmez).
  - **Engeller (çakışmasız; Sv 1–2 engelsiz):** Anne terliği (Sv 3+, nişangâh sarsılır sonra düzelir), rüzgârla gelen tül perde (Sv 5+, aşağı kaydırarak kaldır), taşan çaydanlık buharı (Sv 6+, yumuşak solgun buhar, flaşsız), tepsiyle çay dağıtan gelin (Sv 7+, çarparsa -1 can).
  - **Bonus Çeyrek Altın (+1 Can, Sv 6+):** Havada süzülen çeyrek altını vurarak +1 can (maks. 5 can; skor/hedef sayacına eklenmez, kaçırılınca ceza yok).
- **9. Ana Bölüm — Mahalle Maçı (10 Bölüm, 190 ★):**
  - Sokak arasındaki toprak arsa: iki yanda ceket ve çantalarla kurulu taş kaleler, tebeşir orta saha çizgisi, seyrek otlar, tuğla yığınları, eski sandalye, boş bidon; arka planda apartman arka cepheleri, balkonlarda çamaşırlar, sokak bakkalı, tel örgü, ağaç ve markasız eski araç. Seviyeler ilerledikçe güneş batar ve sokak lambaları yanar.
  - **Hedefler:** Topun peşinde koşan oynayan çocuklar (Sv 1: 2 → Sv 10: 7), taş kale önünde yaylanan kaleci çocuklar (Sv 4'te ilk kaleci, Sv 8'de ikinci kaleci), top getiren küçük çocuk (Sv 2+), kenarda oturan seyirci çocuklar, kapıdaki Bakkal Amca (Sv 2+) ve balkondaki teyze (Sv 5+).
  - **Engeller (çakışmasız; Sv 1–2 engelsiz; bonusla çakışmaz):** Toz bulutu (Sv 3+, yumuşak solgun toz, flaşsız, ceza yok), top sana çarptı (Sv 6+, çizgi film topuyla geçici nişan şaşması), üstü atletli Mahalle Abisi (Sv 7+, yalnızca engeldir — çarparsa -1 can, konuşması ayrı yüksek öncelikli oynatıcıda asla bölünmez!), *"Annesi yemeğe çağırdı!"* (Sv 8+, rastgele 1 oyuncu ceza vermeden eve koşar, yıldız eşiği adil kalır).
  - **Bonus Salçalı Ekmek (+1 Can, Sv 5+):** Balkondan havada süzülen salçalı ekmeği simitle vurarak +1 can (maks. 5 can; skor/hedef sayacına eklenmez, kaçırılınca ceza yok).
- **10. ve Son Ana Bölüm — Asker Uğurlaması (10 Bölüm, 220 ★):**
  - Üstte uzun **"EN BÜYÜK ASKER BİZİM ASKER"** pankartlı otogar sahnesi, perona yanaşmış **sabit** markasız yolcu otobüsü (açık bagaj ve kapısıyla; tüm uğurlama hemen otobüsün yanında geçer!), kenarda davulcu ve zurnacı, akşamüstünden yıldızlı otogar gecesine geçiş.
  - **Hedefler:** Sırtına kırmızı ay-yıldızlı tül örtü bağlanmış Asker Adayı (Sv 5+'da arkadaşlarının omuzlarında havaya atılan hareketli hedef!), anne ve baba, sayıları artan akrabalar (kadın/erkek ayrı sesler), hareketli ve Sv 4+'da halay çeken arkadaşlar, Sv 3+'da otobüs bagajına bavul taşıyan hareketli Muavin, davulcu ve zurnacı.
  - **Engeller (çakışmasız; Sv 1–2 engelsiz; bonusla çakışmaz):** Meşale dumanı (Sv 3+, `"Arkadaşlar meşale yaktı!"`, yumuşak sis, ceza yok), ay-yıldızlı tül (Sv 5+, ekranı kaplar, aşağı kaydırarak açılır), asker konvoyu (Sv 6+, `"Asker konvoyu ortalığı salladı!"`, geçici nişangâh şaşması), kına tepsisi taşıyan yenge (Sv 7+, `-1 can`, `"Su gibi git gel yengem."` ayrı yüksek öncelikli oynatıcıda asla kesilmez!).
  - **Bonus Enişteden Harçlık (+1 Can, Sv 5+):** `"Enişteden harçlığı kap!"` — uçan paraya simit isabet ettirerek +1 can (maks. 5 can; skor/hedef sayacına eklenmez).
- **Final (250 ★):** Tüm 10 ana bölümden en fazla **300 ★** toplanabilir; 250 ★'da açılır (daha önce açmış/tamamlamış eski oyuncuların açık kilidi korunur). Tüm bölüm açılış eşikleri tek merkez olan `lib/core/app_config.dart` içindeki `ChapterUnlockThresholds` sınıfından (`15 / 35 / 60 / 80 / 105 / 130 / 160 / 190 / 220 / 250`) kolayca değiştirilebilir.
  - **İlerideki Bölümler İçin Öneri (Uygulanmadı):** Yeni ana bölümler (ör. 10+ bölüm) eklendikçe toplam yıldız eşiklerinin çok yükselmesini önlemek için kilit modelinin *"bir önceki bölümde en az 15 ★ kazanıldığında sıradaki bölüm açılır"* kuralına geçirilmesi önerilir (eski oyuncuların açtığı tüm kilitler korunarak).

## Kurulum & Çalıştırma
```bash
flutter pub get
flutter analyze
flutter test
flutter run -d chrome   # Web önizleme
flutter run             # Bağlı Android / iOS cihaz
```

## Efekt & Ambiyans Ses Dosyaları (Opsiyonel)
Efektler ve ambiyans, konuşma repliklerinden ayrı `AudioPlayer` örnekleriyle çalacak şekilde hazırdır (`lib/data/services/sfx_audio_service.dart`). Ses dosyalarını şu yollarla eklediğinizde otomatik etkinleşir:
- `assets/audio/sfx/throw.mp3` — Simit fırlatma sesi
- `assets/audio/sfx/plate_hit.mp3` — Simitin tabağa düşme sesi
- `assets/audio/sfx/glass_clink.mp3` — İnce belli çay bardağı/kaşık şıngırtısı
- `assets/audio/vapur/{ferry_horn,seagull,waves,fishing_reel}.mp3` — Vapur düdüğü, martı, hafif dalga döngüsü ve olta makarası
- `assets/audio/vapur/{taze_simit,romantizme_yer_yok,at_bakalim,passenger_*}.mp3` — Vapur Türkçe simitçi ve 8 farklı yolcu repliği
- `assets/audio/piknik/piknik_ambience.mp3` — Göl kenarı pikniği özgün prosedürel ortam sesi (kuş, hafif göl dalgası ve mangal çıtırtısı; `edge_tts` içermez, telif açısından temizdir)
- `assets/audio/dugun/dugun_ambience.mp3` — Köy düğünü özgün prosedürel davul-zurna ortam döngüsü (`edge_tts` içermez, telif açısından temizdir)
- `assets/audio/bayram/bayram_ambience.mp3` — Bayram sabahı özgün prosedürel güneşli mahalle ortam döngüsü (`edge_tts` içermez, telif açısından temizdir)
- `assets/audio/altin_gunu/altin_ambience.mp3` — Altın günü özgün prosedürel salon ortam döngüsü (`tool/generate_sfx.py` ile sentezlenmiştir, TTS içermez)
- `assets/audio/mahalle_maci/{mahalle_ambience,mahalle_ball_kick,mahalle_dust_gust}.mp3` — Mahalle maçı özgün prosedürel arsa ortamı, top vuruşu ve toz rüzgârı efektleri (`tool/generate_sfx.py` ile sentezlenmiştir, TTS içermez)
- `assets/audio/asker_ugurlama/{asker_ambience,asker_convoy_horn,asker_flare_whoosh}.mp3` — Asker uğurlaması özgün prosedürel otogar/davul-zurna ortamı, konvoy kornası ve meşale efektleri (`tool/generate_sfx.py` ile sentezlenmiştir, TTS içermez)

## Altın Günü & Mahalle Maçı Seslendirmesi — Gemini TTS
- **Üretim Betiği & Yapılandırma:** `tool/generate_voices_gemini.py`, `tool/voice_cast.json`, `tool/voice_manifest.json`
- **Model Adı:** `gemini-3.8-flash-tts` *(koda sabit gömülmemiştir; `tool/voice_cast.json`, `GEMINI_TTS_MODEL` veya `--model` ile değiştirilebilir)*
- **Planlanan Dosya Sayısı:**
  - **Altın Günü:** 168 MP3 (`assets/audio/altin_gunu/altin_<ev_sahibi|teyze|kayinvalide|cocuk>_<thanks|miss|grab>_<nn>_<a|b|c>.mp3`) — tamamı kadın ve çocuk tonlu sesler.
  - **Mahalle Maçı:** 123 MP3 (`assets/audio/mahalle_maci/mahalle_<oyuncu|kaleci|bakkal|teyze|abi>_<thanks|miss|obstacle>_<nn>_<a|b|c>.mp3`) — kesin cinsiyet/rol eşleşmeli çocuk, erkek ve kadın sesleri.
- **Tarih:** 2026-12-08
- **Çalıştırma:** API anahtarını yalnızca `GEMINI_API_KEY` ortam değişkenine tanımlayıp sırasıyla `--chapter mahalle_maci --dry-run`, `--chapter mahalle_maci --preview` (`tool/voice_previews/mahalle_maci/`) ve onay sonrası `--chapter mahalle_maci --apply` çalıştırın.
- **Uyarı:** Yayın öncesi Google Gemini API şartlarını ve üretilen sesin ticari kullanım koşullarını kontrol et.

> [!WARNING]
> **Ticari Kullanım / `edge_tts` Ses Lisansı Uyarısı:**
> Aşağıda listelenen **967 Türkçe konuşma/replik dosyası** geliştirme/prototip aşaması için `edge_tts` (Microsoft Edge TTS) ile üretilmiştir. Uygulamayı Google Play veya App Store'da ticari olarak yayınlamadan önce bu seslerin ticari kullanım haklarını mutlaka kontrol etmeniz; gerekirse ticari lisanslı bir TTS servisiyle (ör. `tool/generate_voices_gemini.py` veya `tool/generate_*_voices.py` içindeki `TtsEngine` katmanını değiştirerek) veya gerçek seslendirme sanatçısıyla aynı dosya adlarıyla yeniden kaydetmeniz gerekir. Piknik bölümünün tam replik/dosya listesi `SEVERAL_VOICES_TODO.md`, Altın Günü, Mahalle Maçı ve Asker Uğurlaması'nın tam manifesti `tool/voice_manifest.json` dosyasındadır.
> *(Not: `assets/audio/sfx/*`, `assets/audio/ambience/kiraathane_loop.mp3`, `assets/audio/piknik/piknik_ambience.mp3`, `assets/audio/dugun/dugun_ambience.mp3`, `assets/audio/bayram/bayram_ambience.mp3`, `assets/audio/altin_gunu/altin_ambience.mp3`, `assets/audio/mahalle_maci/{mahalle_ambience,mahalle_ball_kick,mahalle_dust_gust}.mp3`, `assets/audio/asker_ugurlama/{asker_ambience,asker_convoy_horn,asker_flare_whoosh}.mp3` ve dalga/rüzgar/düdük/su/çan/müzik gibi prosedürel efekt-ambiyans dosyaları Python+FFmpeg ile özgün sentezlenmiştir ve `edge_tts` içermez.)*

### Ticari Kullanım Öncesi Değiştirilecek `edge_tts` Dosyaları (Toplam 967)
- **Kıraathane (`assets/audio/voices/` — 19 dosya):**
  `cayci_caylaaar.mp3`, `hit_benden_cay.mp3`, `hit_citir.mp3`, `hit_eline_saglik.mp3`, `hit_eyvallah.mp3`, `hit_karsi_masa.mp3`, `hit_kimlerdensin.mp3`, `hit_olmuslerinin.mp3`, `hit_taze_simit.mp3`, `hit_ustu_kalsin.mp3`, `miss_carpilacaksin.mp3`, `miss_dikkat_et.mp3`, `miss_elinin_ayari.mp3`, `miss_gunahtir.mp3`, `miss_nimet.mp3`, `miss_orda_miyim.mp3`, `miss_tas_mi.mp3`, `miss_yavas_oglum.mp3`, `miss_zirzop.mp3`
- **Kadıköy–Beşiktaş Vapuru (`assets/audio/vapur/` — 38 dosya):**
  `advisor_cat.mp3`, `advisor_cayci.mp3`, `advisor_couple.mp3`, `advisor_far.mp3`, `advisor_far_alt.mp3`, `advisor_good.mp3`, `advisor_good_alt1.mp3`, `advisor_good_alt2.mp3`, `advisor_left.mp3`, `advisor_right.mp3`, `advisor_rod.mp3`, `advisor_thief.mp3`, `advisor_wind_left.mp3`, `advisor_wind_right.mp3`, `at_bakalim.mp3`, `deck_cayci.mp3`, `deck_cayci_tavsan_kani.mp3`, `deck_cayci_yol_ver.mp3`, `passenger_besiktasa_yanasmadan.mp3`, `passenger_bogaz_havasi.mp3`, `passenger_cayimiz_sogudu.mp3`, `passenger_citirindan_iki.mp3`, `passenger_havada_kapti.mp3`, `passenger_iki_sicak.mp3`, `passenger_iri_marti.mp3`, `passenger_kiz_kulesi.mp3`, `passenger_kucuk_usta.mp3`, `passenger_ne_bilek.mp3`, `passenger_pek_ac.mp3`, `passenger_susami_bol.mp3`, `passenger_taze_kokuyor.mp3`, `passenger_tepsiden_citir.mp3`, `passenger_yazik_simide.mp3`, `romantizme_yer_yok.mp3`, `simitci_kadikoy_simidi.mp3`, `simitci_sicak_simit.mp3`, `simitci_susamli_bol.mp3`, `taze_simit.mp3`
- **Semt Pazarı (`assets/audio/pazar/` — 29 dosya):**
  `pazar_miss_1.mp3`..`pazar_miss_5.mp3`, `street_kid_shoo.mp3`, `street_kid_steal.mp3`, `teyze_thanks_1.mp3`..`teyze_thanks_8.mp3`, `vendor_abiye.mp3`, `vendor_call_1.mp3`..`vendor_call_4.mp3`, `vendor_corap.mp3`, `vendor_ikizlere.mp3`, `vendor_salvar.mp3`, `vendor_thanks_1.mp3`..`vendor_thanks_6.mp3`
- **Türk Hamamı (`assets/audio/hamam/` — 19 dosya):**
  `aga_bereket.mp3`, `tellak_destuur.mp3`, `hamam_miss_1.mp3`..`hamam_miss_6.mp3`, `hamam_thanks_1.mp3`..`hamam_thanks_11.mp3`
- **Göl Kenarı Pikniği (`assets/audio/piknik/` — 84 dosya; tam liste `SEVERAL_VOICES_TODO.md` içinde):**
  `piknik_enisete_{thanks,miss}_01..03_{a,b}.mp3`, `piknik_sofra_kadin_{thanks,miss}_01..04_{a,b}.mp3`, `piknik_sofra_erkek_thanks_01..05_{a,b}.mp3`, `piknik_sofra_erkek_miss_01..03_{a,b}.mp3`, `piknik_cocuk_{thanks,miss}_01..04_{a,b,c}.mp3`, `piknik_hamak_{thanks,miss}_01..04_{a,b}.mp3`
- **Köy Düğünü (`assets/audio/dugun/` — 124 dosya; üretim betiği `tool/generate_dugun_voices.py`):**
  `dugun_{gelin,damat,asci}_{thanks_01..04,miss_01..03}_{a,b}.mp3`, `dugun_{davulcu,zurnaci,davetli_kadin,davetli_erkek}_{thanks,miss}_01..03_{a,b}.mp3`, `dugun_{halay_kadin,halay_erkek}_{thanks,miss}_01..02_{a,b}.mp3`, `dugun_{kiz_kardes,arkadaslar,amca}_event_01..02_{a,b}.mp3`, `dugun_cocuklar_event_01..02_{a,b,c}.mp3`
- **Bayram Sabahı (`assets/audio/bayram/` — 112 dosya; üretim betiği `tool/generate_bayram_voices.py`):**
  `bayram_{mahalle_kadin,mahalle_erkek}_{thanks_01..09,miss_01..07}_{a,b}.mp3`, `bayram_{cemaat_kadin,cemaat_erkek}_{thanks,miss}_01..04_{a,b}.mp3`, `bayram_imam_{thanks,miss}_01..03_{a,b}.mp3`, `bayram_{kasap,koyun}_event_01_{a,b}.mp3`
- **Altın Günü (`assets/audio/altin_gunu/` — 168 dosya; prototip `tool/generate_altin_gunu_voices.py`, Gemini TTS geçişi `tool/generate_voices_gemini.py`, tam liste `tool/voice_manifest.json`):**
  `altin_{ev_sahibi,teyze,kayinvalide}_{thanks,miss}_01..09_{a,b,c}.mp3`, `altin_cocuk_grab_01..02_{a,b,c}.mp3`
- **Mahalle Maçı (`assets/audio/mahalle_maci/` — 123 dosya; prototip `tool/generate_mahalle_maci_voices.py`, Gemini TTS geçişi `tool/generate_voices_gemini.py --chapter mahalle_maci`, tam liste `tool/voice_manifest.json`):**
  `mahalle_oyuncu_{thanks_01..10,miss_01..09}_{a,b,c}.mp3`, `mahalle_kaleci_{thanks_01..05,miss_01..04}_{a,b,c}.mp3`, `mahalle_{bakkal,teyze}_{thanks,miss}_01..03_{a,b,c}.mp3`, `mahalle_abi_obstacle_01_{a,b,c}.mp3`
- **Asker Uğurlaması (`assets/audio/asker_ugurlama/` — 249 dosya; prototip `tool/generate_asker_ugurlama_voices.py`, tam liste `tool/voice_manifest.json`):**
  `asker_asker_{thanks_01..06,miss_01..04}_{a,b,c}.mp3`, `asker_{anne,baba}_{thanks_01..07,miss_01..05}_{a,b,c}.mp3`, `asker_{akraba_kadin,akraba_erkek}_{thanks_01..06,miss_01..05}_{a,b,c}.mp3`, `asker_arkadas_{thanks_01..06,miss_01..05}_{a,b,c}.mp3`, `asker_davulcu_{thanks_01..04,miss_01..03}_{a,b,c}.mp3`, `asker_zurnaci_{thanks_01..04,miss_01..03}_{a,b,c}.mp3`, `asker_yenge_obstacle_01_{a,b,c}.mp3`
- **Final / Anıtkabir (`assets/audio/anitkabir/` — 2 dosya):**
  `anitkabir_hayri_hit.mp3`, `anitkabir_hayri_share.mp3`

## İkon, Renkli Afiş & Açılış Ekranı (Branding)
Renkli, yarı gerçekçi tarzda afiş ve ikon görsellerinizi `assets/branding/` klasörüne ekleyin (gereken boyutlar `assets/branding/README.md` içinde yazılıdır) ve ardından çalıştırın:
```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## Android Release İmzalama (`key.properties`)
`android/app/build.gradle.kts`, `android/key.properties` dosyası yoksa **release** derlemelerini debug imzasına düşürmez ve açıklayıcı hata vererek durdurur (`flutter build apk --debug` anahtarsız çalışmaya devam eder).
1. Kendi yükleme anahtarınızı (`upload-keystore.jks`) oluşturun:
   ```bash
   keytool -genkey -v -keystore android/upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. `android/key.properties.example` dosyasını `android/key.properties` olarak kopyalayıp kendi şifrelerinizi ve anahtar adınızı girin (`android/key.properties` ve `*.jks` dosyaları `.gitignore` içindedir, asla Git'e göndermeyin).
3. Release derleme alın:
   ```bash
   flutter build appbundle --release
   ```

## Ödüllü Reklam (`google_mobile_ads`), UMP ve iOS ATT
- Debug derlemelerinde yalnızca Google'ın resmi **TEST** kimlikleri kullanılır.
- Release derlemesi öncesinde gerçek AdMob kimliklerinizi şu **3 noktaya** girin:
  1. **Android Uygulama Kimliği (App ID):** `android/app/src/main/AndroidManifest.xml` içindeki `com.google.android.gms.ads.APPLICATION_ID` değeri.
  2. **iOS Uygulama Kimliği (App ID) & Privacy Manifest:** `ios/Runner/Info.plist` içindeki `GADApplicationIdentifier` değeri (`UIRequiresFullScreen`, `ITSAppUsesNonExemptEncryption`, 50 adet `SKAdNetworkItems`, Türkçe `NSUserTrackingUsageDescription` ve UMP sonrası yerel iOS ATT köprüsü eklenmiştir). macOS'ta Xcode ile açarken `ios/Runner/PrivacyInfo.xcprivacy` dosyasının `Runner` hedefinin *Copy Bundle Resources* listesinde yer aldığını doğrulayın.
  3. **Ödüllü Reklam Birimi Kimlikleri (Android & iOS) ve Gizlilik Politikası URL'si:** Tek merkez olan `lib/core/app_config.dart` dosyası (`androidReleaseRewardedUnitId`, `iosReleaseRewardedUnitId`, `privacyPolicyUrl`) veya derleme sırasında `--dart-define`:
     ```bash
     flutter build appbundle --release \
       --dart-define=ADMOB_ANDROID_REWARDED_ID=ca-app-pub-XXXX/YYYY \
       --dart-define=PRIVACY_POLICY_URL=https://alanadiniz.com/gizlilik
     ```
- Final (Anıtkabir) bölümünde hiçbir reklam gösterilmez. Web siteniz için hazır gizlilik politikası taslağı `PRIVACY_POLICY.md` dosyasındadır.
