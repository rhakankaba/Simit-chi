"""Köy Düğünü karakter ve engel seslendirme üretim betiği.

Mevcut ses betiklerine dokunmadan yalnızca Köy Düğünü bölümü için
124 adet tek-kanal (mono), 24 kHz, 96 kbps MP3 replik üretir.
Davulcu ve Zurnacı tamamen ayrı iki karakter olarak, tüm kadın/erkek/çocuk
rolleri kendine özgü ton, pitch, formant ve EQ ayarlarıyla seslendirilir.

ÖNEMLİ LİSANS NOTU:
Varsayılan `EdgeTtsEngine` geliştirme/prototip aşaması içindir; ticari yayın
öncesinde `TtsEngine` sınıfı ticari lisanslı bir TTS servisiyle veya gerçek
seslendirme kayıtlarıyla aynı dosya adlarını koruyarak değiştirilebilir.
"""

from __future__ import annotations

import abc
import asyncio
import os
import re
import subprocess
import sys
import tempfile
from dataclasses import dataclass
from typing import Sequence

try:
    import edge_tts
except ImportError:  # pragma: no cover
    edge_tts = None  # type: ignore[assignment]

try:
    import imageio_ffmpeg
except ImportError:  # pragma: no cover
    imageio_ffmpeg = None  # type: ignore[assignment]


OUT_DIR = os.path.join("assets", "audio", "dugun")
MALE_VOICE = "tr-TR-AhmetNeural"
FEMALE_VOICE = "tr-TR-EmelNeural"
FILENAME_PATTERN = re.compile(r"^[a-z0-9_]+\.mp3$")


@dataclass(frozen=True)
class VoicePersona:
    voice: str
    pitch: str
    rate: str
    formant: float
    atempo: float
    eq: str


class TtsEngine(abc.ABC):
    @abc.abstractmethod
    async def synthesize_raw(self, text: str, persona: VoicePersona, out_path: str) -> None:
        """Ham konuşma sesini `out_path` konumuna üretir."""


class EdgeTtsEngine(TtsEngine):
    async def synthesize_raw(self, text: str, persona: VoicePersona, out_path: str) -> None:
        if edge_tts is None:
            raise RuntimeError("edge_tts paketi kurulu değil (pip install edge-tts).")
        comm = edge_tts.Communicate(
            text,
            persona.voice,
            pitch=persona.pitch,
            rate=persona.rate,
        )
        await comm.save(out_path)


