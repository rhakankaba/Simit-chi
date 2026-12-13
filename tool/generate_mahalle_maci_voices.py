"""Mahalle Maçı (9. Ana Bölüm) karakter seslendirme üretim betiği (`edge_tts` + FFmpeg).

Mahalle Maçı bölümü için 41 replik × 3 varyant = 123 adet tek-kanal (mono),
24 kHz, 96 kbps MP3 üretir. Kesin cinsiyet ve yaş eşleşmesi uygular:
- oyuncu (çocuk): genç, ince, enerjik birkaç farklı çocuk tonu (`tr-TR-EmelNeural`)
- kaleci (çocuk): kendinden emin, atletik, oyuncudan farklı genç ton (`tr-TR-EmelNeural` + `tr-TR-AhmetNeural` genç tiz)
- bakkal (yaşlı erkek): babacan, tok yaşlı erkek tonu (`tr-TR-AhmetNeural`)
- teyze (kadın): sıcak, otoriter mahalle teyzesi (`tr-TR-EmelNeural`)
- abi (genç/orta yaşlı erkek): gür, şakacı mahalle abisi (`tr-TR-AhmetNeural`)

ÖNEMLİ LİSANS NOTU:
Varsayılan `edge_tts` prototip aşaması içindir; ticari yayın öncesinde
`tool/generate_voices_gemini.py --chapter mahalle_maci --apply` (Gemini TTS)
veya ticari lisanslı gerçek seslendirme kayıtlarıyla aynı dosya adlarını
koruyarak değiştirilebilir.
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


OUT_DIR = os.path.join("assets", "audio", "mahalle_maci")
MANIFEST_PATH = os.path.join("tool", "voice_manifest.json")
FEMALE_VOICE = "tr-TR-EmelNeural"
MALE_VOICE = "tr-TR-AhmetNeural"
FILENAME_PATTERN = re.compile(r"^[a-z0-9_]+\.mp3$")
ABI_CROSSING_LIMIT_SEC = 5.33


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
    # Oynayan, seyirci ve top getiren çocuklar: genç, ince, enerjik (6 farklı çocuk tonu)
    "oyuncu": {
        "a1": VoicePersona(
            label="oyuncu_cocuk_enerjik_1",
            voice=FEMALE_VOICE,
            pitch="+26Hz",
            rate="+16%",
            formant=1.24,
            atempo=0.90,
            eq="highpass=f=240,equalizer=f=3300:t=q:w=1.2:g=4.0",
        ),
        "a2": VoicePersona(
            label="oyuncu_cocuk_neseli_2",
            voice=FEMALE_VOICE,
            pitch="+32Hz",
            rate="+18%",
            formant=1.28,
            atempo=0.89,
            eq="highpass=f=255,equalizer=f=3500:t=q:w=1.1:g=4.5",
        ),
        "b1": VoicePersona(
            label="oyuncu_cocuk_kipir_3",
            voice=FEMALE_VOICE,
            pitch="+20Hz",
            rate="+14%",
            formant=1.18,
            atempo=0.93,
            eq="highpass=f=220,equalizer=f=3050:t=q:w=1.2:g=3.5",
        ),
        "b2": VoicePersona(
            label="oyuncu_cocuk_hizli_4",
            voice=FEMALE_VOICE,
            pitch="+36Hz",
            rate="+20%",
            formant=1.31,
            atempo=0.88,
            eq="highpass=f=265,equalizer=f=3650:t=q:w=1.1:g=4.5",
        ),
        "c1": VoicePersona(
            label="oyuncu_cocuk_atletik_5",
            voice=MALE_VOICE,
            pitch="+44Hz",
            rate="+15%",
            formant=1.36,
            atempo=0.88,
            eq="highpass=f=250,equalizer=f=3150:t=q:w=1.2:g=4.0",
        ),
        "c2": VoicePersona(
            label="oyuncu_cocuk_coskulu_6",
            voice=FEMALE_VOICE,
            pitch="+24Hz",
            rate="+22%",
            formant=1.22,
            atempo=0.91,
            eq="highpass=f=230,equalizer=f=3250:t=q:w=1.2:g=4.0",
        ),
    },
    # Kaleci çocuklar: kendinden emin, atletik, oyuncudan farklı tını/üslup
    "kaleci": {
        "a": VoicePersona(
            label="kaleci_panter_atletik",
            voice=MALE_VOICE,
            pitch="+34Hz",
            rate="+10%",
            formant=1.28,
            atempo=0.92,
            eq="highpass=f=220,equalizer=f=2800:t=q:w=1.1:g=4.0",
        ),
        "b": VoicePersona(
            label="kaleci_kendinden_emin",
            voice=FEMALE_VOICE,
            pitch="+14Hz",
            rate="+8%",
            formant=1.12,
            atempo=0.96,
            eq="highpass=f=195,equalizer=f=2600:t=q:w=1.1:g=3.5",
        ),
        "c": VoicePersona(
            label="kaleci_iddiali_genc",
            voice=MALE_VOICE,
            pitch="+38Hz",
            rate="+14%",
            formant=1.32,
            atempo=0.90,
            eq="highpass=f=235,equalizer=f=3000:t=q:w=1.2:g=4.0",
        ),
    },
    # Bakkal Amca: yaşlı erkek, babacan, tok
    "bakkal": {
        "a": VoicePersona(
            label="bakkal_yasli_babacan",
            voice=MALE_VOICE,
            pitch="-18Hz",
            rate="-8%",
            formant=0.88,
            atempo=1.06,
            eq="bass=g=4.5:f=155,lowpass=f=3500,equalizer=f=1450:t=q:w=1.1:g=2.5",
        ),
        "b": VoicePersona(
            label="bakkal_samimi_esnaf",
            voice=MALE_VOICE,
            pitch="-12Hz",
            rate="-4%",
            formant=0.91,
            atempo=1.04,
            eq="bass=g=3.5:f=165,lowpass=f=3750,equalizer=f=1650:t=q:w=1.2:g=2.5",
        ),
        "c": VoicePersona(
            label="bakkal_sert_ama_babacan",
            voice=MALE_VOICE,
            pitch="-22Hz",
            rate="-2%",
            formant=0.85,
            atempo=1.08,
            eq="bass=g=5.0:f=145,lowpass=f=3350,equalizer=f=1350:t=q:w=1.1:g=3.0",
        ),
    },
    # Balkondaki Teyze: kadın, sıcak, otoriter
    "teyze": {
        "a": VoicePersona(
            label="teyze_balkon_sicak",
            voice=FEMALE_VOICE,
            pitch="-4Hz",
            rate="+6%",
            formant=0.96,
            atempo=1.04,
            eq="bass=g=2.5:f=185,equalizer=f=2300:t=q:w=1.2:g=3.0",
        ),
        "b": VoicePersona(
            label="teyze_balkon_otoriter",
            voice=FEMALE_VOICE,
            pitch="-10Hz",
            rate="+10%",
            formant=0.92,
            atempo=1.07,
            eq="bass=g=3.0:f=175,equalizer=f=2150:t=q:w=1.1:g=3.5",
        ),
        "c": VoicePersona(
            label="teyze_balkon_anac",
            voice=FEMALE_VOICE,
            pitch="+6Hz",
            rate="+8%",
            formant=1.03,
            atempo=1.00,
            eq="highpass=f=175,equalizer=f=2650:t=q:w=1.1:g=3.0",
        ),
    },
    # Mahalle Abisi: genç/orta yaşlı erkek, gür, şakacı, yüksek enerjili
    "abi": {
        "a": VoicePersona(
            label="abi_gur_sakaci",
            voice=MALE_VOICE,
            pitch="-6Hz",
            rate="+8%",
            formant=0.95,
            atempo=1.04,
            eq="bass=g=4.0:f=160,equalizer=f=2100:t=q:w=1.1:g=3.5",
        ),
        "b": VoicePersona(
            label="abi_babayigit_tok",
            voice=MALE_VOICE,
            pitch="-12Hz",
            rate="+6%",
            formant=0.91,
            atempo=1.06,
            eq="bass=g=5.0:f=145,equalizer=f=1900:t=q:w=1.1:g=3.5",
        ),
        "c": VoicePersona(
            label="abi_keyifli_mahalle",
            voice=MALE_VOICE,
            pitch="-2Hz",
            rate="+12%",
            formant=0.98,
            atempo=1.02,
            eq="bass=g=3.0:f=170,equalizer=f=2350:t=q:w=1.2:g=3.5",
        ),
    },
}

# `lib/data/mahalle_maci_voice_lines.dart` ile birebir aynı 41 replik:
OYUNCU_THANKS: list[str] = [
    "Tam isabet.",
    "Muz orta kestin.",
    "Adrese teslim.",
    "Abi, 10 numarasın!",
    "Seni takıma aldık!",
    "Simit varken maç durur!",
    "İşte bu gol!",
    "Raket gibi elin var.",
    "Koordinat mı girdin?",
    "Eline sağlık.",
]

OYUNCU_MISS: list[str] = [
    "Iskaladın abi!",
    "Hakem, faul!",
    "Çaylak gibi atıyorsun!",
    "Yine mi top ayağa geldi?",
    "Kör müsün?",
    "Gözler bozuk sanırım.",
    "Ofsayt!",
    "Büyüyünce dövcem seni.",
    "Bomba atsaydın!",
]

KALECI_THANKS: list[str] = [
    "Gol değil, simit yerim.",
    "Bunu da kurtardım.",
    "Panter gibiyim.",
    "Benden kaçmaz.",
    "Elimden kurtulamaz.",
]

KALECI_MISS: list[str] = [
    "Simitle gol atılmaz.",
    "Çatala astın.",
    "Bu sayılmaz.",
    "Top olsa kurtarırdım.",
]

BAKKAL_THANKS: list[str] = [
    "Eline sağlık paşam.",
    "Çay da hazır.",
    "Sağ ol güzelim.",
]

BAKKAL_MISS: list[str] = [
    "Keserim topunuzu!",
    "Vitrine gelecekti!",
    "Başka yerde oynayın topunuzu!",
]

TEYZE_THANKS: list[str] = [
    "Eline sağlık yavrum.",
    "Terli terli su içmeyin.",
    "Simitten sonra eve gelin.",
]

TEYZE_MISS: list[str] = [
    "Çabuk eve!",
    "Ezan okundu, neredesiniz?",
    "Cam kırılacaktı!",
]

ABI_OBSTACLE: list[str] = [
    "At bakayım abinin kıllı göğsüne!",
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
        for idx, text in enumerate(texts, start=1):
            for variant in ("a", "b", "c"):
                fname = f"mahalle_{role}_{mood}_{idx:02d}_{variant}.mp3"
                if not FILENAME_PATTERN.match(fname):
                    raise ValueError(f"Geçersiz dosya adı: {fname}")
                if role == "oyuncu":
                    pkey = f"{variant}{1 if idx % 2 == 1 else 2}"
                    persona = PERSONAS["oyuncu"][pkey]
                else:
                    persona = PERSONAS[role][variant]
                jobs.append(
                    Job(
                        role=role,
                        mood=mood,
                        gender=gender,
                        number=idx,
                        variant=variant,
                        text=text,
                        filename=fname,
                        persona=persona,
                    )
                )

    add_group("oyuncu", "thanks", "child", OYUNCU_THANKS)
    add_group("oyuncu", "miss", "child", OYUNCU_MISS)
    add_group("kaleci", "thanks", "child", KALECI_THANKS)
    add_group("kaleci", "miss", "child", KALECI_MISS)
    add_group("bakkal", "thanks", "male", BAKKAL_THANKS)
    add_group("bakkal", "miss", "male", BAKKAL_MISS)
    add_group("teyze", "thanks", "female", TEYZE_THANKS)
    add_group("teyze", "miss", "female", TEYZE_MISS)
    add_group("abi", "obstacle", "male", ABI_OBSTACLE)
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
        raise RuntimeError(f"ffmpeg hatası: {(res.stderr or '').strip()[:260]}")
    return probe_duration_sec(ffmpeg_exe, out_path)


async def generate_one(
    sem: asyncio.Semaphore,
    ffmpeg_exe: str,
    job: Job,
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
            print(f"[OK] {job.filename:42s} ({size:6d} B, {dur_str}) <- {job.text}")
            return job, size, dur, None
        except Exception as exc:
            if os.path.exists(out_path) and os.path.getsize(out_path) < 512:
                os.remove(out_path)
            print(f"[HATA] {job.filename:40s} <- {exc}")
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
                    "mahalle_maci"
                    if "mahalle_maci" in str(item.get("path", ""))
                    else "altin_gunu"
                )
                if ch != "mahalle_maci":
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
                "chapter": "mahalle_maci",
                "path": f"assets/audio/mahalle_maci/{j.filename}",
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
    if edge_tts is None:
        print("HATA: 'edge_tts' paketi kurulu değil. Sahte/boş MP3 üretilmedi.")
        return 2
    if imageio_ffmpeg is None:
        print("HATA: 'imageio_ffmpeg' paketi kurulu değil. Sahte/boş MP3 üretilmedi.")
        return 2

    ffmpeg_exe = imageio_ffmpeg.get_ffmpeg_exe()
    os.makedirs(OUT_DIR, exist_ok=True)
    sem = asyncio.Semaphore(5)

    results = await asyncio.gather(*(generate_one(sem, ffmpeg_exe, j) for j in jobs))

    ok_count = 0
    total_bytes = 0
    failed: list[tuple[str, str]] = []
    flagged: list[tuple[str, str]] = []
    abi_durations: list[tuple[str, float]] = []
    meta_by_file: dict[str, dict[str, Any]] = {}

    for job, size, dur, err in results:
        if err is None and size is not None:
            ok_count += 1
            total_bytes += size
            flag: str | None = None
            if dur is not None:
                if job.role == "abi":
                    abi_durations.append((job.filename, dur))
                if dur < 0.35:
                    flag = f"COK_KISA ({dur:.2f}s)"
                    flagged.append((job.filename, flag))
                elif dur > 6.5:
                    flag = f"COK_UZUN ({dur:.2f}s)"
                    flagged.append((job.filename, flag))
                elif job.role == "abi" and dur > (ABI_CROSSING_LIMIT_SEC - 0.5):
                    flag = f"ABI_GECIS_SURESINE_YAKIN ({dur:.2f}s / {ABI_CROSSING_LIMIT_SEC:.2f}s)"
                    flagged.append((job.filename, flag))
            meta_by_file[job.filename] = {
                "status": "generated_edge_tts",
                "bytes": size,
                "duration_sec": round(dur, 3) if dur is not None else None,
                "duration_flag": flag,
            }
        else:
            failed.append((job.filename, err or "Bilinmeyen hata"))
            meta_by_file[job.filename] = {"status": "failed", "error": err}

    merge_manifest(all_jobs, meta_by_file)

    print("-" * 78)
    print(
        f"Tamamlanan: {ok_count}/{len(jobs)} dosya | "
        f"Toplam ses boyutu: {total_bytes / 1024:.1f} KB ({total_bytes / (1024 * 1024):.2f} MB)"
    )
    if abi_durations:
        print(f"Mahalle Abisi süre kontrolü (geçiş süresi: {ABI_CROSSING_LIMIT_SEC:.2f}s):")
        for fn, d in abi_durations:
            print(f"  - {fn}: {d:.2f}s (OK: {d < ABI_CROSSING_LIMIT_SEC - 0.5})")
    if flagged:
        print("Süre uyarısı alan dosyalar:")
        for fname, fl in flagged:
            print(f"  - {fname}: {fl}")
    if failed:
        print("Üretilemeyen satırlar:")
        for fname, err in failed:
            print(f"  - {fname}: {err}")
        return 1
    return 0


def main() -> int:
    all_jobs = build_jobs()
    jobs = all_jobs
    if "--only-missing" in sys.argv:
        jobs = [
            j
            for j in all_jobs
            if not (
                os.path.exists(os.path.join(OUT_DIR, j.filename))
                and os.path.getsize(os.path.join(OUT_DIR, j.filename)) >= 512
            )
        ]
    print(f"Mahalle Maçı seslendirme üretimi başlıyor: {len(jobs)} dosya -> {OUT_DIR}")
    return asyncio.run(run(jobs, all_jobs))


if __name__ == "__main__":
    sys.exit(main())
