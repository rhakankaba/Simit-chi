"""Simit-chi Gemini API TTS seslendirme üretim betiği (Altın Günü & Mahalle Maçı).

Belgeler: https://ai.google.dev/gemini-api/docs/generate-content/speech-generation
- Model adı sabit gömülmez: `--model`, `GEMINI_TTS_MODEL` ortam değişkeni veya
  `tool/voice_cast.json` içindeki `default_model` alanından okunur.
- API anahtarı YALNIZCA `GEMINI_API_KEY` ortam değişkeninden okunur; hiçbir koda,
  loga, README'ye veya manifest dosyasına yazılmaz.
- Çalışma modları:
  * `--dry-run`: API çağrısı yapmadan toplam istek sayısını, rolleri ve dosya
    adlarını raporlar.
  * `--preview`: Her rolden 1 örnek (`tool/voice_previews/<chapter>/` içine)
    üretir; `assets/` klasörüne ASLA kopyalamaz.
  * `--apply`: Seçilen bölümün tüm MP3 dosyalarını `assets/audio/<chapter>/`
    içine üretir ve `tool/voice_manifest.json` dosyasını günceller (kullanıcı onayı sonrası!).
- Sahte veya boş MP3 ASLA üretilmez.
"""

from __future__ import annotations

import argparse
import json
import os
import re
import subprocess
import sys
import tempfile
import wave
from dataclasses import dataclass
from datetime import date
from typing import Any

try:
    from google import genai
    from google.genai import types as genai_types
except ImportError:  # pragma: no cover
    genai = None  # type: ignore[assignment]
    genai_types = None  # type: ignore[assignment]

try:
    import imageio_ffmpeg
except ImportError:  # pragma: no cover
    imageio_ffmpeg = None  # type: ignore[assignment]


CAST_PATH = os.path.join("tool", "voice_cast.json")
MANIFEST_PATH = os.path.join("tool", "voice_manifest.json")
FILENAME_PATTERN = re.compile(r"^[a-z0-9_]+\.mp3$")

