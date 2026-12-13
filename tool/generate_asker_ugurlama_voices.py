"""Asker Uğurlaması (10. ve Son Ana Bölüm) seslendirme üretim betiği (`edge_tts` + FFmpeg).

Otogar asker uğurlaması için 83 replik × 3 varyant = **249 adet** mono, 24 kHz,
96 kbps MP3 üretir. Kesin kadın-erkek ayrımı gözetilir:
- `asker` (genç erkek), `baba` (olgun erkek), `akraba_erkek` (erkek),
  `arkadas` (genç erkek, 6 farklı ses tonu), `davulcu` (gür erkek), `zurnaci` (erkek)
  -> `tr-TR-AhmetNeural` + benzersiz kişilik filtreleri
- `anne` (sıcak kadın), `akraba_kadin` (kadın, 6 farklı ses tonu), `yenge` (kadın)
  -> `tr-TR-EmelNeural` + benzersiz kişilik filtreleri

Kına tepsisi taşıyan yengenin `"Su gibi git gel yengem."` süresi ölçülür ve
geçiş süresi (5.21s) ile uyumluluğu raporlanır.
"""

from __future__ import annotations

import asyncio
import json
import os
import re
import subprocess
import sys
import tempfile
from dataclasses import dataclass
from datetime import date
from typing import Any

try:
    import edge_tts
except ImportError:  # pragma: no cover
    edge_tts = None  # type: ignore[assignment]

try:
    import imageio_ffmpeg
except ImportError:  # pragma: no cover
    imageio_ffmpeg = None  # type: ignore[assignment]


OUT_DIR = os.path.join("assets", "audio", "asker_ugurlama")
MANIFEST_PATH = os.path.join("tool", "voice_manifest.json")
FEMALE_VOICE = "tr-TR-EmelNeural"
MALE_VOICE = "tr-TR-AhmetNeural"
FILENAME_PATTERN = re.compile(r"^[a-z0-9_]+\.mp3$")
YENGE_CROSSING_LIMIT_SEC = 5.21


@dataclass(frozen=True)
class VoicePersona:
    label: str
    voice: str
    pitch: str
    rate: str
    formant: float
    atempo: float
    eq: str


