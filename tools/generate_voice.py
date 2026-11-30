"""Records every sentence of the app with a natural French voice.

Runs during the GitHub build (see .github/workflows/build-apk.yml):
- fixed sentences come from lib/services/phrases.dart (double-quoted strings),
- lesson introductions, exercise prompts and "wrong answer" sentences come
  from the Supabase lessons,
- each sentence becomes assets/voice/fr/<key>.mp3, where key is the first 16
  hex characters of sha1(sentence), the same key the app computes
  (lib/services/voice.dart), and assets/voice/index.json lists the keys.

Voice: Kokoro (open source, Apache 2.0), French voice "ff_siwis".
"""

import hashlib
import json
import os
import re
import subprocess
import sys
import urllib.request

import numpy as np
import soundfile as sf

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets", "voice", "fr")
VOICE = "ff_siwis"
SPEED = 0.88  # a little slower than normal, for children


def key_for(text: str) -> str:
    return hashlib.sha1(text.encode("utf-8")).hexdigest()[:16]


def fixed_phrases() -> list[str]:
    src = open(os.path.join(ROOT, "lib", "services", "phrases.dart"), encoding="utf-8").read()
    found = re.findall(r'"((?:[^"\\]|\\.)*)"', src)
    return [s.replace("\\'", "'").replace('\\"', '"') for s in found if "$" not in s]


def supabase_lessons() -> list[dict]:
    cfg = open(os.path.join(ROOT, "lib", "config.dart"), encoding="utf-8").read()
    url = re.search(r"supabaseUrl = '([^']+)'", cfg).group(1)
    key = re.search(r"supabaseKey = '([^']+)'", cfg).group(1)
    req = urllib.request.Request(
        f"{url}/rest/v1/lessons?select=*,exercises(*)&is_published=eq.true",
        headers={"apikey": key},
    )
    with urllib.request.urlopen(req, timeout=30) as r:
        return json.load(r)


def lesson_phrases(lessons: list[dict]) -> list[str]:
    out = []
    for l in lessons:
        # Same text as Phrases.lessonIntro and Phrases.wrongAnswer in the app.
        out.append(f"{l['title_fr']}. {l['intro_fr']}")
        for e in l.get("exercises") or []:
            out.append(e["prompt_fr"])
            if re.search(r"\w", e["answer"]):
                out.append(f"Ce n'est pas ça. La bonne réponse est : {e['answer']}.")
    return out


def spoken_form(text: str) -> str:
    """What the voice reads. Syllables and words written in capitals (MA, BO,
    MAMA) are read as sounds, not spelled letter by letter."""
    text = text.replace("FCFA", "francs")
    text = re.sub(r"\b([A-ZÀ-Ý]{2,})\b", lambda m: m.group(1).lower(), text)
    text = text.replace("…", "...")
    # "3 - 1" is read "3 moins 1"
    text = re.sub(r"(\d) - (\d)", r"\1 moins \2", text)
    return text


def all_sentences() -> list[str]:
    phrases = fixed_phrases()
    try:
        phrases += lesson_phrases(supabase_lessons())
    except Exception as e:  # keep the build going with the fixed phrases
        print(f"warning: could not read lessons from Supabase: {e}", file=sys.stderr)
    return list(dict.fromkeys(p for p in phrases if p.strip()))


def main() -> None:
    os.makedirs(OUT, exist_ok=True)
    unique = all_sentences()
    print(f"{len(unique)} sentences to record")

    from kokoro import KPipeline

    pipeline = KPipeline(lang_code="f")
    keys = []
    for text in unique:
        key = key_for(text)
        mp3 = os.path.join(OUT, f"{key}.mp3")
        if os.path.exists(mp3):  # already recorded in an earlier build (cache)
            keys.append(key)
            continue
        chunks = [audio for _, _, audio in pipeline(spoken_form(text), voice=VOICE, speed=SPEED)]
        if not chunks:
            print(f"skipped (no audio): {text}", file=sys.stderr)
            continue
        audio = np.concatenate([np.asarray(c) for c in chunks])
        # 0.15 s of silence at the start so phones do not cut the first sound.
        audio = np.concatenate([np.zeros(int(24000 * 0.15), dtype=audio.dtype), audio])
        wav = mp3[:-4] + ".wav"
        sf.write(wav, audio, 24000)
        subprocess.run(
            ["ffmpeg", "-loglevel", "error", "-y", "-i", wav, "-ac", "1", "-b:a", "48k", mp3],
            check=True,
        )
        os.remove(wav)
        keys.append(key)
        print(f"ok {key}  {text}")

    with open(os.path.join(ROOT, "assets", "voice", "index.json"), "w") as f:
        json.dump(keys, f)
    print(f"done: {len(keys)} recordings")


if __name__ == "__main__":
    main()
