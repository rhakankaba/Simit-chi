import os
import subprocess
import tempfile
import wave
import numpy as np
from scipy.signal import butter, lfilter
import imageio_ffmpeg

FFMPEG = imageio_ffmpeg.get_ffmpeg_exe()
SR = 44100


def save_mp3(samples: np.ndarray, out_mp3: str) -> None:
    os.makedirs(os.path.dirname(out_mp3), exist_ok=True)
    peak = np.max(np.abs(samples))
    if peak > 0:
        samples = samples / peak * 0.92
    pcm = (np.clip(samples, -1.0, 1.0) * 32767).astype(np.int16)

    with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as tf:
        wav_path = tf.name
    try:
        with wave.open(wav_path, "wb") as wf:
            wf.setnchannels(1)
            wf.setsampwidth(2)
            wf.setframerate(SR)
            wf.writeframes(pcm.tobytes())
        subprocess.run(
            [
                FFMPEG,
                "-y",
                "-i",
                wav_path,
                "-c:a",
                "libmp3lame",
                "-b:a",
                "128k",
                out_mp3,
            ],
            check=True,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
    finally:
        if os.path.exists(wav_path):
            os.remove(wav_path)


def bandpass(sig: np.ndarray, lo: float, hi: float, order: int = 3) -> np.ndarray:
    nyq = SR * 0.5
    b, a = butter(order, [lo / nyq, hi / nyq], btype="band")
    return lfilter(b, a, sig)


def make_throw_sfx() -> np.ndarray:
    # Hızlı simit fırlatma "vuuuş" + hafif ahşap tepsi tıkı
    dur = 0.26
    n = int(SR * dur)
    t = np.linspace(0, dur, n, endpoint=False)
    rng = np.random.default_rng(101)
    noise = rng.normal(0, 1, n)

    # Yükselip inen hava sürtünmesi zarfı
    env = np.sin(np.pi * np.clip(t / dur, 0, 1)) ** 1.4
    whoosh_low = bandpass(noise, 320, 1400) * env * 0.75
    whoosh_hi = bandpass(noise, 1400, 3800) * (np.exp(-((t - 0.11) ** 2) / 0.0028)) * 0.55

    # Hafif ahşap tepsi ayrılma tıkı
    flick = np.sin(2 * np.pi * (280 + 520 * np.exp(-t * 25)) * t) * np.exp(-t * 36) * 0.25
    return whoosh_low + whoosh_hi + flick


def make_plate_hit_sfx() -> np.ndarray:
    # Porselen tabağa düşme + susamlı çıtır iniş sesi
    dur = 0.30
    n = int(SR * dur)
    t = np.linspace(0, dur, n, endpoint=False)
    rng = np.random.default_rng(202)

    # Porselen tabak rezonansları
    clack = (
        0.55 * np.sin(2 * np.pi * 1420 * t) * np.exp(-t * 28)
        + 0.38 * np.sin(2 * np.pi * 2680 * t) * np.exp(-t * 34)
        + 0.25 * np.sin(2 * np.pi * 4150 * t) * np.exp(-t * 45)
        + 0.30 * np.sin(2 * np.pi * 340 * t) * np.exp(-t * 40)
    )
    # Çıtır susam/hamur oturma dokusu
    crunch_env = np.exp(-t * 24) * (1.0 + 0.5 * np.sin(2 * np.pi * 90 * t))
    crunch = bandpass(rng.normal(0, 1, n), 1800, 6500) * crunch_env * 0.32
    return clack + crunch


def make_glass_clink_sfx() -> np.ndarray:
    # İnce belli çay bardağı & metal kaşık "çın-çın!" şıngırtısı
    dur = 0.52
    n = int(SR * dur)
    t = np.linspace(0, dur, n, endpoint=False)

    def strike(t0: float, amp: float, pitch_shift: float = 1.0) -> np.ndarray:
        dt = np.maximum(0.0, t - t0)
        mask = (t >= t0).astype(float)
        return (
            mask
            * amp
            * (
                0.60 * np.sin(2 * np.pi * 2920 * pitch_shift * dt) * np.exp(-dt * 11)
                + 0.42 * np.sin(2 * np.pi * 4380 * pitch_shift * dt) * np.exp(-dt * 14)
                + 0.28 * np.sin(2 * np.pi * 6120 * pitch_shift * dt) * np.exp(-dt * 18)
                + 0.16 * np.sin(2 * np.pi * 8190 * pitch_shift * dt) * np.exp(-dt * 24)
            )
        )

    return strike(0.0, 0.9, 1.0) + strike(0.14, 0.72, 1.04)


def make_kiraathane_ambience_loop() -> np.ndarray:
    # 10 saniyelik kesintisiz (loopable) sıcak kıraathane uğultusu + uzaktan tavla/çay tınıları
    dur = 10.0
    n = int(SR * dur)
    t = np.linspace(0, dur, n, endpoint=False)
    rng = np.random.default_rng(404)

    # Sıcak kahvehane mırıltı/uğultu tabanı (kahverengi + konuşma bandı gürültüsü)
    white = rng.normal(0, 1, n)
    murmur_low = bandpass(white, 130, 480) * 0.45
    murmur_mid = bandpass(rng.normal(0, 1, n), 480, 1450) * (
        0.22 + 0.08 * np.sin(2 * np.pi * 0.4 * t) + 0.06 * np.sin(2 * np.pi * 0.9 * t + 1.2)
    )
    sig = murmur_low + murmur_mid

    # Arada uzaktan gelen hafif tavla/okey taşı tıkırtıları
    for hit_t in [1.1, 1.32, 3.4, 5.8, 6.02, 8.2]:
        idx = int(hit_t * SR)
        seg_len = int(0.06 * SR)
        if idx + seg_len < n:
            dt = np.linspace(0, 0.06, seg_len, endpoint=False)
            wood = (
                np.sin(2 * np.pi * 760 * dt) * 0.5
                + np.sin(2 * np.pi * 1340 * dt) * 0.3
            ) * np.exp(-dt * 95) * 0.22
            sig[idx : idx + seg_len] += wood

    # Uzaktan çok hafif ince belli çay kaşığı çınlamaları
    for clink_t in [2.3, 4.9, 7.6, 9.1]:
        idx = int(clink_t * SR)
        seg_len = int(0.28 * SR)
        if idx + seg_len < n:
            dt = np.linspace(0, 0.28, seg_len, endpoint=False)
            ting = (
                np.sin(2 * np.pi * 3150 * dt) * np.exp(-dt * 15)
                + 0.5 * np.sin(2 * np.pi * 4720 * dt) * np.exp(-dt * 20)
            ) * 0.08
            sig[idx : idx + seg_len] += ting

    # Baş-son yumuşak çapraz geçiş (kusursuz döngü!)
    fade = int(0.35 * SR)
    ramp = np.linspace(0, 1, fade)
    sig[:fade] = sig[:fade] * ramp + sig[-fade:] * (1 - ramp)
    sig[-fade:] = sig[-fade:] * (1 - ramp) + sig[:fade] * ramp
    return sig


def make_altin_gunu_ambience_loop() -> np.ndarray:
    # 10 saniyelik kesintisiz (loopable) sıcak altın günü salon ortamı:
    # hafif semaver tıngırtısı, porselen çay bardağı şıngırtısı ve yumuşak arka plan mırıltısı
    dur = 10.0
    n = int(SR * dur)
    t = np.linspace(0, dur, n, endpoint=False)
    rng = np.random.default_rng(808)

    # Yumuşak salon atmosferi & sıcak semaver fokurtusu
    room = bandpass(rng.normal(0, 1, n), 160, 520) * 0.18
    simmer = bandpass(rng.normal(0, 1, n), 650, 1900) * (
        0.09 + 0.04 * np.sin(2 * np.pi * 0.7 * t)
    )
    sig = room + simmer

    # İnce belli çay bardağı & porselen tabak tınıları
    for clink_t, shift in [(1.4, 1.0), (3.8, 1.08), (6.5, 0.96), (8.7, 1.04)]:
        idx = int(clink_t * SR)
        seg_len = int(0.32 * SR)
        if idx + seg_len < n:
            dt = np.linspace(0, 0.32, seg_len, endpoint=False)
            ting = (
                0.55 * np.sin(2 * np.pi * 2860 * shift * dt) * np.exp(-dt * 14)
                + 0.35 * np.sin(2 * np.pi * 4280 * shift * dt) * np.exp(-dt * 18)
                + 0.18 * np.sin(2 * np.pi * 6100 * shift * dt) * np.exp(-dt * 24)
            ) * 0.14
            sig[idx : idx + seg_len] += ting

    # Baş-son yumuşak çapraz geçiş (kusursuz döngü!)
    fade = int(0.35 * SR)
    ramp = np.linspace(0, 1, fade)
    sig[:fade] = sig[:fade] * ramp + sig[-fade:] * (1 - ramp)
    sig[-fade:] = sig[-fade:] * (1 - ramp) + sig[:fade] * ramp
    return sig


def make_mahalle_ball_kick_sfx() -> np.ndarray:
    # Plastik/deri mahalle topu "pum!" vuruş ve sekme efekti (çizgi film tonunda)
    dur = 0.28
    n = int(SR * dur)
    t = np.linspace(0, dur, n, endpoint=False)
    rng = np.random.default_rng(901)
    freq = 165.0 * np.exp(-t * 14.0) + 68.0
    phase = 2 * np.pi * np.cumsum(freq) / SR
    thump = np.sin(phase) * np.exp(-t * 16.0) * 0.85
    slap = bandpass(rng.normal(0, 1, n), 550, 2400) * np.exp(-t * 38.0) * 0.35
    boing = np.sin(2 * np.pi * (240 + 180 * np.sin(2 * np.pi * 14 * t)) * t) * np.exp(-t * 11.0) * 0.18
    return thump + slap + boing


def make_mahalle_dust_gust_sfx() -> np.ndarray:
    # Arsa toz rüzgârı yumuşak esinti efekti
    dur = 0.85
    n = int(SR * dur)
    t = np.linspace(0, dur, n, endpoint=False)
    rng = np.random.default_rng(902)
    env = np.sin(np.pi * np.clip(t / dur, 0, 1)) ** 1.2
    low = bandpass(rng.normal(0, 1, n), 220, 900) * env * 0.62
    sand = bandpass(rng.normal(0, 1, n), 1200, 3600) * env * 0.25
    return low + sand


def make_mahalle_maci_ambience_loop() -> np.ndarray:
    # 10 saniyelik kesintisiz mahalle arsası akşamüstü ambiyansı:
    # uzaktan hafif rüzgâr, arsa uğultusu, arada yumuşak top sekmesi ve akşamüstü kuş cıvıltısı
    dur = 10.0
    n = int(SR * dur)
    t = np.linspace(0, dur, n, endpoint=False)
    rng = np.random.default_rng(909)

    breeze = bandpass(rng.normal(0, 1, n), 140, 560) * (
        0.16 + 0.05 * np.sin(2 * np.pi * 0.3 * t)
    )
    neighborhood = bandpass(rng.normal(0, 1, n), 420, 1350) * (
        0.09 + 0.03 * np.sin(2 * np.pi * 0.7 * t + 0.8)
    )
    sig = breeze + neighborhood

    # Uzaktan yumuşak top sekme darbeleri
    for kick_t in [1.2, 3.6, 5.9, 8.4]:
        idx = int(kick_t * SR)
        seg_len = int(0.14 * SR)
        if idx + seg_len < n:
            dt = np.linspace(0, 0.14, seg_len, endpoint=False)
            thud = np.sin(2 * np.pi * (120 * np.exp(-dt * 12) + 55) * dt) * np.exp(-dt * 20) * 0.16
            sig[idx : idx + seg_len] += thud

    # Akşamüstü serçe cıvıltısı (hafif ve doğal)
    for chirp_t, f0 in [(2.1, 3200), (2.28, 3450), (6.8, 3050), (7.02, 3380)]:
        idx = int(chirp_t * SR)
        seg_len = int(0.10 * SR)
        if idx + seg_len < n:
            dt = np.linspace(0, 0.10, seg_len, endpoint=False)
            chirp = (
                np.sin(2 * np.pi * (f0 + 480 * np.sin(np.pi * dt / 0.10)) * dt)
                * np.sin(np.pi * dt / 0.10)
                * 0.06
            )
            sig[idx : idx + seg_len] += chirp

    fade = int(0.35 * SR)
    ramp = np.linspace(0, 1, fade)
    sig[:fade] = sig[:fade] * ramp + sig[-fade:] * (1 - ramp)
    sig[-fade:] = sig[-fade:] * (1 - ramp) + sig[:fade] * ramp
    return sig


def make_asker_convoy_horn_sfx() -> np.ndarray:
    # Neşeli asker konvoyu ritmik korna ("düt-düt-düüüt!") efekti
    dur = 0.92
    n = int(SR * dur)
    t = np.linspace(0, dur, n, endpoint=False)

    def beep(t0: float, length: float, f1: float = 415.0, f2: float = 523.0) -> np.ndarray:
        dt = t - t0
        mask = ((dt >= 0.0) & (dt <= length)).astype(float)
        env = np.sin(np.pi * np.clip(dt / max(0.01, length), 0, 1)) ** 0.35
        tone = (
            0.55 * np.sin(2 * np.pi * f1 * t)
            + 0.45 * np.sin(2 * np.pi * f2 * t)
            + 0.18 * np.sin(2 * np.pi * f1 * 2 * t)
        )
        return mask * env * tone

    return (
        beep(0.02, 0.14, 415, 523) * 0.72
        + beep(0.22, 0.14, 415, 523) * 0.75
        + beep(0.44, 0.42, 430, 540) * 0.85
    )


def make_asker_flare_whoosh_sfx() -> np.ndarray:
    # Meşale yanışı & yumuşak duman fısıltısı efekti
    dur = 0.95
    n = int(SR * dur)
    t = np.linspace(0, dur, n, endpoint=False)
    rng = np.random.default_rng(1001)
    env = (1.0 - np.exp(-t * 14.0)) * np.exp(-np.maximum(0.0, t - 0.25) * 2.2)
    hiss = bandpass(rng.normal(0, 1, n), 900, 4600) * env * 0.58
    glow = bandpass(rng.normal(0, 1, n), 240, 820) * env * 0.42
    return hiss + glow


def make_asker_ugurlama_ambience_loop() -> np.ndarray:
    # 10 saniyelik kesintisiz otogar asker uğurlaması ortamı:
    # sıcak kalabalık uğultusu, hafif ritmik davul nabzı, uzaktan yumuşak otobüs motoru ve neşeli tınılar
    dur = 10.0
    n = int(SR * dur)
    t = np.linspace(0, dur, n, endpoint=False)
    rng = np.random.default_rng(1010)

    crowd = bandpass(rng.normal(0, 1, n), 180, 950) * (
        0.18 + 0.05 * np.sin(2 * np.pi * 0.4 * t)
    )
    bus_idle = (
        0.09 * np.sin(2 * np.pi * 62 * t)
        + 0.05 * np.sin(2 * np.pi * 124 * t)
    ) * (0.75 + 0.25 * np.sin(2 * np.pi * 0.2 * t))
    sig = crowd + bus_idle

    # Uzaktan hafif ritmik uğurlama davulu vuruşları (10 saniyede eşit döngü)
    for beat_t in [0.5, 1.0, 1.5, 2.5, 3.0, 3.5, 4.5, 5.0, 5.5, 6.5, 7.0, 7.5, 8.5, 9.0, 9.5]:
        idx = int(beat_t * SR)
        seg_len = int(0.16 * SR)
        if idx + seg_len < n:
            dt = np.linspace(0, 0.16, seg_len, endpoint=False)
            drum = (
                np.sin(2 * np.pi * (96 * np.exp(-dt * 10) + 52) * dt) * np.exp(-dt * 16) * 0.20
                + bandpass(rng.normal(0, 1, seg_len), 320, 1100) * np.exp(-dt * 28) * 0.08
            )
            sig[idx : idx + seg_len] += drum

    fade = int(0.35 * SR)
    ramp = np.linspace(0, 1, fade)
    sig[:fade] = sig[:fade] * ramp + sig[-fade:] * (1 - ramp)
    sig[-fade:] = sig[-fade:] * (1 - ramp) + sig[:fade] * ramp
    return sig


def main() -> None:
    save_mp3(make_throw_sfx(), os.path.join("assets", "audio", "sfx", "throw.mp3"))
    save_mp3(make_plate_hit_sfx(), os.path.join("assets", "audio", "sfx", "plate_hit.mp3"))
    save_mp3(make_glass_clink_sfx(), os.path.join("assets", "audio", "sfx", "glass_clink.mp3"))
    save_mp3(
        make_altin_gunu_ambience_loop(),
        os.path.join("assets", "audio", "altin_gunu", "altin_ambience.mp3"),
    )
    save_mp3(
        make_mahalle_maci_ambience_loop(),
        os.path.join("assets", "audio", "mahalle_maci", "mahalle_ambience.mp3"),
    )
    save_mp3(
        make_mahalle_ball_kick_sfx(),
        os.path.join("assets", "audio", "mahalle_maci", "mahalle_ball_kick.mp3"),
    )
    save_mp3(
        make_mahalle_dust_gust_sfx(),
        os.path.join("assets", "audio", "mahalle_maci", "mahalle_dust_gust.mp3"),
    )
    save_mp3(
        make_asker_ugurlama_ambience_loop(),
        os.path.join("assets", "audio", "asker_ugurlama", "asker_ambience.mp3"),
    )
    save_mp3(
        make_asker_convoy_horn_sfx(),
        os.path.join("assets", "audio", "asker_ugurlama", "asker_convoy_horn.mp3"),
    )
    save_mp3(
        make_asker_flare_whoosh_sfx(),
        os.path.join("assets", "audio", "asker_ugurlama", "asker_flare_whoosh.mp3"),
    )
    print("Efekt, Altın Günü, Mahalle Maçı ve Asker Uğurlaması ses dosyaları başarıyla üretildi!")


if __name__ == "__main__":
    main()