PERSONAS: dict[str, dict[str, VoicePersona]] = {
    "asker": {
        "a": VoicePersona("asker_genc_gururlu", MALE_VOICE, "+8Hz", "+8%", 1.05, 0.99, "highpass=f=150,equalizer=f=2400:t=q:w=1.2:g=3.0"),
        "b": VoicePersona("asker_genc_coskulu", MALE_VOICE, "+14Hz", "+12%", 1.09, 0.97, "highpass=f=165,equalizer=f=2700:t=q:w=1.1:g=3.5"),
        "c": VoicePersona("asker_genc_samimi", MALE_VOICE, "+2Hz", "+6%", 1.01, 1.01, "bass=g=2.0:f=180,equalizer=f=2200:t=q:w=1.2:g=2.5"),
    },
    "anne": {
        "a": VoicePersona("anne_duygulu_sicak", FEMALE_VOICE, "-6Hz", "+2%", 0.95, 1.04, "bass=g=2.5:f=190,equalizer=f=2150:t=q:w=1.2:g=2.5"),
        "b": VoicePersona("anne_anac_sefkatli", FEMALE_VOICE, "+4Hz", "+5%", 1.02, 1.01, "highpass=f=170,equalizer=f=2500:t=q:w=1.1:g=3.0"),
        "c": VoicePersona("anne_tembihli", FEMALE_VOICE, "-12Hz", "+6%", 0.91, 1.06, "bass=g=3.0:f=175,lowpass=f=3900,equalizer=f=1950:t=q:w=1.1:g=2.5"),
    },
    "baba": {
        "a": VoicePersona("baba_gururlu_tok", MALE_VOICE, "-16Hz", "-4%", 0.89, 1.06, "bass=g=4.0:f=155,lowpass=f=3600,equalizer=f=1600:t=q:w=1.1:g=2.5"),
        "b": VoicePersona("baba_babacan", MALE_VOICE, "-10Hz", "+0%", 0.93, 1.03, "bass=g=3.0:f=165,equalizer=f=1850:t=q:w=1.2:g=2.5"),
        "c": VoicePersona("baba_agirbasli", MALE_VOICE, "-20Hz", "-6%", 0.86, 1.08, "bass=g=4.5:f=145,lowpass=f=3400,equalizer=f=1450:t=q:w=1.1:g=2.5"),
    },
    "akraba_kadin": {
        "a1": VoicePersona("akraba_kadin_hala", FEMALE_VOICE, "+10Hz", "+10%", 1.07, 0.98, "highpass=f=185,equalizer=f=2750:t=q:w=1.1:g=3.5"),
        "a2": VoicePersona("akraba_kadin_teyze", FEMALE_VOICE, "-8Hz", "+4%", 0.94, 1.05, "bass=g=2.5:f=185,equalizer=f=2100:t=q:w=1.2:g=2.5"),
        "b1": VoicePersona("akraba_kadin_kuzen", FEMALE_VOICE, "+18Hz", "+14%", 1.13, 0.95, "highpass=f=205,equalizer=f=3100:t=q:w=1.1:g=4.0"),
        "b2": VoicePersona("akraba_kadin_yenge2", FEMALE_VOICE, "+2Hz", "+10%", 1.01, 1.01, "highpass=f=170,equalizer=f=2450:t=q:w=1.2:g=3.0"),
        "c1": VoicePersona("akraba_kadin_olgun", FEMALE_VOICE, "-14Hz", "+2%", 0.90, 1.08, "bass=g=3.5:f=170,lowpass=f=3700,equalizer=f=1800:t=q:w=1.1:g=2.5"),
        "c2": VoicePersona("akraba_kadin_canli", FEMALE_VOICE, "+14Hz", "+12%", 1.10, 0.97, "highpass=f=195,equalizer=f=2900:t=q:w=1.1:g=3.5"),
    },
    "akraba_erkek": {
        "a1": VoicePersona("akraba_erkek_dayi", MALE_VOICE, "-12Hz", "+4%", 0.92, 1.04, "bass=g=3.5:f=160,equalizer=f=1850:t=q:w=1.2:g=2.5"),
        "a2": VoicePersona("akraba_erkek_amca", MALE_VOICE, "-18Hz", "-2%", 0.88, 1.06, "bass=g=4.5:f=150,lowpass=f=3550,equalizer=f=1550:t=q:w=1.1:g=2.5"),
        "b1": VoicePersona("akraba_erkek_eniste", MALE_VOICE, "-4Hz", "+8%", 0.97, 1.02, "bass=g=2.5:f=175,equalizer=f=2150:t=q:w=1.2:g=3.0"),
        "b2": VoicePersona("akraba_erkek_kuzen", MALE_VOICE, "+8Hz", "+10%", 1.05, 0.99, "highpass=f=155,equalizer=f=2450:t=q:w=1.1:g=3.0"),
        "c1": VoicePersona("akraba_erkek_dede", MALE_VOICE, "-22Hz", "-6%", 0.85, 1.09, "bass=g=5.0:f=140,lowpass=f=3350,equalizer=f=1400:t=q:w=1.1:g=2.5"),
        "c2": VoicePersona("akraba_erkek_neseli", MALE_VOICE, "+2Hz", "+12%", 1.01, 1.00, "highpass=f=145,equalizer=f=2300:t=q:w=1.2:g=3.0"),
    },
    "arkadas": {
        "a1": VoicePersona("arkadas_kral_1", MALE_VOICE, "+12Hz", "+14%", 1.08, 0.97, "highpass=f=165,equalizer=f=2650:t=q:w=1.1:g=3.5"),
        "a2": VoicePersona("arkadas_kanka_2", MALE_VOICE, "+18Hz", "+16%", 1.13, 0.95, "highpass=f=180,equalizer=f=2900:t=q:w=1.1:g=4.0"),
        "b1": VoicePersona("arkadas_birader_3", MALE_VOICE, "+4Hz", "+12%", 1.03, 1.00, "highpass=f=150,equalizer=f=2350:t=q:w=1.2:g=3.0"),
        "b2": VoicePersona("arkadas_hocam_4", MALE_VOICE, "+10Hz", "+18%", 1.07, 0.98, "highpass=f=160,equalizer=f=2600:t=q:w=1.1:g=3.5"),
        "c1": VoicePersona("arkadas_dayi_5", MALE_VOICE, "-4Hz", "+12%", 0.97, 1.03, "bass=g=2.5:f=170,equalizer=f=2150:t=q:w=1.2:g=3.0"),
        "c2": VoicePersona("arkadas_king_6", MALE_VOICE, "+16Hz", "+14%", 1.11, 0.96, "highpass=f=175,equalizer=f=2800:t=q:w=1.1:g=3.5"),
    },
    "davulcu": {
        "a": VoicePersona("davulcu_gur_1", MALE_VOICE, "-10Hz", "+8%", 0.92, 1.05, "bass=g=4.5:f=155,equalizer=f=1950:t=q:w=1.1:g=3.5"),
        "b": VoicePersona("davulcu_tok_2", MALE_VOICE, "-16Hz", "+6%", 0.89, 1.07, "bass=g=5.0:f=145,equalizer=f=1750:t=q:w=1.1:g=3.5"),
        "c": VoicePersona("davulcu_coskulu_3", MALE_VOICE, "-4Hz", "+12%", 0.96, 1.03, "bass=g=3.5:f=165,equalizer=f=2200:t=q:w=1.2:g=3.5"),
    },
    "zurnaci": {
        "a": VoicePersona("zurnaci_ince_1", MALE_VOICE, "+6Hz", "+10%", 1.04, 1.00, "highpass=f=165,equalizer=f=2550:t=q:w=1.1:g=3.5"),
        "b": VoicePersona("zurnaci_tez_2", MALE_VOICE, "+12Hz", "+14%", 1.08, 0.97, "highpass=f=180,equalizer=f=2800:t=q:w=1.1:g=4.0"),
        "c": VoicePersona("zurnaci_oynak_3", MALE_VOICE, "-2Hz", "+12%", 0.99, 1.02, "highpass=f=155,equalizer=f=2300:t=q:w=1.2:g=3.0"),
    },
    "yenge": {
        "a": VoicePersona("yenge_kina_sicak", FEMALE_VOICE, "+4Hz", "+4%", 1.02, 1.01, "highpass=f=175,equalizer=f=2550:t=q:w=1.1:g=3.0"),
        "b": VoicePersona("yenge_kina_icten", FEMALE_VOICE, "-4Hz", "+2%", 0.96, 1.04, "bass=g=2.5:f=185,equalizer=f=2250:t=q:w=1.2:g=2.5"),
        "c": VoicePersona("yenge_kina_neseli", FEMALE_VOICE, "+10Hz", "+6%", 1.06, 0.99, "highpass=f=190,equalizer=f=2750:t=q:w=1.1:g=3.5"),
    },
}

