#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""《逆熵-候鸟》语音生成器（v0.9 10独占音色 + 预设混编方案）。

音色规矩（2026-12-27 升级至 10 独占个人音色）：
  * 10 个“独占” BreezeBlue 个人音色互不重合、也不给任何普通 NPC/杂兵：
      - 417                 BreezeBlue 男主·417          voc_548ttgz4v6pd
      - 418 / 通讯器         BreezeBlue 女主·418          voc_rw3gy8k6ea72
      - 旁白/系统/终端/AI     BreezeBlue 夜城旁白·男声     voc_dbcqe5r7ua5a
      - 老陈（陈守义）        BreezeBlue 老陈·陈守义       voc_xwmjujhpvdat
      - 托马                 BreezeBlue 托马·机械师       voc_x7jzrjq348nv
      - 伊内斯               BreezeBlue 伊内斯·厨娘       voc_r56mm3qf8mav
      - 苗岚                 BreezeBlue 苗岚·医生         voc_u93rq7pk78pz
      - 7                   BreezeBlue 七·黑客少年       voc_fsx7vwbfax8y
      - 312 / 顾长明 / 旧录音 BreezeBlue 三一二·顾长明     voc_xyatp4cmsvxx
      - 凡恩 / 通讯器        BreezeBlue 凡恩·隐藏之王     voc_u2s8fspdxs9a
  * 普通 NPC / 回收机兵通讯继续使用非独占预设音色：BreezeBlue 中文预设
    （专业翻译官 voc_cc9mhfrqw4z2 / 香农小姐 voc_b86bfwct4cjn）或 edge-tts 中文预设
    （云健/云扬/云希/云夏/晓晓），绝不复用上述 10 个独占音色。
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
    "chen": "voc_xwmjujhpvdat",
    "toma": "voc_x7jzrjq348nv",
    "ines": "voc_r56mm3qf8mav",
    "miao": "voc_u93rq7pk78pz",
    "seven": "voc_fsx7vwbfax8y",
    "v312": "voc_xyatp4cmsvxx",
    "fann": "voc_u2s8fspdxs9a",
    "linyan": "voc_bhb3j9r3hjfx",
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
    "translator": "专业翻译官（中文·预设）",
    "xiangnong": "香农小姐（清冷·预设）",
    "recycler": "专业翻译官（回收机兵通讯·预设）",
}
BREEZE_SPEED = {
    "hero": 0.94,
    "guide": 0.97,
    "narr": 0.95,
    "chen": 0.92,
    "toma": 0.95,
    "ines": 0.95,
    "miao": 0.95,
    "seven": 1.02,
    "v312": 0.92,
    "fann": 0.93,
    "linyan": 0.94,
    "translator": 0.86,
    "xiangnong": 0.90,
    "recycler": 0.94,
}
BREEZE_PITCH = {
    "hero": 0.97,
    "guide": 0.98,
    "narr": 0.97,
    "chen": 0.97,
    "toma": 0.98,
    "ines": 0.98,
    "miao": 0.99,
    "seven": 1.00,
    "v312": 0.98,
    "fann": 0.97,
    "linyan": 0.98,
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
    "老陈": ("breeze", "chen"),
    "托马": ("breeze", "toma"),
    "伊内斯": ("breeze", "ines"),
    "苗岚": ("breeze", "miao"),
    "7": ("breeze", "seven"),
    "林砚": ("breeze", "linyan"), "E-04": ("breeze", "linyan"),
    "312": ("breeze", "v312"), "312（旧终端）": ("breeze", "v312"),
    "312（旧录音）": ("breeze", "v312"), "顾长明": ("breeze", "v312"),
    "凡恩": ("breeze", "fann"), "凡恩（通讯器）": ("breeze", "fann"),
    # 普通杂兵 / 回收机兵通讯走非独占预设（绝不复用上述 10 个独占音色）
    "门房老李": ("breeze", "translator"), "老板": ("breeze", "translator"),
    "回收机兵（通讯）": ("breeze", "recycler"),
    "轨道回收机（通讯）": ("breeze", "recycler"),
    "过热回收机（通讯）": ("breeze", "recycler"),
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
    "老陈": "六十岁夜城底层老管线修船工，低沉沙哑带烟熏粗粝与岁月疲惫，语速偏慢停顿自然，话里藏着倔劲和护短的暖意，不要激昂，不要播音腔。",
    "托马": "三十五岁前治安队机械师，中低男声，干练克制略微沙哑偏冷，习惯压低音量说话，带警觉与隐约愧疚的沉重感，不要激昂，不要播音腔。",
    "伊内斯": "五十岁底层公共食堂厨娘，偏低厚实的中年女声，略带生活磨损的沙哑烟火气，嘴硬心软踏实有力量，不要娇气，不要播音腔。",
    "苗岚": "四十岁神经义体兼容科女医生，清冷沉稳熟女普通话声线，声音偏低略带连轴值班的疲惫，吐字干脆临床克制，不要甜腻，不要播音腔。",
    "7": "十九岁下城区黑客少年，偏清瘦略带一点沙哑的少年男声，语速偏快机灵带刺与防备感，绝不像小孩也不女性化，不要播音腔。",
    "312": "四十二岁夜城高级工程师、主角父亲，清瘦沉静的中年男声，带着长年潜伏的疲惫、极度清醒的克制与留给孩子最后一点温柔决绝，不要激昂，不要播音腔。",
    "顾长明": "四十二岁夜城高级工程师、主角父亲，清瘦沉静的中年男声，带着长年潜伏的疲惫、极度清醒的克制与留给孩子最后一点温柔决绝，不要激昂，不要播音腔。",
    "312（旧终端）": "四十二岁主角父亲留在旧终端里的磁带录音：清瘦沉静的中年男声，疲惫压低声音、极度清醒克制并带留给后来人的温柔决绝，微微沙哑带磁带感，不要激昂，不要播音腔。",
    "312（旧录音）": "四十二岁主角父亲留在旧终端里的磁带录音：清瘦沉静的中年男声，疲惫压低声音、极度清醒克制并带留给后来人的温柔决绝，微微沙哑带磁带感，不要激昂，不要播音腔。",
    "凡恩": "四十五岁外形的四百年布局者，低沉磁润从容冷淡的中年男声，语速平稳带居高临下的压迫感，越平静越令人发冷，不要脸谱化恶棍，不要播音腔。",
    "凡恩（通讯器）": "四十五岁外形的四百年布局者，通过通讯器说话，低沉磁润从容冷淡带居高临下的压迫感与轻微电流感，越平静越令人发冷，不要激昂，不要播音腔。",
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
    "林砚": "二十七岁行星地质与辐射勘测员，清瘦沉稳的青年男声，略带低温休眠复温后的轻微沙哑与克制感，吐字清晰有条理、冷静客观，不要激昂，不要播音腔。",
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
    s = s.replace("47 号", "四十七号").replace("47号", "四十七号")
    s = s.replace("92 bar", "九十二个大气压").replace("92bar", "九十二个大气压")
    s = s.replace("0%", "百分之零").replace("50%", "百分之五十")
    s = s.replace("TRAPPIST-1e", "特拉比斯特一e")
    s = s.replace("A-1", "A一").replace("B-1", "B一").replace("C-1", "C一").replace("T-1", "T一").replace("E-04", "E零四")
    s = s.replace("11%", "百分之十一").replace("8%", "百分之八").replace("14%", "百分之十四")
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


def breeze_chunk(text: str, voice_id: str, instruction: str, speed: float, out_mp3: Path, retries: int = 3) -> bool:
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


def postprocess(src_mp3: Path, dst_mp3: Path, pitch_factor: float, trim: bool = False) -> bool:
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
    af += (
        "highpass=f=70,equalizer=f=4800:t=q:w=0.8:g=-2,"
        "acompressor=threshold=-18dB:ratio=2.5:attack=10:release=220,"
        "loudnorm=I=-16:TP=-1.5:LRA=11"
    )
    return ffmpeg_run([
        "-y", "-i", str(src_mp3), "-af", af, "-ar", "24000", "-ac", "1",
        "-codec:a", "libmp3lame", "-b:a", "128k", str(dst_mp3), "-loglevel", "error",
    ])


def synth_full(text: str, synth_chunk, pitch_factor: float, dst: Path, trim: bool = False) -> bool:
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
        return postprocess(joined_mp3, dst, pitch_factor, trim)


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
            ok = synth_full(
                text,
                lambda ch, out: breeze_chunk(ch, VOICES[key], instr, BREEZE_SPEED.get(key, 0.95), out),
                BREEZE_PITCH.get(key, 0.97), dst, trim,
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
        "v0.9 10独占音色方案：417=voc_548ttgz4v6pd；418=voc_rw3gy8k6ea72；旁白/系统/旧锚AI=voc_dbcqe5r7ua5a；"
        "老陈=voc_xwmjujhpvdat；托马=voc_x7jzrjq348nv；伊内斯=voc_r56mm3qf8mav；苗岚=voc_u93rq7pk78pz；"
        "7=voc_fsx7vwbfax8y；312/顾长明=voc_xyatp4cmsvxx；凡恩=voc_u2s8fspdxs9a；"
        "普通杂兵/回收机兵通讯用 BreezeBlue 中文非独占预设（voc_cc9mhfrqw4z2/voc_b86bfwct4cjn）与 "
        "edge-tts 中文预设（云健/云扬/云希/晓晓/云夏），详见 speakers 与 tools/voice/generate_voice_breeze.py。"
    )
    manifest["tones_note"] = "417/418 及核心角色的逐句语气提示见 tools/voice/generate_voice_breeze.py 的 TONES 字典；每条生成的 manifest 条目带有 tone 字段。"
    manifest["voice_rules_note"] = "10 个独占音色（417、418、旁白、老陈、托马、伊内斯、苗岚、7、312、凡恩）不得与任何普通 NPC/杂兵重合。"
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