# Her rol için ayrı, birbirinden belirgin şekilde farklı persona varyantları:
ROLE_PERSONAS: dict[str, dict[str, VoicePersona]] = {
    # 1) Gelin: genç, zarif, parlak ve neşeli kadın
    "gelin": {
        "a": VoicePersona(
            voice=FEMALE_VOICE,
            pitch="+14Hz",
            rate="+10%",
            formant=1.10,
            atempo=0.98,
            eq="highpass=f=190,equalizer=f=2900:t=q:w=1.2:g=3.5",
        ),
        "b": VoicePersona(
            voice=FEMALE_VOICE,
            pitch="+20Hz",
            rate="+14%",
            formant=1.14,
            atempo=0.95,
            eq="highpass=f=210,equalizer=f=3200:t=q:w=1.1:g=4",
        ),
    },
    # 2) Damat: genç, canlı ve heyecanlı erkek
    "damat": {
        "a": VoicePersona(
            voice=MALE_VOICE,
            pitch="+8Hz",
            rate="+14%",
            formant=1.04,
            atempo=1.04,
            eq="highpass=f=145,equalizer=f=2400:t=q:w=1.2:g=3.5",
        ),
        "b": VoicePersona(
            voice=MALE_VOICE,
            pitch="+14Hz",
            rate="+18%",
            formant=1.08,
            atempo=1.02,
            eq="highpass=f=160,equalizer=f=2650:t=q:w=1.1:g=4",
        ),
    },
    # 3A) Davulcu: kalın, gür, davul gibi tok erkek sesi
    "davulcu": {
        "a": VoicePersona(
            voice=MALE_VOICE,
            pitch="-22Hz",
            rate="+8%",
            formant=0.81,
            atempo=1.28,
            eq="bass=g=7:f=120,equalizer=f=1900:t=q:w=1.2:g=3",
        ),
        "b": VoicePersona(
            voice=MALE_VOICE,
            pitch="-28Hz",
            rate="+12%",
            formant=0.78,
            atempo=1.34,
            eq="bass=g=8:f=105,lowpass=f=3800,equalizer=f=1700:t=q:w=1.1:g=2.5",
        ),
    },
    # 3B) Zurnacı: davulcudan tamamen ayrı — daha tiz, kıvrak, nefesli-hızlı erkek sesi
    "zurnaci": {
        "a": VoicePersona(
            voice=MALE_VOICE,
            pitch="+18Hz",
            rate="+20%",
            formant=1.12,
            atempo=0.98,
            eq="highpass=f=190,equalizer=f=2800:t=q:w=1.1:g=4.5,equalizer=f=1400:t=q:w=1.2:g=2",
        ),
        "b": VoicePersona(
            voice=MALE_VOICE,
            pitch="+24Hz",
            rate="+22%",
            formant=1.16,
            atempo=0.96,
            eq="highpass=f=215,equalizer=f=3100:t=q:w=1.0:g=5",
        ),
    },
    # 4) Kazancı Aşçı Teyze: sıcak, olgun, anaç ve tok kadın sesi
    "asci": {
        "a": VoicePersona(
            voice=FEMALE_VOICE,
            pitch="-10Hz",
            rate="+4%",
            formant=0.92,
            atempo=1.08,
            eq="bass=g=3:f=190,lowpass=f=4100,equalizer=f=1900:t=q:w=1.2:g=2",
        ),
        "b": VoicePersona(
            voice=FEMALE_VOICE,
            pitch="-16Hz",
            rate="+2%",
            formant=0.88,
            atempo=1.12,
            eq="bass=g=4:f=175,lowpass=f=3800,equalizer=f=1700:t=q:w=1.1:g=2.5",
        ),
    },
    # 5A) Sandalyedeki Kadın Davetliler (a: olgun teyze/hala, b: neşeli abla)
    "davetli_kadin": {
        "a": VoicePersona(
            voice=FEMALE_VOICE,
            pitch="-4Hz",
            rate="+8%",
            formant=0.96,
            atempo=1.06,
            eq="bass=g=2:f=200,equalizer=f=2300:t=q:w=1.2:g=2.5",
        ),
        "b": VoicePersona(
            voice=FEMALE_VOICE,
            pitch="+12Hz",
            rate="+16%",
            formant=1.09,
            atempo=0.99,
            eq="highpass=f=185,equalizer=f=2750:t=q:w=1.1:g=3.5",
        ),
    },
    # 5B) Sandalyedeki Erkek Davetliler (a: yaşlı dede/muhtar, b: genç yeğen/dayı)
    "davetli_erkek": {
        "a": VoicePersona(
            voice=MALE_VOICE,
            pitch="-14Hz",
            rate="+4%",
            formant=0.88,
            atempo=1.14,
            eq="bass=g=4:f=135,lowpass=f=3600,equalizer=f=1500:t=q:w=1.1:g=2",
        ),
        "b": VoicePersona(
            voice=MALE_VOICE,
            pitch="+2Hz",
            rate="+14%",
            formant=0.99,
            atempo=1.08,
            eq="highpass=f=135,equalizer=f=2200:t=q:w=1.2:g=3",
        ),
    },
    # 6A) Halay Çeken Kadınlar (coşkulu, hızlı, nefes nefese)
    "halay_kadin": {
        "a": VoicePersona(
            voice=FEMALE_VOICE,
            pitch="+16Hz",
            rate="+18%",
            formant=1.11,
            atempo=1.02,
            eq="highpass=f=200,equalizer=f=3000:t=q:w=1.1:g=4",
        ),
        "b": VoicePersona(
            voice=FEMALE_VOICE,
            pitch="+4Hz",
            rate="+20%",
            formant=1.03,
            atempo=1.05,
            eq="highpass=f=175,equalizer=f=2600:t=q:w=1.2:g=3.5",
        ),
    },
    # 6B) Halay Çeken Erkekler (coşkulu, yüksek enerjili, hızlı)
    "halay_erkek": {
        "a": VoicePersona(
            voice=MALE_VOICE,
            pitch="-6Hz",
            rate="+18%",
            formant=0.94,
            atempo=1.16,
            eq="bass=g=3:f=150,equalizer=f=2500:t=q:w=1.1:g=4",
        ),
        "b": VoicePersona(
            voice=MALE_VOICE,
            pitch="+10Hz",
            rate="+22%",
            formant=1.06,
            atempo=1.06,
            eq="highpass=f=160,equalizer=f=2700:t=q:w=1.1:g=4",
        ),
    },
    # 7A) Engel 1 — Gelinin Kız Kardeşi (tiz, abartılı-dramatik kadın)
    "kiz_kardes": {
        "a": VoicePersona(
            voice=FEMALE_VOICE,
            pitch="+28Hz",
            rate="+16%",
            formant=1.20,
            atempo=0.94,
            eq="highpass=f=240,equalizer=f=3400:t=q:w=1.0:g=5",
        ),
        "b": VoicePersona(
            voice=FEMALE_VOICE,
            pitch="+22Hz",
            rate="+12%",
            formant=1.16,
            atempo=0.96,
            eq="highpass=f=220,equalizer=f=3100:t=q:w=1.1:g=4.5",
        ),
    },
    # 7B) Engel 2 — Damadın Yüksek Promilli Arkadaşları (yayvan, yavaş, boğuk-neşeli erkek)
    "arkadaslar": {
        "a": VoicePersona(
            voice=MALE_VOICE,
            pitch="-12Hz",
            rate="-14%",
            formant=0.89,
            atempo=0.96,
            eq="bass=g=4:f=140,lowpass=f=3300,equalizer=f=1100:t=q:w=1.0:g=2.5",
        ),
        "b": VoicePersona(
            voice=MALE_VOICE,
            pitch="-18Hz",
            rate="-10%",
            formant=0.85,
            atempo=1.00,
            eq="bass=g=5:f=125,lowpass=f=3100,equalizer=f=1300:t=q:w=1.1:g=2",
        ),
    },
    # 7C) Engel 3 — Damadın Amcası (kalın, babacan, gür erkek)
    "amca": {
        "a": VoicePersona(
            voice=MALE_VOICE,
            pitch="-24Hz",
            rate="-4%",
            formant=0.80,
            atempo=1.18,
            eq="bass=g=7:f=110,lowpass=f=3500,equalizer=f=1450:t=q:w=1.1:g=3",
        ),
        "b": VoicePersona(
            voice=MALE_VOICE,
            pitch="-20Hz",
            rate="+2%",
            formant=0.83,
            atempo=1.15,
            eq="bass=g=6:f=120,lowpass=f=3700,equalizer=f=1600:t=q:w=1.1:g=2.5",
        ),
    },
    # 7D) Engel 4 — Pistten Alınmayan Çocuklar (3 ince, enerjik, yaramaz çocuk sesi)
    "cocuklar": {
        "a": VoicePersona(
            voice=FEMALE_VOICE,
            pitch="+28Hz",
            rate="+20%",
            formant=1.25,
            atempo=0.90,
            eq="highpass=f=250,equalizer=f=3300:t=q:w=1.2:g=4.5",
        ),
        "b": VoicePersona(
            voice=FEMALE_VOICE,
            pitch="+35Hz",
            rate="+24%",
            formant=1.31,
            atempo=0.88,
            eq="highpass=f=270,equalizer=f=3600:t=q:w=1.1:g=5",
        ),
        "c": VoicePersona(
            voice=MALE_VOICE,
            pitch="+38Hz",
            rate="+22%",
            formant=1.33,
            atempo=0.86,
            eq="highpass=f=260,equalizer=f=3100:t=q:w=1.2:g=4.5",
        ),
    },
}