# ---------------- ALTIN GÜNÜ (168 dosya) ----------------
ALTIN_WOMAN_THANKS: list[str] = [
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

ALTIN_WOMAN_MISS: list[str] = [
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

ALTIN_CHILD_GRAB: list[str] = [
    "Alıp kaçtım bile!",
    "Bu benim hakkım!",
]

# ---------------- MAHALLE MAÇI (41 replik × 3 varyant = 123 dosya) ----------------
MAHALLE_OYUNCU_THANKS: list[str] = [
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

MAHALLE_OYUNCU_MISS: list[str] = [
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

MAHALLE_KALECI_THANKS: list[str] = [
    "Gol değil, simit yerim.",
    "Bunu da kurtardım.",
    "Panter gibiyim.",
    "Benden kaçmaz.",
    "Elimden kurtulamaz.",
]

MAHALLE_KALECI_MISS: list[str] = [
    "Simitle gol atılmaz.",
    "Çatala astın.",
    "Bu sayılmaz.",
    "Top olsa kurtarırdım.",
]

MAHALLE_BAKKAL_THANKS: list[str] = [
    "Eline sağlık paşam.",
    "Çay da hazır.",
    "Sağ ol güzelim.",
]

MAHALLE_BAKKAL_MISS: list[str] = [
    "Keserim topunuzu!",
    "Vitrine gelecekti!",
    "Başka yerde oynayın topunuzu!",
]

MAHALLE_TEYZE_THANKS: list[str] = [
    "Eline sağlık yavrum.",
    "Terli terli su içmeyin.",
    "Simitten sonra eve gelin.",
]

MAHALLE_TEYZE_MISS: list[str] = [
    "Çabuk eve!",
    "Ezan okundu, neredesiniz?",
    "Cam kırılacaktı!",
]

MAHALLE_ABI_OBSTACLE: list[str] = [
    "At bakayım abinin kıllı göğsüne!",
]


@dataclass(frozen=True)
class VoiceJob:
    chapter: str
    role: str
    mood: str
    number: int
    variant: str
    text: str
    filename: str
    voice_name: str
    style_prompt: str
    gender: str


def load_cast(path: str = CAST_PATH) -> dict[str, Any]:
    with open(path, "r", encoding="utf-8") as fh:
        return json.load(fh)


def resolve_model_name(cast: dict[str, Any], cli_model: str | None) -> str:
    if cli_model and cli_model.strip():
        return cli_model.strip()
    env_model = os.environ.get("GEMINI_TTS_MODEL", "").strip()
    if env_model:
        return env_model
    default_model = str(cast.get("default_model", "")).strip()
    if not default_model:
        raise ValueError("Model adı bulunamadı (--model, GEMINI_TTS_MODEL veya voice_cast.json).")
    return default_model


def build_filename(prefix: str, role: str, mood: str, number: int, variant: str) -> str:
    name = f"{prefix}_{role}_{mood}_{number:02d}_{variant}.mp3"
    if not FILENAME_PATTERN.match(name):
        raise ValueError(f"Geçersiz dosya adı: {name}")
    return name


def build_jobs_for_chapter(cast: dict[str, Any], chapter: str) -> list[VoiceJob]:
    ch_cfg = cast["chapters"][chapter]
    prefix = ch_cfg["prefix"]
    roles_cfg = ch_cfg["roles"]
    jobs: list[VoiceJob] = []

    def add_group(role: str, mood: str, texts: list[str]) -> None:
        role_cfg = roles_cfg[role]
        gender = role_cfg["gender"]
        variants_cfg = role_cfg["variants"]
        for idx, text in enumerate(texts, start=1):
            for variant in ("a", "b", "c"):
                vcfg = variants_cfg[variant]
                if "alt_voice_name" in vcfg and idx % 2 == 0:
                    voice_name = vcfg["alt_voice_name"]
                else:
                    voice_name = vcfg["voice_name"]
                fname = build_filename(prefix, role, mood, idx, variant)
                jobs.append(
                    VoiceJob(
                        chapter=chapter,
                        role=role,
                        mood=mood,
                        number=idx,
                        variant=variant,
                        text=text,
                        filename=fname,
                        voice_name=voice_name,
                        style_prompt=vcfg["style_prompt"],
                        gender=gender,
                    )
                )

    if chapter == "altin_gunu":
        for woman_role in ("ev_sahibi", "teyze", "kayinvalide"):
            add_group(woman_role, "thanks", ALTIN_WOMAN_THANKS)
            add_group(woman_role, "miss", ALTIN_WOMAN_MISS)
        add_group("cocuk", "grab", ALTIN_CHILD_GRAB)
    elif chapter == "mahalle_maci":
        add_group("oyuncu", "thanks", MAHALLE_OYUNCU_THANKS)
        add_group("oyuncu", "miss", MAHALLE_OYUNCU_MISS)
        add_group("kaleci", "thanks", MAHALLE_KALECI_THANKS)
        add_group("kaleci", "miss", MAHALLE_KALECI_MISS)
        add_group("bakkal", "thanks", MAHALLE_BAKKAL_THANKS)
        add_group("bakkal", "miss", MAHALLE_BAKKAL_MISS)
        add_group("teyze", "thanks", MAHALLE_TEYZE_THANKS)
        add_group("teyze", "miss", MAHALLE_TEYZE_MISS)
        add_group("abi", "obstacle", MAHALLE_ABI_OBSTACLE)
    else:
        raise ValueError(f"Desteklenmeyen bölüm: {chapter}")

    return jobs


def select_preview_jobs(jobs: list[VoiceJob]) -> list[VoiceJob]:
    seen_roles: set[str] = set()
    selected: list[VoiceJob] = []
    for job in jobs:
        if job.role not in seen_roles:
            seen_roles.add(job.role)
            selected.append(job)
    return selected


def write_raw_audio_to_wav(raw_bytes: bytes, mime_type: str, wav_path: str) -> None:
    mime_lower = (mime_type or "").lower()
    if "wav" in mime_lower or raw_bytes[:4] == b"RIFF":
        with open(wav_path, "wb") as fh:
            fh.write(raw_bytes)
        return
    rate_match = re.search(r"rate=(\d+)", mime_lower)
    sample_rate = int(rate_match.group(1)) if rate_match else 24000
    with wave.open(wav_path, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sample_rate)
        wf.writeframes(raw_bytes)


def probe_mp3_duration_sec(ffmpeg_exe: str, mp3_path: str) -> float | None:
    res = subprocess.run(
        [ffmpeg_exe, "-i", mp3_path],
        stdout=subprocess.DEVNULL,
        stderr=subprocess.PIPE,
        text=True,
    )
    m = re.search(r"Duration:\s*(\d+):(\d+):(\d+(?:\.\d+)?)", res.stderr or "")
    if not m:
        return None
    return int(m.group(1)) * 3600 + int(m.group(2)) * 60 + float(m.group(3))


def convert_to_normalized_mp3(
    ffmpeg_exe: str,
    input_path: str,
    output_mp3: str,
    sample_rate: int = 24000,
    bitrate: str = "96k",
) -> float | None:
    af = (
        "silenceremove=start_periods=1:start_silence=0.02:start_threshold=-42dB,"
        "areverse,"
        "silenceremove=start_periods=1:start_silence=0.02:start_threshold=-42dB,"
        "areverse,"
        "loudnorm=I=-15:TP=-1.5:LRA=8"
    )
    tmp_out = output_mp3 + ".tmp.mp3"
    cmd = [
        ffmpeg_exe,
        "-y",
        "-i",
        input_path,
        "-af",
        af,
        "-ac",
        "1",
        "-ar",
        str(sample_rate),
        "-b:a",
        bitrate,
        tmp_out,
    ]
    res = subprocess.run(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE, text=True)
    if res.returncode != 0:
        if os.path.exists(tmp_out):
            os.remove(tmp_out)
        raise RuntimeError(f"ffmpeg hatası: {(res.stderr or '').strip()[:260]}")
    if not os.path.exists(tmp_out) or os.path.getsize(tmp_out) < 512:
        if os.path.exists(tmp_out):
            os.remove(tmp_out)
        raise RuntimeError("Üretilen MP3 beklenenden küçük (<512 B).")
    os.replace(tmp_out, output_mp3)
    return probe_mp3_duration_sec(ffmpeg_exe, output_mp3)


def synthesize_job_with_gemini(
    client: Any,
    model_name: str,
    ffmpeg_exe: str,
    job: VoiceJob,
    out_dir: str,
    audio_cfg: dict[str, Any],
    abi_crossing_limit: float | None = None,
) -> tuple[str, int, float | None, str | None]:
    prompt = f"{job.style_prompt}\n\"{job.text}\""
    response = client.models.generate_content(
        model=model_name,
        contents=prompt,
        config=genai_types.GenerateContentConfig(
            response_modalities=["AUDIO"],
            speech_config=genai_types.SpeechConfig(
                voice_config=genai_types.VoiceConfig(
                    prebuilt_voice_config=genai_types.PrebuiltVoiceConfig(
                        voice_name=job.voice_name
                    )
                )
            ),
        ),
    )

    audio_bytes: bytes | None = None
    mime_type = "audio/wav"
    for cand in getattr(response, "candidates", []) or []:
        content = getattr(cand, "content", None)
        for part in getattr(content, "parts", []) or []:
            inline = getattr(part, "inline_data", None)
            if inline and getattr(inline, "data", None):
                audio_bytes = inline.data
                mime_type = getattr(inline, "mime_type", None) or "audio/wav"
                break
        if audio_bytes:
            break

    if not audio_bytes or len(audio_bytes) < 256:
        raise RuntimeError("Gemini TTS yanıtında geçerli ses verisi yok.")

    os.makedirs(out_dir, exist_ok=True)
    out_mp3 = os.path.join(out_dir, job.filename)
    raw_wav = ""
    try:
        with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as tf:
            raw_wav = tf.name
        write_raw_audio_to_wav(audio_bytes, mime_type, raw_wav)
        dur = convert_to_normalized_mp3(
            ffmpeg_exe,
            raw_wav,
            out_mp3,
            sample_rate=int(audio_cfg.get("sample_rate_hz", 24000)),
            bitrate=str(audio_cfg.get("bitrate", "96k")),
        )
    finally:
        if raw_wav and os.path.exists(raw_wav):
            os.remove(raw_wav)

    size = os.path.getsize(out_mp3)
    flag: str | None = None
    min_d = float(audio_cfg.get("min_duration_sec", 0.35))
    max_d = float(audio_cfg.get("max_duration_sec", 6.5))
    if dur is not None:
        if dur < min_d:
            flag = f"COK_KISA ({dur:.2f}s)"
        elif dur > max_d:
            flag = f"COK_UZUN ({dur:.2f}s)"
        elif (
            job.role == "abi"
            and abi_crossing_limit is not None
            and dur > (abi_crossing_limit - 0.5)
        ):
            flag = f"ABI_GECIS_SURESINE_YAKIN ({dur:.2f}s / {abi_crossing_limit:.2f}s)"
    return out_mp3, size, dur, flag


def update_manifest_for_chapter(
    cast: dict[str, Any],
    chapter: str,
    model_name: str,
    jobs: list[VoiceJob],
    statuses: dict[str, dict[str, Any]],
) -> None:
    existing_entries: list[dict[str, Any]] = []
    if os.path.exists(MANIFEST_PATH):
        try:
            with open(MANIFEST_PATH, "r", encoding="utf-8") as fh:
                old = json.load(fh)
            for item in old.get("entries", []):
                item_ch = item.get("chapter") or (
                    "mahalle_maci"
                    if "mahalle_maci" in str(item.get("path", ""))
                    else "altin_gunu"
                )
                if item_ch != chapter:
                    item.setdefault("chapter", item_ch)
                    existing_entries.append(item)
        except Exception:
            existing_entries = []

    out_dir = cast["chapters"][chapter]["output_dir"].replace("\\", "/")
    new_entries = [
        {
            "chapter": chapter,
            "path": f"{out_dir}/{j.filename}",
            "role": j.role,
            "mood": j.mood,
            "gender": j.gender,
            "number": j.number,
            "variant": j.variant,
            "voice_name": j.voice_name,
            "text": j.text,
            **(statuses.get(j.filename, {"status": "pending_apply"})),
        }
        for j in jobs
    ]
    all_entries = existing_entries + new_entries
    manifest = {
        "schema_version": 2,
        "updated_at": date.today().isoformat(),
        "chapters": sorted({e["chapter"] for e in all_entries}),
        "tts_provider": "google_gemini_api",
        "tts_docs_url": cast.get("tts_docs_url"),
        "model": model_name,
        "total_planned_files": len(all_entries),
        "entries": all_entries,
    }
    os.makedirs(os.path.dirname(MANIFEST_PATH), exist_ok=True)
    with open(MANIFEST_PATH, "w", encoding="utf-8") as fh:
        json.dump(manifest, fh, ensure_ascii=False, indent=2)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Simit-chi Gemini TTS seslendirme üreticisi (Altın Günü & Mahalle Maçı)."
    )
    parser.add_argument(
        "--chapter",
        choices=("altin_gunu", "mahalle_maci"),
        default="mahalle_maci",
        help="Ses üretilecek bölüm (varsayılan: mahalle_maci).",
    )
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument(
        "--dry-run",
        action="store_true",
        help="API çağrısı yapmadan istek sayısını ve tüm dosya planını yazdırır.",
    )
    mode.add_argument(
        "--preview",
        action="store_true",
        help="Her rolden 1 örnek üretir (assets/ içine KOPYALAMAZ).",
    )
    mode.add_argument(
        "--apply",
        action="store_true",
        help="Seçili bölümün tüm MP3 dosyalarını assets/audio/<chapter>/ içine üretir.",
    )
    parser.add_argument(
        "--model",
        type=str,
        default=None,
        help="Gemini TTS model adı (verilmezse GEMINI_TTS_MODEL veya voice_cast.json kullanılır).",
    )
    parser.add_argument(
        "--only-missing",
        action="store_true",
        help="Yalnızca diskte eksik olan MP3 dosyalarını üretir.",
    )
    args = parser.parse_args(argv)

    cast = load_cast()
    ch_cfg = cast["chapters"][args.chapter]
    model_name = resolve_model_name(cast, args.model)
    all_jobs = build_jobs_for_chapter(cast, args.chapter)
    preview_jobs = select_preview_jobs(all_jobs)

    if args.dry_run:
        by_role: dict[str, int] = {}
        voices_by_gender: dict[str, set[str]] = {}
        for j in all_jobs:
            by_role[j.role] = by_role.get(j.role, 0) + 1
            voices_by_gender.setdefault(j.gender, set()).add(j.voice_name)
        print(f"=== {args.chapter.upper()} GEMINI TTS DRY-RUN ===")
        print(f"Model: {model_name}")
        print(f"Toplam tam üretim isteği (--apply): {len(all_jobs)} dosya")
        print(f"Önizleme isteği (--preview): {len(preview_jobs)} dosya -> {ch_cfg['preview_dir']}")
        print(f"Hedef klasör (--apply): {ch_cfg['output_dir']}")
        print("Rol dağılımı:")
        for role, count in by_role.items():
            print(f"  - {role:12s}: {count:3d} dosya ({ch_cfg['roles'][role]['gender']})")
        for gender, vset in sorted(voices_by_gender.items()):
            print(f"Ses havuzu [{gender}] ({len(vset)}): {', '.join(sorted(vset))}")
        print("Örnek önizleme dosyaları:")
        for pj in preview_jobs:
            print(f"  - {pj.filename} [{pj.role}/{pj.gender}/{pj.voice_name}] <- \"{pj.text}\"")
        return 0

    target_jobs = preview_jobs if args.preview else all_jobs
    out_dir = ch_cfg["preview_dir"] if args.preview else ch_cfg["output_dir"]

    if args.only_missing and args.apply:
        target_jobs = [
            j
            for j in target_jobs
            if not (
                os.path.exists(os.path.join(out_dir, j.filename))
                and os.path.getsize(os.path.join(out_dir, j.filename)) >= 512
            )
        ]

    api_key = os.environ.get("GEMINI_API_KEY", "").strip()
    if not api_key:
        print("HATA: GEMINI_API_KEY ortam değişkeni tanımlı değil. Sahte/boş MP3 üretilmedi.")
        print(f"Bölüm: {args.chapter} | Üretilemeyen satır sayısı: {len(target_jobs)}")
        for j in target_jobs[:15]:
            print(f"  - {j.filename} ({j.role}/{j.gender}/{j.voice_name}) <- \"{j.text}\"")
        if len(target_jobs) > 15:
            print(f"  ... ve {len(target_jobs) - 15} satır daha.")
        return 2

    if genai is None or genai_types is None:
        print("HATA: 'google-genai' paketi kurulu değil (pip install -U google-genai). Sahte/boş MP3 üretilmedi.")
        return 2

    if imageio_ffmpeg is None:
        print("HATA: 'imageio-ffmpeg' paketi kurulu değil. Sahte/boş MP3 üretilmedi.")
        return 2

    ffmpeg_exe = imageio_ffmpeg.get_ffmpeg_exe()
    client = genai.Client(api_key=api_key)
    audio_cfg = cast.get("audio_format", {})
    abi_limit = ch_cfg.get("abi_crossing_duration_sec")

    statuses: dict[str, dict[str, Any]] = {}
    failed: list[tuple[str, str]] = []
    flagged: list[tuple[str, str]] = []
    ok_count = 0
    total_bytes = 0

    print(
        f"{args.chapter} Gemini TTS ({'PREVIEW' if args.preview else 'APPLY'}) başlıyor: "
        f"{len(target_jobs)} dosya | model={model_name} | hedef={out_dir}"
    )

    for j in target_jobs:
        try:
            _, size, dur, flag = synthesize_job_with_gemini(
                client,
                model_name,
                ffmpeg_exe,
                j,
                out_dir,
                audio_cfg,
                abi_crossing_limit=float(abi_limit) if abi_limit is not None else None,
            )
            ok_count += 1
            total_bytes += size
            dur_str = f"{dur:.2f}s" if dur is not None else "?s"
            flag_str = f" [UYARI: {flag}]" if flag else ""
            print(f"[OK] {j.filename:42s} ({size:6d} B, {dur_str}){flag_str}")
            statuses[j.filename] = {
                "status": "generated" if args.apply else "preview_only",
                "bytes": size,
                "duration_sec": round(dur, 3) if dur is not None else None,
                "duration_flag": flag,
            }
            if flag:
                flagged.append((j.filename, flag))
        except Exception as exc:
            print(f"[HATA] {j.filename:40s} <- {exc}")
            failed.append((j.filename, str(exc)))
            statuses[j.filename] = {"status": "failed", "error": str(exc)}

    print("-" * 78)
    print(
        f"Tamamlanan: {ok_count}/{len(target_jobs)} | "
        f"Toplam: {total_bytes / 1024:.1f} KB"
    )
    if flagged:
        print("Süre uyarısı alan dosyalar:")
        for fname, fl in flagged:
            print(f"  - {fname}: {fl}")
    if failed:
        print("Üretilemeyen satırlar:")
        for fname, err in failed:
            print(f"  - {fname}: {err}")

    if args.apply:
        update_manifest_for_chapter(cast, args.chapter, model_name, all_jobs, statuses)
        print(f"Manifest güncellendi: {MANIFEST_PATH}")

    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
