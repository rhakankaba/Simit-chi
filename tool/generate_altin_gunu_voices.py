"""Altın Günü (8. Ana Bölüm) karakter seslendirme üretim betiği (`edge_tts` + FFmpeg).

Yalnızca Altın Günü bölümü için 168 adet tek-kanal (mono), 24 kHz, 96 kbps MP3
üretir. Tüm roller (ev_sahibi, teyze, kayinvalide, cocuk) kadın ve çocuk tonlu
kişilik filtreleriyle seslendirilir; erkek ses KULLANILMAZ.

ÖNEMLİ LİSANS NOTU:
Varsayılan `EdgeTtsEngine` geliştirme/prototip aşaması içindir; ticari yayın
öncesinde `tool/generate_voices_gemini.py` (Gemini TTS) veya ticari lisanslı
gerçek seslendirme kayıtlarıyla aynı dosya adlarını koruyarak değiştirilebilir.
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


OUT_DIR = os.path.join("assets", "audio", "altin_gunu")
MANIFEST_PATH = os.path.join("tool", "voice_manifest.json")
FEMALE_VOICE = "tr-TR-EmelNeural"
FILENAME_PATTERN = re.compile(r"^[a-z0-9_]+\.mp3$")


@dataclass(frozen=True)
class VoicePersona:
    label: str
    voice: str
    pitch: str
    rate: str
    formant: float
    atempo: float
    eq: str


# Tüm rollerde yalnızca kadın / çocuk tonları (erkek ses YOK!):
PERSONAS: dict[str, dict[str, VoicePersona]] = {
    "ev_sahibi": {
        "a": VoicePersona(
            label="ev_sahibi_sicak_otoriter",
            voice=FEMALE_VOICE,
            pitch="-4Hz",
            rate="+4%",
            formant=0.96,
            atempo=1.05,
            eq="bass=g=2.5:f=190,equalizer=f=2200:t=q:w=1.2:g=2.5",
        ),
        "b": VoicePersona(
            label="ev_sahibi_misafirperver",
            voice=FEMALE_VOICE,
            pitch="+6Hz",
            rate="+8%",
            formant=1.03,
            atempo=1.00,
            eq="highpass=f=180,equalizer=f=2650:t=q:w=1.1:g=3",
        ),
        "c": VoicePersona(
            label="ev_sahibi_net_hakim",
            voice=FEMALE_VOICE,
            pitch="-10Hz",
            rate="+10%",
            formant=0.92,
            atempo=1.08,
            eq="bass=g=3:f=180,lowpass=f=4100,equalizer=f=2000:t=q:w=1.2:g=2.5",
        ),
    },
    # Teyze rolü: 6 farklı kadın sesi (tek/çift satırlar × a/b/c varyantları)
    "teyze": {
        "a1": VoicePersona(
            label="teyze_neseli_1",
            voice=FEMALE_VOICE,
            pitch="+10Hz",
            rate="+10%",
            formant=1.07,
            atempo=0.98,
            eq="highpass=f=185,equalizer=f=2800:t=q:w=1.1:g=3.5",
        ),
        "a2": VoicePersona(
            label="teyze_canli_2",
            voice=FEMALE_VOICE,
            pitch="+18Hz",
            rate="+14%",
            formant=1.13,
            atempo=0.95,
            eq="highpass=f=205,equalizer=f=3100:t=q:w=1.1:g=4",
        ),
        "b1": VoicePersona(
            label="teyze_alayci_3",
            voice=FEMALE_VOICE,
            pitch="+2Hz",
            rate="+12%",
            formant=1.01,
            atempo=1.02,
            eq="highpass=f=170,equalizer=f=2450:t=q:w=1.2:g=3",
        ),
        "b2": VoicePersona(
            label="teyze_esprili_4",
            voice=FEMALE_VOICE,
            pitch="+14Hz",
            rate="+16%",
            formant=1.10,
            atempo=0.97,
            eq="highpass=f=195,equalizer=f=2950:t=q:w=1.1:g=3.5",
        ),
        "c1": VoicePersona(
            label="teyze_sitemli_5",
            voice=FEMALE_VOICE,
            pitch="-8Hz",
            rate="+6%",
            formant=0.94,
            atempo=1.06,
            eq="bass=g=2.5:f=195,lowpass=f=3950,equalizer=f=1950:t=q:w=1.1:g=2.5",
        ),
        "c2": VoicePersona(
            label="teyze_olgun_6",
            voice=FEMALE_VOICE,
            pitch="-14Hz",
            rate="+4%",
            formant=0.90,
            atempo=1.10,
            eq="bass=g=3.5:f=180,lowpass=f=3750,equalizer=f=1750:t=q:w=1.1:g=2.5",
        ),
    },
    # Kayınvalide: yaşlı kadın, yavaş, baskın ama şefkatli
    "kayinvalide": {
        "a": VoicePersona(
            label="kayinvalide_agirbasli",
            voice=FEMALE_VOICE,
            pitch="-18Hz",
            rate="-10%",
            formant=0.86,
            atempo=1.08,
            eq="bass=g=4.5:f=165,lowpass=f=3500,equalizer=f=1500:t=q:w=1.1:g=2.5",
        ),
        "b": VoicePersona(
            label="kayinvalide_sefkatli",
            voice=FEMALE_VOICE,
            pitch="-14Hz",
            rate="-8%",
            formant=0.89,
            atempo=1.05,
            eq="bass=g=3.5:f=175,lowpass=f=3650,equalizer=f=1650:t=q:w=1.2:g=2",
        ),
        "c": VoicePersona(
            label="kayinvalide_baskin",
            voice=FEMALE_VOICE,
            pitch="-22Hz",
            rate="-6%",
            formant=0.84,
            atempo=1.10,
            eq="bass=g=5:f=155,lowpass=f=3400,equalizer=f=1450:t=q:w=1.1:g=3",
        ),
    },
    # Çocuklar: genç, ince, enerjik, hızlı
    "cocuk": {
        "a": VoicePersona(
            label="cocuk_enerjik_1",
            voice=FEMALE_VOICE,
            pitch="+30Hz",
            rate="+18%",
            formant=1.26,
            atempo=0.90,
            eq="highpass=f=250,equalizer=f=3350:t=q:w=1.2:g=4.5",
        ),
        "b": VoicePersona(
            label="cocuk_ince_2",
            voice=FEMALE_VOICE,
            pitch="+36Hz",
            rate="+22%",
            formant=1.32,
            atempo=0.88,
            eq="highpass=f=270,equalizer=f=3600:t=q:w=1.1:g=5",
        ),
        "c": VoicePersona(
            label="cocuk_hizli_3",
            voice=FEMALE_VOICE,
            pitch="+26Hz",
            rate="+20%",
            formant=1.22,
            atempo=0.92,
            eq="highpass=f=240,equalizer=f=3200:t=q:w=1.2:g=4",
        ),
    },
}


WOMAN_THANKS: list[str] = [
    "Aferin kuzum.",
    "Gel kısır ye evladım.",
    "Böreğin de tadına bak.",
    "Sen kimin oğlusun bakayım?",
    "Maşallah, pek de tatlısın.",
    "Filinti gibi çocuk.",
    "Nazar değmesin ayol.",
    "Çay verin evladıma.",
    "Nazar değmesin sana.",
]

WOMAN_MISS: list[str] = [
    "Halılarım susam oldu.",
    "Yavaş ol çocuğum.",
    "Mikrop seni!",
    "Geliyo beşkardeş!",
    "Alırım ayağımın altına.",
    "Çaylar dökülecekti.",
    "Evladım, dikkat etsene.",
    "Ellerin temiz mi senin?",
    "Börekler düştü.",
]

CHILD_GRAB: list[str] = [
    "Alıp kaçtım bile!",
    "Bu benim hakkım!",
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
                fname = f"altin_{role}_{mood}_{idx:02d}_{variant}.mp3"
                if not FILENAME_PATTERN.match(fname):
                    raise ValueError(f"Geçersiz dosya adı: {fname}")
                if role == "teyze":
                    pkey = f"{variant}{1 if idx % 2 == 1 else 2}"
                    persona = PERSONAS["teyze"][pkey]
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

    for woman_role in ("ev_sahibi", "teyze", "kayinvalide"):
        add_group(woman_role, "thanks", "female", WOMAN_THANKS)
        add_group(woman_role, "miss", "female", WOMAN_MISS)
    add_group("cocuk", "grab", "child", CHILD_GRAB)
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
    meta_by_file: dict[str, dict[str, Any]] = {}

    for job, size, dur, err in results:
        if err is None and size is not None:
            ok_count += 1
            total_bytes += size
            flag: str | None = None
            if dur is not None and dur < 0.35:
                flag = f"COK_KISA ({dur:.2f}s)"
                flagged.append((job.filename, flag))
            elif dur is not None and dur > 6.5:
                flag = f"COK_UZUN ({dur:.2f}s)"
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

    # Manifesti gerçek dosya bilgileriyle güncelle
    entries = []
    for j in all_jobs:
        p = os.path.join(OUT_DIR, j.filename)
        info = meta_by_file.get(j.filename)
        if info is None and os.path.exists(p) and os.path.getsize(p) >= 512:
            info = {"status": "generated_edge_tts", "bytes": os.path.getsize(p)}
        entries.append(
            {
                "path": f"assets/audio/altin_gunu/{j.filename}",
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

    manifest = {
        "schema_version": 1,
        "updated_at": date.today().isoformat(),
        "chapter": "altin_gunu",
        "tts_provider": "edge_tts_prototype",
        "gemini_ready_script": "tool/generate_voices_gemini.py",
        "total_planned_files": len(all_jobs),
        "entries": entries,
    }
    with open(MANIFEST_PATH, "w", encoding="utf-8") as fh:
        json.dump(manifest, fh, ensure_ascii=False, indent=2)

    print("-" * 78)
    print(
        f"Tamamlanan: {ok_count}/{len(jobs)} dosya | "
        f"Toplam ses boyutu: {total_bytes / 1024:.1f} KB ({total_bytes / (1024 * 1024):.2f} MB)"
    )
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
    print(f"Altın Günü seslendirme üretimi başlıyor: {len(jobs)} dosya -> {OUT_DIR}")
    return asyncio.run(run(jobs, all_jobs))


if __name__ == "__main__":
    sys.exit(main())