# (rol, durum, no, metin, varyantlar) — `lib/data/dugun_voice_lines.dart` ile birebir aynı!
VOICE_LINES: list[tuple[str, str, int, str, tuple[str, ...]]] = [
    # 1) Gelin
    ("gelin", "thanks", 1, "Ay, gelinlik üstü çıtır simit!", ("a", "b")),
    ("gelin", "thanks", 2, "Çok teşekkürler, eline sağlık!", ("a", "b")),
    ("gelin", "thanks", 3, "Tam acıkmıştım, imdadıma yetiştin!", ("a", "b")),
    ("gelin", "thanks", 4, "Damattan önce ben kaptım!", ("a", "b")),
    ("gelin", "miss", 1, "Aman duvağıma gelmesin!", ("a", "b")),
    ("gelin", "miss", 2, "Gelinliğim kirlenecek, dikkat!", ("a", "b")),
    ("gelin", "miss", 3, "Buradayım, masaya doğru at!", ("a", "b")),
    # 2) Damat
    ("damat", "thanks", 1, "Eyvallah koçum, darısı başına!", ("a", "b")),
    ("damat", "thanks", 2, "İşte düğünün en kral ikramı!", ("a", "b")),
    ("damat", "thanks", 3, "Oynarken enerji lazımdı, sağ olasın!", ("a", "b")),
    ("damat", "thanks", 4, "Gelinden önce kaptım valla!", ("a", "b")),
    ("damat", "miss", 1, "Damatlığa susam döküldü be!", ("a", "b")),
    ("damat", "miss", 2, "Heyecandan mı ıskaladın birader?", ("a", "b")),
    ("damat", "miss", 3, "Masayı tutturamadın ki!", ("a", "b")),
    # 3A) Davulcu
    ("davulcu", "thanks", 1, "Çal davulcu çal, simit geldi!", ("a", "b")),
    ("davulcu", "thanks", 2, "Tokmak elimdeyken kaptım, helal!", ("a", "b")),
    ("davulcu", "thanks", 3, "Güm güm ritim tuttu, eline sağlık!", ("a", "b")),
    ("davulcu", "miss", 1, "Davulu deleceksin evladım!", ("a", "b")),
    ("davulcu", "miss", 2, "Tokmağı düşürttün be delikanlı!", ("a", "b")),
    ("davulcu", "miss", 3, "Ritmi bozdun, biraz sola at!", ("a", "b")),
    # 3B) Zurnacı
    ("zurnaci", "thanks", 1, "Nefesim açıldı be yeğenim!", ("a", "b")),
    ("zurnaci", "thanks", 2, "Zurnanın üstüne çıtır simit, oh!", ("a", "b")),
    ("zurnaci", "thanks", 3, "Şimdi halay daha da hızlanır!", ("a", "b")),
    ("zurnaci", "miss", 1, "Zurnanın sesi kesildi, dikkat et!", ("a", "b")),
    ("zurnaci", "miss", 2, "Nefesimi kestin birader!", ("a", "b")),
    ("zurnaci", "miss", 3, "Zurnaya çarpacaktın, az daha dikkat!", ("a", "b")),
    # 4) Aşçı Teyze
    ("asci", "thanks", 1, "Keşkeğin yanına mis gibi oldu!", ("a", "b")),
    ("asci", "thanks", 2, "Eline sağlık kuzum, bereketli olsun!", ("a", "b")),
    ("asci", "thanks", 3, "Kazan başında iyi gitti bu!", ("a", "b")),
    ("asci", "thanks", 4, "Allah işini rast getirsin evladım!", ("a", "b")),
    ("asci", "miss", 1, "Ay, kazanın içine düşüyordu!", ("a", "b")),
    ("asci", "miss", 2, "Keşkeğe susam kattın oğlum!", ("a", "b")),
    ("asci", "miss", 3, "Ocağın başına dikkat et yavrum!", ("a", "b")),
    # 5A) Sandalyedeki Kadın Davetliler
    ("davetli_kadin", "thanks", 1, "Maşallah sana, ne güzel attın!", ("a", "b")),
    ("davetli_kadin", "thanks", 2, "Kız bak, tazecik simit geldi!", ("a", "b")),
    ("davetli_kadin", "thanks", 3, "Düğün yemeğinden iyi oldu valla!", ("a", "b")),
    ("davetli_kadin", "miss", 1, "Ayy, başörtüme geliyordu!", ("a", "b")),
    ("davetli_kadin", "miss", 2, "Yan sandalyeye gitti, gözün nerede?", ("a", "b")),
    ("davetli_kadin", "miss", 3, "Kız neredeyse gazozumu dökecekti!", ("a", "b")),
    # 5B) Sandalyedeki Erkek Davetliler
    ("davetli_erkek", "thanks", 1, "Aferin delikanlı, tam ortaya!", ("a", "b")),
    ("davetli_erkek", "thanks", 2, "Sandalyeden kalkmadan kaptık, helal!", ("a", "b")),
    ("davetli_erkek", "thanks", 3, "Muhtarın hakkını unutmadın, sağ ol!", ("a", "b")),
    ("davetli_erkek", "miss", 1, "Nişan şaştı hemşerim!", ("a", "b")),
    ("davetli_erkek", "miss", 2, "Ön sıraya bak, buradayız!", ("a", "b")),
    ("davetli_erkek", "miss", 3, "Masa altına gitti, yazık simide!", ("a", "b")),
    # 6A) Halay Çeken Kadınlar
    ("halay_kadin", "thanks", 1, "Oynarken bile tutturdun, bravo!", ("a", "b")),
    ("halay_kadin", "thanks", 2, "Hem halay hem simit, oh ne ala!", ("a", "b")),
    ("halay_kadin", "miss", 1, "Adımı kaçırdım senin yüzünden!", ("a", "b")),
    ("halay_kadin", "miss", 2, "Dönüyoruz ya, biraz öne at!", ("a", "b")),
    # 6B) Halay Çeken Erkekler
    ("halay_erkek", "thanks", 1, "Hey maaşallah, halay bozulmadan yakaladım!", ("a", "b")),
    ("halay_erkek", "thanks", 2, "Mendili bırakmadan kaptım be!", ("a", "b")),
    ("halay_erkek", "miss", 1, "Halayın hızına yetişemedin koçum!", ("a", "b")),
    ("halay_erkek", "miss", 2, "Ayağıma geldi, düşecektim!", ("a", "b")),
    # 7) Engeller (event)
    ("kiz_kardes", "event", 1, "Ayyy! Kuaförde dört saat uğraştım bu saça!", ("a", "b")),
    ("kiz_kardes", "event", 2, "Makyajım bozuldu, mahvettin beni!", ("a", "b")),
    ("arkadaslar", "event", 1, "Hık! Pardon birader, pist kayıyor ya!", ("a", "b")),
    ("arkadaslar", "event", 2, "Oo simitçi kardeşim, gel bi sarılayım!", ("a", "b")),
    ("amca", "event", 1, "Al bakalım yeğenim, alnına yapıştırdım!", ("a", "b")),
    ("amca", "event", 2, "Düğün bereketi bu, şabaş olsun!", ("a", "b")),
    ("cocuklar", "event", 1, "Yaşasın, simidi kaptım, kaç!", ("a", "b", "c")),
    ("cocuklar", "event", 2, "Hehe, benim oldu, yakalayamazsın!", ("a", "b", "c")),
]


