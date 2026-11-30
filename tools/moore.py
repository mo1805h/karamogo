"""Mooré version of every sentence the app says (runs during the GitHub build).

1. Translation French -> Mooré with NLLB-200 (Meta, open model, CC BY-NC 4.0),
   unless a human translation exists in content/moore.json, which always wins.
2. Mooré voice with MMS-TTS (Meta, open model, CC BY-NC 4.0).

Outputs (keys = the same sha1 keys as the French recordings):
- assets/voice/mos/<key>.mp3 and assets/voice/index_mos.json
- assets/voice/mos_text.json   {key: Mooré text}, shown on screen
- moore_review.csv             French ; Mooré, to be checked by a Mooré speaker:
  corrections go into content/moore.json as {"French sentence": "Mooré sentence"}.

Machine translation into Mooré makes mistakes: everything must be reviewed.
"""

import csv
import json
import os
import re
import subprocess
import sys

import numpy as np
import soundfile as sf
import torch

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from generate_voice import ROOT, all_sentences, key_for  # noqa: E402

OUT = os.path.join(ROOT, "assets", "voice", "mos")
META = os.path.join(ROOT, ".voicecache", "mos")  # build cache, not shipped in the app
MT_MODEL = "facebook/nllb-200-distilled-600M"
TTS_MODEL = "facebook/mms-tts-mos"


def protected_bits(text: str) -> list[str]:
    """French words in quotes and capital letters/sounds (A, MA, OU) must stay
    as they are: they are what the child learns to read."""
    bits = re.findall(r"«\s*([^»]+?)\s*»", text)
    bits += re.findall(r"\b([A-ZÉÈ]{1,3})\b(?=[ .,?!:])", text)
    return [b for b in bits if b not in ("À",)]


def translate(sentences: list[str]) -> dict[str, str]:
    from transformers import AutoModelForSeq2SeqLM, AutoTokenizer

    tok = AutoTokenizer.from_pretrained(MT_MODEL, src_lang="fra_Latn")
    model = AutoModelForSeq2SeqLM.from_pretrained(MT_MODEL)
    model.eval()
    bos = tok.convert_tokens_to_ids("mos_Latn")
    out = {}
    for i in range(0, len(sentences), 12):
        batch = sentences[i:i + 12]
        enc = tok(batch, return_tensors="pt", padding=True, truncation=True, max_length=200)
        with torch.no_grad():
            gen = model.generate(**enc, forced_bos_token_id=bos, max_new_tokens=128, num_beams=2)
        for fr, mos in zip(batch, tok.batch_decode(gen, skip_special_tokens=True)):
            for bit in protected_bits(fr):
                if bit not in mos:
                    mos = f"{mos} « {bit} »"
            out[fr] = mos.strip()
        print(f"translated {min(i + 12, len(sentences))}/{len(sentences)}")
    return out


def speak(texts: dict[str, str]) -> list[str]:
    from transformers import AutoTokenizer, VitsModel

    tok = AutoTokenizer.from_pretrained(TTS_MODEL)
    model = VitsModel.from_pretrained(TTS_MODEL)
    model.eval()
    model.speaking_rate = 0.9
    sr = model.config.sampling_rate
    keys = []
    for fr, mos in texts.items():
        key = key_for(fr)
        mp3 = os.path.join(OUT, f"{key}.mp3")
        side = os.path.join(META, f"{key}.txt")
        if os.path.exists(mp3) and os.path.exists(side) and open(side, encoding="utf-8").read() == mos:
            keys.append(key)  # same Mooré text as in an earlier build (cache)
            continue
        spoken = mos.replace("«", "").replace("»", "").lower()
        enc = tok(spoken, return_tensors="pt")
        if enc["input_ids"].shape[-1] < 2:
            continue
        with torch.no_grad():
            wav = model(**enc).waveform[0].numpy()
        wav = np.concatenate([np.zeros(int(sr * 0.15), dtype=wav.dtype), wav])
        wav_path = os.path.join(OUT, f"{key}.wav")
        sf.write(wav_path, wav, sr)
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", wav_path, "-ac", "1", "-b:a", "48k", mp3],
                       check=True)
        os.remove(wav_path)
        with open(side, "w", encoding="utf-8") as f:
            f.write(mos)
        keys.append(key)
    return keys


def main() -> None:
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(META, exist_ok=True)
    sentences = all_sentences()
    human = json.load(open(os.path.join(ROOT, "content", "moore.json"), encoding="utf-8"))
    cache_path = os.path.join(META, "translations.json")
    cache = json.load(open(cache_path, encoding="utf-8")) if os.path.exists(cache_path) else {}
    todo = [s for s in sentences if s not in human and s not in cache]
    print(f"{len(sentences)} sentences, {len(sentences) - len(todo)} with a human translation")
    machine = dict(cache)
    machine.update(translate(todo) if todo else {})
    with open(cache_path, "w", encoding="utf-8") as f:
        json.dump(machine, f, ensure_ascii=False)
    texts = {s: human.get(s) or machine.get(s) for s in sentences}
    texts = {k: v for k, v in texts.items() if v}

    with open(os.path.join(ROOT, "moore_review.csv"), "w", newline="", encoding="utf-8-sig") as f:
        w = csv.writer(f, delimiter=";")
        w.writerow(["Français", "Mooré", "Source"])
        for fr, mos in texts.items():
            w.writerow([fr, mos, "humain" if fr in human else "automatique"])

    with open(os.path.join(ROOT, "assets", "voice", "mos_text.json"), "w", encoding="utf-8") as f:
        json.dump({key_for(fr): mos for fr, mos in texts.items()}, f, ensure_ascii=False)

    keys = speak(texts)
    with open(os.path.join(ROOT, "assets", "voice", "index_mos.json"), "w") as f:
        json.dump(keys, f)
    print(f"done: {len(keys)} Mooré recordings")


if __name__ == "__main__":
    main()
