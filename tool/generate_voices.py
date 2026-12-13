import asyncio
import os
import subprocess
import tempfile
import edge_tts
import imageio_ffmpeg

VOICE = "tr-TR-AhmetNeural"
OUT_DIR = os.path.join("assets", "audio", "voices")
FFMPEG = imageio_ffmpeg.get_ffmpeg_exe()

# 8 farklı emekli amca karakteri + 1 enerjik kıraathane çaycısı sesi
PERSONAS = {
    "davudi_bas": {
        "pitch": "-16Hz",
        "rate": "+14%",
        "formant": 0.86,
        "atempo": 1.28,
        "eq": "bass=g=5:f=140,equalizer=f=2200:t=q:w=1.2:g=2",
    },
    "huysuz_tiz": {
        "pitch": "+12Hz",
        "rate": "+22%",
        "formant": 1.13,
        "atempo": 1.04,
        "eq": "highpass=f=185,equalizer=f=1250:t=q:w=1.4:g=5",
    },
    "boguk_kalin": {
        "pitch": "-26Hz",
        "rate": "+12%",
        "formant": 0.81,
        "atempo": 1.35,
        "eq": "lowpass=f=3400,bass=g=6:f=120",
    },
    "babacan_seri": {
        "pitch": "-4Hz",
        "rate": "+20%",
        "formant": 0.95,
        "atempo": 1.18,
        "eq": "equalizer=f=2400:t=q:w=1.2:g=4,bass=g=2:f=180",
    },
    "ihtiyar_dede": {
        "pitch": "+6Hz",
        "rate": "+16%",
        "formant": 1.07,
        "atempo": 1.08,
        "eq": "highpass=f=200,tremolo=f=6.5:d=0.22,equalizer=f=1600:t=q:w=1.3:g=4",
    },
    "tok_bariton": {
        "pitch": "-10Hz",
        "rate": "+22%",
        "formant": 0.90,
        "atempo": 1.24,
        "eq": "equalizer=f=260:t=q:w=1.0:g=4,equalizer=f=3000:t=q:w=1.2:g=3",
    },
    "coskulu_amca": {
        "pitch": "+4Hz",
        "rate": "+24%",
        "formant": 1.02,
        "atempo": 1.12,
        "eq": "equalizer=f=1900:t=q:w=1.1:g=4,bass=g=3:f=160",
    },
    "aksi_dede": {
        "pitch": "-18Hz",
        "rate": "+20%",
        "formant": 0.84,
        "atempo": 1.30,
        "eq": "highpass=f=150,equalizer=f=950:t=q:w=1.3:g=5,lowpass=f=3800",
    },
    "enerjik_cayci": {
        "pitch": "+18Hz",
        "rate": "+10%",
        "formant": 1.09,
        "atempo": 1.05,
        "eq": "highpass=f=170,equalizer=f=2600:t=q:w=1.1:g=6,aecho=0.8:0.7:28:0.18",
    },
}

# (filename, spoken_text, persona_key)
VOICE_LINES = [
    # İsabet (9 farklı amca sesi)
    ("hit_olmuslerinin.mp3", "Ölmüşlerinin canına değsin!", "ihtiyar_dede"),
    ("hit_eyvallah.mp3", "Eyvallah yeğenim!", "babacan_seri"),
    ("hit_citir.mp3", "Simit de çıtır çıtır!", "huysuz_tiz"),
    ("hit_karsi_masa.mp3", "Parasını karşı masadan al!", "davudi_bas"),
    ("hit_kimlerdensin.mp3", "Sen kimlerdensin delikanlı?", "boguk_kalin"),
    ("hit_taze_simit.mp3", "Gelsin taze simit!", "tok_bariton"),
    ("hit_benden_cay.mp3", "Yeğenime benden çay!", "coskulu_amca"),
    ("hit_eline_saglik.mp3", "Eline sağlık aslanım!", "aksi_dede"),
    ("hit_ustu_kalsin.mp3", "Üstü kalsın!", "davudi_bas"),
    # Iska (9 farklı amca sesi)
    ("miss_elinin_ayari.mp3", "Hay elinin ayarını!", "huysuz_tiz"),
    ("miss_dikkat_et.mp3", "Dikkat etsene evladım!", "tok_bariton"),
    ("miss_nimet.mp3", "Nimet bu, nimet!", "ihtiyar_dede"),
    ("miss_gunahtir.mp3", "Günahtır!", "boguk_kalin"),
    ("miss_tas_mi.mp3", "Taş mı atıyorsun ulan?!", "davudi_bas"),
    ("miss_carpilacaksin.mp3", "Şimdi çarpılacaksın!", "babacan_seri"),
    ("miss_yavas_oglum.mp3", "Yavaş be oğlum!", "aksi_dede"),
    ("miss_zirzop.mp3", "Dikkat et zirzop!", "huysuz_tiz"),
    ("miss_orda_miyim.mp3", "Ben orda mıyım?!", "coskulu_amca"),
    # Hareketli Çaycı (2x bonus isabeti)
    ("cayci_caylaaar.mp3", "Çaylar! Çaylar!", "enerjik_cayci"),
]


def process_with_ffmpeg(raw_mp3: str, out_mp3: str, persona: dict) -> None:
    sr = 24000
    shifted_sr = int(sr * persona["formant"])
    atempo = persona["atempo"]
    eq = persona["eq"]

    af = (
        f"aresample={sr},"
        f"asetrate={shifted_sr},"
        f"aresample={sr},"
        f"atempo={atempo:.2f},"
        f"{eq},"
        f"silenceremove=start_periods=1:start_silence=0.02:start_threshold=-42dB,"
        f"areverse,silenceremove=start_periods=1:start_silence=0.03:start_threshold=-42dB,areverse,"
        f"loudnorm=I=-15:TP=-1.5:LRA=9"
    )
    cmd = [
        FFMPEG,
        "-y",
        "-i",
        raw_mp3,
        "-af",
        af,
        "-c:a",
        "libmp3lame",
        "-b:a",
        "128k",
        out_mp3,
    ]
    subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


async def main() -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    # Yalnızca yeni eklenen 7 dosyayı üret (mevcut 12 dosya zaten güncel)
    target_new = {
        "hit_benden_cay.mp3",
        "hit_eline_saglik.mp3",
        "hit_ustu_kalsin.mp3",
        "miss_yavas_oglum.mp3",
        "miss_zirzop.mp3",
        "miss_orda_miyim.mp3",
        "cayci_caylaaar.mp3",
    }
    with tempfile.TemporaryDirectory() as tmpdir:
        for filename, text, persona_key in VOICE_LINES:
            out_path = os.path.join(OUT_DIR, filename)
            if filename not in target_new and os.path.exists(out_path):
                continue
            p = PERSONAS[persona_key]
            raw_path = os.path.join(tmpdir, f"raw_{filename}")
            print(f"[{persona_key:13}] {filename:24} -> {text}")
            comm = edge_tts.Communicate(text, VOICE, pitch=p["pitch"], rate=p["rate"])
            await comm.save(raw_path)
            process_with_ffmpeg(raw_path, out_path, p)
    print(f"Tamamlandı: Toplam {len(VOICE_LINES)} ses dosyası hazır.")


if __name__ == "__main__":
    asyncio.run(main())