ASKER_THANKS = [
    "Vatan sana emanet.",
    "Nişancı mısın mübarek?",
    "Bu simit iyi geldi.",
    "Şafak 180!",
    "Komutanım atış gör!",
    "Sağol devrem.",
]
ASKER_MISS = [
    "Sen bedelli misin?",
    "Atışlar berbat.",
    "Çürük raporu al.",
    "Bu ne rezillik!",
]
ANNE_BABA_THANKS = [
    "Yemin törenine geliriz.",
    "Vatan borcu ödendi.",
    "Sağol evladım.",
    "Asker simidi!",
    "Ankara'ya devam et!",
    "Özleyeceğiz.",
    "Simit iyi geldi.",
]
ANNE_BABA_MISS = [
    "Kurşun mu sıkıyorsun?",
    "Düşman mısın sen?",
    "Ayarsız bebe!",
    "Bu ne kötü atış!",
    "Sana silah vermesinler.",
]
AKRABA_THANKS = [
    "Güle güle git gel.",
    "Sağol paşam.",
    "Keskin nişancı!",
    "Attığını vurursun.",
    "Tam isabet!",
    "Teşekkürler tosunum.",
]
AKRABA_MISS = [
    "Bunu da alın askere!",
    "Sana pembe tezkere!",
    "Evlat yavaş!",
    "Nereye atıyorsun be?",
    "Dikkat et hergele!",
]
ARKADAS_THANKS = [
    "Sağol kral!",
    "Eyvallah dayıcım.",
    "Gel sen de eğlenceye!",
    "İyi geldi king!",
    "Eline sağlık birader.",
    "Sağolasın hocam.",
]
ARKADAS_MISS = [
    "Seni atar tutmayız bak!",
    "Kafamıza attın velet!",
    "Yerden mi yiyeceğiz?",
    "Düzgün at şunu!",
    "Dua et eğlencedeyiz!",
]
DAVULCU_THANKS = [
    "Vur davula!",
    "Davul enerji ister.",
    "Tokmağıma güven.",
    "Eyvallah hacıdayı.",
]
DAVULCU_MISS = [
    "Davulu patlatacaksın!",
    "Kafana geliyor tokmak!",
    "Simidi ziyan ettin.",
]
ZURNACI_THANKS = [
    "Nefesim kuvvetlidir.",
    "Üfürmeye başlayalım!",
    "Sağol kuzen.",
    "Eline sağlık teyzeoğlu.",
]
ZURNACI_MISS = [
    "Nefesim tükenecek!",
    "Zurnama dikkat et!",
    "Kafana geliyor zurna!",
    "Yavaş ol!",
]
YENGE_OBSTACLE = [
    "Su gibi git gel yengem.",
]