def build_filename(role: str, mood: str, number: int, variant: str) -> str:
    name = f"dugun_{role}_{mood}_{number:02d}_{variant}.mp3"
    if not FILENAME_PATTERN.match(name):
        raise ValueError(f"Geçersiz dosya adı: {name}")
    return name


def build_jobs() -> list[tuple[str, str, VoicePersona]]:
    jobs: list[tuple[str, str, VoicePersona]] = []
    for role, mood, number, text, variants in VOICE_LINES:
        personas = ROLE_PERSONAS[role]
        for variant in variants:
            fname = build_filename(role, mood, number, variant)
            jobs.append((fname, text, personas[variant]))
    return jobs


def apply_persona_ffmpeg(
    ffmpeg_exe: str, raw_path: str, out_path: str, persona: VoicePersona
) -> None:
    sr_shifted = int(24000 * persona.formant)
    af = (
        f"asetrate={sr_shifted},aresample=24000,"
        f"atempo={persona.atempo:.3f},"
        f"{persona.eq},"
        "loudnorm=I=-15:TP=-1.5:LRA=8,"
        "silenceremove=start_periods=1:start_silence=0.02:start_threshold=-42dB"
    )
    cmd = [
        ffmpeg_exe,
        "-y",
        "-i",
        raw_path,
        "-af",
        af,
        "-ac",
        "1",
        "-ar",
        "24000",
        "-b:a",
        "96k",
        out_path,
    ]
    res = subprocess.run(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE, text=True)
    if res.returncode != 0:
        raise RuntimeError(f"ffmpeg dönüştürme hatası: {res.stderr.strip()[:300]}")


