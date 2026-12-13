"""Göl Kenarı Pikniği karakter seslendirme üretim betiği.

Mevcut `tool/generate_voices.py` betiğine dokunmadan yalnızca Piknik bölümü için
84 adet tek-kanal (mono), 24 kHz, 96 kbps MP3 karakter repliği üretir.

ÖNEMLİ LİSANS NOTU:
Varsayılan `EdgeTtsEngine` geliştirme ve prototip aşaması içindir; ticari yayın
öncesinde `TtsEngine` sınıfı ticari lisanslı bir TTS servisiyle (Azure Speech,
Google Cloud TTS, ElevenLabs vb.) veya gerçek seslendirme kayıtlarıyla aynı dosya
adlarını koruyarak tek noktadan değiştirilebilir.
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
except ImportError:  # pragma: no cover - runtime guard
    edge_tts = None  # type: ignore[assignment]

try:
    import imageio_ffmpeg
except ImportError:  # pragma: no cover - runtime guard
    imageio_ffmpeg = None  # type: ignore[assignment]


OUT_DIR = os.path.join("assets", "audio", "piknik")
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
    """TTS motoru soyutlaması — ticari TTS veya gerçek kayıtla tek yerden değiştirilebilir."""

    @abc.abstractmethod
    async def synthesize_raw(self, text: str, persona: VoicePersona, out_path: str) -> None:
        """Ham konuşma sesini `out_path` konumuna üretir."""


class EdgeTtsEngine(TtsEngine):
    """Varsayılan geliştirme motoru: Microsoft Edge TTS (`edge_tts`)."""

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


# Her rol için ayrı persona varyantları:
# - enisete: kalın ve gür (2 varyant: a, b)
# - sofra_erkek: orta ve samimi (2 varyant: a, b)
# - sofra_kadin: sıcak ve tiz (2 varyant: a, b)
# - cocuk: mümkün olduğunca ince ve hızlı/enerjik (3 varyant: a, b, c)
# - hamak: yaşlı, yavaş ve boğuk/rahat (2 varyant: a, b)
ROLE_PERSONAS: dict[str, dict[str, VoicePersona]] = {
    "enisete": {
        "a": VoicePersona(
            voice=MALE_VOICE,
            pitch="-18Hz",
            rate="+8%",
            formant=0.84,
            atempo=1.24,
            eq="bass=g=6:f=130,equalizer=f=2100:t=q:w=1.2:g=3",
        ),
        "b": VoicePersona(
            voice=MALE_VOICE,
            pitch="-24Hz",
            rate="+12%",
            formant=0.81,
            atempo=1.30,
            eq="bass=g=7:f=115,lowpass=f=3900,equalizer=f=1800:t=q:w=1.1:g=2",
        ),
    },
    "sofra_erkek": {
        "a": VoicePersona(
            voice=MALE_VOICE,
            pitch="-4Hz",
            rate="+12%",
            formant=0.95,
            atempo=1.12,
            eq="bass=g=2:f=160,equalizer=f=2300:t=q:w=1.2:g=3",
        ),
        "b": VoicePersona(
            voice=MALE_VOICE,
            pitch="+4Hz",
            rate="+16%",
            formant=1.02,
            atempo=1.06,
            eq="highpass=f=140,equalizer=f=1900:t=q:w=1.1:g=4",
        ),
    },
    "sofra_kadin": {
        "a": VoicePersona(
            voice=FEMALE_VOICE,
            pitch="+8Hz",
            rate="+10%",
            formant=1.06,
            atempo=1.00,
            eq="highpass=f=170,equalizer=f=2500:t=q:w=1.2:g=3,bass=g=1.5:f=210",
        ),
        "b": VoicePersona(
            voice=FEMALE_VOICE,
            pitch="+15Hz",
            rate="+15%",
            formant=1.12,
            atempo=0.96,
            eq="highpass=f=195,equalizer=f=2800:t=q:w=1.2:g=4",
        ),
    },
    "cocuk": {
        "a": VoicePersona(
            voice=FEMALE_VOICE,
            pitch="+26Hz",
            rate="+18%",
            formant=1.24,
            atempo=0.90,
            eq="highpass=f=240,equalizer=f=3200:t=q:w=1.2:g=4",
        ),
        "b": VoicePersona(
            voice=FEMALE_VOICE,
            pitch="+34Hz",
            rate="+22%",
            formant=1.30,
            atempo=0.88,
            eq="highpass=f=260,equalizer=f=3500:t=q:w=1.1:g=5",
        ),
        "c": VoicePersona(
            voice=MALE_VOICE,
            pitch="+38Hz",
            rate="+20%",
            formant=1.32,
            atempo=0.86,
            eq="highpass=f=250,equalizer=f=3000:t=q:w=1.2:g=4",
        ),
    },
    "hamak": {
        "a": VoicePersona(
            voice=MALE_VOICE,
            pitch="-14Hz",
            rate="-12%",
            formant=0.86,
            atempo=1.08,
            eq="lowpass=f=2800,bass=g=5:f=135,tremolo=f=5.2:d=0.14",
        ),
        "b": VoicePersona(
            voice=MALE_VOICE,
            pitch="-20Hz",
            rate="-16%",
            formant=0.82,
            atempo=1.12,
            eq="lowpass=f=2500,bass=g=6:f=120,equalizer=f=850:t=q:w=1.2:g=3",
        ),
    },
}


# (role_slug, mood, number, text, variants)
PIKNIK_LINES: Sequence[tuple[str, str, int, str, tuple[str, ...]]] = (
    # A) MANGALDAKİ ENİŞTE
    ("enisete", "thanks", 1, "Köfteler hazır!", ("a", "b")),
    ("enisete", "thanks", 2, "Sana da ayırdım koçum.", ("a", "b")),
    ("enisete", "thanks", 3, "Al bir kanat, bir yerin şişmesin.", ("a", "b")),
    ("enisete", "miss", 1, "Mangalı devireceksin!", ("a", "b")),
    ("enisete", "miss", 2, "Közleri dağıttın!", ("a", "b")),
    ("enisete", "miss", 3, "Dikkat et be gülüm.", ("a", "b")),
    # B1) SOFRADAKİ KADINLAR
    ("sofra_kadin", "thanks", 1, "Maşallah sana.", ("a", "b")),
    ("sofra_kadin", "thanks", 2, "Gel bir çay iç.", ("a", "b")),
    ("sofra_kadin", "thanks", 3, "Çaya yetiştirdin.", ("a", "b")),
    ("sofra_kadin", "thanks", 4, "Peynirler de benden.", ("a", "b")),
    ("sofra_kadin", "miss", 1, "Ayranı döktün!", ("a", "b")),
    ("sofra_kadin", "miss", 2, "Salatanın içine düştü!", ("a", "b")),
    ("sofra_kadin", "miss", 3, "Ezelin annesi daha iyi atar.", ("a", "b")),
    ("sofra_kadin", "miss", 4, "Çaylar döküldü!", ("a", "b")),
    # B2) SOFRADAKİ ERKEKLER
    ("sofra_erkek", "thanks", 1, "Çaya yetiştirdin.", ("a", "b")),
    ("sofra_erkek", "thanks", 2, "Eline sağlık delikanlı.", ("a", "b")),
    ("sofra_erkek", "thanks", 3, "Bravo yiğido.", ("a", "b")),
    ("sofra_erkek", "thanks", 4, "İyisin hemşerim.", ("a", "b")),
    ("sofra_erkek", "thanks", 5, "Mangal öncesi iyi oldu.", ("a", "b")),
    ("sofra_erkek", "miss", 1, "Ayranı döktün!", ("a", "b")),
    ("sofra_erkek", "miss", 2, "Dikkat et hergele!", ("a", "b")),
    ("sofra_erkek", "miss", 3, "Kafama geldi!", ("a", "b")),
    # C) TOP OYNAYAN ÇOCUKLAR (3 varyant)
    ("cocuk", "thanks", 1, "Abi, 10 numarasın!", ("a", "b", "c")),
    ("cocuk", "thanks", 2, "Simidin olayım, at beni!", ("a", "b", "c")),
    ("cocuk", "thanks", 3, "İşte bu gol!", ("a", "b", "c")),
    ("cocuk", "thanks", 4, "Teknik baya iyi.", ("a", "b", "c")),
    ("cocuk", "miss", 1, "Iskaladın!", ("a", "b", "c")),
    ("cocuk", "miss", 2, "Ben daha iyi atarım.", ("a", "b", "c")),
    ("cocuk", "miss", 3, "Kol bozuk.", ("a", "b", "c")),
    ("cocuk", "miss", 4, "Şerefinle limon sat.", ("a", "b", "c")),
    # D) HAMAKTAKİ DAYI
    ("hamak", "thanks", 1, "Beni bile tutturdun.", ("a", "b")),
    ("hamak", "thanks", 2, "Sallanırken nasıl yakaladın?", ("a", "b")),
    ("hamak", "thanks", 3, "Tebrik ederim yeğenim.", ("a", "b")),
    ("hamak", "thanks", 4, "Bu çocuk birisi mi?", ("a", "b")),
    ("hamak", "miss", 1, "Frizbi mi atıyorsun?", ("a", "b")),
    ("hamak", "miss", 2, "Fizik bilgin hiç yok.", ("a", "b")),
    ("hamak", "miss", 3, "İşteki ilk günün mü?", ("a", "b")),
    ("hamak", "miss", 4, "Çarpılırsın bak.", ("a", "b")),
)


def build_filename(role: str, mood: str, number: int, variant: str) -> str:
    name = f"piknik_{role}_{mood}_{number:02d}_{variant}.mp3"
    if not FILENAME_PATTERN.match(name):
        raise ValueError(f"Geçersiz dosya adı: {name}")
    return name


def process_with_ffmpeg(ffmpeg_exe: str, raw_mp3: str, out_mp3: str, persona: VoicePersona) -> None:
    sr = 24000  # >= 16 kHz garanti
    shifted_sr = int(sr * persona.formant)
    af = (
        f"aresample={sr},"
        f"asetrate={shifted_sr},"
        f"aresample={sr},"
        f"atempo={persona.atempo:.2f},"
        f"{persona.eq},"
        f"silenceremove=start_periods=1:start_silence=0.02:start_threshold=-42dB,"
        f"areverse,silenceremove=start_periods=1:start_silence=0.03:start_threshold=-42dB,areverse,"
        f"loudnorm=I=-15:TP=-1.5:LRA=9"
    )
    cmd = [
        ffmpeg_exe,
        "-y",
        "-i",
        raw_mp3,
        "-ac",
        "1",  # mono
        "-ar",
        str(sr),
        "-af",
        af,
        "-c:a",
        "libmp3lame",
        "-b:a",
        "96k",
        out_mp3,
    ]
    subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    if not os.path.exists(out_mp3) or os.path.getsize(out_mp3) < 512:
        if os.path.exists(out_mp3):
            os.remove(out_mp3)
        raise RuntimeError(f"Üretilen ses dosyası geçersiz/boş: {out_mp3}")


async def generate_all(engine: TtsEngine, force: bool = False) -> int:
    if imageio_ffmpeg is None:
        print("HATA: imageio_ffmpeg paketi kurulu değil (pip install imageio-ffmpeg).", file=sys.stderr)
        return 1
    ffmpeg_exe = imageio_ffmpeg.get_ffmpeg_exe()
    os.makedirs(OUT_DIR, exist_ok=True)

    tasks_meta: list[tuple[str, str, str, VoicePersona]] = []
    for role, mood, number, text, variants in PIKNIK_LINES:
        for variant in variants:
            fname = build_filename(role, mood, number, variant)
            persona = ROLE_PERSONAS[role][variant]
            tasks_meta.append((fname, role, text, persona))

    sem = asyncio.Semaphore(4)
    failures: list[tuple[str, str, str]] = []
    produced = 0

    with tempfile.TemporaryDirectory() as tmpdir:

        async def _worker(fname: str, role: str, text: str, persona: VoicePersona) -> None:
            nonlocal produced
            out_path = os.path.join(OUT_DIR, fname)
            if not force and os.path.exists(out_path) and os.path.getsize(out_path) >= 512:
                produced += 1
                return
            raw_path = os.path.join(tmpdir, f"raw_{fname}")
            async with sem:
                last_err: Exception | None = None
                for attempt in range(3):
                    try:
                        await engine.synthesize_raw(text, persona, raw_path)
                        if not os.path.exists(raw_path) or os.path.getsize(raw_path) < 256:
                            raise RuntimeError("TTS boş çıktı döndürdü")
                        process_with_ffmpeg(ffmpeg_exe, raw_path, out_path, persona)
                        produced += 1
                        print(f"[OK] {fname:38} -> {text}")
                        return
                    except Exception as exc:  # noqa: BLE001
                        last_err = exc
                        if os.path.exists(out_path):
                            os.remove(out_path)
                        await asyncio.sleep(0.7 * (attempt + 1))
                failures.append((fname, text, str(last_err)))
                print(f"[HATA] {fname:36} -> {last_err}", file=sys.stderr)

        await asyncio.gather(*(_worker(*item) for item in tasks_meta))

    total_bytes = 0
    existing_count = 0
    for fname, _, _, _ in tasks_meta:
        p = os.path.join(OUT_DIR, fname)
        if os.path.exists(p) and os.path.getsize(p) >= 512:
            existing_count += 1
            total_bytes += os.path.getsize(p)

    print(
        f"\nÖZET: {existing_count}/{len(tasks_meta)} piknik ses dosyası hazır | "
        f"Toplam boyut: {total_bytes / 1024:.1f} KB ({total_bytes / (1024 * 1024):.2f} MB)"
    )
    if failures:
        print(f"BAŞARISIZ ({len(failures)} dosya — boş dosya üretilmedi):", file=sys.stderr)
        for fname, text, err in failures:
            print(f"  - {fname} ({text}): {err}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    force_flag = "--force" in sys.argv
    sys.exit(asyncio.run(generate_all(EdgeTtsEngine(), force=force_flag)))