@dataclass(frozen=True)
class Job:
    role: str
    mood: str
    gender: str
    number: int
    variant: str
    text: str
    filename: str
    persona: VoicePersona


def build_jobs() -> list[Job]:
    jobs: list[Job] = []

    def add_group(role: str, mood: str, gender: str, texts: list[str]) -> None:
        role_personas = PERSONAS[role]
        multi = "a1" in role_personas
        for idx, text in enumerate(texts, start=1):
            for variant in ("a", "b", "c"):
                fname = f"asker_{role}_{mood}_{idx:02d}_{variant}.mp3"
                if not FILENAME_PATTERN.match(fname):
                    raise ValueError(f"Geçersiz dosya adı: {fname}")
                pkey = f"{variant}{1 if idx % 2 == 1 else 2}" if multi else variant
                jobs.append(
                    Job(
                        role=role,
                        mood=mood,
                        gender=gender,
                        number=idx,
                        variant=variant,
                        text=text,
                        filename=fname,
                        persona=role_personas[pkey],
                    )
                )

    add_group("asker", "thanks", "male", ASKER_THANKS)
    add_group("asker", "miss", "male", ASKER_MISS)
    add_group("anne", "thanks", "female", ANNE_BABA_THANKS)
    add_group("anne", "miss", "female", ANNE_BABA_MISS)
    add_group("baba", "thanks", "male", ANNE_BABA_THANKS)
    add_group("baba", "miss", "male", ANNE_BABA_MISS)
    add_group("akraba_kadin", "thanks", "female", AKRABA_THANKS)
    add_group("akraba_kadin", "miss", "female", AKRABA_MISS)
    add_group("akraba_erkek", "thanks", "male", AKRABA_THANKS)
    add_group("akraba_erkek", "miss", "male", AKRABA_MISS)
    add_group("arkadas", "thanks", "male", ARKADAS_THANKS)
    add_group("arkadas", "miss", "male", ARKADAS_MISS)
    add_group("davulcu", "thanks", "male", DAVULCU_THANKS)
    add_group("davulcu", "miss", "male", DAVULCU_MISS)
    add_group("zurnaci", "thanks", "male", ZURNACI_THANKS)
    add_group("zurnaci", "miss", "male", ZURNACI_MISS)
    add_group("yenge", "obstacle", "female", YENGE_OBSTACLE)
    return jobs