async def generate_one(
    sem: asyncio.Semaphore,
    engine: TtsEngine,
    ffmpeg_exe: str,
    fname: str,
    text: str,
    persona: VoicePersona,
) -> tuple[str, int | None, str | None]:
    out_path = os.path.join(OUT_DIR, fname)
    async with sem:
        raw_path = ""
        try:
            with tempfile.NamedTemporaryFile(suffix=".mp3", delete=False) as tf:
                raw_path = tf.name
            last_err: Exception | None = None
            for attempt in range(3):
                try:
                    await engine.synthesize_raw(text, persona, raw_path)
                    last_err = None
                    break
                except Exception as exc:
                    last_err = exc
                    await asyncio.sleep(0.8 * (attempt + 1))
            if last_err is not None:
                raise last_err
            if not os.path.exists(raw_path) or os.path.getsize(raw_path) < 256:
                raise RuntimeError("TTS servisinden geçerli ses verisi alınamadı.")

            tmp_out = out_path + ".tmp.mp3"
            apply_persona_ffmpeg(ffmpeg_exe, raw_path, tmp_out, persona)
            if not os.path.exists(tmp_out) or os.path.getsize(tmp_out) < 512:
                if os.path.exists(tmp_out):
                    os.remove(tmp_out)
                raise RuntimeError("Çıktı MP3 dosyası beklenenden küçük.")
            os.replace(tmp_out, out_path)
            size = os.path.getsize(out_path)
            print(f"[OK] {fname:44s} ({size:6d} B) <- {text}")
            return fname, size, None
        except Exception as exc:
            if os.path.exists(out_path) and os.path.getsize(out_path) < 512:
                os.remove(out_path)
            print(f"[HATA] {fname:42s} <- {exc}")
            return fname, None, str(exc)
        finally:
            if raw_path and os.path.exists(raw_path):
                os.remove(raw_path)


