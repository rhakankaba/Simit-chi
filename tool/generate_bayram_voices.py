"""Bayram Sabahı karakter ve engel seslendirme üretim betiği.

Mevcut ses betiklerine dokunmadan yalnızca Bayram Sabahı bölümü için
112 adet tek-kanal (mono), 24 kHz, 96 kbps MP3 replik üretir.
Kurbanlık koyun ve acemi kasap dışındaki tüm roller kadın/erkek olarak ayrılır;
her rol kendi ton, pitch, formant ve EQ ayarlarıyla 2 farklı ses varyantında
seslendirilir.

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


OUT_DIR = os.path.join("assets", "audio", "bayram")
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
    # 1A) Balkon & Mahalle Kadınları (a: sıcak olgun teyze, b: neşeli genç abla)
    "mahalle_kadin": {
        "a": VoicePersona(
            voice=FEMALE_VOICE,
            pitch="-6Hz",
            rate="+6%",
            formant=0.95,
            atempo=1.06,
            eq="bass=g=2.5:f=195,equalizer=f=2200:t=q:w=1.2:g=2.5",
        ),
        "b": VoicePersona(
            voice=FEMALE_VOICE,
            pitch="+14Hz",
            rate="+14%",
            formant=1.11,
            atempo=0.97,
            eq="highpass=f=195,equalizer=f=2950:t=q:w=1.1:g=3.5",
        ),
    },
    # 1B) Balkon & Mahalle Erkekleri (a: babacan yaşlı amca, b: esprili orta yaşlı komşu)
    "mahalle_erkek": {
        "a": VoicePersona(
            voice=MALE_VOICE,
            pitch="-16Hz",
            rate="+4%",
            formant=0.87,
            atempo=1.14,
            eq="bass=g=4.5:f=130,lowpass=f=3600,equalizer=f=1550:t=q:w=1.1:g=2.5",
        ),
        "b": VoicePersona(
            voice=MALE_VOICE,
            pitch="+8Hz",
            rate="+14%",
            formant=1.05,
            atempo=1.04,
            eq="highpass=f=145,equalizer=f=2400:t=q:w=1.2:g=3.5",
        ),
    },
    # 2A) Dağılan Cemaat Kadınları (a: ağırbaşlı yaşlı teyze, b: telaşlı komşu kadın)
    "cemaat_kadin": {
        "a": VoicePersona(
            voice=FEMALE_VOICE,
            pitch="-14Hz",
            rate="+2%",
            formant=0.89,
            atempo=1.12,
            eq="bass=g=3.5:f=180,lowpass=f=3850,equalizer=f=1800:t=q:w=1.1:g=2",
        ),
        "b": VoicePersona(
            voice=FEMALE_VOICE,
            pitch="+6Hz",
            rate="+16%",
            formant=1.04,
            atempo=1.02,
            eq="highpass=f=180,equalizer=f=2650:t=q:w=1.1:g=3.5",
        ),
    },
    # 2B) Dağılan Cemaat Erkekleri (a: tok sesli hacı dede, b: canlı delikanlı/amca)
    "cemaat_erkek": {
        "a": VoicePersona(
            voice=MALE_VOICE,
            pitch="-22Hz",
            rate="+2%",
            formant=0.83,
            atempo=1.18,
            eq="bass=g=6:f=115,lowpass=f=3500,equalizer=f=1400:t=q:w=1.1:g=2.5",
        ),
        "b": VoicePersona(
            voice=MALE_VOICE,
            pitch="-2Hz",
            rate="+14%",
            formant=0.97,
            atempo=1.08,
            eq="highpass=f=135,equalizer=f=2150:t=q:w=1.2:g=3",
        ),
    },
    # 3) İmam: derin, vakur, tok ve rezonanslı erkek sesi
    "imam": {
        "a": VoicePersona(
            voice=MALE_VOICE,
            pitch="-26Hz",
            rate="-4%",
            formant=0.79,
            atempo=1.18,
            eq="bass=g=7:f=110,lowpass=f=3600,equalizer=f=1500:t=q:w=1.2:g=3",
        ),
        "b": VoicePersona(
            voice=MALE_VOICE,
            pitch="-18Hz",
            rate="-2%",
            formant=0.84,
            atempo=1.14,
            eq="bass=g=5.5:f=125,lowpass=f=3800,equalizer=f=1800:t=q:w=1.1:g=2.5",
        ),
    },
    # 4) Acemi Kasap: telaşlı, eli sargılı, nefes nefese erkek
    "kasap": {
        "a": VoicePersona(
            voice=MALE_VOICE,
            pitch="+16Hz",
            rate="+18%",
            formant=1.10,
            atempo=0.99,
            eq="highpass=f=175,equalizer=f=2700:t=q:w=1.1:g=4.5",
        ),
        "b": VoicePersona(
            voice=MALE_VOICE,
            pitch="+6Hz",
            rate="+22%",
            formant=1.03,
            atempo=1.04,
            eq="highpass=f=155,equalizer=f=2400:t=q:w=1.2:g=4",
        ),
    },
    # 5) Kaçan Kurbanlık Koyun: tremolo titreşimli, tekrar eden "Meee! Meee!" melemesi
    "koyun": {
        "a": VoicePersona(
            voice=FEMALE_VOICE,
            pitch="+30Hz",
            rate="-6%",
            formant=1.24,
            atempo=0.92,
            eq="highpass=f=230,tremolo=f=11.5:d=0.78,equalizer=f=1600:t=q:w=1.2:g=5,equalizer=f=3200:t=q:w=1.1:g=4",
        ),
        "b": VoicePersona(
            voice=MALE_VOICE,
            pitch="+36Hz",
            rate="-4%",
            formant=1.32,
            atempo=0.90,
            eq="highpass=f=220,tremolo=f=10.5:d=0.80,equalizer=f=1450:t=q:w=1.2:g=5.5,equalizer=f=2900:t=q:w=1.1:g=4",
        ),
    },
}


MAHALLE_THANKS: list[str] = [
    "Gel şeker vereyim sana",
    "Harçlığı hakettin",
    "Bayramın mübarek olsun",
    "Nice bayramlara",
    "Sağol evlat",
    "Gel elimi de öp",
    "Koçum iyi bayramlar",
    "Bayramını kutlarım",
    "Bi 200 kaptın",
]

MAHALLE_MISS: list[str] = [
    "Bayramda simit mi satılır",
    "Sen kesmiyorsun herhalde",
    "Bayramlığım hep susam oldu",
    "İndirme beni aşağı",
    "Elindeki frizbi değil",
    "Namaza da gitmemiş zaten",
    "Günah günah",
]

CEMAAT_THANKS: list[str] = [
    "Aferin kerata",
    "Mümin kardeşim",
    "Safları sıklaştırdık",
    "Allah razı olsun",
]

CEMAAT_MISS: list[str] = [
    "Namazda neden yoktun",
    "Bari farzı kılsaydın",
    "Alnın secde görmez ki",
    "Yere atma nimeti",
]

# (rol, durum, no, metin, varyantlar) — `lib/data/bayram_voice_lines.dart` ile birebir aynı!
VOICE_LINES: list[tuple[str, str, int, str, tuple[str, ...]]] = [
    # 1A) Balkon & Mahalle Kadınları
    *[
        ("mahalle_kadin", "thanks", i + 1, text, ("a", "b"))
        for i, text in enumerate(MAHALLE_THANKS)
    ],
    *[
        ("mahalle_kadin", "miss", i + 1, text, ("a", "b"))
        for i, text in enumerate(MAHALLE_MISS)
    ],
    # 1B) Balkon & Mahalle Erkekleri
    *[
        ("mahalle_erkek", "thanks", i + 1, text, ("a", "b"))
        for i, text in enumerate(MAHALLE_THANKS)
    ],
    *[
        ("mahalle_erkek", "miss", i + 1, text, ("a", "b"))
        for i, text in enumerate(MAHALLE_MISS)
    ],
    # 2A) Dağılan Cemaat Kadınları
    *[
        ("cemaat_kadin", "thanks", i + 1, text, ("a", "b"))
        for i, text in enumerate(CEMAAT_THANKS)
    ],
    *[
        ("cemaat_kadin", "miss", i + 1, text, ("a", "b"))
        for i, text in enumerate(CEMAAT_MISS)
    ],
    # 2B) Dağılan Cemaat Erkekleri
    *[
        ("cemaat_erkek", "thanks", i + 1, text, ("a", "b"))
        for i, text in enumerate(CEMAAT_THANKS)
    ],
    *[
        ("cemaat_erkek", "miss", i + 1, text, ("a", "b"))
        for i, text in enumerate(CEMAAT_MISS)
    ],
    # 3) İmam
    ("imam", "thanks", 1, "Sana dua edicem", ("a", "b")),
    ("imam", "thanks", 2, "Namazlara da beklerim", ("a", "b")),
    ("imam", "thanks", 3, "Teşekkürler din kardeşim", ("a", "b")),
    ("imam", "miss", 1, "Seni münafık", ("a", "b")),
    ("imam", "miss", 2, "Sen deccal misin", ("a", "b")),
    ("imam", "miss", 3, "Kafir adam", ("a", "b")),
    # 4) Acemi Kasap
    ("kasap", "event", 1, "Siz bir de hayvanı görün", ("a", "b")),
    # 5) Kaçan Kurbanlık Koyun (tekrar eden mee!)
    ("koyun", "event", 1, "Meee! Meee! Meee!", ("a", "b")),
]


def build_filename(role: str, mood: str, number: int, variant: str) -> str:
    name = f"bayram_{role}_{mood}_{number:02d}_{variant}.mp3"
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
            print(f"[OK] {fname:46s} ({size:6d} B) <- {text}")
            return fname, size, None
        except Exception as exc:
            if os.path.exists(out_path) and os.path.getsize(out_path) < 512:
                os.remove(out_path)
            print(f"[HATA] {fname:44s} <- {exc}")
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
            j
            for j in jobs
            if not (
                os.path.exists(os.path.join(OUT_DIR, j[0]))
                and os.path.getsize(os.path.join(OUT_DIR, j[0])) >= 512
            )
        ]
    print(f"Bayram Sabahı seslendirme üretimi başlıyor: {len(jobs)} dosya -> {OUT_DIR}")
    return asyncio.run(run(jobs))


if __name__ == "__main__":
    sys.exit(main())