def probe_duration_sec(ffmpeg_exe: str, path: str) -> float | None:
    res = subprocess.run(
        [ffmpeg_exe, "-i", path],
        stdout=subprocess.DEVNULL,
        stderr=subprocess.PIPE,
        text=True,
    )
    m = re.search(r"Duration:\s*(\d+):(\d+):(\d+(?:\.\d+)?)", res.stderr or "")
    if not m:
        return None
    return int(m.group(1)) * 3600 + int(m.group(2)) * 60 + float(m.group(3))


def apply_persona_ffmpeg(
    ffmpeg_exe: str, raw_path: str, out_path: str, persona: VoicePersona
) -> float | None:
    sr_shifted = int(24000 * persona.formant)
    af = (
        f"asetrate={sr_shifted},aresample=24000,"
        f"atempo={persona.atempo:.3f},"
        f"{persona.eq},"
        "silenceremove=start_periods=1:start_silence=0.02:start_threshold=-42dB,"
        "areverse,"
        "silenceremove=start_periods=1:start_silence=0.02:start_threshold=-42dB,"
        "areverse,"
        "loudnorm=I=-15:TP=-1.5:LRA=8"
    )
    cmd = [
        ffmpeg_exe, "-y", "-i", raw_path,
        "-af", af, "-ac", "1", "-ar", "24000", "-b:a", "96k", out_path,
    ]
    res = subprocess.run(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE, text=True)
    if res.returncode != 0:
        raise RuntimeError(f"ffmpeg hatası: {(res.stderr or '').strip()[:260]}")
    return probe_duration_sec(ffmpeg_exe, out_path)


async def generate_one(
    sem: asyncio.Semaphore, ffmpeg_exe: str, job: Job
) -> tuple[Job, int | None, float | None, str | None]:
    out_path = os.path.join(OUT_DIR, job.filename)
    async with sem:
        raw_path = ""
        try:
            with tempfile.NamedTemporaryFile(suffix=".mp3", delete=False) as tf:
                raw_path = tf.name
            last_err: Exception | None = None
            for attempt in range(3):
                try:
                    comm = edge_tts.Communicate(
                        job.text,
                        job.persona.voice,
                        pitch=job.persona.pitch,
                        rate=job.persona.rate,
                    )
                    await comm.save(raw_path)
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
            dur = apply_persona_ffmpeg(ffmpeg_exe, raw_path, tmp_out, job.persona)
            if not os.path.exists(tmp_out) or os.path.getsize(tmp_out) < 512:
                if os.path.exists(tmp_out):
                    os.remove(tmp_out)
                raise RuntimeError("Çıktı MP3 beklenenden küçük (<512 B).")
            os.replace(tmp_out, out_path)
            size = os.path.getsize(out_path)
            dur_str = f"{dur:.2f}s" if dur is not None else "?s"
            print(f"[OK] {job.filename:44s} ({size:6d} B, {dur_str}) <- {job.text}")
            return job, size, dur, None
        except Exception as exc:
            if os.path.exists(out_path) and os.path.getsize(out_path) < 512:
                os.remove(out_path)
            print(f"[HATA] {job.filename:42s} <- {exc}")
            return job, None, None, str(exc)
        finally:
            if raw_path and os.path.exists(raw_path):
                os.remove(raw_path)