async def run(jobs: Sequence[tuple[str, str, VoicePersona]]) -> int:
    if edge_tts is None:
        print("HATA: 'edge_tts' paketi kurulu değil. Sahte/boş MP3 üretilmedi.")
        return 2
    if imageio_ffmpeg is None:
        print("HATA: 'imageio_ffmpeg' paketi kurulu değil. Sahte/boş MP3 üretilmedi.")
        return 2

    ffmpeg_exe = imageio_ffmpeg.get_ffmpeg_exe()
    os.makedirs(OUT_DIR, exist_ok=True)
    engine = EdgeTtsEngine()
    sem = asyncio.Semaphore(4)

    tasks = [
        generate_one(sem, engine, ffmpeg_exe, fname, text, persona)
        for fname, text, persona in jobs
    ]
    results = await asyncio.gather(*tasks)

    ok_count = 0
    total_bytes = 0
    failed: list[tuple[str, str]] = []
    for fname, size, err in results:
        if err is None and size is not None:
            ok_count += 1
            total_bytes += size
        else:
            failed.append((fname, err or "Bilinmeyen hata"))

    print("-" * 78)
    print(
        f"Tamamlanan: {ok_count}/{len(jobs)} dosya | "
        f"Toplam ses boyutu: {total_bytes / 1024:.1f} KB ({total_bytes / (1024 * 1024):.2f} MB)"
    )
    if failed:
        print("Üretilemeyen satırlar:")
        for fname, err in failed:
            print(f"  - {fname}: {err}")
        return 1
    return 0


def main() -> int:
    jobs = build_jobs()
    if "--only-missing" in sys.argv:
        jobs = [
            j for j in jobs
            if not (os.path.exists(os.path.join(OUT_DIR, j[0])) and os.path.getsize(os.path.join(OUT_DIR, j[0])) >= 512)
        ]
    print(f"Köy Düğünü seslendirme üretimi başlıyor: {len(jobs)} dosya -> {OUT_DIR}")
    return asyncio.run(run(jobs))


if __name__ == "__main__":
    sys.exit(main())
