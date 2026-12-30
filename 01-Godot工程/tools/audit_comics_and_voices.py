#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""《逆熵-候鸟》全 15 章（CH00–CH14）动态漫语言、画面元数据与人物语音防出戏审计工具。

功能：
  1. 扫描 data/prologue/comics/*.json（全部 16 份动态漫，覆盖 CH00–CH14）并校验：
     - 背景图存在性、PNG 尺寸与 16:9 比例、bg_fallback 残留；
     - 字幕文本错别字/标点规范/禁用旧稿词/418 年龄/剧透认知门禁；
     - 字幕文本与 voice_manifest.json 的 spoken_text / text 漂移（改字未重配）；
     - 字幕是否含角色直白引语却用旁白男声代读（出戏风险）。
  2. 对全部动态漫语音（144 条）及全工程语音（dialogues / comics / battle / banks）进行真实波形声学分析：
     - 解码：优先使用 macOS 原生 afconvert 或 ffmpeg 转为 16kHz 单声道 16-bit PCM WAV；
     - 检测缺失/空文件/解码错误、首尾静音 >0.8s、结尾截断（末 40ms 突断高能）、削波、异常响度；
     - 计算 CJK 有效字数 / 实际时长（chars_per_sec），标出语速过快 (>7.5 字/秒)、过慢 (<1.8 字/秒) 或与 manifest 时长偏差 >0.35s 的陈旧音频；
     - 使用自相关基频估计（F0 Hz）与频谱质心（Hz）按角色聚类，自动标出：
       * 跨章变声 / 离群基频（|F0 - 角色中位数| > 28%）；
       * 性别/年龄倒挂（如 17 岁少女/女角出现男低音 F0，或成年男低音偏高）；
       * 仍在使用 edge-tts 或旧/错配 voice_id 的残留条目。
  3. 仅检测环境是否配置了 BreezeBlue Key（绝不打印任何密钥值）。

用法：
  python3 01-Godot工程/tools/audit_comics_and_voices.py
  python3 01-Godot工程/tools/audit_comics_and_voices.py --all-voices --json-out /tmp/audit.json
"""
from __future__ import annotations

import argparse
import array
import concurrent.futures
import json
import math
import os
import re
import shutil
import statistics
import struct
import subprocess
import sys
import tempfile
import wave
from collections import defaultdict
from pathlib import Path
from typing import Any

# 15 章动态漫按主线顺序排列
COMIC_ORDER: list[tuple[str, str]] = [
    ("CH00-开场", "opening.json"),
    ("CH00-启航", "departure.json"),
    ("CH01-火星", "mars_prelude.json"),
    ("CH02-金星", "venus_arrival.json"),
    ("CH03-比邻星b", "proxima_arrival.json"),
    ("CH04-天仓五e", "tauceti_arrival.json"),
    ("CH05-蒂加登星b", "teegarden_arrival.json"),
    ("CH06-TRAPPIST-1e", "trappist_arrival.json"),
    ("CH07-LHS1140b", "lhs1140_six_failures.json"),
    ("CH08-TOI700d", "toi700_arrival.json"),
    ("CH09-K2-18b", "k218b_split.json"),
    ("CH10-Kepler-186f", "kepler186_arrival.json"),
    ("CH11-Kepler-442b", "kepler442_arrival.json"),
    ("CH12-Kepler-452b", "k452_truth.json"),
    ("CH13-地球", "earth_tide.json"),
    ("CH14-归巢", "homecoming_migrant.json"),
]

# 严禁出现的废弃旧稿术语
BANNED_TERMS: list[str] = [
    "先遣队",
    "第一批",
    "哈尔登·沃斯",
    "哈尔登",
    "外星文明",
    "先遣回收",
]

# 角色声学期望基频范围 (Hz) 与 VOICE_API.md 独占 voice_id 对照
EXPECTED_SPEAKER_PROFILES: dict[str, dict[str, Any]] = {
    "417": {"voice_id": "voc_548ttgz4v6pd", "f0_min": 95.0, "f0_max": 175.0, "gender": "M", "age": "17"},
    "418": {"voice_id": "voc_rw3gy8k6ea72", "f0_min": 165.0, "f0_max": 285.0, "gender": "F", "age": "17"},
    "418（通讯器）": {"voice_id": "voc_rw3gy8k6ea72", "f0_min": 165.0, "f0_max": 285.0, "gender": "F", "age": "17"},
    "旁白": {"voice_id": "voc_dbcqe5r7ua5a", "f0_min": 80.0, "f0_max": 150.0, "gender": "M", "age": "narr"},
    "系统": {"voice_id": "voc_dbcqe5r7ua5a", "f0_min": 80.0, "f0_max": 150.0, "gender": "M", "age": "narr"},
    "老陈": {"voice_id": "voc_mvhtw9vnmsz8", "f0_min": 72.0, "f0_max": 130.0, "gender": "M", "age": "62"},
    "陈守义": {"voice_id": "voc_mvhtw9vnmsz8", "f0_min": 72.0, "f0_max": 130.0, "gender": "M", "age": "62"},
    "老陈（通讯）": {"voice_id": "voc_mvhtw9vnmsz8", "f0_min": 72.0, "f0_max": 130.0, "gender": "M", "age": "62"},
    "托马": {"voice_id": "voc_fknycf4tmgsc", "f0_min": 92.0, "f0_max": 168.0, "gender": "M", "age": "35"},
    "伊内斯": {"voice_id": "voc_gfnujayzu94r", "f0_min": 145.0, "f0_max": 235.0, "gender": "F", "age": "55"},
    "苗岚": {"voice_id": "voc_vbgpgayg9rmb", "f0_min": 162.0, "f0_max": 255.0, "gender": "F", "age": "35"},
    "7": {"voice_id": "voc_dmygncacknrm", "f0_min": 120.0, "f0_max": 215.0, "gender": "M", "age": "19"},
    "七": {"voice_id": "voc_dmygncacknrm", "f0_min": 120.0, "f0_max": 215.0, "gender": "M", "age": "19"},
    "312": {"voice_id": "voc_37rfhedn863n", "f0_min": 78.0, "f0_max": 140.0, "gender": "M", "age": "42"},
    "312（旧录音）": {"voice_id": "voc_37rfhedn863n", "f0_min": 78.0, "f0_max": 140.0, "gender": "M", "age": "42"},
    "312（旧终端）": {"voice_id": "voc_37rfhedn863n", "f0_min": 78.0, "f0_max": 140.0, "gender": "M", "age": "42"},
    "顾长明": {"voice_id": "voc_37rfhedn863n", "f0_min": 78.0, "f0_max": 140.0, "gender": "M", "age": "42"},
    "凡恩": {"voice_id": "voc_z62npu3sytxz", "f0_min": 72.0, "f0_max": 128.0, "gender": "M", "age": "48"},
    "凡恩（通讯器）": {"voice_id": "voc_z62npu3sytxz", "f0_min": 72.0, "f0_max": 128.0, "gender": "M", "age": "48"},
    "林砚": {"voice_id": "voc_mbxnyzdjwqv9", "f0_min": 92.0, "f0_max": 162.0, "gender": "M", "age": "28"},
    "E-04": {"voice_id": "voc_mbxnyzdjwqv9", "f0_min": 92.0, "f0_max": 162.0, "gender": "M", "age": "28"},
    "井主": {"voice_id": "voc_hbnv799kc7bz", "f0_min": 65.0, "f0_max": 115.0, "gender": "M", "age": "entity"},
    "天幕·牧者": {"voice_id": "voc_hbnv799kc7bz", "f0_min": 65.0, "f0_max": 115.0, "gender": "M", "age": "entity"},
    "牧者": {"voice_id": "voc_hbnv799kc7bz", "f0_min": 65.0, "f0_max": 115.0, "gender": "M", "age": "entity"},
}

SPEAKER_CANONICAL: dict[str, str] = {
    "418（通讯器）": "418",
    "陈守义": "老陈",
    "老陈（通讯）": "老陈",
    "七": "7",
    "312（旧录音）": "312",
    "312（旧终端）": "312",
    "顾长明": "312",
    "凡恩（通讯器）": "凡恩",
    "E-04": "林砚",
    "天幕·牧者": "井主",
    "牧者": "井主",
    "系统": "旁白",
}

RE_CJK = re.compile(r"[\u4e00-\u9fff]")
RE_SPOKEN_CHAR = re.compile(r"[\u4e00-\u9fffA-Za-z0-9]")


def read_png_size(path: Path) -> tuple[int, int] | None:
    try:
        with path.open("rb") as f:
            hdr = f.read(24)
        if len(hdr) < 24 or hdr[:8] != b"\x89PNG\r\n\x1a\n":
            return None
        w, h = struct.unpack(">II", hdr[16:24])
        return (w, h)
    except OSError:
        return None


def detect_decoder() -> str:
    if shutil.which("afconvert"):
        return "afconvert"
    if shutil.which("ffmpeg"):
        return "ffmpeg"
    return "none"


def decode_to_pcm16_mono(audio_path: Path, decoder: str, sample_rate: int = 16000) -> tuple[int, array.array] | None:
    if not audio_path.exists() or audio_path.stat().st_size == 0:
        return None
    if audio_path.suffix.lower() == ".wav":
        try:
            with wave.open(str(audio_path), "rb") as wf:
                sr = wf.getframerate()
                nch = wf.getnchannels()
                raw = wf.readframes(wf.getnframes())
                samples = array.array("h")
                samples.frombytes(raw)
                if nch > 1:
                    samples = samples[::nch]
                return (sr, samples)
        except Exception:
            return None

    with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as tf:
        tmp_wav = Path(tf.name)
    try:
        if decoder == "afconvert":
            cmd = [
                "afconvert",
                "-f", "WAVE",
                "-d", f"LEI16@{sample_rate}",
                "-c", "1",
                str(audio_path),
                str(tmp_wav),
            ]
        elif decoder == "ffmpeg":
            cmd = [
                "ffmpeg", "-v", "error", "-y",
                "-i", str(audio_path),
                "-ac", "1", "-ar", str(sample_rate),
                "-f", "wav", str(tmp_wav),
            ]
        else:
            return None
        res = subprocess.run(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=15)
        if res.returncode != 0 or not tmp_wav.exists() or tmp_wav.stat().st_size < 44:
            return None
        with wave.open(str(tmp_wav), "rb") as wf:
            sr = wf.getframerate()
            raw = wf.readframes(wf.getnframes())
            samples = array.array("h")
            samples.frombytes(raw)
            return (sr, samples)
    except Exception:
        return None
    finally:
        try:
            tmp_wav.unlink(missing_ok=True)
        except OSError:
            pass


def _frame_rms(samples: array.array, start: int, end: int) -> float:
    n = max(1, end - start)
    s = 0.0
    for i in range(start, end):
        v = samples[i] / 32768.0
        s += v * v
    return math.sqrt(s / n)


def _estimate_f0_autocorr(frame: list[float], sr: int, fmin: float = 65.0, fmax: float = 340.0) -> float | None:
    n = len(frame)
    mean_v = sum(frame) / n
    x = [v - mean_v for v in frame]
    energy = sum(v * v for v in x)
    if energy < 1e-4:
        return None
    min_lag = max(1, int(sr / fmax))
    max_lag = min(n // 2, int(sr / fmin))
    if min_lag >= max_lag:
        return None

    # Normalized autocorrelation
    best_lag = -1
    best_r = 0.0
    corrs: dict[int, float] = {}
    for lag in range(min_lag, max_lag + 1):
        dot = 0.0
        e1 = 0.0
        e2 = 0.0
        limit = n - lag
        for i in range(limit):
            a = x[i]
            b = x[i + lag]
            dot += a * b
            e1 += a * a
            e2 += b * b
        denom = math.sqrt(e1 * e2)
        r = (dot / denom) if denom > 1e-9 else 0.0
        corrs[lag] = r
        if r > best_r:
            best_r = r
            best_lag = lag
    if best_r < 0.45 or best_lag <= 0:
        return None
    # Octave-error guard: check if half-lag (double frequency) is nearly as strong
    half_lag = best_lag // 2
    if half_lag >= min_lag:
        for cand in range(max(min_lag, half_lag - 2), min(max_lag, half_lag + 3)):
            if corrs.get(cand, 0.0) >= best_r * 0.90:
                best_lag = cand
                break
    return float(sr) / float(best_lag)


def _fft_radix2(re_arr: list[float], im_arr: list[float]) -> None:
    n = len(re_arr)
    j = 0
    for i in range(1, n):
        bit = n >> 1
        while j & bit:
            j ^= bit
            bit >>= 1
        j ^= bit
        if i < j:
            re_arr[i], re_arr[j] = re_arr[j], re_arr[i]
            im_arr[i], im_arr[j] = im_arr[j], im_arr[i]
    length = 2
    while length <= n:
        ang = -2.0 * math.pi / length
        wlen_r = math.cos(ang)
        wlen_i = math.sin(ang)
        half = length >> 1
        for i in range(0, n, length):
            wr = 1.0
            wi = 0.0
            for k in range(half):
                u_r = re_arr[i + k]
                u_i = im_arr[i + k]
                v_r = re_arr[i + k + half] * wr - im_arr[i + k + half] * wi
                v_i = re_arr[i + k + half] * wi + im_arr[i + k + half] * wr
                re_arr[i + k] = u_r + v_r
                im_arr[i + k] = u_i + v_i
                re_arr[i + k + half] = u_r - v_r
                im_arr[i + k + half] = u_i - v_i
                nwr = wr * wlen_r - wi * wlen_i
                wi = wr * wlen_i + wi * wlen_r
                wr = nwr
        length <<= 1


def _spectral_centroid(frame: list[float], sr: int) -> float:
    n = 512
    re_a = [0.0] * n
    im_a = [0.0] * n
    lim = min(n, len(frame))
    for i in range(lim):
        w = 0.5 - 0.5 * math.cos(2.0 * math.pi * i / (lim - 1))
        re_a[i] = frame[i] * w
    _fft_radix2(re_a, im_a)
    num = 0.0
    den = 0.0
    half = n // 2
    df = sr / float(n)
    for k in range(1, half):
        mag = math.hypot(re_a[k], im_a[k])
        freq = k * df
        if 80.0 <= freq <= 4200.0:
            num += freq * mag
            den += mag
    return (num / den) if den > 1e-9 else 0.0


def analyze_audio_file(audio_path: Path, decoder: str) -> dict[str, Any]:
    if not audio_path.exists():
        return {"ok": False, "error": "missing_file"}
    size_bytes = audio_path.stat().st_size
    if size_bytes == 0:
        return {"ok": False, "error": "zero_byte_file", "size_bytes": 0}
    decoded = decode_to_pcm16_mono(audio_path, decoder, sample_rate=16000)
    if decoded is None:
        return {"ok": False, "error": "decode_failed", "size_bytes": size_bytes}
    sr, samples = decoded
    total_n = len(samples)
    if total_n < int(sr * 0.05):
        return {"ok": False, "error": "too_short_pcm", "size_bytes": size_bytes, "duration_s": total_n / float(sr)}

    duration_s = total_n / float(sr)
    peak_raw = max(abs(min(samples)), abs(max(samples)))
    peak = peak_raw / 32768.0
    rms = _frame_rms(samples, 0, total_n)
    rms_db = 20.0 * math.log10(max(rms, 1e-7))

    # Leading & trailing silence using 20ms windows (threshold -42 dBFS ~ 0.008)
    win_20ms = max(1, int(sr * 0.02))
    sil_thresh = 0.008
    lead_frames = 0
    for pos in range(0, total_n - win_20ms + 1, win_20ms):
        if _frame_rms(samples, pos, pos + win_20ms) < sil_thresh:
            lead_frames += 1
        else:
            break
    trail_frames = 0
    for pos in range(total_n - win_20ms, -1, -win_20ms):
        if _frame_rms(samples, pos, pos + win_20ms) < sil_thresh:
            trail_frames += 1
        else:
            break
    leading_silence_s = lead_frames * 0.02
    trailing_silence_s = trail_frames * 0.02

    # Abrupt end-cutoff check: high RMS in final 40ms with virtually 0ms trailing silence
    tail_40ms = min(total_n, int(sr * 0.04))
    tail_rms = _frame_rms(samples, total_n - tail_40ms, total_n)
    tail_rms_db = 20.0 * math.log10(max(tail_rms, 1e-7))
    abrupt_cutoff = (trailing_silence_s < 0.02 and tail_rms_db > -22.0)

    # Pitch (F0) & spectral centroid over voiced 40ms frames (downsampled by 2 -> 8kHz for fast autocorr)
    ds_sr = sr // 2
    ds_samples = [samples[i] / 32768.0 for i in range(0, total_n, 2)]
    frame_len = int(ds_sr * 0.04)  # 320 samples @ 8kHz
    hop = int(ds_sr * 0.03)        # 240 samples @ 8kHz
    f0_vals: list[float] = []
    centroids: list[float] = []
    # Cap analyzed frames to ~75 evenly spaced voiced windows for speed on long clips
    total_frames = max(1, (len(ds_samples) - frame_len) // hop)
    stride = max(1, total_frames // 75)
    for fi in range(0, total_frames, stride):
        st = fi * hop
        fr = ds_samples[st : st + frame_len]
        fr_rms = math.sqrt(sum(v * v for v in fr) / len(fr))
        if fr_rms < max(0.018, rms * 0.35):
            continue
        f0 = _estimate_f0_autocorr(fr, ds_sr)
        if f0 is not None:
            f0_vals.append(f0)
            centroids.append(_spectral_centroid(fr, ds_sr))

    f0_median = statistics.median(f0_vals) if f0_vals else 0.0
    f0_iqr = (
        (statistics.quantiles(f0_vals, n=4)[2] - statistics.quantiles(f0_vals, n=4)[0])
        if len(f0_vals) >= 4
        else 0.0
    )
    centroid_median = statistics.median(centroids) if centroids else 0.0

    return {
        "ok": True,
        "size_bytes": size_bytes,
        "duration_s": round(duration_s, 3),
        "peak": round(peak, 4),
        "clipping": peak >= 0.992,
        "rms_db": round(rms_db, 2),
        "leading_silence_s": round(leading_silence_s, 3),
        "trailing_silence_s": round(trailing_silence_s, 3),
        "tail_rms_db": round(tail_rms_db, 2),
        "abrupt_cutoff": abrupt_cutoff,
        "f0_median_hz": round(f0_median, 1),
        "f0_iqr_hz": round(f0_iqr, 1),
        "voiced_frames": len(f0_vals),
        "centroid_hz": round(centroid_median, 1),
    }


def check_text_issues(text: str, chapter_idx: int) -> list[dict[str, str]]:
    issues: list[dict[str, str]] = []
    if not text.strip():
        issues.append({"severity": "P0", "kind": "empty_text", "detail": "字幕文本为空"})
        return issues

    for term in BANNED_TERMS:
        if term in text:
            issues.append({"severity": "P0", "kind": "banned_term", "detail": f"含禁用旧稿词：{term}"})

    # 418 age check (must be 17/18, never 26)
    if ("418" in text or "苏未晞" in text) and ("26岁" in text or "二十六岁" in text):
        issues.append({"severity": "P0", "kind": "wrong_418_age", "detail": "418 年龄错写为 26 岁（应为 17 岁）"})

    # Epistemic gate checks
    if chapter_idx < 3 and "林砚" in text:
        issues.append({"severity": "P0", "kind": "epistemic_leak", "detail": f"CH{chapter_idx:02d} 过早提及林砚（应 CH03 获救）"})
    if chapter_idx < 12 and ("井主" in text or "天幕·牧者" in text or "牧者" in text):
        issues.append({"severity": "P0", "kind": "epistemic_leak", "detail": f"CH{chapter_idx:02d} 过早提及井主/牧者"})

    # Punctuation / typo checks
    if ",," in text or "。。" in text or "，，" in text:
        issues.append({"severity": "P2", "kind": "dup_punct", "detail": "含重复标点"})
    if re.search(r"[\u4e00-\u9fff][,\?!;:]", text):
        issues.append({"severity": "P2", "kind": "halfwidth_punct", "detail": "中文字符后紧跟半角英文标点"})
    for op, cl in [("「", "」"), ("『", "』"), ("“", "”"), ("（", "）"), ("《", "》")]:
        if text.count(op) != text.count(cl):
            issues.append({"severity": "P1", "kind": "unmatched_quote", "detail": f"括号/引号未成对：{op}{cl}"})

    # Direct quoted character speech in narrator-voiced comic line (potential voice-mismatch flag)
    if "「" in text and "」" in text:
        issues.append({"severity": "INFO", "kind": "quoted_dialogue_in_comic", "detail": "含角色直接引语「…」，需确认是否应由对应角色音色朗读而非旁白代读"})

    return issues


def resolve_res_path(project_root: Path, res_path: str) -> Path:
    rel = res_path[len("res://") :] if res_path.startswith("res://") else res_path
    return project_root / rel


def canonical_speaker(spk: str) -> str:
    return SPEAKER_CANONICAL.get(spk, spk)


def run_audit(project_root: Path, all_voices: bool, workers: int) -> dict[str, Any]:
    decoder = detect_decoder()
    manifest_path = project_root / "data/prologue/voice_manifest.json"
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))

    # Build lookup for comics entries in voice_manifest by normalized path
    manifest_comic_by_path: dict[str, dict[str, Any]] = {}
    for entry in manifest.get("comics", []):
        manifest_comic_by_path[str(entry.get("path", ""))] = entry

    # 1. Collect all comic lines across 16 comic JSONs
    comic_records: list[dict[str, Any]] = []
    chapter_summaries: list[dict[str, Any]] = []
    comics_dir = project_root / "data/prologue/comics"

    for idx_order, (ch_label, fname) in enumerate(COMIC_ORDER):
        ch_num_m = re.match(r"CH(\d+)", ch_label)
        ch_num = int(ch_num_m.group(1)) if ch_num_m else idx_order
        cpath = comics_dir / fname
        if not cpath.exists():
            chapter_summaries.append({"chapter": ch_label, "file": fname, "error": "missing_json"})
            continue
        cdata = json.loads(cpath.read_text(encoding="utf-8"))
        scenes = cdata.get("scenes", [])
        scene_cnt = len(scenes)
        line_cnt = 0
        ch_issues_cnt = 0

        for s_idx, sc in enumerate(scenes):
            bg_res = str(sc.get("bg", ""))
            bg_file = resolve_res_path(project_root, bg_res) if bg_res else None
            bg_exists = bool(bg_file and bg_file.exists())
            png_sz = read_png_size(bg_file) if bg_exists and bg_file else None
            bg_issues: list[dict[str, str]] = []
            if not bg_exists:
                bg_issues.append({"severity": "P0", "kind": "missing_bg", "detail": f"缺少分镜图片: {bg_res}"})
            elif png_sz:
                w, h = png_sz
                aspect = w / max(1, h)
                if abs(aspect - 16.0 / 9.0) > 0.03:
                    bg_issues.append({"severity": "P1", "kind": "bg_aspect", "detail": f"分镜非 16:9 ({w}x{h})"})
            if sc.get("bg_fallback"):
                bg_issues.append({"severity": "INFO", "kind": "has_fallback", "detail": f"仍配置 bg_fallback={sc.get('bg_fallback')}"})

            for l_idx, line in enumerate(sc.get("lines", [])):
                line_cnt += 1
                text = str(line.get("text", ""))
                voice_res = str(line.get("voice", ""))
                hold = float(line.get("hold", 0.2))
                vm_entry = manifest_comic_by_path.get(voice_res, {})
                t_issues = check_text_issues(text, ch_num) + list(bg_issues)

                # Check text drift against voice_manifest
                if vm_entry:
                    vm_text = str(vm_entry.get("text", ""))
                    if vm_text and vm_text != text:
                        t_issues.append({
                            "severity": "P1",
                            "kind": "manifest_text_drift",
                            "detail": f"字幕与 manifest 文本不一致：JSON='{text}' vs Manifest='{vm_text}'",
                        })
                else:
                    if voice_res:
                        t_issues.append({
                            "severity": "P1",
                            "kind": "untracked_in_manifest",
                            "detail": f"语音路径未登记在 voice_manifest.json: {voice_res}",
                        })

                ch_issues_cnt += sum(1 for x in t_issues if x["severity"] in ("P0", "P1"))
                comic_records.append({
                    "chapter": ch_label,
                    "chapter_num": ch_num,
                    "comic_id": str(cdata.get("id", fname)),
                    "comic_file": fname,
                    "title": str(cdata.get("title", "")),
                    "scene_index": s_idx,
                    "line_index": l_idx,
                    "bg": bg_res,
                    "bg_size": png_sz,
                    "text": text,
                    "cjk_chars": len(RE_SPOKEN_CHAR.findall(text)),
                    "hold": hold,
                    "voice": voice_res,
                    "manifest_id": str(vm_entry.get("id", "")),
                    "speaker": str(vm_entry.get("speaker", "旁白")),
                    "provider": str(vm_entry.get("provider", "")),
                    "breeze_voice_id": str(vm_entry.get("breeze_voice_id", "")),
                    "manifest_duration_s": float(vm_entry.get("duration_s", 0.0) or 0.0),
                    "issues": t_issues,
                })

        chapter_summaries.append({
            "chapter": ch_label,
            "comic_id": str(cdata.get("id", "")),
            "file": fname,
            "title": str(cdata.get("title", "")),
            "scenes": scene_cnt,
            "lines": line_cnt,
            "static_issues": ch_issues_cnt,
        })

    # 2. Collect all audio files to acoustically analyze (comics + optionally all dialogues/battle/banks)
    voice_items: list[dict[str, Any]] = []
    seen_paths: set[str] = set()
    for rec in comic_records:
        vp = rec["voice"]
        if vp and vp not in seen_paths:
            seen_paths.add(vp)
            voice_items.append({
                "section": "comics",
                "id": rec["manifest_id"] or f"{rec['comic_id']}_{rec['scene_index']}_{rec['line_index']}",
                "path": vp,
                "speaker": rec["speaker"],
                "text": rec["text"],
                "provider": rec["provider"],
                "breeze_voice_id": rec["breeze_voice_id"],
                "manifest_duration_s": rec["manifest_duration_s"],
            })

    if all_voices:
        for sec in ("dialogues", "battle", "banks"):
            for entry in manifest.get(sec, []):
                vp = str(entry.get("path", ""))
                if vp and vp not in seen_paths:
                    seen_paths.add(vp)
                    voice_items.append({
                        "section": sec,
                        "id": str(entry.get("id", "")),
                        "path": vp,
                        "speaker": str(entry.get("speaker", "")),
                        "text": str(entry.get("spoken_text") or entry.get("text") or ""),
                        "provider": str(entry.get("provider", "")),
                        "breeze_voice_id": str(entry.get("breeze_voice_id", "")),
                        "manifest_duration_s": float(entry.get("duration_s", 0.0) or 0.0),
                    })

    # Parallel acoustic analysis
    acoustic_by_path: dict[str, dict[str, Any]] = {}
    with concurrent.futures.ThreadPoolExecutor(max_workers=max(1, workers)) as ex:
        fut_map = {
            ex.submit(analyze_audio_file, resolve_res_path(project_root, item["path"]), decoder): item["path"]
            for item in voice_items
        }
        for fut in concurrent.futures.as_completed(fut_map):
            vp = fut_map[fut]
            acoustic_by_path[vp] = fut.result()

    # 3. Cluster F0 & spectral centroid per canonical speaker across all analyzed items
    speaker_f0s: dict[str, list[float]] = defaultdict(list)
    speaker_centroids: dict[str, list[float]] = defaultdict(list)
    speaker_rms: dict[str, list[float]] = defaultdict(list)
    speaker_providers: dict[str, dict[str, int]] = defaultdict(lambda: defaultdict(int))
    speaker_voice_ids: dict[str, dict[str, int]] = defaultdict(lambda: defaultdict(int))

    for item in voice_items:
        ac = acoustic_by_path.get(item["path"], {})
        cspk = canonical_speaker(item["speaker"])
        speaker_providers[cspk][item["provider"] or "unknown"] += 1
        speaker_voice_ids[cspk][item["breeze_voice_id"] or "none"] += 1
        if ac.get("ok") and ac.get("voiced_frames", 0) >= 3 and ac.get("f0_median_hz", 0.0) > 0:
            speaker_f0s[cspk].append(float(ac["f0_median_hz"]))
            speaker_centroids[cspk].append(float(ac["centroid_hz"]))
            speaker_rms[cspk].append(float(ac["rms_db"]))

    speaker_stats: dict[str, dict[str, Any]] = {}
    for cspk in sorted(set(list(speaker_providers.keys()) + list(speaker_f0s.keys()))):
        f0s = speaker_f0s.get(cspk, [])
        cents = speaker_centroids.get(cspk, [])
        rmss = speaker_rms.get(cspk, [])
        exp = EXPECTED_SPEAKER_PROFILES.get(cspk, {})
        speaker_stats[cspk] = {
            "clip_count": sum(speaker_providers[cspk].values()),
            "voiced_clips": len(f0s),
            "f0_median_hz": round(statistics.median(f0s), 1) if f0s else 0.0,
            "f0_min_hz": round(min(f0s), 1) if f0s else 0.0,
            "f0_max_hz": round(max(f0s), 1) if f0s else 0.0,
            "centroid_median_hz": round(statistics.median(cents), 1) if cents else 0.0,
            "rms_median_db": round(statistics.median(rmss), 2) if rmss else 0.0,
            "providers": dict(speaker_providers[cspk]),
            "voice_ids": dict(speaker_voice_ids[cspk]),
            "expected_voice_id": exp.get("voice_id", ""),
            "expected_f0_range": [exp["f0_min"], exp["f0_max"]] if exp else None,
        }

    # 4. Evaluate anomalies on every voice clip (and attach to comic records)
    voice_anomalies: list[dict[str, Any]] = []
    for item in voice_items:
        vp = item["path"]
        ac = acoustic_by_path.get(vp, {})
        cspk = canonical_speaker(item["speaker"])
        st = speaker_stats.get(cspk, {})
        exp = EXPECTED_SPEAKER_PROFILES.get(item["speaker"]) or EXPECTED_SPEAKER_PROFILES.get(cspk)
        flags: list[dict[str, str]] = []

        if not ac.get("ok"):
            flags.append({"severity": "P0", "kind": "audio_error", "detail": str(ac.get("error", "unknown"))})
        else:
            dur = float(ac["duration_s"])
            nchars = len(RE_SPOKEN_CHAR.findall(item["text"]))
            cps = (nchars / dur) if dur > 0.05 else 99.0
            ac["chars_per_sec"] = round(cps, 2)
            ac["spoken_chars"] = nchars

            if ac["leading_silence_s"] > 0.8:
                flags.append({"severity": "P2", "kind": "leading_silence", "detail": f"开头静音 {ac['leading_silence_s']:.2f}s (>0.8s)"})
            if ac["trailing_silence_s"] > 0.8:
                flags.append({"severity": "P2", "kind": "trailing_silence", "detail": f"结尾静音 {ac['trailing_silence_s']:.2f}s (>0.8s)"})
            if ac["abrupt_cutoff"]:
                flags.append({"severity": "P1", "kind": "abrupt_cutoff", "detail": f"结尾疑似截断（末40ms RMS={ac['tail_rms_db']} dBFS）"})
            if ac["clipping"]:
                flags.append({"severity": "P1", "kind": "clipping", "detail": f"峰值削波 peak={ac['peak']}"})
            if ac["rms_db"] < -32.0 or ac["rms_db"] > -10.0:
                flags.append({"severity": "P1", "kind": "loudness_outlier", "detail": f"异常响度 RMS={ac['rms_db']} dBFS"})
            if nchars >= 6 and (cps > 7.5 or cps < 1.8):
                flags.append({"severity": "P1", "kind": "pace_mismatch", "detail": f"语速/字数失配：{nchars}字/{dur:.2f}s = {cps:.2f}字/秒"})
            if item["manifest_duration_s"] > 0.1 and abs(dur - item["manifest_duration_s"]) > 0.35:
                flags.append({
                    "severity": "P2",
                    "kind": "manifest_dur_drift",
                    "detail": f"实际时长 {dur:.2f}s 与 manifest 记录 {item['manifest_duration_s']:.2f}s 偏差 >0.35s",
                })

            # Speaker consistency & voice_id / provider audit
            if exp:
                if item["breeze_voice_id"] and item["breeze_voice_id"] != exp["voice_id"]:
                    flags.append({
                        "severity": "P0",
                        "kind": "wrong_voice_id",
                        "detail": f"音色 ID 错配：实际 {item['breeze_voice_id']}，应为 {exp['voice_id']}",
                    })
                if "edge" in item["provider"].lower():
                    flags.append({
                        "severity": "P0",
                        "kind": "edge_fallback_residue",
                        "detail": f"核心角色仍残留 edge-tts 回退（provider={item['provider']}）",
                    })
                if ac["voiced_frames"] >= 5 and ac["f0_median_hz"] > 0:
                    f0 = float(ac["f0_median_hz"])
                    if f0 < exp["f0_min"] or f0 > exp["f0_max"]:
                        flags.append({
                            "severity": "P1",
                            "kind": "f0_out_of_persona",
                            "detail": f"基频越界：实测 {f0:.1f}Hz，角色预期 [{exp['f0_min']:.0f}, {exp['f0_max']:.0f}]Hz",
                        })
                    med = float(st.get("f0_median_hz", 0.0))
                    if med > 0 and abs(f0 - med) / med > 0.30:
                        flags.append({
                            "severity": "P1",
                            "kind": "f0_cluster_outlier",
                            "detail": f"基频偏离本角色中位数 >30%：实测 {f0:.1f}Hz vs 中位 {med:.1f}Hz",
                        })

        if flags:
            voice_anomalies.append({
                "section": item["section"],
                "id": item["id"],
                "path": vp,
                "speaker": item["speaker"],
                "provider": item["provider"],
                "breeze_voice_id": item["breeze_voice_id"],
                "text": item["text"],
                "acoustic": ac,
                "flags": flags,
            })

    # Attach acoustic metrics + voice flags to comic_records
    anom_by_path = {a["path"]: a["flags"] for a in voice_anomalies}
    for rec in comic_records:
        rec["acoustic"] = acoustic_by_path.get(rec["voice"], {})
        rec["voice_flags"] = anom_by_path.get(rec["voice"], [])

    env_check = {
        "decoder": decoder,
        "breeze_api_key_set": bool(os.environ.get("BREEZE_API_KEY") or os.environ.get("BREEZEBLUE_API_KEY")),
        "ffmpeg_available": bool(shutil.which("ffmpeg")),
        "afconvert_available": bool(shutil.which("afconvert")),
    }

    return {
        "env": env_check,
        "chapter_summaries": chapter_summaries,
        "comic_records": comic_records,
        "speaker_stats": speaker_stats,
        "voice_anomalies": voice_anomalies,
        "totals": {
            "comics_files": len(chapter_summaries),
            "comic_scenes": sum(int(c.get("scenes", 0)) for c in chapter_summaries),
            "comic_lines": len(comic_records),
            "audio_analyzed": len(voice_items),
            "voice_anomalies_total": len(voice_anomalies),
            "voice_anomalies_p0": sum(1 for a in voice_anomalies if any(f["severity"] == "P0" for f in a["flags"])),
            "voice_anomalies_p1": sum(1 for a in voice_anomalies if any(f["severity"] == "P1" for f in a["flags"])),
            "voice_anomalies_p2": sum(1 for a in voice_anomalies if any(f["severity"] == "P2" for f in a["flags"])),
        },
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="审计全 15 章动态漫语言、画面元数据与人物语音一致性")
    parser.add_argument(
        "--project-root",
        type=Path,
        default=Path(__file__).resolve().parents[1],
        help="Godot 工程目录（默认 01-Godot工程）",
    )
    parser.add_argument("--all-voices", action="store_true", help="同时审计全部对话/战斗/短句音频（约 971 条）")
    parser.add_argument("--workers", type=int, default=8, help="并发声学解码线程数")
    parser.add_argument("--json-out", type=Path, default=None, help="将完整 JSON 结果导出到指定路径")
    args = parser.parse_args()

    result = run_audit(args.project_root, all_voices=args.all_voices, workers=args.workers)
    if args.json_out:
        args.json_out.parent.mkdir(parents=True, exist_ok=True)
        args.json_out.write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")

    tot = result["totals"]
    env = result["env"]
    print(f"=== 动态漫与角色语音全量审计完成 ===")
    print(f"环境: decoder={env['decoder']} afconvert={env['afconvert_available']} ffmpeg={env['ffmpeg_available']} breeze_key_set={env['breeze_api_key_set']}")
    print(f"动态漫: {tot['comics_files']} 部 / {tot['comic_scenes']} 场景 / {tot['comic_lines']} 台词")
    print(f"声学分析: {tot['audio_analyzed']} 条 | 异常总计 {tot['voice_anomalies_total']} (P0={tot['voice_anomalies_p0']}, P1={tot['voice_anomalies_p1']}, P2={tot['voice_anomalies_p2']})")

    print("\n--- 核心角色声学聚类统计 ---")
    for spk, st in result["speaker_stats"].items():
        if st["clip_count"] >= 3 or spk in EXPECTED_SPEAKER_PROFILES:
            print(
                f"  {spk:12s} clips={st['clip_count']:3d} F0_med={st['f0_median_hz']:5.1f}Hz "
                f"[{st['f0_min_hz']:5.1f}-{st['f0_max_hz']:5.1f}] cent={st['centroid_median_hz']:6.1f}Hz "
                f"rms={st['rms_median_db']:6.2f}dB providers={st['providers']} vid={st['voice_ids']}"
            )
    return 0


if __name__ == "__main__":
    sys.exit(main())