def merge_manifest(all_jobs: list[Job], meta_by_file: dict[str, dict[str, Any]]) -> None:
    existing_entries: list[dict[str, Any]] = []
    if os.path.exists(MANIFEST_PATH):
        try:
            with open(MANIFEST_PATH, "r", encoding="utf-8") as fh:
                old = json.load(fh)
            for item in old.get("entries", []):
                ch = item.get("chapter") or (
                    "asker_ugurlama"
                    if "asker_ugurlama" in str(item.get("path", ""))
                    else (
                        "mahalle_maci"
                        if "mahalle_maci" in str(item.get("path", ""))
                        else "altin_gunu"
                    )
                )
                if ch != "asker_ugurlama":
                    item.setdefault("chapter", ch)
                    existing_entries.append(item)
        except Exception:
            existing_entries = []

    new_entries: list[dict[str, Any]] = []
    for j in all_jobs:
        p = os.path.join(OUT_DIR, j.filename)
        info = meta_by_file.get(j.filename)
        if info is None and os.path.exists(p) and os.path.getsize(p) >= 512:
            info = {"status": "generated_edge_tts", "bytes": os.path.getsize(p)}
        new_entries.append(
            {
                "chapter": "asker_ugurlama",
                "path": f"assets/audio/asker_ugurlama/{j.filename}",
                "role": j.role,
                "mood": j.mood,
                "gender": j.gender,
                "number": j.number,
                "variant": j.variant,
                "persona": j.persona.label,
                "text": j.text,
                **(info or {"status": "missing"}),
            }
        )

    combined = existing_entries + new_entries
    manifest = {
        "schema_version": 2,
        "updated_at": date.today().isoformat(),
        "chapters": sorted({e["chapter"] for e in combined}),
        "tts_provider": "edge_tts_prototype",
        "gemini_ready_script": "tool/generate_voices_gemini.py",
        "total_planned_files": len(combined),
        "entries": combined,
    }
    with open(MANIFEST_PATH, "w", encoding="utf-8") as fh:
        json.dump(manifest, fh, ensure_ascii=False, indent=2)


async def run(jobs: list[Job], all_jobs: list[Job]) -> int:
    if edge_tts is None or imageio_ffmpeg is None:
        print("HATA: 'edge_tts' veya 'imageio_ffmpeg' kurulu değil.")
        return 2

    ffmpeg_exe = imageio_ffmpeg.get_ffmpeg_exe()
    os.makedirs(OUT_DIR, exist_ok=True)
    sem = asyncio.Semaphore(6)
    results = await asyncio.gather(*(generate_one(sem, ffmpeg_exe, j) for j in jobs))

    ok_count = 0
    total_bytes = 0
    failed: list[tuple[str, str]] = []
    yenge_durs: list[tuple[str, float]] = []
    meta_by_file: dict[str, dict[str, Any]] = {}

    for job, size, dur, err in results:
        if err is None and size is not None:
            ok_count += 1
            total_bytes += size
            if job.role == "yenge" and dur is not None:
                yenge_durs.append((job.filename, dur))
            meta_by_file[job.filename] = {
                "status": "generated_edge_tts",
                "bytes": size,
                "duration_sec": round(dur, 3) if dur is not None else None,
                "duration_flag": None,
            }
        else:
            failed.append((job.filename, err or "Bilinmeyen hata"))
            meta_by_file[job.filename] = {"status": "failed", "error": err}

    merge_manifest(all_jobs, meta_by_file)
    print("-" * 78)
    print(f"Tamamlanan: {ok_count}/{len(jobs)} dosya | Toplam: {total_bytes / 1024:.1f} KB")
    if yenge_durs:
        print(f"Kına Tepsili Yenge süre kontrolü (geçiş: {YENGE_CROSSING_LIMIT_SEC:.2f}s):")
        for fn, d in yenge_durs:
            print(f"  - {fn}: {d:.2f}s (OK: {d < YENGE_CROSSING_LIMIT_SEC - 0.5})")
    if failed:
        print("Üretilemeyen satırlar:")
        for fn, e in failed:
            print(f"  - {fn}: {e}")
        return 1
    return 0


def main() -> int:
    all_jobs = build_jobs()
    jobs = all_jobs
    if "--only-missing" in sys.argv:
        jobs = [
            j for j in all_jobs
            if not (os.path.exists(os.path.join(OUT_DIR, j.filename)) and os.path.getsize(os.path.join(OUT_DIR, j.filename)) >= 512)
        ]
    print(f"Asker Uğurlaması seslendirme üretimi başlıyor: {len(jobs)} dosya -> {OUT_DIR}")
    return asyncio.run(run(jobs, all_jobs))


if __name__ == "__main__":
    sys.exit(main())
