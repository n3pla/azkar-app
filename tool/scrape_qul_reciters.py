#!/usr/bin/env python3
"""Build assets/quran/reciters.json — the QUL recitations that ship word segments.

QUL has no list API. The listing page gives (resourceId, name); the id the audio
API actually wants only appears on the detail page as data-recitation="N".

Careful: data-recitation is NOT unique across resources. Resources 102-119 and
315-411 are two different id spaces that collide — id 14 is offered as both
"Abdul Basit" (res 114) and "Fares Abbad" (res 336), and only one is right. So
after collecting candidates we ask the audio API for each id and keep the
candidate name that matches the reciter slug in the returned audio_url.

Run once:  python tool/scrape_qul_reciters.py
"""

import html
import json
import os
import re
import time
import urllib.request

LIST_URL = "https://qul.tarteel.ai/resources/recitation"
DETAIL_URL = "https://qul.tarteel.ai/resources/recitation/{rid}"
SEGMENTS_URL = ("https://qul.tarteel.ai/api/v1/audio/ayah_segments/{id}"
                "?surah=1&from=1")

LIST_RE = re.compile(r'/resources/recitation/(\d+)"[^>]*>\s*<span[^>]*>([^<]+)')
RECITATION_RE = re.compile(r'data-recitation="(\d+)"')
# .../quran/abdulBasitMujawwad/001001.mp3  or  .../Rifai/mp3/001001.mp3
SLUG_RE = re.compile(r"/([A-Za-z][A-Za-z0-9_-]*)/(?:mp3/)?\d+\.mp3")

OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "quran",
                   "reciters.json")


def get(url):
    req = urllib.request.Request(url, headers={"User-Agent": "azkar_app/build"})
    with urllib.request.urlopen(req, timeout=60) as r:
        return r.read().decode("utf-8")


def first_audio_url(rec_id):
    """-> audio_url of the first ayah that carries segments, else None."""
    try:
        data = json.loads(get(SEGMENTS_URL.format(id=rec_id)))
    except Exception:
        return None
    for v in (data.get("segments") or {}).values():
        if v.get("segments") and v.get("audio_url"):
            return v["audio_url"]
    return None


def slug_tokens(audio_url):
    """'.../abdulBasitMujawwad/001001.mp3' -> ['abdul', 'basit', 'mujawwad']"""
    m = SLUG_RE.search(audio_url)
    if not m:
        return []
    slug = m.group(1)
    parts = re.sub(r"([a-z0-9])([A-Z])", r"\1 \2", slug).replace("_", " ")
    return [p.lower() for p in parts.split() if p]


def score(name, tokens):
    flat = re.sub(r"[^a-z0-9]", "", name.lower())
    return sum(1 for t in tokens if t in flat)


STYLES = ("mujawwad", "murattal", "muallim", "muallam", "taraweeh")


def display_name(name, tokens):
    """Clean the listing name and append the style the audio slug reveals.

    Several reciters appear twice because the same recitation is published on
    both audio.qurancdn.com and audio-cdn.tarteel.ai; the style is what actually
    distinguishes e.g. Abdul Basit's two readings.
    """
    name = re.sub(r"\s+Recitation$", "", name).strip()
    name = re.sub(r"\s*[-(]\s*(%s)\b\)?" % "|".join(STYLES), "", name,
                  flags=re.I).strip()
    style = next((s for s in STYLES if s in tokens), None)
    return f"{name} ({style.capitalize()})" if style else name


def main():
    listing = get(LIST_URL)
    seen, entries = set(), []
    for resource_id, name in LIST_RE.findall(listing):
        if resource_id in seen:
            continue
        seen.add(resource_id)
        entries.append((int(resource_id), html.unescape(" ".join(name.split()))))
    print(f"{len(entries)} recitations listed")

    # recitation id -> [(resourceId, name), ...]
    candidates = {}
    for resource_id, name in entries:
        try:
            detail = get(DETAIL_URL.format(rid=resource_id))
        except Exception as e:
            print(f"  {resource_id:4d} {name}: detail failed ({e})")
            continue
        m = RECITATION_RE.search(detail)
        if not m:
            print(f"  {resource_id:4d} {name}: no data-recitation")
            continue
        candidates.setdefault(int(m.group(1)), []).append((resource_id, name))
        time.sleep(0.2)

    print(f"\n{len(candidates)} distinct recitation ids; probing segments\n")

    out, taken = [], set()
    for rec_id in sorted(candidates):
        audio_url = first_audio_url(rec_id)
        if not audio_url:
            continue
        tokens = slug_tokens(audio_url)
        # best name match against the reciter slug; ties go to the lower resource id
        resource_id, name = max(
            candidates[rec_id],
            key=lambda c: (score(c[1], tokens), -c[0]))
        name = display_name(name, tokens)
        time.sleep(0.2)
        if name in taken:  # same recitation republished on the other CDN
            print(f"  {rec_id:4d}  {name:<48} duplicate, skipped")
            continue
        taken.add(name)
        print(f"  {rec_id:4d}  {name:<48} {'/'.join(tokens)}", flush=True)
        out.append({"id": rec_id, "resourceId": resource_id, "name": name})

    out.sort(key=lambda r: r["name"])
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w", encoding="utf-8") as f:
        json.dump(out, f, ensure_ascii=False, indent=1)

    print(f"\n{len(out)} with segments -> {OUT}")
    for r in out:
        if "afas" in r["name"].lower():
            print(f"kDefaultRecitationId candidate: {r['id']}  ({r['name']})")


if __name__ == "__main__":
    main()
