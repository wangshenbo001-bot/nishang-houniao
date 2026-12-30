#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""《逆熵-候鸟》语音生成器（v1.0 11独占音色肖像重构版 + 预设混编方案）。

音色规矩（2026-12-27 Phase 0-B 肖像人设对齐重构，11 独占个人音色）：
  * 11 个“独占” BreezeBlue 个人音色互不重合、也不给任何普通 NPC/杂兵：
      - 417                 BreezeBlue 男主·417          voc_548ttgz4v6pd  (原版保留)
      - 418 / 通讯器         BreezeBlue 女主·418          voc_rw3gy8k6ea72  (原版保留)
      - 旁白/系统/终端/AI     BreezeBlue 夜城旁白·男声     voc_dbcqe5r7ua5a  (原版保留)
      - 老陈（陈守义）        BreezeBlue 老陈·陈守义       voc_mvhtw9vnmsz8  (62岁白发老修船工，低沉厚实微哑)
      - 托马                 BreezeBlue 托马·机械师       voc_fknycf4tmgsc  (35岁刀疤前安保，硬朗干燥中低男声)
      - 伊内斯               BreezeBlue 伊内斯·厨娘       voc_gfnujayzu94r  (55岁白发食堂厨娘，低沉温厚女中低音)
      - 苗岚                 BreezeBlue 苗岚·医生         voc_vbgpgayg9rmb  (35岁短发眼镜女医生，清冷稳重女中音)
      - 7                   BreezeBlue 七·黑客少年       voc_dmygncacknrm  (19岁街头黑客小伙，清朗敏锐青年男声)
      - 312 / 顾长明 / 旧录音 BreezeBlue 三一二·顾长明     voc_37rfhedn863n  (42岁清瘦工程师父亲，温和疲惫中低男声)
      - 凡恩 / 通讯器        BreezeBlue 凡恩·隐藏之王     voc_z62npu3sytxz  (48岁银鬓执政官，深沉光滑贵族男低中音)
      - 林砚 / E-04         BreezeBlue 林砚·勘测员       voc_mbxnyzdjwqv9  (28岁地质勘测员，清澈干练青年男中音)
  * 普通 NPC / 回收机兵通讯继续使用非独占预设音色：BreezeBlue 中文预设
    （专业翻译官 voc_cc9mhfrqw4z2 / 香农小姐 voc_b86bfwct4cjn）或 edge-tts 中文预设
    （云健/云扬/云希/云夏/晓晓），绝不复用上述 11 个独占音色。
  * 417/418 及核心角色逐句语气：在 TONES 里单独写语气提示（结合语境），
    与基础人设 instruction 一起送给 BreezeBlue；不再只用一条通用提示。
  * 动态漫旁白统一“夜城旁白·男声”（voc_dbcqe5r7ua5a）。
口语规则：{hero}/{guide} 读成“你”；编号读中文（四一七/三一二）；去掉方括号前缀与动作括号。
旁白/系统类保留原“夜城旁白”音色；只对动态漫文件裁首尾静音（让对白更连贯）。

用法：
  python tools/voice/generate_voice_breeze.py                 # 只补未生成/音色过期的
  python tools/voice/generate_voice_breeze.py --force          # 全部重生成
  python tools/voice/generate_voice_breeze.py --only dialogues comics
  python tools/voice/generate_voice_breeze.py --ids d_p2_fann_check_3,opening_00
  python tools/voice/generate_voice_breeze.py --dry-run
"""
from __future__ import annotations

import argparse
import asyncio
import concurrent.futures
import json
import os
import re
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.request
import wave
from datetime import datetime
from pathlib import Path

sys.stdout.reconfigure(encoding="utf-8")

try:
    import edge_tts
except Exception:  # noqa: BLE001
    edge_tts = None

KEY = os.environ.get("BREEZE_API_KEY", "") or os.environ.get("BREEZEBLUE_API_KEY", "")  # 公开副本不携带密钥；向作者要 key，或设置环境变量 BREEZE_API_KEY
API = "https://api.breeze.blue/v1/text-to-speech/%s/stream?output_format=mp3"

# BreezeBlue 音色（11 个核心角色独占个人音色 + 2 个非独占中文预设给普通 NPC/回收机兵）
VOICES = {
    "hero": "voc_548ttgz4v6pd",
    "guide": "voc_rw3gy8k6ea72",
    "narr": "voc_dbcqe5r7ua5a",
    "chen": "voc_mvhtw9vnmsz8",
    "toma": "voc_fknycf4tmgsc",
    "ines": "voc_gfnujayzu94r",
    "miao": "voc_vbgpgayg9rmb",
    "seven": "voc_dmygncacknrm",
    "v312": "voc_37rfhedn863n",
    "fann": "voc_z62npu3sytxz",
    "linyan": "voc_mbxnyzdjwqv9",
    "well_master": "voc_hbnv799kc7bz",
    "translator": "voc_cc9mhfrqw4z2",
    "xiangnong": "voc_b86bfwct4cjn",
    "recycler": "voc_cc9mhfrqw4z2",
}
VOICE_NAMES = {
    "hero": "男主·417",
    "guide": "女主·418",
    "narr": "夜城旁白·男声",
    "chen": "老陈·陈守义",
    "toma": "托马·机械师",
    "ines": "伊内斯·厨娘",
    "miao": "苗岚·医生",
    "seven": "七·黑客少年",
    "v312": "三一二·顾长明",
    "fann": "凡恩·隐藏之王",
    "linyan": "林砚·勘测员",
    "well_master": "井主·天幕牧者",
    "translator": "专业翻译官（中文·预设）",
    "xiangnong": "香农小姐（清冷·预设）",
    "recycler": "专业翻译官（回收机兵通讯·预设）",
}
BREEZE_SPEED = {
    "hero": 0.94,
    "guide": 0.97,
    "narr": 0.95,
    "chen": 0.93,
    "toma": 0.96,
    "ines": 0.96,
    "miao": 0.96,
    "seven": 1.02,
    "v312": 0.93,
    "fann": 0.94,
    "linyan": 0.96,
    "well_master": 0.88,
    "translator": 0.86,
    "xiangnong": 0.90,
    "recycler": 0.94,
}
BREEZE_PITCH = {
    "hero": 0.97,
    "guide": 0.98,
    "narr": 0.97,
    "chen": 1.00,
    "toma": 1.00,
    "ines": 1.00,
    "miao": 1.00,
    "seven": 1.00,
    "v312": 1.00,
    "fann": 1.00,
    "linyan": 1.00,
    "well_master": 0.91,
    "translator": 0.86,
    "xiangnong": 0.98,
    "recycler": 0.80,
}

# edge-tts 预设音色（普通 NPC / 7；不与上面 4 个独占音色重合）
EDGE_VOICES = {
    "seven": {
        "voice": "zh-CN-YunxiNeural", "rate": "+5%", "pitch": "+4Hz", "post": 1.03,
        "display": "云希·少年男声（Edge 预设）",
        "desc": "十九岁少年，机灵、语速偏快、带一点防备，不要播音腔。",
    },
    "chen": {
        "voice": "zh-CN-YunjianNeural", "rate": "-8%", "pitch": "-14Hz", "post": 0.90,
        "display": "云健·老年男声（Edge 预设）",
        "desc": "快六十岁的老修船工，声音沉、沙哑、慢，带点倔。",
    },
    "toma": {
        "voice": "zh-CN-YunyangNeural", "rate": "-4%", "pitch": "-8Hz", "post": 0.95,
        "display": "云扬·中年男声（Edge 预设）",
        "desc": "三十多岁的男人，压低声音，警惕、阴沉。",
    },
    "broker": {
        "voice": "zh-CN-YunxiNeural", "rate": "-2%", "pitch": "-4Hz", "post": 0.93,
        "display": "云希·成年男声（Edge 预设）",
        "desc": "三十多岁的黑市情报商，油滑、压低声音、话里有话。",
    },
    "worker": {
        "voice": "zh-CN-YunxiNeural", "rate": "+4%", "pitch": "-8Hz", "post": 0.97,
        "display": "云希·维修工（Edge 预设）",
        "desc": "三十多岁的维修工，随意、粗糙一点。",
    },
    "dockhand": {
        "voice": "zh-CN-YunyangNeural", "rate": "-4%", "pitch": "-10Hz", "post": 0.88,
        "display": "云扬·老船工（Edge 预设）",
        "desc": "五十岁上下的船工，声音沙哑、慢。",
    },
    "thug": {
        "voice": "zh-CN-YunjianNeural", "rate": "+6%", "pitch": "-4Hz", "post": 0.84,
        "display": "云健·粗野男声（Edge 预设）",
        "desc": "三十多岁的黑市地头蛇，粗鲁、不耐烦、带点嘲讽。",
    },
    "ines": {
        "voice": "zh-CN-XiaoxiaoNeural", "rate": "-6%", "pitch": "-12Hz", "post": 0.92,
        "display": "晓晓·中年女声（Edge 预设）",
        "desc": "五十岁上下的厨娘，声音压低、粗一点，不耐烦但有点暖。",
    },
    "child": {
        "voice": "zh-CN-YunxiaNeural", "rate": "+0%", "pitch": "+0Hz", "post": 1.08,
        "display": "云夏·童声（Edge 预设）",
        "desc": "十岁上下的小孩，声音细、怯，短句。",
    },
    "gardener": {
        "voice": "zh-CN-YunyangNeural", "rate": "-22%", "pitch": "-22Hz", "post": 0.80,
        "display": "云扬·旧主机（慢·平·Edge 预设）",
        "desc": "老式环境控制主机的合成语音：声音很慢、很平，像放了很久的唱片，没有情绪起伏，不要播音腔。",
    },
    "recycler": {
        "voice": "zh-CN-YunyangNeural", "rate": "-10%", "pitch": "-16Hz", "post": 0.86,
        "display": "云扬·回收机兵（冷·机械·Edge 预设）",
        "desc": "夜城回收机兵的通讯合成语音：平直、冷漠、带金属感，语速偏稳。",
    },
}

# Edge TTS 网络/TLS 不可用时的 BreezeBlue 非独占预设回退（严禁复用 hero/guide/narr/fann 四个独占音色）
EDGE_BREEZE_FALLBACK = {
    "seven": ("translator", 1.06, 1.05, "十九岁少年，机灵、语速偏快、带一点防备，不要播音腔。"),
    "chen": ("translator", 0.86, 0.82, "六十岁上下的老修船工，声音沙哑、低沉、缓慢，带点倔。"),
    "toma": ("translator", 0.92, 0.90, "三十多岁前安保男声，压低声音，警惕、克制、微沉。"),
    "ines": ("xiangnong", 0.92, 0.88, "五十岁上下厨娘，声音略低、稳重、不耐烦但有一点暖意。"),
    "recycler": ("translator", 0.94, 0.78, "机械通讯广播，冰冷、平直、无情绪起伏，短句干脆。"),
}

# --edge-fallback：当 BreezeBlue Key 不可用时，为原走 BreezeBlue 的角色临时用差异化 Edge 神经音色合成，
# 并在 manifest 中保留 breeze_voice_id / breeze_instructions / planned_breeze_voice，待有可用 Key 后一键升级。
EDGE_FALLBACK_FOR_BREEZE = {
    "417": {
        "voice": "zh-CN-YunxiNeural", "rate": "-5%", "pitch": "-6Hz", "post": 0.95,
        "display": "云希·417（Edge临时回退·待升级Breeze男主）",
    },
    "418": {
        "voice": "zh-CN-XiaoyiNeural", "rate": "-2%", "pitch": "-2Hz", "post": 0.98,
        "display": "晓伊·418（Edge临时回退·待升级Breeze女主）",
    },
    "苗岚": {
        "voice": "zh-CN-XiaoxiaoNeural", "rate": "+2%", "pitch": "-4Hz", "post": 0.98,
        "display": "晓晓·苗岚（Edge临时回退·待升级香农小姐）",
    },
    "旁白": {
        "voice": "zh-CN-YunyangNeural", "rate": "-6%", "pitch": "-4Hz", "post": 0.96,
        "display": "云扬·旁白（Edge临时回退·待升级夜城旁白）",
    },
    "系统": {
        "voice": "zh-CN-YunyangNeural", "rate": "-6%", "pitch": "-4Hz", "post": 0.96,
        "display": "云扬·系统（Edge临时回退·待升级夜城旁白）",
    },
    "旧锚 A-1": {
        "voice": "zh-CN-YunjianNeural", "rate": "-16%", "pitch": "-18Hz", "post": 0.84,
        "display": "云健·旧锚A-1（Edge临时回退·低沉金属感）",
    },
    "312（旧录音）": {
        "voice": "zh-CN-YunyangNeural", "rate": "-12%", "pitch": "-12Hz", "post": 0.89,
        "display": "云扬·312旧录音（Edge临时回退·慢低磁带感）",
    },
}

# 角色 -> (引擎, 音色 key)
SPEAKER_ROUTE = {
    "417": ("breeze", "hero"),
    "418": ("breeze", "guide"), "418（通讯器）": ("breeze", "guide"),
    "旁白": ("breeze", "narr"), "系统": ("breeze", "narr"), "逆熵核心": ("breeze", "narr"),
    "旧终端": ("breeze", "narr"), "废弃终端": ("breeze", "narr"), "空船日志": ("breeze", "narr"),
    "喇叭": ("breeze", "narr"), "旧锚 A-1": ("breeze", "narr"), "旧基地 B-1": ("breeze", "narr"),
    "清道夫 C-1": ("breeze", "narr"), "灼缘热站 T-1": ("breeze", "narr"),
    "磁暴中继 E-1": ("breeze", "narr"), "沉锚 L-1": ("breeze", "narr"),
    "夜航守卫 N-1": ("breeze", "narr"), "深海主机 D-1": ("breeze", "narr"),
    "寒岸守炉者": ("breeze", "narr"),
    "长庚台 K-11": ("breeze", "narr"),
    "初航之锚 P-12": ("breeze", "narr"),
    "老陈": ("breeze", "chen"), "陈守义": ("breeze", "chen"), "老陈（通讯）": ("breeze", "chen"),
    "托马": ("breeze", "toma"),
    "伊内斯": ("breeze", "ines"),
    "苗岚": ("breeze", "miao"),
    "7": ("breeze", "seven"), "七": ("breeze", "seven"),
    "林砚": ("breeze", "linyan"), "E-04": ("breeze", "linyan"),
    "312": ("breeze", "v312"), "312（旧终端）": ("breeze", "v312"),
    "312（旧录音）": ("breeze", "v312"), "顾长明": ("breeze", "v312"),
    "凡恩": ("breeze", "fann"), "凡恩（通讯器）": ("breeze", "fann"),
    "井主": ("breeze", "well_master"), "天幕·牧者": ("breeze", "well_master"), "井主（投影）": ("breeze", "well_master"),
    # CH14 守巢者使用非独占公共预设香农小姐（0 新增个人音色槽位，维持 13/20）
    "守巢者": ("breeze", "xiangnong"),
    # 普通杂兵 / 回收机兵通讯走非独占预设（绝不复用上述独占音色）
    "门房老李": ("breeze", "translator"), "老板": ("breeze", "translator"),
    "回收机兵（通讯）": ("breeze", "recycler"),
    "轨道回收机（通讯）": ("breeze", "recycler"),
    "过热回收机（通讯）": ("breeze", "recycler"),
    "磁暴回收机（通讯）": ("breeze", "recycler"),
    "旧矿站守卫（通讯）": ("breeze", "recycler"),
    "风带回收机（通讯）": ("breeze", "recycler"),
    "深海潜航机（通讯）": ("breeze", "recycler"),
    "寒岸守卫（通讯）": ("breeze", "recycler"),
    "冰原回收机（通讯）": ("breeze", "recycler"),
    "长庚守卫（通讯）": ("breeze", "recycler"),
    "观测台回收机（通讯）": ("breeze", "recycler"),
    "初航守卫（通讯）": ("breeze", "recycler"),
    "深空回收机（通讯）": ("breeze", "recycler"),
    "夜城禁卫（通讯）": ("breeze", "recycler"),
    "中央塔回收机（通讯）": ("breeze", "recycler"),
    "情报商": ("edge", "broker"), "维修工": ("edge", "worker"),
    "船工": ("edge", "dockhand"), "地头蛇": ("edge", "thug"),
    "孩子": ("edge", "child"), "园丁": ("edge", "gardener"),
}

BREEZE_INSTRUCTIONS = {
    "417": "十七岁少年，疲惫、克制、话少。声音不高，带一点没睡够的沙哑。"
           "语速偏慢但自然，按意思停顿，不要一字一顿，不要播音腔，不要激昂，不要刻意压低做作。",
    "418": "十七岁少女，冷静、专注、可靠。语速平稳，带一点疲惫。"
           "不要甜，不要卖萌，不要播音腔，不要刻意压低做作。",
    "418（通讯器）": "十七岁少女，通过通讯器说话，冷静、简短、可靠；声音带一点电流感，不要甜，不要喊。",
    "老陈": "六十二岁白发老修船工，低沉厚实略带烟嗓与岁月沧桑，吐字实在干脆、呼吸平稳自然，语速偏慢稳当，倔强可靠又藏着护短暖意，不要夸张喘气，不要播音腔。",
    "陈守义": "六十二岁白发老修船工，低沉厚实略带烟嗓与岁月沧桑，吐字实在干脆、呼吸平稳自然，语速偏慢稳当，倔强可靠又藏着护短暖意，不要夸张喘气，不要播音腔。",
    "老陈（通讯）": "六十二岁白发老修船工，通过通讯器说话，低沉厚实略带烟嗓与轻微电流感，简短实在干脆，不要夸张喘气，不要播音腔。",
    "托马": "三十五岁脸带刀疤的前安保机械师，硬朗干燥的壮年中低男声，略带烟嗓与戒备感，习惯压低音量、简洁直白有力量，不要激昂，不要播音腔。",
    "伊内斯": "五十五岁白发硬朗的底层食堂厨娘，低沉温厚的年长女中低音，带生活烟火气与踏实母性暖意，说话直爽利落、嘴硬心软，不要年轻娇气，不要播音腔。",
    "苗岚": "三十五岁短发戴细框眼镜的知性女医生，清澈稳重偏冷的成年女中音，语调平缓冷静、吐字清晰干脆、呼吸自然平稳，理性克制，不要甜腻，不要夸张叹气，不要播音腔。",
    "7": "十九岁精瘦机敏的街头男黑客，清朗干脆的青年男声，语速稍快利落，带年轻人的冲劲、轻微沙哑与防备心，阳刚自然，不要播音腔。",
    "七": "十九岁精瘦机敏的街头男黑客，清朗干脆的青年男声，语速稍快利落，带年轻人的冲劲、轻微沙哑与防备心，阳刚自然，不要播音腔。",
    "312": "四十二岁清瘦儒雅的工程师父亲，温和疲惫的中低男声，带轻柔气声与清醒的哀伤，语速舒缓克制、温柔决绝，不要激昂，不要播音腔。",
    "顾长明": "四十二岁清瘦儒雅的工程师父亲，温和疲惫的中低男声，带轻柔气声与清醒的哀伤，语速舒缓克制、温柔决绝，不要激昂，不要播音腔。",
    "312（旧终端）": "四十二岁主角父亲留在旧终端里的磁带录音：温和疲惫的中低男声，压低声音、带轻柔气声与清醒哀伤，温柔而决绝，略带旧磁带质感，不要激昂，不要播音腔。",
    "312（旧录音）": "四十二岁主角父亲留在旧终端里的磁带录音：温和疲惫的中低男声，压低声音、带轻柔气声与清醒哀伤，温柔而决绝，略带旧磁带质感，不要激昂，不要播音腔。",
    "凡恩": "四十八岁两鬓斑白的高位执政官，深沉醇厚光滑的贵族男低中音，冷静克制、从容威严，语速缓而稳，越平静越具压迫感，绝不脸谱化恶棍，不要播音腔。",
    "凡恩（通讯器）": "四十八岁两鬓斑白的高位执政官，通过通讯器说话，深沉醇厚光滑的贵族男低中音，冰冷克制从容威严、带轻微电流感，越平静越令人发冷，不要激昂，不要播音腔。",
    "系统": "冷静、克制的系统播报，语速平稳，像深夜回忆往事，不要播音腔，不要激昂。",
    "逆熵核心": "冷静、克制的系统播报，语速平稳，带一点机械感，不要播音腔。",
    "旧终端": "老旧的终端录音，机械、断续，带一点电流感。",
    "废弃终端": "老旧的终端录音，机械、断续，带一点电流感。",
    "空船日志": "老旧的终端录音，机械、断续，带一点电流感。",
    "喇叭": "老旧的广播喇叭，机械、断续，带一点电流感。",
    "门房老李": "六十岁上下的门房，声音沙哑、慢，见惯事，带点疲惫。",
    "老板": "四十多岁的黑市老板，压低声音，精明、不耐烦。",
    "旧锚 A-1": "老旧浮空锚站的工业人工智能播报：沉稳低沉、平直缓慢、略带金属回声与低通失真感，不要激昂，不要播音腔。",
    "旧基地 B-1": "系外旧基地人工智能播报：低沉平直、略带空间回响与冰冷机械感，语速稳定，不要激昂，不要播音腔。",
    "清道夫 C-1": "重型轨道清道夫工业人工智能播报：低沉厚重、平直冷漠、略带金属回响，语速平稳，不要激昂，不要播音腔。",
    "灼缘热站 T-1": "老旧地热发电站工业人工智能播报：低沉厚重、平直克制、略带炉膛空腔回响与微热失真感，语速稳定，不要激昂，不要播音腔。",
    "沉锚 L-1": "高重力矿站钻探锚定机的工业人工智能播报：极低沉、厚重缓慢、平直冰冷，带矿道般的金属闷响回声，不要激昂，不要播音腔。",
    "夜航守卫 N-1": "永夜冰原自动风带守卫机的工业人工智能播报：清冷锐利、平直克制、带微弱空旷寒风回响，不要激昂，不要播音腔。",
    "旧矿站守卫（通讯）": "旧矿站守卫机的矿道封锁通讯广播：冰冷、平直、无情绪起伏、带厚重金属感，短句干脆，不要播音腔。",
    "风带回收机（通讯）": "夜城风带回收机的极夜冰原拦截广播：冰冷、平直、无情绪起伏、带金属风噪感，短句干脆，不要播音腔。",
    "深海主机 D-1": "深海耐压培养舱融合主机的工业人工智能播报：深沉低回、平直克制、略带水下金属耐压舱空腔混响，不要激昂，不要播音腔。",
    "深海潜航机（通讯）": "深海潜航机的耐压警戒通讯广播：冰冷、平直、无情绪起伏、带水下低沉金属感，短句干脆，不要播音腔。",
    "寒岸守炉者": "旧热力站铸铁守炉主机的工业人工智能播报：沉厚、苍老、平直缓慢、略带锅炉空腔回响与微弱蒸汽底噪，不要激昂，不要播音腔。",
    "寒岸守卫（通讯）": "极寒海岸巡防机兵的防冻拦截通讯广播：冰冷、平直、无情绪起伏、带寒风金属感，短句干脆，不要播音腔。",
    "冰原回收机（通讯）": "夜城冰原回收机的低温封锁回收广播：冰冷、平直、无情绪起伏、带低沉金属感，短句干脆，不要播音腔。",
    "长庚台 K-11": "古老环形引力观测台自律主构的工业人工智能播报：沉厚、苍远、平直缓慢、略带石厅穹顶金属混响，不要激昂，不要播音腔。",
    "长庚守卫（通讯）": "长庚高原外垣古老守卫机的重力配重警戒广播：冰冷、平直、无情绪起伏、带厚重青铜金属感，短句干脆，不要播音腔。",
    "观测台回收机（通讯）": "初航年代原始批次折镜回收机的警戒广播：冰冷、平直、无情绪起伏、带老旧磁带金属感，短句干脆，不要播音腔。",
    "初航之锚 P-12": "被相位井改写的初航之锚主构人工智能播报：极低沉、宏大冰冷、平直克制、带深邃倒扣日晷井腔回响，不要激昂，不要播音腔。",
    "初航守卫（通讯）": "初航外围重盾守卫机的重力封锁广播：冰冷、平直、无情绪起伏、带厚重青铜金属感，短句干脆，不要播音腔。",
    "深空回收机（通讯）": "夜城深空回收机的相位抽盾清场广播：冰冷、平直、无情绪起伏、带深空加密电流金属感，短句干脆，不要播音腔。",
    "夜城禁卫（通讯）": "中央塔禁卫机兵的一级戒严封锁广播：冰冷、平直、无情绪起伏、带高压警报金属感，短句干脆，不要播音腔。",
    "中央塔回收机（通讯）": "中央塔精锐回收机的锁定清场广播：冰冷、平直、无情绪起伏、带高塔加密电流金属感，短句干脆，不要播音腔。",
    "井主": "极度冷静、完全平直单调、毫无情绪起伏的古老非人深沉低音，匀速冰冷宣读，像跨越星系的几何共振投影，无呼吸叹息，吐字清晰克制，不要嘶吼，不要老年烟嗓。",
    "天幕·牧者": "极度冷静、完全平直单调、毫无情绪起伏的古老非人深沉低音，匀速冰冷宣读，像跨越星系的几何共振投影，无呼吸叹息，吐字清晰克制，不要嘶吼，不要老年烟嗓。",
    "井主（投影）": "极度冷静、完全平直单调、毫无情绪起伏的古老非人深沉低音，匀速冰冷宣读，像跨越星系的几何共振投影，无呼吸叹息，吐字清晰克制，不要嘶吼，不要老年烟嗓。",
    "守巢者": "古老候鸟文明留下的温和庄严守门构造体，清澈沉静而遥远的中性柔和声线，语速偏缓稳重，带轻微古白石塔厅空灵回响与长者的慈悲试探，绝不凶狠，不要播音腔。",
    "林砚": "二十八岁冷静理性的行星地质与辐射勘测员，清澈干练的青年男中音，偏冷偏干、吐字精准有条理、克制客观，不要激昂，不要播音腔。",
    "E-04": "二十八岁冷静理性的行星地质与辐射勘测员，清澈干练的青年男中音，偏冷偏干、吐字精准有条理、克制客观，不要激昂，不要播音腔。",
    "回收机兵（通讯）": "夜城回收机兵的机械通讯广播：冰冷、平直、无情绪起伏、带低沉金属感，短句干脆，不要播音腔。",
    "轨道回收机（通讯）": "夜城轨道回收机的加密通讯广播：冰冷、平直、无情绪起伏、带低沉金属感，短句干脆，不要播音腔。",
    "过热回收机（通讯）": "夜城过热回收机的热边清场通讯广播：冰冷、平直、无情绪起伏、带低沉金属感，短句干脆，不要播音腔。",
}
DEFAULT_BREEZE_INSTRUCTION = "沉稳、克制的男声旁白，像深夜回忆往事。语速中等偏慢，停顿自然，不要拖长音，不要播音腔，不要激昂。"

# 417 / 418 逐句语气（在基础人设之上叠加；由文本语境逐句写，不靠一条通用提示）。
TONES = {
    # ---- 417 ----
    "d_p1_leak_1_0": "边干活边低声汇报，平静、专注，像自言自语，句号处轻停。",
    "d_p1_leak_2_0": "前半句专注紧固，破折号后转为发现异常的警惕，声音压低，最后半句放慢。",
    "d_p1_leak_3_0": "先松一口气，随后注意到分线箱在震动，末句压低、带疑虑。",
    "d_p1_tool_cache_0": "随口一说，轻描淡写，不兴奋。",
    "d_p2_fann_check_3": "先报名字，再顿一下收住；声音不高但倔，带戒备，不要吼。",
    "d_p3_bridge_meet_2": "意外见到对方，惊讶但压着，短促疑问。",
    "d_p3_bridge_meet_6": "短促否认，声音更低更硬，像把话咬断；不要喊。",
    "d_p3_bridge_meet_9": "迟疑、发虚，像问自己，最后微微放慢。",
    "d_p3_sky_observation_1": "仰头看天，很轻的两个字，带一点惊叹。",
    "d_p3_sky_observation_3": "警觉起来，压低声音发问。",
    "d_p4_supplies_0": "边清点边报数，务实、利落，按顿号停顿。",
    "d_p5_k7_inspect_1": "简短一问，带期待又克制。",
    "d_p5_upgrade_0": "说明性的口吻，平静，略微好奇。",
    "d_p6_fann_showdown_2": "面对凡恩，警惕、克制，声音压着不示弱。",
    "d_p6_fann_showdown_5": "逼问，声音冷下去，重音落在“替谁做事”。",
    "d_p6_fann_showdown_7": "短促、压低，追问，带最后一点硬气。",
    "d_p6_takeoff_1": "疲惫地应一声，很轻，像还在消化刚才的事。",
    "d_b1_child_1": "对孩子说话，放软一点，好奇，低声。",
    "d_b1_child_3": "追问，警惕，压低。",
    "d_b1_radio_1": "迟疑地重复这个词，声音轻，带不确定。",
    "d_c1_meteor_0": "盯着天空低声自语，带不安，句间停顿。",
    "d_c1_meteor_2": "随口追问，轻微疑惑。",
    "d_c1_worker_1": "平常搭话，好奇，不用力。",
    "d_d1_broker_1": "半信半疑，像听到一个荒唐的说法。",
    "d_d1_broker_3": "追问，压低，警惕。",
    "d_d1_terminal_2": "被屏幕上的东西惊到，声音发轻、发疑。",
    "d_e1_dockhand_1": "没听清，追问，稍急。",
    "b01": "开战前快速判断，压低但坚定；“418 就过不来”半句急一点。",
    "b02": "冷静判断，干脆，不拖。",
    "b03": "紧张但压着，提醒；“就在它身后”稍快。",
    "b04": "沉住气的战前动员，节奏稳；“撑住”加重，最后“点火”带信念。",
    "battle_end_safe": "先轻轻叹一口气，再低声说，疲惫、脱力；不要欢快。",
    "417_0": "自嘲、疲惫、声音低，像随口说给工具听。",
    "417_1": "安慰别人，稳、慢，带一点可靠。",
    "417_2": "认真、压低声，带一点决绝；不要喊。",
    "mars_09": "低头看义体，迟疑、压低，像也没弄明白。",
    "mars_14": "闷声嘴硬，短，带点心虚。",
    "mars_16": "先顿一下再回嘴，嘴硬但更没底气。",
    # ---- 418 ----
    "d_p2_after_b01_2": "通讯器里传来的短句，急切但控制，别喊。",
    "d_retry_generic_1": "通讯器里传来的短句，短促、压着急。",
    "d_p3_bridge_meet_0": "短促一声提醒，声音扬起来但没有尖叫。",
    "d_p3_bridge_meet_3": "前半句平静叙述，破折号后转成认真发问，放慢。",
    "d_p3_bridge_meet_4": "先报自己的名字，再认真地说出后半句；语气克制、不煽情。",
    "d_p3_bridge_meet_5": "发现盒子时的意外，压低声音，边说边想。",
    "d_p3_bridge_meet_7": "认真、克制地讲事实，语速平稳；提到“管线爆炸”稍沉。",
    "d_p3_bridge_meet_8": "像念记录，平静，字字清楚。",
    "d_p3_bridge_meet_10": "三个字，平静但笃定，稍作停顿。",
    "d_p3_sky_observation_0": "提醒对方抬头，轻，短。",
    "d_p3_sky_observation_2": "解释，平静，带一点不解。",
    "d_p3_sky_observation_4": "轻声说出判断，带不确定，不要吓人。",
    "d_p3_clue_tutorial_0": "讲解操作，清楚、耐心但不啰嗦；Tab 不读成英文重音，顺口即可。",
    "d_p4_ambush_1": "战斗教学，提醒，干脆，节奏快一点。",
    "d_p5_k7_inspect_0": "边看船边说，平静带一点希望。",
    "d_p5_k7_inspect_2": "简短、肯定，干脆。",
    "d_p5_after_b03_0": "说明路线，清楚、稳妥；长句中间换气，不赶。",
    "d_p6_pre_supply_0": "清点物资，利落，简短。",
    "d_p6_pre_supply_1": "认真交代战术，语速平稳；“撑过八回合”加重。",
    "d_p6_takeoff_0": "意外地轻，带一点不敢相信。",
    "d_p6_takeoff_2": "转述父亲的话，放轻、放慢，带一点温度但不要甜。",
    "d_c1_meteor_1": "观察后判断，平静。",
    "d_c1_meteor_3": "提醒，压低；“别抬头太久”稍快。",
    "418_0": "关心但嘴硬，平静，不要甜。",
    "418_1": "干脆、低声、可靠。",
    "418_2": "柔和一点，稳，不甜。",
    "mars_05": "冷静陈述事实，干脆，语速平稳。",
    "mars_21": "冷静指导，短句利落；先解释，再三下短命令。",
    # ---- 第一章 S1 乌托邦平原 ----
    "d_m1_start_1": "刚踩上沙地，脚下一轻，压低声音，意外但克制。",
    "d_m1_start_2": "冷静解释低重力，语速平稳；“沙下面有冰，也有空的”稍放慢。",
    "d_m1_gear_1": "看着陷进沙里的起落架，疲惫、皱眉，陈述。",
    "d_m1_gear_ok_0": "松了口气，但仍带点警惕；“但能看见”稍轻。",
    "d_m1_gear_ok_2": "被老陈呛了一句，有点不服又心虚，压低嘟囔。",
    "d_m1_intake_1": "蹲在进气口前，烦躁但克制。",
    "d_m1_intake_ok_0": "被沙喷了一脸，先愣一下再无奈地自嘲。",
    "d_m1_ice_1": "发现冰层，轻微意外，短句。",
    "d_m1_ice_ok_0": "看着冰化开，专注、带一点希望。",
    "d_m1_ice_ok_1": "提醒，平静、干脆。",
    "d_m1_ice_ok_2": "被戳穿，嘴硬，压低嘟囔。",
    "d_m1_antenna_1": "听到 7 的话，疑惑，低声追问。",
    "d_m1_sweeper_1": "突然警觉，急促提醒，但别喊破音。",
    "d_m1_after_battle_1": "严肃、平静地转述 7 的信号，“在等我们”放慢。",
    "d_m1_after_battle_2": "安静下来，像给自己定了个目标，轻声、坚定。",
    "d_m1_s1_end_1": "轻声重复自己的话，疲惫但坚定。",
    "tut_p1_move_0": "讲解操作，平静、清楚、稍慢；不要在字母上加重音，顺口带过。",
    "tut_p1_move_1": "引导式提问，轻一点；E 不读成重音。",
    "tut_p1_clue_0": "讲解操作，清楚、耐心但不啰嗦；Tab 顺口带过。",
    "tut_p1_clue_1": "讲解界面，平稳、清楚。",
    "tut_p1_clue_2": "交代下一步，清楚、稳妥，句间稍停。",
    "tut_clue_synth_0": "一步步引导，语速稳、咬字清楚，不要赶。",
    "tut_clue_synth_1": "短句，清楚。",
    "tut_clue_synth_2": "短句，清楚。",
    "tut_clue_synth_3": "轻快一点，但仍然克制。",
    "tut_battle_0": "战斗教学，冷静、清楚；先压住节奏，后半句稍快。",
    "tut_battle_1": "讲解，平稳、明确；最后半句放慢一点。",
    "tut_battle_2": "讲解操作，清楚、不催。",
    "tut_battle_3": "讲解操作，节奏平稳；分号后稍停。",
    "tut_battle_4": "提醒，清楚；最后一句稍微压低。",
    # ---- 第二章金星《熔压》 ----
    "d_v1_start_1": "站在浮空甲板边往下看云海，声音压低、冷静又有一点沉重。",
    "d_v1_start_2": "耳机里捕捉到周期性信号，带点惊喜但迅速压稳。",
    "d_v1_start_4": "平静交代目标，节奏稳妥。",
    "d_v1_comms_3": "冷静判断局势，前半句平稳，后半句轻沉。",
    "d_v1_valves_pre_2": "看见两台阀机升起，简短干脆地准备动手，不要吼。",
    "d_v2_control_2": "旧录音开始，疲惫、低沉、缓慢，像在暗处留话。",
    "d_v2_control_3": "核心揭示句：放慢语速，声音更沉，「换十二个名字」逐字清楚，克制而冷。",
    "d_v2_control_6": "听完录音后的冷静回应，轻沉、有决心。",
    "d_v2_regulator_2": "作为医生发现反常数据，微微一顿，克制地压低声音。",
    "d_v2_regulator_4": "讲解新元素效果，清楚平稳。",
    "d_v2_regulator_5": "低声数出第五个，疲惫但稳。",
    "d_v2_boss_pre_1": "旧锚工业 AI 启动警告，平直、低沉、无情绪。",
    "d_v2_boss_pre_4": "战前快速提醒机制，冷静利落。",
    "d_v2_boss_pre_5": "迎战前平静的一句，坚定不喊。",
    "d_v2_after_boss_1": "旧锚 AI 解除锁定，语速更慢、像完成使命般松开。",
    "d_v2_after_boss_4": "低声感叹，轻、克制、有余韵。",
    "d_v4_stay_2": "轻声劝阻，克制、不催促但清醒。",
    "d_v4_leave_2": "沉默后说出的觉悟，低沉、实在、不激昂。",
    "d_v4_leave_4": "承担起决定权的一句话，平静而坚定。",
    "d_v2_name_book_2": "翻开名字簿时很轻、很克制，带着对父母的怀念。",
    "d_v2_name_book_6": "两个十八岁年轻人在云海上的安静玩笑，轻、淡、有一点温度。",
    "tut_pressure_5_0": "简洁教学引导，清楚平稳；数字 5 顺口带过，不拖音。",
    "venus_02": "指着云海里的锚站，冷静、专注。",
    "venus_05": "看见旧锚核心亮起，声音压低、警觉。",
    "venus_07": "简短收束，干脆而坚定。",
    # ---- 第三章比邻星 b《永昼》 ----
    "d_p3_linyan_rescue_1": "临床抢救式的冷峻与紧迫，报完生命体征后略微压低声音，清晰有力。",
    "d_p3_linyan_rescue_2": "敲击铅门后缓慢开口，声音沙哑厚重，抛给听者最尖锐的现实质问。",
    "d_p3_linyan_rescue_3": "刚复温靠在支架上，声音微哑但吐字极稳、极冷静，最后一句「是零」干脆落定。",
    "d_p3_linyan_rescue_5": "摩挲着工牌沉默半拍，带着被时代甩下七年的复杂与克制，最后诚恳道谢。",
    "d_p3_312_seg2_1": "312 留下的加密磁带录音：低沉缓慢、「更安静的牧场」咬字清冷而沉重。",
    "d_p3_boss_pre_0": "旧基地 B-1 核心封存协议启动，低沉平直、带冰冷空间感。",
    "d_p3_after_boss_0": "核心停机、指令解封，语速更慢、像把最后的档案交托给后来者。",
    "d_p3_s4_leave_0": "带着第八名船员启程，低沉、干脆、有分量。",
    # ---- 第四章 Tau Ceti e《碎环》 ----
    "d_c4_start_0": "刚硬靠上轨道站，声音紧绷但迅速压稳，汇报船壳划伤。",
    "d_c4_start_1": "冷静客观的动力学判断，吐字清晰、克制。",
    "d_c4_deflector_log_1": "报偏转器序列二一三时清晰稳重，像在航图台核对数据。",
    "d_c4_reclaimer_pre_0": "冷漠平直的夜城回收条例播报，毫无感情。",
    "d_c4_reclaimer_pre_1": "立刻识破来者身份，压低声线、警觉而干脆。",
    "d_c4_toma_reclaimer_0": "沉静可靠，带着前安保的担当，把外舱守备揽下来。",
    "d_c4_linyan_survey_0": "用客观撞击数据下冷峻结论，尾句落得克制而实在。",
    "d_c4_312_seg3_0": "312 留下的磁带录音：低沉缓慢，「名单不是地图，是交货单」逐字沉重清冷。",
    "d_c4_312_seg3_1": "拆开频谱后的清醒与冷意，语速平稳而笃定。",
    "d_c4_312_seg3_2": "压着冷怒，声音低而硬，干脆利落。",
    "d_c4_boss_pre_0": "重型清道夫工业 AI 协议启动，低沉厚重、冰冷平直。",
    "d_c4_after_boss_0": "核心停机、交出航道清理日志，缓慢平直。",
    "d_c4_s4_decide_0": "平静报出百分之八的宜居度评估，清醒克制。",
    "d_c4_s4_leave_0": "沉稳决绝，带着把每一站账都记下来的分量。",
    # ---- 第五章蒂加登星 b《灼缘》 ----
    "d_t5_start_0": "盯着永久昼面边缘的冷却塔红灯，冷静、轻沉，句尾略慢。",
    "d_t5_start_1": "刚获准恢复外勤，声线平稳笃定，客观交代地热裂隙风险。",
    "d_t5_fissure_0": "地质勘测员的客观条理口吻，讲干热岩和裂隙热伤时吐字清楚。",
    "d_t5_chen_0": "摸着烤蓝铁管低声断言，沙哑厚重，「热站也烧不出家」落得实在。",
    "d_t5_ines_0": "递凉茶盐片时的烟火气与实在劲，带一点不耐烦的暖意。",
    "d_t5_toma_0": "替队友压好面罩后的沉静可靠，说到回收机时压低警戒。",
    "d_t5_recycler_pre_0": "冰冷平直的清场规程广播，毫无感情波动。",
    "d_t5_manual_0": "核对手册数据报出四二一序列，冷静有条理。",
    "d_t5_miao_0": "临床医生的克制与不动声色，把异常悄悄记下、压住不说。",
    "d_t5_seven_0": "翻出三百年底层日志后的冷峻，语速稍快但字字清楚。",
    "d_t5_linyan_0": "客观剖析百分之十四宜居度的干涸陷阱，冷静克制。",
    "d_t5_312_seg4_0": "312 留下的磁带录音：低沉缓慢，「同一张单子上的下一行」清冷沉重。",
    "d_t5_312_seg4_2": "声音低而硬，把决心落在「把开单的人也查到底」。",
    "d_t5_418_0": "很轻、很克制，带着安静的共鸣：「我们在别人已经放弃的地方，捡他们的灯。」",
    "d_t5_boss_pre_0": "旧热力站工业 AI 启动防卫协议，低沉厚重、平直冰冷。",
    "d_t5_after_boss_0": "主炉停机、日志封存，语速更慢，像把最后的提醒留给来人。",
    "d_t5_s4_decide_0": "平静报出百分之十四宜居度评估，引出下一站特拉比斯特一e。",
    "d_t5_s4_leave_0": "低沉干脆，带着把灯收进航图继续前行的稳劲。",
    # ---- 第七章 LHS 1140 b《高重》 ----
    "d_l7_start_1": "被重力压得喘不过气的抱怨，沙哑厚重，带一点自嘲。",
    "d_l7_landing_1": "地质勘测员冷静讲解稠密大气与慢尘，破折号后两短句放慢、对仗清楚。",
    "d_l7_manual_0": "照着手册念约束，语速稍快但字字清楚。",
    "d_l7_proto_log_1": "医生看见六条烧毁波形时的克制震动，后半句压低、带不容拒绝的关切。",
    "d_l7_312_seg6_0": "冷静、平直的系统校验播报，一字一句清楚。",
    "d_l7_312_seg6_1": "312 留在右臂核心里的私密录音：疲惫、温柔又决绝，「我把核心放进我儿子身上」放慢、压低、带清醒的哀伤。",
    "d_l7_after_comic_0": "沉默良久后很轻的一句，声音发哑，不是控诉，是失落。",
    "d_l7_after_comic_1": "老父亲沉默良久，憋出一句，低哑、复杂，不是骂。",
    "d_l7_after_comic_2": "嘴硬心软，声音发紧像在忍眼泪，最后「先吃」放软。",
    "d_l7_miao_truth_0": "临床医生第一次当众点破真相，冷静、清晰、一字一顿但不冷漠。",
    "d_l7_miao_truth_1": "坦白隐瞒的读数，声音放低，带愧疚与决心。",
    "d_l7_418_0": "很轻、很稳，像把一件重要的东西还给对方。",
    "d_l7_s4_leave_0": "平静而坚定，第一次替自己做决定的分量。",
    "lhs1140_02": "312 的私密录音：疲惫低沉，像在数伤口。",
    "lhs1140_07": "312 的私密录音：很轻很慢的四个字，温柔而决绝。",
    "lhs1140_08": "418 安静而笃定的画外音，克制、有温度，「第七次」稍重。",
    # ---- 第八章 TOI-700 d《长夜》 ----
    "d_n8_start_0": "站在永夜冰原看着极光与风塔，轻沉而冷静，「这里没有白天，还好有风」自然带过。",
    "d_n8_ice_cliff_0": "实在、直接的否决口吻，说到「一寸晒得着太阳的土都没有」落得干脆。",
    "d_n8_ice_cliff_1": "嘴硬又清醒，尾句「发得出电的冰窖」重而实在。",
    "d_n8_slot13_log_0": "突然发现星表底层异常时的急促与警觉，压低声音，语速稍快但字字清楚。",
    "d_n8_312_seg7_0": "312 留在第八站的旧录音：低沉缓慢、「不是因为它不好。是因为它太好。」放慢、清冷而沉重。",
    "d_n8_312_seg7_1": "轻声追问，带着冷静的震动。",
    "d_n8_312_seg7_2": "低沉、清醒、一针见血，不喊，落字极稳。",
    "d_n8_linyan_1": "冷静的统计学结论，尾句「删掉以后剩下的残表」沉稳有力。",
    "d_n8_418_0": "翻开名字簿空白页的轻声承诺，克制而坚定。",
    "d_n8_after_boss_0": "读出「星座不是我们的」时略微一顿，冷静有余韵。",
    "d_n8_s4_leave_0": "确立目标后的平静决断，低沉干脆，带前行力量。",
    "toi700_02": "418 在永夜冰海的冷静画外音，「这里没有白天。还好有风」从容自然。",
    "toi700_04": "7 发现被抹零的第十三号槽位时的警觉压低口吻，利落干脆。",
    "toi700_06": "418 收束长夜的平静画外音，克制而辽阔。",
    # ---- 第九章 K2-18b《深蓝》 ----
    "d_k9_start_0": "站在全海洋漂浮环上看着无边深蓝海面，冷静轻沉，「我们只能漂着」平缓落定。",
    "d_k9_start_1": "行星勘测员的理性克制口吻，说到「零大陆、零浅滩，破舱就是死局」冷静干脆。",
    "d_k9_landing_0": "简短冷静的实战判断，带一点习惯了的疲惫。",
    "d_k9_atmo_0": "严谨客观的光谱勘测口吻，把原始厌氧代谢与低等菌群假设交代清楚。",
    "d_k9_ines_0": "实在直爽的否决感叹，烟火气重，「一捧能扎根的土都没有」落得干脆。",
    "d_k9_chen_0": "摸着旧防松补丁焊缝时的微沉暖意，沙哑厚实，「是自己人留的手艺」放慢。",
    "d_k9_puzzle_done_0": "女医生确认基因接口零波动后的难得振奋，清亮克制不喊。",
    "d_k9_puzzle_done_1": "看着七个槽位全部亮起的沉稳低声，克制而有分量。",
    "d_k9_seven_0": "揭开旧探索队分裂内线时的急促与冷意，语速稍快但字字清楚。",
    "d_k9_312_seg8_0": "312 留在第九站的旧录音：低沉缓慢、清醒而冷，「可名单是他写的」逐字落定。",
    "d_k9_after_comic_0": "看完分裂影像后的静默与哀叹，很轻很稳。",
    "d_k9_after_comic_1": "压低声音的冷静决绝，把「这笔账总得算清」落得沉稳。",
    "d_k9_s4_decide_0": "平静清晰地报出百分之十二宜居度与全海洋死局，温和引出抉择。",
    "d_k9_s4_leave_0": "集齐七元素与生物反应堆后的干脆决断，低沉坚定。",
    "k218b_05": "312 在旧投影里的低声独白：疲惫、温柔又执拗，「他们只是想救所有人」放慢带哀伤。",
    "k218b_07": "418 轻而静的一句话，像在替历史落笔。",
    "k218b_08": "417 简短冷峻的反问，声音低而稳，留出余白。",
    # ---- 第十章 Kepler-186f《寒岸》 ----
    "d_k10_start_0": "望着冷蓝冰崖尽头那盏橙色孤灯，轻沉而带一丝暖意，「有人把火留下来了」放慢。",
    "d_k10_start_1": "行星勘测员冷静清晰的物理分析，吐字精准克制。",
    "d_k10_cliff_0": "实在直爽的否决感叹，烟火气重，「红光暗得连豆芽都发不绿」落得干脆。",
    "d_k10_chen_pipe_0": "摸着旧石棉麻绳时的低沉怀旧，沙哑厚实。",
    "d_k10_puzzle_done_0": "听见热水声后的难得舒展，实在暖心不夸张。",
    "d_k10_puzzle_done_1": "全章情感高光：看着炉壁刻字沉默半拍，低哑厚重，「火种留下来了，人没留下来」极轻极沉。",
    "d_k10_hash_log_0": "挖出第十三颗文件头哈希时的急促警觉，语速稍快但字字清楚。",
    "d_k10_312_seg9_0": "312 留在第十站的旧录音：低沉缓慢、「它是被删掉的。文件还在」清冷沉重、字字落定。",
    "d_k10_312_seg9_1": "压低声线的冷静决断，笃定不喊。",
    "d_k10_boss_pre_0": "古老铸铁守炉主机的工业播报：沉厚平直，带锅炉空腔回响。",
    "d_k10_after_boss_0": "守炉主机交接权限时语速更慢、带百年守望后的松弛与肃穆。",
    "d_k10_s4_decide_0": "平静报出百分之二十二宜居度与现实局限，清晰引出下一站。",
    "d_k10_s4_leave_0": "合上名字簿时的轻稳与温柔，克制有温度。",
    "d_k10_s4_leave_1": "稳重干脆的启程命令，低沉有力。",
    "kepler186_02": "418 望着寒岸孤火时的轻声画外音，克制而带微弱希望。",
    "kepler186_06": "418 收束寒岸的平静画外音，从容笃定。",
    # ---- 第十一章 Kepler-442b《长庚》 ----
    "d_k11_start_0": "望着紫暮地平线低悬的年老恒星，轻慢而安静，「这颗星老得很慢」略作停顿。",
    "d_k11_start_1": "行星勘测员冷静清晰的物理分析，吐字精准克制。",
    "d_k11_chen_anchor_0": "抚过被固体潮扯裂的百年钢锚，低沉沧桑、带老工匠的敬意与清醒。",
    "d_k11_ines_1": "实在而通透的现实感叹，后半句轻落，「而在前面」带一丝凝重。",
    "d_k11_toma_0": "辨认出初航原始批号时的警觉压低声线，干脆沉稳。",
    "d_k11_crew_photo_0": "核对初航队最后一份全员体检记录时的沉静克制，「还一个不少」放轻留白。",
    "d_k11_seven_0": "发现第十二颗旁被抹除尾标时的敏锐专注，语速稍快但字字清晰。",
    "d_k11_312_seg10_0": "全作核心高光：312 留在第十一站的旧录音，低沉缓慢、哀伤清醒，「不是他们找到了家，是家和你们之间，多了一口井」极轻极沉、字字落定。",
    "d_k11_312_seg10_1": "全作核心追问：极短极轻的一个字「井？」，带着骤然屏息的震动与困惑。",
    "d_k11_312_seg10_2": "冷静沉稳、不带犹豫的四个字「去了就知道」，低而笃定。",
    "d_k11_boss_pre_0": "古老环形引力观测台主构的工业播报：沉厚平直、带石厅穹顶空腔回响。",
    "d_k11_after_boss_0": "古老主构交接长门模组与航标时的庄严缓慢。",
    "d_k11_s4_decide_0": "平静报出百分之二十六最高宜居度与现实局限，引出第十二颗星的抉择。",
    "d_k11_s4_leave_0": "直视第十二颗星时的决断命令，低沉稳健、义无反顾。",
    "kepler442_02": "418 凝视长庚暮光的轻声画外音，克制悠远。",
    "kepler442_06": "418 望见古铜色第十二颗星亮起时的静默肃穆画外音。",
    # ---- 第十二章 Kepler-452b《古表》 ----
    "d_k12_start_0": "踏上第十二颗古表平原，声音轻沉克制，望向远方倒扣日晷般的相位井略作停顿。",
    "d_k12_chairs_0": "看着围成一圈的十二把空铁椅，声音轻得像怕惊动什么，「好得不像真的」放慢落轻。",
    "d_k12_lander_0": "医学与物证勘验般的冷静克制，读出刮花合照事实时微带压抑的寒意。",
    "d_k12_survey_0": "行星勘测员客观精准的物理分析，吐字清晰克制。",
    "d_k12_chen_chairs_0": "抚摸防松焊缝时的沉重沧桑，藏着老工匠对同行者的沉默敬意。",
    "d_k12_toma_0": "发现深空回收机时的警惕低沉，简洁硬朗。",
    "d_k12_ines_1": "直白又通透的现实感叹，「让人心里发毛的暖和，算不上家」稳重落定。",
    "d_k12_after_comic_0": "真相揭开后的沉静与寒意，字字清晰、压抑克制。",
    "d_k12_after_comic_2": "全章核心点破：低声却极其清晰，「第 13 颗不在名单里不是因为它不好；是因为井吃不到它」在分号处停顿、后半句沉静落定。",
    "d_k12_after_comic_3": "敏锐而带锋芒的恍然大悟，迅速把线索指向地球接收层。",
    "d_k12_312_seg11_0": "全作核心高光：312 第十一段旧录音，温和疲惫却无比决绝，「别替我报仇。先活着，然后把门打开」轻而笃定。",
    "d_k12_312_seg11_1": "轻声而肃穆，带着对三一二的敬意与心疼。",
    "d_k12_312_seg11_2": "低沉、平静、毫不犹豫的决断。",
    "d_k12_boss_pre_0": "被相位井改写的初航之锚主构播报：极低沉冰冷、带深井空腔金属混响。",
    "d_k12_s4_decide_0": "冷静拆穿百分之三十三最高宜居度背后的井主陷阱。",
    "d_k12_s4_leave_0": "装配相位沉井后的全员回航号令，沉稳笃定、掷地有声。",
    "k452_04": "凡恩在井口独自交易时的平静光滑声线，毫不激动却令人脊背发凉。",
    "k452_08": "凡恩建立夜城秩序时的冷峻从容，越平缓越显压迫感。",
    "k452_12": "418 在井边收束全章真相的轻沉画外音，「是因为井吃不到它」缓慢而坚定。",
}

# 语音文本与字幕文本不同的特例（字幕保留名字占位；配音读顺口的版本）。
TTS_OVERRIDES = {
    "d_p3_bridge_meet_4": "那以后别叫编号了。",
    "d_p2_fann_check_3": "这是我的名字，编号 四一七。",
}

SRC_RATE = 24000
FFMPEG = os.environ.get("FFMPEG", "ffmpeg")


def clean_text(s: str) -> str:
    """把文本转成适合 TTS 的口语。"""
    s = s.replace("{hero}", "你").replace("{guide}", "你")
    out, depth = [], 0
    for ch in s:
        if ch in "（(":
            depth += 1
            continue
        if ch in "）)":
            depth = max(0, depth - 1)
            continue
        if depth == 0:
            out.append(ch)
    s = "".join(out)
    s = s.replace("【逆熵核心】", "").replace("【系统】", "")
    s = s.replace("「", "").replace("」", "").replace("『", "").replace("』", "")
    s = s.replace("“", "").replace("”", "").replace("‘", "").replace("’", "")
    s = s.replace("——", "，").replace("……", "，").replace("…", "，").replace("—", "，")
    s = s.replace("384 年", "三百八十四年").replace("384年", "三百八十四年")
    s = s.replace("397 年", "三百九十七年").replace("397年", "三百九十七年")
    s = s.replace("398 年", "三百九十八年").replace("398年", "三百九十八年")
    s = s.replace("399 年", "三百九十九年").replace("399年", "三百九十九年")
    s = s.replace("400 年", "四百年").replace("400年", "四百年")
    s = s.replace("401 年", "四百零一年").replace("401年", "四百零一年")
    s = s.replace("402 年", "四百零二年").replace("402年", "四百零二年")
    s = s.replace("47 号", "四十七号").replace("47号", "四十七号")
    s = s.replace("92 bar", "九十二个大气压").replace("92bar", "九十二个大气压")
    s = s.replace("1.27 g", "一点二七倍重力").replace("1.27g", "一点二七倍重力").replace("1.28 g", "一点二八倍重力").replace("1.28g", "一点二八倍重力")
    s = s.replace("26%", "百分之二十六").replace("22%", "百分之二十二").replace("18%", "百分之十八").replace("12%", "百分之十二").replace("11%", "百分之十一").replace("14%", "百分之十四").replace("20%", "百分之二十").replace("50%", "百分之五十").replace("6%", "百分之六").replace("8%", "百分之八").replace("0%", "百分之零")
    s = s.replace("TRAPPIST-1e", "特拉比斯特一e")
    s = s.replace("Kepler-186f", "开普勒一八六f").replace("Kepler-442b", "开普勒四四二b").replace("Kepler-452b", "开普勒四五二b").replace("M1V", "M一V").replace("K1V", "K一V")
    s = s.replace("K-11", "K十一").replace("L-1", "L一").replace("A-1", "A一").replace("B-1", "B一").replace("C-1", "C一").replace("T-1", "T一").replace("E-1", "E一").replace("N-1", "N一").replace("D-1", "D一").replace("E-04", "E零四")
    s = s.replace("LHS 1140 b", "LHS 一一四零 b").replace("TOI-700 d", "TOI 七零零 d").replace("K2-18b", "K二 一八b")
    s = s.replace("按 7 键", "按七键").replace("7 号槽", "七号槽").replace("升到 7", "升到七").replace("提升至 7", "提升至七")
    s = s.replace("2-1-3", "二一三").replace("4-2-1", "四二一").replace("4.9 天", "四点九天").replace("4.9天", "四点九天")
    s = s.replace("Tau Ceti e", "天仓五e").replace("比邻星 b", "比邻星b").replace("蒂加登星 b", "蒂加登星b")
    s = s.replace("第 5 格", "第五格").replace("按 5", "按五")
    s = s.replace("12℃", "十二摄氏度").replace("12 ℃", "十二摄氏度").replace("℃", "摄氏度")
    s = s.replace("L1", "L一")
    s = s.replace("×1.5", "一点五倍").replace("×0.5", "零点五倍").replace("×2", "两倍")
    s = s.replace("+30%", "加百分之三十").replace("+2", "加二").replace("+4", "加四")
    s = s.replace("1~4", "一到四")
    s = s.replace("1 熵", "一熵").replace("6 费", "六费")
    s = s.replace("K-7", "K七").replace("K 系", "K系")
    s = s.replace("「7」", "七")
    s = s.replace("417", "四一七").replace("418", "四一八").replace("312", "三一二")
    s = s.replace("\r\n", "，").replace("\n", "，").replace("\r", "，")
    s = re.sub(r"(?<=[\u4e00-\u9fff])\s+(?=[\u4e00-\u9fff])", "", s)
    s = re.sub(r"\s+", " ", s)
    for _ in range(4):
        s = s.replace("。，", "。").replace("，。", "。").replace("，，", "，").replace("；，", "；")
    s = s.replace("，！", "！").replace("，？", "？")
    return s.strip().strip("，")


def route_for(who: str) -> tuple[str, str]:
    return SPEAKER_ROUTE.get(who, ("breeze", "narr"))


def tone_for(job_id: str) -> str:
    return TONES.get(job_id, "")


def breeze_instruction_for(who: str, job_id: str) -> str:
    base = BREEZE_INSTRUCTIONS.get(who, DEFAULT_BREEZE_INSTRUCTION)
    tone = tone_for(job_id)
    if tone:
        return base + " 【这一句的语气】" + tone
    return base


def split_chunks(text: str, max_len: int = 38) -> list[str]:
    """长句按句号/问号/感叹号/分号拆；单句还长就按逗号拆。"""
    parts = re.split(r"(?<=[。！？；])", text)
    chunks, cur = [], ""
    for p in parts:
        if len(cur) + len(p) <= max_len:
            cur += p
        else:
            if cur:
                chunks.append(cur)
            if len(p) > max_len:
                subs = re.split(r"(?<=[，、])", p)
                cur2 = ""
                for sp in subs:
                    if len(cur2) + len(sp) <= max_len:
                        cur2 += sp
                    else:
                        if cur2:
                            chunks.append(cur2)
                        cur2 = sp
                cur = cur2
            else:
                cur = p
    if cur:
        chunks.append(cur)
    return [c for c in chunks if c.strip()]


def breeze_chunk(text: str, voice_id: str, instruction: str, speed: float, out_mp3: Path, retries: int = 5) -> bool:
    body = {
        "text": text,
        "language_code": "zh",
        "instructions": instruction,
        "voice_settings": {"speed": speed, "volume": 1.0},
    }
    raw = json.dumps(body, ensure_ascii=False).encode("utf-8")
    req = urllib.request.Request(
        API % voice_id, data=raw,
        headers={"xi-api-key": KEY, "content-type": "application/json"}, method="POST",
    )
    for attempt in range(retries):
        try:
            with urllib.request.urlopen(req, timeout=60) as resp:
                data = resp.read()
            if len(data) >= 500:
                out_mp3.write_bytes(data)
                return True
            print("  Breeze TTS too small:", len(data), text[:24])
        except urllib.error.HTTPError as exc:
            print("  Breeze HTTP", exc.code, text[:24])
            if exc.code == 429:
                time.sleep(5 + attempt * 5)
                continue
        except Exception as exc:  # noqa: BLE001
            print("  Breeze error:", type(exc).__name__, str(exc)[:70], text[:24])
        time.sleep(3 + attempt * 4)
    return False


def edge_chunk(text: str, spec: dict, out_mp3: Path, retries: int = 3) -> bool:
    if edge_tts is None:
        print("  edge_tts not installed")
        return False
    for attempt in range(retries):
        try:
            comm = edge_tts.Communicate(text, spec["voice"], rate=spec["rate"], pitch=spec["pitch"])
            asyncio.run(comm.save(str(out_mp3)))
            if out_mp3.exists() and out_mp3.stat().st_size >= 500:
                return True
            print("  Edge TTS too small:", text[:24])
        except Exception as exc:  # noqa: BLE001
            print("  Edge error:", type(exc).__name__, str(exc)[:70], text[:24])
        time.sleep(3 + attempt * 3)
    return False


def ffmpeg_run(args: list[str]) -> bool:
    r = subprocess.run([FFMPEG, *args], capture_output=True, text=True, encoding="utf-8", errors="replace")
    if r.returncode != 0:
        print("  ffmpeg failed:", " ".join(r.args[-6:]), r.stderr.strip()[:200])
        return False
    return True


def postprocess(src_mp3: Path, dst_mp3: Path, pitch_factor: float, trim: bool = False, extra_af: str = "") -> bool:
    """降调（保留语速）+ 高通/齿音衰减/轻压缩/响度归一，输出 24k mono mp3。"""
    f = pitch_factor
    af = (
        "aresample=%d," % SRC_RATE
        + "asetrate=%d*%.4f,aresample=%d,atempo=%.6f," % (SRC_RATE, f, SRC_RATE, 1.0 / f)
    )
    if trim:
        af += (
            "silenceremove=start_periods=1:start_silence=0.04:start_threshold=-40dB,"
            "areverse,silenceremove=start_periods=1:start_silence=0.04:start_threshold=-40dB,areverse,"
        )
    if extra_af:
        af += extra_af
    af += (
        "highpass=f=70,equalizer=f=4800:t=q:w=0.8:g=-2,"
        "acompressor=threshold=-18dB:ratio=2.5:attack=10:release=220,"
        "loudnorm=I=-16:TP=-1.5:LRA=11"
    )
    return ffmpeg_run([
        "-y", "-i", str(src_mp3), "-af", af, "-ar", "24000", "-ac", "1",
        "-codec:a", "libmp3lame", "-b:a", "128k", str(dst_mp3), "-loglevel", "error",
    ])


def synth_full(text: str, synth_chunk, pitch_factor: float, dst: Path, trim: bool = False, extra_af: str = "") -> bool:
    """长句按标点拆段合成后拼成一个 mp3；单句直接合成。"""
    chunks = split_chunks(text)
    with tempfile.TemporaryDirectory() as td:
        td_path = Path(td)
        parts_wav: list[Path] = []
        for k, ch in enumerate(chunks):
            part_mp3 = td_path / ("part%d.mp3" % k)
            part_wav = td_path / ("part%d.wav" % k)
            if not synth_chunk(ch, part_mp3):
                return False
            if not ffmpeg_run(["-y", "-i", str(part_mp3), "-ar", str(SRC_RATE), "-ac", "1",
                               "-c:a", "pcm_s16le", str(part_wav), "-loglevel", "error"]):
                return False
            parts_wav.append(part_wav)
        joined = td_path / "joined.wav"
        with wave.open(str(joined), "wb") as out:
            for i, p in enumerate(parts_wav):
                with wave.open(str(p), "rb") as w:
                    if i == 0:
                        out.setparams(w.getparams())
                    out.writeframes(w.readframes(w.getnframes()))
        joined_mp3 = td_path / "joined.mp3"
        if not ffmpeg_run(["-y", "-i", str(joined), "-codec:a", "libmp3lame", "-b:a", "128k",
                           str(joined_mp3), "-loglevel", "error"]):
            return False
        return postprocess(joined_mp3, dst, pitch_factor, trim, extra_af)


def mp3_duration(path: Path) -> float:
    try:
        r = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration",
                            "-of", "default=noprint_wrappers=1:nokey=1", str(path)],
                           capture_output=True, text=True, timeout=20)
        if r.returncode == 0 and r.stdout.strip():
            return float(r.stdout.strip().splitlines()[0])
    except Exception:  # noqa: BLE001
        pass
    try:
        r2 = subprocess.run([FFMPEG, "-i", str(path)], capture_output=True, text=True, timeout=20)
        m = re.search(r"Duration:\s*(\d+):(\d+):(\d+\.\d+)", r2.stderr)
        if m:
            return int(m.group(1)) * 3600 + int(m.group(2)) * 60 + float(m.group(3))
    except Exception:  # noqa: BLE001
        pass
    return 0.0


def project_root() -> Path:
    return Path(__file__).resolve().parents[2]


def load_manifest(root: Path) -> dict:
    return json.loads((root / "data/prologue/voice_manifest.json").read_text(encoding="utf-8"))


def res_to_path(root: Path, res: str) -> Path:
    return root / res.replace("res://", "")


def jobs_from_manifest(manifest: dict) -> list[dict]:
    jobs: list[dict] = []
    for section, kind, default_speaker in (
        ("dialogues", "dialogue", ""), ("comics", "comic", "旁白"),
        ("battle", "battle", "417"), ("banks", "bank", ""),
    ):
        for e in manifest.get(section, []):
            jobs.append({
                "section": section, "id": e["id"],
                "speaker": e.get("speaker", default_speaker),
                "text": e.get("text", ""), "path": e.get("path", ""), "kind": kind,
                "provider": e.get("provider", ""),
            })
    return jobs


def desired_meta(who: str, job_id: str, text: str) -> dict:
    engine, key = route_for(who)
    if engine == "breeze":
        instr = breeze_instruction_for(who, job_id)
        return {
            "engine": "breeze", "provider": "breeze", "voice": VOICE_NAMES[key],
            "breeze_voice_id": VOICES[key], "breeze_instructions": instr,
            "tone": tone_for(job_id), "pitch_factor": BREEZE_PITCH.get(key, 0.97),
        }
    spec = EDGE_VOICES[key]
    return {
        "engine": "edge", "provider": "edge",
        "voice": spec["display"], "edge_voice": spec["voice"],
        "edge_rate": spec["rate"], "edge_pitch": spec["pitch"],
        "pitch_factor": spec["post"], "tone": tone_for(job_id),
        "edge_instructions": spec["desc"],
    }


def entry_matches_job(e: dict, meta: dict, text: str) -> bool:
    if str(e.get("provider", "")) != meta["provider"]:
        return False
    if str(e.get("text", "")) != text:
        return False
    for k in ("voice", "pitch_factor", "breeze_voice_id", "breeze_instructions",
              "edge_voice", "edge_rate", "edge_pitch", "tone", "edge_instructions"):
        if k in meta and e.get(k) != meta[k]:
            return False
    return True


def main() -> int:
    ap = argparse.ArgumentParser(description="序章语音生成器（BreezeBlue 主角 + 预设 NPC 混编）")
    ap.add_argument("--force", action="store_true", help="全部重生成")
    ap.add_argument("--only", nargs="*", default=None, help="只处理 dialogues / comics / battle / banks")
    ap.add_argument("--ids", default="", help="只处理指定 id（逗号分隔）")
    ap.add_argument("--workers", type=int, default=3, help="并发合成数（默认 3）")
    ap.add_argument("--edge-fallback", action="store_true", help="BreezeBlue 不可用时用差异化 edge-tts 临时合成，保留 breeze_voice_id 供后续一键升级")
    ap.add_argument("--dry-run", action="store_true", help="只打印任务，不合成")
    args = ap.parse_args()

    root = project_root()
    manifest = load_manifest(root)
    jobs = jobs_from_manifest(manifest)
    only = set(args.only) if args.only else None
    ids = {x.strip() for x in args.ids.split(",") if x.strip()}
    if only:
        jobs = [j for j in jobs if j["section"] in only]
    if ids:
        jobs = [j for j in jobs if j["id"] in ids]

    entries: dict[str, dict] = {}
    for section in ("dialogues", "comics", "battle", "banks"):
        for e in manifest.get(section, []):
            entries[e["id"]] = e

    print("工程:", root)
    print("任务:", len(jobs))
    if args.dry_run:
        for j in jobs[:25]:
            engine, key = route_for(j["speaker"])
            name = VOICE_NAMES[key] if engine == "breeze" else EDGE_VOICES[key]["display"]
            t = TTS_OVERRIDES.get(j["id"], j["text"])
            print(" ", j["section"], j["id"], "|", j["speaker"], "|", engine, "|", name, "|", clean_text(t)[:40])
        return 0

    generated = skipped = failed = 0
    t0 = time.time()
    pending: list[dict] = []
    for j in jobs:
        dst = res_to_path(root, j["path"])
        meta = desired_meta(j["speaker"], j["id"], j["text"])
        e = entries.get(j["id"], {})
        if (not args.force and not args.edge_fallback and dst.exists() and dst.stat().st_size > 500
                and entry_matches_job(e, meta, j["text"])):
            skipped += 1
            continue
        if (args.edge_fallback and not args.force and dst.exists() and dst.stat().st_size > 1024):
            eng_j, _ = route_for(j["speaker"])
            cur_prov = str(e.get("provider", ""))
            if (eng_j == "edge" and cur_prov == "edge" and e.get("duration_s", 0) > 0.3) or (
                eng_j == "breeze" and cur_prov == "edge_breeze_fallback" and e.get("breeze_voice_id") and e.get("duration_s", 0) > 0.3
            ):
                skipped += 1
                continue
        text = clean_text(TTS_OVERRIDES.get(j["id"], j["text"]))
        if not text:
            skipped += 1
            continue
        pending.append(j)
    print("待合成:", len(pending), "跳过:", skipped, "并发:", args.workers)

    def run_job(j: dict) -> tuple[dict, bool, dict | None]:
        dst = res_to_path(root, j["path"])
        who = j["speaker"]
        engine, key = route_for(who)
        text = clean_text(TTS_OVERRIDES.get(j["id"], j["text"]))
        dst.parent.mkdir(parents=True, exist_ok=True)
        trim = (j["kind"] == "comic")
        if engine == "breeze":
            instr = breeze_instruction_for(who, j["id"])
            if args.edge_fallback:
                spec_fb = EDGE_FALLBACK_FOR_BREEZE.get(who, EDGE_FALLBACK_FOR_BREEZE["旁白"])
                print("GEN", j["id"], "|", who, "| EDGE-FB", spec_fb["voice"], "|", text[:30], flush=True)
                ok_ef = synth_full(
                    text,
                    lambda ch, out: edge_chunk(ch, spec_fb, out, retries=3),
                    spec_fb["post"], dst, trim,
                )
                if ok_ef:
                    meta_ef = {
                        "provider": "edge_breeze_fallback",
                        "voice": spec_fb["display"],
                        "edge_voice": spec_fb["voice"],
                        "edge_rate": spec_fb["rate"],
                        "edge_pitch": spec_fb["pitch"],
                        "pitch_factor": spec_fb["post"],
                        "breeze_voice_id": VOICES[key],
                        "breeze_instructions": instr,
                        "tone": tone_for(j["id"]),
                        "planned_breeze_voice": VOICE_NAMES[key],
                    }
                    return j, True, meta_ef
                return j, False, None
            print("GEN", j["id"], "|", who, "| BREEZE", key, "|", text[:30], flush=True)
            ex_af = "lowpass=f=3600,aecho=0.88:0.88:14:0.12," if key == "well_master" else ("aecho=0.86:0.86:24:0.10," if who == "守巢者" else "")
            sp_spd = 0.86 if who == "守巢者" else BREEZE_SPEED.get(key, 0.95)
            sp_pit = 0.94 if who == "守巢者" else BREEZE_PITCH.get(key, 0.97)
            ok = synth_full(
                text,
                lambda ch, out: breeze_chunk(ch, VOICES[key], instr, sp_spd, out),
                sp_pit, dst, trim, extra_af=ex_af,
            )
            return j, ok, None
        spec = EDGE_VOICES[key]
        print("GEN", j["id"], "|", who, "| EDGE", spec["voice"], "|", text[:30], flush=True)
        ok = synth_full(
            text,
            lambda ch, out: edge_chunk(ch, spec, out, retries=2),
            spec["post"], dst, trim,
        )
        if ok:
            return j, True, None
        # Fallback to BreezeBlue non-exclusive presets if Edge TTS fails (network/TLS)
        fb = EDGE_BREEZE_FALLBACK.get(key)
        if fb and KEY:
            fb_key, fb_speed, fb_pitch, fb_instr = fb
            print("FALLBACK", j["id"], "|", who, "| BREEZE-PRESET", fb_key, "|", text[:30], flush=True)
            ok_fb = synth_full(
                text,
                lambda ch, out: breeze_chunk(ch, VOICES[fb_key], fb_instr, fb_speed, out),
                fb_pitch, dst, trim,
            )
            if ok_fb:
                meta_fb = {
                    "provider": "breeze_preset_fallback",
                    "voice": VOICE_NAMES[fb_key] + "（Edge回退·" + key + "）",
                    "breeze_voice_id": VOICES[fb_key],
                    "breeze_instructions": fb_instr,
                    "tone": tone_for(j["id"]),
                    "pitch_factor": fb_pitch,
                }
                return j, True, meta_fb
        return j, False, None

    if pending:
        with concurrent.futures.ThreadPoolExecutor(max_workers=max(1, args.workers)) as ex:
            futures = [ex.submit(run_job, j) for j in pending]
            for fut in concurrent.futures.as_completed(futures):
                j, ok, override_meta = fut.result()
                e = entries.get(j["id"])
                if ok and e is not None:
                    meta = override_meta if override_meta is not None else desired_meta(j["speaker"], j["id"], j["text"])
                    for k in ("breeze_voice_id", "breeze_instructions", "planned_breeze_voice", "edge_voice",
                              "edge_rate", "edge_pitch", "edge_instructions"):
                        e.pop(k, None)
                    for k, v in meta.items():
                        if k != "engine":
                            e[k] = v
                    e["duration_s"] = round(mp3_duration(res_to_path(root, j["path"])), 2)
                    generated += 1
                    print("OK", j["id"], e["provider"], e["duration_s"], "s", flush=True)
                else:
                    failed += 1
                    print("FAIL", j["id"], flush=True)

    manifest["engine"] = "breeze-blue + edge-tts presets (hybrid)"
    manifest["engine_note"] = (
        "v1.0 11独占音色肖像重构方案（Phase 0-B）：417=voc_548ttgz4v6pd；418=voc_rw3gy8k6ea72；旁白/系统/旧锚AI=voc_dbcqe5r7ua5a；"
        "老陈=voc_mvhtw9vnmsz8；托马=voc_fknycf4tmgsc；伊内斯=voc_gfnujayzu94r；苗岚=voc_vbgpgayg9rmb；"
        "7=voc_dmygncacknrm；312/顾长明=voc_37rfhedn863n；凡恩=voc_z62npu3sytxz；林砚=voc_mbxnyzdjwqv9；井主/天幕·牧者=voc_hbnv799kc7bz（槽位13/20）；"
        "普通杂兵/回收机兵通讯用 BreezeBlue 中文非独占预设（voc_cc9mhfrqw4z2/voc_b86bfwct4cjn）与 "
        "edge-tts 中文预设（云健/云扬/云希/晓晓/云夏），详见 speakers 与 tools/voice/generate_voice_breeze.py。"
    )
    manifest["tones_note"] = "417/418 及核心角色的逐句语气提示见 tools/voice/generate_voice_breeze.py 的 TONES 字典；每条生成的 manifest 条目带有 tone 字段。"
    manifest["voice_rules_note"] = "11 个独占音色（417、418、旁白、老陈、托马、伊内斯、苗岚、7、312、凡恩、林砚）不得与任何普通 NPC/杂兵重合。"
    manifest["generated_at"] = datetime.now().astimezone().isoformat(timespec="seconds")
    # 语音总表，方便核对独占关系
    speakers = {}
    for e in manifest["dialogues"] + manifest["battle"] + manifest["banks"] + manifest["comics"]:
        sp = str(e.get("speaker", "旁白"))
        speakers.setdefault(sp, set()).add(str(e.get("voice", "")))
    manifest["speakers"] = {k: sorted(v) for k, v in sorted(speakers.items())}
    manifest["counts"] = {
        "dialogues": len(manifest["dialogues"]),
        "comics": len(manifest["comics"]),
        "battle": len(manifest["battle"]),
        "banks": len(manifest["banks"]),
    }
    manifest["counts"]["total"] = sum(manifest["counts"].values())
    (root / "data/prologue/voice_manifest.json").write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    report = {
        "generated_at": datetime.now().astimezone().isoformat(timespec="seconds"),
        "engine": manifest["engine"],
        "generated": generated, "skipped": skipped, "failed": failed,
        "elapsed_seconds": round(time.time() - t0, 1),
    }
    (root / "tools/voice/voice_breeze_report.json").write_text(
        json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("DONE", report)
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
